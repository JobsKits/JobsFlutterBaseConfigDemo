import 'dart:math' as math;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_interactive_geometry/jobs_interactive_geometry.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 JobsGeometryCanvas 将绘图层和输入事件合在一起。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@绘图触控区封装用法/JobsGeometryCanvas_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsGeometryCanvas',
    home: JobsGeometryCanvasTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsGeometryCanvas 将绘图层和输入事件合在一起。点击将圆点移到点击处，拖动按位移更新，空心圆标出最近一次鼠标悬停的位置。';

class JobsGeometryCanvasTeachingDemo extends StatefulWidget {
  const JobsGeometryCanvasTeachingDemo({super.key});

  @override
  State<JobsGeometryCanvasTeachingDemo> createState() =>
      _JobsGeometryCanvasTeachingDemoState();
}

class _JobsGeometryCanvasTeachingDemoState
    extends State<JobsGeometryCanvasTeachingDemo> {
  Offset? _point;
  Offset? _hoveredPoint;

  Offset _within(Offset point, double extent) => Offset(
    point.dx.clamp(0, extent).toDouble(),
    point.dy.clamp(0, extent).toDouble(),
  );

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsGeometryCanvas'),
        description: demoDescription,
      ),
      // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
      body: LayoutBuilder(
        builder: (context, constraints) {
          final extent = math.min(
            scale.width(244),
            constraints.biggest.shortestSide,
          );
          final point = _within(
            _point ??
                Offset(
                  extent / 2,
                  extent / 2,
                ),
            extent,
          );
          return Center(
            child: ColoredBox(
              color: colors.surfaceContainer,
              child: SizedBox.square(
                dimension: extent,
                child: JobsGeometryCanvas(
                  key: const ValueKey('interactive-canvas'), // 标识绘图区域实例。
                  painter: _PointPainter(
                    point: point,
                    hoveredPoint: _hoveredPoint,
                    radius: scale.radius(12),
                    strokeWidth: scale.radius(2),
                    color: colors.primary,
                    hoverColor: colors.onSurfaceVariant,
                  ), // 真正绘制图形的 CustomPainter。
                  onPan: (delta) => setState(
                    () => _point = _within(
                      (_point ?? point) + delta,
                      extent,
                    ),
                  ), // 拖动增量，单位为逻辑像素。
                  onTap: (position) =>
                      setState(() => _point = position), // 画布内的点击坐标。
                  onHover: (position) =>
                      setState(() => _hoveredPoint = position), // 画布内的鼠标悬停坐标。
                  semanticLabel: 'Drawing area', // 辅助功能朗读的画布名称。
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PointPainter extends CustomPainter {
  const _PointPainter({
    required this.point,
    required this.hoveredPoint,
    required this.radius,
    required this.strokeWidth,
    required this.color,
    required this.hoverColor,
  });

  final Offset point;
  final Offset? hoveredPoint;
  final double radius;
  final double strokeWidth;
  final Color color;
  final Color hoverColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawCircle(
      point,
      radius,
      Paint()..color = color,
    );
    final hover = hoveredPoint;
    if (hover != null) {
      canvas.drawCircle(
        hover,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..color = hoverColor,
      );
    }
  }

  @override
  bool shouldRepaint(_PointPainter oldDelegate) =>
      point != oldDelegate.point ||
      hoveredPoint != oldDelegate.hoveredPoint ||
      radius != oldDelegate.radius ||
      strokeWidth != oldDelegate.strokeWidth ||
      color != oldDelegate.color ||
      hoverColor != oldDelegate.hoverColor;
}
