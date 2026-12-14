import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@本地消息通知封装/JobsNotification.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：提供「本地消息通知封装」的 JobsNotificationDemoPageB，用于观察多页面间的通知传递。

class JobsNotificationDemoPageB extends StatelessWidget {
  const JobsNotificationDemoPageB({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: LegacyText('Page B - UI监听'),
      ),
      body: Center(
        child: JobsNotification.listen(
          'msg',
          (data) {
            return LegacyText(
              'Page B 接收到：$data',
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
