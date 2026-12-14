import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsSideMenu 的控制器打开和关闭、屏幕边缘手势，以及菜单随正文平移的布局。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@侧边菜单封装用法/JobsSideMenu_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsSideMenu',
    home: JobsSideMenuTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsSideMenu 的控制器打开和关闭、屏幕边缘手势，以及菜单随正文平移的布局。';

class JobsSideMenuTeachingDemo extends StatefulWidget {
  const JobsSideMenuTeachingDemo({super.key});

  @override
  State<JobsSideMenuTeachingDemo> createState() =>
      _JobsSideMenuTeachingDemoState();
}

class _JobsSideMenuTeachingDemoState extends State<JobsSideMenuTeachingDemo> {
  final _controller = JobsSideMenuController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsSideMenu'),
        description: demoDescription,
      ),
      body: JobsSideMenu(
        key: const ValueKey('local-side-menu'), // 标识菜单实例。
        controller: _controller, // 调用方持有控制器，控制打开及关闭。
        menu: Material(
          color: colors.surfaceContainer,
          child: Center(
            child: OutlinedButton(
              onPressed: _controller.close,
              child: Text(
                'Close',
                style: AppTextStyles.sized(
                  fontSize: scale.font(14),
                ),
              ),
            ),
          ),
        ), // 滑出后展示的菜单内容。
        fullWidth: false, // true 时菜单全宽，否则使用比例宽度。
        widthFactor: .72, // 半屏样式所占可用宽度的比例。
        enabled: true, // 是否允许用户从边缘拖出菜单。
        presentation: JobsSideMenuPresentation.push, // 菜单与正文同时平移，也可改为覆盖。
        child: Center(
          child: FilledButton(
            onPressed: _controller.open,
            child: Text(
              'Open menu',
              style: AppTextStyles.sized(
                fontSize: scale.font(14),
              ),
            ),
          ),
        ), // 菜单外的正文。
      ),
    );
  }
}
