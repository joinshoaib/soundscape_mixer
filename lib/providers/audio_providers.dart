import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/audio_mixer_service.dart';
import '../audio/sleep_timer_service.dart';
import '../audio/soundscape_handler.dart';

// audio_service handler — set at boot in main.dart
late SoundscapeHandler globalAudioHandler;

final audioMixerProvider = ChangeNotifierProvider<AudioMixerService>((ref) {
  final mixer = AudioMixerService();
  ref.onDispose(mixer.dispose);
  return mixer;
});

final sleepTimerProvider = ChangeNotifierProvider<SleepTimerService>((ref) {
  final timer = SleepTimerService();
  ref.onDispose(timer.dispose);
  return timer;
});

// Convenience: access the audio handler from anywhere
final audioHandlerProvider = Provider<SoundscapeHandler>((ref) {
  return globalAudioHandler;
});
