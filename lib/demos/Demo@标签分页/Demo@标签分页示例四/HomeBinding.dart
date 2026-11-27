import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/demos/Demo@标签分页/Demo@标签分页示例一/MyTabCtrl.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyTabCtrl>(() => MyTabCtrl());
  }
}
