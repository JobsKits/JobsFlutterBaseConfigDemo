import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@加载提示/loading_feedback_demo.dart'
    as demo;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证加载反馈的进度、结果、关闭和离开页面后的清理。

void main() {
  const loading = ValueKey('show-loading');
  const dismiss = ValueKey('dismiss-loading');
  const theme = ValueKey('demo-theme-action');

  Future<void> finishAnimation(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    await tester.pump(
      const Duration(
        milliseconds: 500,
      ),
    );
    await tester.pump();
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    '独立入口展示加载、进度、成功、失败并支持两种关闭方式',
    (tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      demo.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(loading));
      await finishAnimation(tester);
      expect(
        find.text('处理中…'),
        findsOneWidget,
      );
      final initialSurface = EasyLoading.instance.backgroundColor;
      final initialText = tester.widget<Text>(find.text('处理中…')).style?.color;
      await tester.tap(find.byKey(theme));
      await finishAnimation(tester);
      await finishAnimation(tester);
      expect(
        find.text('处理中…'),
        findsOneWidget,
      );
      expect(
        EasyLoading.instance.backgroundColor,
        isNot(initialSurface),
      );
      expect(
        tester.widget<Text>(find.text('处理中…')).style?.color,
        isNot(initialText),
      );

      await tester.tapAt(const Offset(700, 450));
      await finishAnimation(tester);
      expect(EasyLoading.isShow, isFalse);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(loading));
      await finishAnimation(tester);
      await tester.tapAt(const Offset(700, 450));
      await tester.pump();
      expect(
        find.text('处理中…'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(dismiss));
      await finishAnimation(tester);
      expect(EasyLoading.isShow, isFalse);

      await tester.tap(find.text('显示进度'));
      await finishAnimation(tester);
      expect(
        find.text('65%'),
        findsOneWidget,
      );
      await tester.tap(find.text('成功'));
      await finishAnimation(tester);
      expect(
        find.text('操作完成'),
        findsOneWidget,
      );
      await tester.tap(find.text('失败'));
      await finishAnimation(tester);
      expect(
        find.text('操作失败'),
        findsOneWidget,
      );
      await tester.pump(
        const Duration(
          seconds: 3,
        ),
      );
      await finishAnimation(tester);
      expect(EasyLoading.isShow, isFalse);
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '离开正在加载的 Demo 后归还宿主 Overlay 和原有设置',
    (tester) async {
      await tester.pumpWidget(
        JobsDemoApp(
          home: FlutterEasyLoading(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => const demo.LoadingFeedbackDemo(),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final instance = EasyLoading.instance;
      final hostOverlay = instance.overlayEntry;
      final style = instance.loadingStyle;
      final indicator = instance.indicatorType;
      final dismissOnTap = instance.dismissOnTap;
      expect(hostOverlay, isNotNull);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        instance.overlayEntry,
        isNot(same(hostOverlay)),
      );
      await tester.tap(find.byKey(loading));
      await finishAnimation(tester);
      expect(EasyLoading.isShow, isTrue);
      expect(
        instance.loadingStyle,
        EasyLoadingStyle.custom,
      );

      await tester.tap(find.byType(BackButton));
      await finishAnimation(tester);
      expect(EasyLoading.isShow, isFalse);
      expect(
        instance.overlayEntry,
        same(hostOverlay),
      );
      expect(instance.loadingStyle, style);
      expect(
        instance.indicatorType,
        indicator,
      );
      expect(
        instance.dismissOnTap,
        dismissOnTap,
      );

      EasyLoading.showToast('Host message');
      await finishAnimation(tester);
      expect(
        find.text('Host message'),
        findsOneWidget,
      );
      await tester.pump(
        const Duration(
          seconds: 3,
        ),
      );
      await finishAnimation(tester);
      expect(EasyLoading.isShow, isFalse);
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );
}
