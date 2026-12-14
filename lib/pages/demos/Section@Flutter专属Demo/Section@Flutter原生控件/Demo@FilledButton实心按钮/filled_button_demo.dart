import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击按键增加计数，长按重置计数。颜色、形状、字号和内边距可以通过按钮样式统一设置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@FilledButton实心按钮/filled_button_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'FilledButton',
    home: FilledButtonTeachingDemo(),
  ),
);

const filledButtonDescription = '点击按键增加计数，长按重置计数。颜色、形状、字号和内边距可以通过按钮样式统一设置。';

class FilledButtonTeachingDemo extends StatefulWidget {
  const FilledButtonTeachingDemo({super.key});

  @override
  State<FilledButtonTeachingDemo> createState() =>
      _FilledButtonTeachingDemoState();
}

class _FilledButtonTeachingDemoState extends State<FilledButtonTeachingDemo> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('FilledButton'),
        description: filledButtonDescription,
      ),
      body: SafeArea(
        child: Center(
          child: FilledButton(
            key: const ValueKey('filled-button-example'), // 组件身份。
            onPressed: () => setState(() => count++), // 短按回调，传 null 可禁用。
            onLongPress: () => setState(() => count = 0), // 长按回调。
            onHover: null, // 指针进入或离开时的回调。
            onFocusChange: null, // 焦点状态变化时的回调。
            style: FilledButton.styleFrom(
              // 配置填充按钮的外观和尺寸。
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              minimumSize: Size(
                scale.width(100),
                scale.height(48),
              ),
              textStyle: AppTextStyles.sized(
                fontSize: scale.font(18),
              ),
            ),
            focusNode: null, // 外部可传入焦点节点以控制键盘焦点。
            autofocus: false, // 进入页面时不主动申请焦点。
            clipBehavior: Clip.antiAlias, // 裁剪按钮边界之外的子内容。
            statesController: null, // 可从外部监听或控制按钮状态。
            child: Text('＋ $count'), // 显示在按钮内的本地内容。
          ),
        ),
      ),
    );
  }
}
