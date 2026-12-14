import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScaledNumber;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：打开浮层并查看坐标、锚点与覆盖布局的关系。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@浮层布局教学/Overlay.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '浮层布局教学',
);

const demoDescription = '打开浮层并查看坐标、锚点与覆盖布局的关系。';

// 公共测试器路径

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    MyHomePage(),
    title: 'Flutter Overlay Demo',
  ),
);

/// 在插入新的Overlay前，检查是否已有Overlay存在，如果存在则移除它。
/// 这样就确保了每次点击按钮时，只会显示一个Overlay，并且关闭按钮可以正常工作。
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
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
                  color: Colors.transparent,
                  child: Container(
                    padding: EdgeInsets.all(20.dr),
                    decoration: DemoDecorations.elevated(
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      radius: 10.dr,
                      blurRadius: 10.dr,
                      offset: Offset(2.dw, 2.dh),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LegacyText(
                          'This is an Overlay',
                          style: AppTextStyles.text(
                            fontSize: 20.dsp,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(
                          height: 10.dh,
                        ),
                        ElevatedButton(
                          onPressed: () {
                            _removeOverlay();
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

  void _showOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry?.remove();
    }
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: _showOverlay,
        child: const LegacyText('Show Overlay'),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'Overlay',
);
