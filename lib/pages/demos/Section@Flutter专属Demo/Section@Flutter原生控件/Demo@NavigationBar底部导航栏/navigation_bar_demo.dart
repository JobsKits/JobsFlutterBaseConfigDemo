import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：点底部三个目的地，观察选中标签、指示背景和内容区域更新。当前目的地索引由本页持有。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@NavigationBar底部导航栏/navigation_bar_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'NavigationBar',
    home: NavigationBarTeachingDemo(),
  ),
);

const navigationBarDescription = '点底部三个目的地，观察选中标签、指示背景和内容区域更新。当前目的地索引由本页持有。';

class NavigationBarTeachingDemo extends StatefulWidget {
  const NavigationBarTeachingDemo({super.key});

  @override
  State<NavigationBarTeachingDemo> createState() =>
      _NavigationBarTeachingDemoState();
}

class _NavigationBarTeachingDemoState extends State<NavigationBarTeachingDemo> {
  int index = 0;
  static const labels = ['A', 'B', 'C'];

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('NavigationBar'),
        description: navigationBarDescription,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  labels[index],
                  style: AppTextStyles.text(
                    fontSize: scale.font(40),
                    color: colors.onSurface,
                  ),
                ),
              ),
            ),
            NavigationBar(
              key: const ValueKey('navigation-bar-example'), // 组件身份。
              animationDuration: const Duration(
                milliseconds: 220,
              ), // 切换目的地的动画时长。
              selectedIndex: index, // 选中目标在 destinations 中的下标。
              onDestinationSelected: (value) =>
                  setState(() => index = value), // 切换时更新本地选中索引。
              backgroundColor: colors.surfaceContainerHigh, // 导航栏的背景色。
              elevation: scale.radius(2), // 导航栏表面的海拔。
              shadowColor: colors.shadow, // 海拔产生的投影颜色。
              surfaceTintColor: colors.surfaceTint, // 按海拔混入的表面色调。
              indicatorColor: colors.primaryContainer, // 当前目标图标后方的选中底色。
              indicatorShape: const StadiumBorder(), // 各目标的选中指示形状。
              height: scale.height(74), // 整条导航栏的高度。
              labelBehavior:
                  NavigationDestinationLabelBehavior.alwaysShow, // 始终显示每一个标签。
              overlayColor: WidgetStatePropertyAll(
                colors.primary.withValues(
                  alpha: 0.12,
                ),
              ), // 交互覆盖色。
              labelTextStyle: WidgetStateProperty.resolveWith(
                // 根据选中状态解析标签样式。
                (states) => AppTextStyles.text(
                  fontSize: scale.font(14),
                  color: states.contains(WidgetState.selected)
                      ? colors.onSurface
                      : colors.onSurfaceVariant,
                ),
              ),
              labelPadding: EdgeInsets.only(
                top: scale.height(4),
              ), // 图标和标签之间的留白。
              maintainBottomViewPadding: false, // 根据键盘等环境改变底部安全区。
              destinations: [
                // 可切换的导航目的地。
                for (final (destination, icon) in [
                  Icons.home_outlined,
                  Icons.bookmark_outline,
                  Icons.person_outline,
                ].indexed)
                  NavigationDestination(
                    icon: Icon(
                      icon,
                      size: scale.radius(24),
                    ),
                    label: labels[destination],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
