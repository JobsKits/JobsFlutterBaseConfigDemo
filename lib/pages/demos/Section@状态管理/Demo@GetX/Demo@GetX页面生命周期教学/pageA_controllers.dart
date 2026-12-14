import 'package:get/get.dart';

// 作用：用 PageAControllers 保存「GetX页面生命周期教学」的状态并处理用户操作。

class PageAControllers extends GetxController {
  final ok = true.obs;
  void reverse() {
    ok.value = !ok.value;
  }

  String changeText() {
    return "qqq";
  }
}
