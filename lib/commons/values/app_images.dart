import 'package:flutter/widgets.dart';

// 作用：将常用图片封装为可直接交给 Image 的图片资源。

/// AssetImage 是图片提供器。传给 Image(image: ...) 后，Flutter 会从
/// pubspec.yaml 登记的资源里读取图片，并自动选择匹配屏幕像素密度的变体。
abstract final class AppImages {
  static const homeLogo = AssetImage('assets/Images/jobs-home-icon.png');
  static const debugPanelButton = AssetImage(
    'assets/Images/JobsDebugPanelButton.png',
  );

  static const flower = AssetImage('assets/Images/flower.png');

  static const carouselFirst = AssetImage(
    'assets/Images/CarouselAssets/slide1.png',
  );
  static const carouselSecond = AssetImage(
    'assets/Images/CarouselAssets/slide2.png',
  );
  static const carousel = [carouselFirst, carouselSecond];

  static const welcome = AssetImage(
    'assets/Images/AppLaunchAssets/appLaunch_welcome.png',
  );
  static const welcomeAnimation = AssetImage(
    'assets/Images/AppLaunchAssets/appLaunch_welcome.gif',
  );
  static const welcomeVideoPoster = AssetImage(
    'assets/Video/AppLaunchAssets/appLaunch_welcome_poster.jpg',
  );
}
