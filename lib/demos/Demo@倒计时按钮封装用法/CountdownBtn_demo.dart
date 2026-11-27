// 独立运行：flutter run -t "lib/demos/Demo@倒计时按钮封装用法/CountdownBtn_demo.dart"

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demos/Demo@倒计时与暂停恢复/CountdownBtn.dart';
import 'package:material_ui/material_ui.dart';

const demoDescription = '演示 CountdownBtn 在本地计时，点按开始、暂停与继续，并在界面离开时取消计时任务。';

void main() => runApp(
  const JobsDemoApp(title: 'CountdownBtn', home: CountdownBtnTeachingDemo()),
);

class CountdownBtnTeachingDemo extends StatelessWidget {
  const CountdownBtnTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CountdownBtn'),
        description: demoDescription,
      ),
      body: Center(
        child: CountdownBtn(
          key: const ValueKey('local-countdown'), // 标识计时按钮实例。
          backgroundColor: colors.primaryContainer, // 取当前主题的按钮底色。
          textFront: 'Remaining', // 倒计时上方或左侧的文字。
          textBack: 'Start · Pause · Resume', // 倒计时下方或右侧的文字。
          isVertical: true, // 设为 true 时按竖向排列三段内容。
          duration: 20, // 本地倒计时的初始秒数。
          textStyle: TextStyle(
            fontSize: scale.font(18),
            color: colors.onPrimaryContainer,
          ), // 三段文字共用的基础样式。
          autoStart: false, // 页面打开时等待第一次点击。
          timeStep: 1, // 计时器更新间隔及每次扣减的秒数。
          initialTime: null, // 保留参数，当前组件用 duration 初始化。
        ),
      ),
    );
  }
}
