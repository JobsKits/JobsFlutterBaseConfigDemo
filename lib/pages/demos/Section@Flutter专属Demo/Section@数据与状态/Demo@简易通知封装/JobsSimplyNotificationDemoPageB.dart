import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@简易通知封装/JobsSimplyNotification.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：显示简单通知示例的 B 页面，订阅 hello 并显示收到的数据。

class JobsSimplyNotificationDemoPageB extends StatelessWidget {
  const JobsSimplyNotificationDemoPageB({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: LegacyText('Page B - 监听通知'),
      ),
      body: Center(
        child: JobsSimplyNotification.listen(
          'hello',
          (data) {
            return LegacyText(
              'Page B 收到：$data',
              style: AppTextStyles.text(
                fontSize: demoScale.font(18),
                color: Colors.blue,
              ),
            );
          },
        ),
      ),
    );
  }
}
