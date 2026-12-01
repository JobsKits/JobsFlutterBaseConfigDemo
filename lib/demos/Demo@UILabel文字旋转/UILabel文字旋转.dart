// 独立运行：flutter run -t "lib/demos/Demo@UILabel文字旋转/UILabel文字旋转.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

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

void main() {
  registerLabelRotationStrings();
  runApp(const JobsDemoApp(home: LabelRotationDemo()));
}

class LabelRotationDemo extends StatelessWidget {
  const LabelRotationDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final background = JobsDemoColors.homeBackground(context);
    final blue = dark ? const Color(0xFF66B0FF) : const Color(0xFF0063C7);
    return Scaffold(
      backgroundColor: background,
      appBar: JobsDemoAppBar(title: Text(tr(context, labelRotationTitle))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 16),
          children: [
            Container(
              height: 260,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: RotatedBox(
                key: const ValueKey('label-rotation-preview'),
                quarterTurns: -1,
                child: Container(
                  constraints: const BoxConstraints.tightFor(
                    width: 160,
                    height: 160,
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: blue.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: blue.withValues(alpha: .25)),
                  ),
                  child: Text(
                    tr(context, '输入的内容'),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: blue,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              tr(context, '文字方向：朝左'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
