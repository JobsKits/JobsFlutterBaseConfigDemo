import 'dart:ui' show Locale;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoStrings;
import 'package:jobs_flutter_base_config/pages/demo_hub/demo_collections.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/home_layout.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/hub_catalog.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/swift_catalog.dart'
    show swiftDemoGroups;

// 作用：核对 Swift 风格的 Demo 分组、稳定 ID 和入口次序。

void main() {
  test(
    'Swift 风格目录的分组和首组保持基准顺序',
    () {
      expect(
        demoGroups,
        [
          '微应用与容器技术学习',
          '数据库',
          '系统能力与硬件通信',
          'JobsSwiftTimer系列衍生产品',
          'Label',
          '阿里巴巴矢量图标库',
          'Pods集成@其他外源框架使用示例',
          'Pods集成@网络请求适用示例',
          '3rd集成@区分设备条件编译',
          '直播项目相关',
          '炫技特效',
          '实用UI@Sys',
          '实用工具集',
          '一些常见功能模块页面',
          'JXSegmentedView',
          '富文本/普通文本处理',
          '安全推页面（高度自定义）',
          '其他',
          carouselDemoGroup,
          stateManagementDemoGroup,
          platformChannelDemoGroup,
          builderDemoGroup,
          wrappedWidgetGroup,
          flutterOnlyDemoGroup,
        ],
      );
      final entries = hubDirectoryDemos
          .where((entry) => demoDirectoryGroup(entry) == demoGroups.first)
          .map((entry) => entry.id);
      expect(
        entries,
        [
          'parity-micro-bridge',
          'session-isolation',
          'parity-mpaas',
          'parity-sandbox',
          'parity-pwa',
          'jobs-remote-kits',
        ],
      );
    },
  );

  test(
    '已有稳定 ID 保持可发现，专题原成员和平台数据库不重复陈列',
    () {
      final byID = {
        for (final entry in hubDemos) entry.id: entry,
      };
      expect(byID.length, hubDemos.length);
      final visibleIDs = hubDirectoryDemos.map((entry) => entry.id).toList();
      expect(
        visibleIDs.toSet().length,
        visibleIDs.length,
      );
      final nativeSQLiteSupported =
          !kIsWeb &&
          const {
            TargetPlatform.iOS,
            TargetPlatform.android,
          }.contains(defaultTargetPlatform);
      for (final entry in hubDemos) {
        final collectionId = demoCollectionParentByChild[entry.id];
        if (collectionId != null) {
          expect(
            visibleIDs,
            isNot(contains(entry.id)),
          );
          expect(
            visibleIDs,
            contains(collectionId),
          );
          expect(
            demoCollections[collectionId]?.memberIds,
            contains(entry.id),
          );
        } else if (entry.id == 'legacy-complete-4' && !nativeSQLiteSupported) {
          expect(
            visibleIDs,
            isNot(contains(entry.id)),
          );
        } else {
          expect(
            visibleIDs,
            contains(entry.id),
          );
        }
      }
      final mappedIDs = swiftDemoGroups.values.expand(
        (routes) => routes.map((route) => route.flutterID),
      );
      expect(
        mappedIDs.toSet().length,
        mappedIDs.length,
      );
      expect(
        byID.keys,
        containsAll(
          mappedIDs.where(
            (id) => id != 'platform-core-data' && id != 'platform-harmony-rdb',
          ),
        ),
      );
      final nativeRows = hubDirectoryDemos
          .where((entry) => demoDirectoryGroup(entry) == '数据库')
          .toList();
      expect(
        nativeRows.every((entry) => demoDirectorySection(entry) == '原生数据库'),
        isTrue,
      );
      expect(
        nativeRows.map((entry) => entry.id),
        isNot(contains('parity-object-store')),
      );
      expect(
        isPreviousUiExample(byID['ui-parity-32']!),
        isTrue,
      );
      final state = byID['state-management']!;
      expect(
        demoDirectoryGroup(state),
        stateManagementDemoGroup,
      );
      expect(
        demoDirectorySection(state),
        isNull,
      );
    },
  );

  test('Jobs 封装控件独立展示，其余 13 个子组覆盖全部 Flutter 专属入口', () {
    final wrapped = hubDirectoryDemos.where(
      (entry) => demoDirectoryGroup(entry) == wrappedWidgetGroup,
    );
    expect(wrapped, hasLength(43));
    for (final entry in wrapped) {
      expect(demoDirectorySection(entry), isNull);
      expect(entry.entryPath, startsWith('lib/pages/demos/Section@Jobs封装控件/'));
    }
    expect(flutterSectionNames, [
      nativeWidgetGroup,
      '原生滚动组件',
      functionalDemoGroup,
      '交互与动画',
      '基础与布局',
      '网络与存储',
      '原生能力对齐',
      '基础功能与导航容器',
      '媒体与设备',
      '数据与状态',
      '几何与粒子',
      '交互与阅读',
      '产品工作流',
    ]);
    final layout = HomeLayout();
    expect(
      flutterSectionNames.expand((name) => flutterSectionEntries(name, layout)),
      hubDirectoryDemos.where(
        (entry) => demoDirectoryGroup(entry) == flutterOnlyDemoGroup,
      ),
    );
  });

  test(
    '状态管理与 Flutter 原生互通各自独立成组',
    () {
      Iterable<String> titles(String group) => hubDirectoryDemos
          .where((entry) => demoDirectoryGroup(entry) == group)
          .map((entry) => entry.title);

      expect(
        titles(stateManagementDemoGroup),
        [
          'GetX',
          '状态管理',
          'Provider',
          'Riverpod',
          'BLoC',
        ],
      );
      expect(
        titles(platformChannelDemoGroup),
        [
          'BasicMessageChannel',
          'EventChannel',
          'MethodChannel',
        ],
      );
      registerDemoDirectoryStrings();
      expect(
        const JobsDemoStrings(Locale('en')).text(platformChannelDemoGroup),
        'Flutter and Native Interop',
      );
    },
  );

  test(
    '轮播示例连续排在同一首页组并保留原 Swift 标识',
    () {
      const ids = [
        'legacy-complete-173',
        'wrapped-widget-bannercarousel',
        'legacy-complete-156',
        'legacy-complete-155',
        'ui-avatar-history',
        'ui-parity-29',
      ];
      final rows = hubDirectoryDemos
          .where((entry) => demoDirectoryGroup(entry) == carouselDemoGroup)
          .toList();
      expect(
        rows.map((entry) => entry.id),
        ids,
      );
      final start = hubDirectoryDemos.indexOf(rows.first);
      expect(
        hubDirectoryDemos.sublist(
          start,
          start + rows.length,
        ),
        rows,
      );
      expect(
        rows.map(demoDirectorySection),
        everyElement(isNull),
      );
      expect(
        demoDirectorySwiftID(rows[4]),
        'JobsAvatarHistoryDemoVC',
      );
      expect(
        demoDirectorySwiftID(rows[5]),
        'JobsMarqueeDemoVC',
      );
      expect(
        rows.map(usesSwiftDirectoryRowStyle),
        [
          false,
          false,
          false,
          false,
          true,
          true,
        ],
      );

      registerDemoDirectoryStrings();
      expect(
        const JobsDemoStrings(Locale('en')).text(carouselDemoGroup),
        'Image carousels',
      );
    },
  );

  test(
    '微应用目录使用 Swift 标题和本地化，保留既有搜索名',
    () {
      registerDemoDirectoryStrings();
      final entry = hubDirectoryDemos.first;
      expect(entry.title, '微应用白名单桥接');
      expect(
        demoDirectoryTitle(entry),
        '微应用 / 微程序：JS 与 Native 白名单桥接',
      );
      expect(
        demoDirectorySwiftID(entry),
        'JobsMicroApplicationDemoVC',
      );
      expect(
        const JobsDemoStrings(Locale('en')).text(demoDirectoryTitle(entry)),
        'Micro apps: allowlisted JS–native bridge',
      );
    },
  );

  test(
    '迁移旧三组时保留条目排序与置顶，并展开新的第一组',
    () {
      final layout = HomeLayout()
        ..restore({
          'groups': ['功能 Demo', 'Flutter 原生控件', 'Jobs 封装控件'],
          'entries': ['session-isolation', 'state-management'],
          'pinned': ['legacy-linked-tabs', 'ui-parity-15'],
          'collapsed': ['功能 Demo', 'Jobs 封装控件', '@pinned'],
        });
      restoreDemoDirectoryLayout(layout);

      expect(layout.groups, demoGroups);
      expect(
        layout.entries,
        ['session-isolation', 'state-management'],
      );
      expect(
        layout.pinned,
        ['legacy-linked-tabs', 'ui-parity-15'],
      );
      expect(
        layout.collapsed,
        {'@pinned', ...demoGroups.skip(1)},
      );
    },
  );

  test('完整旧布局插入 Jobs 组，二级目录沿用组内次序，重启保留自定义组位置', () {
    final layout = HomeLayout()
      ..restore({
        'groups': demoGroups
            .where((name) => name != wrappedWidgetGroup)
            .toList(),
        'entries': [
          'native-widget-grid-view',
          'wrapped-widget-button',
          'native-widget-list-view',
        ],
        'pinned': ['wrapped-widget-button'],
      });
    restoreDemoDirectoryLayout(layout);
    expect(layout.groups, demoGroups);
    expect(layout.collapsed, {wrappedWidgetGroup});
    expect(layout.pinned, ['wrapped-widget-button']);
    expect(
      flutterSectionEntries(
        '原生滚动组件',
        layout,
      ).take(3).map((entry) => entry.title),
      ['SingleChildScrollView', 'GridView', 'ListView'],
    );
    layout.groups
      ..remove(wrappedWidgetGroup)
      ..insert(0, wrappedWidgetGroup);
    layout.collapsed.remove(wrappedWidgetGroup);
    final saved = layout.snapshot;
    restoreDemoDirectoryLayout(layout);
    expect(layout.snapshot, saved);
  });

  test(
    '恢复新目录时保留自定义排序和显式折叠',
    () {
      final layout = HomeLayout()
        ..restore({
          'groups': ['数据库', demoGroups.first, flutterOnlyDemoGroup],
          'collapsed': [demoGroups.first],
        });
      restoreDemoDirectoryLayout(layout);

      expect(
        layout.groups.take(3),
        [
          '数据库',
          demoGroups.first,
          flutterOnlyDemoGroup,
        ],
      );
      expect(
        layout.groups.toSet(),
        demoGroups.toSet(),
      );
      expect(
        layout.collapsed,
        contains(demoGroups.first),
      );
      expect(
        layout.collapsed,
        isNot(contains('数据库')),
      );
      expect(
        layout.collapsed,
        isNot(contains(flutterOnlyDemoGroup)),
      );
      expect(
        layout.collapsed,
        contains('其他'),
      );
    },
  );
}
