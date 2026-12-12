class SoundTrack {
  final String id;
  final String name;
  final String category;
  final String assetPath;
  final bool isPremium;
  final int sortOrder;

  const SoundTrack({
    required this.id,
    required this.name,
    required this.category,
    required this.assetPath,
    required this.isPremium,
    required this.sortOrder,
  });
}
