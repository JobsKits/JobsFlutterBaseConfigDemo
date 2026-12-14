import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：观察订阅的流数据到达时界面如何更新，以及流的生命周期。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@流式数据监听/StreamControllerDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '流式数据监听',
);

const demoDescription = '观察订阅的流数据到达时界面如何更新，以及流的生命周期。';

void legacyOriginalMain() {
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return LegacyAppBoundary(
      app: MaterialApp(
        title: 'Headline Demo',
        theme: ThemeData(
          textTheme: TextTheme(
            headlineMedium: AppTextStyles.text(
              fontSize: demoScale.font(24.0),
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        home: const StreamDemo(),
      ),
    );
  }
}

class StreamDemo extends StatefulWidget {
  const StreamDemo({super.key});

  @override
  State<StreamDemo> createState() => _StreamDemoState();
}

class _StreamDemoState extends State<StreamDemo> {
  final StreamController<int> _controller = StreamController<int>();

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Stream Demo'),
      ),
      body: Center(
        // StreamBuilder 订阅 stream，每收到新事件就把最新快照交给 builder。
        child: StreamBuilder<int>(
          stream: _controller.stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return LegacyText('Error: ${snapshot.error}');
            }
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }
            return LegacyText(
              'Count: ${snapshot.data}',
              style: Theme.of(context).textTheme.headlineMedium,
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _controller.sink.add(1);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => const StreamDemo();
