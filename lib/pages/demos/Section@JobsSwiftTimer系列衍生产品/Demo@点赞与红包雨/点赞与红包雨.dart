import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/ui_parity_strings.dart';

// 作用：触发点赞与红包雨，观察多个粒子如何出现、叠加和清理。
// 独立运行：flutter run -t "lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@点赞与红包雨/点赞与红包雨.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: LikeRainDemo(),
    title: '点赞与红包雨',
  ),
);

const demoDescription = '触发点赞与红包雨，观察多个粒子如何出现、叠加和清理。';

class LikeRainDemo extends StatefulWidget {
  const LikeRainDemo({super.key});
  @override
  State<LikeRainDemo> createState() => _LikeRainState();
}

class _LikeRainState extends State<LikeRainDemo>
    with SingleTickerProviderStateMixin {
  // 动画控制器推进动画进度。vsync 让它跟随页面帧，离页时应调用 dispose。
  late final frames = AnimationController(
    vsync: this,
    duration: const Duration(
      seconds: 3,
    ),
  )..repeat();
  final particles =
      <
        ({
          double x,
          double birth,
          bool rain,
        })
      >[];
  final clock = Stopwatch()..start();
  Timer? hold;
  int likes = 0;
  int caught = 0;
  void add(bool rain) {
    if (!mounted) return;
    setState(() {
      if (particles.length > 80) particles.removeAt(0);
      particles.add((
        x: math.Random().nextDouble(),
        birth: clock.elapsedMilliseconds / 1000,
        rain: rain,
      ));
      if (!rain) likes++;
    });
  }

  @override
  void dispose() {
    hold?.cancel();
    frames.dispose();
    clock.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '点赞与红包雨')),
    ),
    // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
    body: LayoutBuilder(
      builder: (context, c) => Stack(
        children: [
          AnimatedBuilder(
            animation: frames,
            builder: (context, _) => Stack(
              children: [
                for (final p in particles)
                  if (clock.elapsedMilliseconds / 1000 - p.birth < 3)
                    Positioned(
                      left:
                          p.x *
                          (c.maxWidth - JobsDemoScale.of(context).width(48)),
                      top: p.rain
                          ? ((clock.elapsedMilliseconds / 1000 - p.birth) / 3) *
                                (c.maxHeight - 60)
                          : (1 -
                                    (clock.elapsedMilliseconds / 1000 -
                                            p.birth) /
                                        3) *
                                (c.maxHeight - 110),
                      child: Opacity(
                        opacity:
                            (1 -
                                    (clock.elapsedMilliseconds / 1000 -
                                            p.birth) /
                                        3)
                                .clamp(0, 1),
                        child: IconButton(
                          onPressed: p.rain
                              ? () {
                                  setState(() {
                                    particles.remove(p);
                                    caught++;
                                  });
                                }
                              : null,
                          icon: Icon(
                            p.rain ? Icons.redeem : Icons.favorite,
                            size: JobsDemoScale.of(context).radius(36),
                            color: p.rain
                                ? Theme.of(context).colorScheme.tertiary
                                : Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
          Positioned(
            left: JobsDemoScale.of(context).width(16),
            right: JobsDemoScale.of(context).width(16),
            bottom: JobsDemoScale.of(context).height(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('♥ $likes    ${uiTr(context, '成功')}: $caught'),
                Wrap(
                  spacing: JobsDemoScale.of(context).width(12),
                  children: [
                    GestureDetector(
                      onLongPressStart: (_) {
                        add(false);
                        hold = Timer.periodic(
                          const Duration(
                            milliseconds: 130,
                          ),
                          (_) => add(false),
                        );
                      },
                      onLongPressEnd: (_) => hold?.cancel(),
                      onLongPressCancel: () => hold?.cancel(),
                      child: FilledButton(
                        onPressed: () => add(false),
                        child: const Icon(Icons.favorite),
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () {
                        for (var i = 0; i < 20; i++) add(true);
                      },
                      child: const Icon(Icons.redeem),
                    ),
                    OutlinedButton(
                      onPressed: () => setState(particles.clear),
                      child: Text(uiTr(context, '清空')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
