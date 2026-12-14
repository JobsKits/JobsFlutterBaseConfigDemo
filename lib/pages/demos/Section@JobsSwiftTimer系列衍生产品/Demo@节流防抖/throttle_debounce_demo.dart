import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：连续输入或生成事件，对照原始事件、节流执行和防抖执行的次数与时间。
// 独立运行：flutter run -t "lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@节流防抖/throttle_debounce_demo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: ThrottleDebounceDemo(),
  ),
);

const throttleDebounceDescription = '连续输入或生成事件，对照原始事件、节流执行和防抖执行的次数与时间。';

class ThrottleDebounceDemo extends StatefulWidget {
  const ThrottleDebounceDemo({super.key});

  @override
  State<ThrottleDebounceDemo> createState() => _ThrottleDebounceDemoState();
}

class _ThrottleDebounceDemoState extends State<ThrottleDebounceDemo> {
  final _debouncer = JobsDebouncer(
    const Duration(
      milliseconds: 500,
    ),
  );
  final _throttle = JobsThrottle(
    const Duration(
      milliseconds: 500,
    ),
  );
  int _raw = 0;
  int _throttled = 0;
  int _debounced = 0;
  String _latest = '';
  String _throttleValue = '';
  String _debounceValue = '';

  void _event(String value) {
    setState(() {
      _raw++;
      _latest = value;
    });
    _throttle.call(
      () => setState(() {
        _throttled++;
        _throttleValue = value;
      }),
    );
    _debouncer.call(() {
      if (mounted) {
        setState(() {
          _debounced++;
          _debounceValue = value;
        });
      }
    });
  }

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: throttleDebounceDescription,
      title: Text(tr(context, '节流防抖')),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
      children: [
        TextField(
          key: const ValueKey('debounce-input'),
          decoration: InputDecoration(
            labelText: tr(context, '输入'),
          ),
          onChanged: _event,
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(16),
        ),
        FilledButton(
          onPressed: () => _event('${_raw + 1}'),
          child: Text(tr(context, '生成')),
        ),
        SizedBox(
          height: JobsDemoScale.of(context).height(20),
        ),
        for (final row in [
          (tr(context, '原始事件'), _raw, _latest),
          ('${tr(context, '节流执行')} · 500 ms', _throttled, _throttleValue),
          ('${tr(context, '防抖执行')} · 500 ms', _debounced, _debounceValue),
        ])
          Padding(
            padding: EdgeInsets.only(
              bottom: JobsDemoScale.of(context).height(12),
            ),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.$1,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(
                      height: JobsDemoScale.of(context).height(8),
                    ),
                    Text(
                      '${row.$2}',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    Text(
                      row.$3,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        OutlinedButton(
          onPressed: () {
            _debouncer.cancel();
            _throttle.reset();
            setState(() {
              _raw = 0;
              _throttled = 0;
              _debounced = 0;
              _latest = '';
              _throttleValue = '';
              _debounceValue = '';
            });
          },
          child: Text(tr(context, '清空')),
        ),
      ],
    ),
  );
}
