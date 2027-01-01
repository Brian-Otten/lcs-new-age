// Use the original campaign menus with each supported init.txt binding.
'use strict';
const assert = require('node:assert/strict');
const {run, keys} = require('../terra_console.cjs');
const {play} = require('./terra_campaign.cjs');

async function check(save, binding, shortcuts) {
  const pages = keys('<PageDown><PageUp>');
  const actions = [
    ...keys('cl'), ...pages, ...keys(shortcuts), ...keys(' sGo'),
    ...pages, ...keys('Now<Enter>x'),
  ];
  const agenda = [];
  let motto;
  let exited = false;
  await run({
    save,
    init: Buffer.from('pagekeys=' + binding + '\n'),
    input({text}) {
      assert.ok(actions.length, 'Unexpected prompt:\n' + text);
      if (text.startsWith('The Status of the Liberal Agenda')) agenda.push(text);
      if (actions.length === 1) motto = text;
      return actions.shift();
    },
    exit(status) { assert.equal(status, 0); exited = true; },
  });
  assert.ok(exited);
  assert.equal(actions.length, 0);
  assert.equal(agenda.length, 5, binding + ' paging left the agenda');
  const [summary, issues, back, viaShortcut, again] = agenda;
  assert.match(summary, /Vice President/);
  assert.notEqual(issues, summary);
  assert.equal(back, summary);
  assert.equal(viaShortcut, issues);
  assert.equal(again, summary);
  assert.match(motto, /GoNow/);
  console.log('PASS', binding, 'paging shortcuts, physical keys and slogan entry.');
}

async function main() {
  const {files} = await play({steps:0});
  await check(files, 'brackets', '][');
  await check(files, 'azerty', '/.');
  await check(files, 'page', '<PageDown><PageUp>');
}
main().catch(e => { console.error(e); process.exitCode = 1; });
