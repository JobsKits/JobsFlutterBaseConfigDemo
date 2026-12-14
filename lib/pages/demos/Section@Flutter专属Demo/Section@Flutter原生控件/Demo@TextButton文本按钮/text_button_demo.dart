import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击文本按钮累计次数，长按重置。它通常用于不需要底色和边框的操作，仍保留焦点和按压反馈。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@TextButton文本按钮/text_button_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'TextButton',
    home: TextButtonTeachingDemo(),
  ),
);

const textButtonDescription = '点击文本按钮累计次数，长按重置。它通常用于不需要底色和边框的操作，仍保留焦点和按压反馈。';

class TextButtonTeachingDemo extends StatefulWidget {
  const TextButtonTeachingDemo({super.key});

  @override
  State<TextButtonTeachingDemo> createState() => _TextButtonTeachingDemoState();
}

class _TextButtonTeachingDemoState extends State<TextButtonTeachingDemo> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('TextButton'),
        description: textButtonDescription,
      ),
      body: SafeArea(
        child: Center(
          child: TextButton(
            key: const ValueKey('text-button-example'), // 组件身份。
            onPressed: () => setState(() => count++), // 短按时累计次数。
            onLongPress: () => setState(() => count = 0), // 长按时恢复初始次数。
            onHover: null, // 指针进入或离开时的回调。
            onFocusChange: null, // 焦点变化时的回调。
            style: TextButton.styleFrom(
              // 设置主题前景、字号和最小点击区域。
              foregroundColor: colors.primary,
              minimumSize: Size(
                scale.width(100),
                scale.height(48),
              ),
              textStyle: AppTextStyles.sized(
                fontSize: scale.font(18),
              ),
            ),
            focusNode: null, // 由组件内部管理焦点节点。
            autofocus: false, // 不自动获得初始焦点。
            clipBehavior: Clip.none, // 保留默认不裁剪行为。
            statesController: null, // 允许外部观察或管理交互状态。
            isSemanticButton: true, // 将该控件标记为无障碍按钮。
            child: Text('＋ $count'), // 要呈现的子组件。
          ),
        ),
      ),
    );
  }
}
