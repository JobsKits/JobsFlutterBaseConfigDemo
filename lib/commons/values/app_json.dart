import 'package:flutter/services.dart';

// 作用：将 JSON 文件封装为可从 Flutter 资源包异步加载的对象。

final class AppJsonAsset {
  const AppJsonAsset(this.path);

  final String path;

  /// rootBundle 对应应用打包的资源。测试可以传入自己的 AssetBundle，
  /// 在内存里提供 JSON 内容，并覆盖读取失败等场景。
  Future<String> load({AssetBundle? bundle}) =>
      (bundle ?? rootBundle).loadString(path);
}

abstract final class AppJson {
  static const teachingData = AppJsonAsset('assets/Jsons/data.json');
  static const signatureAnimation = AppJsonAsset(
    'assets/Lottie/JobsSignatureSlogan.json',
  );
}
