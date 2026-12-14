import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：查看 MaterialApp 如何承载页面、路由与 Material 主题。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@容器演示/Demo@Material应用容器/MaterialAppDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: 'Material应用容器',
);

const demoDescription = '查看 MaterialApp 如何承载页面、路由与 Material 主题。';

void legacyOriginalMain() => legacyCaptureApp(const MaterialAppDemo());

class MaterialAppDemo extends StatelessWidget {
  const MaterialAppDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return LegacyAppBoundary(
      app: MaterialApp(
        /// 是否显示右上角的红色 DEBUG 标识（横幅）
        debugShowCheckedModeBanner: false,

        title: 'MaterialApp 示例',
        home: Scaffold(
          appBar: JobsDemoAppBar(
            description: demoDescription,
            title: const LegacyText('MaterialApp 示例'),
          ),
          body: Center(
            child: LegacyText(
              '✅ MaterialApp 是 Flutter 默认入口容器\n'
              '• 提供主题管理、路由管理、首页指定\n'
              '• 配合 Navigator 实现传统页面跳转\n'
              '• 是 Scaffold、CupertinoApp 等容器的基础',
              style: AppTextStyles.text(
                fontSize: demoScale.font(16),
                color: Colors.blueGrey,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'MaterialAppDemo',
);
