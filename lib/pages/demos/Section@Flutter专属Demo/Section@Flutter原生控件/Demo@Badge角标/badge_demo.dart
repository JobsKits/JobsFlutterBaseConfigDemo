import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：为已有图标附加计数角标。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Badge角标/badge_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Badge',
    home: BadgeTeachingDemo(),
  ),
);

const badgeDescription =
    '为已有图标附加计数角标。label 为空时显示小圆点，alignment 和 offset 控制角标与图标的相对位置。';

class BadgeTeachingDemo extends StatelessWidget {
  const BadgeTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Badge'),
        description: badgeDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Badge(
            key: const ValueKey('badge-example'), // 组件身份。
            backgroundColor: colors.error, // 角标背景色。
            textColor: colors.onError, // 角标文字默认颜色。
            smallSize: scale.radius(7), // 无文字小圆点的直径。
            largeSize: scale.radius(20), // 带文字角标的高度和最小宽度。
            textStyle: AppTextStyles.sized(
              fontSize: scale.font(12),
            ), // 角标字体样式。
            padding: EdgeInsets.symmetric(
              horizontal: scale.width(5),
            ), // 文字两侧的留白。
            alignment: AlignmentDirectional.topEnd, // 相对于子组件逻辑坐标的锚点。
            offset: Offset(
              scale.width(4),
              -scale.height(4),
            ), // 在对齐位置上微调。
            label: const Text('12'), // 角标内容，省略后仅显示小圆点。
            isLabelVisible: true, // 是否显示角标。
            child: Icon(
              Icons.notifications_outlined,
              size: scale.radius(48),
            ), // 被标记的子组件。
          ),
        ),
      ),
    );
  }
}
