import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@本地消息通知封装/JobsNotification.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@本地消息通知封装/JobsNotificationDemoPageB.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@本地消息通知封装/JobsNotificationDemoPageC.dart';

// 作用：提供「本地消息通知封装」的 JobsNotificationDemoPageA，用于观察多页面间的通知传递。

class JobsNotificationDemoPageA extends StatelessWidget {
  const JobsNotificationDemoPageA({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () {
              JobsNotification.post('msg', '来自 PageA 的通知 🚀');
            },
            child: LegacyText('📮 发送通知：msg'),
          ),
          SizedBox(
            height: demoScale.height(20),
          ),
          ElevatedButton(
            onPressed: () => Get.to(() => JobsNotificationDemoPageB()),
            child: LegacyText('➡️ 跳转到 PageB (UI监听)'),
          ),
          ElevatedButton(
            onPressed: () => Get.to(() => JobsNotificationDemoPageC()),
            child: LegacyText('➡️ 跳转到 PageC (逻辑监听)'),
          ),
        ],
      ),
    );
  }
}
