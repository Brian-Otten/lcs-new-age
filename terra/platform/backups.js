'use strict';
(function () {
  const ui = id => document.getElementById(id);
  const {save, inspect, verify} = TerraStorage;
  let storage, profile, record, proposal;
  const format = 'Terra Vitae 3.0.2 backup v1';
  function message(text, error = false) {
    ui('status').classList.toggle('problem', error);
    ui('status').textContent = text;
  }
  function report(error) { message(error?.message ?? String(error), true); }
  function encode(bytes) {
    let binary = '';
    for (let i=0; i<bytes.length; i+=16384) {
      binary += String.fromCharCode(...bytes.subarray(i, i+16384));
    }
    return btoa(binary);
  }
  function decode(text) {
    if (typeof text !== 'string') throw Error('Invalid backup data.');
    const binary = atob(text);
    const bytes = new Uint8Array(binary.length);
    for (let i=0; i<binary.length; i++) bytes[i] = binary.charCodeAt(i);
    return bytes;
  }
  function mapFiles(files, fn) {
    return Object.fromEntries(Object.entries(files).map(([name,value]) => [name,fn(value)]));
  }
  function date(files) {
    const {day, month, year} = inspect(files[save]);
    return new Date(year, month - 1, day).toLocaleDateString('en-US',
      {month:'long',day:'numeric',year:'numeric'});
  }
  function download(name, data, type) {
    const link = document.createElement('a');
    link.href = URL.createObjectURL(new Blob([data], {type}));
    link.download = name;
    link.click();
    setTimeout(() => URL.revokeObjectURL(link.href), 5000);
  }
  function cancel() {
    proposal = null;
    ui('review').hidden = true;
    ui('file').value = '';
  }
  async function refresh() {
    cancel();
    ui('export').disabled = ui('record').disabled = ui('recover').hidden = true;
    record = await storage.read();
    ui('choose').disabled = false;
    try {
      const current = record.current;
      const files = current || record.revision ? await verify(current) : {};
      if (files[save]) {
        ui('summary').textContent = date(files) + ' · Saved ' + new Date(current.time).toLocaleString();
        ui('export').disabled = false;
      } else {
        ui('summary').textContent = 'No active campaign in this browser profile.';
      }
      ui('record').disabled = !files['TVRecord.txt']?.length;
    } catch (reason) {
      ui('summary').textContent = 'Unable to verify the current save. The stored files have been left in place.';
      report(reason);
      if (record.previous?.files?.[save]) {
        await verify(record.previous);
        ui('recover').hidden = false;
      }
    }
  }
  function review(files, recovery) {
    if (!files[save]) throw Error('This backup has no active campaign.');
    ui('incoming').textContent = 'Restore the campaign from ' + date(files) + '?';
    proposal = {files, recovery};
    ui('review').hidden = false;
    message('');
  }
  ui('export').onclick = () => {
    const {files,hashes,time} = record.current;
    const wrapped = {format, profile, files:mapFiles(files,encode), hashes, time};
    download('terra-' + profile + '-' + time + '.tvsave', JSON.stringify(wrapped), 'application/json');
  };
  ui('record').onclick = () => download('TVRecord.txt',record.current.files['TVRecord.txt'],'text/plain');
  ui('choose').onclick = () => { cancel(); ui('file').click(); };
  ui('file').onchange = async () => {
    const item = ui('file').files[0];
    if (!item) return;
    cancel();
    try {
      if (item.size > 128*1024*1024) throw Error('This file exceeds the backup size limit.');
      const entry = JSON.parse(await item.text());
      if (entry?.format !== format) throw Error('Choose a Terra Vitae .tvsave backup.');
      if (entry.profile !== profile) throw Error('This backup belongs to a different mod pack.');
      const files = mapFiles(entry.files, decode);
      await verify({files,hashes:entry.hashes});
      review(files,false);
    } catch (reason) {
      report(reason instanceof SyntaxError ? Error('The selected file is not a readable backup.') : reason);
    }
  };
  ui('recover').onclick = () => review(record.previous.files,true);
  ui('cancel').onclick = cancel;
  ui('confirm').onclick = async () => {
    if (!proposal) return;
    const {files,recovery} = proposal;
    cancel();
    ui('choose').disabled = true;
    try {
      await storage.write(files,{recovery});
      await refresh();
      message('Campaign restored. Return to the game to continue.');
    } catch (reason) {
      report(reason);
      ui('choose').disabled = false;
    }
  };
  async function init() {
    const response = await fetch('terra/content.json');
    if (!response.ok) throw Error('This edition could not be identified.');
    profile = (await response.json()).profile;
    ui('profile').textContent = profile;
    storage = await TerraStorage.open(profile);
    await refresh();
  }
  init().catch(report);
})();
