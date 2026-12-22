import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：在同组 A、B 两项间选择。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Radio单选按钮/radio_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Radio',
    home: RadioTeachingDemo(),
  ),
);

const radioDescription =
    '在同组 A、B 两项间选择。RadioGroup 管理选中值和键盘行为，Radio 提供单项的值、样式及焦点设置。';

class RadioTeachingDemo extends StatefulWidget {
  const RadioTeachingDemo({super.key});

  @override
  State<RadioTeachingDemo> createState() => _RadioTeachingDemoState();
}

class _RadioTeachingDemoState extends State<RadioTeachingDemo> {
  String? selected = 'A';

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Radio'),
        description: radioDescription,
      ),
      body: SafeArea(
        child: Center(
          child: RadioGroup<String>(
            groupValue: selected,
            onChanged: (value) => setState(() => selected = value),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: scale.width(8),
              children: [
                for (final option in ['A', 'B'])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // iOS 显示 CupertinoRadio，两种外观都向同一个组提交值。
                      Radio<String>.adaptive(
                        key: ValueKey('radio-$option'), // 组件身份。
                        value: option, // 此项被选中时发送给 RadioGroup 的值。
                        // groupValue 和 onChanged 已弃用，应由祖先 RadioGroup 统一维护。
                        mouseCursor: SystemMouseCursors.click, // 鼠标悬停的指针。
                        toggleable: true, // 再次点击已选项可清除选择。
                        activeColor: colors.primary, // 选中时的主颜色。
                        fillColor: null, // 可按选中和禁用状态分别提供填充色。
                        focusColor: null, // 获得焦点时的覆盖色。
                        hoverColor: null, // 指针悬停时的覆盖色。
                        overlayColor: null, // 统一解析各种交互覆盖色。
                        splashRadius: scale.radius(22), // 点按水波的半径。
                        materialTapTargetSize:
                            MaterialTapTargetSize.padded, // 保留带填充的触摸范围。
                        visualDensity: VisualDensity.standard, // 点击范围的密度。
                        focusNode: null, // 可由外部提供焦点节点。
                        autofocus: false, // 第一次显示时不尝试获得焦点。
                        enabled: true, // 此项允许参与选择。
                        groupRegistry: null, // 由最近的 RadioGroup 提供登记表。
                        backgroundColor: WidgetStatePropertyAll(
                          colors.surface,
                        ), // 单选圆形的底色。
                        side: BorderSide(
                          color: colors.outline,
                          width: scale.radius(2),
                        ), // 外圈边线。
                        innerRadius: WidgetStatePropertyAll(
                          scale.radius(5),
                        ), // 选中内圈半径。
                      ),
                      Text(
                        option,
                        style: AppTextStyles.sized(
                          fontSize: scale.font(20),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
