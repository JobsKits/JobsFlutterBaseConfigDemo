import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsRefreshIndicator 根据控制器显示正在刷新、结束和历史时间文本。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@刷新提示封装用法/JobsRefreshIndicator_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsRefreshIndicator',
    home: JobsRefreshIndicatorTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsRefreshIndicator 根据控制器显示正在刷新、结束和历史时间文本。点击按钮触发一项短暂的本地任务。';

class JobsRefreshIndicatorTeachingDemo extends StatefulWidget {
  const JobsRefreshIndicatorTeachingDemo({super.key});

  @override
  State<JobsRefreshIndicatorTeachingDemo> createState() =>
      _JobsRefreshIndicatorTeachingDemoState();
}

class _JobsRefreshIndicatorTeachingDemoState
    extends State<JobsRefreshIndicatorTeachingDemo> {
  final _controller = JobsEdgeRefreshController(
    onTrigger: (_) => Future<void>.delayed(
      const Duration(
        milliseconds: 450,
      ),
    ),
    completionDuration: const Duration(
      milliseconds: 700,
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsRefreshIndicator'),
        description: demoDescription,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: scale.height(96),
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => JobsRefreshIndicator(
                  key: const ValueKey('refresh-feedback'), // 标识刷新提示实例。
                  controller: _controller, // 提供当前刷新阶段、结果及完成时间。
                  axis: Axis.vertical, // 控制文字排列与箭头方向。
                  animation: null, // 可选的自定义图标或动画，留空用内置效果。
                ),
              ),
            ),
            FilledButton(
              onPressed: () => _controller.run(JobsRefreshEdge.leading),
              child: Text(
                tr(context, '下拉刷新'),
                style: AppTextStyles.sized(
                  fontSize: scale.font(15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
