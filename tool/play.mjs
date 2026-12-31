import {access, readFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import {join} from 'node:path';
import {spawn} from 'node:child_process';
import {serve} from './offline_test/serve.mjs';

const open = process.argv.includes('--open');
const saves = process.argv.includes('--saves');
const args = process.argv.slice(2).filter(s => s !== '--open' && s !== '--saves');
const editor = args[0] === '--editor';
const preview = args[0] === '--preview' || args[0] === '--base';
const pack = args[0] === '--terra' || args[0] === '--preview' ? (args[1] ?? '') : '';
if (pack && !/^[a-z][a-z0-9_-]{0,47}$/.test(pack)) throw Error('Invalid pack name.');
const slot = editor || args[0] === '--base' || args[0] === '--stock' ? 1 : 2;
const port = Number(args[slot] ?? (editor ? 18477 : preview ? (pack ? 18475 : 18474) : pack ? 18481 : 18480));
if (!Number.isInteger(port) || port < 1 || port > 65535) throw Error('Invalid port.');
const folder = editor ? 'map-editor' : (preview ? 'web' : 'terra-web') + (pack ? '-' + pack : '');
const root = fileURLToPath(new URL('../build/' + folder + '/', import.meta.url));
function openBrowser(origin) {
  if (!open) return;
  const tool = process.platform === 'win32' ? 'explorer.exe' :
    process.platform === 'darwin' ? 'open' : 'xdg-open';
  const url = origin + (saves ? '/saves.html' : '/');
  const child = spawn(tool, [url], {detached:true, stdio:'ignore', windowsHide:true});
  child.on('error', () => console.log('Open ' + url + ' in your browser.'));
  child.unref();
}
try {
  await access(join(root, 'main.dart.js'));
  if (!editor && !preview) {
    await access(join(root, 'terra/simulation.js'));
    const config = JSON.parse(await readFile(join(root, 'terra/content.json'), 'utf8'));
    if (config.simulation !== 'dart') throw Error('A previous edition needs a rebuild.');
    if (config.profile !== (pack || 'stock')) throw Error('Incorrect profile.');
  }
  const worker = await readFile(join(root, 'sw.js'), 'utf8');
  if (worker.includes('// build: manifest')) throw Error('Missing offline manifest.');
} catch {
  console.error('Build this edition first with .\\play.ps1 -Rebuild' +
    (editor ? ' -Editor' : preview ? ' -Preview' : '') + (pack ? ' -Pack ' + pack : ''));
  process.exit(1);
}
try {
  const {origin} = await serve(root, '/', port);
  console.log((editor ? 'Map editor' : preview ? 'New Age comparison build' :
    'Liberal Crime Squad | Terra Vitae 3.0.2') + (pack ? ' | pack ' + pack : ''));
  console.log('Open ' + origin + '/ in your browser. Stop with Ctrl+C.');
  if (!editor && !preview) console.log('Manage backups at ' + origin + '/saves.html');
  openBrowser(origin);
} catch (error) {
  if (error.code === 'EADDRINUSE' && open) {
    const origin = 'http://127.0.0.1:' + port;
    const copy = await fetch(origin + '/sw.js', {redirect:'error', signal:AbortSignal.timeout(2000)})
      .then(r => r.text()).catch(() => null);
    if (copy === await readFile(join(root, 'sw.js'), 'utf8')) {
      openBrowser(origin);
      process.exit(0);
    }
  }
  console.error(error.code === 'EADDRINUSE'
    ? 'Port '+port+' is busy. Check for an existing game, or choose another port with .\\play.ps1 -Port NUMBER.'
    : error.message);
  process.exitCode = 1;
}
