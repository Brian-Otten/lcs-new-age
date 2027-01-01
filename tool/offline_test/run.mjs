import {spawnSync} from 'node:child_process';
import {existsSync} from 'node:fs';
import {resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

const root = fileURLToPath(new URL('../../', import.meta.url));
const browsers = resolve(root, '../.local/browsers');
if (!process.env.PLAYWRIGHT_BROWSERS_PATH && existsSync(browsers)) {
  process.env.PLAYWRIGHT_BROWSERS_PATH = browsers;
}
const args = process.argv.slice(2);
const extended = args.includes('--extended');
const positional = args.filter(arg => arg !== '--extended');
const [mode = '--terra', pack = ''] = positional;
const editor = mode === '--editor';
const preview = mode === '--preview';
if (positional.length > 2 || !['--terra','--preview','--editor'].includes(mode) || (editor && pack)) {
  throw Error('Usage: node tool/offline_test/run.mjs [--terra [PACK] | --preview [PACK] | --editor] [--extended]');
}
if (pack && !/^[a-z][a-z0-9_-]{0,47}$/.test(pack)) throw Error('Invalid pack name.');
const output = editor ? 'build/map-editor' :
  (preview ? 'build/web' : 'build/terra-web') + (pack ? '-' + pack : '');
if (!existsSync(resolve(root, output, 'main.dart.js'))) {
  throw Error('Build ' + output + ' first with play.ps1 -BuildOnly.');
}
const checks = editor ? [['offline', '/'], ['editor']] : preview ? [
  ['offline', '/'],
  ['campaign', 'lcs_terra_vitae_preview' + (pack ? '_pack_' + pack : ''),
    ...(extended ? ['--extended'] : [])],
  ...(pack ? [['broken_pack', pack]] : [
    ['migration'], ['save_menu'], ['focus'], ['focus', '--host-platform'],
  ]),
] : [
  ['terra', 'chromium', '/', '--site', '--backups', '--menus'],
  ...(extended ? [
    ['terra', 'chromium', '/game/', '--site', '--codec'],
    ['terra', 'webkit', '/terra/', '--site'],
  ] : []),
];
for (const [test, ...args] of checks) {
  console.log('\nRunning ' + test + ' ' + args.join(' '));
  const result = spawnSync(process.execPath, ['tool/offline_test/test_' + test + '.mjs', output, ...args],
    {cwd: root, stdio: 'inherit', timeout: 240_000});
  if (result.error) throw result.error;
  if (result.status !== 0) process.exit(result.status ?? 1);
}
console.log('\nPassed all ' + checks.length + ' checks against ' + output + '.');
