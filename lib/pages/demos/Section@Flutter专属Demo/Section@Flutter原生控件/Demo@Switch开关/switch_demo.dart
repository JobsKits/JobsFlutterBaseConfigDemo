import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：点击或拖动开关，观察轨道和滑钮如何响应开关状态。配置示例同时比较启用和停用的主题配色。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Switch开关/switch_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Switch',
    home: SwitchTeachingDemo(),
  ),
);

const switchDescription = '点击或拖动开关，观察轨道和滑钮如何响应开关状态。配置示例同时比较启用和停用的主题配色。';

class SwitchTeachingDemo extends StatefulWidget {
  const SwitchTeachingDemo({super.key});

  @override
  State<SwitchTeachingDemo> createState() => _SwitchTeachingDemoState();
}

class _SwitchTeachingDemoState extends State<SwitchTeachingDemo> {
  bool enabled = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Switch'),
        description: switchDescription,
      ),
      body: SafeArea(
        child: Center(
          // 切换时重建开关内部的滑钮动画，避免沿用上一种外观的绘制状态。
          key: ValueKey(Theme.of(context).platform),
          child: Switch.adaptive(
            key: const ValueKey('switch-example'), // 组件身份。
            value: enabled, // 当前开关状态。
            onChanged: (value) => setState(() => enabled = value), // 接收并保存新值。
            // activeColor 已弃用，应使用 activeThumbColor 指定选中滑钮颜色。
            activeThumbColor: colors.onPrimary, // 打开时滑钮的颜色。
            activeTrackColor: colors.primary, // 打开时轨道的颜色。
            inactiveThumbColor: colors.outline, // 关闭时滑钮的颜色。
            inactiveTrackColor: colors.surfaceContainerHighest, // 关闭时轨道的颜色。
            activeThumbImage: null, // 可给打开状态的滑钮指定图片。
            onActiveThumbImageError: null, // 设置打开状态图片时可提供失败回调。
            inactiveThumbImage: null, // 可给关闭状态的滑钮指定图片。
            onInactiveThumbImageError: null, // 设置关闭状态图片时可提供失败回调。
            thumbColor: null, // 可按控件交互状态统一解析滑钮颜色。
            trackColor: null, // 可按控件交互状态统一解析轨道颜色。
            trackOutlineColor: WidgetStatePropertyAll(
              colors.outline,
            ), // 轨道边线颜色。
            trackOutlineWidth: WidgetStatePropertyAll(
              scale.radius(1),
            ), // 轨道边线粗细。
            thumbIcon: null, // 可根据状态在滑钮中显示图标。
            materialTapTargetSize: MaterialTapTargetSize.padded, // 扩大触摸热区。
            dragStartBehavior: DragStartBehavior.start, // 确认拖动手势时开始识别位移。
            mouseCursor: SystemMouseCursors.click, // 可按状态选择指针。
            focusColor: null, // 键盘焦点覆盖色，使用主题默认值。
            hoverColor: null, // 鼠标悬停覆盖色，使用主题默认值。
            overlayColor: null, // 可按交互状态统一解析覆盖颜色。
            splashRadius: scale.radius(22), // 点击效果的半径。
            focusNode: null, // 允许外部管理焦点节点。
            onFocusChange: null, // 获得或失去焦点时的回调。
            autofocus: false, // 不主动获取初始焦点。
            padding: EdgeInsets.all(scale.radius(4)), // 开关到组件边缘的内边距。
          ),
        ),
      ),
    );
  }
}
