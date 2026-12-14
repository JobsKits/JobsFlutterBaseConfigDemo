import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';

// 作用：比较封装输入框的提示、输入行为和回调配置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@输入框封装教学/JobsTextField.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '输入框封装教学',
);

const demoDescription = '比较封装输入框的提示、输入行为和回调配置。';

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  JobsMaterialRunner(
    JobsTextField(
      // 控制器保存输入框文本和选区。把它交给 controller，离页时调用 dispose。
      controller: TextEditingController(),
      hintText: 'Enter first value',
    ),
    title: 'XXX',
  ),
);

class JobsTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;

  const JobsTextField({
    super.key,
    required this.controller,
    required this.hintText,
  });
  @override
  Widget build(BuildContext context) {
    // 输入框的 controller 负责读写文本，onChanged 接收用户输入变化，decoration 控制外观。
    return TextField(
      controller: controller,
      decoration: legacyInputDecoration(
        context,
        InputDecoration(
          hintText: hintText,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'JobsTextField',
);
