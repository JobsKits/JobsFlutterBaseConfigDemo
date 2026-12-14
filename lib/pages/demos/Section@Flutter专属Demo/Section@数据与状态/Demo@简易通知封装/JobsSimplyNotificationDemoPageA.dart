import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@简易通知封装/JobsSimplyNotification.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@简易通知封装/JobsSimplyNotificationDemoPageB.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@简易通知封装/JobsSimplyNotificationDemoPageC.dart';

// 作用：提供「简易通知封装」的 JobsSimplyNotificationDemoPageA，用于观察多页面间的通知传递。

class JobsSimplyNotificationDemoPageA extends StatelessWidget {
  const JobsSimplyNotificationDemoPageA({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () {
              JobsSimplyNotification.post('hello', '来自 Page A 的通知 ✉️');
            },
            child: LegacyText('📮 发送通知 hello'),
          ),
          SizedBox(
            height: demoScale.height(20),
          ),
          ElevatedButton(
            onPressed: () => Get.to(() => JobsSimplyNotificationDemoPageB()),
            child: LegacyText('➡️ 进入 Page B'),
          ),
          ElevatedButton(
            onPressed: () => Get.to(() => JobsSimplyNotificationDemoPageC()),
            child: LegacyText('➡️ 进入 Page C'),
          ),
        ],
      ),
    );
  }
}
