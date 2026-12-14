import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击标签切换选中和未选中，比较颜色、前导内容和勾号。标签不持有数据，只把新状态传给调用方。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@ChoiceChip选择标签/choice_chip_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ChoiceChip',
    home: ChoiceChipTeachingDemo(),
  ),
);

const choiceChipDescription = '点击标签切换选中和未选中，比较颜色、前导内容和勾号。标签不持有数据，只把新状态传给调用方。';

class ChoiceChipTeachingDemo extends StatefulWidget {
  const ChoiceChipTeachingDemo({super.key});

  @override
  State<ChoiceChipTeachingDemo> createState() => _ChoiceChipTeachingDemoState();
}

class _ChoiceChipTeachingDemoState extends State<ChoiceChipTeachingDemo> {
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ChoiceChip'),
        description: choiceChipDescription,
      ),
      body: SafeArea(
        child: Center(
          child: ChoiceChip(
            key: const ValueKey('choice-chip-example'), // 组件身份。
            avatar: Icon(
              Icons.star_outline,
              size: scale.radius(18),
            ), // 位于文字之前的组件。
            label: const Text('A'), // 标签的主要内容。
            labelStyle: AppTextStyles.text(
              // 标签文字的主题颜色与字号。
              color: selected ? colors.onPrimaryContainer : colors.onSurface,
              fontSize: scale.font(16),
            ),
            labelPadding: EdgeInsets.symmetric(
              horizontal: scale.width(6),
            ), // 标签内容两侧的留白。
            onSelected: (value) =>
                setState(() => selected = value), // 保存新的选中状态。
            pressElevation: scale.radius(2), // 按下时增加的表面高度。
            selected: selected, // 当前是否选中。
            selectedColor: colors.primaryContainer, // 选中背景颜色。
            disabledColor: colors.surfaceContainerHighest, // 禁用背景颜色。
            tooltip: 'A', // 长按或悬停时的补充提示。
            side: BorderSide(
              color: colors.outline,
              width: scale.radius(1),
            ), // 外边框的颜色与线宽。
            shape: const StadiumBorder(), // 标签的胶囊轮廓。
            clipBehavior: Clip.antiAlias, // 按轮廓裁切越界内容。
            focusNode: null, // 可由外部提供焦点节点。
            autofocus: false, // 不主动请求初始键盘焦点。
            color: null, // 可按控件状态统一解析底色。
            backgroundColor: colors.surfaceContainer, // 普通状态的标签底色。
            padding: EdgeInsets.all(scale.radius(6)), // 标签内容外围内边距。
            visualDensity: VisualDensity.standard, // 标签的视觉疏密。
            materialTapTargetSize: MaterialTapTargetSize.padded, // 保留可触摸留白。
            elevation: scale.radius(1), // 普通状态的海拔。
            shadowColor: colors.shadow, // 普通状态投影色。
            surfaceTintColor: colors.surfaceTint, // 海拔参与计算的表面色调。
            iconTheme: IconThemeData(
              color: selected ? colors.onPrimaryContainer : colors.onSurface,
            ), // 标签图标样式。
            selectedShadowColor: colors.shadow, // 选中状态投影色。
            showCheckmark: true, // 选中时显示勾号。
            checkmarkColor: colors.onPrimaryContainer, // 选中勾号颜色。
            avatarBorder: const CircleBorder(), // 选中时前导组件的高亮外形。
            avatarBoxConstraints: BoxConstraints.tight(
              Size.square(scale.radius(22)),
            ), // 前导组件尺寸。
            chipAnimationStyle: null, // 可调整选择、显示和抽出组件的动画。
            mouseCursor: SystemMouseCursors.click, // 可用时显示点击指针。
          ),
        ),
      ),
    );
  }
}
