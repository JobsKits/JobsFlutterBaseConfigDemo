import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/utils/extensions/onWidgets.dart';
import 'package:oktoast/oktoast.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：选择胶囊分段标签，观察选中状态与内容页的联动。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@胶囊按钮切页/JobsSegmentTabs.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '胶囊按钮切页',
);

const demoDescription = '选择胶囊分段标签，观察选中状态与内容页的联动。';

void legacyOriginalMain() => legacyCaptureApp(
  LegacyAppBoundary(
    app: const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: View(),
    ),
  ),
);

class View extends StatelessWidget {
  const View({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    const titles = ['今天', '昨天', '7日内', '本月', '自定义'];

    var pages = [
      LegacyText(
        "1",
        style: AppTextStyles.text(
          color: JobsDemoColors.segmentText(context),
          fontSize: demoScale.font(80),
        ),
      ).center(),
      LegacyText(
        "2",
        style: AppTextStyles.text(
          color: JobsDemoColors.segmentText(context),
          fontSize: demoScale.font(80),
        ),
      ).center(),
      LegacyText(
        "3",
        style: AppTextStyles.text(
          color: JobsDemoColors.segmentText(context),
          fontSize: demoScale.font(80),
        ),
      ).center(),
      LegacyText(
        "4",
        style: AppTextStyles.text(
          color: JobsDemoColors.segmentText(context),
          fontSize: demoScale.font(80),
        ),
      ).center(),
      LegacyText(
        "5",
        style: AppTextStyles.text(
          color: JobsDemoColors.segmentText(context),
          fontSize: demoScale.font(80),
        ),
      ).center(),
    ];

    return SegmentTabsScaffold(
      title: '佣金报表',
      tabs: titles,
      pages: pages,
      bodyBuilder:
          (
            context,
            index,
            onTap,
            tabs,
            pages,
          ) {
            return Column(
              children: [
                SegmentBar(
                  items: tabs,
                  currentIndex: index,
                  onTap: onTap,
                ),
                SizedBox(
                  height: demoScale.height(8),
                ),
                Expanded(
                  child: IndexedStack(
                    index: index,
                    children: pages,
                  ),
                ),
              ],
            );
          },
    );
  }
}

/// 顶部分段容器（外界传入 tabs + pages）
class SegmentTabsScaffold extends StatefulWidget {
  final String? title;
  final List<String> tabs;
  final List<Widget> pages;
  final int initialIndex;
  final String? description;
  final Widget? leading;

  /// ✅ 新增：允许外部自定义 bodyBuilder
  final Widget Function(
    BuildContext context,
    int currentIndex,
    void Function(int index) onTap,
    List<String> tabs,
    List<Widget> pages,
  )?
  bodyBuilder;

  const SegmentTabsScaffold({
    super.key,
    this.title,
    required this.tabs,
    required this.pages,
    this.initialIndex = 0,
    this.description,
    this.leading,
    this.bodyBuilder,
  }) : assert(tabs.length == pages.length);

  @override
  State<SegmentTabsScaffold> createState() => _SegmentTabsScaffoldState();
}

class _SegmentTabsScaffoldState extends State<SegmentTabsScaffold> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      backgroundColor: JobsDemoColors.segmentSurface(context),
      appBar: JobsDemoAppBar(
        description: widget.description ?? demoDescription,
        backgroundColor: JobsDemoColors.segmentSurface(context),
        elevation: 0,
        centerTitle: true,
        title: LegacyText(
          widget.title ?? '',
          style: AppTextStyles.text(
            color: JobsDemoColors.segmentText(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        leading:
            widget.leading ??
            IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: JobsDemoColors.segmentText(context),
              ),
              onPressed: () {
                showToast("Hello");
              },
            ),
        actions: [
          SizedBox(
            width: demoScale.width(48),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            demoScale.width(16),
            demoScale.height(8),
            demoScale.width(16),
            0,
          ),

          /// ✅ 使用外部自定义布局，否则 fallback 默认 Column
          child:
              widget.bodyBuilder?.call(
                context,
                _index,
                (i) => setState(() => _index = i),
                widget.tabs,
                widget.pages,
              ) ??
              Container(),
        ),
      ),
    );
  }
}

class SegmentBar extends StatelessWidget {
  final List<String> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const SegmentBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return SizedBox(
      height: demoScale.height(28), // 胶囊高度
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) => SizedBox(
          width: demoScale.width(12),
        ),
        itemBuilder: (_, i) {
          return SegmentChip(
            text: items[i],
            selected: i == currentIndex,
            onTap: () => onTap(i),
          );
        },
      ),
    );
  }
}

class SegmentChip extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  const SegmentChip({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final bg = JobsDemoColors.segmentChipSurface(
      context,
      selected: selected,
    );
    final fg = JobsDemoColors.segmentChipText(
      context,
      selected: selected,
    );
    return InkWell(
      borderRadius: BorderRadius.circular(demoScale.radius(4)),
      onTap: onTap,
      child: Container(
        height: demoScale.height(28),
        padding: EdgeInsets.symmetric(
          horizontal: demoScale.width(18),
        ),
        alignment: Alignment.center,
        decoration: DemoDecorations.rounded(
          color: bg,
          radius: demoScale.radius(4),
        ),
        child: LegacyText(
          text,
          style: AppTextStyles.text(
            color: fg,
            fontWeight: FontWeight.w400,
            fontSize: demoScale.font(12),
          ),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const View();
