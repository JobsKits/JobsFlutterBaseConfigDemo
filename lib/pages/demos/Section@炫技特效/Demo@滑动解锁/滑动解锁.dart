import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：将滑块拖到阈值以解锁，观察未完成手势的复位和解锁后重新锁定。
// 独立运行：flutter run -t "lib/pages/demos/Section@炫技特效/Demo@滑动解锁/滑动解锁.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: SlideUnlockDemo(),
  ),
);

const parallelSlideUnlockDescription = '将滑块拖到阈值以解锁，观察未完成手势的复位和解锁后重新锁定。';

class SlideUnlockDemo extends StatefulWidget {
  const SlideUnlockDemo({super.key});
  @override
  State<SlideUnlockDemo> createState() => _SlideUnlockDemoState();
}

class _SlideUnlockDemoState extends State<SlideUnlockDemo> {
  double _value = 0;
  bool get _unlocked => _value == 1;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: parallelSlideUnlockDescription,
      title: Text(tr(context, '滑动解锁')),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(24)),
      children: [
        SizedBox(
          height: JobsDemoScale.of(context).height(40),
        ),
        Icon(
          _unlocked ? Icons.lock_open : Icons.lock_outline,
          size: JobsDemoScale.of(context).radius(88),
          color: Theme.of(context).colorScheme.primary,
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(24),
        ),
        Text(
          tr(
            context,
            _unlocked ? '已解锁' : '拖动滑块完成解锁',
          ),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(32),
        ),
        Semantics(
          label: tr(context, '滑动解锁'),
          child: Slider(
            value: _value,
            onChanged: _unlocked
                ? null
                : (value) => setState(() => _value = value),
            onChangeEnd: (value) =>
                setState(() => _value = value > .94 ? 1 : 0),
          ),
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(24),
        ),
        OutlinedButton(
          onPressed: () => setState(() => _value = 0),
          child: Text(tr(context, '重新锁定')),
        ),
      ],
    ),
  );
}
