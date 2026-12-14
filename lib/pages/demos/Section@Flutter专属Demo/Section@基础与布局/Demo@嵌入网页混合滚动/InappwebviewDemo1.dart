import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：浏览嵌入网页，观察它与外部 Flutter 内容的混合滚动。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@嵌入网页混合滚动/InappwebviewDemo1.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  supportsWeb: false,
  supportedPlatforms: const [TargetPlatform.iOS, TargetPlatform.android],
  title: '嵌入网页混合滚动',
);

const demoDescription = '浏览嵌入网页，观察它与外部 Flutter 内容的混合滚动。';

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    HomePage(),
    title: 'InAppWebView Demo',
  ),
);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('InAppWebView Demo'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              builder: (context) => const WebViewExample(),
              isScrollControlled: true,
            );
          },
          child: const LegacyText('Open WebView'),
        ),
      ),
    );
  }
}

class WebViewExample extends StatefulWidget {
  const WebViewExample({super.key});

  @override
  State<WebViewExample> createState() => _WebViewExampleState();
}

class _WebViewExampleState extends State<WebViewExample> {
  InAppWebViewController? webViewController;
  bool canPopWebView = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('InAppWebView'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
            Navigator.of(context).pop();
          },
        ),
      ),
      // PopScope 管理系统返回。canPop 决定是否允许返回，回调可读取这次是否已弹出。
      body: PopScope(
        canPop: canPopWebView, // Determines whether back navigation is allowed
        onPopInvokedWithResult: (didPop, result) async {
          // Called when back navigation is triggered
          if (webViewController != null &&
              await webViewController!.canGoBack()) {
            webViewController!.goBack();
            setState(() {
              canPopWebView = true;
            });
          } else {
            setState(() {
              canPopWebView = false;
            });
          }
        },
        child: InAppWebView(
          initialUrlRequest: URLRequest(
            url: WebUri.uri(Uri.parse("https://www.google.com")),
          ),
          onWebViewCreated: (controller) {
            webViewController = controller;
          },
          onLoadStart: (controller, url) {
            legacyDebugPrint("Page started loading: $url");
          },
          onLoadStop: (controller, url) {
            legacyDebugPrint("Page finished loading: $url");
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
  title: 'InappwebviewDemo1',
);
