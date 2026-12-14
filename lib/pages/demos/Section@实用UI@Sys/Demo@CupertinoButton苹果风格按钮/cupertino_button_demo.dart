import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoButtonSize;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：按下按钮时观察 iOS 风格的透明度反馈。点击增加本地计数，长按恢复初始值。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用UI@Sys/Demo@CupertinoButton苹果风格按钮/cupertino_button_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CupertinoButton',
    home: CupertinoButtonTeachingDemo(),
  ),
);

const cupertinoButtonDescription = '按下按钮时观察 iOS 风格的透明度反馈。点击增加本地计数，长按恢复初始值。';

class CupertinoButtonTeachingDemo extends StatefulWidget {
  const CupertinoButtonTeachingDemo({super.key});

  @override
  State<CupertinoButtonTeachingDemo> createState() =>
      _CupertinoButtonTeachingDemoState();
}

class _CupertinoButtonTeachingDemoState
    extends State<CupertinoButtonTeachingDemo> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CupertinoButton'),
        description: cupertinoButtonDescription,
      ),
      body: SafeArea(
        child: Center(
          child: CupertinoButton(
            key: const ValueKey('cupertino-button-example'), // 组件身份。
            sizeStyle: CupertinoButtonSize.large, // 采用大号按钮默认样式。
            padding: EdgeInsets.symmetric(
              horizontal: scale.width(18),
              vertical: scale.height(12),
            ), // 内边距。
            color: colors.primary, // 按钮启用时的背景色。
            foregroundColor: colors.onPrimary, // 按钮内容的前景色。
            disabledColor: colors.surfaceContainerHighest, // 按钮禁用时的背景色。
            // minSize 已弃用，应通过 minimumSize 指定完整宽高。
            minimumSize: Size(
              scale.width(88),
              scale.height(48),
            ), // 最小按钮宽高。
            pressedOpacity: 0.65, // 被按住时的目标透明度。
            borderRadius: BorderRadius.circular(scale.radius(12)), // 按钮圆角。
            alignment: Alignment.center, // 内容在按钮区域内居中。
            focusColor: colors.onPrimary, // 获得键盘焦点时的强调颜色。
            focusNode: null, // 可由外部提供键盘焦点节点。
            onFocusChange: null, // 可监听焦点切换。
            autofocus: false, // 页面出现时不主动获得焦点。
            mouseCursor: SystemMouseCursors.click, // 桌面悬停时使用点击指针。
            onLongPress: () => setState(() => count = 0), // 长按重置计数。
            onPressed: () => setState(() => count++), // 短按增加计数。
            child: Text(
              '＋ $count',
              style: AppTextStyles.sized(
                fontSize: scale.font(18),
              ),
            ), // 本地按钮内容。
          ),
        ),
      ),
    );
  }
}
