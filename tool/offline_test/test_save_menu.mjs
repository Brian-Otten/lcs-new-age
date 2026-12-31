import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { chromium } from 'playwright';
import { PNG } from 'pngjs';
import { serve } from './serve.mjs';
import { mkdir } from 'node:fs/promises';

await mkdir('build/verification', {recursive:true});
const {server, origin:url} = await serve(process.argv[2] ?? 'build/web');

let browser;
try {
  browser = await chromium.launch();
  const page = await browser.newPage({acceptDownloads: true});
  const errors = [];
  // Keep file chooser interception enabled. A keyboard shortcut can click
  // the hidden input before a freshly registered listener reaches Chromium.
  let pickerCount = 0;
  page.on('filechooser', () => pickerCount++);
  page.on('pageerror', e => errors.push(e.message));
  if (process.env.LCS_TRACE) {
    page.on('console', message => console.log('browser',message.type(),message.text().slice(0,200)));
    page.on('pageerror', e => console.log('pageerror',e.message));
    await page.addInitScript(() => {
      for (const kind of ['keydown','pointerdown','pointerup','click']) {
        window.addEventListener(kind, e => console.log(kind,e.target.tagName,e.key || '-',e.target.type || '-',document.hasFocus(),navigator.userActivation.isActive),true);
      }
    });
  }
  const healthy = JSON.parse(await readFile('test/saves/moe_1_5.json','utf8'));
  const damaged = {version: 'ERROR', gameId: '000', lastPlayed: null, saveData: {broken:true}};
  await page.goto(url + '/fixture');
  await page.evaluate(async ([good, bad]) => {
    localStorage.setItem('lcs_terra_vitae_preview.lastGameId', good.gameId);
    await new Promise((ok, fail) => {
      const open = indexedDB.open('lcs_terra_vitae_preview', 1);
      open.onupgradeneeded = () => open.result.createObjectStore('saves');
      open.onerror = () => fail(open.error);
      open.onsuccess = () => {
        const tx = open.result.transaction('saves','readwrite');
        for (const save of [good,bad]) tx.objectStore('saves').put(JSON.stringify(save), save.gameId);
        tx.oncomplete = () => {open.result.close();ok()};
        tx.onabort = () => fail(tx.error);
      };
    });
  }, [healthy,damaged]);
  await page.addInitScript(() => {
    window.saveReads = [];
    const get = IDBObjectStore.prototype.get;
    IDBObjectStore.prototype.get = function(key) {
      if (this.name === 'saves') window.saveReads.push(key);
      return get.call(this,key);
    };
  });
  let visits = 0;
  const title = async () => {
    await page.goto(url + '/');
    visits++;
    await page.waitForFunction(() => window.saveReads.length >= 2, null, {timeout: 60000});
    // IndexedDB reads finish before the Flutter title view is necessarily
    // painted. Wait for the green Continue name before clicking for focus.
    let ready = false;
    for (let i=0; i<60; i++) {
      const {data} = PNG.sync.read(await page.screenshot({clip:{x:490,y:345,width:200,height:28}}));
      let green = 0;
      for (let n=0; n<data.length; n+=4) {
        if (data[n+1] > 170 && data[n+1] > data[n]+90 && data[n+1] > data[n+2]+90) green++;
      }
      if (green > 40) { ready = true; break; }
      await page.waitForTimeout(250);
    }
    assert.ok(ready, 'title menu did not finish drawing the Continue entry');
    await page.mouse.click(640, 310, {delay: 120});
    await page.bringToFront();
    await page.waitForTimeout(500);
    await page.screenshot({path:'build/verification/save-title-'+visits+'.png'});
    const reads = await page.evaluate(() => window.saveReads);
    console.log('Title screen record reads',reads);
    assert.deepEqual(reads,[damaged.gameId,healthy.gameId]);
  };
  const key = async k => { await page.keyboard.press(k, {delay: 80}); await page.waitForTimeout(700); };
  await title();
  await key('l');
  await key('a');
  // An invalid version should prevent loading while leaving export available.
  await key('l');
  const downloading = page.waitForEvent('download', {timeout:25000});
  await key('e');
  const download = await downloading;
  assert.match(download.suggestedFilename(),/^lcstv_preview_unknown_.*\.json$/);
  const exported = JSON.parse(await readFile(await download.path(),'utf8'));
  assert.deepEqual(exported, damaged);
  console.log('PASS invalid-version save stayed manageable and exported with its original payload.');
  await title();
  const [chooser] = await Promise.all([page.waitForEvent('filechooser', {timeout:25000}), key('i')]);
  await chooser.setFiles({name:'invalid.json',mimeType:'application/json',buffer:Buffer.from(JSON.stringify({...healthy, saveData: {broken:true}}))});
  await page.waitForTimeout(1200);
  await key('Enter');
  await page.waitForFunction(() => window.saveReads.length === 4, null, {timeout: 25000});
  const lookup = id => page.evaluate(id => new Promise((ok, fail) => {
    const open = indexedDB.open('lcs_terra_vitae_preview');
    open.onsuccess = () => {
      const req = open.result.transaction('saves').objectStore('saves').get(id);
      req.onsuccess = () => {open.result.close();ok(req.result)};
      req.onerror = () => fail(req.error);
    };
    open.onerror = () => fail(open.error);
  }), id);
  const unchanged = await lookup(healthy.gameId);
  assert.ok(unchanged === JSON.stringify(healthy), 'existing record must stay byte-for-byte unchanged');
  console.log('PASS malformed import did not replace the matching campaign.');
  await title();
  const [validChooser] = await Promise.all([page.waitForEvent('filechooser', {timeout:25000}), key('i')]);
  await page.screenshot({path:'build/verification/save-chooser.png'});
  const valid = {...healthy, lastPlayed:'2025-03-05T07:09:02.000Z'};
  await validChooser.setFiles({name:'valid.json',mimeType:'application/json',buffer:Buffer.from(JSON.stringify(valid))});
  await page.waitForTimeout(1200);
  await key('Enter');
  const accepted = JSON.parse(await lookup(healthy.gameId));
  assert.equal(accepted.lastPlayed, valid.lastPlayed);
  assert.equal(pickerCount, 2);
  console.log('PASS a valid import still updates the matching campaign.');
  await title();
  await key('c');
  await page.waitForTimeout(1000);
  const reads = await page.evaluate(() => window.saveReads);
  assert.deepEqual(reads,[damaged.gameId,healthy.gameId,healthy.gameId]);
  console.log('PASS Continue re-read only the chosen save.',reads);
  assert.deepEqual(errors,[]);
} finally {
  await browser?.close();
  server.closeAllConnections();
  server.close();
}
