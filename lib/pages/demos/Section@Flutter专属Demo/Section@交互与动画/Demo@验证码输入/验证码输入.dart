import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

// 作用：输入六位数字，观察验证码分格显示、输入完成后的校验和重置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@验证码输入/验证码输入.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: CodeInputDemo(),
  ),
);

const parallelCodeInputDescription = '输入六位数字，观察验证码分格显示、输入完成后的校验和重置。';

class CodeInputDemo extends StatefulWidget {
  const CodeInputDemo({super.key});
  @override
  State<CodeInputDemo> createState() => _CodeInputDemoState();
}

class _CodeInputDemoState extends State<CodeInputDemo> {
  // 控制器保存输入框文本和选区。把它交给 controller，离页时调用 dispose。
  final _input = TextEditingController();
  final _focus = FocusNode();
  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: parallelCodeInputDescription,
      title: Text(tr(context, '验证码输入')),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(24)),
      children: [
        Text(
          tr(context, '输入六位数字'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(24),
        ),
        TextField(
          controller: _input,
          focusNode: _focus,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: InputDecoration(
            labelText: tr(context, '验证码输入'),
            counterText: '${_input.text.length}/6',
          ),
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(24),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = JobsDemoScale.of(context);
            final cellSpace = constraints.maxWidth / 6;
            final width = (cellSpace - scale.width(6))
                .clamp(scale.width(12), scale.width(56))
                .clamp(0.0, cellSpace);
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                6,
                (i) => Semantics(
                  label: '${i + 1}',
                  child: Container(
                    width: width,
                    height: scale.height(60),
                    decoration: DemoDecorations.outline(
                      radius: scale.radius(10),
                      stroke: i == _input.text.length
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outline,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      i < _input.text.length ? _input.text[i] : '·',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(24),
        ),
        if (_input.text.length == 6)
          ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: Text(tr(context, '验证成功')),
          ),
        OutlinedButton(
          onPressed: () {
            setState(_input.clear);
            _focus.requestFocus();
          },
          child: Text(tr(context, '恢复默认')),
        ),
      ],
    ),
  );
}
