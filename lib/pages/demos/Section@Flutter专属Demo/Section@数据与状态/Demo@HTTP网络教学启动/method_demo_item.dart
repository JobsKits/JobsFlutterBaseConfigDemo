import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/method_type.dart';

// 作用：描述网络练习的标题、请求方法及打开方式。

class MethodDemoItem {
  MethodDemoItem({
    required this.method,
    required this.path,
    required this.description,
  });

  final MethodType method;
  final String path;
  final String description;

  factory MethodDemoItem.fromJson(Map<String, dynamic> json) {
    return MethodDemoItem(
      method: MethodType.from('${json['method'] ?? 'GET'}'),
      path: '${json['path'] ?? ''}',
      description: '${json['description'] ?? ''}',
    );
  }
}
