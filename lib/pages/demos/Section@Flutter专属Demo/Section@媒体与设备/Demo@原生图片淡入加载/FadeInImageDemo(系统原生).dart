import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:transparent_image/transparent_image.dart';

// 作用：查看网络图片从透明占位到目标画面的淡入过程。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@媒体与设备/Demo@原生图片淡入加载/FadeInImageDemo(系统原生).dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '原生图片淡入加载',
);

const demoDescription = '查看网络图片从透明占位到目标画面的淡入过程。';

/// FadeInImage是系统原生的SDK
void legacyOriginalMain() => legacyCaptureApp(
  JobsGetRunner(
    const FadeInImageDemo(),
    title: 'FadeInImage 示例',
  ),
);

class FadeInImageDemo extends StatelessWidget {
  const FadeInImageDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      child: FadeInImage.memoryNetwork(
        placeholder: kTransparentImage,
        image: 'https://flutter.github.io/assets-for-api-docs/assets/widgets/owl-2.jpg',

        width: demoScale.width(300), // ✅ 宽度
        height: demoScale.height(200), // ✅ 高度
        fit: BoxFit.cover, // ✅ 图片填充方式

        fadeInDuration: const Duration(
          milliseconds: 500,
        ), // ✅ 图片淡入时间
        fadeOutDuration: const Duration(
          milliseconds: 300,
        ), // ✅ 占位图淡出时间

        imageErrorBuilder:
            (
              context,
              error,
              stackTrace,
            ) => // ✅ 加载失败时显示的 Widget
            Icon(
              Icons.error,
              size: demoScale.radius(48),
              color: Colors.red,
            ),

        alignment: Alignment.center, // ✅ 图片对齐方式
        repeat: ImageRepeat.noRepeat, // ✅ 是否重复图像
        matchTextDirection: false, // ✅ 是否遵循文字方向（用于 RTL 语言）
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'FadeInImageDemo(系统原生)',
);
