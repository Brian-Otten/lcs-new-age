// Exercise the version 40705 movie and civil-war records in disposable saves.
'use strict';
const assert = require('node:assert/strict');
const {play} = require('./terra_campaign.cjs');
const slot = 'saveTV3.0.dat';
const saveWith = (files, bytes) => ({...files, [slot]:bytes});
const resume = (save, steps = 0) => play({save, first:false, steps});

async function actorName(files) {
  const bytes = Buffer.from(files[slot]);
  // The initial campaign has no actors. Insert one name with the nonzero
  // tail left by older versions, followed by its seven integer fields.
  const count = bytes.lastIndexOf('American Civil Liberties Union\0') - 8;
  assert.ok(count > 0);
  assert.equal(bytes.readInt32LE(count), 0);
  const actor = Buffer.alloc(40 + 7 * 4);
  actor.fill(65, 0, 40);
  actor.write('Sample Actor\0');
  actor.writeInt32LE(1, 40 + 3 * 4);
  actor.writeInt32LE(-1, 40 + 6 * 4);
  const input = Buffer.concat([bytes.subarray(0, count + 4), actor, bytes.subarray(count + 4)]);
  input.writeInt32LE(1, count);
  const result = await resume(saveWith(files, input));
  const expected = Buffer.from(actor);
  expected.fill(0, 'Sample Actor'.length, 40);
  const output = Buffer.from(result.files[slot]);
  const name = output.lastIndexOf('American Civil Liberties Union\0') - 4 - actor.length;
  assert.deepEqual(output.subarray(name, name + actor.length), expected);
  console.log('PASS saved movie name, zero padding and all seven actor fields.');
}

async function battleReport(files) {
  const february = await resume(files, 31);
  assert.equal(february.days, 31);
  const original = Buffer.from(february.files[slot]);
  // The first active stock army opens the first monthly battle. Each report
  // has 41 bytes of scalar fields followed by three 100-byte text fields.
  const attacker = original.indexOf('United States Army\0');
  const start = attacker - 141;
  assert.ok(start > 0);
  assert.equal(original.readInt16LE(start), 38); // NEWSSTORY_CIVILWAR_BATTLE
  const legacy = Buffer.from(original);
  for (const [from,to] of [[2,4], [12,14], [18,30], [31,141]]) {
    assert.ok(original.subarray(start+from,start+to).every(byte => byte === 0));
    legacy.fill(65,start+from,start+to);
  }
  for (const offset of [attacker,attacker+100]) {
    const end = original.indexOf(0,offset);
    assert.ok(end > offset && end < offset+100);
    assert.ok(original.subarray(end,offset+100).every(byte => byte === 0));
    legacy.fill(65,end+1,offset+100);
  }
  const clean = await resume(february.files);
  const repaired = await resume(saveWith(february.files,legacy));
  assert.ok(Buffer.from(clean.files[slot]).equals(Buffer.from(repaired.files[slot])));
  const published = await resume(repaired.files,1);
  assert.match(published.last, /Feb\. 2, 2009/);
  console.log('PASS pending civil-war report, legacy padding repair and publication.');
}

async function finalArmy(files) {
  const bytes = Buffer.from(files[slot]);
  const count = bytes.lastIndexOf('United States Army\0') - 4;
  const end = bytes.lastIndexOf('American Military Security, Inc.\0');
  assert.ok(count > 0 && end > count);
  assert.equal(bytes.readInt32LE(count), 12);
  bytes.writeInt32LE(1, count);
  assert.ok(bytes.readInt32LE(end-4) > 0 && bytes.readInt32LE(end-8) > 0);
  const done = new Error('Reached the supplied end-of-war announcement');
  await assert.rejects(play({
    save:saveWith(files,bytes.subarray(0,end)), first:false, steps:32,
    onPrompt({text}) {
      if (/The game is over - the player|The civil war has ended/.test(text)) throw done;
    },
  }), error => error === done);
  console.log('PASS a single surviving army reaches the original end-of-war message.');
}

async function main() {
  const {files} = await play({steps:0,advanced:'d',war:'d'});
  await actorName(files);
  await battleReport(files);
  await finalArmy(files);
}
main().catch(error => { console.error(error); process.exitCode = 1; });
