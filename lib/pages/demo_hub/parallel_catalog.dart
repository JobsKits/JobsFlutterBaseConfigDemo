import '../demos/Section@炫技特效/Demo@钱包卡片/钱包卡片.dart';
import '../demos/Section@炫技特效/Demo@滑动解锁/滑动解锁.dart';
import '../demos/Section@炫技特效/Demo@手势解锁/手势解锁.dart';
import '../demos/Section@JobsSwiftTimer系列衍生产品/Demo@数字动效/数字动效.dart';
import '../demos/Section@Flutter专属Demo/Section@交互与动画/Demo@环形进度/环形进度.dart';
import '../demos/Section@Flutter专属Demo/Section@交互与动画/Demo@验证码输入/验证码输入.dart';
import '../demos/Section@炫技特效/Demo@折叠分组/折叠分组.dart';
import '../demos/Section@Flutter专属Demo/Section@基础与布局/Demo@翻页浏览/翻页浏览.dart';
import '../demos/Section@Flutter专属Demo/Section@基础与布局/Demo@瀑布流/瀑布流.dart';
import 'package:flutter/widgets.dart';
import '../demos/Section@Flutter专属Demo/Section@交互与动画/Demo@侧滑菜单/侧滑菜单.dart';
import '../demos/Section@JobsSwiftTimer系列衍生产品/Demo@悬浮时钟/悬浮时钟.dart';
import '../demos/Section@实用UI@Sys/Demo@搜索历史/搜索历史.dart';
import '../demos/Section@实用UI@Sys/Demo@空态重载/空态重载.dart';
import '../demos/Section@Pods集成@其他外源框架使用示例/Demo@弹出菜单/弹出菜单.dart';

// 作用：登记跨平台对照的目录条目、源码入口和导航目标。

class NewDemoEntry {
  const NewDemoEntry({
    required this.id,
    required this.title,
    required this.group,
    required this.sourcePath,
    required this.builder,
    this.tags = const [],
    this.description,
  });
  final String id;
  final String title;
  final String group;
  final String sourcePath;
  final WidgetBuilder builder;
  final List<String> tags;
  final String? description;
}

final parallelDemos = <NewDemoEntry>[
  NewDemoEntry(
    id: 'parallel-side-menu',
    title: '侧滑菜单',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@侧滑菜单/侧滑菜单.dart',
    description: parallelSideMenuDescription,
    builder: (_) => const SideMenuDemo(),
    tags: ['drawer', 'JobsSideMenu', '半开', '全开'],
  ),
  NewDemoEntry(
    id: 'parallel-clock',
    title: '悬浮时钟',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@悬浮时钟/悬浮时钟.dart',
    description: parallelClockDescription,
    builder: (_) => const FloatingClockDemo(),
    tags: ['floating', 'drag', '磁吸'],
  ),
  NewDemoEntry(
    id: 'parallel-search',
    title: '搜索历史',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@实用UI@Sys/Demo@搜索历史/搜索历史.dart',
    description: parallelSearchDescription,
    builder: (_) => const SearchHistoryDemo(),
    tags: ['search', 'history', 'JobsSearcher'],
  ),
  NewDemoEntry(
    id: 'parallel-empty',
    title: '空态重载',
    group: '基础与布局',
    sourcePath: 'lib/pages/demos/Section@实用UI@Sys/Demo@空态重载/空态重载.dart',
    description: parallelEmptyDescription,
    builder: (_) => const EmptyStateDemo(),
    tags: ['empty', 'JobsEmptyAuto', 'retry'],
  ),
  NewDemoEntry(
    id: 'parallel-popup',
    title: '弹出菜单',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@弹出菜单/弹出菜单.dart',
    description: parallelPopupDescription,
    builder: (_) => const PopupMenuDemo(),
    tags: ['popup', 'menu', 'JobsPopupMenu'],
  ),
  NewDemoEntry(
    id: 'parallel-progress',
    title: '环形进度',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@环形进度/环形进度.dart',
    description: parallelProgressDescription,
    builder: (_) => const CircularProgressDemo(),
  ),
  NewDemoEntry(
    id: 'parallel-code-input',
    title: '验证码输入',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@验证码输入/验证码输入.dart',
    description: parallelCodeInputDescription,
    builder: (_) => const CodeInputDemo(),
  ),
  NewDemoEntry(
    id: 'parallel-groups',
    title: '折叠分组',
    group: '基础与布局',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@折叠分组/折叠分组.dart',
    description: parallelGroupsDescription,
    builder: (_) => const CollapsibleGroupsDemo(),
  ),
  NewDemoEntry(
    id: 'parallel-pages',
    title: '翻页浏览',
    group: '基础与布局',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@翻页浏览/翻页浏览.dart',
    description: parallelPagesDescription,
    builder: (_) => const PageBrowsingDemo(),
  ),
  NewDemoEntry(
    id: 'parallel-masonry',
    title: '瀑布流',
    group: '基础与布局',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@瀑布流/瀑布流.dart',
    description: parallelMasonryDescription,
    builder: (_) => const MasonryDemo(),
  ),
  NewDemoEntry(
    id: 'parallel-wallet-cards',
    title: '钱包卡片',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@钱包卡片/钱包卡片.dart',
    description: parallelWalletCardsDescription,
    builder: (_) => const WalletCardsDemo(),
  ),
  NewDemoEntry(
    id: 'parallel-slide-unlock',
    title: '滑动解锁',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@滑动解锁/滑动解锁.dart',
    description: parallelSlideUnlockDescription,
    builder: (_) => const SlideUnlockDemo(),
  ),
  NewDemoEntry(
    id: 'parallel-pattern-unlock',
    title: '手势解锁',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@手势解锁/手势解锁.dart',
    description: parallelPatternUnlockDescription,
    builder: (_) => const PatternUnlockDemo(),
  ),
  NewDemoEntry(
    id: 'parallel-animated-number',
    title: '数字动效',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@数字动效/数字动效.dart',
    description: parallelAnimatedNumberDescription,
    builder: (_) => const AnimatedNumberDemo(),
  ),
];
