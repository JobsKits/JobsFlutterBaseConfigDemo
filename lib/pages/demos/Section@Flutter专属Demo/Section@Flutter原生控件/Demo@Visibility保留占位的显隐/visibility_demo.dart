import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点击按钮切换色块的可见性。示例保留布局空间与子组件状态，同时关闭隐藏内容的交互与读屏语义。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Visibility保留占位的显隐/visibility_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Visibility',
    home: VisibilityTeachingDemo(),
  ),
);

const visibilityDescription = '点击按钮切换色块的可见性。示例保留布局空间与子组件状态，同时关闭隐藏内容的交互与读屏语义。';

class VisibilityTeachingDemo extends StatefulWidget {
  const VisibilityTeachingDemo({super.key});

  @override
  State<VisibilityTeachingDemo> createState() => _VisibilityTeachingDemoState();
}

class _VisibilityTeachingDemoState extends State<VisibilityTeachingDemo> {
  bool shown = true;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Visibility'),
        description: visibilityDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: scale.height(12),
            children: [
              Visibility(
                key: const ValueKey('visibility-example'), // 组件身份。
                replacement: const SizedBox.shrink(), // 不保留尺寸时显示的替代内容。
                visible: shown, // 是否绘制当前子组件。
                maintainState: true, // 隐藏后继续保留子组件的状态。
                maintainAnimation: true, // 隐藏后仍保持子组件动画。
                maintainSize: true, // 隐藏后保留原有布局尺寸。
                maintainSemantics: false, // 隐藏时移除读屏语义。
                maintainInteractivity: false, // 隐藏时禁止手势命中。
                maintainFocusability: false, // 隐藏时禁止获得键盘焦点。
                child: SizedBox(
                  // 需要切换可见性的子组件。
                  width: scale.width(120),
                  height: scale.height(64),
                  child: ColoredBox(
                    color: colors.primary,
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: () => setState(() => shown = !shown),
                child: Text(
                  shown ? '●' : '○',
                  style: AppTextStyles.sized(
                    fontSize: scale.font(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
