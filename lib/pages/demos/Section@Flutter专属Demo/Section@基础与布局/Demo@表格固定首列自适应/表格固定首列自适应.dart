import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@表格等宽列/JobsExcel.dart'
    as old;

// 作用：横向滚动表格，观察固定首列与随内容计算的其余列宽。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@表格固定首列自适应/表格固定首列自适应.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  JobsDemoApp(
    title: '表格固定首列自适应',
    home: Builder(
      builder: buildLegacyDemo,
    ),
  ),
);

const demoDescription = '横向滚动表格，观察固定首列与随内容计算的其余列宽。';

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const Text('表格固定首列自适应'),
    ),
    body: SafeArea(
      child: old.JobsExcelBuildByMode2(
        horizontalTitles: const ['功能', '说明', '状态'],
        verticalTitles: const ['侧滑菜单', '搜索', '独立Demo'],
        rowsData: const [
          ['半开与全开，可拖动关闭', '✓'],
          ['标题与关键词实时匹配', '✓'],
          ['在编辑器选择本文件后运行', '✓'],
        ],
        firstColumnFixedWidth: JobsDemoScale.of(context).width(100),
      ),
    ),
  ),
);
