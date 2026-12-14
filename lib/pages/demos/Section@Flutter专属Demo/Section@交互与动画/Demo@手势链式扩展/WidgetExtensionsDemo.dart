import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@手势链式扩展/onGestures.dart';
import 'package:jobs_flutter_base_config/utils/extensions/onWidgets.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：用链式方法为控件注册手势回调，并操作预览验证事件。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@手势链式扩展/WidgetExtensionsDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '手势链式扩展',
);

const demoDescription = '用链式方法为控件注册手势回调，并操作预览验证事件。';

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    GestureDemoPage(),
    title: '手势扩展示例',
  ),
);

class GestureDemoPage extends StatefulWidget {
  const GestureDemoPage({super.key});

  @override
  State<GestureDemoPage> createState() => _GestureDemoPageState();
}

class _GestureDemoPageState extends State<GestureDemoPage> {
  String _log = "等待手势...";

  void _updateLog(String text) {
    setState(() => _log = text);
    legacyDebugPrint(text);
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Column(
      children: [
        SizedBox(
          height: demoScale.height(20),
        ),
        // 聚合 gestures 用法
        Container(
          color: Colors.blue,
          height: demoScale.height(100),
          width: demoScale.width(200),
          alignment: Alignment.center,
          child: LegacyText(
            "🖐 演示区\n可单击、双击、长按、拖动、缩放、鼠标中键点击",
            textAlign: TextAlign.center,
            style: AppTextStyles.text(
              color: Colors.white,
              fontSize: demoScale.font(14),
            ),
          ),
        ).center().gestures(
          onTap: () => _updateLog("👉 Tap"),
          onDoubleTap: () => _updateLog("👉 Double Tap"),
          onLongPress: () => _updateLog("👉 Long Press"),
          onScaleUpdate: (details) {
            // 平移：details.focalPointDelta
            final dx = details.focalPointDelta.dx;
            final dy = details.focalPointDelta.dy;

            // 缩放：details.scale（=1 表示纯平移）
            final scale = details.scale;

            _updateLog(
              "👉 Scale pan(dx=$dx, dy=$dy), zoom=${scale.toStringAsFixed(2)}",
            );
          },
          onTertiaryTapUp: (_) => _updateLog("👉 中键点击 (Tertiary Tap Up)"),
        ),

        SizedBox(
          height: demoScale.height(20),
        ),

        // 单一糖函数写法
        Container(
              color: Colors.green,
              height: demoScale.height(80),
              width: demoScale.width(180),
              alignment: Alignment.center,
              child: LegacyText(
                "🖐 演示区\n可单击、长按",
                textAlign: TextAlign.center,
                style: AppTextStyles.text(
                  color: Colors.white,
                  fontSize: demoScale.font(14),
                ),
              ),
            )
            .center()
            .onTap(() => _updateLog("✅ 单击"))
            .onLongPress(() => _updateLog("✅ 长按")),

        SizedBox(
          height: demoScale.height(20),
        ),

        // 日志输出
        LegacyText(
          _log,
          style: AppTextStyles.text(
            fontSize: demoScale.font(16),
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('手势链式扩展'),
    ),
    body: SafeArea(
      child: const GestureDemoPage(),
    ),
  ),
);
