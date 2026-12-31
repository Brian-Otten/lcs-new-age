// Open an edited site with doors on both outer columns. Use the existing
// siege fixture so the entire map is visible without changing game state.
'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const {gunzipSync} = require('node:zlib');
const {run, keys} = require('../terra_console.cjs');

async function checkMap(layout) {
  const doors = layout === 'doors';
  const save = Object.fromEntries(['saveTV3.0.dat', 'TVRecord.txt'].map(name =>
    [name, gunzipSync(fs.readFileSync(__dirname + '/fixtures/siege-' + name + '.gz'))]));
  const rows = Array.from({length:23}, (_, y) =>
    Array.from({length:70}, (_, x) => doors && (x === 0 || x === 69 || y === 22) ? 2 : 1));
  if (layout === 'blocked') {
    for (let y = 0; y < 8; ++y) rows[y].fill(2);
  }
  if (doors) {
    // Doors must sit between two walls to survive Terra's site cleanup.
    for (const x of [0, 69]) {
      rows[6][x] = 5;
      rows[5][x] = rows[7][x] = 1;
    }
    rows[6][1] = rows[6][68] = 2;
    for (const y of [0, 22]) {
      rows[y][17] = 5;
      rows[y][16] = rows[y][18] = 1;
    }
    rows[1][17] = rows[21][17] = 2;
  }
  const actions = keys(' f m');
  const done = new Error('Inspected full map');
  const diagnostics = [];
  await assert.rejects(run({
    save,
    log(message) { diagnostics.push(message); },
    input({text, frame, memfs}) {
      if (actions.length === 4) {
        const site = '/art/mapCSV_CrackHouse_';
        memfs.writeFile(site + 'Tiles.csv', rows.map(row => row.join(',') + ',\n').join(''));
        memfs.writeFile(site + 'Specials.csv', '');
      }
      if (actions.length === 3) assert.match(text, /Cannot Wait until Siege Resolved/);
      if (actions.length === 1) assert.match(text, /Escape or Engage/);
      if (actions.length) return actions.shift();
      if (process.env.TV_TRACE) console.log(text,diagnostics);
      const cell = (x, y) => frame[((y + 1) * 80 + x + 5) * 3];
      if (doors) {
        for (const x of [0, 69]) assert.equal(cell(x, 6), 0xcd, 'horizontal door at ' + x);
        for (const y of [0, 22]) assert.equal(cell(17, y), 0xba, 'vertical door at ' + y);
      }
      throw done;
    },
  }), error => error === done);
  assert.doesNotMatch(diagnostics.join('\n'), /runtime error|UndefinedBehaviorSanitizer/);
  console.log('PASS custom siege map:', layout);
}
async function main() {
  for (const layout of ['doors', 'empty', 'blocked']) await checkMap(layout);
}
main().catch(error => { console.error(error); process.exitCode = 1; });
