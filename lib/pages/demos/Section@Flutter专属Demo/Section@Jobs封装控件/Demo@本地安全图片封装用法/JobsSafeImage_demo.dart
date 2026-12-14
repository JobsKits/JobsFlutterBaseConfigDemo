import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@媒体与设备/Demo@安全图片加载/JobsSafeImage.dart';
import 'package:jobs_flutter_base_config/commons/demo.dart';

// 作用：演示 JobsSafeImage 使用工程内置资源，切换到不存在的文件名即可查看加载失败后显示的本地替代控件。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@本地安全图片封装用法/JobsSafeImage_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsSafeImage',
    home: JobsSafeImageTeachingDemo(),
  ),
);

const demoDescription =
    '演示 JobsSafeImage 使用工程内置资源，切换到不存在的文件名即可查看加载失败后显示的本地替代控件。';

class JobsSafeImageTeachingDemo extends StatefulWidget {
  const JobsSafeImageTeachingDemo({super.key});

  @override
  State<JobsSafeImageTeachingDemo> createState() =>
      _JobsSafeImageTeachingDemoState();
}

class _JobsSafeImageTeachingDemoState extends State<JobsSafeImageTeachingDemo> {
  bool _missing = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsSafeImage'),
        description: demoDescription,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JobsSafeImage(
              key: const ValueKey('preview'), // 标识图片实例。
              assetPath: _missing
                  ? 'assets/Images/missing.png'
                  : AppImages.flower.assetName, // 工程打包的资源路径。
              width: scale.width(184), // 图片展示区域的宽度。
              height: scale.height(164), // 图片展示区域的高度。
              fit: BoxFit.contain, // 完整显示图片并保持宽高比。
              fallback: SizedBox(
                width: scale.width(184),
                height: scale.height(164),
                child: Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: colors.onSurfaceVariant,
                    size: scale.radius(42),
                  ),
                ),
              ), // 解码或资源查找失败时显示的视图。
            ),
            SizedBox(
              height: scale.height(12),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _missing = !_missing),
              child: Text(
                _missing ? 'Use bundled image' : 'Show fallback',
                style: AppTextStyles.sized(
                  fontSize: scale.font(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
