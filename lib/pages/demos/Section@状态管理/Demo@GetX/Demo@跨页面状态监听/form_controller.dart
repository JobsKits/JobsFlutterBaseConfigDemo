import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';

// 作用：用 FormController 保存「跨页面状态监听」的状态并处理用户操作。

class FormController extends GetxController {
  final firstTextController = TextEditingController();
  final secondTextController = TextEditingController();
  var isButtonEnabled = false.obs;

  @override
  void onInit() {
    super.onInit();
    firstTextController.addListener(_validateForm);
    secondTextController.addListener(_validateForm);
  }

  void _validateForm() {
    isButtonEnabled.value =
        firstTextController.text.isNotEmpty &&
        secondTextController.text.isNotEmpty;
  }

  void onButtonPressed() {
    if (isButtonEnabled.value) {
      Vibration.vibrate();
      Get.snackbar(
        'Success',
        'Button Pressed and Phone Vibrated!',
      );
    }
  }
}
