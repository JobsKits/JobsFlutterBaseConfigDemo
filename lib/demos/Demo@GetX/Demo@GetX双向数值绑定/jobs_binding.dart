import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX双向数值绑定/jobs_controller.dart';

class JobsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => JobsController());
  }
}
