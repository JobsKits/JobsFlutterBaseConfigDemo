import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX页面生命周期教学/pageB_view.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@GetX/Demo@GetX页面生命周期教学/pageA_controllers.dart';

// 作用：提供「GetX页面生命周期教学」的 PageAView 界面与交互。

class PageAView extends GetView<PageAControllers> {
  const PageAView({super.key});
  @override
  Widget build(BuildContext context) {
    /// iOS 的命名风格
    PageAControllers self = Get.put(PageAControllers());
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Get.to(() => const PageBView());
            debugPrint(self.changeText());
          },
          child: const LegacyText('Go to Page B'),
        ),
      ),
    );
  }
}
