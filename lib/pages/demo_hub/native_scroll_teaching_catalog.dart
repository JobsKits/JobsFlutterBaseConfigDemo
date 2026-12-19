import '../demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@SingleChildScrollView单子组件滚动/single_child_scroll_view_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@ListView线性滚动列表/list_view_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@GridView网格滚动列表/grid_view_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@PageView整页滑动/page_view_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@ListWheelScrollView滚轮选择/list_wheel_scroll_view_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@CustomScrollView组合滚动/custom_scroll_view_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@NestedScrollView嵌套滚动/nested_scroll_view_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@RefreshIndicator原生下拉刷新/refresh_indicator_demo.dart';
import 'legacy_catalog.dart';

// 作用：按单个子树、列表、分页、组合滚动与刷新排列原生滚动教学入口。

const nativeScrollSection = '原生滚动组件';

final nativeScrollTeachingDemos = [
  LegacyDemoEntry(
    id: 'native-widget-single-child-scroll-view',
    title: 'SingleChildScrollView',
    group: nativeScrollSection,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@SingleChildScrollView单子组件滚动/single_child_scroll_view_demo.dart',
    description: singleChildScrollViewDescription,
    tags: const [
      '单个子树',
      '横纵切换',
      'UIScrollView',
      'ScrollController',
      'Scrollbar',
      'contentOffset',
      'animateTo',
    ],
    builder: (_) => const SingleChildScrollViewTeachingDemo(),
  ),
  LegacyDemoEntry(
    id: 'native-widget-list-view',
    title: 'ListView',
    group: nativeScrollSection,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@ListView线性滚动列表/list_view_demo.dart',
    description: listViewDescription,
    tags: const ['线性列表', '固定行高', 'UITableView'],
    builder: (_) => const ListViewTeachingDemo(),
  ),
  LegacyDemoEntry(
    id: 'native-widget-grid-view',
    title: 'GridView',
    group: nativeScrollSection,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@GridView网格滚动列表/grid_view_demo.dart',
    description: gridViewDescription,
    tags: const ['网格列表', '固定列数', 'UICollectionView'],
    builder: (_) => const GridViewTeachingDemo(),
  ),
  LegacyDemoEntry(
    id: 'native-widget-page-view',
    title: 'PageView',
    group: nativeScrollSection,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@PageView整页滑动/page_view_demo.dart',
    description: pageViewDescription,
    tags: const ['整页滑动', '分页吸附', 'PageController'],
    builder: (_) => const PageViewTeachingDemo(),
  ),
  LegacyDemoEntry(
    id: 'native-widget-list-wheel-scroll-view',
    title: 'ListWheelScrollView',
    group: nativeScrollSection,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@ListWheelScrollView滚轮选择/list_wheel_scroll_view_demo.dart',
    description: listWheelScrollViewDescription,
    tags: const ['滚轮选择', '居中吸附', 'FixedExtentScrollPhysics', 'UIPickerView'],
    builder: (_) => const ListWheelScrollViewTeachingDemo(),
  ),
  LegacyDemoEntry(
    id: 'native-widget-custom-scroll-view',
    title: 'CustomScrollView',
    group: nativeScrollSection,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@CustomScrollView组合滚动/custom_scroll_view_demo.dart',
    description: customScrollViewDescription,
    tags: const [
      '组合滚动',
      'Sliver',
      'SliverGrid',
      'SliverList',
      'SliverToBoxAdapter',
    ],
    builder: (_) => const CustomScrollViewTeachingDemo(),
  ),
  LegacyDemoEntry(
    id: 'native-widget-nested-scroll-view',
    title: 'NestedScrollView',
    group: nativeScrollSection,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@NestedScrollView嵌套滚动/nested_scroll_view_demo.dart',
    description: nestedScrollViewDescription,
    tags: const ['嵌套滚动', '共享页头', 'TabBarView', 'PageStorageKey'],
    builder: (_) => const NestedScrollViewTeachingDemo(),
  ),
  LegacyDemoEntry(
    id: 'native-widget-refresh-indicator',
    title: 'RefreshIndicator',
    group: nativeScrollSection,
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生滚动组件/Demo@RefreshIndicator原生下拉刷新/refresh_indicator_demo.dart',
    description: refreshIndicatorDescription,
    tags: const ['下拉刷新', '短列表', 'UIRefreshControl'],
    builder: (_) => const RefreshIndicatorTeachingDemo(),
  ),
];
