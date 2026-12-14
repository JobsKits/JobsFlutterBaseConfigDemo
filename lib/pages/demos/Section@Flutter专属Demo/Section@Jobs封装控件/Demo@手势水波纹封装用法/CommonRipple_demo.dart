import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@系统能力与硬件通信/Demo@系统剪贴板与邀请码/CommonRipple.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 CommonRipple 为任意子控件添加水波纹与手势。单击、双击、长按和拖动分别更新本地反馈。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@手势水波纹封装用法/CommonRipple_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CommonRipple',
    home: CommonRippleTeachingDemo(),
  ),
);

const demoDescription = '演示 CommonRipple 为任意子控件添加水波纹与手势。单击、双击、长按和拖动分别更新本地反馈。';

class CommonRippleTeachingDemo extends StatefulWidget {
  const CommonRippleTeachingDemo({super.key});

  @override
  State<CommonRippleTeachingDemo> createState() =>
      _CommonRippleTeachingDemoState();
}

class _CommonRippleTeachingDemoState extends State<CommonRippleTeachingDemo> {
  String _action = 'Touch here';

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CommonRipple'),
        description: demoDescription,
      ),
      body: Center(
        child: Material(
          borderRadius: BorderRadius.circular(scale.radius(16)),
          color: colors.primaryContainer,
          child: CommonRipple(
            key: const ValueKey('ripple-pad'), // 标识手势区域实例。
            onTap: () => setState(() => _action = 'Tap'), // 单击回调。
            onDoubleTap: () => setState(() => _action = 'Double tap'), // 双击回调。
            onLongPress: () => setState(() => _action = 'Hold'), // 长按回调。
            onPanUpdate: (event) => setState(() => _action = 'Drag'), // 拖动更新回调。
            behavior: HitTestBehavior.opaque, // 完整矩形区域参与命中测试。
            borderRadius: BorderRadius.circular(scale.radius(16)), // 水波纹的裁切圆角。
            ripple: true, // 启用 InkWell 的点击反馈。
            splashColor: colors.primary.withValues(
              alpha: .22,
            ), // 水波纹的颜色。
            highlightColor: colors.primary.withValues(
              alpha: .12,
            ), // 按住期间的高亮颜色。
            child: SizedBox(
              width: scale.width(220),
              height: scale.height(130),
              child: Center(
                child: Text(
                  _action,
                  style: AppTextStyles.text(
                    fontSize: scale.font(18),
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ), // 接受任意布局作为手势内容。
          ),
        ),
      ),
    );
  }
}
