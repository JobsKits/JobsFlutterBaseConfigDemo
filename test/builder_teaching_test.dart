import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Builder教学/index.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证 Builder 教学入口、主要回调和可见结果。

void main() {
  test('目录入口唯一，所有源码均提供可独立运行的 main', () {
    expect(builderTeachingDemos, hasLength(25));
    final ids = builderTeachingDemos.map((entry) => entry.id).toSet();
    expect(ids, hasLength(builderTeachingDemos.length));
    for (final entry in builderTeachingDemos) {
      final source = File(entry.sourcePath);
      expect(source.existsSync(), isTrue, reason: entry.sourcePath);
      expect(source.readAsStringSync(), contains('void main()'));
    }
  });

  for (final demo in builderTeachingDemos) {
    testWidgets('${demo.title} 的 main 可以独立打开页面', (tester) async {
      SharedPreferences.setMockInitialValues({});
      demo.launch();
      await tester.pumpAndSettle();
      expect(find.text(demo.title), findsWidgets);
    });
  }

  testWidgets('Builder 能找到当前页面的 Scaffold', (tester) async {
    await _open(tester, 'Builder');
    await _tap(tester, '打开底部面板');
    await tester.pumpAndSettle();
    expect(find.text('已找到当前 Scaffold'), findsOneWidget);
  });

  testWidgets('StatefulBuilder 保留对话框内状态并在重开时重置', (tester) async {
    await _open(tester, 'StatefulBuilder');
    await _tap(tester, '打开计数对话框');
    await tester.pumpAndSettle();
    await _tap(tester, '加一');
    await _tap(tester, '加一');
    expect(find.text('计数：2'), findsOneWidget);
    final dialog = tester.element(find.byType(AlertDialog));
    await _tap(tester, MaterialLocalizations.of(dialog).closeButtonLabel);
    await tester.pumpAndSettle();
    await _tap(tester, '打开计数对话框');
    await tester.pumpAndSettle();
    expect(find.text('计数：0'), findsOneWidget);
  });

  testWidgets('LayoutBuilder 随可用宽度改变布局', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _open(tester, 'LayoutBuilder');
    final layout = find.ancestor(
      of: find.text('甲'),
      matching: find.byWidgetPredicate((widget) => widget.runtimeType == Flex),
    );
    expect(tester.widget<Flex>(layout).direction, Axis.vertical);
    await tester.binding.setSurfaceSize(const Size(800, 600));
    await tester.pump();
    expect(tester.widget<Flex>(layout).direction, Axis.horizontal);
  });

  testWidgets('SliverLayoutBuilder 读取滚动区约束', (tester) async {
    await _open(tester, 'SliverLayoutBuilder');
    expect(find.textContaining('Sliver 可用宽度：'), findsOneWidget);
  });

  testWidgets('两个方向 Builder 分别感知局部容器和整块视图', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(380, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _open(tester, 'OrientationBuilder');
    expect(find.text('容器：纵向'), findsOneWidget);
    await _tap(tester, '交换容器宽高');
    expect(find.text('容器：横向'), findsOneWidget);

    await _open(tester, 'DeviceOrientationBuilder');
    expect(find.text('视图：纵向'), findsOneWidget);
    tester.view.physicalSize = const Size(740, 380);
    await tester.pump();
    expect(find.text('视图：横向'), findsOneWidget);
  });

  testWidgets('ListenableBuilder 响应文本控制器通知', (tester) async {
    await _open(tester, 'ListenableBuilder');
    expect(find.text('字数：0'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '你好👨‍👩‍👧‍👦');
    await tester.pump();
    expect(find.text('字数：3'), findsOneWidget);
  });

  testWidgets('ValueListenableBuilder 接收变化后的新值', (tester) async {
    await _open(tester, 'ValueListenableBuilder');
    expect(find.text('0'), findsOneWidget);
    await _tap(tester, '加一');
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('FutureBuilder 展示等待、成功和失败', (tester) async {
    await _open(tester, 'FutureBuilder');
    expect(find.text('尚未读取'), findsOneWidget);
    await _tap(tester, '模拟成功');
    expect(find.text('正在读取'), findsOneWidget);
    // pump 推进测试时钟，等待示例自己的 Future 到期。
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('示例读取成功'), findsOneWidget);
    await _tap(tester, '模拟失败');
    expect(find.text('正在读取'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('示例读取失败'), findsOneWidget);
  });

  testWidgets('StreamBuilder 接收同一条流的多次事件', (tester) async {
    await _open(tester, 'StreamBuilder');
    expect(find.text('当前事件：0'), findsOneWidget);
    await _tap(tester, '发送下一条');
    expect(find.text('当前事件：1'), findsOneWidget);
    await _tap(tester, '发送下一条');
    expect(find.text('当前事件：2'), findsOneWidget);
  });

  testWidgets('AnimatedBuilder 随控制器进度旋转', (tester) async {
    await _open(tester, 'AnimatedBuilder');
    final target = find
        .ancestor(of: find.text('旋转'), matching: find.byType(Transform))
        .first;
    final start = tester.widget<Transform>(target).transform.clone();
    await _tap(tester, '播放动画');
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<Transform>(target).transform, isNot(start));
  });

  testWidgets('TweenAnimationBuilder 平滑改变目标比例', (tester) async {
    await _open(tester, 'TweenAnimationBuilder');
    final target = find
        .ancestor(of: find.text('比例变化'), matching: find.byType(Transform))
        .first;
    expect(tester.widget<Transform>(target).transform.entry(0, 0), 1);
    await _tap(tester, '切换目标比例');
    await tester.pumpAndSettle();
    expect(
      tester.widget<Transform>(target).transform.entry(0, 0),
      closeTo(1.4, 0.01),
    );
  });

  testWidgets('RepeatingAnimationBuilder 可以播放并暂停', (tester) async {
    await _open(tester, 'RepeatingAnimationBuilder');
    final target = find
        .ancestor(of: find.text('循环缩放'), matching: find.byType(Transform))
        .first;
    await _tap(tester, '播放循环');
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.widget<Transform>(target).transform.entry(0, 0),
      greaterThan(1),
    );
    await _tap(tester, '暂停循环');
    final pausedAt = tester.widget<Transform>(target).transform.entry(0, 0);
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.widget<Transform>(target).transform.entry(0, 0), pausedAt);
  });

  testWidgets('DualTransitionBuilder 分别完成进场和退场', (tester) async {
    await _open(tester, 'DualTransitionBuilder');
    final transition = find.descendant(
      of: find.byType(DualTransitionBuilder),
      matching: find.byType(FadeTransition),
    );
    expect(
      tester
          .widgetList<FadeTransition>(transition)
          .any((item) => item.opacity.value == 0),
      isTrue,
    );
    await _tap(tester, '进入');
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<FadeTransition>(transition)
          .every((item) => item.opacity.value == 1),
      isTrue,
    );
    await _tap(tester, '退出');
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<FadeTransition>(transition)
          .any((item) => item.opacity.value == 0),
      isTrue,
    );
  });

  for (final title in ['GetBuilder', 'GetX', 'Obx', 'SimpleBuilder']) {
    testWidgets('$title 更新本页计数', (tester) async {
      await _open(tester, title);
      expect(find.text('计数：0'), findsOneWidget);
      await _tap(tester, '加一');
      expect(find.text('计数：1'), findsOneWidget);
    });
  }

  testWidgets('MixinBuilder 同时处理手动通知和 Rx', (tester) async {
    await _open(tester, 'MixinBuilder');
    await _tap(tester, '普通值加一');
    expect(find.text('普通值：1'), findsOneWidget);
    expect(find.text('响应值：0'), findsOneWidget);
    await _tap(tester, '响应值加一');
    expect(find.text('响应值：1'), findsOneWidget);
  });

  for (final title in ['ValueBuilder', 'ObxValue']) {
    testWidgets('$title 切换局部开关', (tester) async {
      await _open(tester, title);
      expect(find.text('已关闭'), findsOneWidget);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('已开启'), findsOneWidget);
    });
  }

  testWidgets('BindingsBuilder 先登记工厂，再按需取得实例', (tester) async {
    await _open(tester, 'BindingsBuilder');
    expect(find.text('尚未绑定'), findsOneWidget);
    await _tap(tester, '执行绑定');
    expect(find.text('工厂已登记'), findsOneWidget);
    await _tap(tester, '查找实例');
    expect(find.text('已经创建实例'), findsOneWidget);
  });

  testWidgets('StateMixin.obx 根据状态选择对应内容', (tester) async {
    await _open(tester, 'StateMixin.obx');
    expect(find.text('正在加载'), findsOneWidget);
    await _tap(tester, '成功');
    expect(find.text('已读到内容'), findsOneWidget);
    await _tap(tester, '空内容');
    expect(find.text('暂无内容'), findsOneWidget);
    await _tap(tester, '失败');
    expect(find.text('示例错误'), findsOneWidget);
  });

  testWidgets('ListView.builder 按索引构建滚动到的内容', (tester) async {
    await _open(tester, 'ListView.builder');
    expect(find.text('列表项 1'), findsOneWidget);
    expect(find.text('列表项 40'), findsNothing);
    await tester.scrollUntilVisible(find.text('列表项 40'), 300);
    expect(find.text('列表项 40'), findsOneWidget);
  });

  testWidgets('PageRouteBuilder 打开页面并返回', (tester) async {
    await _open(tester, 'PageRouteBuilder');
    await _tap(tester, '打开目标页');
    await tester.pumpAndSettle();
    expect(find.text('路由内容'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('打开目标页'), findsOneWidget);
  });
}

Future<void> _open(WidgetTester tester, String title) async {
  final demo = builderTeachingDemos.singleWhere(
    (entry) => entry.title == title,
  );
  await tester.pumpWidget(MaterialApp(home: Builder(builder: demo.builder)));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  // 重建 Widget，才能从更新后的界面读取结果。
  await tester.pump();
}
