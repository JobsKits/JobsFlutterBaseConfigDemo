import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击或长按富文本中的不同片段，观察事件、背景变化、复制和自动换行。
// 独立运行：flutter run -t "lib/pages/demos/Section@Label/Demo@交互富文本/交互富文本.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: InteractiveTextDemo(),
    title: '交互富文本',
  ),
);

const demoDescription = '点击或长按富文本中的不同片段，观察事件、背景变化、复制和自动换行。';

class InteractiveTextDemo extends StatefulWidget {
  const InteractiveTextDemo({super.key});
  @override
  State<InteractiveTextDemo> createState() => _InteractiveTextState();
}

class _InteractiveTextState extends State<InteractiveTextDemo> {
  late final tap = TapGestureRecognizer()
    ..onTap = () {
      setState(() => count++);
    };
  int count = 0;
  bool large = false;
  final highlighted = [false, false];
  Widget interactiveLabel(int index) => Padding(
    padding: EdgeInsets.symmetric(
      vertical: 10.dh,
    ),
    child: RawGestureDetector(
      gestures: {
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              TapGestureRecognizer.new,
              (recognizer) => recognizer.onTap = () {
                setState(() => count++);
                HapticFeedback.lightImpact();
              },
            ),
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(
                duration: const Duration(
                  milliseconds: 450,
                ),
              ),
              (recognizer) => recognizer.onLongPress = () {
                setState(() => highlighted[index] = !highlighted[index]);
                HapticFeedback.mediumImpact();
              },
            ),
      },
      child: Container(
        key: ValueKey('interactive-label-$index'),
        padding: EdgeInsets.symmetric(
          vertical: 6.dh,
          horizontal: 12.dw,
        ),
        constraints: BoxConstraints(
          minHeight: 44.dh,
        ),
        decoration: DemoDecorations.withCorners(
          color: highlighted[index]
              ? Theme.of(context).colorScheme.tertiaryContainer
              : Theme.of(context).colorScheme.primaryContainer,
          corners: index == 0
              ? BorderRadius.only(
                  topLeft: Radius.circular(12.dr),
                  bottomRight: Radius.circular(12.dr),
                )
              : BorderRadius.circular(10.dr),
        ),
        child: Text(
          'Jobs • ${uiTr(context, '长按切换背景')}',
          textAlign: TextAlign.center,
          style: AppTextStyles.colored(
            color: highlighted[index]
                ? Theme.of(context).colorScheme.onTertiaryContainer
                : Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    ),
  );
  @override
  void dispose() {
    tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '交互富文本')),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
      children: [
        interactiveLabel(0),
        interactiveLabel(1),
        SelectableText.rich(
          TextSpan(
            style: Theme.of(context).textTheme.bodyLarge,
            children: [
              const TextSpan(
                text: 'Flutter / ',
              ),
              TextSpan(
                text: 'Jobs',
                recognizer: tap,
                style: AppTextStyles.text(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: large
                      ? JobsDemoScale.of(context).font(32)
                      : JobsDemoScale.of(context).font(20),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const TextSpan(
                text: ' / Dart',
              ),
            ],
          ),
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(16),
        ),
        Text('${uiTr(context, '原始事件')}: $count'),
        SwitchListTile(
          title: Text(uiTr(context, '字号')),
          value: large,
          onChanged: (v) => setState(() => large = v),
        ),
        for (final text in [
          'Flutter framework and native platform integration',
          'Dart • Futures • Streams • Isolates',
          'UIKit / SwiftUI / Material',
        ])
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: JobsDemoScale.of(context).height(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: JobsDemoScale.of(context).height(6),
                  ),
                  child: Text(
                    '•',
                    style: AppTextStyles.colored(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                SizedBox(
                  width: JobsDemoScale.of(context).width(12),
                ),
                Expanded(
                  child: Text(text),
                ),
              ],
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: JobsDemoScale.of(context).height(6),
              ),
              child: Image.asset(
                JobsIconfontAsset.logo.localPath,
                width: JobsDemoScale.of(context).width(12),
                height: JobsDemoScale.of(context).height(12),
              ),
            ),
            SizedBox(
              width: JobsDemoScale.of(context).width(6),
            ),
            Expanded(
              child: Text(
                'Flutter • UIKit • SwiftUI • Dart • ${uiTr(context, '自动换行')} • ${uiTr(context, '内容')}',
              ),
            ),
          ],
        ),
        const Divider(),
        InkWell(
          onTap: () {
            setState(() => count++);
          },
          onLongPress: () {
            Clipboard.setData(
              const ClipboardData(
                text: 'Flutter / Jobs / Dart',
              ),
            );
            uiNotice(context, '已复制');
          },
          child: Padding(
            padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
            child: Text(
              'Jobs • ${uiTr(context, '复制')}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
      ],
    ),
  );
}
