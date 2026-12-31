import assert from 'node:assert/strict';
import { chromium } from 'playwright';
import { serve } from './serve.mjs';
import { mkdir } from 'node:fs/promises';

await mkdir('build/verification', {recursive:true});
const {server, origin:url} = await serve(process.argv[2] ?? 'build/web');
let browser;
try {
  browser = await chromium.launch();
  const page = await browser.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  await page.goto(url + '/fixture');
  await page.evaluate(async () => {
    localStorage.setItem('lcs_terra_vitae_preview.savedGameIds', JSON.stringify(['1', '2', '3', '4']));
    for (const id of ['1','2','3','4']) {
      localStorage.setItem('lcs_terra_vitae_preview.gameVersion' + id, JSON.stringify('1.5.0'));
      localStorage.setItem('lcs_terra_vitae_preview.savedGame' + id, JSON.stringify(id === '2' ? 'broken' : '{"turn":1}'));
    }
    await new Promise((ok, fail) => {
      const request = indexedDB.open('lcs_terra_vitae_preview', 1);
      request.onupgradeneeded = () => request.result.createObjectStore('saves');
      request.onerror = () => fail(request.error);
      request.onsuccess = () => {
        const tx = request.result.transaction('saves', 'readwrite');
        tx.objectStore('saves').put('pre-existing record', '3');
        tx.oncomplete = () => { request.result.close(); ok(); };
        tx.onabort = () => fail(tx.error);
      };
    });
  });
  const readSaves = async change => page.evaluate(update => new Promise((ok, fail) => {
    const request = indexedDB.open('lcs_terra_vitae_preview', 1);
    request.onerror = () => fail(request.error);
    request.onsuccess = () => {
      const tx = request.result.transaction('saves', 'readwrite');
      const store = tx.objectStore('saves');
      const values = store.getAll();
      const keys = store.getAllKeys();
      if (update) {
        store.put('newer progress', '1');
        store.delete('4');
        localStorage.setItem('lcs_terra_vitae_preview.savedGame2', JSON.stringify('{"turn":2}'));
      }
      tx.oncomplete = () => {
        request.result.close();
        ok(Object.fromEntries(keys.result.map((key,i) => [key, values.result[i]])));
      };
      tx.onabort = () => fail(tx.error);
    };
  }), change);
  await page.goto(url + '/');
  await page.waitForFunction(() => localStorage.getItem('lcs_terra_vitae_preview.savedGameIds') === '["2"]', null, {timeout: 60000});
  const first = await readSaves(true);
  assert.equal(JSON.parse(first[1]).saveData.turn, 1);
  assert.equal(first[3], 'pre-existing record');
  assert.ok(first[4]);
  assert.ok(await page.evaluate(() => localStorage.getItem('lcs_terra_vitae_preview.savedGame3')));
  console.log('PASS first launch imported valid saves, kept the conflict and queued only the broken record');
  await page.reload();
  await page.waitForFunction(() => localStorage.getItem('lcs_terra_vitae_preview.has_migrated_to_indexeddb') === 'true', null, {timeout: 60000});
  const second = await readSaves(false);
  assert.equal(second[1], 'newer progress');
  assert.equal(JSON.parse(second[2]).saveData.turn, 2);
  assert.equal(second[3], 'pre-existing record');
  assert.equal(second[4], undefined);
  assert.deepEqual(errors, []);
  console.log('PASS second launch kept newer progress, imported repaired data and did not resurrect the deleted save');
} finally {
  await browser?.close();
  server.closeAllConnections();
  server.close();
}
