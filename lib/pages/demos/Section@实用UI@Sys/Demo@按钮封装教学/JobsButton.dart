import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart';

// 作用：操作项目按钮封装，观察按钮外观、内容布局和回调配置。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用UI@Sys/Demo@按钮封装教学/JobsButton.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '按钮封装教学',
);

const demoDescription = '操作项目按钮封装，观察按钮外观、内容布局和回调配置。';

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  JobsMaterialRunner(
    JobsButton(
      onPressed: () {
        legacyDebugPrint('s');
      },
      isButtonEnabled: true.obs,
    ),
    title: 'JobsButton',
  ),
);

class JobsButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final RxBool isButtonEnabled;
  const JobsButton({
    super.key,
    required this.onPressed,
    required this.isButtonEnabled,
  });
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return ElevatedButton(
        onPressed: isButtonEnabled.value ? onPressed : null,
        child: const LegacyText('Submit'),
      );
    });
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'JobsButton',
);
