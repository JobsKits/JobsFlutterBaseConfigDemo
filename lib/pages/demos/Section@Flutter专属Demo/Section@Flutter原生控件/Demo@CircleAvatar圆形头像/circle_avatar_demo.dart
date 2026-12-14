import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：用本地姓名缩写展示空头像样式。提供图片时，可分别配置前景、背景和各自的失败处理。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@CircleAvatar圆形头像/circle_avatar_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'CircleAvatar',
    home: CircleAvatarTeachingDemo(),
  ),
);

const circleAvatarDescription = '用本地姓名缩写展示空头像样式。提供图片时，可分别配置前景、背景和各自的失败处理。';

class CircleAvatarTeachingDemo extends StatelessWidget {
  const CircleAvatarTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('CircleAvatar'),
        description: circleAvatarDescription,
      ),
      body: SafeArea(
        child: Center(
          child: CircleAvatar(
            key: const ValueKey('circle-avatar-example'), // 组件身份。
            backgroundColor: colors.primaryContainer, // 未覆盖区域的圆形底色。
            backgroundImage: null, // 背景图源，可使用本地 AssetImage。
            foregroundImage: null, // 优先画在上方的图源，可使用本地 AssetImage。
            onBackgroundImageError: null, // 仅指定 backgroundImage 时设置错误回调。
            onForegroundImageError: null, // 仅指定 foregroundImage 时设置错误回调。
            foregroundColor: colors.onPrimaryContainer, // 子文本和图标的默认前景色。
            radius: scale.radius(44), // 直接指定半径时不能再给半径上、下限。
            minRadius: null, // 半径下限，仅在 radius 未设定时使用。
            maxRadius: null, // 半径上限，仅在 radius 未设定时使用。
            child: Text(
              'JD',
              style: AppTextStyles.sized(
                fontSize: scale.font(26),
              ),
            ), // 图片下方的内容。
          ),
        ),
      ),
    );
  }
}
