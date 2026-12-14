import 'package:audioplayers/audioplayers.dart';

// 作用：将交互提示音封装为播放器可直接使用的音频资源。

abstract final class AppSounds {
  static AssetSource get spin => AssetSource('Sounds/spin.mp3');
}
