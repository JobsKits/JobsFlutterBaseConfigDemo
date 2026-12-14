import { spawnSync } from 'node:child_process';
import { accessSync, constants, copyFileSync, existsSync, mkdirSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const [, , sdkExecutable, outputDirectory] = process.argv;
if (!sdkExecutable || !outputDirectory) {
  console.error('Usage: node Scripts/Tools/HarmonyHost/prepare.mjs <OpenHarmony flutter executable> <new directory>');
  process.exit(2);
}

const flutter = resolve(sdkExecutable);
const output = resolve(outputDirectory);
const templates = dirname(fileURLToPath(import.meta.url));
accessSync(flutter, constants.X_OK);

if (existsSync(output)) {
  console.error('The destination already exists: ' + output);
  process.exit(2);
}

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
