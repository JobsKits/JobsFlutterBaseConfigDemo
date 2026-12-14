import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/dio_demo_page.dart';
import 'package:flutter/widgets.dart';

// 作用：从 Dio 请求教学目录分别操作读取、提交、上传和下载等请求。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/dio_demo_main.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'Dio网络教学启动',
);

const demoDescription = '从 Dio 请求教学目录分别操作读取、提交、上传和下载等请求。';

void legacyOriginalMain() => legacyCaptureApp(
  JobsMaterialRunner(
    const DioDemoPage(),
    title: 'HTTP Methods Demo',
  ),
);

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'dio_demo_main',
);
