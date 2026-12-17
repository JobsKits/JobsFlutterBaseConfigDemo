// dart format off
import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
// dart format on

// 作用：从包资源动态加载模块，保留宿主的部署子路径，不向页面注入全局函数。
extension type _Module(JSObject _) implements JSObject {
  external JSPromise<JSString> run(JSString request);
}

Future<Map<String, dynamic>> runDatabase(Map<String, Object> request) async {
  final url = Uri.parse(web.document.baseURI).resolve(
    'assets/packages/jobs_mobile_db/assets/web/Flutter.js',
  );
  final module = _Module(await importModule(url.toString().toJS).toDart);
  final text = await module.run(jsonEncode(request).toJS).toDart;
  return jsonDecode(text.toDart) as Map<String, dynamic>;
}
