// 独立运行：flutter run -t "lib/demos/Demo@HTTP网络教学启动/http_demo_main.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:jobs_runners/jobs_runners.dart';

import 'package:jobs_flutter_base_config/demos/Demo@HTTP网络教学启动/http_demo_page.dart';
import 'package:flutter/widgets.dart';

const demoDescription =
    '从 HTTP 请求教学目录查看各请求方法、参数和响应。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: 'HTTP网络教学启动');

void legacyOriginalMain() {
  legacyCaptureApp(
    JobsMaterialRunner(const HttpDemoPage(), title: 'HTTP Methods Demo'),
  );
}

Widget buildLegacyDemo(BuildContext context) =>
    LegacyLaunchPage(description: demoDescription, action: legacyOriginalMain, title: 'http_demo_main');
