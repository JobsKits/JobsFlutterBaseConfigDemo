import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/modal_feedback_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证弹层、弹窗和反馈提示的跨平台行为。

void main() {
  testWidgets(
    'the iOS dialog keeps its widget and an explicit shape',
    (
      tester,
    ) async {
      const shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      );
      const dialog = material.Dialog(
        shape: shape,
        child: Text('正文'),
      );
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: dialog.ui,
        ),
      );

      expect(
        find.byWidget(dialog),
        findsOneWidget,
      );
      expect(
        find.text('正文'),
        findsOneWidget,
      );
      final surface = tester.widget<material.Material>(
        find.descendant(
          of: find.byWidget(dialog),
          matching: find.byType(material.Material),
        ),
      );
      expect(surface.shape, shape);
      expect(surface.elevation, 0);
    },
    variant: _iOS,
  );

  testWidgets(
    'declarative popup surface uses a Material surface on Android',
    (
      tester,
    ) async {
      const popup = cupertino.CupertinoPopupSurface(
        child: Text('弹层正文'),
      );
      await tester.pumpWidget(
        material.MaterialApp(
          home: Center(
            child: popup.ui,
          ),
        ),
      );
      expect(
        find.byType(cupertino.CupertinoPopupSurface),
        findsNothing,
      );
      expect(
        find.text('弹层正文'),
        findsOneWidget,
      );
      expect(
        find.byType(material.Material),
        findsOneWidget,
      );
    },
    variant: _android,
  );

  testWidgets(
    'iOS modal sheet preserves settings, gesture and result',
    (
      tester,
    ) async {
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          navigatorKey: key,
          home: const Placeholder(),
        ),
      );
      final source = material.ModalBottomSheetRoute<int>(
        builder: (context) => Align(
          key: const Key('sheet-target'),
          heightFactor: 1,
          child: cupertino.CupertinoButton(
            onPressed: () => Navigator.of(context).pop(4),
            child: const Text('确认'),
          ),
        ),
        settings: const RouteSettings(
          name: '/material-sheet',
          arguments: 3,
        ),
        barrierLabel: 'Dismiss',
        isScrollControlled: true,
        enableDrag: true,
        showDragHandle: true,
      );
      final target = source.ui as material.ModalBottomSheetRoute<int>;
      final result = key.currentState!.push(target);
      await tester.pumpAndSettle();
      expect(
        target.settings,
        same(source.settings),
      );
      expect(target.enableDrag, isTrue);
      expect(target.showDragHandle, isTrue);
      expect(
        find.byType(material.BottomSheet),
        findsOneWidget,
      );
      await tester.tap(find.text('确认'));
      await tester.pumpAndSettle();
      expect(
        await result,
        4,
      );
      expect(
        find.byType(material.BottomSheet),
        findsNothing,
      );
    },
    variant: _iOS,
  );

  testWidgets(
    'Android popup preserves the original dismissal choice and result',
    (tester) async {
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        material.MaterialApp(
          navigatorKey: key,
          home: const material.Scaffold(),
        ),
      );
      final source = cupertino.CupertinoModalPopupRoute<int>(
        barrierDismissible: false,
        settings: const RouteSettings(
          name: '/cupertino-popup',
        ),
        builder: (context) => cupertino.CupertinoActionSheet(
          title: const Text('选择一项'),
          actions: [
            cupertino.CupertinoActionSheetAction(
              onPressed: () => Navigator.of(context).pop(7),
              child: const Text('确认'),
            ),
          ],
        ),
      );
      final target = source.ui as material.ModalBottomSheetRoute<int>;
      final result = key.currentState!.push(target);
      await tester.pumpAndSettle();
      expect(
        target.settings,
        same(source.settings),
      );
      expect(target.isDismissible, isFalse);
      expect(target.enableDrag, isFalse);
      expect(
        find.text('选择一项'),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoActionSheet),
        findsNothing,
      );
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(
        find.text('选择一项'),
        findsOneWidget,
      );
      await tester.tap(find.text('确认'));
      await tester.pumpAndSettle();
      expect(
        await result,
        7,
      );
    },
    variant: _android,
  );

  testWidgets(
    'both dialog routes retain the source content builder and typed result',
    (tester) async {
      late BuildContext routeContext;
      final key = GlobalKey<NavigatorState>();
      final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
      final home = Builder(
        builder: (context) {
          routeContext = context;
          return const SizedBox.shrink();
        },
      );
      await tester.pumpWidget(
        isIOS
            ? cupertino.CupertinoApp(
                navigatorKey: key,
                home: home,
              )
            : material.MaterialApp(
                navigatorKey: key,
                home: home,
              ),
      );
      Widget content(BuildContext context) => Center(
        child: cupertino.CupertinoButton(
          onPressed: () => Navigator.of(context).pop(17),
          child: const Text('返回数据'),
        ),
      );

      final target = isIOS
          ? material.DialogRoute<int>(
              context: routeContext,
              barrierLabel: 'Dismiss',
              builder: content,
            ).ui
          : cupertino.CupertinoDialogRoute<int>(
              context: routeContext,
              barrierLabel: 'Dismiss',
              builder: content,
            ).ui;
      expect(
        target,
        isA<RawDialogRoute<int>>(),
      );
      final result = key.currentState!.push(target);
      await tester.pumpAndSettle();
      await tester.tap(find.text('返回数据'));
      await tester.pumpAndSettle();
      expect(
        await result,
        17,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'typed iOS notices keep the ScaffoldMessenger protocol',
    (
      tester,
    ) async {
      final key = GlobalKey<material.ScaffoldMessengerState>();
      var snackVisible = 0;
      var snackActions = 0;
      var bannerVisible = 0;
      var bannerActions = 0;
      await tester.pumpWidget(
        material.MaterialApp(
          scaffoldMessengerKey: key,
          home: const material.Scaffold(
            body: Text('内容'),
          ),
        ),
      );
      final messenger = key.currentState!;
      final snack = material.SnackBar(
        content: const Text('保存完成'),
        persist: true,
        onVisible: () => snackVisible++,
        action: material.SnackBarAction(
          label: '撤销',
          onPressed: () => snackActions++,
        ),
      ).ui;
      expect(
        snack.behavior,
        material.SnackBarBehavior.floating,
      );
      final snackControl = messenger.showSnackBar(snack);
      await tester.pumpAndSettle();
      expect(snackVisible, 1);
      await tester.tap(find.text('撤销'));
      await tester.pumpAndSettle();
      expect(snackActions, 1);
      expect(
        await snackControl.closed,
        material.SnackBarClosedReason.action,
      );

      final banner = material.MaterialBanner(
        content: const Text('需要关注'),
        onVisible: () => bannerVisible++,
        actions: [
          material.TextButton(
            onPressed: () {
              bannerActions++;
              messenger.hideCurrentMaterialBanner();
            },
            child: const Text('忽略'),
          ),
        ],
      ).ui;
      final bannerControl = messenger.showMaterialBanner(banner);
      await tester.pumpAndSettle();
      expect(bannerVisible, 1);
      expect(
        find.byType(cupertino.CupertinoButton),
        findsOneWidget,
      );
      await tester.tap(find.text('忽略'));
      await tester.pumpAndSettle();
      expect(bannerActions, 1);
      expect(
        await bannerControl.closed,
        material.MaterialBannerClosedReason.hide,
      );
    },
    variant: _iOS,
  );
}

const _android = TargetPlatformVariant({TargetPlatform.android});
const _iOS = TargetPlatformVariant({TargetPlatform.iOS});
