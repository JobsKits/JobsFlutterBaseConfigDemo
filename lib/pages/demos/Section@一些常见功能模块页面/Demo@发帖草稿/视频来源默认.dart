import 'package:video_player/video_player.dart';

// 作用：为浏览器等平台提供草稿视频来源。

Future<VideoPlayerController> draftVideoController(String source) async =>
    VideoPlayerController.networkUrl(Uri.parse(source));
