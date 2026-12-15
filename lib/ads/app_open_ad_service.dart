import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppOpenAdService {
  static const String _testAppOpenUnitId =
      'ca-app-pub-3940256099942544/9257395921';
  static const String _realAppOpenUnitId =
      'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY';

  static const bool useTestAds = true;
  static String get adUnitId =>
      useTestAds ? _testAppOpenUnitId : _realAppOpenUnitId;

  // Cooldown between app-open ads (spec: 4 hours)
  static const Duration cooldown = Duration(hours: 4);
  static const String _lastShownKey = 'last_app_open_ad_epoch_ms';

  AppOpenAd? _ad;
  bool _isLoading = false;
  DateTime? _loadTime;

  bool get isReady => _ad != null;

  /// Loads an app open ad. Ads expire after 4 hours per Google's policy.
  Future<void> load() async {
    if (_isLoading || _ad != null) return;

    // Expire stale ad (Google says ads older than 4h must be discarded)
    if (_loadTime != null &&
        DateTime.now().difference(_loadTime!) > const Duration(hours: 4)) {
      _ad?.dispose();
      _ad = null;
      _loadTime = null;
    }

    _isLoading = true;
    await AppOpenAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('✅ App Open ad loaded');
          _ad = ad;
          _loadTime = DateTime.now();
          _isLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('❌ App Open ad failed to load: ${error.message}');
          _ad = null;
          _isLoading = false;
        },
      ),
    );
  }

  /// Returns true if cooldown has passed and ad is ready.
  Future<bool> shouldShow() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt(_lastShownKey) ?? 0;
    final elapsed = DateTime.now().millisecondsSinceEpoch - last;
    if (elapsed < cooldown.inMilliseconds) {
      debugPrint('⏸ App Open cooldown active');
      return false;
    }
    return isReady;
  }

  /// Shows the ad. Returns true if shown.
  Future<bool> showIfReady() async {
    if (!await shouldShow()) return false;
    final ad = _ad;
    if (ad == null) return false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _ad = null;
        _loadTime = null;
        _recordShown();
        load();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('❌ App Open failed to show: ${error.message}');
        ad.dispose();
        _ad = null;
        _loadTime = null;
      },
    );

    await ad.show();
    return true;
  }

  Future<void> _recordShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastShownKey, DateTime.now().millisecondsSinceEpoch);
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}
