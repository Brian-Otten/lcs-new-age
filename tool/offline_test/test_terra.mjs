import assert from 'node:assert/strict';
import {mkdir} from 'node:fs/promises';
import {resolve} from 'node:path';
import {chromium, webkit} from 'playwright';
import {serve} from './serve.mjs';

const root = resolve(process.argv[2] ?? 'build/terra-web');
const engine = process.argv[3] ?? 'chromium';
const base = process.argv[4] ?? '/';
const evidence = 'build/verification/terra-' + engine;
const {server, origin} = await serve(root, base);
const title = 'Liberal Crime Squad - Terra Vitae mod';
const hq = 'Live to fight EVIL another day';
const errors = [];
let browser, page;
await mkdir(evidence, {recursive:true});

try {
  browser = await ({chromium, webkit}[engine]).launch();
  const context = await browser.newContext({viewport:{width:1280, height:720}});
  await context.route(/^https?:\/\/(?!127\.0\.0\.1:)/, async route => {
    errors.push('External resource requested: ' + route.request().url());
    await route.abort();
  });
  // Observe terminal output at the worker boundary. All input goes through
  // the real browser keyboard, FocusNode, ConsoleWidget and Dart bridge.
  await context.addInitScript(() => {
    window.observed = {frame:0, text:'', tracks:[], position:-1, exited:false, error:null};
    const output = window.observed;
    const OriginalWorker = window.Worker;
    window.Worker = class extends OriginalWorker {
      constructor(url, options) {
        super(url, options);
        if (options?.name !== 'Terra Vitae') return;
        this.addEventListener('message', ({data}) => {
          if (data.type === 'music') output.tracks.push(data.data);
          if (data.type === 'exit') output.exited = true;
          if (data.type === 'error') output.error = data.data;
          if (data.type !== 'frame') return;
          let chars = '';
          for (let i=0; i<data.bytes.length; i+=3) {
            const c = data.bytes[i];
            chars += c >= 32 && c < 127 ? String.fromCharCode(c) : '#';
            if ((i+3) % 240 === 0) chars += '\n';
          }
          output.text = chars.replace(/ +$/gm,'').trimEnd();
          output.position = data.position;
          output.frame++;
        });
      }
    };
  });
  page = await context.newPage();
  page.on('requestfailed', r => console.warn('Request failed', r.url(), r.failure()?.errorText));
  page.on('pageerror', e => { errors.push(e.message); console.error(e); });
  page.on('console', m => {
    if (m.type() === 'error') errors.push(m.location().url + ' ' + m.text());
    if (m.type() !== 'debug' && m.type() !== 'info') console.log(m.type(), m.text().slice(0,350));
  });
  const result = () => page.evaluate(() => window.observed);
  const capture = async name => {
    await page.waitForTimeout(300);
    await page.screenshot({path:evidence+'/'+name+'.png'});
  };
  async function waitForTitle() {
    await page.waitForFunction(title => observed.text.includes(title) || observed.error, title, {timeout:45000});
    const state = await result();
    assert.equal(state.error, null);
    assert.ok(state.tracks.some(s => s?.endsWith('titlemode.ogg')));
  }
  async function press(key) {
    const before = (await result()).frame;
    await page.keyboard.press(key, {delay:35});
    await page.waitForFunction(before =>
      observed.frame > before || observed.error || observed.exited, before, {timeout:7500});
    const state = await result();
    assert.equal(state.error, null);
    if (process.env.TV_TRACE) console.log(key, state.text.trim().replace(/\s+/g,' ').slice(0,96));
    return state;
  }
  await page.goto(origin+base);
  await waitForTitle();
  await capture('title');
  assert.match((await press('m')).text, /turn on some Music/);
  assert.match((await press('m')).text, /turn off the Music/);
  assert.match((await press('Space')).text, /Advanced Gameplay Options/);
  await capture('options');
  assert.match((await press('Space')).text, /Your Agenda/);
  assert.match((await press('Space')).text, /Fires of Civil War/);
  await capture('war');
  let state = await result();
  let prompted = false;
  for (let i=0; i<70 && !state.text.includes(hq); ++i) {
    if (state.text.includes('What is your name to the People?')) {
      assert.ok(state.position >= 0);
      assert.ok(!prompted);
      prompted = true;
      for (const key of ['t','e','s','t','x','Backspace']) await press(key);
      await capture('alias');
      state = await press('Enter');
    } else {
      state = await press(state.text.includes('Insight into a Revolution:') ? 'a' : 'Space');
    }
  }
  assert.ok(prompted);
  assert.ok(state.text.includes(hq), state.text);
  assert.match(state.text, /1 test +/);
  await capture('hq');
  for (let day=2;day<=3;day++) {
    state = await press('w');
    for (let i=0;!state.text.includes(hq) && i<12;i++) state=await press('Space');
    assert.ok(state.text.includes('Jan. '+day+', 2009'), state.text);
  }
  const header = state.text.split('\n')[0];
  await press('x');
  await page.waitForFunction(() => observed.exited || observed.error);
  assert.ok((await result()).exited);
  console.log('Saved', header.trim());
  await page.evaluate(async () => { await navigator.serviceWorker.ready; });
  await context.setOffline(true);
  await page.reload();
  await waitForTitle();
  state = await press('Space');
  assert.equal(state.text.split('\n')[0], header);
  assert.match(state.text, /1 test +/);
  assert.ok(state.text.includes(hq), state.text);
  await capture('reloaded');
  state = await press('w');
  for (let i=0;!state.text.includes(hq) && i<12;i++) state=await press('Space');
  assert.ok(state.text.includes('Jan. 4, 2009'), state.text);
  await press('x');
  await page.waitForFunction(() => observed.exited || observed.error);
  assert.ok((await result()).exited);
  assert.deepEqual(errors, []);
  console.log('PASS', engine, 'Terra Vitae founder, audio toggles, autosave, exit, offline reload and next day.');
} catch (error) {
  if (page) {
    console.error(await page.evaluate(() => window.observed).catch(() => undefined));
    await page.screenshot({path:evidence+'/failure.png'}).catch(() => {});
  }
  throw error;
} finally {
  await browser?.close();
  server.closeAllConnections();
  server.close();
}
