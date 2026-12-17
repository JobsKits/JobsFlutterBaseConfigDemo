import create from './Mobile.mjs'

let engine, release, owner
const busy = {ok: false, error: 'busy'}

async function native(input) {
  const bytes = new TextEncoder().encode(JSON.stringify(input))
  if (bytes.length > 1048576) return {ok: false, error: 'size'}
  const ptr = engine._malloc(bytes.length)
  if (!ptr) throw new Error('allocation')
  try {
    engine.HEAPU8.set(bytes, ptr)
    const result = await engine._call_db(ptr, bytes.length)
    const start = engine.HEAPU32[result >>> 2]
    const len = engine.HEAPU32[(result >>> 2) + 1]
    if (!start) throw new Error('no result')
    return JSON.parse(new TextDecoder().decode(engine.HEAPU8.subarray(start, start + len)))
  } finally {
    engine._release_db()
    engine._free(ptr)
  }
}

// Keep the browser lock until native close has actually drained the database.
async function open(input) {
  if (owner) return busy
  if (!navigator.locks || !navigator.storage?.getDirectory || !WebAssembly.promising)
    return {ok: false, error: 'unsupported'}
  if (!/^[a-zA-Z0-9_-]{1,64}\.db$/.test(input.path)) return {ok: false, error: 'path'}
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
    const result = await native({...input, path: '/opfs/' + input.path})
    if (result.ok) owner = result.handle
    return result
  } finally {
    if (!owner) release()
  }
}

async function dispatch(input) {
  if (input.op === 'open') return open(input)
  if (!owner || owner !== input.handle) return {ok: false, error: 'stale'}
  if (!['read','write','resolve','capabilities','close'].includes(input.op))
    return {ok: false, error: 'unsupported'}
  const result = await native(input)
  if (input.op === 'close' && result.ok) {
    owner = undefined
    release()
  }
  return result
}

let tail = Promise.resolve(), pending = 0, bytes = 0, failed = false
onmessage = ({data}) => {
  const {id, request} = data ?? {}
  const reject = error => postMessage({id, result: {ok: false, error}})
  let size
  try {
    if (!request || typeof request.op !== 'string') return reject('invalid')
    size = new TextEncoder().encode(JSON.stringify(request)).length
  } catch {
    return reject('invalid')
  }
  if (size > 1048576) return reject('size')
  if (pending >= 64 || bytes + size > 8388608) return reject('queue_full')
  const start = performance.now()
  ++pending
  bytes += size
  tail = tail.then(async () => {
    try {
      if (performance.now() - start > 5000) return reject('timeout')
      const result = failed ? {ok: false, error: 'reopen'} : await dispatch(request)
      postMessage({id, result})
    } catch {
      failed = true
      postMessage({id, result: {ok: false, error: 'unknown'}})
    } finally {
      --pending
      bytes -= size
    }
  })
}
