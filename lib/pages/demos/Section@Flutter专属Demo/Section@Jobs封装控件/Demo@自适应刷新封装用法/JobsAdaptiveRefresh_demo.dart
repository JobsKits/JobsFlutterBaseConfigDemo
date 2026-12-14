import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsAdaptiveRefresh 为本地列表增加首端刷新与末端追加，并使用当前工程的全局刷新样式。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@自适应刷新封装用法/JobsAdaptiveRefresh_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsAdaptiveRefresh',
    home: JobsAdaptiveRefreshTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsAdaptiveRefresh 为本地列表增加首端刷新与末端追加，并使用当前工程的全局刷新样式。';

class JobsAdaptiveRefreshTeachingDemo extends StatefulWidget {
  const JobsAdaptiveRefreshTeachingDemo({super.key});

  @override
  State<JobsAdaptiveRefreshTeachingDemo> createState() =>
      _JobsAdaptiveRefreshTeachingDemoState();
}

class _JobsAdaptiveRefreshTeachingDemoState
    extends State<JobsAdaptiveRefreshTeachingDemo> {
  static const _samples = ['Osaka', 'Seoul', 'Paris', 'Madrid', 'Berlin'];
  int _visible = 3;
  int _refreshes = 0;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsAdaptiveRefresh'),
        description: demoDescription,
      ),
      body: JobsAdaptiveRefresh(
        key: const ValueKey('adaptive-refresh'), // 标识刷新容器实例。
        onRefresh: () async {
          setState(() {
            _refreshes++;
            _visible = 3;
          });
        }, // 首端刷新时重置列表并更新本地序次。
        onLoadMore: () async =>
            setState(() => _visible = _samples.length), // 末端加载时显示余下的本地数据。
        axis: Axis.vertical, // 手势作用的滚动轴。
        hasMore: _visible < _samples.length, // 是否还有可追加的数据。
        reverseRoles: false, // 为 true 时交换首端和末端角色。
        historyKey: null, // 不跨启动保存刷新及加载时间。
        controller: null, // 省略时由控件创建并销毁控制器。
        indicatorBuilder: (context, controller) => JobsRefreshIndicator(
          controller: controller,
        ), // Jobs 样式指示器插槽。
        color: Theme.of(context).colorScheme.primary, // Flutter 样式刷新指示颜色。
        // 列表按需构建可见条目。itemCount 是数量，itemBuilder 按索引提供每行。
        child: ListView.builder(
          itemCount: _visible,
          itemBuilder: (context, index) => ListTile(
            title: Text(
              _samples[index],
              style: AppTextStyles.sized(
                fontSize: scale.font(16),
              ),
            ),
            trailing: Text(
              '#$_refreshes',
              style: AppTextStyles.sized(
                fontSize: scale.font(14),
              ),
            ),
          ),
        ), // 由刷新器包裹的可滚动内容。
      ),
    );
  }
}
