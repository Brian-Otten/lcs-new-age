'use strict';
importScripts('simulation.js', 'storage.js');

const pending = [];
let reader, storage, retry, stopped = false;
let frameId = 0;

function post(type, data) {
  self.postMessage({type, data});
}
function fatal(reason) {
  if (stopped) return;
  stopped = true;
  const message = reason?.message ?? String(reason);
  post('error', message);
  storage?.close();
  self.close();
}
self.onunhandledrejection = event => {
  event.preventDefault();
  fatal(event.reason);
};
self.onmessage = ({data}) => {
  if (retry) {
    if (data?.type === 'retry') retry();
    return;
  }
  // A second click must never queue a command for the next prompt.
  if (data?.type === 'click') {
    if (!reader || data.frameId !== frameId) return;
  } else if (data?.type !== 'key') return;
  if (stopped || !Number.isInteger(data.key)) return;
  if (reader) {
    const next = reader;
    reader = null;
    next(data.key);
  } else if (pending.length < 256 && (!data.repeat || !pending.length)) {
    pending.push(data.key);
  }
};

async function fetchFile(path) {
  const response = await fetch(path);
  if (!response.ok) throw Error('Could not load ' + path + ' (' + response.status + ')');
  return response;
}
async function loadFiles(manifest) {
  const entries = await Promise.all(Object.entries(manifest.files).map(async ([name, hash]) => {
    const bytes = new Uint8Array(await (await fetchFile(name)).arrayBuffer());
    if (await TerraStorage.digest(bytes) !== hash) {
      throw Error('Data mismatch in ' + name + '. Reload after the update finishes.');
    }
    return [name, bytes];
  }));
  return Object.fromEntries(entries);
}
async function main() {
  const manifest = await (await fetchFile('content.json')).json();
  if (manifest.simulation !== 'dart' || typeof runTerra !== 'function') {
    throw Error('Game files from different versions were loaded. Reload after the update finishes.');
  }
  storage = await TerraStorage.open(manifest.profile);
  const [files, restored] = await Promise.all([loadFiles(manifest), storage.load()]);
  const problem = await runTerra(files, restored, {
    frame(bytes, position, choices) {
      self.postMessage({type:'frame', bytes, position, choices, frameId:++frameId}, [bytes.buffer]);
    },
    music: path => post('music', path),
    volume: value => post('volume', value),
    poll: () => pending.shift() ?? -1,
    sleep: ms => new Promise(resolve => setTimeout(resolve, ms)),
    async persist(files) {
      // Keep this exact checkpoint suspended. Never reload the slot here:
      // a stale writer must not acquire another window's newer revision.
      for (;;) {
        try {
          const revision = await storage.write(files);
          if (retry) {
            retry = null;
            post('saved');
          }
          return revision;
        } catch (reason) {
          pending.length = 0;
          const snapshot = await TerraStorage.snapshot(files);
          const backup = files[TerraStorage.save] ? TerraStorage.backup(manifest.profile,snapshot) : null;
          post('saveFailure', {message:reason.message, profile:manifest.profile, backup});
          await new Promise(resolve => { retry = resolve; });
        }
      }
    },
    async read() {
      if (pending.length) return pending.shift();
      return new Promise(resolve => { reader = resolve; });
    },
    log: message => console.warn(message),
  });
  if (problem) throw Error(problem);
  stopped = true;
  storage.close();
  post('exit');
  self.close();
}
main().catch(fatal);
