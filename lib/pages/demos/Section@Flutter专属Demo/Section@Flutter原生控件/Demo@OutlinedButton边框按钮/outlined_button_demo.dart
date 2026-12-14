import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：操作带轮廓的按钮，观察点击和长按反馈。轮廓线由 style 中的 side 控制，文字保持主题前景色。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@OutlinedButton边框按钮/outlined_button_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'OutlinedButton',
    home: OutlinedButtonTeachingDemo(),
  ),
);

const outlinedButtonDescription =
    '操作带轮廓的按钮，观察点击和长按反馈。轮廓线由 style 中的 side 控制，文字保持主题前景色。';

class OutlinedButtonTeachingDemo extends StatefulWidget {
  const OutlinedButtonTeachingDemo({super.key});

  @override
  State<OutlinedButtonTeachingDemo> createState() =>
      _OutlinedButtonTeachingDemoState();
}

class _OutlinedButtonTeachingDemoState
    extends State<OutlinedButtonTeachingDemo> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('OutlinedButton'),
        description: outlinedButtonDescription,
      ),
      body: SafeArea(
        child: Center(
          child: OutlinedButton(
            key: const ValueKey('outlined-button-example'), // 组件身份。
            onPressed: () => setState(() => count++), // 短按时累计次数，传 null 可禁用。
            onLongPress: () => setState(() => count = 0), // 长按重置计数。
            onHover: null, // 指针悬停状态回调。
            onFocusChange: null, // 键盘焦点变化回调。
            style: OutlinedButton.styleFrom(
              // 统一指定描边、字号和最小尺寸。
              foregroundColor: colors.primary,
              side: BorderSide(
                color: colors.outline,
                width: scale.radius(1.5),
              ),
              minimumSize: Size(
                scale.width(100),
                scale.height(48),
              ),
              textStyle: AppTextStyles.sized(
                fontSize: scale.font(18),
              ),
            ),
            focusNode: null, // 可传外部焦点节点。
            autofocus: false, // 进入时不自动争取焦点。
            clipBehavior: Clip.antiAlias, // 平滑裁剪越过按钮形状的子内容。
            statesController: null, // 可外部读取或更新按钮交互状态。
            child: Text('＋ $count'), // 按钮中显示的业务内容。
          ),
        ),
      ),
    );
  }
}
