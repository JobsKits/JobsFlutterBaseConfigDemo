import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@HTML富文本表格/BonusTablePage.dart';
import 'package:flutter/widgets.dart';

// 作用：把奖励表格内容组织为带格式的 HTML 并在页面中展示。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@HTML富文本表格/BonusHtmlTableView.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'HTML富文本表格',
);

const demoDescription = '查看 HTML 富文本渲染成表格后，文字、行和单元格的排版。';

void legacyOriginalMain() => legacyCaptureApp(
  JobsMaterialRunner(
    const BonusTablePage(),
    title: '富文本表格渲染',
  ),
);

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'BonusHtmlTableView',
);
