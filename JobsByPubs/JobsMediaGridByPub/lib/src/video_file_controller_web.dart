import 'package:video_player/video_player.dart';

// 作用：在浏览器为可访问的视频地址创建控制器。

VideoPlayerController fileVideoController(String path) {
  return VideoPlayerController.networkUrl(Uri.parse(path));
}
