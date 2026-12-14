import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_flutter_base_config/commons/style/index.dart';
import 'package:material_ui/material_ui.dart';

// 作用：验证两套主题色及组件切换主题后的样式更新。

void main() {
  test('首页标题和浮钟字号跟随视口比例', () {
    for (final size in [const Size(320, 700), const Size(420, 750)]) {
      final scale = JobsDemoScale.fromSize(size);
      final heading = AppTextStyles.homeHeading(scale);
      final hint = AppTextStyles.floatingClockHint(scale);
      expect(heading.fontSize, scale.font(24));
      expect(heading.fontWeight, FontWeight.bold);
      expect(hint.fontSize, scale.font(17));
      expect(hint.color, Colors.white);
    }
  });

  test(
    '四种语义色在两套主题中分别可读',
    () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();
      expect(
        light.extension<AppColors>(),
        same(AppColors.light),
      );
      expect(
        dark.extension<AppColors>(),
        same(AppColors.dark),
      );

      for (final theme in [light, dark]) {
        final palette = theme.extension<AppColors>()!;
        final statuses = [
          palette.success,
          palette.error,
          palette.warning,
          palette.danger,
        ];
        expect(
          statuses.map((status) => status.foreground).toSet(),
          hasLength(4),
        );
        for (final status in statuses) {
          expect(
            _contrast(
              status.foreground,
              status.background,
            ),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            _contrast(
              status.foreground,
              theme.colorScheme.surface,
            ),
            greaterThanOrEqualTo(4.5),
          );
        }
      }
      for (final frame in [0.0, 0.25, 0.5, 0.75, 1.0]) {
        final pair = AppColors.light.lerp(AppColors.dark, frame).error;
        expect(
          _contrast(pair.foreground, pair.background),
          greaterThanOrEqualTo(4.5),
        );
      }
    },
  );

  testWidgets(
    '同一组样式调用随手动主题和系统外观更新',
    (tester) async {
      final mode = ValueNotifier(ThemeMode.light);
      addTearDown(mode.dispose);
      final dispatcher = tester.platformDispatcher;
      dispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(
        ValueListenableBuilder(
          valueListenable: mode,
          builder:
              (
                _,
                selected,
                _,
              ) => MaterialApp(
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: selected,
                home: const _StatusPreview(),
              ),
        ),
      );

      void expectPair(AppStatusColors expected) {
        final label = tester.widget<Text>(find.text('保存失败'));
        final box = tester.widget<DecoratedBox>(find.byKey(_background));
        final decoration = box.decoration as BoxDecoration;
        expect(
          label.style?.color,
          expected.foreground,
        );
        expect(
          decoration.color,
          expected.background,
        );
        expect(
          decoration.borderRadius,
          BorderRadius.circular(AppRadii.status),
        );
      }

      expectPair(AppColors.light.error);
      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();
      expectPair(AppColors.dark.error);
      mode.value = ThemeMode.system;
      dispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expectPair(AppColors.light.error);
    },
  );

  testWidgets(
    '独立 Cupertino 页面读取宿主实际明暗和共用比例尺',
    (tester) async {
      AppColors? actual;
      JobsDemoScale? scale;
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          theme: const cupertino.CupertinoThemeData(
            brightness: Brightness.dark,
          ),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(393, 800),
            ),
            child: Builder(
              builder: (context) {
                actual = context.appColors;
                scale = AppSizes.scaleOf(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(
        actual,
        same(AppColors.dark),
      );
      expect(
        scale!.width(AppSizes.pagePadding),
        AppSizes.pagePadding,
      );
      expect(
        AppTheme.brightness(ThemeMode.light, Brightness.dark),
        Brightness.light,
      );
      expect(
        AppTheme.brightness(
          ThemeMode.system,
          Brightness.dark,
        ),
        Brightness.dark,
      );
    },
  );
}

const _background = ValueKey('status-background');

class _StatusPreview extends StatelessWidget {
  const _StatusPreview();

  @override
  Widget build(BuildContext context) {
    final status = context.appColors.error;
    return Center(
      child: DecoratedBox(
        key: _background,
        decoration: AppDecorations.status(status),
        child: Text(
          '保存失败',
          style: TextStyle(
            color: status.foreground,
          ),
        ),
      ),
    );
  }
}

double _contrast(Color foreground, Color background) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}
