import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

import 'audio_mixer_service.dart';

class SoundscapeHandler extends BaseAudioHandler {
  final AudioMixerService mixer;

  SoundscapeHandler(this.mixer) {
    mixer.addListener(_syncPlaybackState);
  }

  void _syncPlaybackState() {
    if (!mixer.hasActiveSounds) {
      playbackState.add(
        PlaybackState(
          controls: [MediaControl.stop],
          processingState: AudioProcessingState.idle,
          playing: false,
        ),
      );
      mediaItem.add(null);
      return;
    }

    final count = mixer.activeCount;
    final names = mixer.activeTracks.values.map((t) => t.name).join(', ');
    mediaItem.add(
      MediaItem(
        id: 'mixer_active',
        title: 'Soundscape Mixer',
        artist: '$count sound${count == 1 ? "" : "s"} playing',
        album: names.length > 60 ? '${names.substring(0, 60)}…' : names,
      ),
    );

    playbackState.add(
      PlaybackState(
        controls: [MediaControl.pause, MediaControl.stop],
        systemActions: const {MediaAction.stop},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.ready,
        playing: true,
      ),
    );
  }

  @override
  Future<void> play() async {
    await mixer.resumeAll();
    _syncPlaybackState();
  }

  @override
  Future<void> pause() async {
    await mixer.pauseAll();
    playbackState.add(
      playbackState.value.copyWith(
        playing: false,
        controls: [MediaControl.play, MediaControl.stop],
      ),
    );
  }

  @override
  Future<void> stop() async {
    await mixer.stopAll();
    _syncPlaybackState();
    await super.stop();
  }

  @override
  Future<void> onNotificationDeleted() async {
    await stop();
  }
}
