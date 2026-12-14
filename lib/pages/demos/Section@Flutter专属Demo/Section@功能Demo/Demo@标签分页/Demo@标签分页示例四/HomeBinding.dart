import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@标签分页/Demo@标签分页示例一/MyTabCtrl.dart';

// 作用：为「标签分页示例四」的 HomeBinding 注册页面进入时需要的控制器或服务。

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // 把依赖注册给 GetX，随后可按类型查找。lazyPut 会等实际使用时才创建实例。
    Get.lazyPut<MyTabCtrl>(() => MyTabCtrl());
  }
}
