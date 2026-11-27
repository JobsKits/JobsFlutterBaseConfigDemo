// 独立运行：flutter run -t "lib/demos/Demo@表格等宽列/表格等宽列.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demos/Demo@表格等宽列/JobsExcel.dart'
    as old;

const demoDescription =
    '查看等宽列的表格排版，并体验横纵滚动。';

void main() => runApp(
  JobsDemoApp(
    title: '表格等宽列',
    home: Builder(builder: buildLegacyDemo),
  ),
);

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(description: demoDescription, actionHost: true, title: const Text('表格等宽列')),
    body: SafeArea(
      child: old.JobsExcelBuildByMode1(
        horizontalTitles: const ['项目', 'OC', 'Swift', 'Flutter'],
        verticalTitles: const ['开屏', '列表', '主题', '搜索'],
        rowsData: const [
          ['✓', '✓', '✓'],
          ['✓', '✓', '✓'],
          ['✓', '✓', '✓'],
          ['✓', '✓', '✓'],
        ],
      ),
    ),
  ),
);
