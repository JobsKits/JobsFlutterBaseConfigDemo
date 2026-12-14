import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：横向滑动三个本地页面，观察页面吸附。顶部数字通过 onPageChanged 随居中的页面更新。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@PageView整页滑动/page_view_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'PageView',
    home: PageViewTeachingDemo(),
  ),
);

const pageViewDescription = '横向滑动三个本地页面，观察页面吸附。顶部数字通过 onPageChanged 随居中的页面更新。';

class PageViewTeachingDemo extends StatefulWidget {
  const PageViewTeachingDemo({super.key});

  @override
  State<PageViewTeachingDemo> createState() => _PageViewTeachingDemoState();
}

class _PageViewTeachingDemoState extends State<PageViewTeachingDemo> {
  // PageController 管理页码和每屏显示比例。若由当前页面创建，离页时释放控制器。
  final controller = PageController(
    viewportFraction: 0.86,
  );
  int page = 0;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('PageView'),
        description: pageViewDescription,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(scale.radius(16)),
              child: Text(
                '${page + 1} / 3',
                style: AppTextStyles.sized(
                  fontSize: scale.font(17),
                ),
              ),
            ),
            Expanded(
              // PageView 让页面按整页切换。controller 可以控制页码，onPageChanged 在可见页切换后通知。
              child: PageView(
                key: const ValueKey('page-view-example'), // 组件身份。
                scrollDirection: Axis.horizontal, // 沿水平方向逐页滚动。
                reverse: false, // 保持正常的阅读顺序。
                controller: controller, // 持有当前页和每页占屏比例。
                physics: const ClampingScrollPhysics(), // 边界处停止滚动。
                pageSnapping: true, // 手势结束后吸附到最近页面。
                onPageChanged: (value) =>
                    setState(() => page = value), // 更新顶部当前位置。
                dragStartBehavior: DragStartBehavior.start, // 确认拖动后开始识别位移。
                allowImplicitScrolling: true, // 允许读屏焦点请求翻到邻近页。
                scrollCacheExtent: null, // 采用随隐式滚动行为计算的视口缓存。
                restorationId: null, // 可指定系统恢复滚动位置的 ID。
                clipBehavior: Clip.hardEdge, // 裁切离开视口的子页。
                hitTestBehavior: HitTestBehavior.opaque, // 整个页面区域响应拖动。
                scrollBehavior: null, // 使用宿主定义的滚动行为。
                padEnds: true, // 非整屏宽度时仍将首尾页面居中。
                children: [
                  // 页面内容全部在本地写定。
                  for (final (label, color, foreground) in [
                    ('A', colors.primaryContainer, colors.onPrimaryContainer),
                    (
                      'B',
                      colors.secondaryContainer,
                      colors.onSecondaryContainer,
                    ),
                    ('C', colors.tertiaryContainer, colors.onTertiaryContainer),
                  ])
                    ColoredBox(
                      color: color,
                      child: Center(
                        child: Text(
                          label,
                          style: AppTextStyles.text(
                            fontSize: scale.font(44),
                            color: foreground,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
