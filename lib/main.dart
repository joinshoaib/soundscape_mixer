import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundscape_mixer/ads/ads_config.dart';

import 'audio/audio_mixer_service.dart';
import 'audio/soundscape_handler.dart';
import 'providers/audio_providers.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/app_theme.dart';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ads/consent_service.dart';

import 'ads/rewarded_ad_service.dart';
import 'ads/app_open_ad_service.dart'; // ← ADD THIS
import 'ads/consent_service.dart'; // ← ADD THIS
import 'ads/rewarded_ad_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── 1) UMP consent flow ───────────────────────────
  final canRequestAds = await ConsentService.requestConsentAndCheck();
  await ConsentService.showFormIfRequired();
  debugPrint('📋 canRequestAds=$canRequestAds');

  // ── 2) Audio session ──────────────────────────────
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  // ── 3) AdMob (only if consent allows) ─────────────
  if (canRequestAds) {
    if (AdsConfig.enabled) {
      await MobileAds.instance.initialize();
    }
    //debugPrint('✅ AdMob SDK initialized');
  } else {
    //debugPrint('⚠️ Ads not initialized (consent declined or unavailable)');
  }

  // ── 4) Audio service ──────────────────────────────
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
    // ... (unchanged from before)
  });
  session.becomingNoisyEventStream.listen((_) => mixer.pauseAll());

  // ── 5) Boot ───────────────────────────────────────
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

class _App extends StatefulWidget {
  const _App();

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> with WidgetsBindingObserver {
  late final AppOpenAdService _appOpenAds;
  DateTime? _lastResumedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (AdsConfig.enabled) {
      _appOpenAds = AppOpenAdService();
      _appOpenAds.load();
      _tryShowAppOpenAd(); // cold-start attempt
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (AdsConfig.enabled) {
      _appOpenAds.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Only attempt if coming back from background (not first launch)
      if (_lastResumedAt != null) {
        if (AdsConfig.enabled) {
          _tryShowAppOpenAd();
        }
      }
      _lastResumedAt = DateTime.now();
    }
  }

  Future<void> _tryShowAppOpenAd() async {
    // Wait a beat so UI is mounted before ad
    await Future.delayed(const Duration(milliseconds: 800));
    // Don't show if audio is playing
    final mixerPlaying = globalAudioHandler.mixer.hasActiveSounds;
    if (mixerPlaying) {
      debugPrint('⏸ Skipping App Open — audio playing');
      return;
    }
    await _appOpenAds.showIfReady();
  }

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
