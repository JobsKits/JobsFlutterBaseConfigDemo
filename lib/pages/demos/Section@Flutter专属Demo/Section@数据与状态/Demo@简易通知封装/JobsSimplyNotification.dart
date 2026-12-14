import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@简易通知封装/JobsSimplyNotificationDemoPageA.dart';
import 'package:jobs_runners/jobs_runners.dart';

// 作用：通过简易通知封装调度示例本地消息并查看结果。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@简易通知封装/JobsSimplyNotification.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '简易通知封装',
);

const demoDescription = '通过简易通知封装调度示例本地消息并查看结果。';

void legacyOriginalMain() => legacyCaptureApp(
  JobsGetRunner(
    JobsSimplyNotificationDemoPageA(),
    title: 'Page A - GetX全局通知',
  ),
);

class JobsSimplyNotification {
  static final RxMap<String, dynamic> _events = <String, dynamic>{}.obs;

  static void post(String name, dynamic data) {
    _events[name] = data;
  }

  static Obx listen(String name, Widget Function(dynamic data) builder) {
    // Obx 追踪构建时读到的 Rx 值。修改这些值只会重建这个观察区域。
    return Obx(() => builder(_events[name]));
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'JobsSimplyNotification',
);
