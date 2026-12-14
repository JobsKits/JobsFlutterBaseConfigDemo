import '../demos/Section@Flutter专属Demo/Section@基础与布局/Demo@布局尺寸联动/布局尺寸联动.dart';
import '../demos/Section@Flutter专属Demo/Section@基础与布局/Demo@双向UI自适应/双向UI自适应.dart';
import '../demos/Section@实用工具集/Demo@相册与照片滤镜/相册与照片滤镜.dart';
import 'legacy_catalog.dart';
import '../demos/Section@炫技特效/Demo@球形点选/球形点选.dart';
import '../demos/Section@JobsSwiftTimer系列衍生产品/Demo@模拟时钟/模拟时钟.dart';
import '../demos/Section@JobsSwiftTimer系列衍生产品/Demo@四向进度/四向进度.dart';
import '../demos/Section@实用工具集/Demo@任意冻结列表格/任意冻结列表格.dart';
import '../demos/Section@Pods集成@其他外源框架使用示例/Demo@农历与节气/农历与节气.dart';

// 作用：登记补充示例的目录条目、源码入口和导航目标。

final extraDemos = <LegacyDemoEntry>[
  LegacyDemoEntry(
    id: 'adaptive-ui',
    title: adaptiveUiDemoTitle,
    group: '基础与布局',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@双向UI自适应/双向UI自适应.dart',
    description: adaptiveUiDemoDescription,
    builder: (_) => const AdaptiveUiDemo(),
    tags: const ['.ui', 'Material', 'Cupertino', '平台自适应'],
  ),
  LegacyDemoEntry(
    id: 'extra-layout',
    title: '布局尺寸联动',
    group: '基础与布局',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@布局尺寸联动/布局尺寸联动.dart',
    description: extraLayoutDescription,
    builder: (_) => const ResizeLayoutLabDemo(),
    tags: ['CXB', 'resize', 'fitTop', 'fitHor'],
  ),
  LegacyDemoEntry(
    id: 'extra-photo',
    title: '相册与照片滤镜',
    group: '媒体与设备',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@相册与照片滤镜/相册与照片滤镜.dart',
    description: extraPhotoDescription,
    builder: (_) => const PhotoFiltersLabDemo(),
    tags: ['Photo', 'filter', 'camera', 'PNG'],
  ),
  LegacyDemoEntry(
    id: 'extra-sphere',
    title: '球形点选',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@炫技特效/Demo@球形点选/球形点选.dart',
    description: extraSphereDescription,
    builder: (_) => const SphereLabDemo(),
    tags: ['Sphere', '3D', 'hit test'],
  ),
  LegacyDemoEntry(
    id: 'extra-clock',
    title: '模拟时钟',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@模拟时钟/模拟时钟.dart',
    description: extraClockDescription,
    builder: (_) => const AnalogClockLabDemo(),
    tags: ['clock', 'rotation', 'reverse'],
  ),
  LegacyDemoEntry(
    id: 'extra-progress',
    title: '四向进度',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@四向进度/四向进度.dart',
    description: extraProgressDescription,
    builder: (_) => const DirectionalProgressLabDemo(),
    tags: ['progress', 'direction'],
  ),
  LegacyDemoEntry(
    id: 'extra-excel',
    title: '任意冻结列表格',
    group: '基础与布局',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@任意冻结列表格/任意冻结列表格.dart',
    description: extraExcelDescription,
    builder: (_) => const FrozenTableLabDemo(),
    tags: ['Excel', 'freeze', 'ellipsis', 'wrap'],
  ),
  LegacyDemoEntry(
    id: 'extra-lunar',
    title: '农历与节气',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@农历与节气/农历与节气.dart',
    description: extraLunarDescription,
    builder: (_) => const LunarCalendarLabDemo(),
    tags: ['Lunar', 'calendar', '节气'],
  ),
];
