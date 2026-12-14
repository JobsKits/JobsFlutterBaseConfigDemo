import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：聚焦示例并按键，观察物理键盘事件及其反馈。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用工具集/Demo@键盘事件监听/Keyboard.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '键盘事件监听',
);

const demoDescription = '聚焦示例并按键，观察物理键盘事件及其反馈。';

/// 利用WidgetsBindingObserver监听键盘事件
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    KeyboardDemo(),
    title: 'XXX',
  ),
);

class KeyboardDemo extends StatefulWidget {
  const KeyboardDemo({super.key});
  @override
  State<KeyboardDemo> createState() => _KeyboardDemoState();
}

class _KeyboardDemoState extends State<KeyboardDemo>
    with WidgetsBindingObserver {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  double _keyboardHeight = 0.0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    setState(() {
      _keyboardHeight = keyboardHeight;
    });
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Padding(
      padding: EdgeInsets.all(demoScale.radius(16.0)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextField(
            controller: _textController,
            focusNode: _focusNode,
            decoration: legacyInputDecoration(
              context,
              InputDecoration(
                hintText: 'Tap the buttons to show/hide keyboard',
              ),
            ),
          ),
          SizedBox(
            height: demoScale.height(20),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton(
                onPressed: () {
                  FocusScope.of(context).requestFocus(_focusNode);
                },
                child: const LegacyText('Show Keyboard'),
              ),
              ElevatedButton(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                },
                child: const LegacyText('Hide Keyboard'),
              ),
            ],
          ),
          SizedBox(
            height: demoScale.height(20),
          ),
          LegacyText('Keyboard Height: $_keyboardHeight'),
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
      title: const LegacyText('键盘事件监听'),
    ),
    body: SafeArea(
      child: const KeyboardDemo(),
    ),
  ),
);
