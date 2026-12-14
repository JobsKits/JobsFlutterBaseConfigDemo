import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale, JobsDemoScaledNumber;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@网络与存储/Demo@响应式网页容器/HtmlContent.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@实用UI@Sys/Demo@网页容器与资源加载/JobsWebViewWidget.dart';

// 作用：调整网页容器可用空间，查看页面加载和响应式布局。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@网络与存储/Demo@响应式网页容器/JobsReactiveWebView.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  supportsWeb: false,
  supportedPlatforms: const [TargetPlatform.iOS, TargetPlatform.android],
  title: '响应式网页容器',
);

const demoDescription = '调整网页容器可用空间，查看页面加载和响应式布局。';

// 原始 WebView 组件

void legacyOriginalMain() {
  final html = htmlContent();

  legacyCaptureApp(
    JobsGetRunner.builder(
      title: 'JobsReactiveWebView',
      builder: (ctx) => Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 12.dh,
              ),
              JobsReactiveWebView(
                html: html,
                showLoading: true,
                enableScrollListen: true,
                interceptLinks: true,
                onHeightChanged: (h) {
                  legacyDebugPrint("📏 WebView 高度: $h");
                },
              ),
              SizedBox(
                height: 16.dh,
              ),
              const LegacyText("✅ WebView 下方内容"),
            ],
          ),
        ),
      ),
    ),
  );
}

class JobsReactiveWebView extends StatelessWidget {
  final String html;
  final double minHeight;
  final bool showLoading;
  final bool enableScrollListen;
  final bool interceptLinks;
  final void Function(double height)? onHeightChanged;

  const JobsReactiveWebView({
    super.key,
    required this.html,
    this.minHeight = 1,
    this.showLoading = false,
    this.enableScrollListen = false,
    this.interceptLinks = false,
    this.onHeightChanged,
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final RxDouble height = 1.0.obs;

    // Obx 追踪构建时读到的 Rx 值。修改这些值只会重建这个观察区域。
    return Obx(
      () => AnimatedContainer(
        duration: const Duration(
          milliseconds: 300,
        ),
        curve: Curves.easeInOut,
        height: height.value < minHeight ? minHeight : height.value,
        padding: EdgeInsets.symmetric(
          horizontal: demoScale.width(12),
        ),
        child: JobsWebViewWidget(
          html: html,
          showLoading: showLoading,
          enableScrollListen: enableScrollListen,
          interceptLinks: interceptLinks,
          onHeightChanged: (h) {
            height.value = h;
            onHeightChanged?.call(h); // 通知外部监听者（可选）
          },
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  supportsWeb: false,
  supportedPlatforms: const [TargetPlatform.iOS, TargetPlatform.android],
  action: legacyOriginalMain,
  title: 'JobsReactiveWebView',
);
