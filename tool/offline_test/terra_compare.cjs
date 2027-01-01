// Compare the Dart campaign with a previously built C++ reference.
// Keep simulation.js beside its matching simulation.wasm in the reference folder.
// Each comparison starts from exactly one save produced by the reference.
'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {createHash} = require('node:crypto');
const {play} = require('./terra_campaign.cjs');
const slot = 'saveTV3.0.dat';
const digest = data => createHash('sha256').update(data).digest('hex');
const lobbyNames = fs.readFileSync(path.join(__dirname, '../../terra/art/Lobbies.txt'), 'utf8')
  .trim().split(/\r?\n/).map(line => line.split(/\s+/)[0].replaceAll('_', ' '));

// The first lobby follows the lobby count. All lobby state, difficulty
// counters and civil-war armies follow it through the end of a 40705 save.
function savedPolitics(bytes) {
  const first = bytes.lastIndexOf(lobbyNames[0] + '\0');
  assert.ok(first >= 4, 'Missing the first stock lobby');
  assert.equal(bytes.readInt32LE(first - 4), lobbyNames.length, 'Saved lobby count');
  return digest(bytes.subarray(first - 4));
}

async function replay(simulation, save, steps) {
  const traces = [], music = [];
  const result = await play({simulation, first:false, save, steps,
    onMusic(name) { music.push(name); },
    onPrompt({frame,cursor,text}) {
      // The C++ release has the former title. Compare the resumed campaign.
      if (!/Liberal Crime Squad - Terra Vitae mod|LIBERAL CRIME SQUAD: TERRA VITAE/.test(text)) {
        traces.push([digest(frame),cursor,text.split('\n')[0]]);
      }
    },
  });
  const bytes = Buffer.from(result.files[slot]);
  return {
    traces,
    files:result.files,
    rng:bytes.subarray(4,20).toString('hex'),
    header:result.last,
    waits:result.days,
    music,
    politics:savedPolitics(bytes),
    record:digest(result.files['TVRecord.txt']),
    save:digest(bytes),
  };
}

async function main() {
  assert.ok(process.argv[2], 'Pass the directory of a previously built simulation');
  const reference = require(path.resolve(process.argv[2], 'simulation.js'));
  const count = Number(process.argv[3] ?? '65');
  assert.ok(Number.isInteger(count) && count > 0);
  for (const [label,settings] of [
    ['one city',{}],
    ['national, civil war',{advanced:'d', war:'d'}],
    ['multiple members',{advanced:'d', choice:'b'}],
  ]) {
    const {files} = await play({steps:0,simulation:reference,...settings});
    const before = await replay(reference,files,count);
    const after = await replay(undefined,files,count);
    assert.equal(after.traces.length,before.traces.length,label+' prompt count');
    for (let i=0;i<before.traces.length;i++) {
      assert.deepEqual(after.traces[i],before.traces[i],label+' prompt '+i);
    }
    assert.equal(after.header,before.header);
    assert.equal(after.waits,before.waits);
    assert.deepEqual(after.music,before.music);
    assert.equal(after.politics,before.politics,label+' lobby and army state');
    assert.equal(after.record,before.record,label+' monthly record');
    assert.equal(after.rng,before.rng,label+' random stream');
    // Historical versions can differ in unused bytes of fixed-size names.
    // Use --exact to check all bytes against a matching release baseline.
    if (process.argv.includes('--exact')) assert.equal(after.save,before.save,label+' entire save');
    // Load both results through the current writer. This compares every
    // byte after the same field padding and legacy repairs have been applied.
    const restored = await replay(undefined,before.files,0);
    const current = await replay(undefined,after.files,0);
    assert.deepEqual(restored.traces,current.traces,label+' restored prompts');
    assert.equal(restored.save,current.save,label+' full save after reload');
    assert.equal(restored.record,current.record,label+' restored record');
    console.log('PASS',label,after.waits,'waits,',after.traces.length,
      'prompts, music, record, politics, random state and full re-save.',
      'Raw files identical:',before.save === after.save);
  }
}
main().catch(e => { console.error(e); process.exitCode = 1; });
