import '../demos/Demo@动态表单封装用法/dynamic_form_demo.dart' as form;
import '../demos/Demo@画布轮盘封装用法/lucky_wheel_demo.dart' as wheel;
import '../demos/Demo@复制气泡封装用法/copy_to_clipboard_demo.dart' as copy;
import 'legacy_catalog.dart';

final List<LegacyDemoEntry> legacyWidgetTeachingDemos = [
  LegacyDemoEntry(
    id: 'wrapped-widget-dynamicform',
    title: 'DynamicForm',
    group: 'Jobs 封装控件',
    sourcePath: 'lib/demos/Demo@动态表单封装用法/dynamic_form_demo.dart',
    description: form.demoDescription,
    tags: const ['动态表单', 'JSON'],
    builder: (_) => const form.DynamicFormTeachingDemo(),
  ),
  LegacyDemoEntry(
    id: 'wrapped-widget-luckywheel',
    title: 'LuckyWheelWidget',
    group: 'Jobs 封装控件',
    sourcePath: 'lib/demos/Demo@画布轮盘封装用法/lucky_wheel_demo.dart',
    description: wheel.demoDescription,
    tags: const ['画布轮盘', '抽奖'],
    builder: (_) => const wheel.LuckyWheelTeachingDemo(),
  ),
  LegacyDemoEntry(
    id: 'wrapped-widget-clipboard',
    title: 'CopyToClipboardWidget',
    group: 'Jobs 封装控件',
    sourcePath: 'lib/demos/Demo@复制气泡封装用法/copy_to_clipboard_demo.dart',
    description: copy.demoDescription,
    tags: const ['剪贴板', '复制气泡'],
    builder: (_) => const copy.CopyToClipboardTeachingDemo(),
  ),
];
