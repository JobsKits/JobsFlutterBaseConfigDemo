import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@富文本／普通文本处理/Demo@富文本拼接封装/JobsRichText.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsRichText 如何将多段文字合成一行，为金额单独覆盖颜色和字重，并将整段落的排版交给同一控件。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@富文本封装用法/JobsRichText_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsRichText',
    home: JobsRichTextTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsRichText 如何将多段文字合成一行，为金额单独覆盖颜色和字重，并将整段落的排版交给同一控件。';

class JobsRichTextTeachingDemo extends StatelessWidget {
  const JobsRichTextTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsRichText'),
        description: demoDescription,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(scale.width(20)),
          child: JobsRichText(
            key: const ValueKey('amount'), // 标识富文本实例。
            segments: [
              const JR('Total  '),
              JR(
                '¥1,268.50',
                style: AppTextStyles.text(
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ], // 待拼接的文字片段，可对局部覆盖样式。
            baseStyle: AppTextStyles.text(
              color: colors.onSurface,
              fontSize: scale.font(20),
            ), // 整段共享的基础样式。
            textAlign: TextAlign.center, // 每一行的对齐方式。
            maxLines: 2, // 允许显示的最大行数。
            overflow: TextOverflow.ellipsis, // 超出可见范围时显示省略号。
            strutStyle: StrutStyle(
              fontSize: scale.font(20),
              height: 1.4,
            ), // 约束行盒的最小高度。
            textHeightBehavior: const TextHeightBehavior(), // 控制首尾行是否应用行高倍率。
            textWidthBasis: TextWidthBasis.parent, // 按父布局约束确定文本宽度。
            locale: Localizations.localeOf(context), // 字形选择与排版使用的语言地区。
            textScaler: MediaQuery.textScalerOf(context), // 保留系统辅助字号。
          ),
        ),
      ),
    );
  }
}
