// 独立运行：flutter run -t "lib/demos/Demo@输入框封装用法/JobsTextField_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demos/Demo@输入框封装教学/JobsTextField.dart';
import 'package:material_ui/material_ui.dart';

const demoDescription = '演示 JobsTextField 如何接收外部控制器、配置空白提示，并在页面退出时释放控制器。';

void main() => runApp(
  const JobsDemoApp(title: 'JobsTextField', home: JobsTextFieldTeachingDemo()),
);

class JobsTextFieldTeachingDemo extends StatefulWidget {
  const JobsTextFieldTeachingDemo({super.key});

  @override
  State<JobsTextFieldTeachingDemo> createState() =>
      _JobsTextFieldTeachingDemoState();
}

class _JobsTextFieldTeachingDemoState extends State<JobsTextFieldTeachingDemo> {
  final _controller = TextEditingController(text: 'Flutter');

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
          constraints: BoxConstraints(maxWidth: scale.width(320)),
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
                SizedBox(height: scale.height(12)),
                OutlinedButton(
                  onPressed: _controller.clear,
                  child: Text(
                    'Clear',
                    style: TextStyle(fontSize: scale.font(14)),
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
