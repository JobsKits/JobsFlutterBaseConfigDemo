import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：从列表顶部向下拖动出现刷新指示器。一次刷新只替换预先定义的本地内容，异步回调结束后自动隐藏指示器。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@RefreshIndicator原生下拉刷新/refresh_indicator_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'RefreshIndicator',
    home: RefreshIndicatorTeachingDemo(),
  ),
);

const refreshIndicatorDescription =
    '从列表顶部向下拖动出现刷新指示器。一次刷新只替换预先定义的本地内容，异步回调结束后自动隐藏指示器。';

class RefreshIndicatorTeachingDemo extends StatefulWidget {
  const RefreshIndicatorTeachingDemo({super.key});

  @override
  State<RefreshIndicatorTeachingDemo> createState() =>
      _RefreshIndicatorTeachingDemoState();
}

class _RefreshIndicatorTeachingDemoState
    extends State<RefreshIndicatorTeachingDemo> {
  List<String> values = const ['A', 'B', 'C'];

  Future<void> refresh() async {
    await Future<void>.delayed(
      const Duration(
        milliseconds: 280,
      ),
    );
    if (!mounted) return;
    setState(() {
      values = values.first == 'A'
          ? const ['D', 'E', 'F']
          : const ['A', 'B', 'C'];
    });
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('RefreshIndicator'),
        description: refreshIndicatorDescription,
      ),
      body: SafeArea(
        // RefreshIndicator 监听下拉手势。onRefresh 返回的 Future 完成后，刷新指示才收起。
        child: RefreshIndicator(
          key: const ValueKey('refresh-indicator-example'), // 组件身份。
          displacement: scale.height(42), // 刷新停留时距离容器边缘的位移。
          edgeOffset: 0, // 指示器开始出现时相对于内容边缘的起点。
          onRefresh: refresh, // 返回的 Future 完成后隐藏刷新指示器。
          color: colors.primary, // 刷新进度图形的前景色。
          backgroundColor: colors.surfaceContainerHighest, // 圆形指示器的底色。
          notificationPredicate:
              defaultScrollNotificationPredicate, // 只响应当前最外层滚动视图。
          semanticsLabel: tr(context, '下拉刷新'), // 读屏名称。
          semanticsValue: null, // 可附加当前阶段的读屏信息。
          strokeWidth: scale.radius(3), // 刷新图形笔画的粗细。
          triggerMode: RefreshIndicatorTriggerMode.onEdge, // 仅在列表边缘起拖时触发。
          elevation: scale.radius(3), // 指示器上浮的海拔。
          child: ListView(
            // 能正常分发滚动通知的纵向子组件。
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(scale.radius(16)),
            children: [
              for (final item in values)
                Padding(
                  padding: EdgeInsets.all(scale.radius(12)),
                  child: Text(
                    item,
                    style: AppTextStyles.sized(
                      fontSize: scale.font(20),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
