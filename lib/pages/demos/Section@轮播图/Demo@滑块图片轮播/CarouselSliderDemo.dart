import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_flutter_base_config/commons/demo.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:jobs_runners/jobs_runners.dart';

// 作用：拖动或切换图片轮播，观察滑块和当前页联动。
// 独立运行：flutter run -t "lib/pages/demos/Section@轮播图/Demo@滑块图片轮播/CarouselSliderDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '滑块图片轮播',
);

const demoDescription = '拖动或切换图片轮播，观察滑块和当前页联动。';

// 公共测试器路径

// 此案例演示了利用carousel_slider实现轮播图效果。
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    CarouselDemo(),
    title: 'Carousel Demo',
  ),
);

// 展示轮播图的页面
class CarouselDemo extends StatelessWidget {
  static const imgList = <ImageProvider>[
    ...AppImages.carousel,
    NetworkImage('https://imgs.699pic.com/images/500/362/891.jpg!list1x.v2'),
    NetworkImage(
      'https://pic.huitu.com/pic/20230531/3248670_20230531151554010203_0.jpg',
    ),
  ];
  const CarouselDemo({super.key});
  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Carousel Slider Demo'),
      ),
      body: Center(
        child: CarouselSlider(
          options: CarouselOptions(
            autoPlay: true,
            aspectRatio: 2.0,
            enlargeCenterPage: true,
          ),
          items: imgList
              .map(
                (item) => Center(
                  child: item is NetworkImage
                      ? legacyNetworkImage(
                          item.url,
                          fit: BoxFit.cover,
                          width: demoScale.width(1000),
                        )
                      : Image(
                          image: item,
                          fit: BoxFit.cover,
                          width: demoScale.width(1000),
                        ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'CarouselSliderDemo',
);
