import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:vibration/vibration.dart';
import 'dart:math';

// 作用：点击不同轮廓的按钮，体验自绘形状、点击区与按压反馈如何配合。
// 独立运行：flutter run -t "lib/pages/demos/Section@炫技特效/Demo@异形按钮/异形按钮.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: ShapeButtonsDemo(),
    title: '异形按钮',
  ),
);

const demoDescription = '点击不同轮廓的按钮，体验自绘形状、点击区与按压反馈如何配合。';

// 导入 dart:math 库

class ShapeButtonsDemo extends StatelessWidget {
  const ShapeButtonsDemo({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: const Text('异形按钮'),
    ),
    body: SingleChildScrollView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(16)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          CustomShapeButton(
            shape: Shape.triangle,
            onPressed: () {
              debugPrint('我是三角形按钮');
              Vibration.vibrate(
                duration: 200,
              );
            },
          ),
          SizedBox(
            height: JobsDemoScale.of(context).height(20),
          ),
          CustomShapeButton(
            shape: Shape.star,
            onPressed: () {
              debugPrint('我是五角星按钮');
              Vibration.vibrate(
                duration: 200,
              );
            },
          ),
          SizedBox(
            height: JobsDemoScale.of(context).height(20),
          ),
          CustomShapeButton(
            shape: Shape.parallelogram,
            onPressed: () {
              debugPrint('我是平行四边形按钮');
              Vibration.vibrate(
                duration: 200,
              );
            },
          ),
        ],
      ),
    ),
  );
}

enum Shape { triangle, star, parallelogram }

class CustomShapeButton extends StatefulWidget {
  final Shape shape;
  final VoidCallback onPressed;

  const CustomShapeButton({
    super.key,
    required this.shape,
    required this.onPressed,
  });

  @override
  State<CustomShapeButton> createState() => _CustomShapeButtonState();
}

class _CustomShapeButtonState extends State<CustomShapeButton> {
  bool _isPressed = false;

  void _handleTap() {
    setState(() {
      _isPressed = true;
    });

    Future.delayed(
      const Duration(
        milliseconds: 200,
      ),
      () {
        if (!mounted) return;
        setState(() {
          _isPressed = false;
        });
      },
    );

    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 200,
        ),
        width: _isPressed ? demoScale.width(120) : demoScale.width(100),
        height: _isPressed ? demoScale.height(120) : demoScale.height(100),
        // CustomPaint 把画布和可用尺寸交给画笔。painter 在子组件下绘制，foregroundPainter 在上方绘制。
        child: CustomPaint(
          painter: ShapePainter(widget.shape),
        ),
      ),
    );
  }
}

class ShapePainter extends CustomPainter {
  final Shape shape;

  ShapePainter(this.shape);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    switch (shape) {
      case Shape.triangle:
        drawTriangle(canvas, size, paint);
        break;
      case Shape.star:
        drawStar(canvas, size, paint);
        break;
      case Shape.parallelogram:
        drawParallelogram(canvas, size, paint);
        break;
    }
  }

  void drawTriangle(
    Canvas canvas,
    Size size,
    Paint paint,
  ) {
    final path = Path()
      ..moveTo(
        size.width / 2,
        0,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  void drawStar(
    Canvas canvas,
    Size size,
    Paint paint,
  ) {
    final path = Path();
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius / 2.5;
    const angle = 72 * pi / 180;

    for (int i = 0; i < 5; i++) {
      final outerPoint = Offset(
        size.width / 2 + outerRadius * cos(i * 2 * angle),
        size.height / 2 - outerRadius * sin(i * 2 * angle),
      );
      final innerPoint = Offset(
        size.width / 2 + innerRadius * cos((i * 2 + 1) * angle),
        size.height / 2 - innerRadius * sin((i * 2 + 1) * angle),
      );
      if (i == 0) {
        path.moveTo(outerPoint.dx, outerPoint.dy);
      } else {
        path.lineTo(outerPoint.dx, outerPoint.dy);
      }
      path.lineTo(innerPoint.dx, innerPoint.dy);
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  void drawParallelogram(
    Canvas canvas,
    Size size,
    Paint paint,
  ) {
    final path = Path()
      ..moveTo(
        size.width * 0.2,
        0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(
        size.width * 0.8,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
