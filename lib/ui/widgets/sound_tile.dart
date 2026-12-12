import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SoundTile extends StatelessWidget {
  final String name;
  final String category;
  final bool isPremium;
  final bool isUnlocked;
  final bool isActive;
  final VoidCallback onTap;

  const SoundTile({
    super.key,
    required this.name,
    required this.category,
    required this.isPremium,
    required this.isUnlocked,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locked = isPremium && !isUnlocked;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          locked ? Icons.lock_outline : Icons.graphic_eq,
          size: 20,
          color: isActive
              ? AppTheme.accent
              : locked
              ? AppTheme.textSecondary
              : AppTheme.textPrimary,
        ),
      ),
      title: Text(
        name,
        style: TextStyle(
          color: isActive ? AppTheme.accent : AppTheme.textPrimary,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      subtitle: Text(category),
      trailing: locked
          ? const Icon(Icons.lock, color: AppTheme.textSecondary, size: 18)
          : isActive
          ? const Icon(Icons.check_circle, color: AppTheme.accent, size: 20)
          : const Icon(
              Icons.add_circle_outline,
              color: AppTheme.textSecondary,
              size: 20,
            ),
    );
  }
}
