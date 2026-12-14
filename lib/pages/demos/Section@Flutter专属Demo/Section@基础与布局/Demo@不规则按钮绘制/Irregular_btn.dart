import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale, JobsDemoScaledNumber;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart'; // 公共测试器路径
import 'package:vibration/vibration.dart';
import 'dart:math';

// 作用：查看自绘不规则按钮的形状、绘制和点击反馈。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@不规则按钮绘制/Irregular_btn.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '不规则按钮绘制',
);

const demoDescription = '查看自绘不规则按钮的形状、绘制和点击反馈。';

// 导入 dart:math 库

void legacyOriginalMain() => legacyCaptureApp(
  JobsMaterialRunner(
    Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        CustomShapeButton(
          shape: Shape.triangle,
          onPressed: () {
            legacyDebugPrint('我是三角形按钮');
            Vibration.vibrate(
              duration: 200,
            );
          },
        ),
        SizedBox(
          height: 20.dh,
        ),
        CustomShapeButton(
          shape: Shape.star,
          onPressed: () {
            legacyDebugPrint('我是五角星按钮');
            Vibration.vibrate(
              duration: 200,
            );
          },
        ),
        SizedBox(
          height: 20.dh,
        ),
        CustomShapeButton(
          shape: Shape.parallelogram,
          onPressed: () {
            legacyDebugPrint('我是平行四边形按钮');
            Vibration.vibrate(
              duration: 200,
            );
          },
        ),
      ],
    ),
    title: 'Custom Shape Buttons',
  ),
);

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

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'Irregular_btn',
);
