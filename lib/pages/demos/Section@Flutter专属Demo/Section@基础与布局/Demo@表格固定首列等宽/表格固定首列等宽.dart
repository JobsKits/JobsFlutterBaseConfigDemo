import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@表格等宽列/JobsExcel.dart'
    as old;

// 作用：横向滚动比较固定的首列与等宽的其余列。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@表格固定首列等宽/表格固定首列等宽.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  JobsDemoApp(
    title: '表格固定首列等宽',
    home: Builder(
      builder: buildLegacyDemo,
    ),
  ),
);

const demoDescription = '横向滚动比较固定的首列与等宽的其余列。';

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const Text('表格固定首列等宽'),
    ),
    body: SafeArea(
      child: old.JobsExcelBuildByMode3(
        horizontalTitles: const ['平台', '列表', '搜索', '主题'],
        verticalTitles: const ['OC', 'Swift', 'Flutter'],
        rowsData: const [
          ['✓', '✓', '✓'],
          ['✓', '✓', '✓'],
          ['✓', '✓', '✓'],
        ],
        firstColumnFixedWidth: JobsDemoScale.of(context).width(80),
      ),
    ),
  ),
);
