import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@实用UI@Sys/Demo@按钮封装教学/JobsButton.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsButton 订阅 GetX 的布尔值，使用本地计数观察启用、禁用和点击回调。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@响应式按钮封装用法/JobsButton_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsButton',
    home: JobsButtonTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsButton 订阅 GetX 的布尔值，使用本地计数观察启用、禁用和点击回调。';

class JobsButtonTeachingDemo extends StatefulWidget {
  const JobsButtonTeachingDemo({super.key});

  @override
  State<JobsButtonTeachingDemo> createState() => _JobsButtonTeachingDemoState();
}

class _JobsButtonTeachingDemoState extends State<JobsButtonTeachingDemo> {
  final _enabled = true.obs;
  int _submissions = 0;

  @override
  void dispose() {
    _enabled.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsButton'),
        description: demoDescription,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: _enabled.value,
              onChanged: (value) => setState(() => _enabled.value = value),
            ),
            JobsButton(
              key: const ValueKey('submit'), // 标识按钮的 Widget 实例。
              onPressed: () => setState(() => _submissions++), // 有效点击回调，空值表示禁用。
              isButtonEnabled: _enabled, // GetX 响应式启用开关。
            ),
            SizedBox(
              height: scale.height(12),
            ),
            Text(
              '$_submissions',
              style: AppTextStyles.sized(
                fontSize: scale.font(18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
