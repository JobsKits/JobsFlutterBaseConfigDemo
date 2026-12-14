import 'package:jobs_flutter_base_config/commons/demo.dart';
import '../../../demo_hub/ui_parity_strings.dart';

// 作用：操作带挖孔的遮罩，观察高亮区域、遮罩路径与底层视图的叠放。
// 独立运行：flutter run -t "lib/pages/demos/Section@炫技特效/Demo@镂空遮罩/镂空遮罩.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: CutoutMaskDemo(),
    title: '镂空遮罩',
  ),
);

const demoDescription = '操作带挖孔的遮罩，观察高亮区域、遮罩路径与底层视图的叠放。';

class CutoutMaskDemo extends StatefulWidget {
  const CutoutMaskDemo({super.key});
  @override
  State<CutoutMaskDemo> createState() => _CutoutState();
}

class _CutoutState extends State<CutoutMaskDemo> {
  Offset position = const Offset(.5, .5);
  double radius = 70;
  bool circle = true;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '镂空遮罩')),
    ),
    body: Column(
      children: [
        Slider(
          value: radius,
          min: 20,
          max: 140,
          onChanged: (v) => setState(() => radius = v),
        ),
        SwitchListTile(
          title: Text(uiTr(context, '角度')),
          value: circle,
          onChanged: (v) => setState(() => circle = v),
        ),
        Expanded(
          // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
          child: LayoutBuilder(
            builder: (context, c) => GestureDetector(
              onPanDown: (e) => setState(
                () => position = Offset(
                  e.localPosition.dx / c.maxWidth,
                  e.localPosition.dy / c.maxHeight,
                ),
              ),
              onPanUpdate: (e) => setState(
                () => position = Offset(
                  e.localPosition.dx / c.maxWidth,
                  e.localPosition.dy / c.maxHeight,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const Image(
                    image: AppImages.flower,
                    fit: BoxFit.cover,
                  ),
                  CustomPaint(
                    painter: _MaskPainter(
                      position,
                      radius,
                      circle,
                      Theme.of(context).colorScheme.surface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _MaskPainter extends CustomPainter {
  _MaskPainter(
    this.position,
    this.radius,
    this.circle,
    this.color,
  );
  final Offset position;
  final double radius;
  final bool circle;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      position.dx * size.width,
      position.dy * size.height,
    );
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    if (circle) {
      path.addOval(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
      );
    } else {
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center,
            width: radius * 2,
            height: radius * 1.4,
          ),
          Radius.circular(16.dr),
        ),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(
          alpha: .94,
        ),
    );
  }

  @override
  bool shouldRepaint(_MaskPainter old) => true;
}
