import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

// 作用：隔离授权练习，加载本机字符串，不提供地址输入和宿主消息桥。
class RemoteDocument extends StatefulWidget {
  const RemoteDocument({
    super.key,
    required this.html,
  });

  final String html;

  @override
  State<RemoteDocument> createState() => _NativeState();
}

class _NativeState extends State<RemoteDocument> {
  WebViewController? controller;

  @override
  void initState() {
    super.initState();
    if (WebViewPlatform.instance == null) return;
    final view = WebViewController();
    controller = view;
    _load(view);
  }

  Future<void> _load(WebViewController view) async {
    try {
      await view.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              request.url == 'about:blank' || request.url.startsWith('data:text/html')
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
        ),
      );
      await view.setJavaScriptMode(JavaScriptMode.unrestricted);
      if (mounted) await view.loadHtmlString(widget.html);
    } catch (_) {
      if (mounted) setState(() => controller = null);
    }
  }

  @override
  Widget build(BuildContext context) => controller == null
      ? const Center(
          child: Text('JobsRemoteKits · WebView 不可用'),
        )
      : WebViewWidget(
          controller: controller!,
        );
}
