// Run the same Dart campaign as the browser for scripted input and save tests.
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
const useDart = variant === 'terra' && process.env.TV_REFERENCE !== '1';
if (useDart) {
  globalThis.self ??= globalThis;
  require(path.join(root, 'build', 'terra-dart', 'simulation.js'));
}
const defaultSimulation = useDart ? globalThis.runTerra :
  require(path.join(root, 'build', variant, 'simulation.js'));

async function startDart(files, save, host) {
  let memfs, hostError;
  const asyncHost = run => async (...args) => {
    try { return await run(...args); }
    catch (error) { hostError = error; throw error; }
  };
  try {
    const problem = await globalThis.runTerra(files, save, {
      ...host,
      read: asyncHost(() => host.read(memfs)),
      persist: asyncHost(host.persist),
      sleep: asyncHost(host.sleep),
      log(message) { if (!hostError) host.log(message); },
      inspect(read, replaceLayer) {
        memfs = {
          readFile(name, options) {
            const bytes = read(name);
            if (!bytes) throw Error('Missing file ' + name);
            return options?.encoding ? Buffer.from(bytes).toString(options.encoding) : bytes;
          },
          analyzePath(name) { return {exists: read(name) != null}; },
          writeFile(name, bytes) { replaceLayer(name, Buffer.from(bytes)); },
        };
      },
    });
    if (problem) throw hostError ?? new Error(problem);
  } catch (error) {
    throw hostError ?? error;
  }
  host.exit(0);
}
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
async function run({input, simulation = defaultSimulation, save = {}, data = path.join(root, 'terra'), init, persist = () => {},
                    exit = () => {}, music = () => {}, volume = () => {}, seed,
                    onFrame = () => {},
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
  if (!inputs && useDart) {
    // The source table lives outside the original game's archived art.
    files['art/animals.xml'] = fs.readFileSync(path.join(data, 'animals.xml'));
  }
  let frame = new Uint8Array(6000), cursor = -1;
  const host = {
    persist, poll, music, volume, fail, exit, sleep, log, seed,
    frame(bytes, position) {
      assert.equal(bytes.length, 6000);
      frame = bytes;
      cursor = position;
      onFrame(bytes, position);
    },
    read(memfs) {
      return input({text: frameText(frame), frame, cursor, memfs});
    },
  };
  if (useDart && simulation === globalThis.runTerra) return startDart(files, save, host);
  return start(simulation, files, save, host);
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
