import 'dart:js_interop';
import 'package:web/web.dart' as web;

// 作用：在浏览器中提供图标字体示例使用的文本分享。

Future<bool> shareBrowserLink(String url) async {
  try {
    await web.window.navigator
        .share(
          web.ShareData(
            url: url,
            text: 'SwiftUI',
          ),
        )
        .toDart;
    return true;
  } catch (_) {
    return false;
  }
}
