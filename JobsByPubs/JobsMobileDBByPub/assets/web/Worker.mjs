import create from './Mobile.mjs'

let engine, release, owner
const busy = {ok: false, error: 'busy'}
const encoder = new TextEncoder()
const decoder = new TextDecoder()

async function native(bytes, frame = false) {
  if (bytes.length > (frame ? 4194369 : 1048576)) return {ok: false, error: 'size'}
  const ptr = engine._malloc(bytes.length)
  if (!ptr) throw new Error('allocation')
  try {
    engine.HEAPU8.set(bytes, ptr)
    const result = await engine._call_db(ptr, bytes.length)
    const start = engine.HEAPU32[result >>> 2]
    const len = engine.HEAPU32[(result >>> 2) + 1]
    if (!start) throw new Error('no result')
    return JSON.parse(decoder.decode(engine.HEAPU8.subarray(start, start + len)))
  } finally {
    engine._release_db()
    engine._free(ptr)
  }
}

async function exists(root, path) {
  try {
    await root.getFileHandle(path)
    return true
  } catch (error) {
    if (error.name === 'NotFoundError') return false
    throw error
  }
}

async function checkDestination(root, path) {
  for (const suffix of ['-wal', '-shm', '-journal']) {
    if (await exists(root, path + suffix))
      return {ok:false, error:'unverified', phase:'validate', sqlite:0}
  }
  if (await exists(root, path)) return busy
}

// Build a complete, closed SQLite image before the first access to the live
// path. A denied sync handle there must leave a retryable database, not a stub.
async function prepareCreation(input) {
  if (typeof globalThis.FileSystemFileHandle?.prototype.createSyncAccessHandle !== 'function') return
  const path = input.path
  try {
    const root = await navigator.storage.getDirectory()
    if (await exists(root, path)) return
    const unsafe = await checkDestination(root, path)
    if (unsafe) return unsafe
    const probes = await root.getDirectoryHandle('.JobsMobileDB.access', {create:true})
    const probe = await probes.getFileHandle(path, {create:true})
    const access = await probe.createSyncAccessHandle()
    await access.close()
    const raced = await checkDestination(root, path)
    if (raced) return raced
    const name = '.init-' + crypto.randomUUID() + '.db'
    const collision = await checkDestination(probes, name)
    if (collision) return collision
    try {
      const config = {...input, path:'/opfs/.JobsMobileDB.access/' + name}
      const created = await native(encoder.encode(JSON.stringify(config)))
      if (!created.ok) return created
      const closed = await native(encoder.encode(JSON.stringify({op:'close', handle:created.handle})))
      if (!closed.ok) return closed
      const image = await (await probes.getFileHandle(name)).getFile()
      if (!image.size) return {ok:false, error:'unverified'}
      const conflict = await checkDestination(root, path)
      if (conflict) return conflict
      const target = await root.getFileHandle(path, {create:true})
      // Only publish into a new target under its Web Lock. Never use streams
      // as a fallback for a refused SQLite handle or for subsequent writes.
      const stream = await target.createWritable({mode:'exclusive', keepExistingData:true})
      let published = false
      try {
        if ((await target.getFile()).size !== 0) return busy
        await stream.write(image)
        await stream.close()
        published = true
      } finally {
        if (!published) await stream.abort().catch(() => {})
      }
    } finally {
      for (const suffix of ['-journal', ''])
        await probes.removeEntry(name + suffix).catch(() => {})
    }
  } catch (error) {
    if (!(error instanceof DOMException)) throw error
    return {ok:false, error:error.name === 'QuotaExceededError' ? 'full' : 'permission', phase:'validate', sqlite:0}
  }
}

// Keep the browser lock until native close has actually drained the database.
async function open(input) {
  if (owner) return busy
  if (!navigator.locks || !navigator.storage?.getDirectory || !WebAssembly.promising)
    return {ok: false, error: 'unsupported'}
  if (typeof input.path !== 'string' || !/^[a-zA-Z0-9_-]{1,64}\.db$/.test(input.path))
    return {ok: false, error: 'path'}
  const lock = 'JobsMobileDB/' + input.path
  const granted = await new Promise((resolve, reject) => {
    navigator.locks.request(lock, {ifAvailable: true}, token => {
      if (!token) return resolve(false)
      const held = new Promise(done => { release = done })
      resolve(true)
      return held
    }).catch(reject)
  })
  if (!granted) return busy
  try {
    if (!engine) {
      engine = await create()
      if (await engine._mount_db() !== 0) throw new Error('mount')
    }
    const encoded = encoder.encode(JSON.stringify({...input, path:'/opfs/' + input.path}))
    if (encoded.length > 1048576) return {ok:false, error:'size'}
    const denied = await prepareCreation(input)
    if (denied) return denied
    const result = await native(encoded)
    if (result.ok) owner = result.handle
    return result
  } finally {
    if (!owner) release()
  }
}

async function dispatch(input, encoded) {
  if (input.op === 'open') return open(input)
  if (!owner || owner !== input.handle) return {ok: false, error: 'stale'}
  if (!['read','write','resolve','capabilities','close'].includes(input.op))
    return {ok: false, error: 'unsupported'}
  const result = await native(encoded)
  if (input.op === 'close' && result.ok) {
    owner = undefined
    release()
  }
  return result
}

const queue = []
let running = false, pending = 0, bytes = 0, failed = false, closing = false

// Only the default write shape can share a commit. Keep explicit deadlines,
// ordering options, reads and close as barriers. Never wait to fill a frame.
function shareable(request) {
  if (request.op !== 'write' || request.handle !== owner || !owner ||
      typeof request.id !== 'string' || Object.keys(request).length !== 4 ||
      !Array.isArray(request.steps) || !request.steps.length || request.steps.length > 8) return false
  return request.steps.every(step => step && typeof step.stmt === 'string' &&
    Object.keys(step).every(key => ['stmt','values','changes'].includes(key)) &&
    (step.changes === undefined || Number.isInteger(step.changes)) &&
    Array.isArray(step.values) && step.values.every(v =>
      v === null || typeof v !== 'object' ||
      (Object.keys(v).length === 1 && typeof (v.i ?? v.b) === 'string')))
}

function frameFor(group, size) {
  const frame = new Uint8Array(1 + size + 4 * group.length)
  const view = new DataView(frame.buffer)
  let offset = 1
  for (const {encoded} of group) {
    view.setUint32(offset, encoded.length, true)
    frame.set(encoded, offset + 4)
    offset += 4 + encoded.length
  }
  return frame
}

async function drain() {
  if (running) return
  running = true
  try {
    while (queue.length) {
      const first = queue.shift()
      const group = [first]
      let size = first.encoded.length
      try {
        if (!first.close && performance.now() - first.start > 5000) {
          postMessage({id:first.id, result:{ok:false, error:'timeout'}})
          continue
        }
        if (failed) {
          postMessage({id:first.id, result:{ok:false, error:'reopen'}})
          continue
        }
        if (first.shared && first.header.handle === owner) {
          while (group.length < 16 && queue[0]?.shared && queue[0].header.handle === owner &&
                 size + queue[0].encoded.length <= 4194304) {
            size += queue[0].encoded.length
            group.push(queue.shift())
          }
        }
        const started = performance.now()
        const results = group.length === 1
          ? [await dispatch(first.header, first.encoded)]
          : await native(frameFor(group, size), true)
        if (!Array.isArray(results) || results.length !== group.length) throw new Error('frame')
        for (let i = 0; i < group.length; ++i) {
          const result = results[i]
          if (group.length > 1 && result.ok)
            result.queueUs = Math.round((started - group[i].start) * 1000)
          postMessage({id:group[i].id, result})
        }
      } catch {
        failed = true
        for (const {id} of group) postMessage({id, result:{ok:false, error:'unknown'}})
      } finally {
        if (first.close) closing = false
        else {
          pending -= group.length
          bytes -= size
        }
      }
    }
  } finally {
    running = false
  }
}

onmessage = ({data}) => {
  const {id, request} = data ?? {}
  const reject = error => postMessage({id, result: {ok: false, error}})
  if (closing) return reject('closed')
  let encoded
  try {
    if (!request || typeof request.op !== 'string') return reject('invalid')
    encoded = encoder.encode(JSON.stringify(request))
  } catch {
    return reject('invalid')
  }
  const size = encoded.length
  if (size > 1048576) return reject('size')
  // Direct worker clients also get one control slot, independent of both data limits.
  const close = request.op === 'close' && owner !== undefined && request.handle === owner
  if (!close && (pending >= 64 || bytes + size > 8388608)) return reject('queue_full')
  const start = performance.now()
  if (close) {
    closing = true
  } else {
    ++pending
    bytes += size
  }
  // Keep the encoded payload once, without retaining large rows in both forms.
  const header = request.op === 'open' ? request : {op: request.op, handle: request.handle}
  queue.push({id, header, encoded, start, close, shared:shareable(request)})
  void drain()
}
