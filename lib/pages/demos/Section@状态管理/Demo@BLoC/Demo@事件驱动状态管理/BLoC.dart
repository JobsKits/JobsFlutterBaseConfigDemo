import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
// main.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobs_runners/jobs_runners.dart'; // 公共测试器路径
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@BLoC/Demo@事件驱动状态管理/CounterBloc.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@BLoC/Demo@事件驱动状态管理/CounterEvent.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@状态管理/Demo@BLoC/Demo@事件驱动状态管理/CounterState.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：向 BLoC 发送计数事件，观察事件处理产生的新状态及其渲染。
// 独立运行：flutter run -t "lib/pages/demos/Section@状态管理/Demo@BLoC/Demo@事件驱动状态管理/BLoC.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '事件驱动状态管理',
);

const demoDescription = '向 BLoC 发送计数事件，观察事件处理产生的新状态及其渲染。';

// 演示了如何使用flutter_bloc库，实现一个计数器的功能。
void legacyOriginalMain() {
  legacyCaptureApp(
    JobsMaterialRunner.builder(
      title: 'Flutter Bloc Demo',
      builder: (ctx) {
        return BlocProvider(
          create: (_) => CounterBloc(),
          child: const CounterPage(),
        );
      },
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: MaterialApp(
        title: 'Flutter Bloc Demo',
        home: BlocProvider(
          create: (context) => CounterBloc(),
          child: const CounterPage(),
        ),
      ),
    );
  }
}

class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Flutter Bloc Demo'),
      ),
      body: Center(
        // BlocBuilder 将当前 BLoC 状态交给 builder，状态变化时更新这个区域。
        child: BlocBuilder<CounterBloc, CounterState>(
          builder: (context, state) {
            return LegacyText(
              'Counter Value: ${state.counter}',
              style: AppTextStyles.sized(
                fontSize: demoScale.font(24.0),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<CounterBloc>().add(IncrementCounter());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => BlocProvider(
  create: (_) => CounterBloc(),
  child: const CounterPage(),
);
