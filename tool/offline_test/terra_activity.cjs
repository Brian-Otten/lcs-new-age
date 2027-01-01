// Exercise a voluntary activity, a real purchase and several mapped sites.
//
// Every trip starts from the same unmodified in-memory day-one campaign.
// Save checkpoints come from the game and are reloaded in a new session.
'use strict';
const assert = require('node:assert/strict');
const {play} = require('./terra_campaign.cjs');
const {run, keys} = require('../terra_console.cjs');
const title = /Liberal Crime Squad - Terra Vitae mod|LIBERAL CRIME SQUAD: TERRA VITAE/;
const hq = /Live to fight EVIL another day/;
const nextDay = /Jan\. 2, 2009[\s\S]*Live to fight EVIL another day/;
const go = /Where will the Squad go/;

async function trip(save, steps) {
  let index = 0, dialogs = 0, exited = false, output = save, final;
  const route = [[title,'c'],...steps,[nextDay,'x',true]];
  await run({
    save,
    input({text, cursor}) {
      assert.ok(index < route.length,'Unexpected extra prompt:\n'+text);
      const [match, action, allowMessages] = route[index];
      if (!match.test(text) && allowMessages && dialogs++ < 15) return cursor >= 0 ? 10 : 32;
      assert.match(text,match,'Prompt '+index+' should match '+match+':\n'+text);
      dialogs = 0;
      index++;
      if (action === 'x') final = text;
      return keys(action)[0];
    },
    persist(files) {output = files;},
    exit(status) {assert.equal(status,0);exited = true;},
  });
  assert.equal(exited,true);
  assert.equal(index,route.length);
  const resumed = await play({first:false, save:output, steps:0});
  assert.equal(resumed.initial,final.split('\n')[0]);
  return {final,output};
}

async function main() {
  const {files} = await play({steps:0});
  await trip(files,[
    [hq,'a'], [/Activate Uninvolved Liberals/,'a'],
    [/X - Nothing for Now\s*\n\s*TestFounder will send bug reports/,'d'],
    [/4 - Steal a Car\s*\n T - Teaching Other Liberals/,'x'],
    [/Activate Uninvolved Liberals/,'<Enter>'], [hq,'w'],
  ]);
  console.log('PASS the activity description stays clear of both menu columns.');
  const income = await trip(files,[
    [hq,'a'], [/Activate Uninvolved Liberals/,'a'], [/Taking Action/,'b'],
    [/Solicit Donations/,'1'], [/ask for donations/,'<Enter>'],
    [/Soliciting Donations/,' '], [/Soliciting Donations/,'w'],
  ]);
  assert.match(income.final,/Soliciting Donations/);
  assert.ok(+income.final.match(/Money: *(\d+)/)[1] >= 507);
  console.log('PASS assign a fundraiser, advance, save and restore the active task.');

  const purchase = await trip(files,[
    [hq,'f'],[go,'b'],[/Department Store/,'a'],[/Going to Dept. Store/,'w'],
    [/C - Clothing/,'c',true],[/Buy a Cheap Suit/,'c'],
    [/Money: 107[\s\S]*Cheap Suit/,'<Enter>'],[/Enter - Leave/,'<Enter>'],
  ]);
  assert.match(purchase.final,/Money: 107[\s\S]*Cheap Suit/);
  let equipped = false;
  await play({first:false,save:purchase.output,steps:0,inspect({text}) {
    equipped = /1 TestFounder[^\n]*Cheap Suit/.test(text);
  }});
  assert.ok(equipped,'The purchased suit was lost on reload');
  console.log('PASS $400 purchase, equipped clothing, exact balance and reload.');

  for (const [district, site, name] of [
    ['c','j','Terra Vitae office'], ['a','j','church'], ['a','k','movie studio'],
    ['a','b','plaza'], ['a','e','bank'],
  ]) {
    await trip(files,[
      [hq,'f'],[go,district],[go,site],[/Going to/,'w'],
      [/G - Get Loot/,'m',true],[/#{25}/,' '],[/G - Get Loot/,'w'],
    ]);
    console.log('PASS',name,'entry, full map, exit, next day and reload.');
  }
}
main().catch(e => { console.error(e); process.exitCode = 1; });
