import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击行观察选中底色及文案颜色。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@ListTile列表单元格/list_tile_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ListTile',
    home: ListTileTeachingDemo(),
  ),
);

const listTileDescription =
    '点击行观察选中底色及文案颜色。leading、title、subtitle 和 trailing 分别负责四个内容位置。';

class ListTileTeachingDemo extends StatefulWidget {
  const ListTileTeachingDemo({super.key});

  @override
  State<ListTileTeachingDemo> createState() => _ListTileTeachingDemoState();
}

class _ListTileTeachingDemoState extends State<ListTileTeachingDemo> {
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ListTile'),
        description: listTileDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(scale.radius(16)),
            child: ListTile(
              key: const ValueKey('list-tile-example'), // 组件身份。
              leading: Icon(
                Icons.bookmark_outline,
                size: scale.radius(22),
              ), // 前置图标或组件。
              title: const Text('A'), // 主标题。
              subtitle: const Text('A1'), // 主标题下面的补充信息。
              trailing: Text(selected ? '✓' : '○'), // 行尾组件。
              isThreeLine: false, // 副标题不需要预留两行。
              dense: false, // 保持常规密度，文字仍由样式指定。
              visualDensity: VisualDensity.standard, // 行内元素的视觉疏密。
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(scale.radius(12)),
              ), // 行的外轮廓。
              style: ListTileStyle.list, // 使用普通列表项样式基础值。
              selectedColor: colors.onPrimaryContainer, // 选中时的默认前景色。
              iconColor: colors.primary, // 未选中时的图标颜色。
              textColor: colors.onSurface, // 未选中时的主文字颜色。
              titleTextStyle: AppTextStyles.text(
                fontSize: scale.font(18),
                fontWeight: FontWeight.w600,
              ), // 标题样式。
              subtitleTextStyle: AppTextStyles.text(
                // 副标题的字号与当前状态色。
                fontSize: scale.font(15),
                color: selected
                    ? colors.onPrimaryContainer
                    : colors.onSurfaceVariant,
              ),
              leadingAndTrailingTextStyle: AppTextStyles.sized(
                fontSize: scale.font(16),
              ), // 两端文字默认样式。
              contentPadding: EdgeInsets.symmetric(
                horizontal: scale.width(16),
              ), // 内容到行边缘的留白。
              enabled: true, // 启用点击和状态反馈。
              onTap: () => setState(() => selected = !selected), // 点击切换选择。
              onLongPress: null, // 可为行添加长按动作。
              onFocusChange: null, // 可监听键盘焦点变化。
              mouseCursor: SystemMouseCursors.click, // 在可点击区域显示手形指针。
              selected: selected, // 当前是否选中。
              focusColor: null, // 焦点覆盖色由主题决定。
              hoverColor: null, // 悬停覆盖色由主题决定。
              splashColor: null, // 点击水波色由主题决定。
              focusNode: null, // 可由外部提供焦点节点。
              autofocus: false, // 初次显示不主动抢占焦点。
              tileColor: colors.surfaceContainer, // 未选中时的行背景。
              selectedTileColor: colors.primaryContainer, // 选中时的行背景。
              enableFeedback: true, // 开启平台适用的触觉或声音反馈。
              horizontalTitleGap: scale.width(12), // 前置项与主标题的横向间距。
              minVerticalPadding: scale.height(8), // 标题区域上下的最小间距。
              minLeadingWidth: scale.width(24), // 前置组件的最小占用宽度。
              minTileHeight: scale.height(68), // 行的最低高度。
              titleAlignment: ListTileTitleAlignment.center, // 使前后内容相对标题纵向居中。
              internalAddSemanticForOnTap: true, // 为带有点击回调的行附加操作语义。
              statesController: null, // 可从外部监听或调整交互状态。
            ),
          ),
        ),
      ),
    );
  }
}
