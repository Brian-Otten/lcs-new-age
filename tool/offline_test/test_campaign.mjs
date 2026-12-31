import assert from 'node:assert/strict';
import {mkdir} from 'node:fs/promises';
import {resolve} from 'node:path';
import {chromium} from 'playwright';
import {PNG} from 'pngjs';
import {serve} from './serve.mjs';

const root = resolve(process.argv[2] ?? 'build/web');
const db = process.argv[3] ?? 'lcs_terra_vitae_preview';
const extended = process.argv.includes('--extended');
const evidence = db === 'lcs_terra_vitae_preview' ? 'build/verification' : 'build/verification/' + db;
await mkdir(evidence, {recursive:true});
const {server, origin} = await serve(root);
let browser, page;
try {
  browser = await chromium.launch();
  const context = await browser.newContext({viewport:{width:1280, height:720}});
  page = await context.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  page.on('console', m => {
    if (m.type() === 'error') errors.push(m.text());
  });
  const key = async k => {
    await page.keyboard.press(k, {delay:80});
    await page.waitForTimeout(330);
  };
  const capture = name => page.screenshot({path:evidence+'/'+name+'.png'});
  // The fake legacy save represents another fork hosted on the same origin.
  await page.goto(origin+'/fixture');
  await page.evaluate(async () => {
    localStorage.setItem('flutter.savedGameIds', '["999"]');
    localStorage.setItem('flutter.gameVersion999', '"1.5.6"');
    localStorage.setItem('flutter.savedGame999', '"{}"');
    localStorage.setItem('flutter.lastGameId', '999');
    for (const name of ['lcs-new-age-QA','flutter-app-cache',
        'lcs-terra-vitae:'+encodeURIComponent(location.origin+'/sibling/')+':old']) {
      const cache = await caches.open(name);
      await cache.put('/sentinel', new Response('keep'));
    }
  });
  const title = async () => {
    await page.goto(origin+'/');
    await page.waitForFunction(db =>
      localStorage.getItem(db+'.has_migrated_to_indexeddb') === 'true',
      db, {timeout:60000});
    await page.waitForSelector('flutter-view', {state:'attached'});
    await page.waitForTimeout(1700);
    await page.mouse.click(640, 310, {delay:100});
  };
  async function saves() {
    return await page.evaluate(async db => {
      const store = await new Promise((ok,fail) => {
        const open = indexedDB.open(db);
        open.onsuccess = () => ok(open.result);
        open.onerror = () => fail(open.error);
      });
      try {
        return await new Promise((ok,fail) => {
          const req = store.transaction('saves').objectStore('saves').getAll();
          req.onsuccess = () => ok(req.result.map(row => JSON.parse(row)));
          req.onerror = () => fail(req.error);
        });
      } finally {
        store.close();
      }
    },db);
  }
  await title();
  await page.evaluate(() => navigator.serviceWorker.ready.then(() => true));
  assert.deepEqual(await saves(), []);
  await capture('title');
  await key('n');
  await key('Enter');
  await page.waitForTimeout(800);
  await key('Enter');
  for (let i=0; i<10; i++) await key('a');
  await key('Enter');
  await key('Enter');
  await page.waitForTimeout(800);
  await capture('hq');
  await key('x');
  await page.waitForFunction(db => localStorage.getItem(db+'.lastGameId') !== null, db, {timeout:12000});
  const first = await saves();
  assert.equal(first.length,1);
  const campaign = first[0];
  assert.ok(campaign.saveData.cities.length > 0);
  assert.ok(campaign.saveData.lcs.pool.length > 0);
  assert.equal(String(campaign.saveData.uniqueGameId),campaign.gameId);
  console.log('PASS new campaign, all founder questions and first save:',campaign.saveData.date);
  await context.setOffline(true);
  await title();
  await key('c');
  await page.waitForTimeout(600);
  await capture('continued');
  if (extended) {
    // Compare just the persistent keyboard shortcuts, independent of the
    // procedurally selected founder, city, money, date and squad statistics.
    const footer = async () => PNG.sync.read(await page.screenshot({
      // The W label adds "(next month)" on the last day. X is constant.
      clip:{x:635,y:593,width:307,height:19},
    })).data;
    // Month-end announcements replace the middle banner while leaving
    // the footer untouched. They still require a confirmation key.
    const banner = async () => PNG.sync.read(await page.screenshot({
      clip:{x:256,y:260,width:245,height:20},
    })).data;
    const ready = await footer();
    const baseBanner = await banner();
    const atBase = async () => ready.equals(await footer()) && baseBanner.equals(await banner());
    const closeDialogs = async (label, max) => {
      for (let tries=0; tries<max; tries++) {
        if (await atBase()) return;
        await key('Enter');
      }
      assert.ok(await atBase(), 'Could not return to headquarters after ' + label);
    };
    for (const [shortcut,name] of Object.entries({
      e:'equipment', v:'vehicles', r:'roster', l:'laws', m:'media', a:'assignments', f:'travel',
    })) {
      await key(shortcut);
      assert.ok(!(await atBase()), 'Menu did not open: ' + name);
      await capture('menu-'+name);
      await key('Escape');
      await closeDialogs(name, 3);
    }
    console.log('PASS seven headquarters menus opened and returned offline.');
    // The HQ footer can briefly stay visible while month end is running.
    // Wait for the new date before sending another W and keep the final
    // save-date assertion as an independent check.
    const header = async () => PNG.sync.read(await page.screenshot({
      clip:{x:256,y:86,width:385,height:19},
    })).data;
    for (let d=1;d<=32;d++) {
      const before = await header();
      await key('w');
      for (let tries=0; tries<45; tries++) {
        if (await atBase()) {
          if (!before.equals(await header())) break;
          await page.waitForTimeout(140);
        } else {
          await key('Enter');
        }
      }
      assert.ok(await atBase() && !before.equals(await header()), 'No date change on day ' + d);
      if (d%8===0) console.log('Advanced',d,'days');
    }
    await capture('next-month');
  } else {
    await key('w');
    for (let i=0; i<4; i++) await key('Enter');
  }
  await key('x');
  await page.waitForTimeout(950);
  const next = await saves();
  assert.equal(next.length,1);
  assert.equal(next[0].gameId,campaign.gameId);
  if (extended) {
    const days = (Date.parse(next[0].saveData.date) - Date.parse(campaign.saveData.date)) / 86400000;
    assert.equal(days,32,'All 32 days should persist across month end');
  }
  assert.ok(Date.parse(next[0].saveData.date)>Date.parse(campaign.saveData.date),
    'The resumed campaign must advance at least one day and save again');
  console.log('PASS offline reload, continue and next day:',next[0].saveData.date);
  const retained = await page.evaluate(async () => {
    const keys = (await caches.keys()).filter(n =>
      n === 'lcs-new-age-QA' || n === 'flutter-app-cache' || n.endsWith(':old'));
    const marks = await Promise.all(keys.map(async n =>
      (await (await caches.open(n)).match('/sentinel'))?.text()));
    return [localStorage.getItem('flutter.lastGameId'),
      localStorage.getItem('flutter.savedGameIds'),
      localStorage.getItem('flutter.savedGame999'), ...marks];
  });
  assert.deepEqual(retained, ['999','["999"]','"{}"','keep','keep','keep']);
  assert.deepEqual(errors,[]);
  console.log('PASS save, preference and offline cache isolation');
} catch (error) {
  if (page) await page.screenshot({path:evidence+'/campaign-failure.png'}).catch(()=>{});
  throw error;
} finally {
  await browser?.close();
  server.closeAllConnections();
  server.close();
}
