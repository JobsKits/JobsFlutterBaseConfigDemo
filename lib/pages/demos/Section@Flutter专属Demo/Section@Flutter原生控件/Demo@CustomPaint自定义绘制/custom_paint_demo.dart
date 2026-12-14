import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

part '自定义绘制文案.dart';

// 作用：CustomPaint 是决定画布尺寸与绘制顺序的 Widget。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CustomPaint自定义绘制/custom_paint_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CustomPaint',
    home: CustomPaintTeachingDemo(),
  ),
);

const customPaintDescription =
    'CustomPaint 是决定画布尺寸与绘制顺序的 Widget。CustomPainter 是实现 paint() 的绘制委托。切换进度线的绘制层和子组件，拖动滑块观察尺寸与重绘。';
const _paintWidgetSummary =
    '安排画布尺寸与绘制顺序。先画 painter，再画 child，最后画 foregroundPainter。';
const _painterSummary =
    '在 paint() 中定义画法。repaint 监听进度，shouldRepaint() 比较新旧绘制委托。';

class CustomPaintTeachingDemo extends StatefulWidget {
  const CustomPaintTeachingDemo({super.key});

  @override
  State<CustomPaintTeachingDemo> createState() =>
      _CustomPaintTeachingDemoState();
}

class _CustomPaintTeachingDemoState extends State<CustomPaintTeachingDemo> {
  final _progress = ValueNotifier<double>(.72);
  bool _foreground = false;
  bool _showChild = true;

  @override
  void initState() {
    super.initState();
    _registerCustomPaintStrings();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final heading = theme.textTheme.titleMedium;
    final painter = _ProgressPainter(
      progress: _progress,
      trackColor: colors.outlineVariant,
      lineColor: colors.primary,
      stroke: scale.radius(9),
    );

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CustomPaint'),
        description: customPaintDescription,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.all(scale.radius(16)),
          children: [
            Text(
              'CustomPaint',
              style: heading,
            ),
            Text(tr(context, _paintWidgetSummary)),
            SizedBox(
              height: scale.height(10),
            ),
            Text(
              'CustomPainter',
              style: heading,
            ),
            Text(tr(context, _painterSummary)),
            SizedBox(
              height: scale.height(16),
            ),
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: scale.width(380),
                ),
                child: RepaintBoundary(
                  key: const ValueKey('custom-paint-preview'),
                  child: DecoratedBox(
                    decoration: DemoDecorations.rounded(
                      color: colors.surfaceContainer,
                      radius: scale.radius(14),
                    ),
                    // CustomPaint 把画布和可用尺寸交给画笔。painter 在子组件下绘制，foregroundPainter 在上方绘制。
                    child: CustomPaint(
                      key: const ValueKey('custom-paint-example'), // 保持画布节点身份。
                      painter: _foreground ? null : painter, // 在 child 之前绘制。
                      foregroundPainter: _foreground
                          ? painter
                          : null, // 在 child 之后绘制。
                      size: Size(
                        scale.width(380),
                        scale.height(120),
                      ), // 无 child 时的期望尺寸，受父约束限制。
                      isComplex: false, // 简单双线，无需提示这是复杂绘制。
                      willChange: true, // 可连续拖动的绘制，提示合成器减少栅格缓存。
                      child: _showChild
                          ? SizedBox(
                              // 有 child 时用它的尺寸，先后两层仍由 CustomPaint 安排。
                              width: double.infinity,
                              height: scale.height(166),
                              child: Center(
                                child: Container(
                                  width: scale.width(116),
                                  height: scale.height(72),
                                  alignment: Alignment.center,
                                  decoration: DemoDecorations.rounded(
                                    color: colors.tertiaryContainer,
                                    radius: scale.radius(10),
                                  ),
                                  child: Text(
                                    'child',
                                    style: heading?.copyWith(
                                      color: colors.onTertiaryContainer,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: scale.height(14),
            ),
            Wrap(
              spacing: scale.width(8),
              children: [
                ChoiceChip(
                  key: const ValueKey('paint-background'),
                  label: Text(tr(context, '背景绘制')),
                  selected: !_foreground,
                  onSelected: (_) => setState(() => _foreground = false),
                ),
                ChoiceChip(
                  key: const ValueKey('paint-foreground'),
                  label: Text(tr(context, '前景绘制')),
                  selected: _foreground,
                  onSelected: (_) => setState(() => _foreground = true),
                ),
              ],
            ),
            SwitchListTile(
              key: const ValueKey('paint-show-child'),
              contentPadding: EdgeInsets.zero,
              title: Text(tr(context, '显示 child')),
              value: _showChild,
              onChanged: (value) => setState(() => _showChild = value),
            ),
            ValueListenableBuilder<double>(
              valueListenable: _progress,
              builder:
                  (
                    context,
                    value,
                    _,
                  ) {
                    final percent = '${(value * 100).round()}%';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${tr(context, '绘制进度')} · $percent'),
                        Slider(
                          key: const ValueKey('paint-progress'),
                          value: value,
                          label: percent,
                          semanticFormatterCallback: (value) =>
                              '${tr(context, '绘制进度')} ${(value * 100).round()}%',
                          // 通知 painter 重画。只有这个控制区重新构建。
                          onChanged: (value) => _progress.value = value,
                        ),
                      ],
                    );
                  },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  const _ProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.lineColor,
    required this.stroke,
  }) : super(
         repaint: progress,
       ); // Listenable 更新可直接触发绘制。

  final ValueListenable<double> progress;
  final Color trackColor;
  final Color lineColor;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    // size 是已经布局完成的真实画布尺寸，Canvas 原点在左上角。
    final start = Offset(
      size.width * .09,
      size.height * .63,
    );
    final end = Offset(
      size.width * .91,
      start.dy,
    );
    final line = Paint()
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawLine(start, end, line);
    if (progress.value > 0) {
      canvas.drawLine(
        start,
        Offset.lerp(start, end, progress.value)!,
        line..color = lineColor,
      );
    }
  }

  @override
  bool shouldRepaint(_ProgressPainter oldDelegate) {
    // 替换委托时比较配置。滑块更新由 repaint 通知，主题变化通过配色差异触发。
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.stroke != stroke;
  }
}
