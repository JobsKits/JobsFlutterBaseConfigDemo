import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：读取父组件给正文的宽度，按可用空间切换布局。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@LayoutBuilder/LayoutBuilder.dart'

const title = 'LayoutBuilder';
const description = '读取父组件给正文的宽度，按可用空间切换布局。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: BoxLayoutBuilderDemo(),
  ),
);

class BoxLayoutBuilderDemo extends StatelessWidget {
  const BoxLayoutBuilderDemo({super.key});

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: LayoutBuilder(
      // 布局时收到 BoxConstraints。maxWidth 是此位置能使用的最大宽度。
      builder: (context, constraints) => BuilderDemoControls(
        children: [
          Text('可用宽度：${constraints.maxWidth.round()}'),
          Flex(
            direction:
                constraints.maxWidth >= JobsDemoScale.of(context).width(400)
                ? Axis.horizontal
                : Axis.vertical,
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Chip(label: Text('甲')),
              Chip(label: Text('乙')),
            ],
          ),
        ],
      ),
    ),
  );
}
