import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：观察卡片的表面颜色、阴影、轮廓和外边距。它把内容放到 Material 表面，并能为整张卡片提供语义容器。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Card卡片/card_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Card',
    home: CardTeachingDemo(),
  ),
);

const cardDescription = '观察卡片的表面颜色、阴影、轮廓和外边距。它把内容放到 Material 表面，并能为整张卡片提供语义容器。';

class CardTeachingDemo extends StatelessWidget {
  const CardTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Card'),
        description: cardDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Card(
            key: const ValueKey('card-example'), // 组件身份。
            color: colors.surfaceContainerHigh, // 卡片的表面底色。
            shadowColor: colors.shadow, // 投影的颜色。
            surfaceTintColor: colors.surfaceTint, // 随海拔叠加的表面色调。
            elevation: scale.radius(4), // 海拔影响阴影和表面色调。
            shape: RoundedRectangleBorder(
              // 卡片外轮廓与可选边框。
              borderRadius: BorderRadius.circular(scale.radius(16)),
              side: BorderSide(
                color: colors.outline,
              ),
            ),
            borderOnForeground: true, // 在卡片内容之前绘制轮廓边框。
            margin: EdgeInsets.all(scale.radius(12)), // 卡片与邻近组件之间的外边距。
            clipBehavior: Clip.antiAlias, // 裁切越过卡片轮廓的子内容。
            semanticContainer: true, // 将卡片内内容组合为一个无障碍语义容器。
            child: SizedBox(
              // 卡片承载的子组件。
              width: scale.width(184),
              height: scale.height(92),
              child: Center(
                child: Text(
                  'Aa',
                  style: AppTextStyles.sized(
                    fontSize: scale.font(30),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
