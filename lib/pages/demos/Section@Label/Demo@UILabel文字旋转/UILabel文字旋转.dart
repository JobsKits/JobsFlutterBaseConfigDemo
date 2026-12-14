import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：将预览框内的标签朝左旋转 90°，保持外层卡片布局不变。
// 独立运行：flutter run -t "lib/pages/demos/Section@Label/Demo@UILabel文字旋转/UILabel文字旋转.dart"

void main() {
  registerLabelRotationStrings();
  runApp(
    const JobsDemoApp(
      home: LabelRotationDemo(),
    ),
  );
}

const labelRotationTitle = 'UILabel 文字旋转';
const labelRotationDescription = '将预览框内的标签朝左旋转 90°，保持外层卡片布局不变。';

void registerLabelRotationStrings() {
  JobsDemoStrings.registerTranslations({
    labelRotationTitle: [
      labelRotationTitle,
      'UILabel 文字旋轉',
      'UILabel ཡི་གེ་འཁོར་བ།',
      'UILabel text rotation',
      'UILabel テキスト回転',
      'Rotation de texte UILabel',
      'Rotación de texto UILabel',
      'UILabel-Textdrehung',
      'Поворот текста UILabel',
      'UILabel 텍스트 회전',
    ],
    '输入的内容': [
      '输入的内容',
      '輸入的內容',
      'ནང་འཇུག་བྱས་པ།',
      'Entered text',
      '入力した内容',
      'Texte saisi',
      'Texto introducido',
      'Eingegebener Text',
      'Введённый текст',
      '입력한 내용',
    ],
    '文字方向：朝左': [
      '文字方向：朝左',
      '文字方向：朝左',
      'ཡི་གེའི་ཁ་ཕྱོགས། གཡོན།',
      'Text direction: left',
      '文字の向き：左',
      'Orientation du texte : gauche',
      'Orientación del texto: izquierda',
      'Textrichtung: links',
      'Направление текста: влево',
      '텍스트 방향: 왼쪽',
    ],
  });
}

class LabelRotationDemo extends StatelessWidget {
  const LabelRotationDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final background = JobsDemoColors.homeBackground(context);
    final blue = dark ? const Color(0xFF66B0FF) : const Color(0xFF0063C7);
    return Scaffold(
      backgroundColor: background,
      appBar: JobsDemoAppBar(
        title: Text(tr(context, labelRotationTitle)),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            demoScale.width(24),
            demoScale.height(36),
            demoScale.width(24),
            demoScale.height(16),
          ),
          children: [
            Container(
              height: demoScale.height(260),
              alignment: Alignment.center,
              decoration: DemoDecorations.outline(
                color: background,
                radius: demoScale.radius(10),
                stroke: theme.colorScheme.outlineVariant,
              ),
              child: RotatedBox(
                key: const ValueKey('label-rotation-preview'),
                quarterTurns: -1,
                child: Container(
                  constraints: BoxConstraints.tightFor(
                    width: demoScale.width(160),
                    height: demoScale.height(160),
                  ),
                  alignment: Alignment.center,
                  padding: EdgeInsets.all(demoScale.radius(8)),
                  decoration: DemoDecorations.outline(
                    color: blue.withValues(
                      alpha: .10,
                    ),
                    radius: demoScale.radius(12),
                    stroke: blue.withValues(
                      alpha: .25,
                    ),
                  ),
                  child: Text(
                    tr(context, '输入的内容'),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.text(
                      color: blue,
                      fontSize: demoScale.font(22),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: demoScale.height(14),
            ),
            Text(
              tr(context, '文字方向：朝左'),
              textAlign: TextAlign.center,
              style: AppTextStyles.text(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: demoScale.font(13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
