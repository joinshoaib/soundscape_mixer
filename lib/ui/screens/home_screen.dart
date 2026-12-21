import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/audio_mixer_service.dart';
import '../../data/mix_repository.dart';
import '../../providers/audio_providers.dart';
import '../../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/sound_card.dart';
import '../widgets/sound_library_sheet.dart';
import '../widgets/sleep_timer_sheet.dart';
import 'saved_mixes_screen.dart';
import 'settings_screen.dart';
import '../../ads/banner_ad_widget.dart';
import '../../ads/ads_config.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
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

  Future<void> _openLibrary() async {
    await showSoundLibrarySheet(
      context,
      onSoundChanged: () {
        if (mounted) setState(() {});
      },
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final mixer = ref.watch(audioMixerProvider);
    final timer = ref.watch(sleepTimerProvider);
    final active = mixer.activeTracks.values.toList();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Soundscape',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            Text(
              'Sleep · Relax · Focus',
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          if (timer.isActive)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: TextButton.icon(
                onPressed: () => timer.cancel(),
                icon: const Icon(
                  Icons.timer_outlined,
                  size: 16,
                  color: AppTheme.accent,
                ),
                label: Text(
                  _fmt(timer.remaining),
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SavedMixesScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: active.isEmpty
                ? _emptyState()
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 130,
                        ),
                    itemCount: active.length,
                    itemBuilder: (_, i) {
                      final track = active[i];
                      return SoundCard(
                        key: ValueKey(track.id),
                        name: track.name,
                        category: track.category,
                        volume: mixer.getVolume(track.id),
                        onVolumeChanged: (v) => mixer.setVolume(track.id, v),
                        onRemove: () => mixer.removeSound(track.id),
                      );
                    },
                  ),
          ),
          if (active.length < 6)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _openLibrary,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Sound'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accent,
                    side: const BorderSide(color: AppTheme.accentDim),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          if (AdsConfig.enabled) const BannerAdWidget(),
          _bottomBar(context, mixer, active.length),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppTheme.surfaceElevated,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.nightlight_round,
                size: 50,
                color: AppTheme.accent,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Your mix is empty',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Combine up to 6 sounds to create your perfect sleep or focus environment.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _openLibrary,
              icon: const Icon(Icons.add),
              label: const Text('Browse Sounds'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar(BuildContext context, dynamic mixer, int activeCount) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: Color(0xFF1F1F1F))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.volume_up,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Slider(
                      value: mixer.masterVolume,
                      onChanged: (v) => mixer.setMasterVolume(v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      mixer.hasActiveSounds
                          ? Icons.stop_circle_outlined
                          : Icons.pause_circle_outline,
                      color: mixer.hasActiveSounds
                          ? AppTheme.danger
                          : AppTheme.textSecondary,
                    ),
                    onPressed: mixer.hasActiveSounds
                        ? () => mixer.stopAll()
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await showSleepTimerSheet(context);
                        if (mounted) setState(() {});
                      },
                      icon: const Icon(Icons.timer_outlined, size: 18),
                      label: const Text('Timer'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textPrimary,
                        side: const BorderSide(color: Color(0xFF2A2A2A)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: activeCount > 0
                          ? () => _saveMixDialog(context)
                          : null,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: const Text('Save'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textPrimary,
                        side: const BorderSide(color: Color(0xFF2A2A2A)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveMixDialog(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        title: const Text('Save Mix'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Name this mix',
            hintStyle: TextStyle(color: AppTheme.textSecondary),
          ),
          style: const TextStyle(color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accent),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty || !mounted) return;

    final mixer = ref.read(audioMixerProvider);
    final repo = ref.read(mixRepositoryProvider);
    await repo.saveMix(
      name,
      mixer.activeTracks.values
          .map(
            (t) => SavedMixItem(soundId: t.id, volume: mixer.getVolume(t.id)),
          )
          .toList(),
    );
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Saved "$name"')));
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) return '${d.inHours}:$m:$s';
    return '$m:$s';
  }
}
