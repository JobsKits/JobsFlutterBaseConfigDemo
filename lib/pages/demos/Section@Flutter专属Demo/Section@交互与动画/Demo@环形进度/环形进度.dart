import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：播放、暂停或恢复默认进度，观察百分比值与环形绘制的同步。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@环形进度/环形进度.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: CircularProgressDemo(),
  ),
);

const parallelProgressDescription = '播放、暂停或恢复默认进度，观察百分比值与环形绘制的同步。';

class CircularProgressDemo extends StatefulWidget {
  const CircularProgressDemo({super.key});
  @override
  State<CircularProgressDemo> createState() => _CircularProgressDemoState();
}

class _CircularProgressDemoState extends State<CircularProgressDemo> {
  double _progress = .35;
  Timer? _timer;
  void _toggle() {
    if (_timer != null) {
      _timer?.cancel();
      setState(() => _timer = null);
      return;
    }
    if (_progress >= 1) _progress = 0;
    _timer = Timer.periodic(
      const Duration(
        milliseconds: 80,
      ),
      (_) => setState(() {
        _progress = (_progress + .01).clamp(0, 1);
        if (_progress == 1) {
          _timer?.cancel();
          _timer = null;
        }
      }),
    );
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: parallelProgressDescription,
      title: Text(tr(context, '环形进度')),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(24)),
      children: [
        SizedBox(
          height: JobsDemoScale.of(context).height(32),
        ),
        Center(
          child: SizedBox(
            width: JobsDemoScale.of(context).width(220),
            height: JobsDemoScale.of(context).height(220),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: _progress,
                    strokeWidth: JobsDemoScale.of(context).radius(18),
                    strokeCap: StrokeCap.round,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                  ),
                ),
                Text(
                  '${(_progress * 100).round()}%',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(36),
        ),
        Slider(
          value: _progress,
          onChanged: (value) => setState(() => _progress = value),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: JobsDemoScale.of(context).width(12),
          children: [
            FilledButton.icon(
              onPressed: _toggle,
              icon: Icon(_timer == null ? Icons.play_arrow : Icons.pause),
              label: Text(
                tr(
                  context,
                  _timer == null ? '播放' : '暂停',
                ),
              ),
            ),
            OutlinedButton(
              onPressed: () => setState(() {
                _timer?.cancel();
                _timer = null;
                _progress = 0;
              }),
              child: Text(tr(context, '恢复默认')),
            ),
          ],
        ),
      ],
    ),
  );
}
