import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@容器演示/Demo@Cupertino应用容器/CupertinoAppDemo.dart'
    show CupertinoAppDemo;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@设备尺寸预览容器/DevicePreviewAppDemo.dart'
    show DevicePreviewAppDemo;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@资源词典国际化/EasyLocalizationAppDemo.dart'
    show EasyLocalizationAppDemo;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@容器演示/Demo@GetX应用容器/GetMaterialAppDemo.dart'
    show GetMaterialAppDemo;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@容器演示/Demo@Material应用容器/MaterialAppDemo.dart'
    show MaterialAppDemo;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@应用状态树重启/PhoenixAppDemo.dart'
    show PhoenixAppDemo;
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@底层应用容器/WidgetsAppDemo.dart'
    show WidgetsAppDemo;
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：查看 build 何时重跑及页面怎样根据当前状态重新生成。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@页面构建过程/MainBuildPage.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '页面构建过程',
);

const demoDescription = '查看 build 何时重跑及页面怎样根据当前状态重新生成。';

void legacyOriginalMain() => legacyCaptureApp(const RootApp());

class RootApp extends StatelessWidget {
  const RootApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: const MaterialApp(
        debugShowCheckedModeBanner: false,

        /// 是否显示右上角的红色 DEBUG 标识（横幅）
        home: Scaffold(
          body: HomePage(),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.all(demoScale.radius(16)),
        children: [
          const SectionTitle('🧱 主结构（App 级别容器）'),
          ListTile(
            title: const LegacyText('MaterialApp 示例'),
            // push 把新路由放到当前页面上方。异步结果等目标页 pop 后才返回。
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MaterialAppDemo(),
              ),
            ),
          ),
          ListTile(
            title: const LegacyText('GetMaterialApp 示例'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const GetMaterialAppDemo(),
              ),
            ),
          ),
          ListTile(
            title: const LegacyText('CupertinoApp 示例'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CupertinoAppDemo(),
              ),
            ),
          ),
          ListTile(
            title: const LegacyText('WidgetsApp 示例'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const WidgetsAppDemo(),
              ),
            ),
          ),
          ListTile(
            title: const LegacyText('EasyLocalization 示例'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const EasyLocalizationAppDemo(),
              ),
            ),
          ),
          ListTile(
            title: const LegacyText('Phoenix 示例'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const PhoenixAppDemo(),
              ),
            ),
          ),
          ListTile(
            title: const LegacyText('DevicePreview 示例'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DevicePreviewAppDemo(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(
    this.text, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: demoScale.height(12.0),
      ),
      child: LegacyText(
        text,
        style: AppTextStyles.text(
          fontSize: demoScale.font(18),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'MainBuildPage',
);
