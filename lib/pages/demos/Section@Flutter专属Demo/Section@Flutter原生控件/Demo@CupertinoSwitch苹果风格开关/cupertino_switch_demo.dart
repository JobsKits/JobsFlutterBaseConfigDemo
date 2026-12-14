import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSwitch;
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：点击或拖动 iOS 风格开关，查看滑钮和轨道随选中值变化。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CupertinoSwitch苹果风格开关/cupertino_switch_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CupertinoSwitch',
    home: CupertinoSwitchTeachingDemo(),
  ),
);

const cupertinoSwitchDescription =
    '点击或拖动 iOS 风格开关，查看滑钮和轨道随选中值变化。自己保存 value，onChanged 通知用户希望更新为哪个值。';

class CupertinoSwitchTeachingDemo extends StatefulWidget {
  const CupertinoSwitchTeachingDemo({super.key});

  @override
  State<CupertinoSwitchTeachingDemo> createState() =>
      _CupertinoSwitchTeachingDemoState();
}

class _CupertinoSwitchTeachingDemoState
    extends State<CupertinoSwitchTeachingDemo> {
  bool enabled = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CupertinoSwitch'),
        description: cupertinoSwitchDescription,
      ),
      body: SafeArea(
        child: Center(
          child: CupertinoSwitch(
            key: const ValueKey('cupertino-switch-example'), // 组件身份。
            value: enabled, // 当前开关状态。
            onChanged: (value) =>
                setState(() => enabled = value), // 收到用户操作后写回新值。
            // activeColor 和 trackColor 已弃用，分别由下面的轨道颜色属性替代。
            activeTrackColor: colors.primary, // 打开时的轨道颜色。
            inactiveTrackColor: colors.surfaceContainerHighest, // 关闭时的轨道颜色。
            thumbColor: colors.onPrimary, // 打开时的滑钮颜色。
            inactiveThumbColor: colors.outline, // 关闭时滑钮的颜色。
            applyTheme: false, // 此处使用明确指定的主题角色颜色。
            focusColor: colors.primary, // 开关得到焦点时的强调颜色。
            onLabelColor: colors.onPrimary, // 系统辅助标签打开时的 I 标签颜色。
            offLabelColor: colors.onSurfaceVariant, // 系统辅助标签打开时的 O 标签颜色。
            activeThumbImage: null, // 可给打开时滑钮设置图片。
            onActiveThumbImageError: null, // 指定打开状态图片时可处理加载错误。
            inactiveThumbImage: null, // 可给关闭时滑钮设置图片。
            onInactiveThumbImageError: null, // 指定关闭状态图片时可处理加载错误。
            trackOutlineColor: WidgetStatePropertyAll(
              colors.outline,
            ), // 轨道描边颜色。
            trackOutlineWidth: WidgetStatePropertyAll(
              scale.radius(1),
            ), // 轨道描边的粗细。
            thumbIcon: null, // 可按状态在滑钮中显示不同图标。
            mouseCursor: const WidgetStatePropertyAll(
              SystemMouseCursors.click,
            ), // 按交互状态解析指针外观。
            focusNode: null, // 可由外部控制键盘焦点。
            onFocusChange: null, // 监听焦点变化。
            autofocus: false, // 不主动获得初始焦点。
            dragStartBehavior: DragStartBehavior.start, // 拖动手势被确认后开始识别位移。
          ),
        ),
      ),
    );
  }
}
