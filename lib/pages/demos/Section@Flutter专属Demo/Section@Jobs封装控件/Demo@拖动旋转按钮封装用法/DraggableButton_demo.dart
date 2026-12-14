import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@拖动磁吸旋转按钮/HoverBtn.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 DraggableButton 点击切换旋转、拖动松手回位，以及长按打开本地选项。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@拖动旋转按钮封装用法/DraggableButton_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'DraggableButton',
    home: DraggableButtonTeachingDemo(),
  ),
);

const demoDescription = '演示 DraggableButton 点击切换旋转、拖动松手回位，以及长按打开本地选项。';

class DraggableButtonTeachingDemo extends StatelessWidget {
  const DraggableButtonTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('DraggableButton'),
        description: demoDescription,
      ),
      body: Padding(
        padding: EdgeInsets.all(scale.width(16)),
        child: const DraggableButton(
          key: ValueKey('drag-and-spin'), // 标识拖动按钮实例。位置、旋转和选项由控件内部管理。
        ),
      ),
    );
  }
}
