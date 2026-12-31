// Run the actual game binary without Flutter for scripted input and save tests.
// Usage: node tool/terra_console.cjs "..."   (use <Enter>, <Up>, etc. for keys)
'use strict';

const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
require('../terra/platform/session.js');
const {start, persistentNames, DATA} = globalThis.TerraSession;
const root = path.resolve(__dirname, '..');
const variant = process.env.TV_CHECKED === '1' ? 'terra-checked' :
  process.env.TV_DEBUG === '1' ? 'terra-debug' : 'terra';
if (variant === 'terra-checked' && typeof WebAssembly.Suspending !== 'function') {
  throw Error('Run checked tests with node --experimental-wasm-jspi (Node 24).');
}
const createTerra = require(path.join(root, 'build', variant, 'simulation.js'));
const special = {
  Enter: 10, Esc: 27, Space: 32, Tab: 9, Backspace: 8,
  Down: 258, Up: 259, Left: 260, Right: 261, PageUp: -61, PageDown: -55,
};
function keys(script) {
  return (script.match(/<\w+>|[\s\S]/g) || []).map(k => {
    if (k.length === 1) return k.charCodeAt(0);
    return special[k.slice(1, -1)] ?? assert.fail('Unknown key ' + k);
  });
}
function frameText(frame) {
  let text = '';
  for (let i = 0; i < frame.length; i += 3) {
    const byte = frame[i];
    text += byte >= 32 && byte < 127 ? String.fromCharCode(byte) : '#';
    if ((i + 3) % 240 === 0) text += '\n';
  }
  return text.replace(/ +$/gm, '').trimEnd();
}
async function run({input, simulation = createTerra, save = {}, data = path.join(root, 'terra'), init, persist = () => {},
                    exit = () => {}, music = () => {}, volume = () => {},
                    poll = () => -1, fail = console.error, log = console.error,
                    sleep = () => new Promise(resolve => setImmediate(resolve))}) {
  const files = {'init.txt': init ?? fs.readFileSync(path.join(data, 'init.txt'))};
  // Match the worker when testing a staged pack. A previous version of the
  // same pack may have left unlisted map floors in the output directory.
  const manifest = path.join(data, 'content.json');
  const inputs = fs.existsSync(manifest) ? JSON.parse(fs.readFileSync(manifest,'utf8')).files : null;
  for (const name of fs.readdirSync(path.join(data, 'art'), {withFileTypes: true})) {
    const key = 'art/' + name.name;
    if (name.isFile() && (!inputs || Object.hasOwn(inputs,key))) {
      files[key] = fs.readFileSync(path.join(data, key));
    }
  }
  let frame = new Uint8Array(6000), cursor = -1;
  return start(simulation, files, save, {
    persist, poll, music, volume, fail, exit, sleep, log,
    frame(bytes, position) {
      assert.equal(bytes.length, 6000);
      frame = bytes;
      cursor = position;
    },
    read(memfs) {
      return input({text: frameText(frame), frame, cursor, memfs});
    },
  });
}
module.exports = {run, keys, frameText, DATA, persistentNames};

if (require.main === module) {
  const actions = keys(process.argv[2] || '');
  const dir = process.env.TV_TEST_SAVE;
  const save = {};
  if (dir) for (const name of persistentNames) {
    const file = path.join(dir, name);
    if (fs.existsSync(file)) save[name] = fs.readFileSync(file);
  }
  let step = 0;
  run({
    save, data: process.env.TV_TEST_DATA,
    music(name) { console.error('Music', name); },
    persist(files) {
      console.error('Save', Object.entries(files).map(([k, v]) => k + ' ' + v.length));
      if (dir) {
        fs.mkdirSync(dir, {recursive: true});
        for (const [k, v] of Object.entries(files)) fs.writeFileSync(path.join(dir, k), v);
      }
    },
    input({text, cursor, memfs}) {
      if (process.env.TV_TRACE || step === actions.length) {
        console.log('--- step', step, 'cursor', cursor, '---\n' + text);
      }
      if (step === actions.length) {
        if (process.env.TV_LOGS) for (const name of ['gamelog.txt', 'xmllog']) {
          if (memfs.analyzePath(DATA + name).exists) {
            console.log(name, memfs.readFile(DATA + name, {encoding: 'utf8'}).slice(-2000));
          }
        }
        process.exit(0);
      }
      return actions[step++];
    },
  }).catch(reason => { console.error(reason); process.exit(1); });
}
