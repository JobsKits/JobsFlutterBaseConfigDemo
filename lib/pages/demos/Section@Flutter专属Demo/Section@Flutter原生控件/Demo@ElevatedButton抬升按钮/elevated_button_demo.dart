import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击计数并观察按钮表面和投影，长按可以重置。Elevation 和样式属性共同影响按钮的层次。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@ElevatedButton抬升按钮/elevated_button_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ElevatedButton',
    home: ElevatedButtonTeachingDemo(),
  ),
);

const elevatedButtonDescription =
    '点击计数并观察按钮表面和投影，长按可以重置。Elevation 和样式属性共同影响按钮的层次。';

class ElevatedButtonTeachingDemo extends StatefulWidget {
  const ElevatedButtonTeachingDemo({super.key});

  @override
  State<ElevatedButtonTeachingDemo> createState() =>
      _ElevatedButtonTeachingDemoState();
}

class _ElevatedButtonTeachingDemoState
    extends State<ElevatedButtonTeachingDemo> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ElevatedButton'),
        description: elevatedButtonDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ElevatedButton(
            key: const ValueKey('elevated-button-example'), // 组件身份。
            onPressed: () => setState(() => count++), // 短按时更新本地计数。
            onLongPress: () => setState(() => count = 0), // 长按重置。
            onHover: null, // 指针进入或离开时的回调。
            onFocusChange: null, // 获得或失去焦点时的回调。
            style: ElevatedButton.styleFrom(
              // 统一设置海拔、颜色和尺寸。
              backgroundColor: colors.surfaceContainerHighest,
              foregroundColor: colors.onSurface,
              elevation: scale.radius(4),
              minimumSize: Size(
                scale.width(100),
                scale.height(48),
              ),
              textStyle: AppTextStyles.sized(
                fontSize: scale.font(18),
              ),
            ),
            focusNode: null, // 由按钮内部管理焦点节点。
            autofocus: false, // 进入页面时不主动申请焦点。
            clipBehavior: Clip.antiAlias, // 按按钮轮廓平滑裁剪。
            statesController: null, // 可提供控制器来监听或驱动按钮状态。
            isSelected: count.isOdd, // 奇数计数时为选中状态。
            child: Text('＋ $count'), // 放在按钮上的子组件。
          ),
        ),
      ),
    );
  }
}
