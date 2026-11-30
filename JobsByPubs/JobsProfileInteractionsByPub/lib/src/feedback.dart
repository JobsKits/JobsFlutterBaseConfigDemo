import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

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
