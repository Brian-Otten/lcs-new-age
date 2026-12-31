// Replay the original 40-byte name, 20-byte short label, type, city layout.
// The longest stock surname could spill past the label into both type and city.
'use strict';
const assert = require('node:assert/strict');
const {play} = require('./terra_campaign.cjs');
const {run} = require('../terra_console.cjs');
const slot = 'saveTV3.0.dat';

function locate(bytes, form) {
  const end = bytes.indexOf(' ' + form + '\0');
  assert.ok(end >= 0, 'No original ' + form);
  const start = bytes.lastIndexOf(0, end) + 1;
  assert.ok(start > 100 && end - start <= 20);
  return start;
}

function prepare(input, form, surname, suffix, overflow) {
  const bytes = Buffer.from(input);
  const start = locate(bytes, form);
  const name = surname + ' ' + form;
  const label = surname + ' ' + suffix;
  const type = bytes[start+60];
  const city = bytes.readInt32LE(start+61);
  const parent = bytes.readInt32LE(start+69);
  assert.ok(parent >= 0);
  assert.ok(name.length < 40 && label.length >= 20);
  bytes.fill(0, start, start+60);
  bytes.write(name, start, 'latin1');
  bytes.write(label.slice(0,overflow ? 20 : 19), start+40, 'latin1');
  if (overflow) {
    bytes[start+60] = label.length === 20 ? 0 : label.charCodeAt(20);
    if (label.length === 24) bytes[start+61] = 0;
  }
  return {bytes, type, city, name, label};
}

async function main() {
  const {files} = await play({steps:0});
  let tested = 0;
  for (const [form, surname, suffix] of [
    ['Condominiums','Kaltenbrunner','Condos'],
    ['Condominiums','Muskhelishvili','Condos'],
    ['Condominiums','Saxe-Coburg-Gotha','Condos'],
    ['Apartments','Saxe-Coburg-Gotha','Apts'],
  ]) {
    const resume = data => play({steps:0, first:false, save:{...files,[slot]:data}});
    const valid = prepare(files[slot],form,surname,suffix,false);
    const broken = prepare(files[slot],form,surname,suffix,true);
    const normal = await resume(valid.bytes);
    const repaired = await resume(broken.bytes);
    assert.equal(repaired.initial,normal.initial);
    const result = Buffer.from(repaired.files[slot]);
    const field = locate(result,form);
    assert.equal(result.toString('latin1',field,field+valid.name.length),valid.name);
    assert.equal(result.toString('latin1',field+40,field+59),valid.label.slice(0,19));
    assert.equal(result[field+59],0);
    assert.equal(result[field+60],valid.type);
    assert.equal(result.readInt32LE(field+61),valid.city);
    assert.deepEqual(result.subarray(4,20),Buffer.from(normal.files[slot]).subarray(4,20));
    const resumed = await resume(result);
    assert.equal(resumed.initial,normal.initial);
    tested++;
  }
  const invalid = Buffer.from(files[slot]);
  invalid[locate(invalid,'Apartments') + 60] = 127;
  let writes = 0;
  await assert.rejects(run({
    save:{...files,[slot]:invalid},
    input(){assert.fail('Loaded a location without a valid site type');},
    persist(){writes++;},
  }), /Invalid location type/);
  assert.equal(writes,0);
  console.log('PASS',tested,'long residence labels, type and city recovery, RNG, reload and invalid site rejection.');
}
main().catch(e => { console.error(e); process.exitCode = 1; });
