import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'dart:async';

class RewardedAdService {
  // ⚠️ REPLACE with your real ad unit ID before Play Store release.
  static const String _testRewardedUnitId =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _realRewardedUnitId =
      'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY';

  // Flip this to true once your real IDs are in place
  static const bool useTestAds = true;

  static String get adUnitId =>
      useTestAds ? _testRewardedUnitId : _realRewardedUnitId;

  RewardedAd? _rewardedAd;
  bool _isLoading = false;

  bool get isReady => _rewardedAd != null;

  /// Preloads a rewarded ad. Call this on app start and after each ad closes.
  Future<void> load() async {
    if (_isLoading || _rewardedAd != null) return;
    _isLoading = true;

    await RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('✅ Rewarded ad loaded');
          _rewardedAd = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('❌ Rewarded ad failed to load: ${error.message}');
          _rewardedAd = null;
          _isLoading = false;
        },
      ),
    );
  }

  /// Shows the rewarded ad. Returns true only if user watched to completion
  /// (i.e., the onUserEarnedReward callback fired).
  Future<bool> show() async {
    final ad = _rewardedAd;
    if (ad == null) {
      debugPrint('⚠️ show() called but no ad loaded — preloading and bailing');
      await load();
      return false;
    }

    bool earned = false;
    bool closed = false;
    final completer = _AdCompleter();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        closed = true;
        // Preload next ad
        load();
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('❌ Ad failed to show: ${error.message}');
        ad.dispose();
        _rewardedAd = null;
        closed = true;
        if (!completer.isCompleted) completer.complete(false);
      },
      onAdShowedFullScreenContent: (ad) {
        debugPrint('▶️ Ad showing');
      },
    );

    await ad.show(
      onUserEarnedReward: (ad, reward) {
        debugPrint('🎁 User earned reward: ${reward.amount} ${reward.type}');
        earned = true;
      },
    );

    final result = await completer.future;
    debugPrint('📺 Ad flow finished. earned=$earned closed=$closed');
    return result;
  }

  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}

class _AdCompleter {
  bool _completed = false;
  late final void Function(bool) _callback;
  final _listeners = <void Function(bool)>[];

  bool get isCompleted => _completed;

  Future<bool> get future {
    final c = Completer<bool>();
    _listeners.add((value) => c.complete(value));
    return c.future;
  }

  void complete(bool value) {
    if (_completed) return;
    _completed = true;
    for (final l in _listeners) {
      l(value);
    }
    _listeners.clear();
  }
}
