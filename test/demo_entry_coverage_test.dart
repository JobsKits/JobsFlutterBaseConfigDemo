import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/hub_catalog.dart';

// 作用：核对目录中每个 Demo 都有独立运行入口。

void main() {
  test(
    '所有目录 Demo 都有可独立启动的源码入口',
    () {
      final mainDeclaration = RegExp(
        r'^\w+(?:<[^>]+>)?\s+main\s*\(',
        multiLine: true,
      );

      expect(hubDemos, isNotEmpty);
      for (final entry in hubDemos) {
        expect(
          entry.entryPath,
          matches(r'^lib/pages/demos/Section@[^/]+/'),
          reason: entry.id,
        );
        final target = File(entry.entryPath);
        expect(
          target.existsSync(),
          isTrue,
          reason: entry.id,
        );
        expect(
          target.parent.path.split(Platform.pathSeparator),
          contains(startsWith('Demo@')),
          reason: entry.id,
        );
        expect(
          target.readAsStringSync(),
          matches(mainDeclaration),
          reason: entry.id,
        );
      }
    },
  );
}
