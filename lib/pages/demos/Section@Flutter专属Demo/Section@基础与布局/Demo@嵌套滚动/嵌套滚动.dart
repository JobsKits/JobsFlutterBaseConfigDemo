import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@嵌套滚动与分页/NestedScrollView.dart'
    as old;

// 作用：滚动内层列表，查看外部页头与内容区之间的滚动协调。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@嵌套滚动/嵌套滚动.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  JobsDemoApp(
    title: '嵌套滚动',
    home: Builder(
      builder: buildLegacyDemo,
    ),
  ),
);

const demoDescription = '滚动内层列表，查看外部页头与内容区之间的滚动协调。';

// 兼容入口保留原 Demo 实现；编辑原文件后可直接运行本文件预览。

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const Text('嵌套滚动'),
    ),
    body: const old.SimpleNestedScrollDemo(),
  ),
);
