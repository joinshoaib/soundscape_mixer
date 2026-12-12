import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/sound_track.dart';

import 'package:flutter/widgets.dart';

import 'dart:async';

class AudioMixerService extends ChangeNotifier {
  bool _isDisposed = false;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  static const int maxActiveSounds = 6;

  final Map<String, AudioPlayer> _players = {};
  final Map<String, double> _volumes = {};
  final Map<String, SoundTrack> _activeTracks = {};

  double _masterVolume = 1.0;

  Map<String, SoundTrack> get activeTracks => Map.unmodifiable(_activeTracks);
  Map<String, double> get volumes => Map.unmodifiable(_volumes);
  double get masterVolume => _masterVolume;
  int get activeCount => _players.length;
  bool get hasActiveSounds => _players.isNotEmpty;

  bool isActive(String soundId) => _players.containsKey(soundId);
  double getVolume(String soundId) => _volumes[soundId] ?? 0.5;

  Future<bool> addSound(SoundTrack track) async {
    if (_isDisposed) return false;
    if (_players.containsKey(track.id)) return false;
    if (_players.length >= maxActiveSounds) return false;

    final player = AudioPlayer();

    try {
      await player.setAsset(track.assetPath);
      await player.setLoopMode(LoopMode.one);
      await player.setVolume(0);

      // Check again after asynchronous initialization.
      if (_isDisposed ||
          _players.containsKey(track.id) ||
          _players.length >= maxActiveSounds) {
        await player.dispose();
        return false;
      }

      // Register sound immediately.
      _volumes[track.id] = 0.5;
      _activeTracks[track.id] = track;
      _players[track.id] = player;

      // Update UI immediately.
      notifyListeners();

      debugPrint('🔊 Sound registered: ${track.id}');

      // Start playback WITHOUT waiting for the playback Future.
      unawaited(_startPlayback(track.id, player));

      // Fade in independently.
      _fadeVolume(track.id, from: 0, to: 0.5 * _masterVolume, durationMs: 250);

      return true;
    } catch (e) {
      debugPrint('❌ addSound error: $e');

      if (identical(_players[track.id], player)) {
        _players.remove(track.id);
        _volumes.remove(track.id);
        _activeTracks.remove(track.id);
      }

      await player.dispose();
      notifyListeners();

      return false;
    }
  }

  Future<void> _startPlayback(String soundId, AudioPlayer player) async {
    try {
      await player.play();
    } catch (e) {
      debugPrint('❌ Playback error for $soundId: $e');

      // Only remove this player if it is still the active instance.
      if (identical(_players[soundId], player)) {
        _players.remove(soundId);
        _volumes.remove(soundId);
        _activeTracks.remove(soundId);

        await player.dispose();
        notifyListeners();
      }
    }
  }

  Future<void> removeSound(String soundId) async {
    final player = _players[soundId];
    if (player == null) return;

    final currentVol = _volumes[soundId] ?? 0;
    await _fadeVolumeAsync(soundId, from: currentVol, to: 0, durationMs: 200);

    await player.stop();
    await player.dispose();

    _players.remove(soundId);
    _volumes.remove(soundId);
    _activeTracks.remove(soundId);
    debugPrint('🔇 removeSound: $soundId | activeCount=$activeCount');
    notifyListeners();
  }

  Future<void> setVolume(String soundId, double volume) async {
    if (!_players.containsKey(soundId)) return;
    _volumes[soundId] = volume.clamp(0.0, 1.0);
    await _players[soundId]!.setVolume(_volumes[soundId]! * _masterVolume);
    notifyListeners();
  }

  Future<void> setMasterVolume(double volume) async {
    _masterVolume = volume.clamp(0.0, 1.0);
    for (final entry in _players.entries) {
      final individual = _volumes[entry.key] ?? 0.5;
      await entry.value.setVolume(individual * _masterVolume);
    }
    notifyListeners();
  }

  Future<void> stopAll() async {
    for (final player in _players.values) {
      await player.stop();
      await player.dispose();
    }
    _players.clear();
    _volumes.clear();
    _activeTracks.clear();
    notifyListeners();
  }

  Future<void> pauseAll() async {
    for (final player in _players.values) {
      await player.pause();
    }
  }

  Future<void> resumeAll() async {
    for (final player in _players.values) {
      await player.play();
    }
  }

  Future<void> fadeOutAndStop({int seconds = 30}) async {
    final steps = seconds * 10;
    final initialMaster = _masterVolume;
    for (var i = 1; i <= steps; i++) {
      final factor = 1.0 - (i / steps);
      for (final entry in _players.entries) {
        final individual = _volumes[entry.key] ?? 0.5;
        await entry.value.setVolume(individual * initialMaster * factor);
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await stopAll();
  }

  void _fadeVolume(
    String soundId, {
    required double from,
    required double to,
    required int durationMs,
  }) {
    final player = _players[soundId];
    if (player == null) return;
    const stepMs = 20;
    final steps = durationMs ~/ stepMs;
    var i = 0;
    Future<void>(() async {
      while (i <= steps && _players.containsKey(soundId)) {
        final v = from + (to - from) * (i / steps);
        await player.setVolume(v);
        i++;
        await Future<void>.delayed(const Duration(milliseconds: stepMs));
      }
    });
  }

  Future<void> _fadeVolumeAsync(
    String soundId, {
    required double from,
    required double to,
    required int durationMs,
  }) async {
    final player = _players[soundId];
    if (player == null) return;
    const stepMs = 20;
    final steps = durationMs ~/ stepMs;
    for (var i = 0; i <= steps; i++) {
      final v = from + (to - from) * (i / steps);
      await player.setVolume(v);
      await Future<void>.delayed(const Duration(milliseconds: stepMs));
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final p in _players.values) {
      try {
        p.dispose();
      } catch (_) {}
    }
    _players.clear();
    _volumes.clear();
    _activeTracks.clear();
    super.dispose();
  }
}
