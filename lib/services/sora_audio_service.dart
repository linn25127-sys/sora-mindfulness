import 'package:flutter/services.dart';

class SoraAudioService {
  SoraAudioService._();
  static final SoraAudioService instance = SoraAudioService._();

  static const MethodChannel _channel = MethodChannel('sora/audio_engine');

  Future<void> sync({
    required bool playing,
    required double masterGain,
    required String songId,
    required double songVolume,
    required Map<String, double> layers,
  }) async {
    try {
      await _channel.invokeMethod<bool>('update', {
        'playing': playing,
        'masterGain': masterGain,
        'songId': songId,
        'songVolume': songVolume,
        'layers': layers,
      });
    } on MissingPluginException {
      // Safe no-op during widget tests or non-Android previews.
    } catch (_) {
      // Ignore transient platform channel errors.
    }
  }

  Future<void> stop() async {
    try {
      await _channel.invokeMethod<bool>('stop');
    } catch (_) {
      // Safe no-op.
    }
  }
}
