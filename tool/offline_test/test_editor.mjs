import assert from 'node:assert/strict';
import {mkdir, readFile} from 'node:fs/promises';
import {chromium} from 'playwright';
import {PNG} from 'pngjs';
import {serve} from './serve.mjs';

const evidence = 'build/verification/editor';
await mkdir(evidence, {recursive:true});
const {server, origin} = await serve(process.argv[2] ?? 'build/map-editor');
const width = 1360;
let browser, page;
try {
  browser = await chromium.launch();
  const context = await browser.newContext({viewport:{width, height:880}, acceptDownloads:true});
  page = await context.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  page.on('console', message => {
    if (message.type() === 'error') errors.push(message.text());
  });
  const clickTool = async position => {
    // At device scale 1, Flutter's compact density yields 26px buttons.
    await page.mouse.click(width - 25 - 26 * position, 32, {delay:80});
    await page.mouse.move(5, 5);
  };
  const capture = async name => {
    await page.waitForTimeout(800);
    await page.screenshot({path:evidence+'/'+name+'.png'});
    const png = PNG.sync.read(await page.screenshot({clip:{x:30, y:135, width:1300, height:430}}));
    return png.data;
  };
  const difference = (a,b) => {
    let count = 0;
    for (let i=0; i<a.length; i+=4) if (a[i]!==b[i] || a[i+1]!==b[i+1] || a[i+2]!==b[i+2]) count++;
    return count;
  };
  await page.goto(origin+'/');
  await page.waitForSelector('flutter-view', {state:'attached',timeout:60000});
  await page.evaluate(() => navigator.serviceWorker.ready.then(() => true));
  await page.waitForTimeout(2500);
  const original = await capture('bank');
  const [download] = await Promise.all([page.waitForEvent('download',{timeout:15000}), clickTool(0)]);
  assert.match(download.suggestedFilename(), /^mapCSV_Bank\.zip$/i);
  const file = evidence + '/mapCSV_Bank.zip';
  await download.saveAs(file);
  const zip = await readFile(file);
  assert.equal(zip.subarray(0,2).toString(), 'PK');
  for (const kind of ['Tiles','Specials']) assert.ok(zip.includes('mapCSV_Bank_'+kind+'.csv'));
  console.log('PASS real editor export:',download.suggestedFilename(),zip.length,'bytes');

  await clickTool(1);
  const blank = await capture('blank');
  const changed = difference(original,blank);
  assert.ok(changed>2000, 'New blank map must clear the bank layout, got '+changed+' changed pixels.');
  const choose = async files => {
    const [chooser] = await Promise.all([page.waitForEvent('filechooser',{timeout:15000}), clickTool(2)]);
    await chooser.setFiles(files);
    await page.waitForTimeout(1100);
  };
  await choose(file);
  const imported = await capture('imported');
  assert.ok(difference(original,imported)<40, 'Reimport must restore the original map.');
  await choose({name:'invalid.zip',mimeType:'application/zip',buffer:Buffer.from('bad archive')});
  const retained = await capture('invalid');
  assert.ok(difference(original,retained)<40, 'Bad input must preserve the layout.');
  assert.deepEqual(errors,[]);
  assert.deepEqual(await page.evaluate(async () => (await indexedDB.databases()).map(x=>x.name)),[]);
  console.log('PASS clear, import, reject malformed archive and retain original map. No campaign database opened.');
} catch (error) {
  if (page) await page.screenshot({path:evidence+'/failure.png'}).catch(()=>{});
  throw error;
} finally {
  await browser?.close();
  server.closeAllConnections();
  server.close();
}
