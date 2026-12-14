import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX双向数值绑定/jobs_controller.dart';

// 作用：为「GetX双向数值绑定」的 JobsBinding 注册页面进入时需要的控制器或服务。

class JobsBinding extends Bindings {
  @override
  void dependencies() {
    // 把依赖注册给 GetX，随后可按类型查找。lazyPut 会等实际使用时才创建实例。
    Get.lazyPut(() => JobsController());
  }
}
