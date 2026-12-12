import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/audio_providers.dart';
import '../theme/app_theme.dart';

Future<void> showSleepTimerSheet(BuildContext context) async {
  await showModalBottomSheet(
    context: context,
    backgroundColor: AppTheme.surface,
    builder: (_) => const _SleepTimerSheet(),
  );
}

class _SleepTimerSheet extends ConsumerWidget {
  const _SleepTimerSheet();

  static const _presets = [
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(minutes: 45),
    Duration(hours: 1),
    Duration(hours: 2),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(sleepTimerProvider);
    final mixer = ref.watch(audioMixerProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Sleep Timer',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              timer.isActive
                  ? 'Stops in ${_format(timer.remaining)}'
                  : 'Audio will fade out and stop',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in _presets)
                  ChoiceChip(
                    label: Text(_label(p)),
                    selected: false,
                    backgroundColor: AppTheme.surfaceElevated,
                    labelStyle: const TextStyle(color: AppTheme.textPrimary),
                    onSelected: (_) {
                      timer.start(
                        p,
                        onExpire: () async {
                          if (mixer.hasActiveSounds) {
                            await mixer.fadeOutAndStop(seconds: 30);
                          }
                        },
                      );
                      Navigator.pop(context);
                    },
                  ),
                ChoiceChip(
                  label: const Text('Custom'),
                  selected: false,
                  backgroundColor: AppTheme.surfaceElevated,
                  labelStyle: const TextStyle(color: AppTheme.textPrimary),
                  onSelected: (_) async {
                    final d = await _pickCustom(context);
                    if (d != null) {
                      timer.start(
                        d,
                        onExpire: () async {
                          if (mixer.hasActiveSounds) {
                            await mixer.fadeOutAndStop(seconds: 30);
                          }
                        },
                      );
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
            if (timer.isActive) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  timer.cancel();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Cancel Timer'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.danger,
                  side: const BorderSide(color: AppTheme.danger),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<Duration?> _pickCustom(BuildContext context) async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: now,
      helpText: 'Duration (hours:minutes from now)',
    );
    if (picked == null) return null;
    return Duration(hours: picked.hour, minutes: picked.minute);
  }

  String _label(Duration d) {
    if (d.inHours >= 1) return '${d.inHours} hr';
    return '${d.inMinutes} min';
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) return '${d.inHours}:$m:$s';
    return '$m:$s';
  }
}
