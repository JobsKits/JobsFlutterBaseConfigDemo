import 'package:jobs_flutter_base_config/commons/index.dart' show AppImages;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:jobs_runners/jobs_runners.dart';

// 作用：滑动卡片轮播，查看图片位置和翻页反馈。
// 独立运行：flutter run -t "lib/pages/demos/Section@轮播图/Demo@卡片图片轮播/CardSwiperDemo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '卡片图片轮播',
);

const demoDescription = '滑动卡片轮播，查看图片位置和翻页反馈。';

// 公共测试器路径

// 此案例演示了利用card_swiper做的轮播图效果，可以自定义样式，可以设置自动播放，可以设置指示器样式等。
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    SwiperDemo(),
    title: 'Swiper Demo',
  ),
);

class SwiperDemo extends StatelessWidget {
  static const imgList = <ImageProvider>[
    ...AppImages.carousel,
    NetworkImage('https://imgs.699pic.com/images/500/362/891.jpg!list1x.v2'),
    NetworkImage(
      'https://pic.huitu.com/pic/20230531/3248670_20230531151554010203_0.jpg',
    ),
  ];

  const SwiperDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Swiper(
      itemCount: imgList.length,
      itemBuilder: (BuildContext context, int index) {
        final image = imgList[index];
        return image is NetworkImage
            ? legacyNetworkImage(
                image.url,
                fit: BoxFit.cover,
              )
            : Image(
                image: image,
                fit: BoxFit.cover,
              );
      },
      pagination: const SwiperPagination(),
      control: const SwiperControl(),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'CardSwiperDemo',
);
