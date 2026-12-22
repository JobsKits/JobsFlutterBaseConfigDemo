import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoStrings;
import '../demos/Section@Builder教学/index.dart';
import '../demos/Section@状态管理/Demo@状态管理/state_management_demo.dart';
import '../demos/Section@系统能力与硬件通信/Demo@应用间跳转/应用间跳转.dart';
import '../demos/Section@Jobs封装控件/Demo@图标图片封装用法/JobsIconfontImage_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@功能Demo/Demo@启动与路由演示/startup_routing_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@功能Demo/Demo@第三方字体/Google_fonts_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@功能Demo/Demo@系统栏样式/系统栏样式.dart';
import '../demos/Section@Flutter专属Demo/Section@功能Demo/Demo@加载提示/loading_feedback_demo.dart';
import 'curated_catalog.dart';
import 'data_parity_catalog.dart';
import 'demo_collections.dart';
import 'extra_catalog.dart';
import 'home_layout.dart';
import 'interop_catalog.dart';
import 'legacy_catalog.dart';
import 'legacy_widget_teaching_catalog.dart';
import 'native_catalog.dart';
import 'native_scroll_teaching_catalog.dart';
import 'native_widget_teaching_catalog.dart';
import 'parallel_catalog.dart';
import 'platform_catalog.dart';
import 'swift_catalog.dart';
import 'swift_catalog_strings.dart';
import 'ui_parity_catalog.dart';
import 'wrapped_widget_teaching_catalog.dart';

export 'swift_catalog.dart' show flutterOnlyDemoGroup;
export 'interop_catalog.dart' show platformChannelDemoGroup;

// 作用：登记功能实验室的目录条目、源码入口和导航目标。

const nativeWidgetGroup = 'Flutter 原生控件';
const wrappedWidgetGroup = 'Jobs 封装控件';
const functionalDemoGroup = '功能 Demo';
const carouselDemoGroup = '轮播图';
const stateManagementDemoGroup = '状态管理';
const builderDemoGroup = 'Builder教学';
const previousUiExamples = '既有界面示例';
final demoGroups = List<String>.unmodifiable([
  ...swiftDemoGroups.keys,
  carouselDemoGroup,
  stateManagementDemoGroup,
  platformChannelDemoGroup,
  builderDemoGroup,
  wrappedWidgetGroup,
  flutterOnlyDemoGroup,
]);

const _stateManagementDemoIds = [
  'getx',
  'state-management',
  'provider',
  'riverpod',
  'bloc',
];

const _carouselDemoIds = {
  'legacy-complete-173', // 广告轮播组件
  'wrapped-widget-bannercarousel', // JobsBannerCarousel 本地图片用法
  'legacy-complete-156', // 滑块图片轮播
  'legacy-complete-155', // 卡片图片轮播
  'ui-avatar-history', // 下拉头像为轮播图
  'ui-parity-29', // 跑马灯文字
};

final hubDemos = <LegacyDemoEntry>[
  ...nativeWidgetTeachingDemos,
  ...nativeScrollTeachingDemos,
  ...wrappedWidgetTeachingDemos,
  ...legacyWidgetTeachingDemos,
  LegacyDemoEntry(
    id: 'wrapped-widget-iconfontimage',
    title: 'JobsIconfontImage',
    group: wrappedWidgetGroup,
    sourcePath: 'lib/pages/demos/Section@Jobs封装控件/Demo@图标图片封装用法/JobsIconfontImage_demo.dart',
    description: iconfontImageDescription,
    builder: (_) => const JobsIconfontImageDemo(),
  ),
  LegacyDemoEntry(
    id: 'state-management',
    title: '状态管理',
    group: functionalDemoGroup,
    sourcePath: 'lib/pages/demos/Section@状态管理/Demo@状态管理/state_management_demo.dart',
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
    id: 'local-fonts',
    title: localFontsDemoTitle,
    group: functionalDemoGroup,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@第三方字体/Google_fonts_demo.dart',
    description: localFontsDemoDescription,
    tags: const ['字体', 'Font', 'FontManifest'],
    builder: (_) => const LocalFontsDemo(),
  ),
  LegacyDemoEntry(
    id: 'inter-app-launch',
    title: interAppLaunchTitle,
    group: functionalDemoGroup,
    sourcePath: 'lib/pages/demos/Section@系统能力与硬件通信/Demo@应用间跳转/应用间跳转.dart',
    description: interAppLaunchDescription,
    tags: const ['URL Scheme', 'Swift', 'SwiftUI', 'OC', 'iOS'],
    builder: (_) => const InterAppLaunchDemo(),
  ),
  LegacyDemoEntry(
    id: 'startup-routing',
    title: startupRoutingTitle,
    group: functionalDemoGroup,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@启动与路由演示/startup_routing_demo.dart',
    description: startupRoutingDescription,
    tags: const ['Navigator', 'pushReplacement', '开屏'],
    builder: (_) => const StartupRoutingDemo(),
  ),
  LegacyDemoEntry(
    id: 'system-overlay-style',
    title: systemUiOverlayStyleTitle,
    group: functionalDemoGroup,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@系统栏样式/系统栏样式.dart',
    description: systemUiOverlayStyleDescription,
    tags: const ['SystemChrome', 'SystemUiOverlayStyle', '状态栏', '导航栏'],
    builder: (_) => const SystemUiOverlayStyleDemo(),
  ),
  LegacyDemoEntry(
    id: 'loading-feedback',
    title: loadingFeedbackTitle,
    group: functionalDemoGroup,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@加载提示/loading_feedback_demo.dart',
    description: loadingFeedbackDescription,
    tags: const ['EasyLoading', '加载中', '进度', '遮罩'],
    builder: (_) => const LoadingFeedbackDemo(),
  ),
  for (final MapEntry(
        key: id,
        value: collection,
      )
      in demoCollections.entries)
    LegacyDemoEntry(
      id: id,
      title: collection.title,
      group: functionalDemoGroup,
      sourcePath: collection.sourcePath,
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
  ...platformChannelDemos,
  for (final demo in builderTeachingDemos)
    LegacyDemoEntry(
      id: demo.id,
      title: demo.title,
      group: builderDemoGroup,
      sourcePath: demo.sourcePath,
      description: demo.description,
      builder: demo.builder,
    ),
  ...extraDemos,
  ...uiParityDemos,
  ...platformDemos,
  ...legacyDemos,
  ...curatedDemos,
];

final _directoryEntryById = {
  for (final entry in hubDemos)
    if (!demoCollectionParentByChild.containsKey(entry.id) &&
        _supportsDirectoryEntry(entry.id))
      entry.id: entry,
};

bool _supportsDirectoryEntry(String id) =>
    id != 'legacy-complete-4' ||
    (!kIsWeb &&
        const {
          TargetPlatform.iOS,
          TargetPlatform.android,
        }.contains(defaultTargetPlatform));

final _swiftDirectoryByFlutterId = {
  for (final group in swiftDemoGroups.entries)
    for (final route in group.value)
      route.flutterID: (
        group: group.key,
        swiftID: route.swiftID,
      ),
};

final hubDirectoryDemos = List<LegacyDemoEntry>.unmodifiable([
  for (final group in swiftDemoGroups.values)
    for (final route in group)
      if (!_carouselDemoIds.contains(route.flutterID) &&
          !_stateManagementDemoIds.contains(route.flutterID))
        ?_directoryEntryById[route.flutterID],
  for (final id in _carouselDemoIds) ?_directoryEntryById[id],
  for (final id in _stateManagementDemoIds) ?_directoryEntryById[id],
  for (final entry in platformChannelDemos) ?_directoryEntryById[entry.id],
  for (final demo in builderTeachingDemos) ?_directoryEntryById[demo.id],
  for (final entry in _directoryEntryById.values)
    if (demoDirectoryGroup(entry) == wrappedWidgetGroup) entry,
  for (final subgroup in _flutterOnlySubgroups.values) ...subgroup,
]);

final _flutterOnlySubgroups = _directoryEntryById.values
    .where((entry) => demoDirectoryGroup(entry) == flutterOnlyDemoGroup)
    .fold(
      <String, List<LegacyDemoEntry>>{},
      (groups, entry) {
        groups
            .putIfAbsent(
              entry.group,
              () => [],
            )
            .add(entry);
        return groups;
      },
    );

// 首页只展示子组名。实际示例仍用原 ID 参与搜索、最近使用和布局记忆。
final flutterSectionNames = List<String>.unmodifiable(
  _flutterOnlySubgroups.keys,
);

List<LegacyDemoEntry> flutterSectionEntries(String section, HomeLayout layout) {
  final ids = layout.ordered(
    _flutterOnlySubgroups[section]!.map((entry) => entry.id),
    layout.entries,
  );
  return [for (final id in ids) _directoryEntryById[id]!];
}

void registerDemoDirectoryStrings() =>
    JobsDemoStrings.registerTranslations(swiftCatalogTranslations);

Widget _stateManagement(BuildContext context) => const StateManagementPage();

String demoDirectoryGroup(LegacyDemoEntry entry) {
  if (_carouselDemoIds.contains(entry.id)) return carouselDemoGroup;
  if (_stateManagementDemoIds.contains(entry.id)) {
    return stateManagementDemoGroup;
  }
  if (entry.group == platformChannelDemoGroup ||
      entry.group == builderDemoGroup ||
      entry.group == wrappedWidgetGroup) {
    return entry.group;
  }
  return _swiftDirectoryByFlutterId[entry.id]?.group ?? flutterOnlyDemoGroup;
}

String? demoDirectorySwiftID(LegacyDemoEntry entry) =>
    _swiftDirectoryByFlutterId[entry.id]?.swiftID;

bool usesSwiftDirectoryRowStyle(LegacyDemoEntry entry) =>
    _swiftDirectoryByFlutterId.containsKey(entry.id);

String demoDirectoryTitle(LegacyDemoEntry entry) =>
    swiftCatalogRowTitles[entry.id] ?? entry.title;

String? demoDirectorySection(LegacyDemoEntry entry) =>
    switch (demoDirectoryGroup(entry)) {
      '数据库' => nativeDatabaseDemoSection,
      flutterOnlyDemoGroup => entry.group,
      _ => null,
    };

void restoreDemoDirectoryLayout(HomeLayout layout) {
  restoreNativeScrollSection(layout.entries);
  final restoredGroups = layout.groups.where(demoGroups.contains).toSet();
  // 最早的三组布局用过同名键，不能把旧子组恢复到新版目录首位。
  if (layout.groups.contains(nativeWidgetGroup) ||
      layout.groups.contains(functionalDemoGroup)) {
    restoredGroups.remove(wrappedWidgetGroup);
  }
  // 上一版完整目录新增组时，保持「Flutter 专属 Demo」原有的末尾位置。
  final insertWrapped =
      restoredGroups.length == demoGroups.length - 1 &&
      !restoredGroups.contains(wrappedWidgetGroup) &&
      restoredGroups.last == flutterOnlyDemoGroup;
  layout.groups
    ..clear()
    ..addAll([
      for (final group in restoredGroups) ...[
        if (insertWrapped && group == flutterOnlyDemoGroup) wrappedWidgetGroup,
        group,
      ],
      if (!insertWrapped)
        ...demoGroups.where((group) => !restoredGroups.contains(group)),
    ]);
  layout.collapsed.removeWhere(
    (group) => group != '@pinned' && !demoGroups.contains(group),
  );
  for (final group in demoGroups) {
    if (group != demoGroups.first && !restoredGroups.contains(group)) {
      layout.collapsed.add(group);
    }
  }
}

// 旧排序里列表、分页和刷新分散在原生控件之间。只迁移旧记录，
// 保留原条目的相对次序，用户在新分组里的拖排仍然优先。
void restoreNativeScrollSection(List<String> order) {
  if (order.isEmpty) return;
  final ids = nativeScrollTeachingDemos.map((demo) => demo.id).toSet();
  if (order.contains(ids.first) || !order.any(ids.contains)) return;
  final saved = order.where(ids.contains).toList();
  order.removeWhere(ids.contains);
  final lastWidget = order.lastIndexWhere(
    (id) => _directoryEntryById[id]?.group == nativeWidgetGroup,
  );
  order.insertAll(lastWidget + 1, {
    ids.first,
    ...saved,
    ...ids,
  });
}

bool isPreviousUiExample(LegacyDemoEntry entry) =>
    _previousUiExamples.contains(entry.id) ||
    const {'基础与布局', '几何与粒子', '交互与阅读'}.contains(entry.group);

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
