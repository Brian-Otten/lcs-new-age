import assert from 'node:assert/strict';
import { devices, webkit } from 'playwright';
import { PNG } from 'pngjs';
import { serve } from './serve.mjs';
import { mkdir } from 'node:fs/promises';

await mkdir('build/verification', {recursive:true});
const {server, origin:url} = await serve(process.argv[2] ?? 'build/web');

let browser;
try {
  browser = await webkit.launch();
  const page = await browser.newPage({ ...devices['iPad (gen 7) landscape'], deviceScaleFactor: 1 });
  // The Windows WebKit device preset adjusts the viewport and user agent
  // but leaves the platform at Win32. Flutter chooses its input layer from
  // navigator.platform, so explicitly emulate iPad platform and touch data.
  const hostPlatform = process.argv[3] === '--host-platform';
  if (!hostPlatform) await page.addInitScript(() => {
    Object.defineProperty(navigator, 'platform', {get: () => 'iPad'});
    Object.defineProperty(navigator, 'maxTouchPoints', {get: () => 5});
  });
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  await page.goto(url + '/');
  console.log('Platform and touch points', await page.evaluate(() => [navigator.platform, navigator.maxTouchPoints]));
  await page.waitForFunction(() => localStorage.getItem('lcs_terra_vitae_preview.has_migrated_to_indexeddb') === 'true', null, {timeout: 45000});
  const pixels = async name => {
    await page.waitForTimeout(1000);
    const png = PNG.sync.read(await page.screenshot({path: 'build/verification/' + (hostPlatform ? 'host-' : '') + name + '.png'}));
    let text = 0;
    for (let i=0; i<png.data.length; i+=4) if (png.data[i]+png.data[i+1]+png.data[i+2]>270) text++;
    console.log(name, png.width, png.height, 'lit pixels', text);
    return text;
  };
  const until = async (label, condition) => {
    for (let i = 0; i < 12; i++) {
      // Hover in blank space so the headless WebKit compositor paints the
      // latest Flutter frame. This does not change focus or click a control.
      if (i > 0) await page.mouse.move(175 + i*11, 155);
      const current = await pixels(label);
      if (condition(current)) return current;
    }
    throw new Error('View did not settle on ' + label);
  };
  const before = await until('tablet-before', n => n > 20000);
  const viewport = page.viewportSize();
  await page.touchscreen.tap(Math.round(viewport.width * 0.50), Math.round(viewport.height * 0.45));
  const focused = await until('tablet-focused', n => n > before * 0.9);
  console.log(await page.evaluate(() => [navigator.userAgent, document.activeElement.tagName, window.scrollY]));
  if (!hostPlatform) assert.equal(await page.evaluate(() => document.activeElement.tagName), 'TEXTAREA');
  await page.keyboard.press('o');
  const options = await until('tablet-options', n => n > 1500 && n < 10000);
  await page.keyboard.press('b');
  const back = await until('tablet-return', n => n > before * 0.9);
  assert.ok(before > 5000 && focused > before * 0.9);
  assert.ok(options > 100 && options < before * 0.9);
  assert.ok(back > before * 0.9);
  assert.deepEqual(errors, []);
  console.log('PASS WebKit', hostPlatform ? 'host platform' : 'iPad emulation', 'kept the console visible through focus, options and return');
} finally {
  await browser?.close();
  server.closeAllConnections();
  server.close();
}
