import 'dart:js_interop';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

// 作用：只在沙箱中执行离线示例，页面退出时由 Flutter 移除 iframe。
class RemoteDocument extends StatelessWidget {
  const RemoteDocument({
    super.key,
    required this.html,
  });

  final String html;

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      final frame = element as web.HTMLIFrameElement;
      frame.title = 'JobsRemoteKits';
      frame.sandbox.add('allow-scripts');
      frame.style
        ..border = '0'
        ..width = '100%'
        ..height = '100%';
      frame.srcdoc = html.toJS;
    },
  );
}
