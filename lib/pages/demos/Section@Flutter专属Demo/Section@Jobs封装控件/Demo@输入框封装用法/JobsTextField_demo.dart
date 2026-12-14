import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@输入框封装教学/JobsTextField.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsTextField 如何接收外部控制器、配置空白提示，并在页面退出时释放控制器。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@输入框封装用法/JobsTextField_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsTextField',
    home: JobsTextFieldTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsTextField 如何接收外部控制器、配置空白提示，并在页面退出时释放控制器。';

class JobsTextFieldTeachingDemo extends StatefulWidget {
  const JobsTextFieldTeachingDemo({super.key});

  @override
  State<JobsTextFieldTeachingDemo> createState() =>
      _JobsTextFieldTeachingDemoState();
}

class _JobsTextFieldTeachingDemoState extends State<JobsTextFieldTeachingDemo> {
  // 控制器保存输入框文本和选区。把它交给 controller，离页时调用 dispose。
  final _controller = TextEditingController(
    text: 'Flutter',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsTextField'),
        description: demoDescription,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: scale.width(320),
          ),
          child: Padding(
            padding: EdgeInsets.all(scale.width(16)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                JobsTextField(
                  key: const ValueKey('name'), // 标识输入框实例。
                  controller: _controller, // 读写文本和光标，生命周期由调用方管理。
                  hintText: 'Name', // 无输入时显示的提示。
                ),
                SizedBox(
                  height: scale.height(12),
                ),
                OutlinedButton(
                  onPressed: _controller.clear,
                  child: Text(
                    'Clear',
                    style: AppTextStyles.sized(
                      fontSize: scale.font(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
