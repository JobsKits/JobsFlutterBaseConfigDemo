export 'micro_web_native.dart'
    if (dart.library.js_interop) 'micro_web_browser.dart';

// 作用：按平台选用浏览器或原生 WebView 的同一嵌入入口。
