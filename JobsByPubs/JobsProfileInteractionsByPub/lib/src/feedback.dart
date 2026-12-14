import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

// 作用：为资料相关操作提供声音和触感反馈。

class JobsInteractionFeedback {
  final AudioPlayer _sound = AudioPlayer();

  void play() {
    unawaited(HapticFeedback.lightImpact());
    unawaited(
      _sound
          .play(
            AssetSource('packages/jobs_profile_interactions/assets/whoosh.wav'),
          )
          .catchError((Object _) {}),
    );
  }

  void dispose() {
    unawaited(_sound.dispose());
  }
}
