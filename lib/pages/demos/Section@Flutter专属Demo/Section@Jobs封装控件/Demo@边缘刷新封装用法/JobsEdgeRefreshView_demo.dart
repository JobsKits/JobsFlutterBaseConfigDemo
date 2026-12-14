import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsEdgeRefreshView 监听滚动首尾的过拉手势，越过阈值后通过控制器执行本地动作并报告状态。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@边缘刷新封装用法/JobsEdgeRefreshView_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsEdgeRefreshView',
    home: JobsEdgeRefreshViewTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsEdgeRefreshView 监听滚动首尾的过拉手势，越过阈值后通过控制器执行本地动作并报告状态。';

class JobsEdgeRefreshViewTeachingDemo extends StatefulWidget {
  const JobsEdgeRefreshViewTeachingDemo({super.key});

  @override
  State<JobsEdgeRefreshViewTeachingDemo> createState() =>
      _JobsEdgeRefreshViewTeachingDemoState();
}

class _JobsEdgeRefreshViewTeachingDemoState
    extends State<JobsEdgeRefreshViewTeachingDemo> {
  late final _controller = JobsEdgeRefreshController(
    onTrigger: (edge) async {
      setState(() {
        if (edge == JobsRefreshEdge.leading) {
          _refreshes++;
        } else {
          _loads++;
        }
      });
    }, // 根据触发边更新相应的本地计数。
    threshold: 64.dh, // 松手后可触发任务的拉动距离。
    historyKey: null, // 只在内存记录完成时间。
    refreshEdge: JobsRefreshEdge.leading, // 赋予首端刷新语义。
    completionDuration: const Duration(
      milliseconds: 350,
    ), // 完成状态留在屏幕上的时间。
    now: null, // 使用当前时间作为完成时间。
  );
  int _refreshes = 0;
  int _loads = 0;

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
        title: const Text('JobsEdgeRefreshView'),
        description: demoDescription,
      ),
      body: JobsEdgeRefreshView(
        key: const ValueKey('edge-refresh'), // 标识边缘刷新实例。
        axis: Axis.vertical, // 监听手势的滚动主轴。
        controller: _controller, // 持有阈值、触发回调和进行状态。
        indicatorBuilder: (context, controller) => JobsRefreshIndicator(
          controller: controller,
          axis: Axis.vertical,
        ), // 根据控制器状态构建反馈。
        leadingEnabled: true, // 开启首端手势。
        trailingEnabled: true, // 开启末端手势。
        onFeedback: null, // 可接收开始、成功和失败反馈。
        indicatorExtent: scale.height(78), // 拉动与运行时指示区的参考尺寸。
        child: ListView(
          physics: JobsRefreshScrollPhysics(
            parent: const AlwaysScrollableScrollPhysics(),
            maxOverscroll: scale.height(108),
          ),
          children: [
            for (final item in const ['Photos', 'Notes', 'Books'])
              ListTile(
                title: Text(
                  item,
                  style: AppTextStyles.sized(
                    fontSize: scale.font(16),
                  ),
                ),
                trailing: Text(
                  '$_refreshes · $_loads',
                  style: AppTextStyles.sized(
                    fontSize: scale.font(14),
                  ),
                ),
              ),
          ],
        ), // 可滚动的本地内容。
      ),
    );
  }
}
