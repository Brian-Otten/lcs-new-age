// Isolate each installed pack. The active slot, revision and last good copy
// move together in one IndexedDB transaction. Dart owns the save format.
'use strict';
(function (root) {
  const name = 'lcs_terra_vitae_302';
  const save = 'saveTV3.0.dat';
  const allowed = [save, 'score.dat', 'TVRecord.txt'];
  const conflict = 'Another window has updated this campaign. Reload before continuing.';
  const damage = 'The saved campaign did not pass its integrity check. Open the backup manager to recover it.';
  const digest = async data => Array.from(
    new Uint8Array(await crypto.subtle.digest('SHA-256', data)),
    n => n.toString(16).padStart(2, '0')).join('');

  function inspect(bytes) {
    if (!(bytes instanceof Uint8Array) || bytes.length < 1024) throw Error(damage);
    const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
    const integer = offset => view.getInt32(offset, true);
    // version + 4 unsigned 32-bit RNG words + five short options
    const day = integer(30), month = integer(34), year = integer(38);
    if (integer(0) !== 40705 || year < 2009 || year > 9999 ||
        month < 1 || month > 12 || day < 1 ||
        day > new Date(Date.UTC(year, month, 0)).getUTCDate()) throw Error(damage);
    return {day, month, year};
  }
  async function snapshot(files) {
    const hashes = {};
    for (const [file, bytes] of Object.entries(files)) {
      if (!allowed.includes(file) || !(bytes instanceof Uint8Array)) throw Error(damage);
      if (file === save) inspect(bytes);
      hashes[file] = await digest(bytes);
    }
    return {files, hashes, time: Date.now()};
  }
  async function verify(entry) {
    if (!entry?.files || !entry.hashes) throw Error(damage);
    const checked = await snapshot(entry.files);
    for (const key of new Set([...Object.keys(entry.hashes), ...Object.keys(checked.hashes)])) {
      if (checked.hashes[key] !== entry.hashes[key]) throw Error(damage);
    }
    return entry.files;
  }

  function open(profile) {
    if (!/^[a-z][a-z0-9_-]{0,47}$/.test(profile)) throw Error('Invalid pack ID.');
    return new Promise((resolve, reject) => {
      const request = indexedDB.open(name, 1);
      request.onupgradeneeded = () => request.result.createObjectStore('campaigns');
      request.onerror = () => reject(request.error);
      request.onblocked = () => reject(Error('Close other Terra Vitae windows and reload.'));
      request.onsuccess = () => {
        const db = request.result;
        db.onversionchange = () => db.close();
        let revision;

        function read() {
          return new Promise((ok, fail) => {
            const tx = db.transaction('campaigns', 'readonly');
            const get = tx.objectStore('campaigns').get(profile);
            tx.onabort = () => fail(tx.error);
            tx.oncomplete = () => {
              const record = get.result ?? {revision: 0};
              revision = record.revision;
              ok(record);
            };
          });
        }
        async function load() {
          const record = await read();
          if (!record.current && record.revision === 0) return {};
          return verify(record.current);
        }
        async function write(files, options = {}) {
          const current = await snapshot(files);
          return new Promise((ok, fail) => {
            const tx = db.transaction('campaigns', 'readwrite');
            const table = tx.objectStore('campaigns');
            const get = table.get(profile);
            let mismatch = false;
            get.onsuccess = () => {
              const existing = get.result ?? {revision:0};
              if (existing.revision !== revision) {
                mismatch = true;
                tx.abort();
                return;
              }
              // A game-initiated deletion (loss, victory) also retires the
              // automatic fallback. It must not revive the ended campaign.
              const previous = files[save] ?
                (options.recovery ? existing.previous : existing.current) : undefined;
              table.put({current, previous, revision:revision + 1}, profile);
            };
            tx.onabort = () => fail(mismatch ? Error(conflict) : tx.error);
            tx.oncomplete = () => { revision++; ok(revision); };
          });
        }
        resolve({read, load, write, close: () => db.close()});
      };
    });
  }
  // Both the backup page and an interrupted checkpoint use this exact format.
  function backup(profile, {files, hashes, time}) {
    const encoded = {};
    for (const [file, bytes] of Object.entries(files)) {
      let binary = '';
      for (let i=0; i<bytes.length; i+=16384) {
        binary += String.fromCharCode(...bytes.subarray(i, i+16384));
      }
      encoded[file] = btoa(binary);
    }
    return JSON.stringify({format:'Terra Vitae 3.0.2 backup v1', profile, files:encoded, hashes, time});
  }
  root.TerraStorage = {open, save, name, inspect, digest, snapshot, verify, backup};
})(globalThis);
