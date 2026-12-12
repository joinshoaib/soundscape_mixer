import '../models/sound_track.dart';

class SoundCatalog {
  static const List<SoundTrack> all = [
    // ── FREE (9) ─────────────────────────────
    SoundTrack(
      id: 'light_rain',
      name: 'Light Rain',
      category: 'Rain',
      assetPath: 'assets/audio/free/light_rain.ogg',
      isPremium: false,
      sortOrder: 1,
    ),
    SoundTrack(
      id: 'heavy_rain',
      name: 'Heavy Rain',
      category: 'Rain',
      assetPath: 'assets/audio/free/heavy_rain.ogg',
      isPremium: false,
      sortOrder: 2,
    ),
    SoundTrack(
      id: 'white_noise',
      name: 'White Noise',
      category: 'Noise',
      assetPath: 'assets/audio/free/white_noise.ogg',
      isPremium: false,
      sortOrder: 3,
    ),
    SoundTrack(
      id: 'brown_noise',
      name: 'Brown Noise',
      category: 'Noise',
      assetPath: 'assets/audio/free/brown_noise.ogg',
      isPremium: false,
      sortOrder: 4,
    ),
    SoundTrack(
      id: 'box_fan',
      name: 'Box Fan',
      category: 'Noise',
      assetPath: 'assets/audio/free/box_fan.ogg',
      isPremium: false,
      sortOrder: 5,
    ),
    SoundTrack(
      id: 'forest_wind',
      name: 'Forest Wind',
      category: 'Nature',
      assetPath: 'assets/audio/free/forest_wind.ogg',
      isPremium: false,
      sortOrder: 6,
    ),
    SoundTrack(
      id: 'night_crickets',
      name: 'Night Crickets',
      category: 'Nature',
      assetPath: 'assets/audio/free/night_crickets.ogg',
      isPremium: false,
      sortOrder: 7,
    ),
    SoundTrack(
      id: 'flowing_stream',
      name: 'Flowing Stream',
      category: 'Water',
      assetPath: 'assets/audio/free/flowing_stream.ogg',
      isPremium: false,
      sortOrder: 8,
    ),
    SoundTrack(
      id: 'soft_piano',
      name: 'Soft Piano',
      category: 'Music',
      assetPath: 'assets/audio/free/soft_piano.ogg',
      isPremium: false,
      sortOrder: 9,
    ),

    // ── PREMIUM (9) ──────────────────────────
    SoundTrack(
      id: 'thunderstorm',
      name: 'Thunderstorm',
      category: 'Rain',
      assetPath: 'assets/audio/premium/thunderstorm.ogg',
      isPremium: true,
      sortOrder: 10,
    ),
    SoundTrack(
      id: 'ocean_waves',
      name: 'Ocean Waves',
      category: 'Water',
      assetPath: 'assets/audio/premium/ocean_waves.ogg',
      isPremium: true,
      sortOrder: 11,
    ),
    SoundTrack(
      id: 'crackling_fireplace',
      name: 'Crackling Fireplace',
      category: 'Fire',
      assetPath: 'assets/audio/premium/crackling_fireplace.ogg',
      isPremium: true,
      sortOrder: 12,
    ),
    SoundTrack(
      id: 'train_journey',
      name: 'Train Journey',
      category: 'Travel',
      assetPath: 'assets/audio/premium/train_journey.ogg',
      isPremium: true,
      sortOrder: 13,
    ),
    SoundTrack(
      id: 'airplane_cabin',
      name: 'Airplane Cabin',
      category: 'Travel',
      assetPath: 'assets/audio/premium/airplane_cabin.ogg',
      isPremium: true,
      sortOrder: 14,
    ),
    SoundTrack(
      id: 'coffee_shop',
      name: 'Coffee Shop',
      category: 'Ambience',
      assetPath: 'assets/audio/premium/coffee_shop.ogg',
      isPremium: true,
      sortOrder: 15,
    ),
    SoundTrack(
      id: 'tibetan_singing_bowl',
      name: 'Tibetan Singing Bowl',
      category: 'Meditation',
      assetPath: 'assets/audio/premium/tibetan_singing_bowl.ogg',
      isPremium: true,
      sortOrder: 16,
    ),
    SoundTrack(
      id: 'waterfall',
      name: 'Waterfall',
      category: 'Water',
      assetPath: 'assets/audio/premium/waterfall.ogg',
      isPremium: true,
      sortOrder: 17,
    ),
    SoundTrack(
      id: 'rain_on_tent',
      name: 'Rain on Tent',
      category: 'Rain',
      assetPath: 'assets/audio/premium/rain_on_tent.ogg',
      isPremium: true,
      sortOrder: 18,
    ),
  ];

  static List<SoundTrack> get freeSounds =>
      all.where((s) => !s.isPremium).toList();

  static List<SoundTrack> get premiumSounds =>
      all.where((s) => s.isPremium).toList();

  static SoundTrack? byId(String id) {
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }
}
