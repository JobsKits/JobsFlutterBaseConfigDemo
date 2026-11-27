// 独立运行：flutter run -t "lib/demos/Demo@安全图片加载/JobsSafeImage.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScaledNumber;
import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:developer' as developer;

import 'package:jobs_runners/jobs_runners.dart';

const demoDescription =
    '观察封装图片加载的占位、成功和错误回退状态。';

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(legacyOriginalMain, description: demoDescription, title: '安全图片加载');

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  JobsMaterialRunner(
    JobsSafeImage(
      assetPath: 'assets/Images/flower.png',
      width: 32.dw,
      height: 32.dh,
      fallback: Icon(Icons.warning),
    ),
    title: '安全加载图片',
  ),
);

class JobsSafeImage extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? fallback;

  const JobsSafeImage({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        developer.log('⚠️ 加载图片失败: $assetPath', error: error);
        return fallback ??
            Container(
              width: width,
              height: height,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Icon(Icons.broken_image, color: Theme.of(context).colorScheme.error),
            );
      },
    );
  }
}

Widget buildLegacyDemo(BuildContext context) =>
    LegacyLaunchPage(description: demoDescription, action: legacyOriginalMain, title: 'JobsSafeImage');
