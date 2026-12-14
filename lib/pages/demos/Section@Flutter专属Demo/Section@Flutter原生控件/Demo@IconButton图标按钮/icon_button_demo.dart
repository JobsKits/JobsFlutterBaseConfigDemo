import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：点击星形按钮切换选中状态。选中后替换为实心图标，长按或悬停可查看提示。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@IconButton图标按钮/icon_button_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'IconButton',
    home: IconButtonTeachingDemo(),
  ),
);

const iconButtonDescription = '点击星形按钮切换选中状态。选中后替换为实心图标，长按或悬停可查看提示。';

class IconButtonTeachingDemo extends StatefulWidget {
  const IconButtonTeachingDemo({super.key});

  @override
  State<IconButtonTeachingDemo> createState() => _IconButtonTeachingDemoState();
}

class _IconButtonTeachingDemoState extends State<IconButtonTeachingDemo> {
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('IconButton'),
        description: iconButtonDescription,
      ),
      body: SafeArea(
        child: Center(
          child: IconButton(
            key: const ValueKey('icon-button-example'), // 组件身份。
            iconSize: scale.radius(28), // 图标的绘制尺寸。
            visualDensity: VisualDensity.standard, // 点击区域的视觉疏密。
            padding: EdgeInsets.all(scale.radius(8)), // 图标到按钮边缘的内边距。
            alignment: Alignment.center, // 图标在点击区域内的对齐方式。
            splashRadius: scale.radius(24), // Material 2 的点击水波半径。
            color: colors.primary, // 按钮启用时的图标前景色。
            focusColor: null, // 焦点覆盖色，交给主题解析。
            hoverColor: null, // 悬停覆盖色，交给主题解析。
            highlightColor: null, // Material 2 的按下高亮颜色。
            splashColor: null, // Material 2 的水波颜色。
            disabledColor: null, // 禁用时的图标颜色，按主题取值。
            onPressed: () => setState(() => selected = !selected), // 点击切换选中值。
            onHover: null, // 指针悬停时的回调。
            onLongPress: null, // 长按业务回调，空值保留提示用长按。
            mouseCursor: SystemMouseCursors.click, // 可操作时显示手形指针。
            focusNode: null, // 可提供外部焦点节点。
            autofocus: false, // 不主动获取初始焦点。
            tooltip: 'IconButton', // 悬停或长按时的文字提示。
            enableFeedback: true, // 允许平台适用的声音或触觉反馈。
            constraints: BoxConstraints(
              // 限制按钮点击区域的最小尺寸。
              minWidth: scale.width(48),
              minHeight: scale.height(48),
            ),
            style: IconButton.styleFrom(
              // Material 3 样式优先于对应的旧字段。
              minimumSize: Size(
                scale.width(48),
                scale.height(48),
              ),
            ),
            isSelected: selected, // 非空时按可切换的图标按钮处理。
            selectedIcon: const Icon(Icons.star), // 选中后显示的图标。
            statesController: null, // 可提供外部交互状态控制器。
            icon: const Icon(Icons.star_border), // 未选中时显示的图标。
          ),
        ),
      ),
    );
  }
}
