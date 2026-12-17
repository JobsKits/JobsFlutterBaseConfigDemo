// These demos own only their OPFS files. A generation prevents old receipts surviving
// a successful reset from making a future seed or acknowledgement a no-op.
const size = 50
const sample = 1000
const int = value => ({i: String(value)})
const history = id => 'Jobs · ' + id
const insert = (id, body, state) => ({stmt: 'put', values: [int(id), body, state], changes: 1})
const batch = start => Array.from({length: sample}, (_, i) => insert(start + i, history(start + i), 'history'))
const schema = {
  migrations: [[
    "CREATE TABLE message(id INTEGER PRIMARY KEY, body TEXT NOT NULL, state TEXT NOT NULL CHECK(state IN ('history','pending','sent')))",
    'CREATE TABLE outbox(id INTEGER PRIMARY KEY REFERENCES message(id))',
    'CREATE TABLE generation(n INTEGER NOT NULL)',
    'INSERT INTO generation VALUES(0)'
  ]],
  statements: {
    put: {sql: 'INSERT INTO message VALUES(?,?,?)', args: 'itt', cols: ''},
    queue: {sql: 'INSERT INTO outbox VALUES(1001)', args: '', cols: ''},
    confirm: {sql: "UPDATE message SET state='sent' WHERE id=1001 AND state='pending'", args: '', cols: ''},
    dequeue: {sql: 'DELETE FROM outbox WHERE id=1001', args: '', cols: ''},
    clear: {sql: 'DELETE FROM message', args: '', cols: ''},
    advance: {sql: 'UPDATE generation SET n=n+1', args: '', cols: ''},
    stats: {
      sql: `SELECT (SELECT n FROM generation), count(*), (SELECT count(*) FROM outbox),
        count(CASE WHEN state='sent' THEN 1 END), count(CASE WHEN state='pending' THEN 1 END)
        FROM message`,
      args: '', cols: 'iiiii'
    },
    page: {sql: 'SELECT id,body,state FROM message WHERE id<? ORDER BY id DESC', args: 'i', cols: 'itt'}
  }
}

function check(value) {
  if (!value) throw new Error('verification')
}

// A single action runs sequentially in a dedicated worker. Closing before termination
// releases the Web Lock even when the screen disappears during a write.
function connect() {
  if (!globalThis.isSecureContext || !globalThis.WebAssembly?.promising ||
      !navigator.locks || !navigator.storage?.getDirectory) throw new Error('unsupported')
  const worker = new Worker(new URL('./Worker.mjs', import.meta.url), {type: 'module'})
  let serial = 0, handle, dead = false
  function call(request, expected) {
    if (dead) throw new Error('worker')
    const id = ++serial
    return new Promise((resolve, reject) => {
      const timeout = setTimeout(() => fail('timeout'), 30000)
      function fail(code) {
        dead = true
        clearTimeout(timeout)
        reject(new Error(code))
      }
      worker.onerror = worker.onmessageerror = () => fail('worker')
      worker.onmessage = ({data}) => {
        if (data.id !== id) return
        clearTimeout(timeout)
        const result = data.result
        if (result.ok || (expected && result.error === expected)) resolve(result)
        else reject(new Error(result.error || 'unknown'))
      }
      worker.postMessage({id, request: {...request, handle}})
    })
  }
  async function close() {
    if (handle && !dead) await call({op: 'close'})
    handle = undefined
  }
  return {
    async open(name) {
      const info = await call({op: 'open', path: name + '.db', scope: name, ...schema})
      handle = info.handle
      check(info.abi === 1 && info.journal === 'delete' && info.synchronous === 'FULL')
      return info
    },
    close, call,
    async stop() {
      try { await close() } finally { worker.terminate() }
    }
  }
}

async function snapshot(db) {
  const result = await db.call({op: 'read', stmt: 'stats', values: []})
  const [epoch, count, pending, sent, queued] = result.rows[0].map(v => Number(v.i))
  check(pending === queued && pending + sent <= 1)
  return {epoch, count, pending, sent}
}

async function readPage(db, page, stats) {
  const cursor = stats.count - page * size + 1
  const {rows, more} = await db.call({op: 'read', stmt: 'page', values: [int(cursor)], limit: size})
  check(rows.length === Math.min(size, Math.max(cursor - 1, 0)) && more === (cursor > size + 1))
  return rows.map(([key, body, state], index) => {
    const id = Number(key.i)
    check(id === cursor - 1 - index)
    if (id === sample + 1 && stats.pending + stats.sent) {
      check(body === 'Jobs · Offline' && state === (stats.pending ? 'pending' : 'sent'))
    } else {
      check(body === history(id) && state === 'history')
    }
    return {id, body, state}
  })
}

function write(db, epoch, name, steps, expected) {
  return db.call({op: 'write', id: name + '-' + epoch, steps}, expected)
}

async function reset(db, before) {
  await write(db, before.epoch, 'reset', [
    {stmt: 'dequeue', values: [], changes: before.pending},
    {stmt: 'clear', values: [], changes: before.count},
    {stmt: 'advance', values: [], changes: 1}
  ])
  const stats = await snapshot(db)
  check(stats.epoch === before.epoch + 1 && stats.count === 0)
  return stats
}

async function benchmark(db, name) {
  await db.open(name)
  const {epoch} = await reset(db, await snapshot(db))
  const batchesMs = []
  for (let i = 0; i < 10; i++) {
    const steps = batch(1 + sample * i)
    const start = performance.now()
    await write(db, epoch, 'batch-' + i, steps)
    batchesMs.push(performance.now() - start)
  }
  await db.close()
  await db.open(name)
  const stats = await snapshot(db)
  check(stats.count === 10000 && stats.pending === 0 && stats.sent === 0)
  const start = performance.now()
  for (let page = 0; page < stats.count / size; page++) await readPage(db, page, stats)
  return {count: stats.count, batchesMs, readMs: performance.now() - start}
}

export async function runDemo({account = 'A', action = 'status', page = 0}, host) {
  if (!['JavaScript', 'Vue3', 'UniApp', 'Flutter'].includes(host) || !['A', 'B'].includes(account) ||
      !Number.isSafeInteger(page) || page < 0 || page > 20) throw new Error('invalid')
  const name = 'JobsMobileDB-' + host + '-' + (action === 'bench' ? 'Bench' : account)
  const start = performance.now()
  const db = connect()
  let report
  try {
    if (action === 'bench') {
      const bench = await benchmark(db, name)
      const {version, engine} = await db.call({op: 'capabilities'})
      report = {bench, version, engine}
    } else {
      const {version, engine} = await db.open(name)
      const before = await snapshot(db)
      const {epoch} = before
      let expected = {...before}
      switch (action) {
        case 'status':
        case 'page':
          break
        case 'seed':
          await write(db, epoch, action, batch(1))
          expected.count = Math.max(sample, before.count)
          break
        case 'send':
          if (before.count < sample) throw new Error('seed_first')
          await write(db, epoch, action, [
            insert(sample + 1, 'Jobs · Offline', 'pending'), {stmt: 'queue', values: [], changes: 1}
          ])
          expected.count = sample + 1
          expected.pending = 1 - before.sent
          break
        case 'ack': {
          if (!before.pending && !before.sent) throw new Error('send_first')
          const steps = ['confirm', 'dequeue'].map(stmt => ({stmt, values: [], changes: 1}))
          await write(db, epoch, action, steps)
          check((await write(db, epoch, action, steps)).replay)
          expected.pending = 0
          expected.sent = 1
          break
        }
        case 'rollback': {
          const step = insert(99999, 'rollback', 'history')
          const failure = await write(db, epoch, action, [step, step], 'constraint')
          check(failure.error === 'constraint')
          check(!(await db.call({op: 'resolve', id: action + '-' + epoch})).found)
          break
        }
        case 'reopen':
          await db.close()
          await db.open(name)
          break
        case 'reset':
          expected = await reset(db, before)
          break
        default: throw new Error('invalid')
      }
      const stats = await snapshot(db)
      check(Object.keys(expected).every(k => stats[k] === expected[k]))
      check([0, sample, sample + 1].includes(stats.count) && stats.pending + stats.sent === Number(stats.count > sample))
      const rows = await readPage(db, page, stats)
      report = {version, engine, ...stats, page, rows}
    }
  } finally {
    await db.stop()
  }
  return {ok: true, account, action, ...report, verified: true, elapsedMs: performance.now() - start}
}

const labels = {
  'zh-Hans': '账号|消息|待发|已发送|生成 1,000 条|离线发送|重开数据库|确认两次|验证回滚|压测 10,000 条|重置|只清空此账号的样例消息？|上一页|下一页|已核对|历史|读取|明文样例|请在支持 JSPI、OPFS 和 Web Locks 的浏览器中用 HTTPS 或 localhost 打开|重试',
  'zh-Hant': '帳號|訊息|待傳|已傳送|產生 1,000 筆|離線傳送|重開資料庫|確認兩次|驗證回復|壓測 10,000 筆|重設|只清除此帳號的範例訊息？|上一頁|下一頁|已核對|歷史|讀取|明文範例|請在支援 JSPI、OPFS 和 Web Locks 的瀏覽器中使用 HTTPS 或 localhost 開啟|重試',
  en: 'Account|Messages|Queued|Sent|Seed 1,000|Send offline|Reopen|Confirm twice|Test rollback|Test 10,000|Reset|Clear sample messages for this account only?|Previous|Next|Verified|History|Read|Plaintext demo|Open via HTTPS or localhost in a browser with JSPI, OPFS and Web Locks|Retry',
  ja: 'アカウント|メッセージ|送信待ち|送信済み|1,000 件作成|オフライン送信|再度開く|2 回確認|ロールバック検証|1 万件テスト|リセット|このアカウントのサンプルのみ消去しますか？|前へ|次へ|検証済み|履歴|読込|平文デモ|JSPI、OPFS、Web Locks に対応したブラウザで HTTPS または localhost から開いてください|再試行',
  fr: 'Compte|Messages|En attente|Envoyés|Créer 1 000|Envoi hors ligne|Rouvrir|Confirmer 2 fois|Tester l’annulation|Test de 10 000|Réinitialiser|Effacer les exemples de ce compte uniquement ?|Précédent|Suivant|Vérifié|Historique|Lecture|Démo en clair|Ouvrir via HTTPS ou localhost dans un navigateur avec JSPI, OPFS et Web Locks|Réessayer',
  es: 'Cuenta|Mensajes|En cola|Enviados|Crear 1.000|Enviar sin red|Reabrir|Confirmar 2 veces|Probar reversión|Probar 10.000|Restablecer|¿Borrar solo los mensajes de prueba de esta cuenta?|Anterior|Siguiente|Verificado|Historial|Lectura|Demo sin cifrar|Usar HTTPS o localhost con un navegador compatible con JSPI, OPFS y Web Locks|Reintentar',
  de: 'Konto|Nachrichten|Ausstehend|Gesendet|1.000 erstellen|Offline senden|Neu öffnen|2× bestätigen|Rollback testen|10.000 testen|Zurücksetzen|Nur die Testnachrichten dieses Kontos löschen?|Zurück|Weiter|Geprüft|Verlauf|Lesen|Klartext-Demo|Über HTTPS oder localhost mit JSPI, OPFS und Web Locks öffnen|Erneut versuchen',
  ru: 'Аккаунт|Сообщения|В очереди|Отправлено|Создать 1 000|Без сети|Открыть снова|Подтвердить 2 раза|Проверить откат|Тест 10 000|Сброс|Удалить примеры только этого аккаунта?|Назад|Далее|Проверено|История|Чтение|Без шифрования|Откройте через HTTPS или localhost в браузере с JSPI, OPFS и Web Locks|Повторить',
  ko: '계정|메시지|대기|보냄|1,000개 생성|오프라인 전송|다시 열기|두 번 확인|롤백 검증|10,000개 테스트|초기화|이 계정의 샘플만 지울까요?|이전|다음|검증됨|기록|읽기|평문 데모|JSPI, OPFS, Web Locks를 지원하는 브라우저에서 HTTPS 또는 localhost로 여세요|다시 시도',
  tl: 'Account|Mensahe|Nakabinbin|Naipadala|Gumawa ng 1,000|Ipadala offline|Buksan muli|Kumpirmahin 2×|Subukan ang pag-urong|Subukan ang 10,000|I-reset|Burahin lang ang mga halimbawa ng account na ito?|Nakaraan|Susunod|Nasuri|Kasaysayan|Basahin|Hindi naka-encrypt|Buksan sa HTTPS o localhost sa browser na may JSPI, OPFS at Web Locks|Ulitin',
  bo: 'རྩིས་ཐོ།|འཕྲིན་ཐུང་།|སྐུར་རྒྱུ།|བསྐུར་ཟིན།|༡༠༠༠ བཟོ།|དྲ་མེད་སྐུར།|ཡང་བསྐྱར་ཁ་འབྱེད།|ཐེངས་གཉིས་ངོས་ལེན།|ཕྱིར་ལོག་ཚོད་ལྟ།|༡༠༠༠༠ ཚོད་ལྟ།|བསྐྱར་སྒྲིག|རྩིས་ཐོ་འདིའི་དཔེ་མཚོན་བསུབ་བམ།|སྔ་མ།|རྗེས་མ།|ཞིབ་བཤེར་ཟིན།|ལོ་རྒྱུས།|ཀློག|གསང་མེད་དཔེ་མཚོན།|HTTPS / localhost · JSPI · OPFS · Web Locks|བསྐྱར་ཚོད།'
}
const keys = 'account count pending sent seed send reopen ack rollback bench reset confirm prev next verified history status demo unsupported retry'.split(' ')

const style = `
:host {display:block; min-width:0; width:100%; color:var(--text,inherit); --stroke:var(--border,var(--line,#adb5bd)); font-variant-numeric:tabular-nums}
* {box-sizing:border-box}
section {max-width:52rem; margin:auto; padding:clamp(.7rem,3vw,1.4rem); font-size:1rem; line-height:1.5; overflow-wrap:anywhere}
header,nav,.row {display:flex; align-items:center; justify-content:space-between; gap:.5rem; flex-wrap:wrap}
header {border-bottom:1px solid var(--stroke); padding-bottom:.7rem}
.accounts {display:flex; gap:.4rem}
small,summary,.state {font-size:.85em; color:var(--muted,inherit)}
h2,p {margin:0}
h2 {font-size:1.23em; letter-spacing:-.03em}
.controls {display:grid; gap:.5rem; grid-template-columns:repeat(auto-fit,minmax(min(100%,8.2rem),1fr))}
button {background:var(--surface,transparent); border:1px solid var(--stroke); color:inherit; font:inherit; font-size:.93em; font-weight:550; border-radius:.6rem; min-height:44px; min-width:44px; padding:.45rem .6rem; cursor:pointer; overflow-wrap:anywhere}
button:focus-visible {outline:3px solid var(--accent); outline-offset:2px}
button[aria-pressed=true],button.primary {background:var(--accent,#075fbf); color:var(--accent-text,var(--accent-ink,#fff)); border-color:transparent}
button[disabled] {opacity:.54; cursor:default}
button[data-action=reset],[role=alert] {color:var(--danger,#b82432)}
.metrics {display:grid; grid-template-columns:repeat(3,1fr); gap:1rem; margin:1rem 0}
strong {display:block; font-size:1.65em; font-weight:630; line-height:1.2}
output {display:block; min-height:3.4rem; padding:.85rem 0; color:var(--success,var(--accent)); font-size:.93em}
nav {border-block:1px solid var(--stroke); padding:.45rem 0}
.row {padding:.65em 0; border-bottom:1px solid var(--stroke)}
.row[data-state=pending] {color:var(--accent); font-weight:650}
`

export function mount(host, project, language = 'zh-Hans') {
  const lang = String(language).replace('_', '-')
  const code = /^zh-(TW|HK|MO|Hant)/i.test(lang) ? 'zh-Hant' : /^zh/i.test(lang) ? 'zh-Hans' :
    lang.startsWith('fil') ? 'tl' : lang.split('-')[0]
  const values = (labels[code] || labels.en).split('|')
  const t = Object.fromEntries(keys.map((key, i) => [key, values[i]]))
  const root = host.shadowRoot || host.attachShadow({mode: 'open'})
  root.replaceChildren()
  function add(parent, tag, text = '', css = '') {
    const node = document.createElement(tag)
    node.textContent = text
    if (css) node.className = css
    parent.append(node)
    return node
  }
  const buttons = {}
  function button(parent, key, text, callback) {
    const node = add(parent, 'button', text)
    node.type = 'button'
    node.dataset.action = key
    node.addEventListener('click', callback)
    buttons[key] = node
    return node
  }
  add(root, 'style', style)
  const main = add(root, 'section')
  main.lang = lang
  const header = add(main, 'header')
  const info = add(header, 'div')
  const engineName = add(info, 'h2', 'SQLite')
  const version = add(info, 'small', 'WebAssembly · OPFS')
  const accounts = add(header, 'div', '', 'accounts')
  let account = 'A', busy = false, disposed = false, result
  for (const id of ['A', 'B']) {
    const node = button(accounts, id, id, () => run('status', id))
    node.setAttribute('aria-label', t.account + ' ' + id)
  }
  const metrics = add(main, 'div', '', 'metrics')
  const numbers = {}
  for (const key of ['count', 'pending', 'sent']) {
    const cell = add(metrics, 'div')
    numbers[key] = add(cell, 'strong', '–')
    numbers[key].dataset.metric = key
    add(cell, 'small', t[key])
  }
  const controls = add(main, 'div', '', 'controls')
  for (const key of ['seed', 'send', 'reopen', 'ack', 'rollback', 'bench', 'reset']) {
    button(controls, key, t[key], () => {
      if (key !== 'reset' || globalThis.confirm(t.account + ' ' + account + ' · ' + t.confirm)) run(key)
    })
  }
  button(controls, 'retry', t.retry, () => run('status'))
  const feedback = add(main, 'output')
  feedback.setAttribute('aria-live', 'polite')
  const nav = add(main, 'nav')
  button(nav, 'prev', t.prev, () => run('page', account, result.page - 1))
  const current = add(nav, 'span')
  button(nav, 'next', t.next, () => run('page', account, result.page + 1))
  const rows = add(main, 'div')

  function update() {
    main.setAttribute('aria-busy', String(busy))
    for (const key of ['A', 'B']) buttons[key].setAttribute('aria-pressed', String(account === key))
    for (const key of Object.keys(numbers)) numbers[key].textContent = result?.[key] ?? '–'
    for (const [key, node] of Object.entries(buttons)) {
      node.disabled = busy || (!result && !['retry', 'A', 'B'].includes(key))
      node.className = ''
    }
    buttons.retry.hidden = busy || !!result
    if (!result || !result.count) buttons.seed.className = 'primary'
    else if (result.pending) buttons.ack.className = 'primary'
    else if (!result.sent) buttons.send.className = 'primary'
    buttons.send.disabled ||= !result?.count || !!result.sent || !!result.pending
    buttons.seed.disabled ||= !!result?.count
    buttons.ack.disabled ||= !result?.pending && !result?.sent
    buttons.prev.disabled ||= !result?.page
    buttons.next.disabled ||= !result || (result.page + 1) * size >= result.count
    current.textContent = result?.count ? (result.page + 1) + ' / ' + Math.ceil(result.count / size) : '–'
  }

  async function run(action, target = account, page = 0) {
    if (busy || disposed) return
    busy = true
    if (target !== account) {
      result = undefined
      rows.replaceChildren()
      account = target
    }
    feedback.setAttribute('role', 'status')
    feedback.textContent = (t[action] || t.status) + ' …'
    update()
    try {
      const response = await runDemo({account, action, page}, project)
      if (disposed) return
      const {bench, elapsedMs, engine} = response
      engineName.textContent = 'SQLite ' + engine
      version.textContent = [response.version, 'OPFS', t.demo].join(' · ')
      if (!bench) {
        result = response
        rows.replaceChildren()
        for (const row of result.rows) {
          const item = add(rows, 'div', row.body, 'row')
          item.dataset.state = row.state
          add(item, 'span', t[row.state], 'state')
        }
      }
      feedback.textContent = [t[action] || t.status, t.verified, elapsedMs.toFixed(1) + ' ms'].join(' · ')
      main.dispatchEvent(new CustomEvent('jobs-mobile-db', {bubbles: true, composed: true, detail: response}))
    } catch (error) {
      if (disposed) return
      result = undefined
      rows.replaceChildren()
      feedback.setAttribute('role', 'alert')
      feedback.textContent = error.message === 'unsupported' ? t.unsupported : 'JobsMobileDB · ' + error.message
    } finally {
      busy = false
      if (!disposed) update()
    }
  }
  run('status')
  return () => {
    disposed = true
    root.replaceChildren()
  }
}
