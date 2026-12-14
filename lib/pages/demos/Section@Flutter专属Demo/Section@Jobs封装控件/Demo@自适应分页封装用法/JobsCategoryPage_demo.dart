import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@自适应分类分页/JobsCategoryPage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsCategoryPage 根据本地模型创建标签和相应内容，点击标签或横向滑动可切换页面。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@自适应分页封装用法/JobsCategoryPage_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsCategoryPage',
    home: JobsCategoryPageTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsCategoryPage 根据本地模型创建标签和相应内容，点击标签或横向滑动可切换页面。';

class JobsCategoryPageTeachingDemo extends StatelessWidget {
  const JobsCategoryPageTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    const samples = [
      ('Photos', 'Local photos'),
      ('Notes', 'Local notes'),
      ('Books', 'Local books'),
    ];
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsCategoryPage'),
        description: demoDescription,
      ),
      body: JobsCategoryPage(
        key: const ValueKey('categories'), // 标识标签分页实例。
        items: [
          for (final (title, content) in samples)
            ActivityBaseBean(
              title: title, // 标签栏标题。
              child: Center(
                child: Text(
                  content,
                  style: AppTextStyles.sized(
                    fontSize: scale.font(20),
                  ),
                ),
              ), // 标签对应的页面。
              show: true, // 数据模型可供调用方在传入前过滤。
            ),
        ], // 有序且非空的标签模型列表。
        initialIndex: 1, // 初次显示时选中的标签索引。
        selectedColor: colors.primary, // 当前标签的文字颜色。
        unselectedColor: colors.onSurfaceVariant, // 其余标签的文字颜色。
      ),
    );
  }
}
