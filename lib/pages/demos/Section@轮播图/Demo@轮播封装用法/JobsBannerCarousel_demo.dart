import 'package:jobs_flutter_base_config/pages/demos/Section@轮播图/Demo@广告轮播组件/JobsBannerCarousel.dart';
import 'package:jobs_flutter_base_config/commons/demo.dart';

// 作用：演示 JobsBannerCarousel 使用工程内置图片轮播，左右滑动切页，点击图片读取当前页序号。
// 独立运行：flutter run -t "lib/pages/demos/Section@轮播图/Demo@轮播封装用法/JobsBannerCarousel_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsBannerCarousel',
    home: JobsBannerCarouselTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsBannerCarousel 使用工程内置图片轮播，左右滑动切页，点击图片读取当前页序号。';

class JobsBannerCarouselTeachingDemo extends StatefulWidget {
  const JobsBannerCarouselTeachingDemo({super.key});

  @override
  State<JobsBannerCarouselTeachingDemo> createState() =>
      _JobsBannerCarouselTeachingDemoState();
}

class _JobsBannerCarouselTeachingDemoState
    extends State<JobsBannerCarouselTeachingDemo> {
  static final _images = AppImages.carousel
      .map((asset) => asset.assetName)
      .toList(
        growable: false,
      );
  int _selected = 1;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsBannerCarousel'),
        description: demoDescription,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JobsBannerCarousel(
              key: const ValueKey('local-photos'), // 标识轮播实例。
              imageUrls: _images, // 图片源列表，示例传入本地资源路径。
              itemCount: null, // 自定义条目模式的数量，与 imageUrls 互斥。
              itemBuilder: null, // 自定义条目的构建器，须与 itemCount 配对。
              width: scale.width(330), // 轮播区域宽度。
              height: scale.height(190), // 轮播区域高度。
              imageFit: BoxFit.cover, // 等比裁切，让图片填满轮播条目。
              vertical: scale.width(6), // 当前实现将此值用于横向内边距。
              horizontal: scale.height(0), // 当前实现将此值用于纵向内边距。
              viewportFraction: .92, // 一页占可见区域的比例。
              borderRadius: BorderRadius.circular(
                scale.radius(14),
              ), // 图片条目的裁切圆角。
              autoPlay: false, // 是否自动轮播。
              autoPlayInterval: const Duration(
                seconds: 3,
              ), // 启用自动播放后，两次翻页间隔。
              autoPlayAnimationDuration: const Duration(
                milliseconds: 380,
              ), // 自动翻页动画时长。
              autoPlayCurve: Curves.easeOutCubic, // 自动翻页缓动曲线。
              enableUserScroll: true, // 允许手势左右切页。
              onTap: (index) =>
                  setState(() => _selected = index + 1), // 点击条目时返回从零开始的索引。
              indicatorActiveColor: colors.primary, // 当前页指示点的颜色。
              indicatorColor: colors.outline, // 其余页指示点的颜色。
              indicatorBottom: scale.height(8), // 指示点距底边的间距。
              emptyBuilder: (context) => JobsEmptyState(
                title: 'No slides',
                onReload: () => setState(() {}),
              ), // 数据为空时构建可重试的占位。
              netImageBuilder:
                  (
                    context,
                    path, {
                    fit = BoxFit.cover,
                    placeholder,
                    error,
                  }) => Image.asset(
                    path,
                    fit: fit,
                    errorBuilder: (
                      _,
                      _,
                      _,
                    ) => error ?? const SizedBox.shrink(),
                  ), // 覆盖图片加载器，直接读打包资源。
            ),
            SizedBox(
              height: scale.height(12),
            ),
            Text(
              '$_selected / ${_images.length}',
              style: AppTextStyles.sized(
                fontSize: scale.font(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
