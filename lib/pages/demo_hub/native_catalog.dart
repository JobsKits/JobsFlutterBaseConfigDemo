import '../demos/Section@实用UI@Sys/Demo@手写签名板/handwriting_demo.dart';
import '../demos/Section@实用工具集/Demo@日历选择/calendar_demo.dart';
import '../demos/Section@实用工具集/Demo@图形验证码/graphic_captcha_demo.dart';
import 'legacy_catalog.dart';
import '../demos/Section@其他/Demo@雪花编号/snowflake_demo.dart';
import '../demos/Section@JobsSwiftTimer系列衍生产品/Demo@节流防抖/throttle_debounce_demo.dart';
import '../demos/Section@JobsSwiftTimer系列衍生产品/Demo@任务依赖编排/task_dependency_demo.dart';
import '../demos/Section@微应用与容器技术学习/Demo@多会话隔离/session_isolation_demo.dart';

// 作用：登记Flutter SDK 原生控件的目录条目、源码入口和导航目标。

final nativeDemos = <LegacyDemoEntry>[
  LegacyDemoEntry(
    id: 'snowflake',
    title: '雪花ID',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@其他/Demo@雪花编号/snowflake_demo.dart',
    description: snowflakeDescription,
    tags: const ['Snowflake', 'BigInt', '分布式编号'],
    builder: (_) => const SnowflakeDemo(),
  ),
  LegacyDemoEntry(
    id: 'throttle-debounce',
    title: '节流防抖',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@节流防抖/throttle_debounce_demo.dart',
    description: throttleDebounceDescription,
    tags: const ['Throttle', 'Debounce', 'Timer'],
    builder: (_) => const ThrottleDebounceDemo(),
  ),
  LegacyDemoEntry(
    id: 'task-dependencies',
    title: '任务依赖',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@任务依赖编排/task_dependency_demo.dart',
    description: taskDependenciesDescription,
    tags: const ['TaskCenter', 'Future', '取消重试'],
    builder: (_) => const TaskDependencyDemo(),
  ),
  LegacyDemoEntry(
    id: 'session-isolation',
    title: sessionIsolationTitle,
    group: '网络与存储',
    sourcePath: 'lib/pages/demos/Section@微应用与容器技术学习/Demo@多会话隔离/session_isolation_demo.dart',
    description: sessionIsolationDescription,
    tags: const ['Session', '多会话隔离', 'WebView', 'SharedPreferences'],
    builder: (_) => const SessionIsolationDemo(),
  ),
  LegacyDemoEntry(
    id: 'handwriting',
    title: '手写签名板',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用UI@Sys/Demo@手写签名板/handwriting_demo.dart',
    description: handwritingDescription,
    tags: const ['JobsHandwriting', '签名', 'Canvas'],
    builder: (_) => const HandwritingDemo(),
  ),
  LegacyDemoEntry(
    id: 'calendar',
    title: '日历选择',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@日历选择/calendar_demo.dart',
    description: calendarDescription,
    tags: const ['Calendar', '日期', '月份'],
    builder: (_) => const CalendarDemo(),
  ),
  LegacyDemoEntry(
    id: 'graphic-captcha',
    title: '图形验证码',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@图形验证码/graphic_captcha_demo.dart',
    description: graphicCaptchaDescription,
    tags: const ['Captcha', 'Canvas', '校验'],
    builder: (_) => const GraphicCaptchaDemo(),
  ),
];
