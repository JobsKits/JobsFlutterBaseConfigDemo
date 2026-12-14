import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/extra_support.dart';

// 作用：切换进度条的四个增长方向，并查看进度变化如何映射到填充区域。
// 独立运行：flutter run -t "lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@四向进度/四向进度.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: extraProgressDescription,
    home: DirectionalProgressLabDemo(),
  ),
);

const extraProgressDescription = '切换进度条的四个增长方向，并查看进度变化如何映射到填充区域。';

class DirectionalProgressLabDemo extends StatefulWidget {
  const DirectionalProgressLabDemo({super.key});
  @override
  State<DirectionalProgressLabDemo> createState() => _State();
}

class _State extends State<DirectionalProgressLabDemo> {
  double value = .4;
  int direction = 0;
  @override
  Widget build(BuildContext context) => ExtraFrame(
    title: '四向进度',
    children: [
      Wrap(
        spacing: JobsDemoScale.of(context).width(8),
        children: [
          for (var i = 0; i < 4; i++)
            ChoiceChip(
              label: Text(['→', '←', '↓', '↑'][i]),
              selected: direction == i,
              onSelected: (_) => setState(() => direction = i),
            ),
        ],
      ),
      Center(
        child: RotatedBox(
          quarterTurns: direction == 0
              ? 0
              : direction == 1
              ? 2
              : direction == 2
              ? 1
              : 3,
          child: SizedBox(
            width: JobsDemoScale.of(context).width(260),
            height: JobsDemoScale.of(context).height(32),
            child: LinearProgressIndicator(
              value: value,
              borderRadius: BorderRadius.circular(
                JobsDemoScale.of(context).radius(16),
              ),
            ),
          ),
        ),
      ),
      Text(
        '${(value * 100).round()}%',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineLarge,
      ),
      Slider(
        value: value,
        onChanged: (v) => setState(() => value = v),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () => setState(() => value = (value - .1).clamp(0, 1)),
            icon: const Icon(Icons.remove),
          ),
          IconButton(
            onPressed: () => setState(() => value = (value + .1).clamp(0, 1)),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    ],
  );
}
