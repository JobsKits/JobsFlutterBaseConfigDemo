import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：切换自由、水平和垂直拖动，观察拖动轴向与控件位置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@拖动手势/DragDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '拖动手势',
);

const demoDescription = '切换自由、水平和垂直拖动，观察拖动轴向与控件位置。';

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    DragDemo(),
    title: 'Drag Gesture Demo',
  ),
);

class DragDemo extends StatelessWidget {
  const DragDemo({super.key});

  @override
  Widget build(BuildContext context) => const DragGestureDemo();
}

Widget buildLegacyDemo(BuildContext context) => const DragGestureDemo();

class DragGestureDemo extends StatefulWidget {
  const DragGestureDemo({super.key});
  @override
  State<DragGestureDemo> createState() => _DragGestureDemoState();
}

class _DragGestureDemoState extends State<DragGestureDemo> {
  int mode = 0;
  Offset position = Offset.zero;
  String log = '';
  void update(DragUpdateDetails details) => setState(() {
    position += details.delta;
    log = '${details.localPosition} → ${details.delta}';
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: const LegacyText('拖动手势'),
    ),
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.all(JobsDemoScale.of(context).radius(16)),
          child: Wrap(
            spacing: JobsDemoScale.of(context).width(8),
            children: [
              for (var i = 0; i < 3; i++)
                ChoiceChip(
                  label: LegacyText(['自由', '水平', '垂直'][i]),
                  selected: mode == i,
                  onSelected: (_) => setState(() {
                    mode = i;
                    position = Offset.zero;
                  }),
                ),
            ],
          ),
        ),
        LegacyText(log),
        Expanded(
          child: ClipRect(
            child: Center(
              child: Transform.translate(
                offset: position,
                // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
                child: GestureDetector(
                  onPanUpdate: mode == 0 ? update : null,
                  onHorizontalDragUpdate: mode == 1 ? update : null,
                  onVerticalDragUpdate: mode == 2 ? update : null,
                  child: Container(
                    width: JobsDemoScale.of(context).width(120),
                    height: JobsDemoScale.of(context).height(120),
                    color: Theme.of(context).colorScheme.primaryContainer,
                    alignment: Alignment.center,
                    child: const LegacyText('Drag Me'),
                  ),
                ),
              ),
            ),
          ),
        ),
        TextButton(
          onPressed: () => setState(() {
            position = Offset.zero;
            log = '';
          }),
          child: LegacyText(tr(context, '重置')),
        ),
      ],
    ),
  );
}
