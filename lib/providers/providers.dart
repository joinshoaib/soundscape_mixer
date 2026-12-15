import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mix_repository.dart';
import '../data/settings_repository.dart';
import '../data/premium_repository.dart';
import '../models/sound_track.dart';
import '../data/sound_catalog.dart';

import '../ads/rewarded_ad_service.dart';

final rewardedAdServiceProvider = Provider<RewardedAdService>((ref) {
  final service = RewardedAdService();
  // Kick off a preload
  service.load();
  ref.onDispose(service.dispose);
  return service;
});

final mixRepositoryProvider = Provider((ref) => MixRepository());
final settingsRepositoryProvider = Provider((ref) => SettingsRepository());
final premiumRepositoryProvider = Provider((ref) => PremiumRepository());

// All bundled sounds
final soundCatalogProvider = Provider<List<SoundTrack>>(
  (ref) => SoundCatalog.all,
);

// Premium unlock status (bool). Refresh via ref.invalidate() after unlock.
final premiumUnlockedProvider = FutureProvider<bool>((ref) async {
  final repo = ref.watch(premiumRepositoryProvider);
  return repo.isPremiumUnlocked();
});
