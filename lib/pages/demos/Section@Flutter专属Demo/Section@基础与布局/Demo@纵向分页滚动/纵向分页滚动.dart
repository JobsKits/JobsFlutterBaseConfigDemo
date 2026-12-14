import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@横向分页滚动/PageViewDemo.dart'
    as old;

// 作用：纵向滑动页面，观察 PageView 从一页吸附到下一页的过程。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@纵向分页滚动/纵向分页滚动.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  JobsDemoApp(
    title: '纵向分页滚动',
    home: Builder(
      builder: buildLegacyDemo,
    ),
  ),
);

const demoDescription = '纵向滑动页面，观察 PageView 从一页吸附到下一页的过程。';

// 兼容入口保留原 Demo 实现；编辑原文件后可直接运行本文件预览。

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const Text('纵向分页滚动'),
    ),
    body: SafeArea(
      child: const old.PageViewDemo(),
    ),
  ),
);
