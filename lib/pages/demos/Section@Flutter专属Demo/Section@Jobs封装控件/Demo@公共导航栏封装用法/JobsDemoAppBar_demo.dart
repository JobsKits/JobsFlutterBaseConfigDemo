import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsDemoAppBar 复用原生 AppBar 参数，统一提供全局主题切换和说明页。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@公共导航栏封装用法/JobsDemoAppBar_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsDemoAppBar',
    home: JobsDemoAppBarTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsDemoAppBar 复用原生 AppBar 参数，统一提供全局主题切换和说明页。';

class JobsDemoAppBarTeachingDemo extends StatelessWidget {
  const JobsDemoAppBarTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        key: const ValueKey('demo-app-bar'), // 标识导航栏实例。
        leading: null, // 左侧控件；留空时可由路由自动补返回按钮。
        automaticallyImplyLeading: true, // 允许自动生成左侧控件。
        title: const Text('JobsDemoAppBar'), // 导航栏标题。
        actions: const [], // 页面业务动作，由公共菜单承接。
        description: demoDescription, // 问号按钮打开的说明内容。
        actionHost: false, // 存在捕获宿主时，可将动作委托给外层。
        automaticallyImplyActions: true, // 是否允许 Scaffold 自动推断尾侧动作。
        flexibleSpace: null, // 放在工具栏后面的弹性区域。
        bottom: null, // 导航栏底部的 PreferredSizeWidget。
        elevation: 0, // 常态的投影高度。
        scrolledUnderElevation: scale.height(2), // 内容滚到栏下时的投影高度。
        notificationPredicate:
            defaultScrollNotificationPredicate, // 筛选可触发滚动遮叠的通知。
        shadowColor: colors.shadow, // 投影颜色。
        surfaceTintColor: colors.surfaceTint, // 海拔变化的表面叠色。
        shape: Border(
          bottom: BorderSide(
            color: colors.outlineVariant,
            width: scale.height(1),
          ),
        ), // 导航栏形状与边框。
        backgroundColor: colors.surface, // 导航栏的主题背景。
        foregroundColor: colors.onSurface, // 导航栏的默认前景色。
        iconTheme: IconThemeData(
          color: colors.onSurface,
          size: scale.radius(24),
        ), // 普通图标样式。
        actionsIconTheme: IconThemeData(
          color: colors.onSurface,
          size: scale.radius(24),
        ), // 右侧动作的图标样式。
        primary: true, // 为顶部系统状态栏预留安全区。
        centerTitle: false, // 标题对齐方式。
        excludeHeaderSemantics: false, // 是否取消标题的无障碍头部语义。
        titleSpacing: scale.width(16), // 标题与两侧内容的水平间距。
        toolbarOpacity: 1, // 主工具栏不透明度。
        bottomOpacity: 1, // 底部子栏不透明度。
        toolbarHeight: scale.height(56), // 工具栏高度。
        leadingWidth: scale.width(56), // 左侧控件区域宽度。
        toolbarTextStyle: AppTextStyles.text(
          fontSize: scale.font(14),
          color: colors.onSurface,
        ), // 除标题外的默认工具栏文字样式。
        titleTextStyle: AppTextStyles.text(
          fontSize: scale.font(20),
          color: colors.onSurface,
        ), // 标题文字样式。
        systemOverlayStyle: null, // 留空时根据当前背景推断状态栏样式。
        forceMaterialTransparency: false, // 是否将栏材质设为透明。
        useDefaultSemanticsOrder: true, // 使用默认的无障碍遍历顺序。
        clipBehavior: Clip.none, // 导航栏裁切策略。
        actionsPadding: EdgeInsets.only(
          right: scale.width(8),
        ), // 尾侧动作外部边距。
        animateColor: true, // 启用导航栏颜色变化动画。
      ),
      body: const SizedBox.expand(),
    );
  }
}
