import {runDemo} from './Demo.mjs'

export async function run(text) {
  try {
    return JSON.stringify(await runDemo(JSON.parse(text), 'Flutter'))
  } catch (error) {
    return JSON.stringify({ok: false, error: error.message || 'unsupported'})
  }
}
