import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点标题行展开或收起两个本地子项。背景、文字、边框和箭头都能为展开与折叠分别设置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@ExpansionTile可折叠列表项/expansion_tile_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ExpansionTile',
    home: ExpansionTileTeachingDemo(),
  ),
);

const expansionTileDescription = '点标题行展开或收起两个本地子项。背景、文字、边框和箭头都能为展开与折叠分别设置。';

class ExpansionTileTeachingDemo extends StatelessWidget {
  const ExpansionTileTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final circular = BorderRadius.circular(scale.radius(14));
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ExpansionTile'),
        description: expansionTileDescription,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(scale.radius(16)),
          children: [
            ExpansionTile(
              key: const ValueKey('expansion-tile-example'), // 组件身份。
              leading: Icon(
                Icons.list,
                size: scale.radius(22),
              ), // 标题行前置组件。
              title: Text(
                'A',
                style: AppTextStyles.sized(
                  fontSize: scale.font(18),
                ),
              ), // 标题内容。
              subtitle: Text(
                'A1 / A2',
                style: AppTextStyles.sized(
                  fontSize: scale.font(14),
                ),
              ), // 标题下的副标题。
              onExpansionChanged: null, // 可观察展开状态切换。
              trailing: null, // 不提供独立末尾组件，使用自动箭头。
              showTrailingIcon: true, // 末尾无自定义组件时显示箭头。
              initiallyExpanded: false, // 第一次显示时折叠。
              maintainState: true, // 折叠时保留子项状态。
              tilePadding: EdgeInsets.symmetric(
                horizontal: scale.width(14),
              ), // 标题行内边距。
              expandedCrossAxisAlignment:
                  CrossAxisAlignment.start, // 子项在横向起点对齐。
              expandedAlignment:
                  AlignmentDirectional.centerStart, // 让子项区域沿逻辑起点锚定。
              childrenPadding: EdgeInsets.all(scale.radius(14)), // 子项外围留白。
              backgroundColor: colors.primaryContainer, // 展开时的背景色。
              collapsedBackgroundColor:
                  colors.surfaceContainerHighest, // 折叠时的背景色。
              textColor: colors.onPrimaryContainer, // 展开时标题行的文字色。
              collapsedTextColor: colors.onSurface, // 折叠时标题行的文字色。
              iconColor: colors.onPrimaryContainer, // 展开时标题行的图标色。
              collapsedIconColor: colors.onSurfaceVariant, // 折叠时标题行的图标色。
              shape: RoundedRectangleBorder(
                borderRadius: circular,
              ), // 展开时的轮廓。
              collapsedShape: RoundedRectangleBorder(
                borderRadius: circular,
              ), // 折叠时的轮廓。
              clipBehavior: Clip.antiAlias, // 根据外轮廓裁剪越界内容。
              controlAffinity: ListTileControlAffinity.trailing, // 把展开箭头放在尾部。
              controller: null, // 可从外部控制展开与折叠。
              dense: false, // 标题行采用常规密度。
              splashColor: colors.primary.withValues(
                alpha: 0.12,
              ), // 点按水波颜色。
              visualDensity: VisualDensity.standard, // 标题行的视觉疏密。
              minTileHeight: scale.height(64), // 标题行最低高度。
              enableFeedback: true, // 允许适用的触觉或声音反馈。
              enabled: true, // 允许用户点击标题切换状态。
              expansionAnimationStyle: const AnimationStyle(
                // 展开、折叠时的动画时长。
                duration: Duration(
                  milliseconds: 260,
                ),
                reverseDuration: Duration(
                  milliseconds: 200,
                ),
              ),
              internalAddSemanticForOnTap: false, // 不重复附加自定义点击语义。
              statesController: null, // 可外部监听标题行的交互状态。
              children: [
                // 展开区域的本地子项。
                for (final label in ['A1', 'A2'])
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: scale.height(6),
                    ),
                    child: Text(
                      label,
                      style: AppTextStyles.text(
                        fontSize: scale.font(16),
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
