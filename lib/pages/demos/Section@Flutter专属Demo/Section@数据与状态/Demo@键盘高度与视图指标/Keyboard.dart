import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：显示、隐藏软键盘，观察视图 inset 与键盘高度同步变化。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@键盘高度与视图指标/Keyboard.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '键盘高度与视图指标',
);

const demoDescription = '显示、隐藏软键盘，观察视图 inset 与键盘高度同步变化。';

// 公共测试器路径

// 监听键盘实时的高度变化

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    KeyboardHeightScreen(),
    title: 'Keyboard Height Demo',
  ),
);

class KeyboardHeightScreen extends StatefulWidget {
  const KeyboardHeightScreen({super.key});

  @override
  State<KeyboardHeightScreen> createState() => _KeyboardHeightScreenState();
}

class _KeyboardHeightScreenState extends State<KeyboardHeightScreen>
    with WidgetsBindingObserver {
  double _keyboardHeight = 0.0;
  @override
  void initState() {
    super.initState();
    // 监听键盘弹出事件
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // 移除监听
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _keyboardVisibilityObserver();

  void _keyboardVisibilityObserver() {
    if (!mounted) return;
    final view = View.of(context);
    final bottom = view.viewInsets.bottom / view.devicePixelRatio;
    final bool isKeyboardVisible = bottom > 0;
    final double keyboardHeight = isKeyboardVisible ? bottom : 0.0;
    setState(() {
      _keyboardHeight = keyboardHeight;
    });
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Keyboard Height Demo'),
      ),
      // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
      body: GestureDetector(
        onTap: () {
          // 点击屏幕其他地方收起键盘
          FocusScope.of(context).unfocus();
        },
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                decoration: legacyInputDecoration(
                  context,
                  InputDecoration(
                    labelText: 'Keyboard input',
                  ),
                ),
              ),
              const LegacyText('Tap anywhere to dismiss the keyboard'),
              SizedBox(
                height: demoScale.height(20),
              ),
              LegacyText('Keyboard height: $_keyboardHeight'),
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
  title: 'Keyboard',
);
