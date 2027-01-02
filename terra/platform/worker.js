'use strict';
importScripts('simulation.js', 'storage.js');

const pending = [];
let reader, storage, retry, stopped = false;
let frameId = 0;
let cancelableWait = false;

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
    if (data.frameId !== frameId) return;
    // The progress frame polls for Escape between days without a reader.
    if (!reader && !(cancelableWait && data.key === 27)) return;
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
  const pack = await TerraStorage.activePack(manifest);
  storage = await TerraStorage.open(pack.profile);
  const [files, restored] = await Promise.all([loadFiles(manifest), storage.load()]);
  for (const patch of pack.active) files[patch.path] = patch.bytes;
  let newCampaign, founder;
  const bridge = {
    hasArchives: await storage.hasArchives(),
    preferences: await storage.preferences() ?? '{}',
    modCount: pack.entries?.filter(item => item.enabled).length ?? 0,
    titleAction(name, value) {
      if (name === 'new') newCampaign = {archive:true, label:value};
      else if (name === 'founder') founder = value;
      else post('title', {name, value});
    },
    async savePreferences(json) {
      try {
        await storage.setPreferences(json);
        bridge.preferences = json;
        return true;
      } catch {
        return false;
      }
    },
    frame(bytes, position, choices) {
      cancelableWait = choices?.[23 * 80 + 1] === 27;
      self.postMessage({type:'frame', bytes, position, choices, frameId:++frameId}, [bytes.buffer]);
    },
    music: path => post('music', path),
    volume: value => post('volume', value),
    poll: () => pending.shift() ?? -1,
    sleep: ms => new Promise(resolve => setTimeout(resolve, ms)),
    async persist(files) {
      // Creating a fresh record on the name screen is not a playable save.
      // Leave the active slot alone until the new campaign can be loaded.
      if (newCampaign && !files[TerraStorage.save]) return;
      // Keep this exact checkpoint suspended. Never reload the slot here:
      // a stale writer must not acquire another window's newer revision.
      for (;;) {
        try {
          const revision = await storage.write(files, {...newCampaign, founder});
          newCampaign = null;
          if (retry) {
            retry = null;
            post('saved');
          }
          return revision;
        } catch (reason) {
          pending.length = 0;
          const snapshot = await TerraStorage.snapshot(files);
          const backup = files[TerraStorage.save] ? TerraStorage.backup(pack.profile,snapshot) : null;
          post('saveFailure', {message:reason.message, profile:pack.profile, backup});
          await new Promise(resolve => { retry = resolve; });
        }
      }
    },
    async read() {
      if (pending.length) return pending.shift();
      return new Promise(resolve => { reader = resolve; });
    },
    log: message => console.warn(message),
  };
  const problem = await runTerra(files, restored, bridge);
  if (problem) throw Error(problem);
  stopped = true;
  storage.close();
  post('exit');
  self.close();
}
main().catch(fatal);
