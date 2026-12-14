import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

// 作用：提供读取与写入系统剪贴板的便捷入口。

class ClipboardUtil {
  /// 复制内容
  static void copy(String? text) {
    Clipboard.setData(
      ClipboardData(
        text: text ?? '',
      ),
    );
    EasyLoading.showSuccess('复制成功');
  }

  /// 获取内容
  static Future<String> paste() async {
    var clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    return clipboardData?.text ?? '';
  }
}
