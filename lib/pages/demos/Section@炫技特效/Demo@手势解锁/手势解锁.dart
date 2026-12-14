import 'dart:math';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：按顺序连接图案节点，查看校验及错误后的反馈，再恢复默认。
// 独立运行：flutter run -t "lib/pages/demos/Section@炫技特效/Demo@手势解锁/手势解锁.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: PatternUnlockDemo(),
  ),
);

const parallelPatternUnlockDescription = '按顺序连接图案节点，查看校验及错误后的反馈，再恢复默认。';

class PatternUnlockDemo extends StatefulWidget {
  const PatternUnlockDemo({super.key});
  @override
  State<PatternUnlockDemo> createState() => _PatternUnlockDemoState();
}

class _PatternUnlockDemoState extends State<PatternUnlockDemo> {
  final List<int> _path = [];
  List<int>? _saved;
  Offset? _pointer;
  String _status = '连接至少四个点';
  Offset _point(int index, double side) => Offset(
    (index % 3 + .5) * side / 3,
    (index ~/ 3 + .5) * side / 3,
  );
  void _move(Offset point, double side) {
    setState(() {
      _pointer = point;
      for (int i = 0; i < 9; i++) {
        if ((point - _point(i, side)).distance > side / 10 ||
            _path.contains(i)) {
          continue;
        }
        if (_path.isNotEmpty) {
          final last = _path.last;
          final dx = i % 3 - last % 3;
          final dy = i ~/ 3 - last ~/ 3;
          if (dx.abs() % 2 == 0 && dy.abs() % 2 == 0) {
            final middle = (i + last) ~/ 2;
            if (!_path.contains(middle)) _path.add(middle);
          }
        }
        _path.add(i);
      }
    });
  }

  void _finish() {
    setState(() {
      _pointer = null;
      if (_path.length < 4) {
        _status = '连接至少四个点';
        _path.clear();
        return;
      }
      if (_saved == null) {
        _saved = List.of(_path);
        _status = '再次绘制图案';
      } else {
        _status = _path.join(',') == _saved!.join(',') ? '已解锁' : '图案不匹配';
      }
      _path.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: parallelPatternUnlockDescription,
        title: Text(tr(context, '手势解锁')),
      ),
      body: ListView(
        padding: EdgeInsets.all(scale.radius(24)),
        children: [
          Text(
            tr(context, _status),
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: scale.height(20),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final side = min(constraints.maxWidth, scale.width(360));
              return Center(
                child: Semantics(
                  label: tr(context, '手势解锁'),
                  // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
                  child: GestureDetector(
                    onPanDown: (event) {
                      _path.clear();
                      _move(event.localPosition, side);
                    },
                    onPanUpdate: (event) => _move(event.localPosition, side),
                    onPanEnd: (_) => _finish(),
                    onPanCancel: () => setState(() {
                      _pointer = null;
                      _path.clear();
                    }),
                    // CustomPaint 把画布和可用尺寸交给画笔。painter 在子组件下绘制，foregroundPainter 在上方绘制。
                    child: CustomPaint(
                      key: const ValueKey('pattern-canvas'),
                      size: Size.square(side),
                      painter: _PatternPainter(
                        List.of(_path),
                        _pointer,
                        colors.primary,
                        colors.outline,
                        scale,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(
            height: scale.height(20),
          ),
          OutlinedButton(
            onPressed: () => setState(() {
              _path.clear();
              _saved = null;
              _status = '连接至少四个点';
            }),
            child: Text(tr(context, '恢复默认')),
          ),
        ],
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter(
    this.path,
    this.pointer,
    this.active,
    this.inactive,
    this.scale,
  );
  final List<int> path;
  final Offset? pointer;
  final Color active;
  final Color inactive;
  final JobsDemoScale scale;
  Offset _point(int index, Size size) => Offset(
    (index % 3 + .5) * size.width / 3,
    (index ~/ 3 + .5) * size.height / 3,
  );
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = active
      ..strokeWidth = scale.width(4)
      ..strokeCap = StrokeCap.round;
    for (int i = 1; i < path.length; i++) {
      canvas.drawLine(
        _point(
          path[i - 1],
          size,
        ),
        _point(
          path[i],
          size,
        ),
        line,
      );
    }
    if (path.isNotEmpty && pointer != null) {
      canvas.drawLine(
        _point(path.last, size),
        pointer!,
        line,
      );
    }
    for (int i = 0; i < 9; i++) {
      canvas.drawCircle(
        _point(i, size),
        scale.radius(13),
        Paint()..color = path.contains(i) ? active : inactive,
      );
      if (path.contains(i)) {
        canvas.drawCircle(
          _point(i, size),
          scale.radius(25),
          Paint()
            ..color = active.withValues(
              alpha: .15,
            ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) =>
      !listEquals(path, old.path) ||
      pointer != old.pointer ||
      active != old.active ||
      inactive != old.inactive ||
      scale.factor != old.scale.factor;
}
