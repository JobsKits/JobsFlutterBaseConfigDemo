import '../lib/pages/demo_hub/interop_catalog.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/pages/demo_hub/data_parity_catalog.dart';
import '../lib/pages/demo_hub/extra_catalog.dart';
import '../lib/pages/demo_hub/legacy_catalog.dart';
import '../lib/pages/demo_hub/native_catalog.dart';
import '../lib/pages/demo_hub/parallel_catalog.dart';
import '../lib/pages/demo_hub/platform_catalog.dart';
import '../lib/pages/demo_hub/ui_parity_catalog.dart';

// 作用：核对原生功能清单与代码和目录入口是否对应。

void main() {
  test(
    'Every native registration points to a real runnable Chinese-folder demo',
    () {
      final demos = [
        ...legacyDemos,
        ...nativeDemos,
        ...dataParityDemos,
        ...interopDemos,
        ...extraDemos,
        ...platformDemos,
        ...uiParityDemos,
      ];
      final ids = {
        for (final d in demos) d.id: d.sourcePath,
        for (final d in parallelDemos) d.id: d.sourcePath,
      };
      expect(
        ids.length,
        demos.length + parallelDemos.length,
        reason: 'Demo identifiers must be unique',
      );
      final inventory = jsonDecode(
        File('docs/native_feature_inventory.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final entries = inventory['entries'] as List;
      expect(
        entries.length,
        greaterThanOrEqualTo(384),
      );
      expect(
        entries.cast<Map<String, dynamic>>().any(
          (row) => row['entry'] == 'JobsSwiftRefresherBy非正式协议闭包化DemoVC',
        ),
        isFalse,
      );
      for (final row in entries.cast<Map<String, dynamic>>()) {
        final targets = (row['flutter_ids'] as List).cast<String>();
        expect(
          targets,
          isNotEmpty,
          reason: '${row['project']} ${row['entry']}',
        );
        for (final id in targets) {
          expect(
            ids.containsKey(id),
            isTrue,
            reason: '${row['entry']} -> $id',
          );
        }
      }
      for (final source in ids.values) {
        expect(
          File(source).existsSync(),
          isTrue,
          reason: source,
        );
        const demoRoot = ['lib', 'pages', 'demos'];
        final parts = source.split('/');
        expect(
          parts.take(demoRoot.length),
          demoRoot,
          reason: source,
        );
        final folders = parts.sublist(
          demoRoot.length,
          parts.length - 1,
        );
        expect(folders.first, startsWith('Section@'), reason: source);
        expect(folders, contains(startsWith('Demo@')), reason: source);
        expect(
          folders,
          everyElement(anyOf(startsWith('Section@'), startsWith('Demo@'))),
          reason: source,
        );
        expect(
          folders.last,
          matches(RegExp('[\u3400-\u9fff]')),
          reason: source,
        );
        expect(
          RegExp(r'\bmain\s*\(').hasMatch(File(source).readAsStringSync()),
          isTrue,
          reason: 'Standalone main(): $source',
        );
      }
    },
  );
}
