import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundscape_mixer/ads/ads_config.dart';

import '../../audio/audio_mixer_service.dart';
import '../../data/sound_catalog.dart';
import '../../models/sound_track.dart';
import '../../providers/audio_providers.dart';
import '../../providers/providers.dart';
import '../theme/app_theme.dart';
import 'sound_tile.dart';
import '../screens/premium_unlock_screen.dart';

Future<void> showSoundLibrarySheet(
  BuildContext context, {
  VoidCallback? onSoundChanged,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surface,
    builder: (_) => _SoundLibrarySheet(onSoundChanged: onSoundChanged),
  );
}

class _SoundLibrarySheet extends ConsumerStatefulWidget {
  final VoidCallback? onSoundChanged;

  const _SoundLibrarySheet({this.onSoundChanged});

  @override
  ConsumerState<_SoundLibrarySheet> createState() => _SoundLibrarySheetState();
}

class _SoundLibrarySheetState extends ConsumerState<_SoundLibrarySheet> {
  AudioMixerService? _mixer;
  late final VoidCallback _mixerListener;

  @override
  void initState() {
    super.initState();
    _mixer = ref.read(audioMixerProvider);
    _mixerListener = () {
      if (mounted) setState(() {});
    };
    _mixer!.addListener(_mixerListener);
  }

  @override
  void dispose() {
    _mixer?.removeListener(_mixerListener);
    _mixer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unlockedAsync = ref.watch(premiumUnlockedProvider);
    final isUnlocked = unlockedAsync.valueOrNull ?? false;

    return DefaultTabController(
      length: 2,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    Text(
                      'Add Sound',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Spacer(),
                    Text(
                      'Max 6 active',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const TabBar(
                indicatorColor: AppTheme.accent,
                labelColor: AppTheme.accent,
                unselectedLabelColor: AppTheme.textSecondary,
                tabs: [
                  Tab(text: 'Free'),
                  Tab(text: 'Premium'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildList(
                      SoundCatalog.freeSounds,
                      isUnlocked,
                      scrollController,
                    ),
                    _buildList(
                      SoundCatalog.premiumSounds,
                      isUnlocked,
                      scrollController,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(
    List<SoundTrack> tracks,
    bool isUnlocked,
    ScrollController controller,
  ) {
    final mixer = ref.watch(audioMixerProvider);

    return SafeArea(
      top: false,
      child: ListView.builder(
        controller: controller,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: tracks.length,
        itemBuilder: (context, i) {
          final track = tracks[i];
          final active = mixer.isActive(track.id);
          bool locked = track.isPremium && !isUnlocked;

          if (!AdsConfig.enabled) {
            locked = false;
          }

          return SoundTile(
            key: ValueKey('tile_${track.id}'),
            name: track.name,
            category: track.category,
            isPremium: track.isPremium,
            isUnlocked: isUnlocked,
            isActive: active,
            onTap: () async {
              debugPrint('📥 TAP START: ${track.id}');
              if (locked) {
                final rootContext = Navigator.of(context).context;
                Navigator.pop(context);
                if (rootContext.mounted) {
                  await Navigator.push(
                    rootContext,
                    MaterialPageRoute(
                      builder: (_) => const PremiumUnlockScreen(),
                    ),
                  );
                  widget.onSoundChanged?.call();
                }
                return;
              }
              if (active) {
                await mixer.removeSound(track.id);
                debugPrint('📥 calling onSoundChanged after REMOVE');
                widget.onSoundChanged?.call();
                debugPrint('📥 onSoundChanged returned');
                return;
              }
              final ok = await mixer.addSound(track);
              debugPrint('📥 addSound returned ok=$ok, calling onSoundChanged');
              widget.onSoundChanged?.call();
              debugPrint('📥 onSoundChanged returned after ADD');
              if (!ok && mounted) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      mixer.activeCount >= 6
                          ? 'Max 6 sounds — remove one first'
                          : 'Could not add sound',
                    ),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }

  void _showUnlockPrompt(BuildContext rootContext) {
    Navigator.push(
      rootContext,
      MaterialPageRoute(builder: (_) => const PremiumUnlockScreen()),
    );
  }
}
