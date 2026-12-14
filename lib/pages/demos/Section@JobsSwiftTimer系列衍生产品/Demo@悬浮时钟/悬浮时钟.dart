import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：拖动悬浮时钟并松手，观察它向最近边缘吸附，也可恢复默认位置。
// 独立运行：flutter run -t "lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@悬浮时钟/悬浮时钟.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: FloatingClockDemo(),
  ),
);

const parallelClockDescription = '拖动悬浮时钟并松手，观察它向最近边缘吸附，也可恢复默认位置。';

class FloatingClockDemo extends StatefulWidget {
  const FloatingClockDemo({super.key});
  @override
  State<FloatingClockDemo> createState() => _FloatingClockDemoState();
}

class _FloatingClockDemoState extends State<FloatingClockDemo> {
  Timer? _timer;
  DateTime _now = DateTime.now();
  Offset? _position;
  bool _visible = true;
  bool _dragging = false;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(
        seconds: 1,
      ),
      (_) => setState(() => _now = DateTime.now()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: parallelClockDescription,
      title: Text(tr(context, '悬浮时钟')),
    ),
    // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
    body: LayoutBuilder(
      builder: (context, constraints) {
        final scale = JobsDemoScale.of(context);
        final size = constraints.biggest;
        final clockWidth = scale.width(150).clamp(0.0, size.width);
        final clockHeight = scale.height(72).clamp(0.0, size.height);
        final maxLeft = size.width - clockWidth;
        final maxTop = size.height - clockHeight;
        Offset clampPosition(Offset value) => Offset(
          value.dx.clamp(0, maxLeft),
          value.dy.clamp(0, maxTop),
        );
        final position = clampPosition(
          _position ??
              Offset(
                scale.width(24),
                scale.height(180),
              ),
        );
        final time = [
          _now.hour,
          _now.minute,
          _now.second,
        ].map((value) => value.toString().padLeft(2, '0')).join(':');
        return Stack(
          children: [
            Positioned.fill(
              child: ListView(
                padding: EdgeInsets.all(scale.radius(24)),
                children: [
                  Text(
                    tr(context, '拖动时钟，松手吸附边缘'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(
                    height: scale.height(20),
                  ),
                  Wrap(
                    spacing: scale.width(12),
                    children: [
                      FilledButton.tonal(
                        onPressed: () => setState(() => _visible = !_visible),
                        child: Text(
                          tr(
                            context,
                            _visible ? '隐藏' : '显示',
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _position = null;
                          _visible = true;
                        }),
                        child: Text(tr(context, '恢复默认')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_visible)
              AnimatedPositioned(
                duration: _dragging
                    ? Duration.zero
                    : const Duration(
                        milliseconds: 240,
                      ),
                curve: Curves.easeOutCubic,
                left: position.dx,
                top: position.dy,
                // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
                child: GestureDetector(
                  onPanStart: (_) => setState(() {
                    _dragging = true;
                    _position = position;
                  }),
                  onPanCancel: () => setState(() => _dragging = false),
                  onPanUpdate: (event) => setState(
                    () => _position = clampPosition(
                      (_position ?? position) + event.delta,
                    ),
                  ),
                  onPanEnd: (_) => setState(() {
                    _dragging = false;
                    final current = clampPosition(_position ?? position);
                    _position = Offset(
                      current.dx < maxLeft / 2 ? 0 : maxLeft,
                      current.dy,
                    );
                  }),
                  child: Semantics(
                    key: const ValueKey('floating-clock'),
                    label: tr(context, '悬浮时钟'),
                    child: Material(
                      elevation: scale.radius(6),
                      borderRadius: BorderRadius.circular(scale.radius(22)),
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: SizedBox(
                        width: clockWidth,
                        height: clockHeight,
                        child: Center(
                          child: Text(
                            time,
                            style: AppTextStyles.text(
                              fontSize: scale.font(25),
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
