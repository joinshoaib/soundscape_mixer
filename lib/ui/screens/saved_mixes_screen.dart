import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mix_repository.dart';
import '../../data/sound_catalog.dart';
import '../../providers/audio_providers.dart';
import '../../providers/providers.dart';
import '../theme/app_theme.dart';

class SavedMixesScreen extends ConsumerStatefulWidget {
  const SavedMixesScreen({super.key});

  @override
  ConsumerState<SavedMixesScreen> createState() => _SavedMixesScreenState();
}

class _SavedMixesScreenState extends ConsumerState<SavedMixesScreen> {
  late Future<List<SavedMix>> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(mixRepositoryProvider).loadAllMixes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: const Text('Saved Mixes')),
      body: FutureBuilder<List<SavedMix>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.accent),
            );
          }
          final mixes = snapshot.data!;
          if (mixes.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No saved mixes yet.\nBuild a mix on the Home screen, then tap Save.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.of(context).viewPadding.bottom,
            ),
            itemCount: mixes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final m = mixes[i];
              final names = m.items
                  .map((it) => SoundCatalog.byId(it.soundId)?.name ?? '?')
                  .join(' + ');
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Text(
                    m.name,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    names,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.play_arrow,
                          color: AppTheme.accent,
                        ),
                        tooltip: 'Load mix',
                        onPressed: () async {
                          final mixer = ref.read(audioMixerProvider);
                          await mixer.stopAll();
                          for (final item in m.items) {
                            final track = SoundCatalog.byId(item.soundId);
                            if (track == null) continue;
                            final ok = await mixer.addSound(track);
                            if (ok) {
                              await mixer.setVolume(item.soundId, item.volume);
                            }
                          }
                          if (context.mounted) Navigator.pop(context);
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppTheme.danger,
                        ),
                        tooltip: 'Delete mix',
                        onPressed: () async {
                          await ref.read(mixRepositoryProvider).deleteMix(m.id);
                          setState(() {
                            _future = ref
                                .read(mixRepositoryProvider)
                                .loadAllMixes();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
