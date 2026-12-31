import assert from 'node:assert/strict';
import {mkdir} from 'node:fs/promises';
import {chromium} from 'playwright';
import {PNG} from 'pngjs';
import {serve} from './serve.mjs';

const [root, pack] = process.argv.slice(2);
assert.match(pack ?? '', /^[a-z][a-z0-9_-]{0,47}$/);
const profile = 'lcs_terra_vitae_preview_pack_' + pack;
const evidence = 'build/verification/' + profile;
await mkdir(evidence, {recursive:true});
const {server, origin} = await serve(root);
let browser;
try {
  browser = await chromium.launch();
  const context = await browser.newContext({serviceWorkers:'block'});
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  // Simulate a bad deployment without writing anything to the packaged XML.
  await page.route('**/assets/mods/' + pack + '.xml*', route => route.fulfill({
    status:200, contentType:'application/xml',
    body:'<pack format="1"><include pack="' + pack + '"/></pack>',
  }));
  await page.goto(origin + '/fixture');
  await page.evaluate(id => {
    localStorage.setItem(id + '.lastGameId', '912');
    localStorage.setItem('flutter.lastGameId', '921');
  }, profile);
  const diagnostic = page.waitForEvent('console', {
    predicate: message => message.text().includes('Circular pack reference'),
    timeout:45000,
  });
  await page.goto(origin + '/');
  const message = (await diagnostic).text();
  assert.ok(message.includes(pack));
  await page.waitForTimeout(1000);
  const image = PNG.sync.read(await page.screenshot({path:evidence + '/pack-error.png'}));
  let red = 0, text = 0;
  for (let i=0; i<image.data.length; i+=4) {
    const [r,g,b] = image.data.subarray(i,i+3);
    if (r > 110 && g < r/2 && b < r/2) red++;
    if (r > 130 && g > 130 && b > 130) text++;
  }
  assert.ok(red > 30 && text > 100, 'The failure needs a visible heading and explanation.');
  assert.deepEqual(await page.evaluate(async id => [
    localStorage.getItem(id + '.lastGameId'), localStorage.getItem('flutter.lastGameId'),
    localStorage.getItem(id + '.has_migrated_to_indexeddb'),
    (await indexedDB.databases()).map(x => x.name),
  ], profile), ['912','921',null,[]]);
  assert.deepEqual(errors, []);
  console.log('PASS cyclic content stopped with a visible error before opening storage.');
} finally {
  await browser?.close();
  server.closeAllConnections();
  server.close();
}
