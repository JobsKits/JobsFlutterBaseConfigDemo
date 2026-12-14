import 'package:get/get.dart';

// 作用：在「GetX依赖绑定启动」中保存计数状态并处理计数修改。

/// 逻辑
class CounterController extends GetxController {
  final count = 0.obs;
  void increment() => count.value++;
}
