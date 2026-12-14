import 'package:jobs_flutter_base_config/commons/index.dart' show AppImages;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart'
    show jobsImagePlaceholder;
import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

// 作用：观察缓存组件处理网络图片加载、占位和重复访问的表现。
// 独立运行：flutter run -t "lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@网络图片缓存组件/CachedNetworkImageDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '网络图片缓存组件',
);

const demoDescription = '观察缓存组件处理网络图片加载、占位和重复访问的表现。';

void legacyOriginalMain() => legacyCaptureApp(
  JobsGetRunner(
    const CachedNetworkImageDemo(),
    title: 'CachedNetworkImage 全属性示例',
  ),
);

class CachedNetworkImageDemo extends StatelessWidget {
  const CachedNetworkImageDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      child: CachedNetworkImage(
        imageUrl: 'https://flutter.github.io/assets-for-api-docs/assets/widgets/owl-2.jpg',
        httpHeaders: const {
          'Authorization': 'Bearer YOUR_TOKEN', // ✅ 自定义 HTTP 请求头（可选）
        },
        cacheKey: 'custom_cache_key', // ✅ 自定义缓存 key（可手动管理缓存）

        progressIndicatorBuilder:
            (
              context,
              url,
              progress,
            ) {
              return jobsImagePlaceholder(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    SizedBox(
                      height: demoScale.height(10),
                    ),
                    LegacyText(
                      '${progress.downloaded} / ${progress.totalSize} bytes',
                    ),
                  ],
                ),
              );
            },

        errorWidget:
            (
              context,
              url,
              error,
            ) => const Image(
              image: AppImages.flower,
            ), // 网络失败保留打包图片
        errorListener: (error) =>
            legacyDebugPrint('加载失败: $error'), // ✅ 错误监听器（不会 UI 显示，只打印）

        imageBuilder: (context, imageProvider) => Container(
          // ✅ 成功加载后自定义展示方式
          width: demoScale.width(200),
          height: demoScale.height(200),
          decoration: DemoDecorations.coverImage(
            image: imageProvider,
            radius: demoScale.radius(12),
          ),
        ),

        fadeInDuration: const Duration(
          milliseconds: 500,
        ), // ✅ 图片淡入动画时间
        fadeOutDuration: const Duration(
          milliseconds: 300,
        ), // ✅ 占位图淡出动画时间
        fadeInCurve: Curves.easeIn, // ✅ 图片淡入动画曲线
        fadeOutCurve: Curves.easeOut, // ✅ 占位图淡出动画曲线
        placeholderFadeInDuration: const Duration(
          milliseconds: 200,
        ), // ✅ 占位图淡入时间

        width: demoScale.width(200), // ✅ 图片宽度
        height: demoScale.height(200), // ✅ 图片高度
        fit: BoxFit.cover, // ✅ 图片填充方式
        alignment: Alignment.center, // ✅ 对齐方式
        repeat: ImageRepeat.noRepeat, // ✅ 是否重复图像
        matchTextDirection: false, // ✅ 是否遵循文字方向（如 RTL）

        color: Colors.red.withValues(
          alpha: 0.2,
        ), // ✅ 与图片叠加的颜色
        colorBlendMode: BlendMode.overlay, // ✅ 颜色叠加方式
        filterQuality: FilterQuality.high, // ✅ 渲染质量（建议 high）

        memCacheWidth: 400, // ✅ 内存缓存图像最大宽度
        memCacheHeight: 400, // ✅ 内存缓存图像最大高度
        maxWidthDiskCache: 800, // ✅ 磁盘缓存图像最大宽度
        maxHeightDiskCache: 800, // ✅ 磁盘缓存图像最大高度

        cacheManager: DefaultCacheManager(), // ✅ 使用自定义 CacheManager（可选）

        useOldImageOnUrlChange: true, // ✅ 当 URL 改变时是否保留旧图像直到新图加载完
      ),
    );
  }
}

class MyCustomCacheManager extends CacheManager {
  static const String key = 'myCustomCache'; // 自定义缓存 key，用于标识缓存文件夹和数据库
  static final MyCustomCacheManager _instance =
      MyCustomCacheManager._internal(); // 单例实例，避免重复创建
  factory MyCustomCacheManager() => _instance; // 工厂构造，外部调用只用这个
  MyCustomCacheManager._internal() // 私有构造函数 + 自定义配置
    : super(
        Config(
          key,
          stalePeriod: const Duration(
            days: 3,
          ), // 超过 3 天视为“过期”
          maxNrOfCacheObjects: 100, // 最多缓存 100 个文件
          repo: JsonCacheInfoRepository(
            databaseName: key,
          ), // 使用默认 json 数据库存储
          fileService: HttpFileService(), // 使用默认 http 下载器
        ),
      );
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'CachedNetworkImageDemo',
);
