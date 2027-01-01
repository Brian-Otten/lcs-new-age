import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFile} from 'node:fs/promises';

// Call after a real game has saved twice. The caller deliberately disables
// networking before reaching either this utility or the game again.
export async function testBackups(page, base, capture) {
  await page.goto(base + 'saves.html');
  await page.waitForSelector('#export:enabled');
  assert.match(await page.locator('#summary').textContent(),/January 4, 2009/);
  const profile = await page.locator('#profile').textContent();
  await capture('backups');
  async function exportFile(id) {
    const [download] = await Promise.all([page.waitForEvent('download'),page.click('#'+id)]);
    return readFile(await download.path());
  }
  await page.evaluate(() => {
    const create = URL.createObjectURL;
    URL.createObjectURL = () => { throw Error('Download unavailable'); };
    try { document.getElementById('export').click(); }
    finally { URL.createObjectURL = create; }
  });
  assert.match(await page.textContent('#status'),/Download unavailable/);
  const bytes = await exportFile('export');
  const raw = JSON.parse(bytes.toString());
  const record = await exportFile('record');
  assert.deepEqual(record,Buffer.from(raw.files['TVRecord.txt'],'base64'));
  assert.equal(raw.profile,profile);
  assert.equal(Buffer.from(raw.files['saveTV3.0.dat'],'base64').readInt32LE(30),4);

  async function choose(obj) {
    const [picker] = await Promise.all([page.waitForEvent('filechooser'),page.click('#choose')]);
    await picker.setFiles({name:'slot.tvsave',mimeType:'application/json',buffer:Buffer.from(JSON.stringify(obj))});
  }
  await choose({...raw,profile:'unrelated'});
  await page.waitForFunction(() => document.getElementById('status').textContent.includes('different'));
  assert.equal(await page.locator('#review').isVisible(),false);
  // An impossible date must fail even with a matching file checksum.
  const invalidDate = structuredClone(raw);
  const february = Buffer.from(invalidDate.files['saveTV3.0.dat'],'base64');
  february.writeInt32LE(29,30);
  february.writeInt32LE(2,34);
  invalidDate.files['saveTV3.0.dat'] = february.toString('base64');
  invalidDate.hashes['saveTV3.0.dat'] = createHash('sha256').update(february).digest('hex');
  await choose(invalidDate);
  await page.waitForFunction(() => document.getElementById('status').textContent.includes('integrity'));
  assert.equal(await page.locator('#review').isVisible(),false);
  assert.match(await page.locator('#summary').textContent(),/January 4, 2009/);
  await choose(raw);
  await page.waitForSelector('#review');
  await page.click('#cancel');
  const damaged = structuredClone(raw);
  const corrupt = Buffer.from(damaged.files['saveTV3.0.dat'],'base64');
  corrupt[600] ^= 1;
  damaged.files['saveTV3.0.dat'] = corrupt.toString('base64');
  await choose(damaged);
  await page.waitForFunction(() => document.getElementById('status').textContent.includes('integrity'));
  assert.equal(await page.locator('#review').isVisible(),false);
  await choose(raw);
  await page.waitForSelector('#review');
  await page.click('#cancel');
  assert.equal(await page.locator('#review').isVisible(),false);

  // The earlier tab may never replace a newer transaction from another tab.
  await choose(raw);
  await page.waitForSelector('#review');
  const before = await page.evaluate(async profile => {
    const slot = await TerraStorage.open(profile);
    const original = await slot.read();
    const files = await TerraStorage.verify(original.current);
    const separate = await TerraStorage.open('qa_other');
    if (Object.keys(await separate.load()).length) throw Error('Cross-profile leak');
    await separate.write(files);
    await separate.write({'TVRecord.txt':files['TVRecord.txt']});
    const cleared = await separate.read();
    if (cleared.previous || cleared.current.files[TerraStorage.save]) throw Error('Deletion reversed');
    separate.close();
    // A real save by the other client advances the revision.
    const previous = await TerraStorage.verify(original.previous);
    if (!previous[TerraStorage.save]) throw Error('Expected last good copy');
    const revision = await slot.write(previous);
    slot.close();
    return revision;
  },profile);
  await page.click('#confirm');
  await page.waitForFunction(() => document.getElementById('status').textContent.includes('Another window'));
  assert.equal(await page.evaluate(async profile => {
    const db = await TerraStorage.open(profile);
    const data = await db.read();
    db.close();
    return data.revision;
  },profile),before);

  // Simulate partial persistent storage damage after a valid snapshot. The
  // recovery path must leave an intact copy and require a deliberate click.
  await page.evaluate(async profile => {
    const db = await new Promise((ok,fail) => {
      const req = indexedDB.open(TerraStorage.name);
      req.onsuccess = () => ok(req.result);
      req.onerror = () => fail(req.error);
    });
    await new Promise((ok,fail) => {
      const tx = db.transaction('campaigns','readwrite');
      const table = tx.objectStore('campaigns');
      const req = table.get(profile);
      req.onsuccess = () => {
        const data = req.result;
        data.current.files[TerraStorage.save][100] ^= 1;
        table.put(data,profile);
      };
      tx.oncomplete = ok;
      tx.onabort = () => fail(tx.error);
    });
    db.close();
  },profile);
  await page.reload();
  await page.waitForSelector('#recover');
  assert.equal(await page.locator('#export').isDisabled(),true);
  const healthy = Buffer.from(raw.files['saveTV3.0.dat'],'base64');
  // The stale-window test changed the active revision to the previous day.
  const stored = await page.evaluate(async profile => {
    const slot = await TerraStorage.open(profile);
    const data = await slot.read();
    slot.close();
    return Array.from(data.current.files[TerraStorage.save]);
  },profile);
  assert.deepEqual(await exportFile('damaged'),Buffer.from(stored));
  assert.notDeepEqual(Buffer.from(stored),healthy);
  await page.click('#recover');
  await page.keyboard.press('Escape');
  assert.equal(await page.locator('#review').isVisible(),false);
  assert.equal(await page.locator('#recover').evaluate(el => el === document.activeElement),true);
  await page.click('#recover');
  await page.click('#confirm');
  await page.waitForFunction(() => document.getElementById('status').textContent.includes('restored'));
  assert.deepEqual(JSON.parse((await exportFile('export')).toString()).files,raw.files);
  assert.equal(await page.locator('#damaged').isVisible(),false);
  await choose(raw);
  await page.waitForSelector('#review');
  await page.click('#confirm');
  await page.waitForFunction(() => document.getElementById('status').textContent.includes('restored'));
  assert.deepEqual(JSON.parse((await exportFile('export')).toString()).files,raw.files);
  console.log('PASS offline backup download, import, profile isolation, endgame deletion, stale tab and corruption recovery.');
}
