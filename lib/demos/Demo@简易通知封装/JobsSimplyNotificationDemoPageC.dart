import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/demos/Demo@简易通知封装/JobsSimplyNotification.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

class JobsSimplyNotificationDemoPageC extends StatelessWidget {
  const JobsSimplyNotificationDemoPageC({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(title: LegacyText('Page C - 监听通知')),
      body: Center(
        child: JobsSimplyNotification.listen('hello', (data) {
          return LegacyText(
            'Page C 收到：$data',
            style: TextStyle(fontSize: demoScale.font(18), color: Colors.green),
          );
        }),
      ),
    );
  }
}
