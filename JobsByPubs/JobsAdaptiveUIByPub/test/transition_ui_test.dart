import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/transition_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证 Flutter 页面转场和弹层适配的行为。

void main() {
  testWidgets(
    'Android route motion follows both original animations',
    (
      tester,
    ) async {
      final primary = AnimationController(
        vsync: const TestVSync(),
        value: 0.25,
      );
      final secondary = AnimationController(
        vsync: const TestVSync(),
      );
      addTearDown(primary.dispose);
      addTearDown(secondary.dispose);
      const content = Center(
        child: Text('页面内容'),
      );
      final source = cupertino.CupertinoPageTransition(
        primaryRouteAnimation: primary,
        secondaryRouteAnimation: secondary,
        linearTransition: true,
        child: content,
      );
      await tester.pumpWidget(
        material.MaterialApp(
          home: source.ui,
        ),
      );
      expect(
        find.byType(cupertino.CupertinoPageTransition),
        findsNothing,
      );
      expect(
        find.byWidget(content),
        findsOneWidget,
      );
      final scale = tester.widget<ScaleTransition>(
        find.byType(ScaleTransition),
      );
      expect(
        scale.scale.value,
        closeTo(0.94, 0.001),
      );

      primary.value = 1;
      secondary.value = 0.5;
      await tester.pump();
      final opacity = tester
          .widgetList<FadeTransition>(find.byType(FadeTransition))
          .map((fade) => fade.opacity.value);
      expect(
        opacity,
        contains(closeTo(0.86, 0.001)),
      );
      expect(
        scale.scale.value,
        1,
      );

      final adapted = const cupertino.CupertinoPageTransitionsBuilder().ui;
      expect(
        adapted,
        isA<material.PredictiveBackPageTransitionsBuilder>(),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: _android,
  );

  testWidgets(
    'iOS chooses the Cupertino page motion and preserves its widgets',
    (tester) async {
      const source = cupertino.CupertinoFullscreenDialogTransition(
        primaryRouteAnimation: AlwaysStoppedAnimation(1),
        secondaryRouteAnimation: AlwaysStoppedAnimation(0),
        linearTransition: true,
        child: SizedBox.shrink(),
      );
      expect(
        source.ui,
        same(source),
      );
      expect(
        const material.ZoomPageTransitionsBuilder().ui,
        isA<cupertino.CupertinoPageTransitionsBuilder>(),
      );
      const custom = _CustomZoom();
      const sourceTheme = material.PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: material.ZoomPageTransitionsBuilder(),
          TargetPlatform.android: custom,
        },
      );
      final adaptedTheme = sourceTheme.ui;
      expect(
        adaptedTheme.builders[TargetPlatform.iOS],
        isA<cupertino.CupertinoPageTransitionsBuilder>(),
      );
      expect(
        adaptedTheme.builders[TargetPlatform.android],
        same(custom),
      );
      expect(
        custom.ui,
        same(custom),
      );
    },
    variant: _iOS,
  );

  testWidgets(
    'Android focus outline tracks its original descendant',
    (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      const id = ValueKey('halo');
      await tester.pumpWidget(
        material.MaterialApp(
          home: Center(
            child: cupertino.CupertinoFocusHalo.withRect(
              key: id,
              child: Focus(
                focusNode: focus,
                child: const Text('输入位置'),
              ),
            ).ui,
          ),
        ),
      );
      final outline = find.descendant(
        of: find.byKey(id),
        matching: find.byType(AnimatedContainer),
      );
      BorderSide side() {
        final widget = tester.widget<AnimatedContainer>(outline);
        final decoration = widget.foregroundDecoration! as ShapeDecoration;
        return (decoration.shape as RoundedRectangleBorder).side;
      }

      expect(
        side(),
        BorderSide.none,
      );
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasPrimaryFocus, isTrue);
      expect(
        side().width,
        2,
      );
      focus.unfocus();
      await tester.pumpAndSettle();
      expect(
        side(),
        BorderSide.none,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: _android,
  );

  testWidgets(
    'iOS text magnifier tracks the source caret geometry',
    (
      tester,
    ) async {
      final info = ValueNotifier(_selection(160));
      addTearDown(info.dispose);
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: Stack(
            children: [
              material.TextMagnifier(
                magnifierInfo: info,
              ).ui,
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(material.TextMagnifier),
        findsNothing,
      );
      final lens = tester.widget<cupertino.CupertinoTextMagnifier>(
        find.byType(cupertino.CupertinoTextMagnifier),
      );
      expect(
        lens.magnifierInfo,
        same(info),
      );
      final position = tester.getTopLeft(find.byType(RawMagnifier));
      info.value = _selection(220);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(RawMagnifier)).dx,
        greaterThan(position.dx),
      );
      info.value = _selection(
        220,
        touchY: 260,
      );
      await tester.pump(
        const Duration(
          milliseconds: 20,
        ),
      );
      info.value = _selection(240);
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: _iOS,
  );

  testWidgets(
    'Android text magnifier reuses the caller overlay controller',
    (
      tester,
    ) async {
      final notifier = ValueNotifier(_selection(160));
      final controller = MagnifierController();
      addTearDown(notifier.dispose);
      late BuildContext anchor;
      await tester.pumpWidget(
        material.MaterialApp(
          home: Builder(
            builder: (context) {
              anchor = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await controller.show(
        context: anchor,
        builder: (_) => cupertino.CupertinoTextMagnifier(
          controller: controller,
          magnifierInfo: notifier,
        ).ui,
      );
      await tester.pumpAndSettle();
      final lens = tester.widget<material.TextMagnifier>(
        find.byType(material.TextMagnifier),
      );
      expect(
        lens.magnifierInfo,
        same(notifier),
      );
      expect(
        find.byType(cupertino.CupertinoTextMagnifier),
        findsNothing,
      );
      expect(controller.shown, isTrue);
      expect(
        controller.animationController,
        isNotNull,
      );
      final hidden = controller.hide();
      await tester.pumpAndSettle();
      await hidden;
      await tester.pumpAndSettle();
      expect(controller.shown, isFalse);
      expect(
        controller.animationController,
        isNull,
      );
    },
    variant: _android,
  );

  testWidgets(
    'Android sheet retains scrolling, nested identity and result',
    (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        material.MaterialApp(
          navigatorKey: navigator,
          home: const SizedBox.shrink(),
        ),
      );
      ScrollController? suppliedController;
      final source = cupertino.CupertinoSheetRoute<int>(
        settings: const RouteSettings(
          name: '/sheet',
        ),
        enableDrag: false,
        showDragHandle: true,
        topGap: 0.2,
        scrollableBuilder: (context, controller) {
          suppliedController = controller;
          expect(
            cupertino.CupertinoSheetRoute.hasParentSheet(context),
            isTrue,
          );
          return ListView(
            controller: controller,
            children: [
              material.TextButton(
                onPressed: () => Navigator.of(context).pop(5),
                child: const Text('返回 5'),
              ),
            ],
          );
        },
      );
      final adapted = source.ui as cupertino.CupertinoSheetRoute<int>;
      expect(
        adapted,
        isNot(same(source)),
      );
      expect(
        adapted.settings,
        same(source.settings),
      );
      expect(adapted.topGap, 0.2);
      expect(adapted.showDragHandle, isTrue);
      final result = navigator.currentState!.push(adapted);
      await tester.pumpAndSettle();
      expect(
        suppliedController?.hasClients,
        isTrue,
      );
      expect(
        find.byType(cupertino.CupertinoSheetTransition),
        findsNothing,
      );
      await tester.tap(find.text('返回 5'));
      await tester.pumpAndSettle();
      expect(
        await result,
        5,
      );
    },
    variant: _android,
  );

  testWidgets(
    'Android interactive sheet keeps its drag-to-dismiss gesture',
    (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        material.MaterialApp(
          navigatorKey: navigator,
          home: const SizedBox.shrink(),
        ),
      );
      final sheet = cupertino.CupertinoSheetRoute<void>(
        scrollableBuilder: (context, controller) => const Column(
          children: [
            SizedBox(
              height: 40,
            ),
            Text('向下关闭'),
          ],
        ),
      ).ui;
      final result = navigator.currentState!.push(sheet);
      await tester.pumpAndSettle();
      expect(
        find.text('向下关闭'),
        findsOneWidget,
      );
      await tester.fling(
        find.text('向下关闭'),
        const Offset(0, 320),
        1600,
      );
      await tester.pumpAndSettle();
      expect(
        find.text('向下关闭'),
        findsNothing,
      );
      await result;
    },
    variant: _android,
  );
}

const _android = TargetPlatformVariant({TargetPlatform.android});
const _iOS = TargetPlatformVariant({TargetPlatform.iOS});

class _CustomZoom extends material.ZoomPageTransitionsBuilder {
  const _CustomZoom();
}

MagnifierInfo _selection(
  double x, {
  double touchY = 160,
}) => MagnifierInfo(
  globalGesturePosition: Offset(x, touchY),
  caretRect: Rect.fromLTWH(
    x,
    150,
    2,
    20,
  ),
  fieldBounds: const Rect.fromLTWH(
    60,
    120,
    280,
    80,
  ),
  currentLineBoundaries: const Rect.fromLTWH(
    60,
    150,
    220,
    20,
  ),
);
