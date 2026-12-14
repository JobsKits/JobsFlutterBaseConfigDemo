import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/utils/extensions/onWidgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsStyled 为任意子控件统一设置尺寸、边距、装饰和裁切，容器的颜色取自应用主题。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@样式容器封装用法/JobsStyled_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsStyled',
    home: JobsStyledTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsStyled 为任意子控件统一设置尺寸、边距、装饰和裁切，容器的颜色取自应用主题。';

class JobsStyledTeachingDemo extends StatelessWidget {
  const JobsStyledTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsStyled'),
        description: demoDescription,
      ),
      body: Center(
        child: JobsStyled(
          key: const ValueKey('reading-card'), // 标识样式容器实例。
          padding: EdgeInsets.all(scale.width(12)), // 装饰内部与内容之间的空白。
          margin: EdgeInsets.all(scale.width(16)), // 容器外部的空白。
          decoration: DemoDecorations.rounded(
color: colors.primaryContainer,
radius: scale.radius(16),
), // 背景、边框、圆角等盒子装饰。
          clipContent: true, // 按装饰形状裁切溢出的子内容。
          width: scale.width(220), // 显式设置容器宽度。
          height: scale.height(110), // 显式设置容器高度。
          child: Center(
            child: Text(
              'Dart',
              style: AppTextStyles.text(
                fontSize: scale.font(20),
                color: colors.onPrimaryContainer,
              ),
            ),
          ), // 接受任意子控件。
        ),
      ),
    );
  }
}
