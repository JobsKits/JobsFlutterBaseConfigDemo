import 'dart:io';
import 'package:video_player/video_player.dart';

// 作用：在支持 dart:io 的平台为本地视频文件创建控制器。

VideoPlayerController fileVideoController(String path) {
  return VideoPlayerController.file(File(path));
}
