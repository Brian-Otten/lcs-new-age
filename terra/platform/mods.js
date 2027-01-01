'use strict';
const ui = id => document.getElementById(id);
const tables = ['armors', 'clips', 'creatures', 'loot', 'masks', 'vehicles', 'weapons', 'animals'];
let manifest, storage, entries;
const report = error => {
  ui('status').classList.add('problem');
  ui('status').textContent = error.message;
};
function parse(text) {
  if (/<!DOCTYPE/i.test(text)) throw Error('Use plain XML without a document type.');
  const doc = new DOMParser().parseFromString(text, 'application/xml');
  if (doc.querySelector('parsererror') || !tables.includes(doc.documentElement.tagName)) {
    throw Error('Expected a Terra Vitae XML table or patch.');
  }
  return doc.documentElement;
}

// Preserve numeric record IDs and replace each complete child group in place,
// just as the pack installer does in tool/terra_content.py.
function patch(table, changes) {
  const records = new Map([...table.children].map(node => [node.getAttribute('idname'), node]));
  const known = new Set([...table.children].flatMap(node => [...node.children].map(v => v.tagName)));
  const seen = new Set();
  for (const edit of changes.children) {
    if (edit.tagName === 'default' && changes.tagName === 'masks') continue;
    const id = edit.getAttribute('idname');
    const target = records.get(id);
    if (!id || !target || target.tagName !== edit.tagName || seen.has(id) || !edit.childElementCount) {
      throw Error('Unknown, empty or repeated record ' + (id || edit.tagName));
    }
    seen.add(id);
    const fields = [...edit.children];
    for (const tag of new Set(fields.map(field => field.tagName))) {
      if (!known.has(tag)) throw Error('Unknown field ' + tag + ' in ' + id);
      const old = [...target.children].filter(field => field.tagName === tag);
      const next = fields.filter(field => field.tagName === tag).map(node => node.cloneNode(true));
      if (old.length) old[0].before(...next);
      else target.append(...next);
      old.forEach(field => field.remove());
    }
  }
  if (!seen.size) throw Error('This patch has no records.');
}
async function compile(library) {
  const active = [];
  const edits = library.filter(item => item.enabled).map(item => parse(item.xml));
  for (const name of tables) {
    const changes = edits.filter(root => root.tagName === name);
    if (!changes.length) continue;
    const path = 'art/' + name + '.xml';
    const base = manifest.files[path];
    const raw = new Uint8Array(await (await fetch('terra/' + path)).arrayBuffer());
    if (await TerraStorage.digest(raw) !== base) throw Error('Table changed. Reload this page.');
    const table = parse(new TextDecoder().decode(raw));
    for (const change of changes) patch(table, change);
    const bytes = new TextEncoder().encode(new XMLSerializer().serializeToString(table));
    active.push({path, base, bytes, digest:await TerraStorage.digest(bytes)});
  }
  const key = [manifest.profile, ...active.map(change => change.digest)].join('/');
  const profile = 'xml_' + (await TerraStorage.digest(new TextEncoder().encode(key))).slice(0, 32);
  return {profile, active, entries:library};
}
function draw() {
  const list = ui('library');
  list.replaceChildren();
  if (!entries.length) list.textContent = 'No patches imported.';
  for (const item of entries) {
    const row = document.createElement('div');
    row.className = 'row actions';
    const label = document.createElement('label');
    const toggle = document.createElement('input');
    toggle.type = 'checkbox';
    toggle.checked = item.enabled;
    toggle.onchange = () => { item.enabled = toggle.checked; };
    label.append(toggle, ' ' + item.name);
    const download = document.createElement('a');
    download.download = item.name;
    download.href = 'data:application/xml;charset=utf-8,' + encodeURIComponent(item.xml);
    download.textContent = 'Export';
    row.append(label, download);
    list.append(row);
  }
  ui('disable').disabled = entries.length === 0;
}
async function add(items) {
  const next = entries.slice();
  for (const item of items) {
    const existing = next.find(e => e.xml === item.xml);
    if (existing) next[next.indexOf(existing)] = {...item, enabled:true};
    else next.push({...item, enabled:true});
  }
  await compile(next);
  entries = next;
  ui('status').textContent = 'Choose Apply and return to save your changes.';
  ui('status').classList.remove('problem');
  draw();
}
async function init() {
  manifest = await (await fetch('terra/content.json')).json();
  storage = await TerraStorage.open(manifest.profile);
  entries = (await storage.mods())?.entries ?? [];
  ui('profile').textContent = manifest.profile;
  for (const table of tables) {
    const link = document.createElement('a');
    link.download = table + '.xml';
    link.href = 'terra/art/' + link.download;
    link.textContent = table;
    ui('tables').append(link);
  }
  draw();
  ui('apply').disabled = ui('choose').disabled = ui('sample').disabled = false;
}
ui('apply').onclick = async () => {
  try {
    await storage.setMods(await compile(entries));
    location.assign('./');
  } catch (error) { report(error); }
};
ui('disable').onclick = () => { entries.forEach(e => e.enabled = false); draw(); };
ui('choose').onclick = () => ui('files').click();
ui('files').onchange = async () => {
  try {
    const files = [...ui('files').files];
    if (files.some(file => file.size > 2 * 1024 * 1024)) throw Error('Use XML files under 2 MB.');
    await add(await Promise.all(files.map(async file => ({name:file.name, xml:await file.text()}))));
  } catch (error) { report(error); }
  ui('files').value = '';
};
ui('sample').onclick = () => add([{
  name:'Speedloader label.xml',
  xml:'<clips><cliptype idname="CLIP_38"><name>Six-shot Speedloader</name></cliptype></clips>',
}]).catch(report);
document.addEventListener('keydown', event => {
  if (event.key === 'Escape') location.assign('./');
  if (event.key.toLowerCase() === 'i') ui('choose').click();
  if (event.key.toLowerCase() === 's') ui('sample').click();
});
init().catch(report);
