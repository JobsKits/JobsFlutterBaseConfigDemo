import 'dart:math' as math;
import 'package:jobs_flutter_base_config/commons/demo.dart';
import '../../../Section@JobsSwiftTimer系列衍生产品/Demo@原生画布抽奖轮盘/LuckyWheelPage.dart';

// 作用：LuckyWheelWidget 用 Canvas 绘制本地奖项。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@画布轮盘封装用法/lucky_wheel_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'LuckyWheelWidget',
    home: LuckyWheelTeachingDemo(),
  ),
);

const demoDescription =
    'LuckyWheelWidget 用 Canvas 绘制本地奖项。开始抽奖后按权重选中奖项，转盘停稳时展示结果、写入记录并调用回调。';

class LuckyWheelTeachingDemo extends StatefulWidget {
  const LuckyWheelTeachingDemo({super.key});

  @override
  State<LuckyWheelTeachingDemo> createState() => _LuckyWheelTeachingDemoState();
}

class _LuckyWheelTeachingDemoState extends State<LuckyWheelTeachingDemo> {
  final _rewards = [
    RewardItem(
      'A', // 扇区文字，也是回调返回的奖项名称。
      0.25, // 抽中权重，以所有奖项的权重总和归一。
      icon: AppImages.flower, // 可选本地图标。
      imageUrl: null, // 保留的网络图标地址字段，本例完全离线。
    ),
    RewardItem('B', 0.25),
    RewardItem('C', 0.50),
  ];

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('LuckyWheelWidget'),
        description: demoDescription,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(scale.width(16)),
        // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
        child: LayoutBuilder(
          builder: (_, constraints) => LuckyWheelWidget(
            key: const ValueKey('sample-wheel'), // 标识本页轮盘实例。
            rewards: _rewards, // 扇区数据及抽样权重，使用同一份本地奖项。
            size: math.min(
              280,
              constraints.maxWidth / scale.factor,
            ), // 比例尺换算前的轮盘直径。
            onResult: (label) =>
                debugPrint('LuckyWheelWidget.onResult: $label'), // 轮盘停稳时返回奖项。
          ),
        ),
      ),
    );
  }
}
