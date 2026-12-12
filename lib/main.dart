import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio/audio_mixer_service.dart';
import 'audio/soundscape_handler.dart';
import 'providers/audio_providers.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  final mixer = AudioMixerService();
  final handler = await AudioService.init(
    builder: () => SoundscapeHandler(mixer),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.vertexline.soundscape_mixer.audio',
      androidNotificationChannelName: 'Soundscape Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  ) as SoundscapeHandler;
  globalAudioHandler = handler;

  session.interruptionEventStream.listen((event) {
    if (event.begin) {
      switch (event.type) {
        case AudioInterruptionType.duck:
          mixer.setMasterVolume(mixer.masterVolume * 0.3);
          break;
        case AudioInterruptionType.pause:
        case AudioInterruptionType.unknown:
          mixer.pauseAll();
          break;
      }
    } else {
      switch (event.type) {
        case AudioInterruptionType.duck:
          mixer.setMasterVolume(1.0);
          break;
        case AudioInterruptionType.pause:
          mixer.resumeAll();
          break;
        case AudioInterruptionType.unknown:
          break;
      }
    }
  });

  session.becomingNoisyEventStream.listen((_) => mixer.pauseAll());

  runApp(
    ProviderScope(
      overrides: [
        audioMixerProvider.overrideWith((ref) {
          ref.onDispose(mixer.dispose);
          return mixer;
        }),
      ],
      child: const _App(),
    ),
  );
}

class _App extends StatelessWidget {
  const _App();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Soundscape Mixer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const HomeScreen(),
    );
  }
}
