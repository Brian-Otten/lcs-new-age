import assert from 'node:assert/strict';
import {mkdir, readFile} from 'node:fs/promises';
import {resolve} from 'node:path';
import {chromium, webkit} from 'playwright';
import {serve} from './serve.mjs';
import {testBackups} from './terra_backups.mjs';

const root = resolve(process.argv[2] ?? 'build/terra-web');
const content = JSON.parse(await readFile(resolve(root, 'terra/content.json'), 'utf8'));
assert.equal(content.simulation, 'dart', 'Expected the Dart campaign');
const worker = await readFile(resolve(root, 'sw.js'), 'utf8');
assert.ok(worker.includes('"terra/simulation.js"'));
assert.ok(!worker.includes('"terra/simulation.wasm"'));
assert.ok(!worker.includes('"terra/session.js"'));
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
  await context.addInitScript(forceCodec => {
    window.observed = {frame:0, text:'', tracks:[], position:-1, exited:false, error:null,
      playable:[], audioErrors:[], pcm:0,
      audioContext: !!(window.AudioContext || window.webkitAudioContext)};
    const output = window.observed;
    window.Audio = new Proxy(window.Audio, {
      construct(ctor, args) {
        const element = Reflect.construct(ctor, args);
        if (forceCodec) {
          const canPlayType = element.canPlayType.bind(element);
          element.canPlayType = type => type.includes('ogg') ? '' : canPlayType(type);
        }
        element.addEventListener('canplay', () => output.playable.push(element.duration));
        element.addEventListener('error', () => {
          if (element.hasAttribute('src')) output.audioErrors.push(element.error?.code);
        });
        return element;
      },
    });
    const OriginalWorker = window.Worker;
    window.Worker = class extends OriginalWorker {
      constructor(url, options) {
        super(url, options);
        if (options?.name === 'Vorbis') this.addEventListener('message', ({data}) => {
          if (data.bytes && new DataView(data.bytes).getUint32(0) === 0x52494646) {
            output.pcm = data.bytes.byteLength;
          }
        });
        if (options?.name !== 'Terra Vitae') return;
        this.addEventListener('message', ({data}) => {
          if (data.type === 'music') output.tracks.push(data.data);
          if (data.type === 'exit') output.exited = true;
          if (data.type === 'error') output.error = data.data;
          if (data.type === 'saveFailure') output.failures = (output.failures ?? 0) + 1;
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
  }, process.argv.includes('--codec'));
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
  async function checkAudio() {
    await page.waitForFunction(() => observed.playable.length || observed.audioErrors.length,
      null, {timeout:20000});
    const state = await result();
    if (engine === 'webkit' && process.platform === 'win32' && !state.audioContext &&
        state.audioErrors.length && state.audioErrors.every(code => code === 4)) {
      // Playwright's Windows WebKit lacks both Web Audio and a working media
      // backend, including for a standalone PCM WAV. Verify decoding separately.
      assert.ok(state.pcm > 44100);
      console.log('SKIP playback on Windows WebKit without a media device. PCM bytes:', state.pcm);
      return;
    }
    assert.deepEqual(state.audioErrors, []);
    assert.ok(state.playable.some(seconds => seconds > 1));
    if (process.argv.includes('--codec')) assert.ok(state.pcm > 44100);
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
  await checkAudio();
  await capture('title');
  if (process.argv.includes('--clicks')) {
    // At the fixed 1280x720 viewport, the title music prompt is row 21.
    await page.mouse.click(640, 140);
    await page.mouse.click(640, 558);
    await page.waitForFunction(() => observed.text.includes('turn on some Music'));
    await press('m');
    console.log('PASS blank click ignored and title music toggled by mouse.');
  }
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
  if (process.argv.includes('--clicks')) {
    await page.mouse.click(740, 558);
    await page.waitForFunction(() => observed.text.includes('Vice President'));
  } else {
    await press('l');
  }
  const agenda = (await result()).text;
  assert.match(agenda, /Vice President/);
  const issues = (await press('PageDown')).text;
  assert.match(issues, /The Status of the Liberal Agenda/);
  assert.notEqual(issues, agenda);
  assert.equal((await press('PageUp')).text, agenda);
  assert.match((await press('Space')).text, /Live to fight EVIL another day/);
  if (process.argv.includes('--site')) {
    assert.match((await press('f')).text, /Where will the Squad go/);
    await press('a');
    assert.match((await press('e')).text, /Going to Bank/);
    state = await press('w');
    for (let i=0;!state.text.includes('G - Get Loot') && i<12;i++) state=await press('Space');
    assert.match(state.text, /G - Get Loot/);
    await capture('bank');
    await press('m');
    await capture('map');
    await press('Space');
    state = await press('w');
    for (let i=0;!state.text.includes(hq) && i<12;i++) state=await press('Space');
    assert.match(state.text, /Jan\. 2, 2009/);
  }
  for (let day=process.argv.includes('--site') ? 3 : 2;day<=3;day++) {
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
  await checkAudio();
  await capture('reloaded');
  state = await press('w');
  for (let i=0;!state.text.includes(hq) && i<12;i++) state=await press('Space');
  assert.ok(state.text.includes('Jan. 4, 2009'), state.text);
  await press('x');
  await page.waitForFunction(() => observed.exited || observed.error);
  assert.ok((await result()).exited);
  if (process.argv.includes('--backups')) {
    await testBackups(page, origin+base, capture);
    await page.goto(origin+base);
    await waitForTitle();
    assert.match((await press('Space')).text, /Jan\. 4, 2009/);
    // Create a genuine revision conflict in this isolated browser profile.
    const other = await context.newPage();
    await other.goto(origin+base+'saves.html');
    await other.waitForSelector('#export:enabled');
    await other.evaluate(async profile => {
      const slot = await TerraStorage.open(profile);
      await slot.write(await slot.load());
      slot.close();
    },content.profile);
    await page.bringToFront();
    await page.keyboard.press('x');
    await page.waitForFunction(() => observed.failures === 1);
    await page.keyboard.press('r');
    await page.waitForFunction(() => observed.failures === 2);
    const [download] = await Promise.all([page.waitForEvent('download'),page.keyboard.press('e')]);
    await other.setInputFiles('#file',await download.path());
    await other.waitForSelector('#review');
    assert.match(await other.textContent('#incoming'),/January 4, 2009/);
    assert.equal((await result()).exited,false);
    await other.close();
    console.log('PASS stale game stays paused, retry respects conflict, pending export validates.');
  }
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
