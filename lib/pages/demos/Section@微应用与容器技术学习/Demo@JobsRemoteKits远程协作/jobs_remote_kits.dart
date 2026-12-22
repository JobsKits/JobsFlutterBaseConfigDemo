import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'native.dart' if (dart.library.js_interop) 'browser.dart';

// 作用：加载随应用交付的离线授权演示，每次进页使用独立会话。
// 独立运行：flutter run -t "lib/pages/demos/Section@微应用与容器技术学习/Demo@JobsRemoteKits远程协作/jobs_remote_kits.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsRemoteKits',
    description: remoteDescription,
    home: JobsRemoteKitsDemo(),
  ),
);

const remoteDescription = '在离线画布中练习观看、授权、坐标映射和收回控制。';
const remoteAsset = 'lib/pages/demos/Section@微应用与容器技术学习/Demo@JobsRemoteKits远程协作/index.html';

class JobsRemoteKitsDemo extends StatefulWidget {
  const JobsRemoteKitsDemo({super.key});

  @override
  State<JobsRemoteKitsDemo> createState() => _RemoteState();
}

class _RemoteState extends State<JobsRemoteKitsDemo> {
  // 保留同一个 Future，主题变化时不重新加载或重置练习。
  late final Future<String> document = rootBundle.loadString(remoteAsset);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      title: const Text('JobsRemoteKits'),
    ),
    body: SafeArea(
      child: FutureBuilder<String>(
        future: document,
        builder: (context, result) {
          if (result.hasError) {
            return const Center(
              child: Text('JobsRemoteKits · 离线资源未加载'),
            );
          }
          if (!result.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          return RemoteDocument(html: result.requireData);
        },
      ),
    ),
  );
}
