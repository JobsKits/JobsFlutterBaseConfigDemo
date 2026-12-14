import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@HTML富文本表格/BonusTablePage.dart'
    as old;

// 作用：用本地 JSON 数据生成表格与富文本内容，查看字段到单元格的映射。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@数据驱动富文本表格/数据驱动富文本表格.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  JobsDemoApp(
    title: '数据驱动富文本表格',
    home: Builder(
      builder: buildLegacyDemo,
    ),
  ),
);

const demoDescription = '用本地 JSON 数据生成表格与富文本内容，查看字段到单元格的映射。';

// 兼容入口保留原 Demo 实现；编辑原文件后可直接运行本文件预览。

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const Text('数据驱动富文本表格'),
    ),
    body: SafeArea(
      child: const old.BonusTablePage(),
    ),
  ),
);
