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
  function fileAction(action) {
    return () => {
      try { action(); } catch (reason) { report(reason); }
    };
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
    ui('damaged').hidden = true;
    ui('export').disabled = ui('record').disabled = ui('recover').hidden = true;
    record = await storage.read();
    const archives = await storage.archives();
    ui('others').hidden = !archives.length;
    ui('archives').replaceChildren();
    for (const {id, label, snapshot} of archives.reverse()) {
      const row = document.createElement('div');
      row.className = 'row actions';
      const name = document.createElement('span');
      name.textContent = (label || 'Campaign') + ' · ' + date(snapshot.files) +
        ' · ' + new Date(snapshot.time).toLocaleString();
      const load = document.createElement('button');
      load.textContent = 'Load';
      load.onclick = async () => {
        load.disabled = true;
        try {
          const files = await verify(snapshot);
          await storage.write(files, {archive:true, load:id, founder:label});
          location.assign('./');
        } catch (reason) { report(reason); load.disabled = false; }
      };
      const exportButton = document.createElement('button');
      exportButton.textContent = 'Download';
      exportButton.onclick = async () => {
        try {
          await verify(snapshot);
          download('terra-' + profile + '-' + snapshot.time + '.tvsave',
            TerraStorage.backup(profile, snapshot), 'application/json');
        } catch (reason) { report(reason); }
      };
      row.append(name, load, exportButton);
      ui('archives').append(row);
    }
    ui('choose').disabled = false;
    try {
      const current = record.current;
      const files = current || record.revision ? await verify(current) : {};
      if (files[save]) {
        ui('summary').textContent = (record.label ? record.label + ' · ' : '') +
          date(files) + ' · Saved ' + new Date(current.time).toLocaleString();
        ui('export').disabled = false;
      } else {
        ui('summary').textContent = 'No active campaign in this browser profile.';
      }
      ui('record').disabled = !files['TVRecord.txt']?.length;
    } catch (reason) {
      ui('summary').textContent = 'Unable to verify the current save. The stored files have been left in place.';
      // Preserve the original bytes for manual repair without labeling an
      // unverified slot as a restorable .tvsave or recalculating its hashes.
      if (currentBytes() instanceof Uint8Array) {
        ui('damaged').hidden = false;
        ui('summary').textContent += ' The raw .dat file is for manual repair only.';
      }
      report(reason);
      if (record.previous?.files?.[save]) {
        await verify(record.previous);
        ui('recover').hidden = false;
      }
    }
  }
  function currentBytes() { return record.current?.files?.[save]; }
  ui('damaged').onclick = fileAction(() => download('terra-' + profile + '-damaged.dat',
    currentBytes(), 'application/octet-stream'));
  function review(files, recovery) {
    if (!files[save]) throw Error('This backup has no active campaign.');
    ui('incoming').textContent = 'Restore the campaign from ' + date(files) + '?';
    proposal = {files, recovery};
    ui('review').hidden = false;
    message('');
  }
  ui('export').onclick = fileAction(() => {
    download('terra-' + profile + '-' + record.current.time + '.tvsave',
      TerraStorage.backup(profile,record.current), 'application/json');
  });
  ui('record').onclick = fileAction(() => download('TVRecord.txt',record.current.files['TVRecord.txt'],'text/plain'));
  ui('choose').onclick = fileAction(() => { cancel(); ui('file').click(); });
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
  document.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !proposal) return;
    event.preventDefault();
    const trigger = proposal.recovery ? 'recover' : 'choose';
    cancel();
    ui(trigger).focus();
  });
  ui('confirm').onclick = async () => {
    if (!proposal) return;
    const {files,recovery} = proposal;
    cancel();
    ui('choose').disabled = true;
    try {
      await storage.write(files,{recovery, archive:!recovery && !ui('export').disabled});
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
    profile = (await TerraStorage.activePack(await response.json())).profile;
    ui('profile').textContent = profile;
    storage = await TerraStorage.open(profile);
    await refresh();
    if (new URLSearchParams(location.search).has('import')) {
      document.title = 'Import a Save · Terra Vitae';
      ui('choose').focus();
    }
  }
  document.addEventListener('keydown', event => {
    if (event.key === 'Escape' && !event.defaultPrevented && !proposal) location.assign('./');
  });
  init().catch(report);
})();
