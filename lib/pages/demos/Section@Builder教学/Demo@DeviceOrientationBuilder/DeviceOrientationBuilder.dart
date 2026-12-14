import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：查看当前视图的横竖方向。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@DeviceOrientationBuilder/DeviceOrientationBuilder.dart'

const title = 'DeviceOrientationBuilder';
const description = '查看当前视图的横竖方向。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: ViewOrientationBuilderDemo(),
  ),
);

class ViewOrientationBuilderDemo extends StatelessWidget {
  const ViewOrientationBuilderDemo({super.key});

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: DeviceOrientationBuilder(
      // 这个回调读取 MediaQuery 中的视图方向。旋转设备或改变窗口会更新它。
      builder: (context, orientation) => BuilderDemoControls(
        children: [
          Text(orientation == Orientation.landscape ? '视图：横向' : '视图：纵向'),
        ],
      ),
    ),
  );
}
