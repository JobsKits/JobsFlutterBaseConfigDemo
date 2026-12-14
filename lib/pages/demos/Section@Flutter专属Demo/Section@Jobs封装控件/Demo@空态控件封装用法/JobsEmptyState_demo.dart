import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsEmptyState 提供空态标题、提示语和重载动作。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@空态控件封装用法/JobsEmptyState_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsEmptyState',
    home: JobsEmptyStateTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsEmptyState 提供空态标题、提示语和重载动作。示例始终使用空的本地数据集，点击按钮可观察回调次数。';

class JobsEmptyStateTeachingDemo extends StatefulWidget {
  const JobsEmptyStateTeachingDemo({super.key});

  @override
  State<JobsEmptyStateTeachingDemo> createState() =>
      _JobsEmptyStateTeachingDemoState();
}

class _JobsEmptyStateTeachingDemoState
    extends State<JobsEmptyStateTeachingDemo> {
  int _reloads = 0;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsEmptyState'),
        description: demoDescription,
      ),
      body: JobsEmptyState(
        key: const ValueKey('empty-photos'), // 标识空态实例。
        title: 'No photos', // 空态主标题。
        message: 'Reloads: $_reloads', // 可选说明文字，展示本地重试次数。
        action: Text(
          'Reload',
          style: AppTextStyles.sized(
            fontSize: scale.font(14),
          ),
        ), // 重试按钮的自定义内容。
        onReload: () => setState(() => _reloads++), // 重试动作，本例只更新本地计数。
      ),
    );
  }
}
