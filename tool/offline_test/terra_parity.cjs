// Compare the native Dart campaign with the supplied 3.0.2 C++ code. Both
// receive the same input bytes, stock data and initial random seed. Run with
// node tool/offline_test/terra_parity.cjs [--extended | --long] after building both.
'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {createHash} = require('node:crypto');
const {gunzipSync} = require('node:zlib');
const {keys, run, frameText} = require('../terra_console.cjs');
const {play} = require('./terra_campaign.cjs');
const reference = require(path.resolve(process.env.TV_COMPARE || 'build/terra', 'simulation.js'));
const long = process.argv.includes('--long');
const extended = long || process.argv.includes('--extended');
const slot = 'saveTV3.0.dat';
const digest = value => createHash('sha256').update(value).digest('hex');
const hq = /Live to fight EVIL another day/;
const go = /Where will the Squad go/;

function fingerprint(files) {
  return Object.fromEntries(Object.keys(files).sort().map(key => [key, digest(files[key])]));
}

function trace() {
  const events = [], saves = [];
  let prompts = 0, frames = 0, menu = false, inSetup = true;
  const callbacks = {
    onMusic(name) { events.push(['music', name]); },
    volume(level) { events.push(['volume', level]); },
    onFrame(data, cursor) {
      // The new menu takes different input. Keep comparing the actual story
      // outcomes, including movie interruptions and every saved byte.
      if (inSetup) {
        const text = frameText(data);
        menu = /Liberal Crime Squad - Terra Vitae mod|LIBERAL CRIME SQUAD: TERRA VITAE|New Game of Liberal Crime Squad:|NEW GAME   \/   (?:CAMPAIGN MODES|GAMEPLAY OPTIONS)|The Founder of the Liberal Crime Squad|Insight into a Revolution:/.test(text);
        if (menu) return;
        if (text.includes('A NEW CONSERVATIVE ERA') || hq.test(text)) inSetup = false;
      }
      frames++;
      events.push(['frame', cursor, digest(data)]);
    },
    onCommand(key) { if (!menu) events.push(['input', ++prompts, key]); },
    onPersist(files) { saves.push([prompts, fingerprint(files)]); },
  };
  return {
    callbacks, events, saves,
    describe: () => prompts + ' prompts, ' + frames + ' frames, ' + saves.length + ' writes',
  };
}

function compare(label, original, port) {
  for (const key of ['events', 'saves']) {
    const expected = original.trace[key], actual = port.trace[key];
    for (let i = 0; i < Math.max(expected.length, actual.length); i++) {
      assert.deepEqual(actual[i], expected[i], label + ' ' + key + ' #' + i);
    }
  }
  assert.deepEqual(fingerprint(port.files), fingerprint(original.files), label + ' final files');
  console.log('PASS', label, port.trace.describe());
}

async function campaign(simulation, options) {
  const history = trace();
  const result = await play({...options, simulation, ...history.callbacks});
  return {files: result.files, trace: history, days: result.days, ended: result.ended};
}

async function journey(simulation, source, route, interrupt = false) {
  const history = trace();
  const callbacks = history.callbacks;
  let index = 0, dismissals = 0, exited = false, files = source, stopped = false;
  const done = new Error('Reached the requested site screen');
  const session = run({
    simulation, seed: 7, save: source,
    onFrame: callbacks.onFrame, volume: callbacks.volume,
    // At an intentional interruption Dart closes its audio session in a
    // finally block. The C++ test host aborts without running destructors.
    music(name) { if (!stopped) callbacks.onMusic(name); },
    persist(snapshot) { callbacks.onPersist(snapshot); files = snapshot; },
    exit(status) { assert.equal(status, 0); exited = true; },
    input({text, cursor}) {
      assert.ok(index < route.length, 'Unexpected prompt:\n' + text);
      const [pattern, command, optional] = route[index];
      let key;
      if (optional && !pattern.test(text) && dismissals < 20) {
        dismissals++;
        key = cursor >= 0 ? 10 : 32;
      } else {
        assert.match(text, pattern, 'Prompt ' + index + ' expected ' + pattern + ':\n' + text);
        index++;
        dismissals = 0;
        if (command === null) {
          stopped = true;
          throw done;
        }
        key = keys(command)[0];
      }
      callbacks.onCommand(key);
      return key;
    },
  });
  if (interrupt) await assert.rejects(session, error => error === done);
  else await session;
  assert.equal(exited, !interrupt);
  assert.equal(index, route.length);
  return {files, trace: history};
}

async function travel(label, source, route, interrupt = false) {
  const before = fingerprint(source);
  const steps = [[/Liberal Crime Squad - Terra Vitae mod|LIBERAL CRIME SQUAD: TERRA VITAE/, 'c'], ...route];
  const cpp = await journey(reference, source, steps, interrupt);
  const dart = await journey(undefined, source, steps, interrupt);
  compare(label, cpp, dart);
  assert.deepEqual(fingerprint(source), before, 'Modified the input save');
  return dart.files;
}

async function main() {
  assert.notEqual(process.env.TV_REFERENCE, '1', 'Run with Dart as the default simulation');
  assert.equal(typeof globalThis.runTerra, 'function');
  const cases = [
    ['first day', {seed:12345678, steps:0}],
    ['ordinary campaign', {seed:581773340, steps:extended ? 400 : 36}],
    ['national civil war', {seed:4278190917, advanced:'d', war:'d', steps:extended ? 180 : 32}],
    ['group', {seed:2, choice:'c', steps:extended ? 100 : 6}],
  ];
  if (extended) cases.push(
    ['classic', {seed:40705, advanced:'a', choice:'b', steps:90}],
    ['nightmare', {seed:294913, advanced:'c', steps:65}],
    ['active CCS', {seed:371, advanced:'b', steps:32}],
    ['marathon', {seed:9971, advanced:'de', steps:65}],
    ['Stalinist', {seed:1048573, advanced:'f', steps:65}],
  );
  if (long) cases.push(
    ['national group', {seed:65787, advanced:'d', choice:'c', war:'e', steps:420}],
    ['civil war until siege', {seed:8436534, choice:'b', war:'d', steps:382}],
    ['combined options', {seed:347309, advanced:'bcdef', war:'d', steps:365}],
    ['strong CCS', {seed:901784, advanced:'b', steps:520}],
    ['nightmare, zero seed', {seed:0, advanced:'c', choice:'d', steps:90}],
    ['ratification', {seed:6100391, steps:1470, allowEnding:true}],
    ['election cycle', {seed:125706, advanced:'ae', war:'e', steps:1470, allowEnding:true}],
  );
  let dayOne;
  for (const [label, settings] of cases) {
    const cpp = await campaign(reference, settings);
    const dart = await campaign(undefined, settings);
    assert.equal(dart.days, cpp.days, label + ' wait count');
    assert.equal(dart.ended, cpp.ended, label + ' campaign status');
    compare(label + ' (' + dart.days + ' waits)', cpp, dart);
    if (!dayOne) dayOne = cpp.files;
    if (cpp.ended) continue;
    const resume = {seed:321, first:false, steps:3};
    compare(label + ' cross-load',
      await campaign(reference, {...resume,save:dart.files}),
      await campaign(undefined, {...resume,save:cpp.files}));
  }
  const exit = [/TAB - Next Squad[\s\S]*Live to fight EVIL another day/,'x',true];
  await travel('donations',dayOne,[
    [hq,'a'], [/Activate Uninvolved Liberals/,'a'], [/Taking Action/,'b'],
    [/Solicit Donations/,'1'], [/ask for donations/,'<Enter>'],
    [/Soliciting Donations/,' '], [/Soliciting Donations/,'w'], exit,
  ]);
  await travel('equipped suit',dayOne,[
    [hq,'f'],[go,'b'],[/Department Store/,'a'],[/Going to Dept. Store/,'w'],
    [/C - Clothing/,'c',true],[/Buy a Cheap Suit/,'c'],
    [/Money: 107[\s\S]*Cheap Suit/,'<Enter>'],[/Enter - Leave/,'<Enter>'],exit,
  ]);
  for (const [district, site, name] of [
    ['c','j','Terra Vitae office'], ['a','j','church'], ['a','k','movie studio'],
    ['a','b','plaza'], ['a','e','bank'],
  ]) {
    await travel(name,dayOne,[
      [hq,'f'],[go,district],[go,site],[/Going to/,'w'],
      [/G - Get Loot/,'m',true],[/#{25}/,' '],[/G - Get Loot/,'w'],exit,
    ]);
  }
  if (extended) {
    await travel('remove and re-equip clothing',dayOne,[
      [hq,'e'], [/Equip the Squad/,'s'], [/Liberally Strip/,'1'],
      [/Naked[\s\S]*A - Bl\. Turtleneck/,'a'], [/Equip the Squad/,'1'],
      [/TestFounder.*Bl\. Turtleneck/,'<Enter>'], exit,
    ]);
    await travel('remove and reassign a vehicle',dayOne,[
      [hq,'v'], [/Choosing the Right Liberal Vehicle/,'1'],
      [/On Foot/,'<Enter>'], [hq,'v'], [/Stolen Blue Sport/,'a'],
      [/Stolen Blue Sport/,'1'], [/Enter - Done/,'<Enter>'], exit,
    ]);
    const recruitment = await travel('first recruitment meeting',dayOne,[
      [hq,'a'], [/Activate Uninvolved Liberals/,'a'], [/Taking Action/,'d'],
      [/Steal a Car\s*\n T - Teaching Other Liberals/,'1'],
      [/C - College Student/,'c'], [/will try to find someone/,'<Enter>'],
      [/Recruiting/,' '], [/Recruiting/,'w'], [/asks around/,' '],
      [/c - Denise McDonald/,'c'], [/Strike up a conversation/,'a'],
      [/TestFounder says/,' '], [/Denise McDonald responds/,' '],
      [/TestFounder/,' '], [/Gadzooks/,' '], [/come by later tonight/,' '],
      [/call it a day/,'<Enter>'], [/isn't ready to join/,'a'],
      [/shares a novel/,' '], [/meet again tomorrow/,' '], [/Money: 457/,'x'],
    ]);
    const invitation = [
      [/Money: 457/,'a'], [/Activate Uninvolved Liberals/,'a'],
      [/Taking Action/,'x'], [/Activate Uninvolved Liberals/,'<Enter>'],
      [/Laying Low/,'w'], [/Denise McDonald isn't ready/,'a'],
      [/shares a documentary/,' '], [/meet again tomorrow/,' '],
      [/Money: 407/,'w'], [/Offer to let Denise McDonald/,'c'],
      [/offers to let Denise McDonald/,' '], [/accepts/,' '],
    ];
    await travel('resume meeting and recruit a member',recruitment,[
      ...invitation, [/regular member/,' '], [hq,'a'],
      [/Activate Uninvolved Liberals/,' '], exit,
    ]);
    await travel('resume meeting and recruit a sleeper',recruitment,[
      ...invitation, [/regular member/,'<Down>'], [/-> Stay at University District/,' '],
      [hq,'b'], [/Effectiveness: 19%/,' '], exit,
    ]);
    const visit = (district, site) => [
      [hq,'f'],[go,district],[go,site],[/Going to/,'w'],[/has arrived/,' '],
    ];
    const move = commands => [...commands].map(c => [/G - Get Loot/,c]);
    const acknowledge = count => Array.from({length:count}, () => [/./,' ']);
    await travel('door, lock check and exit',dayOne,[
      ...visit('a','j'), ...move('xxx'), [/Try to pick the lock/,'y'],
      [/unlocks the door/,' '], ...move('xwww'), exit,
    ]);
    await travel('site conversation',dayOne,[
      ...visit('c','j'), ...move('xx'), [/College Student\s+Lawyer/,'t'],
      [/To whom/,'a'], [/Strike up a conversation/,'a'],
      [/TestFounder says/,' '], [/turns away/,' '], ...move('www'), exit,
    ]);
    await travel('site combat, retreat and newspaper',dayOne,[
      ...visit('c','j'), ...move('xx'), [/College Student\s+Lawyer/,'f'],
      [/TestFounder punches/,' '], [/TestFounder misses/,' '], ...acknowledge(4),
      [/V - Run/,'f'], [/TestFounder punches/,' '], [/TestFounder hits the body/,' '],
      ...acknowledge(4),
      [/V - Run/,'v'], [/Which way/,'w'], ...acknowledge(4),
      ...move('ww'), [/political activism/,' '], exit,
    ]);
    await travel('bank teller, cash and newspaper',dayOne,[
      ...visit('a','e'), ...move('xxxxxxxxx'), [/bank teller is available/,' '],
      [/Bank Teller/,'t'], [/Rob the bank/,'d'], [/Quietly pass/,'a'],
      [/slips the teller/,' '], [/bricks of cash/,' '], ...acknowledge(1),
      ...move('wwwwwwwww'), [/political\s+activism/,' '], exit,
    ]);
  }
  const siege = Object.fromEntries([slot,'TVRecord.txt'].map(name =>
    [name, gunzipSync(fs.readFileSync(__dirname + '/fixtures/siege-' + name + '.gz'))]));
  const danger = /Cannot Wait until Siege Resolved/;
  await travel('siege surrender',siege,[
    [danger,'g'], [/Everyone in .* is slain/,' '],
    [/The Liberal ELITE[\s\S]*Universal Liberal Statistics/,' '],
  ]);
  await travel('siege engagement',siege,[
    [danger,'f'], [/UNDER ATTACK: ESCAPE OR ENGAGE/,' '], [/Escape or Engage/,'m'],
    [/./,' '],[/R - Reorganize/,'r'],[/Reorganize|Squad|Liberal/,null],
  ],true);
}
main().catch(error => { console.error(error); process.exitCode = 1; });
