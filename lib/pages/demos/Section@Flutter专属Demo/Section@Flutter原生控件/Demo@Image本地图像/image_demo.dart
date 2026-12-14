import 'package:jobs_flutter_base_config/commons/demo.dart';

// 作用：从随应用打包的资源读取图片，观察尺寸约束、缩放与对齐。示例在图像加载失败时显示本地替代内容。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@Image本地图像/image_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'Image',
    home: ImageTeachingDemo(),
  ),
);

const imageDescription = '从随应用打包的资源读取图片，观察尺寸约束、缩放与对齐。示例在图像加载失败时显示本地替代内容。';

class ImageTeachingDemo extends StatelessWidget {
  const ImageTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('Image'),
        description: imageDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Image(
            key: const ValueKey('image-example'), // 组件身份。
            image: AppImages.flower, // 图像来源，这里复用已打包资源。
            frameBuilder: null, // 可在图像解码各帧时包装显示结果。
            loadingBuilder: null, // 可根据图像加载进度构建占位内容。
            errorBuilder:
                (
                  _,
                  _,
                  _,
                ) => Icon(
                  // 资源读取或解码失败时显示本地图标。
                  Icons.broken_image_outlined,
                  size: scale.radius(40),
                  color: colors.error,
                ),
            semanticLabel: '🌼', // 无障碍对图像内容的描述。
            excludeFromSemantics: false, // 保留上述读屏描述。
            width: scale.width(224), // 图像展示区域的宽度。
            height: scale.height(144), // 图像展示区域的高度。
            color: null, // 可用主题色为图片着色。
            opacity: null, // 可通过动画改变图像绘制透明度。
            colorBlendMode: BlendMode.srcIn, // 指定 color 时的颜色混合规则。
            fit: BoxFit.contain, // 保持宽高比并完整放入显示区域。
            alignment: Alignment.center, // 图像在显示区域内的对齐。
            repeat: ImageRepeat.noRepeat, // 空余区域不平铺图像。
            centerSlice: null, // 可指定九宫格拉伸的中心区域。
            matchTextDirection: false, // 当阅读方向从右向左时也不镜像图片。
            gaplessPlayback: false, // 更换图源时不保留上一张图。
            isAntiAlias: true, // 平滑图像绘制边缘。
            filterQuality: FilterQuality.medium, // 图像缩放时的采样质量。
          ),
        ),
      ),
    );
  }
}
