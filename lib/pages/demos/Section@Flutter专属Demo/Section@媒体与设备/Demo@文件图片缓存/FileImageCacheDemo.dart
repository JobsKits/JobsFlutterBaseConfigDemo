import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart'
    show jobsImagePlaceholder;
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

// 作用：读取图片到本地缓存文件，并验证再次访问的缓存行为。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@媒体与设备/Demo@文件图片缓存/FileImageCacheDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '文件图片缓存',
);

const demoDescription = '读取图片到本地缓存文件，并验证再次访问的缓存行为。';

void legacyOriginalMain() => legacyCaptureApp(
  JobsGetRunner(
    const FileImageCacheDemo(),
    title: 'flutter_cache_manager + Image.file 示例',
  ),
);

class FileImageCacheDemo extends StatelessWidget {
  const FileImageCacheDemo({super.key});

  final String imageUrl =
      'https://flutter.github.io/assets-for-api-docs/assets/widgets/owl-2.jpg';

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      // FutureBuilder 按异步快照重建界面。future 提供任务，builder 根据等待、失败和完成状态绘制。
      child: FutureBuilder<File>(
        future: MyCustomCacheManager().getSingleFile(imageUrl), // ✅ 获取缓存文件
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return jobsImagePlaceholder(
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  SizedBox(
                    height: demoScale.height(10),
                  ),
                  const LegacyText('正在加载图片...'),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            legacyDebugPrint('加载失败: ${snapshot.error}');
            return const Icon(Icons.error); // ✅ 加载失败
          } else if (snapshot.hasData) {
            final file = snapshot.data!;
            return Container(
              width: demoScale.width(200),
              height: demoScale.height(200),
              decoration: DemoDecorations.coverImage(
                image: FileImage(file), // ✅ 使用缓存文件显示图片
                radius: demoScale.radius(12),
              ),
            );
          } else {
            return const LegacyText('无图片可显示');
          }
        },
      ),
    );
  }
}

class MyCustomCacheManager extends CacheManager {
  static const String key = 'myCustomCache';
  static final MyCustomCacheManager _instance =
      MyCustomCacheManager._internal();

  factory MyCustomCacheManager() => _instance;

  MyCustomCacheManager._internal()
    : super(
        Config(
          key,
          stalePeriod: const Duration(
            days: 3,
          ),
          maxNrOfCacheObjects: 100,
          repo: JsonCacheInfoRepository(
            databaseName: key,
          ),
          fileService: HttpFileService(),
        ),
      );
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'FileImageCacheDemo',
);
