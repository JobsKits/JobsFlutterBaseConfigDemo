import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/demos/Demo@本地消息通知封装/JobsNotification.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

class JobsNotificationDemoPageB extends StatelessWidget {
  const JobsNotificationDemoPageB({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(title: LegacyText('Page B - UI监听')),
      body: Center(
        child: JobsNotification.listen('msg', (data) {
          return LegacyText(
            'Page B 接收到：$data',
            style: TextStyle(fontSize: demoScale.font(18), color: Colors.blue),
          );
        }),
      ),
    );
  }
}
