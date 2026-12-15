import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/providers.dart';
import '../theme/app_theme.dart';

import 'dart:async';

class PremiumUnlockScreen extends ConsumerStatefulWidget {
  const PremiumUnlockScreen({super.key});

  @override
  ConsumerState<PremiumUnlockScreen> createState() =>
      _PremiumUnlockScreenState();
}

class _PremiumUnlockScreenState extends ConsumerState<PremiumUnlockScreen> {
  bool _loading = false;
  String? _message;
  Duration? _remaining;

  @override
  void initState() {
    super.initState();
    _refreshRemaining();
  }

  Future<void> _refreshRemaining() async {
    final repo = ref.read(premiumRepositoryProvider);
    final remaining = await repo.remainingTime();
    if (mounted) setState(() => _remaining = remaining);
  }

  Future<void> _watchAd() async {
    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      final ads = ref.read(rewardedAdServiceProvider);
      if (!ads.isReady) {
        await ads.load();
        await Future.delayed(const Duration(milliseconds: 500));
        if (!ads.isReady) {
          if (mounted) {
            setState(() {
              _loading = false;
              _message = 'Ad unavailable. Please try again in a moment.';
            });
          }
          return;
        }
      }

      final earned = await ads.show();

      if (!mounted) return;

      if (earned) {
        final repo = ref.read(premiumRepositoryProvider);
        await repo.grantUnlock();
        ref.invalidate(premiumUnlockedProvider);
        await _refreshRemaining();
        if (mounted) {
          setState(() {
            _loading = false;
            _message = '🎉 Premium unlocked for 24 hours!';
          });
        }
      } else {
        setState(() {
          _loading = false;
          _message = 'Ad was not completed. No reward granted.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _message = 'Something went wrong: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlockedAsync = ref.watch(premiumUnlockedProvider);
    final isUnlocked = unlockedAsync.valueOrNull ?? false;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: const Text('Premium Sounds')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_open,
                  size: 50,
                  color: AppTheme.accent,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Unlock All Premium Sounds',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '9 additional sounds: Thunderstorm, Ocean Waves, Crackling Fireplace, Train Journey, Airplane Cabin, Coffee Shop, Tibetan Singing Bowl, Waterfall, Rain on Tent.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 32),
              if (isUnlocked &&
                  _remaining != null &&
                  _remaining! > Duration.zero)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.accent, width: 1),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.verified,
                        color: AppTheme.accent,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Premium active',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Expires in ${_format(_remaining!)}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: _loading ? null : _watchAd,
                  icon: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Icon(Icons.play_circle_fill),
                  label: Text(
                    _loading ? 'Loading ad...' : 'Watch Ad to Unlock',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (_message != null) ...[
                const SizedBox(height: 16),
                Text(
                  _message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _message!.startsWith('🎉')
                        ? AppTheme.accent
                        : AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
              const Spacer(),
              const Text(
                'Ads are the only way we keep the app free. Thank you for your support!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}
