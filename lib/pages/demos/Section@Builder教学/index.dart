import 'package:flutter/widgets.dart';

import 'Demo@Builder/Builder.dart' as demo1;
import 'Demo@StatefulBuilder/StatefulBuilder.dart' as demo2;
import 'Demo@LayoutBuilder/LayoutBuilder.dart' as demo3;
import 'Demo@SliverLayoutBuilder/SliverLayoutBuilder.dart' as demo4;
import 'Demo@OrientationBuilder/OrientationBuilder.dart' as demo5;
import 'Demo@DeviceOrientationBuilder/DeviceOrientationBuilder.dart' as demo6;
import 'Demo@ListenableBuilder/ListenableBuilder.dart' as demo7;
import 'Demo@ValueListenableBuilder/ValueListenableBuilder.dart' as demo8;
import 'Demo@FutureBuilder/FutureBuilder.dart' as demo9;
import 'Demo@StreamBuilder/StreamBuilder.dart' as demo10;
import 'Demo@AnimatedBuilder/AnimatedBuilder.dart' as demo11;
import 'Demo@TweenAnimationBuilder/TweenAnimationBuilder.dart' as demo12;
import 'Demo@RepeatingAnimationBuilder/RepeatingAnimationBuilder.dart'
    as demo13;
import 'Demo@DualTransitionBuilder/DualTransitionBuilder.dart' as demo14;
import 'Demo@GetBuilder/GetBuilder.dart' as demo15;
import 'Demo@MixinBuilder/MixinBuilder.dart' as demo16;
import 'Demo@ValueBuilder/ValueBuilder.dart' as demo17;
import 'Demo@SimpleBuilder/SimpleBuilder.dart' as demo18;
import 'Demo@BindingsBuilder/BindingsBuilder.dart' as demo19;
import 'Demo@GetX/GetX.dart' as demo20;
import 'Demo@Obx/Obx.dart' as demo21;
import 'Demo@ObxValue/ObxValue.dart' as demo22;
import 'Demo@StateMixinObx/StateMixinObx.dart' as demo23;
import 'Demo@ListView.builder/ListView.builder.dart' as demo24;
import 'Demo@PageRouteBuilder/PageRouteBuilder.dart' as demo25;

// 作用：提供 Builder 教学分组的稳定入口、源码位置和页面构建函数。

typedef BuilderTeachingDemo = ({
  String id,
  String title,
  String description,
  String sourcePath,
  WidgetBuilder builder,
  void Function() launch,
});

final List<BuilderTeachingDemo> builderTeachingDemos = List.unmodifiable([
  (
    id: 'builder-builder',
    title: demo1.title,
    launch: demo1.main,
    description: demo1.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@Builder/Builder.dart',
    builder: (_) => const demo1.ContextBuilderDemo(),
  ),
  (
    id: 'builder-stateful-builder',
    title: demo2.title,
    launch: demo2.main,
    description: demo2.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@StatefulBuilder/StatefulBuilder.dart',
    builder: (_) => const demo2.LocalStateBuilderDemo(),
  ),
  (
    id: 'builder-layout-builder',
    title: demo3.title,
    launch: demo3.main,
    description: demo3.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@LayoutBuilder/LayoutBuilder.dart',
    builder: (_) => const demo3.BoxLayoutBuilderDemo(),
  ),
  (
    id: 'builder-sliver-layout-builder',
    title: demo4.title,
    launch: demo4.main,
    description: demo4.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@SliverLayoutBuilder/SliverLayoutBuilder.dart',
    builder: (_) => const demo4.SliverConstraintsBuilderDemo(),
  ),
  (
    id: 'builder-orientation-builder',
    title: demo5.title,
    launch: demo5.main,
    description: demo5.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@OrientationBuilder/OrientationBuilder.dart',
    builder: (_) => const demo5.ParentOrientationBuilderDemo(),
  ),
  (
    id: 'builder-device-orientation-builder',
    title: demo6.title,
    launch: demo6.main,
    description: demo6.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@DeviceOrientationBuilder/DeviceOrientationBuilder.dart',
    builder: (_) => const demo6.ViewOrientationBuilderDemo(),
  ),
  (
    id: 'builder-listenable-builder',
    title: demo7.title,
    launch: demo7.main,
    description: demo7.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@ListenableBuilder/ListenableBuilder.dart',
    builder: (_) => const demo7.NotificationBuilderDemo(),
  ),
  (
    id: 'builder-value-listenable-builder',
    title: demo8.title,
    launch: demo8.main,
    description: demo8.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@ValueListenableBuilder/ValueListenableBuilder.dart',
    builder: (_) => const demo8.CurrentValueBuilderDemo(),
  ),
  (
    id: 'builder-future-builder',
    title: demo9.title,
    launch: demo9.main,
    description: demo9.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@FutureBuilder/FutureBuilder.dart',
    builder: (_) => const demo9.RequestResultBuilderDemo(),
  ),
  (
    id: 'builder-stream-builder',
    title: demo10.title,
    launch: demo10.main,
    description: demo10.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@StreamBuilder/StreamBuilder.dart',
    builder: (_) => const demo10.EventStreamBuilderDemo(),
  ),
  (
    id: 'builder-animated-builder',
    title: demo11.title,
    launch: demo11.main,
    description: demo11.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@AnimatedBuilder/AnimatedBuilder.dart',
    builder: (_) => const demo11.ControllerAnimationBuilderDemo(),
  ),
  (
    id: 'builder-tween-animation-builder',
    title: demo12.title,
    launch: demo12.main,
    description: demo12.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@TweenAnimationBuilder/TweenAnimationBuilder.dart',
    builder: (_) => const demo12.TargetTweenBuilderDemo(),
  ),
  (
    id: 'builder-repeating-animation-builder',
    title: demo13.title,
    launch: demo13.main,
    description: demo13.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@RepeatingAnimationBuilder/RepeatingAnimationBuilder.dart',
    builder: (_) => const demo13.LoopAnimationBuilderDemo(),
  ),
  (
    id: 'builder-dual-transition-builder',
    title: demo14.title,
    launch: demo14.main,
    description: demo14.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@DualTransitionBuilder/DualTransitionBuilder.dart',
    builder: (_) => const demo14.EnterExitBuilderDemo(),
  ),
  (
    id: 'builder-get-builder',
    title: demo15.title,
    launch: demo15.main,
    description: demo15.description,
    sourcePath:
        'lib/pages/demos/Section@Builder教学/Demo@GetBuilder/GetBuilder.dart',
    builder: (_) => const demo15.ManualGetBuilderDemo(),
  ),
  (
    id: 'builder-mixin-builder',
    title: demo16.title,
    launch: demo16.main,
    description: demo16.description,
    sourcePath:
        'lib/pages/demos/Section@Builder教学/Demo@MixinBuilder/MixinBuilder.dart',
    builder: (_) => const demo16.MixedGetBuilderDemo(),
  ),
  (
    id: 'builder-value-builder',
    title: demo17.title,
    launch: demo17.main,
    description: demo17.description,
    sourcePath:
        'lib/pages/demos/Section@Builder教学/Demo@ValueBuilder/ValueBuilder.dart',
    builder: (_) => const demo17.LocalValueBuilderDemo(),
  ),
  (
    id: 'builder-simple-builder',
    title: demo18.title,
    launch: demo18.main,
    description: demo18.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@SimpleBuilder/SimpleBuilder.dart',
    builder: (_) => const demo18.SimpleGetBuilderDemo(),
  ),
  (
    id: 'builder-bindings-builder',
    title: demo19.title,
    launch: demo19.main,
    description: demo19.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@BindingsBuilder/BindingsBuilder.dart',
    builder: (_) => const demo19.DependencyBindingsDemo(),
  ),
  (
    id: 'builder-get-x',
    title: demo20.title,
    launch: demo20.main,
    description: demo20.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@GetX/GetX.dart',
    builder: (_) => const demo20.ReactiveGetBuilderDemo(),
  ),
  (
    id: 'builder-obx',
    title: demo21.title,
    launch: demo21.main,
    description: demo21.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@Obx/Obx.dart',
    builder: (_) => const demo21.RxValueBuilderDemo(),
  ),
  (
    id: 'builder-obx-value',
    title: demo22.title,
    launch: demo22.main,
    description: demo22.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@ObxValue/ObxValue.dart',
    builder: (_) => const demo22.ExplicitRxBuilderDemo(),
  ),
  (
    id: 'builder-state-mixin-obx',
    title: demo23.title,
    launch: demo23.main,
    description: demo23.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@StateMixinObx/StateMixinObx.dart',
    builder: (_) => const demo23.ControllerStatusBuilderDemo(),
  ),
  (
    id: 'builder-list-view-builder',
    title: demo24.title,
    launch: demo24.main,
    description: demo24.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@ListView.builder/ListView.builder.dart',
    builder: (_) => const demo24.LazyListItemsDemo(),
  ),
  (
    id: 'builder-page-route-builder',
    title: demo25.title,
    launch: demo25.main,
    description: demo25.description,
    sourcePath: 'lib/pages/demos/Section@Builder教学/Demo@PageRouteBuilder/PageRouteBuilder.dart',
    builder: (_) => const demo25.RouteTransitionBuilderDemo(),
  ),
]);
