import 'package:get/get.dart' show ValueBuilder;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：用 ValueBuilder 保存局部布尔值并更新开关。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@ValueBuilder/ValueBuilder.dart'

const title = 'ValueBuilder';
const description = '用 ValueBuilder 保存局部布尔值并更新开关。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: LocalValueBuilderDemo(),
  ),
);

class LocalValueBuilderDemo extends StatelessWidget {
  const LocalValueBuilderDemo({super.key});

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: ValueBuilder<bool?>(
      initialValue: false,
      // value 是局部状态，updateValue 是写入回调。
      // GetX 4.x 的 ValueBuilder 内部按可空值传递，用 false 作默认值。
      builder: (value, updateValue) {
        final enabled = value ?? false;
        return BuilderDemoControls(
          children: [
            Text(enabled ? '已开启' : '已关闭'),
            Switch(value: enabled, onChanged: updateValue),
          ],
        );
      },
    ),
  );
}
