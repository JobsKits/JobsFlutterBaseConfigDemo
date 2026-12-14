import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/collection_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证列表项、卡片和滚动条的跨平台表现。

void main() {
  testWidgets(
    'list tiles map from both source families and keep tap behavior',
    (tester) async {
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      var taps = 0;
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: Column(
              children: [
                material.ListTile(
                  title: const Text('Material source'),
                  onTap: () => taps++,
                ).ui,
                cupertino.CupertinoListTile(
                  title: const Text('Cupertino source'),
                  onTap: () => taps++,
                ).ui,
              ],
            ),
          ),
        ),
      );
      expect(
        find.byType(ios ? cupertino.CupertinoListTile : material.ListTile),
        findsNWidgets(2),
      );
      await tester.tap(find.text('Material source'));
      await tester.tap(find.text('Cupertino source'));
      expect(taps, 2);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );
}
