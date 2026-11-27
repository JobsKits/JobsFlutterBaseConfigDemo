// 独立运行：flutter run -t "lib/demos/Demo@图文排版封装用法/JobsBtnLabel_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/utils/JobsBtnImageSpec.dart';
import 'package:material_ui/material_ui.dart';

const demoDescription = '演示 JobsBtnLabel 用同一配置模型布置本地图标与标题，适合放于需要自定义点击行为的按钮内部。';

void main() => runApp(
  const JobsDemoApp(title: 'JobsBtnLabel', home: JobsBtnLabelTeachingDemo()),
);

class JobsBtnLabelTeachingDemo extends StatelessWidget {
  const JobsBtnLabelTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsBtnLabel'),
        description: demoDescription,
      ),
      body: Center(
        child: JobsBtnLabel(
          key: const ValueKey('direction-label'), // 标识图文组合实例。
          label: Text(
            'Direction',
            style: TextStyle(fontSize: scale.font(18)),
          ), // 图标旁显示的内容。
          cfg: JobsBtnLabelConfig(
            icon: JobsBtnImageSpecSource.icon(
              Icons.explore_outlined,
              color: colors.primary,
            ), // 本地 IconData 图标源与主题颜色。
            spec: JobsBtnImageSpec(
              width: scale.width(28), // 图标参考宽度。
              height: scale.height(28), // 图标参考高度。
              padding: EdgeInsets.zero, // 图标自身的内边距。
              fit: BoxFit.contain, // 图片型图标的适配策略。
            ), // 图标尺寸与适配。
            position: JobsIconPosition.left, // 图标相对文字的位置。
            spacing: scale.width(8), // 图标与文字的间距。
            contentPadding: EdgeInsets.all(scale.width(12)), // 整组图文外侧内边距。
            mainAxisAlignment: MainAxisAlignment.center, // 主轴对齐方式。
            crossAxisAlignment: CrossAxisAlignment.center, // 交叉轴对齐方式。
            minWidth: scale.width(140), // 组合最小宽度。
            minHeight: scale.height(48), // 组合最小高度。
            expandText: true, // 允许文字在布局约束内弹性占位。
          ), // 图源、位置、约束与排版配置。
        ),
      ),
    );
  }
}
