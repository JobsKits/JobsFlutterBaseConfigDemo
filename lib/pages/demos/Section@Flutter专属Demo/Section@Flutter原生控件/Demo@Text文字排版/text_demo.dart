import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：用一段本地样文观察行高、对齐、换行和省略处理。拖动选择文字可查看选区颜色，系统字号缩放继续生效。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Text文字排版/text_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Text',
    home: TextTeachingDemo(),
  ),
);

const textDescription = '用一段本地样文观察行高、对齐、换行和省略处理。拖动选择文字可查看选区颜色，系统字号缩放继续生效。';

class TextTeachingDemo extends StatelessWidget {
  const TextTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Text'),
        description: textDescription,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: scale.width(232),
            child: SelectionArea(
              child: Text(
                'Flutter widgets compose layouts, interactions, and text.', // 本地纯文本。
                key: const ValueKey('text-example'), // 组件身份。
                style: AppTextStyles.text(
                  // 字号、字重和字色。
                  fontSize: scale.font(22),
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
                strutStyle: StrutStyle(
                  fontSize: scale.font(22),
                  height: 1.3,
                ), // 每行的最小度量。
                textAlign: TextAlign.start, // 文本在水平空间内的对齐方向。
                textDirection: Directionality.of(context), // 逻辑文本方向。
                locale: Localizations.localeOf(context), // 区域信息影响文字渲染和字体匹配。
                softWrap: true, // 在允许的位置自动换行。
                overflow: TextOverflow.ellipsis, // 溢出时以省略号结束。
                // textScaleFactor 已弃用，应传入 textScaler。
                textScaler: MediaQuery.textScalerOf(context), // 保留系统无障碍字号设置。
                maxLines: 2, // 最多绘制两行。
                semanticsLabel: 'Flutter widgets compose layouts, interactions, and text.', // 读屏文本。
                semanticsIdentifier: 'native-text-sample', // 无障碍节点的稳定标识。
                textWidthBasis: TextWidthBasis.parent, // 按父组件宽度决定段落宽度。
                textHeightBehavior: const TextHeightBehavior(
                  // 首尾行是否也应用指定行高。
                  applyHeightToFirstAscent: true,
                  applyHeightToLastDescent: true,
                ),
                hyphens: Hyphens.manual, // 按文本中的手动断字符处理断字。
                selectionColor: colors.primary.withValues(
                  alpha: 0.28,
                ), // 选中文本的背景色。
              ),
            ),
          ),
        ),
      ),
    );
  }
}
