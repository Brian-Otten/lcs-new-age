// Real campaign entry point and real in-memory files. The only accelerated part
// of these tests is the terminal's wall-clock delay between animation frames.
'use strict';
const assert = require('node:assert/strict');
const {run, keys, DATA} = require('../terra_console.cjs');
const saveName = 'saveTV3.0.dat';
const title = /Liberal Crime Squad - Terra Vitae mod|LIBERAL CRIME SQUAD: TERRA VITAE/;
const hq = 'Live to fight EVIL another day';
const transcript = [];

async function play(options) {
  const {
    first = true, steps = 2, advanced = '', choice = 'a', war = '',
    name = 'TestFounder', data, save = {}, inspect = () => {},
    simulation, seed, allowEnding = false,
    onPrompt = () => {}, onCommand = () => {}, onMusic = () => {},
    onPersist = () => {}, onFrame, volume,
  } = options;
  let files = save, snapshots = 0, exited = false;
  let count = 0, days = 0, initial, last, prompt = '', repeats = 0;
  let startup = true, configured = false, typed = false, alias = [];
  const tracks = new Set();
  const modes = keys(advanced);
  const fire = keys(war);
  // Retain the command-line letters used by the C++ reference harness.
  const setup = keys(advanced + 'w'.repeat(({a:1,b:0,c:2,d:3,e:4})[war] ?? 0));
  await run({
    save, data, simulation, seed, onFrame, volume,
    music(filename) {
      onMusic(filename);
      if (filename) tracks.add(filename);
    },
    exit(status) {
      assert.equal(status, 0);
      exited = true;
    },
    persist(current) {
      onPersist(current);
      if (current[saveName]) {
        const bytes = Buffer.from(current[saveName]);
        assert.equal(bytes.readInt32LE(0), 40705);
        assert.ok(bytes.length > 1024);
        snapshots++;
      }
      files = current;
    },
    input(state) {
      const command = respond(state);
      onCommand(command);
      return command;
    },
  });
  function respond(state) {
    const {text, cursor, memfs} = state;
    onPrompt(state);
    assert.ok(++count < 600 + 80 * steps, 'unexpected number of prompts');
    if (text === prompt) repeats++;
    else repeats = 0;
    prompt = text;
    transcript.push(text.trim().replace(/\s+/g,' ').slice(0, 90));
    if (transcript.length > 12) transcript.shift();
    if (process.env.TV_TRACE) console.log(count, transcript.at(-1));
    if (repeats > 7) throw new Error('Unresponsive prompt:\n' + text);
    if (startup) {
      startup = false;
      assert.match(text, title);
      const xml = memfs.readFile(DATA + 'xmllog', {encoding:'utf8'});
      assert.doesNotMatch(xml, /Failed to load/i);
      return text.includes('Start a New Game') ? (first ? 110 : 99) : 32;
    }
    if (text.includes('NEW GAME   /   CAMPAIGN MODES') || text.includes('NEW GAME   /   GAMEPLAY OPTIONS')) {
      assert.ok(first, 'Expected existing campaign on reload');
      configured = true;
      return setup.shift() ?? 10;
    }
    if (text.includes('Advanced Gameplay Options')) {
      assert.ok(first, 'Expected existing campaign on reload');
      configured = true;
      return modes.shift() ?? 32;
    }
    if (text.includes('Fires of Civil War')) return fire.shift() ?? 32;
    if (text.includes('Insight into a Revolution:')) return choice.charCodeAt(0);
    if (text.includes('What is your name to the People?')) {
      if (!typed) {
        typed = true;
        alias = keys(name + 'z<Backspace><Enter>');
      }
      assert.ok(cursor >= 0);
      return alias.shift() ?? assert.fail('Alias entry did not complete');
    }
    if (text.includes("Press 'C' to watch the ratification process")) return 99;
    if (text.includes("Press 'L' to view the high score list")) return 108;
    if (text.includes(hq)) {
      const line = text.split('\n')[0];
      // Some daily announcements leave the previous HQ footer visible.
      // Confirm those prompts before counting another wait command.
      const siege = text.includes('Cannot Wait until Siege Resolved');
      if (!siege && (line === last || !text.includes('TAB - Next Squad'))) return 32;
      assert.ok(text.includes(name), 'Founder missing:\n' + text);
      if (!initial) initial = line;
      last = line;
      inspect({...state, days, files});
      if (days === steps || siege) return 120;
      days++;
      return 119; // Wait one day.
    }
    if (cursor >= 0) return 10;
    return 32;
  }
  assert.equal(exited, true);
  assert.equal(configured, first);
  assert.equal(typed, first);
  assert.ok(tracks.has('./art/ogg/titlemode.ogg'));
  assert.ok(last);
  assert.ok(snapshots >= 1);
  if (allowEnding && !files[saveName]) {
    assert.ok(files['score.dat'], 'Ended campaign did not leave high scores');
    return {files, initial, last, days, snapshots, tracks, ended: true};
  }
  assert.ok(files[saveName] && files['TVRecord.txt']);
  if (first) assert.ok(files['TVRecord.txt'].length > 0);
  else assert.ok(files['TVRecord.txt'].length >= (save['TVRecord.txt']?.length ?? 0));
  return {files, initial, last, days, snapshots, tracks};
}

async function verify({steps = 2, advanced = '', choice = 'a', war = '', data} = {}) {
  const fresh = await play({steps, advanced, choice, war, data});
  console.log('Saved after', fresh.days, 'waits,', fresh.snapshots, 'snapshots,',
    fresh.files[saveName].length, 'bytes.', fresh.last.trim());
  const loaded = await play({first:false, steps:1, save:fresh.files, data});
  assert.equal(loaded.initial, fresh.last, 'Date, location or cash diverged after reload');
  if (loaded.days > 0) assert.notEqual(loaded.initial, loaded.last, 'The saved campaign did not advance');
  console.log('Reloaded in a new instance.', loaded.last.trim());
}
module.exports = {play, verify};
if (require.main === module) {
  verify({steps:Number(process.argv[2] || 2), advanced:process.argv[3],
    choice:process.argv[4], war:process.argv[5], data:process.env.TV_TEST_DATA}).catch(e => {
    console.error(transcript, e);
    process.exitCode = 1;
  });
}
