import '../demos/Demo@布局尺寸联动/布局尺寸联动.dart';
import '../demos/Demo@相册与照片滤镜/相册与照片滤镜.dart';
import 'legacy_catalog.dart';
import '../demos/Demo@球形点选/球形点选.dart';
import '../demos/Demo@模拟时钟/模拟时钟.dart';
import '../demos/Demo@四向进度/四向进度.dart';
import '../demos/Demo@任意冻结列表格/任意冻结列表格.dart';
import '../demos/Demo@农历与节气/农历与节气.dart';

final extraDemos = <LegacyDemoEntry>[
  LegacyDemoEntry(
    id: 'extra-layout',
    title: '布局尺寸联动',
    group: '基础与布局',
    sourcePath: 'lib/demos/Demo@布局尺寸联动/布局尺寸联动.dart',
    description: extraLayoutDescription,
    builder: (_) => const ResizeLayoutLabDemo(),
    tags: ['CXB', 'resize', 'fitTop', 'fitHor'],
  ),
  LegacyDemoEntry(
    id: 'extra-photo',
    title: '相册与照片滤镜',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@相册与照片滤镜/相册与照片滤镜.dart',
    description: extraPhotoDescription,
    builder: (_) => const PhotoFiltersLabDemo(),
    tags: ['Photo', 'filter', 'camera', 'PNG'],
  ),
  LegacyDemoEntry(
    id: 'extra-sphere',
    title: '球形点选',
    group: '交互与动画',
    sourcePath: 'lib/demos/Demo@球形点选/球形点选.dart',
    description: extraSphereDescription,
    builder: (_) => const SphereLabDemo(),
    tags: ['Sphere', '3D', 'hit test'],
  ),
  LegacyDemoEntry(
    id: 'extra-clock',
    title: '模拟时钟',
    group: '交互与动画',
    sourcePath: 'lib/demos/Demo@模拟时钟/模拟时钟.dart',
    description: extraClockDescription,
    builder: (_) => const AnalogClockLabDemo(),
    tags: ['clock', 'rotation', 'reverse'],
  ),
  LegacyDemoEntry(
    id: 'extra-progress',
    title: '四向进度',
    group: '交互与动画',
    sourcePath: 'lib/demos/Demo@四向进度/四向进度.dart',
    description: extraProgressDescription,
    builder: (_) => const DirectionalProgressLabDemo(),
    tags: ['progress', 'direction'],
  ),
  LegacyDemoEntry(
    id: 'extra-excel',
    title: '任意冻结列表格',
    group: '基础与布局',
    sourcePath: 'lib/demos/Demo@任意冻结列表格/任意冻结列表格.dart',
    description: extraExcelDescription,
    builder: (_) => const FrozenTableLabDemo(),
    tags: ['Excel', 'freeze', 'ellipsis', 'wrap'],
  ),
  LegacyDemoEntry(
    id: 'extra-lunar',
    title: '农历与节气',
    group: '数据与状态',
    sourcePath: 'lib/demos/Demo@农历与节气/农历与节气.dart',
    description: extraLunarDescription,
    builder: (_) => const LunarCalendarLabDemo(),
    tags: ['Lunar', 'calendar', '节气'],
  ),
];
