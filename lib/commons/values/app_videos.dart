import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';
import 'app_images.dart';

// 作用：集中定义本地视频、封面和播放器控制器创建入口。

final class AppVideoAsset {
  const AppVideoAsset(
    this.path, {
    required this.poster,
  });

  final String path;
  final AssetImage poster;

  /// 页面先等待控制器的 initialize，在 State.dispose 中释放播放器资源。
  VideoPlayerController createController() => VideoPlayerController.asset(path);
}

abstract final class AppVideos {
  static const welcome = AppVideoAsset(
    'assets/Video/AppLaunchAssets/appLaunch_welcome.mp4',
    poster: AppImages.welcomeVideoPoster,
  );
}
