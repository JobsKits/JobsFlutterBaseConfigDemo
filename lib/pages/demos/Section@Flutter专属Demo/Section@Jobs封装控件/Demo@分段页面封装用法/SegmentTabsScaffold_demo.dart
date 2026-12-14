import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@胶囊按钮切页/JobsSegmentTabs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 SegmentTabsScaffold 保存本地选项索引，调用方通过 bodyBuilder 布置分段栏与当前内容。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@分段页面封装用法/SegmentTabsScaffold_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'SegmentTabsScaffold',
    home: SegmentTabsScaffoldTeachingDemo(),
  ),
);

const demoDescription =
    '演示 SegmentTabsScaffold 保存本地选项索引，调用方通过 bodyBuilder 布置分段栏与当前内容。';

class SegmentTabsScaffoldTeachingDemo extends StatelessWidget {
  const SegmentTabsScaffoldTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return SegmentTabsScaffold(
      key: const ValueKey('local-tabs'), // 标识分段页面实例。
      title: 'SegmentTabsScaffold', // 导航栏标题。
      tabs: const ['Photos', 'Notes', 'Books'], // 分段标题，与页面内容一一对应。
      pages: [
        for (final label in const [
          'Local photos',
          'Local notes',
          'Local books',
        ])
          Center(
            child: Text(
              label,
              style: AppTextStyles.sized(
                fontSize: scale.font(20),
              ),
            ),
          ),
      ], // 各个分段对应的本地内容。
      initialIndex: 1, // 初次选中的索引。
      description: demoDescription, // 右上问号打开的当前教学说明。
      leading: Navigator.canPop(context)
          ? const BackButton()
          : const SizedBox.shrink(), // 主目录子路由返回，独立入口隐藏。
      bodyBuilder:
          (
            context,
            index,
            select,
            tabs,
            pages,
          ) => Column(
            children: [
              SegmentBar(
                items: tabs,
                currentIndex: index,
                onTap: select,
              ),
              Expanded(
                child: pages[index],
              ),
            ],
          ), // 组合选择栏与内容，并把选中事件交给分段容器。
    );
  }
}
