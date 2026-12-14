import 'package:get/get.dart' show ObxValue, RxBool;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../builder_demo_frame.dart';

// 作用：把已有的 RxBool 传给 ObxValue，用回调收到的对象读写状态。
// 独立运行：flutter run -t 'lib/pages/demos/Section@Builder教学/Demo@ObxValue/ObxValue.dart'

const title = 'ObxValue';
const description = '把已有的 RxBool 传给 ObxValue，用回调收到的对象读写状态。';

void main() => runApp(
  const JobsDemoApp(
    title: title,
    home: ExplicitRxBuilderDemo(),
  ),
);

class ExplicitRxBuilderDemo extends StatefulWidget {
  const ExplicitRxBuilderDemo({super.key});

  @override
  State<ExplicitRxBuilderDemo> createState() => _ExplicitRxBuilderDemoState();
}

class _ExplicitRxBuilderDemoState extends State<ExplicitRxBuilderDemo> {
  final _enabled = RxBool(false);

  @override
  void dispose() {
    _enabled.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BuilderDemoFrame(
    title: title,
    description: description,
    child: ObxValue<RxBool>(
      // data 是传入的同一个 RxBool，data.value 的读写用于订阅和更新。
      (data) => BuilderDemoControls(
        children: [
          Text(data.value ? '已开启' : '已关闭'),
          Switch(
            value: data.value,
            onChanged: (enabled) => data.value = enabled,
          ),
        ],
      ),
      _enabled,
    ),
  );
}
