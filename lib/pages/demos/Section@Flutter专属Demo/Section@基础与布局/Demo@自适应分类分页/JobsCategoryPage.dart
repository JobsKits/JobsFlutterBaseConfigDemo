import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:extended_tabs/extended_tabs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@自适应分类分页/ActivityShareSubView@回归包赔.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@自适应分类分页/ActivityShareSubView@彩金免费领.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@自适应分类分页/ActivityShareSubView@超值存送礼.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@自适应分类分页/ActivityShareSubView@队长福利.dart';
import 'package:jobs_flutter_base_config/utils/extensions/onWidgets.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：切换分类，观察标签尺寸和对应页面怎样根据可用空间布局。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@自适应分类分页/JobsCategoryPage.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '自适应分类分页',
);

const demoDescription = '切换分类，观察标签尺寸和对应页面怎样根据可用空间布局。';

/// 高仿@JXCategoryView
void legacyOriginalMain() {
  final items = <ActivityBaseBean>[
    ActivityBaseBean(
      title: '彩金免费领',
      child: const CategoryListPage1(
        title: '彩金免费领',
        index: 0,
      ).center(),
      show: true,
    ),
    ActivityBaseBean(
      title: '超值存送礼',
      child: const CategoryListPage2(
        title: '超值存送礼',
        index: 1,
      ).center(),
      show: true,
    ),
    ActivityBaseBean(
      title: '回归包赔',
      child: const CategoryListPage3(
        title: '回归包赔',
        index: 2,
      ).center(),
      show: true,
    ),
    ActivityBaseBean(
      title: '队长福利',
      child: const CategoryListPage4(
        title: '队长福利',
        index: 3,
      ).center(),
      show: true,
    ),
  ].where((e) => e.show).toList();

  legacyCaptureApp(
    JobsMaterialRunner(
      // 传入外部数据
      JobsCategoryPage(
        items: items,
      ),
      title: 'JXCategoryView 风格 Demo',
    ),
  );
}

class JobsCategoryPage extends StatefulWidget {
  const JobsCategoryPage({
    super.key,
    required this.items,
    this.initialIndex = 0,
    this.selectedColor,
    this.unselectedColor,
  }) : assert(items.length > 0, 'items 不能为空');

  /// 外部注入的页签数据（只传要展示的）
  final List<ActivityBaseBean> items;

  /// 默认选中的 index
  final int initialIndex;

  final Color? selectedColor;
  final Color? unselectedColor;

  @override
  State<JobsCategoryPage> createState() => _JobsCategoryPageState();
}

class _JobsCategoryPageState extends State<JobsCategoryPage>
    with TickerProviderStateMixin {
  late JobsLegacyTabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = JobsLegacyTabController(
      length: widget.items.length,
      vsync: this,
      initialIndex:
          (widget.initialIndex >= 0 &&
              widget.initialIndex < widget.items.length)
          ? widget.initialIndex
          : 0,
    );
  }

  @override
  void didUpdateWidget(covariant JobsCategoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 当外部 items 数量变化时，重建 JobsLegacyTabController
    if (oldWidget.items.length != widget.items.length) {
      final newIndex = _controller.index.clamp(
        0,
        widget.items.length - 1,
      );
      _controller.dispose();
      // 重新创建 controller，尽量保持原来的 index
      _controller = JobsLegacyTabController(
        length: widget.items.length,
        vsync: this,
        initialIndex: newIndex,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final titles = widget.items.map((e) => e.title).toList();

    final topBar = Container(
      height: demoScale.height(48),
      alignment: Alignment.centerLeft,
      decoration: DemoDecorations.bottomEdge(
        color: JobsDemoColors.categoryHeader(context),
        stroke: JobsDemoColors.divider(context),
      ),
      child: _AdaptiveTabBar(
        controller: _controller,
        tabsText: titles,
        tabChildBuilder: (i) => _ZoomTab(
          controller: _controller,
          index: i,
          text: titles[i],
          selectedColor:
              widget.selectedColor ??
              JobsDemoColors.categorySelectedText(context),
          unselectedColor:
              widget.unselectedColor ??
              JobsDemoColors.categoryUnselectedText(context),
          maxScaleDelta: 0.12,
          minFontWeight: FontWeight.w500,
          maxFontWeight: FontWeight.w800,
          duration: const Duration(
            milliseconds: 160,
          ),
        ),
      ),
    );

    final body = ExtendedTabBarView(
      controller: _controller,
      children: [for (final it in widget.items) it.child],
    );

    return Column(
      children: [
        jobsLegacyTabSurface(context, topBar),
        SizedBox(
          height: demoScale.height(8),
        ),
        Expanded(
          child: body,
        ),
      ],
    );
  }
}

/// 自定义 Tab：根据与当前页的距离做「放大 + 加粗 + 颜色渐变」
class _ZoomTab extends StatelessWidget {
  final JobsLegacyTabController controller;
  final int index;
  final String text;
  final Color? selectedColor;
  final Color? unselectedColor;
  final double maxScaleDelta; // 选中时在 1.0 基础上放大的比例
  final FontWeight minFontWeight;
  final FontWeight maxFontWeight;
  final Duration duration;

  const _ZoomTab({
    required this.controller,
    required this.index,
    required this.text,
    required this.selectedColor,
    required this.unselectedColor,
    this.maxScaleDelta = 0.12,
    this.minFontWeight = FontWeight.w500,
    this.maxFontWeight = FontWeight.w800,
    this.duration = const Duration(
      milliseconds: 160,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final Listenable listenable = controller.animation ?? controller;

    // AnimatedBuilder 监听 animation，在进度改变时重建其 builder 所返回的部分。
    return AnimatedBuilder(
      animation: listenable, // 监听 TabController 的动画/索引变化
      builder: (_, __) {
        double selectedness = 0.0;
        final animation = controller.animation;
        if (animation != null) {
          selectedness = (1.0 - (animation.value - index).abs()).clamp(
            0.0,
            1.0,
          );
        } else {
          selectedness = controller.index == index ? 1.0 : 0.0;
        }

        final scale =
            1.0 + maxScaleDelta * Curves.easeOut.transform(selectedness);

        // 字重插值
        final wMin = _fontWeightToNumeric(minFontWeight);
        final wMax = _fontWeightToNumeric(maxFontWeight);
        final wVal = (wMin + (wMax - wMin) * selectedness).round();
        final weight = _numericToFontWeight(wVal);

        // 颜色插值
        final color = Color.lerp(
          unselectedColor,
          selectedColor,
          selectedness,
        )!;

        return AnimatedScale(
          duration: duration,
          scale: scale,
          child: LegacyText(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            // 直接用 Text.style 控制，避免被 TabBar 的 DefaultTextStyle 盖掉
            style: AppTextStyles.text(
              fontSize: demoScale.font(14),
              fontWeight: weight,
              color: color,
            ),
          ),
        );
      },
    );
  }

  // FontWeight ↔ 数值映射（便于插值）
  int _fontWeightToNumeric(FontWeight w) {
    switch (w) {
      case FontWeight.w100:
        return 100;
      case FontWeight.w200:
        return 200;
      case FontWeight.w300:
        return 300;
      case FontWeight.w400:
        return 400;
      case FontWeight.w500:
        return 500;
      case FontWeight.w600:
        return 600;
      case FontWeight.w700:
        return 700;
      case FontWeight.w800:
        return 800;
      case FontWeight.w900:
        return 900;
      default:
        return 400;
    }
  }

  FontWeight _numericToFontWeight(int v) {
    if (v <= 100) return FontWeight.w100;
    if (v <= 200) return FontWeight.w200;
    if (v <= 300) return FontWeight.w300;
    if (v <= 400) return FontWeight.w400;
    if (v <= 500) return FontWeight.w500;
    if (v <= 600) return FontWeight.w600;
    if (v <= 700) return FontWeight.w700;
    if (v <= 800) return FontWeight.w800;
    return FontWeight.w900;
  }
}

/// 自适应 TabBar（不变）
class _AdaptiveTabBar extends StatelessWidget {
  final JobsLegacyTabController controller;
  final List<String> tabsText;
  final Widget Function(int i) tabChildBuilder;

  static const double baseFontSize = 14;
  static const FontWeight baseFontWeight = FontWeight.w500;

  const _AdaptiveTabBar({
    required this.controller,
    required this.tabsText,
    required this.tabChildBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
    return LayoutBuilder(
      builder: (ctx, cons) {
        final maxW = cons.maxWidth;
        final n = tabsText.length;
        final perW = maxW / n;

        final fits = _allFitWithin(
          tabsText,
          perW,
          JobsDemoScale.of(ctx).font(baseFontSize),
          baseFontWeight,
          ctx,
        );

        if (fits) {
          return JobsLegacyTabBar(
            controller: controller,
            isScrollable: false,
            indicatorSize: JobsLegacyTabBarIndicatorSize.tab,
            indicator: UnderlineTabIndicator(
              borderSide: BorderSide(
                width: demoScale.width(3),
                color: JobsDemoColors.categoryIndicator(ctx),
              ),
              insets: EdgeInsets.zero,
            ),
            labelPadding: EdgeInsets.zero,
            tabs: List.generate(
              n,
              (i) => Tab(
                child: tabChildBuilder(i),
              ),
            ),
            onTap: (_) {},
          );
        }

        return JobsLegacyTabBar(
          controller: controller,
          isScrollable: true,
          indicatorSize: JobsLegacyTabBarIndicatorSize.label,
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(
              width: demoScale.width(3),
              color: JobsDemoColors.categoryIndicator(ctx),
            ),
            insets: EdgeInsets.zero,
          ),
          labelPadding: EdgeInsets.symmetric(
            horizontal: demoScale.width(14),
          ),
          tabs: List.generate(
            n,
            (i) => Tab(
              child: tabChildBuilder(i),
            ),
          ),
          onTap: (_) {},
        );
      },
    );
  }

  bool _allFitWithin(
    List<String> labels,
    double perW,
    double fontSize,
    FontWeight weight,
    BuildContext ctx,
  ) {
    final scaler =
        MediaQuery.maybeOf(ctx)?.textScaler ?? const TextScaler.linear(1.0);
    final textScale = scaler.scale(14) / 14; // ✅ 等效倍数
    for (final s in labels) {
      final tp = TextPainter(
        text: TextSpan(
          text: s,
          style: AppTextStyles.text(
            fontSize: fontSize * textScale,
            fontWeight: weight,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout();
      if (tp.width > perW) return false;
    }
    return true;
  }
}

class ActivityBaseBean {
  ActivityBaseBean({
    required this.child,
    required this.title,
    required this.show,
  });

  final String title;
  final Widget child;
  final bool show;
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('自适应分类分页'),
    ),
    body: SafeArea(
      child: JobsCategoryPage(
        items: [
          for (final name in ['OC', 'Swift', 'Flutter'])
            ActivityBaseBean(
              title: name,
              child: Center(
                child: LegacyText(name),
              ),
              show: true,
            ),
        ],
        selectedColor: Theme.of(context).colorScheme.primary,
        unselectedColor: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  ),
);
