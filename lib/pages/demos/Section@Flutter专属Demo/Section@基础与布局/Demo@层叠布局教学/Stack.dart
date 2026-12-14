import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：观察 Stack 和定位子项如何确定叠放关系。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@层叠布局教学/Stack.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '层叠布局教学',
);

const demoDescription = '观察 Stack 和定位子项如何确定叠放关系。';

// 公共测试器路径

// 这个示例展示了如何使用 Stack 小部件在同一屏幕上重叠显示多个小部件
// Positioned 小部件用于将按钮定位到 Stack 的右下角。通过指定 bottom 和 right 属性，可以精确控制按钮的位置。
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    MyApp(),
    title: 'Stack Demo',
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return LegacyAppBoundary(
      app: MaterialApp(
        home: Center(
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              // 背景图像
              SizedBox(
                width: demoScale.width(300),
                height: demoScale.height(300),
                child: legacyNetworkImage(
                  'https://flutter.dev/images/catalog-widget-placeholder.png',
                  fit: BoxFit.cover,
                ),
              ),
              // 居中的文本
              LegacyText(
                'Hello, Flutter!',
                style: AppTextStyles.text(
                  fontSize: demoScale.font(24),
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // 右下角的按钮
              Positioned(
                bottom: demoScale.height(10),
                right: demoScale.width(10),
                child: ElevatedButton(
                  onPressed: () {},
                  child: const LegacyText('Button'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'Stack',
);
