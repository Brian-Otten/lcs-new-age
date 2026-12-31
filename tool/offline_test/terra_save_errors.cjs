// Exercise the C++ reader as well as the browser's independent hash check.
'use strict';
const assert = require('node:assert/strict');
const {play} = require('./terra_campaign.cjs');
const {run} = require('../terra_console.cjs');
const key = 'saveTV3.0.dat';

async function main() {
  const {files} = await play({steps:2, war:'d'});
  const whole = Buffer.from(files[key]);
  const future = Buffer.from(whole);
  future.writeInt32LE(40706);
  const old = Buffer.from(whole);
  old.writeInt32LE(100);
  const badCount = Buffer.from(whole);
  const lastArmy = badCount.lastIndexOf('Earth for Humanity Front');
  assert.ok(lastArmy > 0);
  // Last army has zero associations, then 21 fields and no file trailer.
  badCount.writeInt32LE(-1, badCount.length - 22*4);
  const tests = [whole.subarray(0,2),whole.subarray(0,1000),whole.subarray(0,whole.length-1),
    whole.subarray(0,Math.floor(whole.length/2)),future,old,badCount];
  for (const data of tests) {
    let writes = 0;
    await assert.rejects(run({
      save:{...files,[key]:data},
      input(){assert.fail('Reached gameplay with an invalid save')},
      persist(){writes++},
    }), /campaign|verified backup|different version/i);
    assert.equal(writes,0,'A failed load changed persistent storage');
  }
  console.log('PASS', tests.length, 'incomplete, invalid or incompatible saves refused before write.');
  const unavailable = new Error('Storage unavailable');
  let attempts = 0, exited = false;
  await assert.rejects(run({
    save:files,
    input({text}) { return text.includes('Live to fight EVIL') ? 119 : 32; },
    async persist() { attempts++; throw unavailable; },
    exit() { exited = true; },
  }), error => error === unavailable);
  assert.equal(attempts,1);
  assert.equal(exited,false, 'Showed a successful exit after a failed checkpoint');
  console.log('PASS rejected write stops the game and reports the storage error once.');
}
main().catch(e=>{ console.error(e); process.exitCode = 1; });
