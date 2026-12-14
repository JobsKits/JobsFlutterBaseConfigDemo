import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

// 作用：打开和移除自定义浮层，观察 OverlayEntry 的插入、位置与退出。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@自定义浮层/JobsOverlay.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '自定义浮层',
);

const demoDescription = '打开和移除自定义浮层，观察 OverlayEntry 的插入、位置与退出。';

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    JobsOverlay(),
    title: 'Custom Overlay Demo',
  ),
);

class JobsOverlay extends StatefulWidget {
  const JobsOverlay({super.key});

  @override
  State<JobsOverlay> createState() => _CustomOverlayDemoState();
}

class _CustomOverlayDemoState extends State<JobsOverlay> {
  OverlayEntry? _overlayEntry;

  OverlayEntry _createOverlayEntry() {
    return OverlayEntry(
      builder: (context) => Positioned.fill(
        child: SafeArea(
          minimum: EdgeInsets.all(16.dr),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 480.dw,
              ),
              child: SingleChildScrollView(
                child: Material(
                  elevation: 4.0.dr,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0.dr),
                  ),
                  child: Container(
                    decoration: DemoDecorations.rounded(
                      color: Theme.of(context).colorScheme.surface,
                      radius: 10.0.dr,
                    ),
                    padding: EdgeInsets.all(20.0.dr),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        LegacyText(
                          'This is a custom overlay',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        SizedBox(
                          height: 10.dh,
                        ),
                        ElevatedButton(
                          onPressed: () {
                            _overlayEntry?.remove();
                            _overlayEntry = null;
                          },
                          child: const LegacyText('Close'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showOverlay(BuildContext context) {
    if (_overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    }

    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => _showOverlay(context),
      child: const LegacyText('Show Custom Overlay'),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('自定义浮层'),
    ),
    body: SafeArea(
      child: const Center(
        child: JobsOverlay(),
      ),
    ),
  ),
);
