import 'package:flutter/widgets.dart';

import '../demos/Demo@状态管理/state_management_demo.dart';
import '../demos/Demo@应用间跳转/应用间跳转.dart';
import '../demos/Demo@图标图片封装用法/JobsIconfontImage_demo.dart';
import '../demos/Demo@启动与路由演示/startup_routing_demo.dart';
import '../demos/Demo@系统栏样式/系统栏样式.dart';
import '../demos/Demo@加载提示/loading_feedback_demo.dart';
import 'curated_catalog.dart';
import 'data_parity_catalog.dart';
import 'demo_collections.dart';
import 'extra_catalog.dart';
import 'interop_catalog.dart';
import 'legacy_catalog.dart';
import 'legacy_widget_teaching_catalog.dart';
import 'native_catalog.dart';
import 'native_widget_teaching_catalog.dart';
import 'parallel_catalog.dart';
import 'platform_catalog.dart';
import 'ui_parity_catalog.dart';
import 'wrapped_widget_teaching_catalog.dart';

const nativeWidgetGroup = 'Flutter 原生控件';
const wrappedWidgetGroup = 'Jobs 封装控件';
const functionalDemoGroup = '功能 Demo';
const previousUiExamples = '既有界面示例';
const demoGroups = [nativeWidgetGroup, wrappedWidgetGroup, functionalDemoGroup];

final hubDemos = <LegacyDemoEntry>[
  ...nativeWidgetTeachingDemos,
  ...wrappedWidgetTeachingDemos,
  ...legacyWidgetTeachingDemos,
  LegacyDemoEntry(
    id: 'wrapped-widget-iconfontimage',
    title: 'JobsIconfontImage',
    group: wrappedWidgetGroup,
    sourcePath: 'lib/demos/Demo@图标图片封装用法/JobsIconfontImage_demo.dart',
    description: iconfontImageDescription,
    builder: (_) => const JobsIconfontImageDemo(),
  ),
  LegacyDemoEntry(
    id: 'state-management',
    title: '状态管理',
    group: functionalDemoGroup,
    sourcePath: 'lib/demos/Demo@状态管理/state_management_demo.dart',
    description: stateManagementDescription,
    builder: _stateManagement,
    tags: const [
      'setState',
      'ValueNotifier',
      'StreamBuilder',
      'GetX',
      'Provider',
      'Riverpod',
      'BLoC',
      'Cubit',
    ],
  ),
  LegacyDemoEntry(
    id: 'inter-app-launch',
    title: interAppLaunchTitle,
    group: functionalDemoGroup,
    sourcePath: 'lib/demos/Demo@应用间跳转/应用间跳转.dart',
    description: interAppLaunchDescription,
    tags: const ['URL Scheme', 'Swift', 'SwiftUI', 'OC', 'iOS'],
    builder: (_) => const InterAppLaunchDemo(),
  ),
  LegacyDemoEntry(
    id: 'startup-routing',
    title: startupRoutingTitle,
    group: functionalDemoGroup,
    sourcePath: 'lib/demos/Demo@启动与路由演示/startup_routing_demo.dart',
    description: startupRoutingDescription,
    tags: const ['Navigator', 'pushReplacement', '开屏'],
    builder: (_) => const StartupRoutingDemo(),
  ),
  LegacyDemoEntry(
    id: 'system-overlay-style',
    title: systemUiOverlayStyleTitle,
    group: functionalDemoGroup,
    sourcePath: 'lib/demos/Demo@系统栏样式/系统栏样式.dart',
    description: systemUiOverlayStyleDescription,
    tags: const ['SystemChrome', 'SystemUiOverlayStyle', '状态栏', '导航栏'],
    builder: (_) => const SystemUiOverlayStyleDemo(),
  ),
  LegacyDemoEntry(
    id: 'loading-feedback',
    title: loadingFeedbackTitle,
    group: functionalDemoGroup,
    sourcePath: 'lib/demos/Demo@加载提示/loading_feedback_demo.dart',
    description: loadingFeedbackDescription,
    tags: const ['EasyLoading', '加载中', '进度', '遮罩'],
    builder: (_) => const LoadingFeedbackDemo(),
  ),
  for (final MapEntry(key: id, value: collection) in demoCollections.entries)
    LegacyDemoEntry(
      id: id,
      title: collection.title,
      group: functionalDemoGroup,
      sourcePath: 'lib/demos/Demo@${collection.title}/collection_demo.dart',
      description: demoCollectionDescription,
      builder: collection.buildPage,
    ),
  for (final entry in parallelDemos)
    LegacyDemoEntry(
      id: entry.id,
      title: entry.title,
      group: entry.group,
      sourcePath: entry.sourcePath,
      description: entry.description,
      tags: entry.tags,
      builder: entry.builder,
    ),
  ...nativeDemos,
  ...dataParityDemos,
  ...interopDemos,
  ...extraDemos,
  ...uiParityDemos,
  ...platformDemos,
  ...legacyDemos,
  ...curatedDemos,
];

final hubDirectoryDemos = hubDemos
    .where((entry) => !demoCollectionParentByChild.containsKey(entry.id))
    .toList(growable: false);

Widget _stateManagement(BuildContext context) => const StateManagementPage();

String? demoDirectoryGroup(LegacyDemoEntry entry) => switch (entry.group) {
  nativeWidgetGroup => nativeWidgetGroup,
  wrappedWidgetGroup => wrappedWidgetGroup,
  _ =>
    _previousUiExamples.contains(entry.id) ||
            const {'基础与布局', '几何与粒子', '交互与阅读'}.contains(entry.group)
        ? null
        : functionalDemoGroup,
};

// 仍可从「既有界面示例」、搜索、置顶或最近进入这些组合与历史控件用法。
const _previousUiExamples = {
  'parallel-clock',
  'parallel-popup',
  'parallel-progress',
  'parallel-code-input',
  'parallel-wallet-cards',
  'parallel-slide-unlock',
  'parallel-pattern-unlock',
  'parallel-animated-number',
  'parallel-side-menu',
  'calendar',
  'extra-sphere',
  'extra-clock',
  'extra-progress',
  'legacy-extra-input',
  'legacy-shapes',
  'legacy-tap',
  'legacy-drag',
  'legacy-swipe',
  'legacy-scale',
  'legacy-gesture-dsl',
  'legacy-animated-button',
  'legacy-tween',
  'legacy-overlay',
  'legacy-dialog',
  'legacy-dialog-options',
  'legacy-floating-button',
  'legacy-fortune',
  'legacy-complete-11',
  'legacy-complete-12',
  'legacy-complete-41',
  'legacy-complete-66',
  'legacy-complete-89',
  'legacy-complete-98',
  'legacy-complete-99',
  'legacy-complete-100',
  'legacy-complete-104',
  'legacy-complete-107',
  'legacy-complete-112',
  'legacy-complete-146',
  'legacy-complete-147',
  'legacy-complete-148',
  'legacy-complete-155',
  'legacy-complete-156',
  'legacy-complete-173',
  'ui-parity-0',
  'ui-parity-6',
  'ui-parity-8',
  'ui-parity-9',
  'ui-parity-10',
  'ui-parity-11',
  'ui-parity-12',
  'ui-parity-13',
  'ui-parity-14',
  'ui-parity-15',
  'ui-parity-16',
  'ui-parity-17',
  'ui-parity-18',
  'ui-parity-19',
  'ui-parity-20',
  'ui-parity-21',
  'ui-parity-22',
  'ui-parity-23',
  'ui-parity-25',
  'ui-parity-26',
  'ui-parity-28',
  'ui-parity-29',
  'ui-parity-31',
  'ui-parity-32',
};
