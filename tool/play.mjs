import {access, readFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import {join} from 'node:path';
import {serve} from './offline_test/serve.mjs';

const editor = process.argv[2] === '--editor';
const pack = editor || process.argv[2] === '--base' ? '' : (process.argv[2] ?? '');
if (pack && !/^[a-z][a-z0-9_-]{0,47}$/.test(pack)) throw Error('Invalid pack name.');
const port = Number(process.argv[3] ?? (editor ? 18477 : pack ? 18475 : 18474));
if (!Number.isInteger(port) || port < 1 || port > 65535) throw Error('Invalid port.');
const folder = editor ? 'map-editor' : pack ? 'web-' + pack : 'web';
const root = fileURLToPath(new URL('../build/' + folder + '/', import.meta.url));
try {
  await access(join(root, 'main.dart.js'));
  const worker = await readFile(join(root, 'sw.js'), 'utf8');
  if (worker.includes('// build: manifest')) throw Error('Missing offline manifest.');
} catch {
  console.error('Build the preview first with .\\play.ps1 -Rebuild' +
    (editor ? ' -Editor' : pack ? ' -Pack ' + pack : ''));
  process.exit(1);
}
try {
  const {origin} = await serve(root, '/', port);
  console.log('Terra Vitae development fork | ' +
    (editor ? 'New Age map editor' : 'New Age engine preview' + (pack ? ' | pack ' + pack : '')));
  console.log('Open ' + origin + '/ in your browser. Stop with Ctrl+C.');
} catch (error) {
  console.error(error.code === 'EADDRINUSE'
    ? 'Port '+port+' is busy. Check for an existing preview, or choose another port with .\\play.ps1 -Port NUMBER.'
    : error.message);
  process.exitCode = 1;
}
