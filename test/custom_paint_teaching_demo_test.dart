import 'dart:ui' as ui;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CustomPaint自定义绘制/custom_paint_demo.dart';
import 'package:material_ui/material_ui.dart';

// 作用：验证自绘 Demo 的绘制层切换、重绘通知和子组件尺寸。

void main() {
  testWidgets(
    '绘制层切换、重绘通知和 child 尺寸实际生效',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = JobsDemoSettings(
        themeMode: ThemeMode.light,
      );
      addTearDown(settings.dispose);

      await tester.pumpWidget(
        JobsDemoApp(
          settings: settings,
          home: const CustomPaintTeachingDemo(),
          showSettings: false,
        ),
      );

      final canvas = find.byKey(const ValueKey('custom-paint-example'));
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('custom-paint-preview')),
      );
      final childHeight = tester.getSize(canvas).height;
      final colors = Theme.of(tester.element(canvas)).colorScheme;
      expect(
        find.text('CustomPainter'),
        findsOneWidget,
      );
      expect(
        tester.widget<CustomPaint>(canvas).painter,
        isNotNull,
      );

      // 取进度线与 child 正中相交的位置，验证实际像素的遮挡次序。
      Future<int> overlapColor() async => (await tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          final x = (boundary.size.width / 2).floor();
          final y = (boundary.size.height * .63).floor();
          final pixel = (y * image.width + x) * 4;
          return (bytes.getUint8(pixel + 3) << 24) |
              (bytes.getUint8(pixel) << 16) |
              (bytes.getUint8(pixel + 1) << 8) |
              bytes.getUint8(pixel + 2);
        } finally {
          image.dispose();
        }
      }))!;

      expect(
        await overlapColor(),
        colors.tertiaryContainer.toARGB32(),
      );
      await tester.tap(find.byKey(const ValueKey('paint-foreground')));
      await tester.pumpAndSettle();
      expect(
        await overlapColor(),
        colors.primary.toARGB32(),
      );

      final foregroundPainter = tester
          .widget<CustomPaint>(canvas)
          .foregroundPainter;
      final slider = find.byKey(const ValueKey('paint-progress'));
      final sliderBounds = tester.getRect(slider);
      await tester.tapAt(
        Offset(
          sliderBounds.left + sliderBounds.width * .2,
          sliderBounds.center.dy,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<CustomPaint>(canvas).foregroundPainter,
        same(foregroundPainter),
      );
      expect(
        await overlapColor(),
        colors.outlineVariant.toARGB32(),
      );

      await tester.tap(find.byKey(const ValueKey('paint-show-child')));
      await tester.pumpAndSettle();
      final preferredHeight = tester.widget<CustomPaint>(canvas).size.height;
      expect(
        tester.getSize(canvas).height,
        preferredHeight,
      );
      expect(
        preferredHeight,
        lessThan(childHeight),
      );
    },
  );
}
