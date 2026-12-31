'use strict';
importScripts('simulation.js', 'session.js', 'storage.js');

const pending = [];
let reader, storage, stopped = false;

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
  if (stopped || data?.type !== 'key' || !Number.isInteger(data.key)) return;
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
  storage = await TerraStorage.open(manifest.profile);
  const [files, restored] = await Promise.all([loadFiles(manifest), storage.load()]);
  await TerraSession.start(createTerra, files, restored, {
    frame(bytes, position) {
      self.postMessage({type:'frame', bytes, position}, [bytes.buffer]);
    },
    music: path => post('music', path),
    volume: value => post('volume', value),
    poll: () => pending.shift() ?? -1,
    sleep: ms => new Promise(resolve => setTimeout(resolve, ms)),
    persist: files => storage.write(files),
    read() {
      if (pending.length) return pending.shift();
      return new Promise(resolve => { reader = resolve; });
    },
    fail: fatal, log: message => console.warn(message),
    exit(code) {
      if (code !== 0) return fatal('Game exited with status ' + code);
      stopped = true;
      storage.close();
      post('exit');
      self.close();
    },
  });
}
main().catch(fatal);
