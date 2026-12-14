import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_platform_lab/jobs_platform_lab.dart';
import '../../../demo_hub/platform_support.dart';
import '../../../demo_hub/platform_strings.dart';

// 作用：切换录屏遮挡并查看捕获状态，比较系统截图与持续屏幕录制的处理方式。
// 独立运行：flutter run -t "lib/pages/demos/Section@系统能力与硬件通信/Demo@屏幕截图保护/屏幕截图保护.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: platformScreenDescription,
    home: ScreenProtectionLabDemo(),
  ),
);

const platformScreenDescription = '切换录屏遮挡并查看捕获状态，比较系统截图与持续屏幕录制的处理方式。';

class ScreenProtectionLabDemo extends StatefulWidget {
  const ScreenProtectionLabDemo({super.key});
  @override
  State<ScreenProtectionLabDemo> createState() =>
      _ScreenProtectionLabDemoState();
}

class _ScreenProtectionLabDemoState extends State<ScreenProtectionLabDemo> {
  final state = NativeLabState('screen');
  bool enabled = false;
  @override
  void dispose() {
    if (JobsPlatformLab.hasNativeBridge) {
      unawaited(
        JobsPlatformLab.invoke<void>(
          'screen.protect',
          {
            'enabled': false,
          },
        ).catchError((_) {}),
      );
    }
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NativeLabPanel(
    title: '屏幕保护与截图',
    state: state,
    children: [
      SwitchListTile(
        title: Text(platformText(context, '录屏时遮挡内容')),
        value: enabled,
        onChanged: (v) {
          setState(() => enabled = v);
          state.run(
            'screen.protect',
            {
              'enabled': v,
              'message': platformText(context, '录屏时遮挡内容'),
            },
          );
        },
      ),
      Card(
        child: Padding(
          padding: EdgeInsets.all(JobsDemoScale.of(context).radius(24)),
          child: Text(
            'Jobs Flutter • 2026',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
      Text(platformText(context, 'iOS不能阻止系统截图')),
      nativeButton(
        context,
        state,
        '重新加载',
        'screen.status',
      ),
    ],
  );
}
