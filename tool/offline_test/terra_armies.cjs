// Regression: older saves contained pointer addresses where two integer
// fields were expected. Recreate that layout in a copy of a fresh test save.
'use strict';
const fs = require('node:fs');
const assert = require('node:assert/strict');
const {play} = require('./terra_campaign.cjs');
const file = 'saveTV3.0.dat';
const names = fs.readFileSync('terra/art/Lobbies.txt','utf8').trim().split(/\r?\n/)
  .map(line => line.split(/\s+/)[0].replaceAll('_',' '));
const armies = [];
for (const line of fs.readFileSync('terra/art/Revolutionary_Armies.txt','utf8').split(/\r?\n/)) {
  if (line.startsWith('NewArmy ')) armies.push({name:line.slice(11), uses:[]});
  if (line.startsWith('Lobby ')) {
    const index = names.indexOf(line.slice(8).trim().replaceAll('_',' '));
    assert.ok(index >= 0);
    armies.at(-1).uses.push([index, {'+':1,'-':-1,'=':0}[line[6]]]);
  }
}
function check(files, simulateLegacy = false) {
  const bytes = Buffer.from(files[file]);
  let checked = 0;
  for (let i=0; i<armies.length; i++) {
    const {name, uses} = armies[i];
    const start = bytes.lastIndexOf(name);
    assert.ok(start >= 0, 'Army not saved: ' + name);
    const end = i === armies.length-1 ? bytes.length : bytes.lastIndexOf(armies[i+1].name);
    // Each army ends with nineteen alignments, strength and map coverage.
    const countOffset = end - 21 * 4 - uses.length * 8 - 4;
    assert.ok(countOffset > start);
    assert.equal(bytes.readInt32LE(countOffset), uses.length, name);
    for (let j=0; j<uses.length; j++) {
      const offset = countOffset + 4 + j*8;
      if (simulateLegacy) {
        bytes.writeInt32LE(17357800 + j*32,offset);
        bytes.writeInt32LE(17357832 + j*32,offset+4);
      } else {
        const use = [bytes.readInt32LE(offset), bytes.readInt32LE(offset+4)];
        assert.deepEqual(use, uses[j], name);
      }
      checked++;
    }
  }
  assert.ok(checked >= 6);
  return {...files, [file]:bytes};
}
async function main() {
  const fresh = await play({steps:0, war:'d'});
  const normal = check(fresh.files);
  const old = check(normal,true);
  const reload = async save => play({steps:1, first:false, save});
  const loaded = await reload(normal);
  const repaired = await reload(old);
  check(loaded.files);
  check(repaired.files);
  assert.equal(loaded.last, repaired.last);
  assert.deepEqual(Buffer.from(loaded.files[file]).subarray(4,20),
    Buffer.from(repaired.files[file]).subarray(4,20), 'Repair consumed campaign randomness');
  const captured = process.argv[2] ? fs.readFileSync(process.argv[2]) :
    require('node:zlib').gunzipSync(fs.readFileSync(__dirname + '/fixtures/civil-war-original.dat.gz'));
  const previous = await reload({[file]:captured});
  check(previous.files);
  console.log('PASS',armies.length,'civil war armies. Fresh, restored and legacy associations agree.');
}
main().catch(e => { console.error(e); process.exitCode = 1; });
