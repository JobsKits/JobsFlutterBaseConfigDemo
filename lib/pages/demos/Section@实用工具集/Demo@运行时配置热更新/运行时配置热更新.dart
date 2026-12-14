import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_lab_runtime/jobs_lab_runtime.dart';
import '../../../demo_hub/lab_support.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：编辑 JSON 补丁并应用到预览卡片，观察运行时配置如何改变界面，并可恢复默认值。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用工具集/Demo@运行时配置热更新/运行时配置热更新.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: parityPatchDescription,
    home: RuntimePatchDemo(),
    title: '运行时配置热更新',
  ),
);

const parityPatchDescription = '编辑 JSON 补丁并应用到预览卡片，观察运行时配置如何改变界面，并可恢复默认值。';

class RuntimePatchDemo extends StatefulWidget {
  const RuntimePatchDemo({super.key});
  @override
  State<RuntimePatchDemo> createState() => _State();
}

class _State extends State<RuntimePatchDemo> {
  final registry = JobsLabPatchRegistry()
    ..register(
      'card',
      {
        'title': 'Jobs',
        'size': 24.0,
        'color': 0xff176653,
      },
    );
  final input = TextEditingController(
    text:
        '{'
        '"title":"Flutter",'
        '"size":36.0,'
        '"color":4281554282'
        '}',
  );
  String error = '';
  @override
  void dispose() {
    registry.rollback('card');
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final values = registry.resolve('card');
    return LabFrame(
      title: '运行时配置热更新',
      children: [
        Container(
          padding: EdgeInsets.all(demoScale.radius(30)),
          color: Color(values['color'] as int),
          child: Text(
            values['title'] as String,
            style: AppTextStyles.text(
              fontSize: demoScale.font(values['size'] as num),
              color: Colors.white,
            ),
          ),
        ),
        TextField(
          controller: input,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'JSON patch / card',
          ),
        ),
        Wrap(
          spacing: demoScale.width(8),
          children: [
            labAction(
              context,
              '应用',
              () {
                try {
                  registry.apply(
                    'card',
                    Map<String, dynamic>.from(jsonDecode(input.text) as Map),
                  );
                  setState(() => error = '');
                } catch (e) {
                  setState(() => error = e.toString());
                }
              },
            ),
            labAction(
              context,
              '恢复默认',
              () => setState(() => registry.rollback('card')),
            ),
          ],
        ),
        if (error.isNotEmpty) labOutput(context, error),
      ],
    );
  }
}
