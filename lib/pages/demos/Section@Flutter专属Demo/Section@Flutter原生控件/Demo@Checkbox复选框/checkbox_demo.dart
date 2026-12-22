import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：点击复选框在未选、勾选和半选之间切换。勾选值由页面保存，控件通过 onChanged 请求修改。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Checkbox复选框/checkbox_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Checkbox',
    home: CheckboxTeachingDemo(),
  ),
);

const checkboxDescription = '点击复选框在未选、勾选和半选之间切换。勾选值由页面保存，控件通过 onChanged 请求修改。';

class CheckboxTeachingDemo extends StatefulWidget {
  const CheckboxTeachingDemo({super.key});

  @override
  State<CheckboxTeachingDemo> createState() => _CheckboxTeachingDemoState();
}

class _CheckboxTeachingDemoState extends State<CheckboxTeachingDemo> {
  bool? selected = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Checkbox'),
        description: checkboxDescription,
      ),
      body: SafeArea(
        child: Center(
          // iOS 使用 CupertinoCheckbox，三态和回调与 Android 共用。
          child: Checkbox.adaptive(
            key: const ValueKey('checkbox-example'), // 组件身份。
            value: selected, // true 为勾选、false 为未选、null 为半选。
            tristate: true, // 允许在三种状态间切换。
            onChanged: (value) =>
                setState(() => selected = value), // 将用户选择写回当前值。
            mouseCursor: SystemMouseCursors.click, // 可用时的鼠标形状。
            activeColor: colors.primary, // 选中时的默认填充色。
            fillColor: null, // 可按选中、按压或禁用状态解析填充色。
            checkColor: colors.onPrimary, // 勾号或半选横线颜色。
            focusColor: null, // 控件获得焦点时的覆盖色。
            hoverColor: null, // 鼠标悬停时的覆盖色。
            overlayColor: null, // 可按交互状态统一配置覆盖颜色。
            splashRadius: scale.radius(20), // 点击水波的最大半径。
            materialTapTargetSize: MaterialTapTargetSize.padded, // 保留有留白的触摸区域。
            visualDensity: VisualDensity.standard, // 触摸区域的密度。
            focusNode: null, // 可由外部指定焦点节点。
            autofocus: false, // 不自动获得焦点。
            shape: RoundedRectangleBorder(
              // 复选框的矩形轮廓。
              borderRadius: BorderRadius.circular(scale.radius(4)),
            ),
            side: BorderSide(
              color: colors.outline,
              width: scale.radius(2),
            ), // 未选中时的边框。
            isError: false, // 用错误色提示无效选择。
            semanticLabel: 'Checkbox', // 读屏时补充此复选框的名称。
            markInsets: EdgeInsets.all(scale.radius(1)), // 勾号或半选线距离框内边缘的间距。
          ),
        ),
      ),
    );
  }
}
