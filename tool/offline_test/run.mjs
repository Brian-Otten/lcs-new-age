import {spawnSync} from 'node:child_process';
import {existsSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

const root = fileURLToPath(new URL('../../', import.meta.url));
const browsers = resolve(root, '../.local/browsers');
if (!process.env.PLAYWRIGHT_BROWSERS_PATH && existsSync(browsers)) {
  process.env.PLAYWRIGHT_BROWSERS_PATH = browsers;
}
const editor = process.argv[2] === '--editor';
const pack = editor ? '' : (process.argv[2] ?? '');
if (pack && !/^[a-z][a-z0-9_-]{0,47}$/.test(pack)) throw Error('Invalid pack name.');
const output = editor ? 'build/map-editor' : pack ? 'build/web-' + pack : 'build/web';
if (!existsSync(resolve(root, output, 'main.dart.js'))) {
  throw Error('Build ' + output + ' first with play.ps1 -BuildOnly.');
}
const checks = editor ? [['offline', '/'], ['editor']] : [
  ['offline', '/'],
  ['campaign', 'lcs_terra_vitae_preview' + (pack ? '_pack_' + pack : '')],
  ...(pack ? [['broken_pack', pack]] : [
    ['migration'], ['save_menu'], ['focus'], ['focus', '--host-platform'],
  ]),
];
for (const [test, ...args] of checks) {
  console.log('\nRunning ' + test + ' ' + args.join(' '));
  const result = spawnSync(process.execPath, ['tool/offline_test/test_' + test + '.mjs', output, ...args],
    {cwd: root, stdio: 'inherit', timeout: 240_000});
  if (result.error) throw result.error;
  if (result.status !== 0) process.exit(result.status ?? 1);
}
console.log('\nPassed all ' + checks.length + ' checks against ' + output + '.');
