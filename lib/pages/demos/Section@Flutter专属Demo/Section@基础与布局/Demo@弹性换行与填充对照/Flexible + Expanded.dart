import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：比较弹性填充和自然换行在空间受限时的排版。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@弹性换行与填充对照/Flexible + Expanded.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '弹性换行与填充对照',
);

const demoDescription = '比较弹性填充和自然换行在空间受限时的排版。';

// 公共测试器路径

// Expanded 不能直接嵌套在 Flexible 中使用
// Expanded 本身是一个 Flexible
// 所以直接使用 Flexible 和 Expanded 的组合是多余的
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    FlexibleDemo(),
    title: 'Flexible Demo',
  ),
);

class FlexibleDemo extends StatelessWidget {
  const FlexibleDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Container(
      margin: EdgeInsets.all(demoScale.radius(16.0)),
      padding: EdgeInsets.all(demoScale.radius(16.0)),
      decoration: DemoDecorations.layoutGuide(demoScale),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Icon(
            Icons.info,
            size: demoScale.radius(24),
            color: Colors.blueAccent,
          ),
          SizedBox(
            width: demoScale.width(8),
          ),
          Flexible(
            child: LegacyText(
              '这是一个长文本，如果超过屏幕宽度，它应该换行显示。文本应该正确换行并完全可见。',
              style: AppTextStyles.text(
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'Flexible+Expanded',
);
