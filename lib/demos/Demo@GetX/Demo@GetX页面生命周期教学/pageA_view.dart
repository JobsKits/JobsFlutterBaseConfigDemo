import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX页面生命周期教学/pageB_view.dart';
import 'package:jobs_flutter_base_config/demos/Demo@GetX/Demo@GetX页面生命周期教学/pageA_controllers.dart';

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
