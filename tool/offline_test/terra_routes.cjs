// Travel through actual menus and replay a siege from both sides of the
// choice. Only private in-memory files are used, including the score table.
'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const {gunzipSync} = require('node:zlib');
const {play} = require('./terra_campaign.cjs');
const {run, keys} = require('../terra_console.cjs');
const slot = 'saveTV3.0.dat';
const title = /Liberal Crime Squad - Terra Vitae mod|LIBERAL CRIME SQUAD: TERRA VITAE/;
const hq = /Live to fight EVIL another day/;
const agenda = /The Status of the Liberal Agenda/;

async function visit(save, route) {
  let index = 0, exited = false, output = save;
  await run({
    save,
    input({text, cursor}) {
      assert.ok(index < route.length, 'Unexpected prompt:\n' + text);
      const [pattern, key, editing = false] = route[index++];
      assert.match(text, pattern, 'Prompt ' + index + ' expected ' + pattern + ':\n' + text);
      assert.equal(cursor >= 0, editing, 'Unexpected cursor at prompt ' + index);
      return typeof key === 'number' ? key : keys(key)[0];
    },
    persist(files) { output = files; },
    exit(status) { assert.equal(status, 0); exited = true; },
  });
  assert.equal(exited, true, 'Did not close normally');
  assert.equal(index, route.length, 'Route ended early');
  return output;
}

async function menus() {
  const {files} = await play({steps:1, war:'d'});
  const motto = 'Test the save';
  const after = await visit(files, [
    [title,'c'],
    [hq,'v'], [/Choosing the Right Liberal Vehicle/,' '],
    [hq,'e'], [/Equip the Squad/,' '],
    [hq,'r'], [/Review your Liberals/,' '],
    [hq,'a'], [/Activate Uninvolved Liberals/,' '],
    [hq,'l'], [agenda,'l'], [/LOBBY NAME/,'b'],
    [/Black Lives Matter/,' '], [/LOBBY NAME/,' '], [agenda,' '],
    [hq,'l'], [agenda,'a'], [/ARMY NAME/,'b'],
    [/American Military Security/,' '], [/ARMY NAME/,' '], [agenda,' '],
    [hq,'l'], [agenda,'<Right>'], [agenda,'<Left>'], [agenda,' '],
    [hq,'<Tab>'], [hq,'s'],
    ...keys(motto + '<Enter>').map(k => [hq,k,true]),
    [new RegExp(motto),'x'],
  ]);
  assert.ok(after[slot]);
  await visit(after, [[title,'c'],[new RegExp(motto),'x']]);
  console.log('PASS HQ menus, political pages, lobbies, armies and persisted slogan.');
}

async function siege() {
  // This National Mode campaign reached a siege after five waits. Replay
  // that exact save so the outcome does not depend on a new city's seed.
  const files = Object.fromEntries([slot,'TVRecord.txt'].map(name =>
    [name, gunzipSync(fs.readFileSync(__dirname + '/fixtures/siege-' + name + '.gz'))]));
  const before = Buffer.from(files[slot]);
  const danger = /Cannot Wait until Siege Resolved/;
  const ended = await visit(files, [
    [title,'c'], [danger,'g'], [/Everyone in .* is slain/,' '],
    [/The Liberal ELITE[\s\S]*Universal Liberal Statistics/,' '],
  ]);
  assert.ok(!ended[slot], 'Loss left an active campaign');
  assert.ok(ended['score.dat']?.byteLength, 'No high score after loss');
  assert.ok(ended['TVRecord.txt']?.byteLength, 'Missing campaign record');
  assert.deepEqual(Buffer.from(files[slot]), before, 'Modified the input save');
  console.log('PASS siege, surrender, score and campaign deletion.');

  // A siege site cannot be saved mid-battle. End this test at the next
  // verified gameplay prompt without inventing a campaign outcome.
  let step = 0, site;
  const done = new Error('Reached the siege site');
  await assert.rejects(run({
    save:files,
    input({text, frame}) {
      switch (step++) {
        case 0: assert.match(text,title); return 99;
        case 1: assert.match(text,danger); return 102;
        case 2: assert.match(text,/UNDER ATTACK: ESCAPE OR ENGAGE/); return 32;
        case 3:
          assert.match(text,/Escape or Engage/);
          assert.match(text,/R - Reorganize/);
          site = frame;
          return 109;
        case 4:
          assert.notDeepEqual(frame,site,'Map did not open');
          return 32;
        case 5:
          assert.match(text,/R - Reorganize/);
          return 114;
        case 6:
          assert.match(text,/Reorganize|Squad|Liberal/);
          throw done;
        default: assert.fail(text);
      }
    },
  }), error => error === done);
  console.log('PASS reload prior siege, engage, open and close map, reorganize.');
}

async function main() {
  await menus();
  if (process.argv.includes('--siege')) await siege();
}
main().catch(e => { console.error(e); process.exitCode = 1; });
