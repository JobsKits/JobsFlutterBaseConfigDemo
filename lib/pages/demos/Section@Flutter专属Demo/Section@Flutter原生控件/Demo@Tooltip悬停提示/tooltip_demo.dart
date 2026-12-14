import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：长按信息图标或将鼠标停在图标上，查看简短说明。Tooltip 可以控制延迟、定位、退出时间和可访问性。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Tooltip悬停提示/tooltip_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Tooltip',
    home: TooltipTeachingDemo(),
  ),
);

const tooltipDescription =
    '长按信息图标或将鼠标停在图标上，查看简短说明。Tooltip 可以控制延迟、定位、退出时间和可访问性。';

class TooltipTeachingDemo extends StatelessWidget {
  const TooltipTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Tooltip'),
        description: tooltipDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Tooltip(
            key: const ValueKey('tooltip-example'), // 组件身份。
            message: 'Tooltip', // 简单文本的提示内容。
            richMessage: null, // 可用富文本替代 message，不能同时填写。
            // height 已弃用，提示高度改由 constraints 控制。
            constraints: BoxConstraints(
              minHeight: scale.height(38),
            ), // 气泡的尺寸限制。
            padding: EdgeInsets.symmetric(
              horizontal: scale.width(12),
            ), // 文本到气泡两边的距离。
            margin: EdgeInsets.all(scale.radius(8)), // 气泡外围留白。
            verticalOffset: scale.height(24), // 气泡到目标的纵向距离。
            preferBelow: true, // 有空间时优先在目标下方显示。
            excludeFromSemantics: false, // 无障碍读屏会包含提示内容。
            decoration: DemoDecorations.rounded(
              // 提示气泡的圆角和主题背景。
              color: colors.inverseSurface,
              radius: scale.radius(8),
            ),
            textStyle: AppTextStyles.text(
              color: colors.onInverseSurface,
              fontSize: scale.font(15),
            ), // 提示文字样式。
            textAlign: TextAlign.center, // 文字在气泡内居中。
            waitDuration: const Duration(
              milliseconds: 400,
            ), // 悬停后等待多久再显示。
            showDuration: const Duration(
              seconds: 2,
            ), // 手势结束后保留显示的时长。
            exitDuration: const Duration(
              milliseconds: 100,
            ), // 指针离开后的保留时长。
            enableTapToDismiss: true, // 点击可使已显示的提示消失。
            triggerMode: TooltipTriggerMode.longPress, // 触摸设备上使用长按激发。
            enableFeedback: true, // 启用适用的触觉或声音反馈。
            onTriggered: null, // 可观察提示被激发的事件。
            mouseCursor: SystemMouseCursors.help, // 鼠标悬停目标时使用帮助指针。
            ignorePointer: true, // 提示浮层不拦截指针。
            positionDelegate: null, // 可替换默认气泡定位策略。
            child: Icon(
              Icons.info_outline,
              size: scale.radius(48),
              color: colors.primary,
            ), // 激发提示的目标。
          ),
        ),
      ),
    );
  }
}
