import 'dart:math' as math;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：对照中英文圆点列表的首行标记、换行缩进与段距。
// 独立运行：flutter run -t "lib/pages/demos/Section@Label/Demo@带小圆点文本及对齐/带小圆点文本及对齐.dart"

void main() {
  registerBulletTextStrings();
  runApp(
    const JobsDemoApp(
      home: BulletTextDemo(),
    ),
  );
}

const bulletTextTitle = '带小圆点文本及对齐';
const bulletTextDescription = '对照中英文圆点列表的首行标记、换行缩进与段距。';

void registerBulletTextStrings() {
  JobsDemoStrings.registerTranslations({
    bulletTextTitle: [
      bulletTextTitle,
      '帶小圓點文字及對齊',
      'ཚག་ཡོད་པའི་ཡི་གེ་སྒྲིག་པ།',
      'Bullet text and alignment',
      '箇条書きと配置',
      'Listes à puces et alignement',
      'Viñetas y alineación',
      'Aufzählung und Ausrichtung',
      'Маркеры и выравнивание',
      '글머리 기호와 정렬',
    ],
  });
}

class BulletTextDemo extends StatelessWidget {
  const BulletTextDemo({super.key});

  static const _chinese = [
    '我是中国人我是中国人我是中国人我是中国人我是中国人',
    '你是日本人你是日本人你是日本人你是日本人你是日本人',
  ];

  static const _english = [
    'Your deposit will be successfully credited to your wallet once the transaction completed.',
    'In case you meet any problem in deposit, please contact our CS.',
    'Additional information can be found on our website.',
  ];

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final red = dark ? const Color(0xFFFF453A) : const Color(0xFFFF3B30);
    final blue = dark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF);
    final textStyle = AppTextStyles.text(
      color: theme.colorScheme.onSurface,
      fontSize: demoScale.font(12),
    );
    return Scaffold(
      backgroundColor: JobsDemoColors.homeBackground(context),
      appBar: JobsDemoAppBar(
        title: Text(tr(context, bulletTextTitle)),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            demoScale.width(16),
            demoScale.height(28),
            demoScale.width(16),
            demoScale.height(16),
          ),
          children: [
            Center(
              child: SizedBox(
                width: demoScale.width(200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: const Color(0xFF5856D6).withValues(
                        alpha: .25,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: demoScale.height(9),
                        children: [
                          _BulletParagraph(
                            text: _chinese[0],
                            style: textStyle,
                            marker: Text(
                              '•',
                              style: textStyle.copyWith(
                                color: red,
                              ),
                            ),
                          ),
                          _BulletParagraph(
                            text: _chinese[1],
                            style: textStyle,
                            marker: Text(
                              '•',
                              style: textStyle.copyWith(
                                color: blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: demoScale.height(18),
                    ),
                    ColoredBox(
                      color: const Color(0xFF30B0C7).withValues(
                        alpha: .25,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: demoScale.height(9),
                        children: [
                          for (final line in _english)
                            _BulletParagraph(
                              text: line,
                              style: textStyle,
                              marker: SizedBox.square(
                                dimension: demoScale.radius(8),
                                child: DecoratedBox(
                                  decoration: DemoDecorations.circle(
                                    color: red,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BulletParagraph extends StatelessWidget {
  const _BulletParagraph({
    required this.text,
    required this.style,
    required this.marker,
  });

  final String text;
  final TextStyle style;
  final Widget marker;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final demoScale = JobsDemoScale.of(context);
      final markerWidth = demoScale.width(11);
      final painter =
          TextPainter(
            text: TextSpan(
              text: text,
              style: style,
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(
            maxWidth: math.max(
              0,
              bounds.maxWidth - markerWidth,
            ),
          );
      final end = painter
          .getLineBoundary(
            const TextPosition(
              offset: 0,
            ),
          )
          .end;
      painter.dispose();
      return Semantics(
        label: text,
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: markerWidth,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: marker,
                  ),
                ),
                Expanded(
                  child: Text(
                    text.substring(0, end),
                    style: style,
                  ),
                ),
              ],
            ),
            if (end < text.length)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: demoScale.width(18),
                ),
                child: Text(
                  text.substring(end).trimLeft(),
                  style: style,
                ),
              ),
          ],
        ),
      );
    },
  );
}
