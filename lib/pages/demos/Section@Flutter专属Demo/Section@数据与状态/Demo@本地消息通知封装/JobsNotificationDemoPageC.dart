import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@调试输出与工具函数/JobsCommonUtil.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@本地消息通知封装/JobsNotification.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：提供「本地消息通知封装」的 JobsNotificationDemoPageC，用于观察多页面间的通知传递。

class JobsNotificationDemoPageC extends StatefulWidget {
  const JobsNotificationDemoPageC({super.key});

  @override
  State<JobsNotificationDemoPageC> createState() => _PageCState();
}

class _PageCState extends State<JobsNotificationDemoPageC> {
  String _lastMessage = '尚未收到通知';

  @override
  void initState() {
    super.initState();

    // ✅ 注册逻辑监听
    JobsNotification.listenRaw(
      "msg",
      (data) {
        JobsPrint("📥 PageC 收到逻辑通知：$data");

        setState(() {
          _lastMessage = data.toString();
        });

        Get.snackbar(
          "通知",
          "PageC 收到消息：$data",
        );
      },
    );
  }

  @override
  void dispose() {
    JobsNotification.remove("msg");
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: LegacyText('Page C - 逻辑监听'),
      ),
      body: Center(
        child: LegacyText('最近收到：$_lastMessage'),
      ),
      // ✅ 浮动按钮：用于自己触发通知
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          JobsNotification.post("msg", "👋 PageC 自发通知");
        },
        tooltip: legacyControlLabel(context, "发送测试通知"),
        child: Icon(Icons.send),
      ),
    );
  }
}
