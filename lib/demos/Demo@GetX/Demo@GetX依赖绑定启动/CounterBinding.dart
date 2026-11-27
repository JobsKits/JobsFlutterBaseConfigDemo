import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX依赖绑定启动/CounterController.dart';

/// 注册 Controller
class CounterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CounterController>(() => CounterController());
  }
}
