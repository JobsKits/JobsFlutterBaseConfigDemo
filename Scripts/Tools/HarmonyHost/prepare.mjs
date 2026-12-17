import { spawnSync } from 'node:child_process';
import { accessSync, constants, copyFileSync, existsSync, lstatSync, mkdirSync, realpathSync, writeFileSync } from 'node:fs';
import { dirname, isAbsolute, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const args = process.argv.slice(2);
if (args.length < 1 || args.length > 2 || args.includes('')) {
  console.error('用法：node Scripts/Tools/HarmonyHost/prepare.mjs [鸿蒙 Flutter 可执行文件] <新目录>');
  process.exit(2);
}

const output = resolve(args[args.length - 1]);
const templates = dirname(fileURLToPath(import.meta.url));
const resolver = resolve(templates, '../flutter.rb/flutter.rb');

function requireNewDestination() {
  if (lstatSync(output, { throwIfNoEntry: false })) {
    console.error('目标已存在，请指定新目录：' + output);
    process.exit(2);
  }
}

requireNewDestination();
const selected = spawnSync('ruby', [resolver, 'ohos', 'sdk-path'], {
  encoding: 'utf8',
  stdio: ['inherit', 'pipe', 'inherit'],
});
if (selected.error) throw selected.error;
if (selected.status !== 0) process.exit(selected.status ?? 1);

const flutter = selected.stdout.replace(/\r?\n$/, '');
if (!isAbsolute(flutter) || /[\r\n\0]/.test(flutter)) {
  throw new Error('鸿蒙 SDK 入口须返回一行 Flutter 可执行文件的绝对路径。');
}
accessSync(flutter, constants.X_OK);

// 旧调用可以核对已选 SDK，但不能借传参切到其他版本。
if (args.length === 2 && realpathSync(args[0]) !== realpathSync(flutter)) {
  console.error('指定的 Flutter 与项目选定的鸿蒙稳定版不一致，请只传新目录。');
  process.exit(2);
}

requireNewDestination();
const created = spawnSync(flutter, [
  'create',
  '--platforms=ohos',
  '--project-name=jobs_harmony_native_demo',
  '--org=com.jobs.demo',
  '--empty',
  '--no-pub',
  output,
], { stdio: 'inherit' });

if (created.error) throw created.error;
if (created.status !== 0) process.exit(created.status ?? 1);

const entryability = join(output, 'ohos', 'entry', 'src', 'main', 'ets', 'entryability');
if (!existsSync(join(entryability, 'EntryAbility.ets'))) {
  throw new Error('The Flutter SDK did not generate the expected OpenHarmony entry ability.');
}

for (const name of ['EntryAbility.ets', 'JobsNativeDemoPlugin.ets', 'JobsNativeDatabase.ets']) {
  copyFileSync(join(templates, 'entryability', name), join(entryability, name));
}
mkdirSync(join(output, 'lib'), { recursive: true });
copyFileSync(join(templates, 'main.dart.tmpl'), join(output, 'lib', 'main.dart'));
writeFileSync(join(output, 'pubspec.yaml'), `name: jobs_harmony_native_demo
description: Verification host for Flutter to ArkTS and HarmonyOS RDB.
publish_to: none
version: 1.0.0+1
environment:
  sdk: '>=3.10.0 <4.0.0'
dependencies:
  flutter:
    sdk: flutter
flutter:
  uses-material-design: true
`);
console.log('OpenHarmony verification host created at ' + output);
