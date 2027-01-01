// Exercise the campaign reader as well as the browser's independent hash check.
'use strict';
const assert = require('node:assert/strict');
const {play} = require('./terra_campaign.cjs');
const {run} = require('../terra_console.cjs');
require('../../terra/platform/storage.js');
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
  if (globalThis.runTerra) {
    for (const invalid of [{juiceRewardCap:1001}, {juiceGainPercent:-1}, {juiceRankPercent:100},
      {juiceLossPercent:'10'}, {startingCash:500}, {juiceServiceGain:1.5}]) {
      const body = Buffer.from(JSON.stringify(invalid));
      const trailer = Buffer.alloc(8);
      trailer.write('RUL1');
      trailer.writeInt32LE(body.length,4);
      tests.push(Buffer.concat([whole,trailer,body]));
    }
  }
  // The backup manager must catch impossible dates before replacing a
  // working save. The standalone Dart loader checks the same fields.
  function dated(day, month, year) {
    const bytes = Buffer.from(whole);
    bytes.writeInt32LE(day, 30);
    bytes.writeInt32LE(month, 34);
    bytes.writeInt32LE(year, 38);
    return bytes;
  }
  for (const [day,month,year] of [[0,1,2009],[29,2,2009],[31,4,2010],[1,13,2010],[29,2,2100]]) {
    const bytes = dated(day,month,year);
    assert.throws(() => TerraStorage.inspect(bytes), /integrity/);
    if (globalThis.runTerra) tests.push(bytes);
  }
  assert.deepEqual(TerraStorage.inspect(dated(29,2,2012)),{day:29,month:2,year:2012});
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
    input({text}) { return text.includes('Continue as') ? 99 : text.includes('Live to fight EVIL') ? 119 : 32; },
    async persist() { attempts++; throw unavailable; },
    exit() { exited = true; },
  }), error => error === unavailable);
  assert.equal(attempts,1);
  assert.equal(exited,false, 'Showed a successful exit after a failed checkpoint');
  console.log('PASS rejected write stops the game and reports the storage error once.');
}
main().catch(e=>{ console.error(e); process.exitCode = 1; });
