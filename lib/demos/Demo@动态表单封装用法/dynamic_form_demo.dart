// 独立运行：flutter run -t "lib/demos/Demo@动态表单封装用法/dynamic_form_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../Demo@元数据与动态表单/DynamicForm.dart';

const demoDescription =
    'DynamicForm 把本地 JSON 对象的键转换成输入框。填写任意字段后提交，可在底部看到回调收到的值。';

void main() => runApp(
  const JobsDemoApp(title: 'DynamicForm', home: DynamicFormTeachingDemo()),
);

class DynamicFormTeachingDemo extends StatelessWidget {
  const DynamicFormTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return JobsDemoDescription(
      text: demoDescription,
      child: DynamicForm(
        key: const ValueKey('profile-form'), // 同时存在多张表单时用来区分实例。
        jsonString: '{"name":"","email":"","age":""}', // 本地 JSON；每个键生成一项。
        onSubmit: (values) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                values.entries
                    .map((entry) => '${entry.key}: ${entry.value}')
                    .join('\n'),
                style: TextStyle(fontSize: scale.font(14)),
              ),
            ),
          );
        }, // 提交回调收到字段名与输入值；未传则输出到调试日志。
      ),
    );
  }
}
