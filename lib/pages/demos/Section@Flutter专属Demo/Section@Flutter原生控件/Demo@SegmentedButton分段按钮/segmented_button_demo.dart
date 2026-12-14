import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：在本地 A、B、C 三项之间选择，可同时选多项，也可清空。控件把整个选中值集合通过回调传回。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@SegmentedButton分段按钮/segmented_button_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'SegmentedButton',
    home: SegmentedButtonTeachingDemo(),
  ),
);

const segmentedButtonDescription =
    '在本地 A、B、C 三项之间选择，可同时选多项，也可清空。控件把整个选中值集合通过回调传回。';

class SegmentedButtonTeachingDemo extends StatefulWidget {
  const SegmentedButtonTeachingDemo({super.key});

  @override
  State<SegmentedButtonTeachingDemo> createState() =>
      _SegmentedButtonTeachingDemoState();
}

class _SegmentedButtonTeachingDemoState
    extends State<SegmentedButtonTeachingDemo> {
  Set<String> selected = {'A'};

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('SegmentedButton'),
        description: segmentedButtonDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SegmentedButton<String>(
            key: const ValueKey('segmented-button-example'), // 组件身份。
            segments: const [
              // 可选择的分段及其独立值。
              ButtonSegment(
                value: 'A',
                label: Text('A'),
              ),
              ButtonSegment(
                value: 'B',
                label: Text('B'),
              ),
              ButtonSegment(
                value: 'C',
                label: Text('C'),
              ),
            ],
            selected: selected, // 当前已选中的值集合。
            onSelectionChanged: (value) =>
                setState(() => selected = value), // 写回整组新选择。
            multiSelectionEnabled: true, // 允许同时选择多个分段。
            emptySelectionAllowed: true, // 允许取消所有选择。
            expandedInsets: null, // 非空时让分段占据更多可用空间并附加内边距。
            style: ButtonStyle(
              // 分段按钮共同使用的尺寸、文字和描边样式。
              minimumSize: WidgetStatePropertyAll(
                Size(
                  scale.width(64),
                  scale.height(48),
                ),
              ),
              textStyle: WidgetStatePropertyAll(
                AppTextStyles.sized(
                  fontSize: scale.font(16),
                ),
              ),
              side: WidgetStatePropertyAll(
                BorderSide(
                  color: colors.outline,
                ),
              ),
            ),
            showSelectedIcon: true, // 在选中分段中显示选中图标。
            selectedIcon: Icon(
              Icons.check,
              size: scale.radius(16),
            ), // 自定义的选中图标。
            direction: Axis.horizontal, // 水平排列各个分段。
          ),
        ),
      ),
    );
  }
}
