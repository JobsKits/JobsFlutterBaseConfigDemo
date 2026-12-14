import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：查看 Wrap 在行宽不足时如何换行，并比较行内和行间距。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@自动换行布局/Wrap.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '自动换行布局',
);

const demoDescription = '查看 Wrap 在行宽不足时如何换行，并比较行内和行间距。';

// 公共测试器路径

/// Wrap 示例: 使用 Wrap 来让子组件（例如 Icon 和 Text）自动换行。
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    MyApp(),
    title: 'Wrap Demo',
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: WrapDemo(),
    );
  }
}

class WrapDemo extends StatelessWidget {
  const WrapDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Container(
      margin: EdgeInsets.all(demoScale.radius(16.0)),
      padding: EdgeInsets.all(demoScale.radius(16.0)),
      decoration: DemoDecorations.layoutGuide(demoScale),
      child: Wrap(
        children: [
          Icon(
            Icons.info,
            size: demoScale.radius(24),
            color: Colors.blueAccent,
          ),
          SizedBox(
            width: demoScale.width(8),
          ),
          LegacyText(
            '这是一个长文本，如果超过屏幕宽度，它应该换行显示。文本应该正确换行并完全可见。',
            style: AppTextStyles.text(
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('自动换行布局'),
    ),
    body: SafeArea(
      child: const Center(
        child: WrapDemo(),
      ),
    ),
  ),
);
