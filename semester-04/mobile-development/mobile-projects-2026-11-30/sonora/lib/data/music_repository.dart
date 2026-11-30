import 'package:flutter/material.dart';
import '../domain/models/music_models.dart';

class MusicRepository {
  MusicRepository() {
    _seed();
  }

  final List<Track> tracks = [];
  final List<Album> albums = [];
  final List<Playlist> playlists = [];

  static const List<EqPreset> eqPresets = [
    EqPreset(id: 'flat', name: 'Flat', bands: [0.0, 0.0, 0.0, 0.0, 0.0]),
    EqPreset(id: 'bass', name: 'Bass Boost', bands: [0.75, 0.45, 0.0, 0.1, 0.2]),
    EqPreset(id: 'vocal', name: 'Vocal', bands: [-0.2, 0.1, 0.65, 0.45, 0.1]),
    EqPreset(id: 'electro', name: 'Electronic', bands: [0.6, 0.2, -0.1, 0.4, 0.65]),
    EqPreset(id: 'night', name: 'Late Night', bands: [0.25, 0.15, -0.15, -0.25, -0.35]),
  ];

  void _seed() {
    tracks.addAll([
      const Track(
        id: 't_1',
        title: 'Neon Rain Over Bishkek',
        artist: 'Kairo Pulse',
        albumId: 'a_1',
        albumTitle: 'Midnight Telemetry',
        genre: 'Synthwave',
        mood: TrackMood.cyber,
        bpm: 118,
        duration: Duration(minutes: 3, seconds: 24),
        playsCount: 1420000,
        accentColor: Color(0xFFEC4899),
        secondaryColor: Color(0xFF3B82F6),
        pattern: CoverPattern.prism,
        baseFrequencyHz: 220.0,
        lyrics: [
          LyricLine(timestamp: Duration(seconds: 0), text: 'Неоновый дождь стекает по стеклу...'),
          LyricLine(timestamp: Duration(seconds: 8), text: 'Пустой проспект, и город засыпает'),
          LyricLine(timestamp: Duration(seconds: 16), text: 'В наушниках пульсирует сигнал'),
          LyricLine(timestamp: Duration(seconds: 24), text: 'Мы ловим ритм, который не растает'),
          LyricLine(timestamp: Duration(seconds: 34), text: 'Огни витрин рисуют горизонт'),
          LyricLine(timestamp: Duration(seconds: 44), text: 'И каждый бит уносит нас всё выше'),
        ],
      ),
      const Track(
        id: 't_2',
        title: 'Deep Focus Protocol',
        artist: 'Nordic Circuit',
        albumId: 'a_2',
        albumTitle: 'Zero Distraction',
        genre: 'Ambient Electronica',
        mood: TrackMood.focus,
        bpm: 92,
        duration: Duration(minutes: 4, seconds: 10),
        playsCount: 890500,
        accentColor: Color(0xFF06B6D4),
        secondaryColor: Color(0xFF0F172A),
        pattern: CoverPattern.grid,
        baseFrequencyHz: 196.0,
        lyrics: [
          LyricLine(timestamp: Duration(seconds: 0), text: '[Инструментальное вступление · 92 BPM]'),
          LyricLine(timestamp: Duration(seconds: 10), text: 'Тихий импульс выравнивает мысли'),
          LyricLine(timestamp: Duration(seconds: 22), text: 'Код течёт, как спокойная река'),
          LyricLine(timestamp: Duration(seconds: 35), text: 'Никакого шума — только чистый поток'),
        ],
      ),
      const Track(
        id: 't_3',
        title: 'Velvet Orbit',
        artist: 'Luna & The Echoes',
        albumId: 'a_3',
        albumTitle: 'Lunar Tapes',
        genre: 'Lo-Fi Chill',
        mood: TrackMood.chill,
        bpm: 76,
        duration: Duration(minutes: 2, seconds: 58),
        playsCount: 2310000,
        accentColor: Color(0xFF8B5CF6),
        secondaryColor: Color(0xFF1E1B4B),
        pattern: CoverPattern.aurora,
        baseFrequencyHz: 174.61,
        lyrics: [
          LyricLine(timestamp: Duration(seconds: 0), text: 'Медленно вращается ночная орбита'),
          LyricLine(timestamp: Duration(seconds: 9), text: 'Тёплый винил потрескивает в тишине'),
          LyricLine(timestamp: Duration(seconds: 19), text: 'Оставь тревоги до рассвета'),
          LyricLine(timestamp: Duration(seconds: 30), text: 'Мы просто слушаем дыхание звёзд'),
        ],
      ),
      const Track(
        id: 't_4',
        title: 'Hyperdrive 132',
        artist: 'Volt Runner',
        albumId: 'a_1',
        albumTitle: 'Midnight Telemetry',
        genre: 'Electro House',
        mood: TrackMood.energy,
        bpm: 132,
        duration: Duration(minutes: 3, seconds: 12),
        playsCount: 3150000,
        accentColor: Color(0xFFF97316),
        secondaryColor: Color(0xFFDC2626),
        pattern: CoverPattern.waves,
        baseFrequencyHz: 261.63,
        isExplicit: true,
        lyrics: [
          LyricLine(timestamp: Duration(seconds: 0), text: 'Запуск турбин — отсчёт пошёл!'),
          LyricLine(timestamp: Duration(seconds: 8), text: 'Пульс на максимум, сто тридцать два'),
          LyricLine(timestamp: Duration(seconds: 16), text: 'Не сбавляй обороты, держи волну'),
          LyricLine(timestamp: Duration(seconds: 26), text: 'Весь зал качает в унисон'),
        ],
      ),
      const Track(
        id: 't_5',
        title: 'Amber Horizon',
        artist: 'Solstice Youth',
        albumId: 'a_4',
        albumTitle: 'Golden Hour Sessions',
        genre: 'Indie Pop',
        mood: TrackMood.indie,
        bpm: 104,
        duration: Duration(minutes: 3, seconds: 45),
        playsCount: 640200,
        accentColor: Color(0xFF10B981),
        secondaryColor: Color(0xFFF59E0B),
        pattern: CoverPattern.vinyl,
        baseFrequencyHz: 246.94,
        lyrics: [
          LyricLine(timestamp: Duration(seconds: 0), text: 'Янтарный закат ложится на крыши'),
          LyricLine(timestamp: Duration(seconds: 10), text: 'Мы едем без карты, просто вперёд'),
          LyricLine(timestamp: Duration(seconds: 20), text: 'Ветер играет на струнах гитары'),
          LyricLine(timestamp: Duration(seconds: 32), text: 'Этот момент останется с нами'),
        ],
      ),
      const Track(
        id: 't_6',
        title: 'Chrome Reflections',
        artist: 'Kairo Pulse',
        albumId: 'a_1',
        albumTitle: 'Midnight Telemetry',
        genre: 'Cyberpunk',
        mood: TrackMood.cyber,
        bpm: 124,
        duration: Duration(minutes: 3, seconds: 36),
        playsCount: 980400,
        accentColor: Color(0xFFD946EF),
        secondaryColor: Color(0xFF0EA5E9),
        pattern: CoverPattern.prism,
        baseFrequencyHz: 233.08,
        lyrics: [
          LyricLine(timestamp: Duration(seconds: 0), text: 'Отражения в хроме, тысячи огней'),
          LyricLine(timestamp: Duration(seconds: 9), text: 'Ночной мегаполис не знает сна'),
          LyricLine(timestamp: Duration(seconds: 19), text: 'Синтезатор режет тишину на части'),
          LyricLine(timestamp: Duration(seconds: 29), text: 'Подключайся к нашей частоте'),
        ],
      ),
      const Track(
        id: 't_7',
        title: 'Cloud Nine Study',
        artist: 'Nordic Circuit',
        albumId: 'a_2',
        albumTitle: 'Zero Distraction',
        genre: 'Lo-Fi Beats',
        mood: TrackMood.focus,
        bpm: 84,
        duration: Duration(minutes: 2, seconds: 48),
        playsCount: 1120000,
        accentColor: Color(0xFF0EA5E9),
        secondaryColor: Color(0xFF6366F1),
        pattern: CoverPattern.grid,
        baseFrequencyHz: 185.0,
        lyrics: [
          LyricLine(timestamp: Duration(seconds: 0), text: '[Мягкий бит и фортепиано · 84 BPM]'),
          LyricLine(timestamp: Duration(seconds: 12), text: 'Страница за страницей, шаг за шагом'),
          LyricLine(timestamp: Duration(seconds: 24), text: 'Спокойный ритм держит фокус'),
        ],
      ),
      const Track(
        id: 't_8',
        title: 'Starlight Drift',
        artist: 'Luna & The Echoes',
        albumId: 'a_3',
        albumTitle: 'Lunar Tapes',
        genre: 'Dream Pop',
        mood: TrackMood.chill,
        bpm: 72,
        duration: Duration(minutes: 4, seconds: 02),
        playsCount: 775000,
        accentColor: Color(0xFF6366F1),
        secondaryColor: Color(0xFFA855F7),
        pattern: CoverPattern.aurora,
        baseFrequencyHz: 164.81,
        lyrics: [
          LyricLine(timestamp: Duration(seconds: 0), text: 'Плывём сквозь мягкий звёздный свет'),
          LyricLine(timestamp: Duration(seconds: 11), text: 'Гравитация больше не держит нас'),
          LyricLine(timestamp: Duration(seconds: 23), text: 'Только эхо и бесконечный космос'),
        ],
      ),
    ]);

    albums.addAll([
      const Album(
        id: 'a_1',
        title: 'Midnight Telemetry',
        artist: 'Kairo Pulse',
        year: 2026,
        genre: 'Synthwave / Electro',
        accentColor: Color(0xFFEC4899),
        secondaryColor: Color(0xFF3B82F6),
        pattern: CoverPattern.prism,
        trackIds: ['t_1', 't_4', 't_6'],
      ),
      const Album(
        id: 'a_2',
        title: 'Zero Distraction',
        artist: 'Nordic Circuit',
        year: 2026,
        genre: 'Focus Electronica',
        accentColor: Color(0xFF06B6D4),
        secondaryColor: Color(0xFF0F172A),
        pattern: CoverPattern.grid,
        trackIds: ['t_2', 't_7'],
      ),
      const Album(
        id: 'a_3',
        title: 'Lunar Tapes',
        artist: 'Luna & The Echoes',
        year: 2025,
        genre: 'Lo-Fi / Dream Pop',
        accentColor: Color(0xFF8B5CF6),
        secondaryColor: Color(0xFF1E1B4B),
        pattern: CoverPattern.aurora,
        trackIds: ['t_3', 't_8'],
      ),
      const Album(
        id: 'a_4',
        title: 'Golden Hour Sessions',
        artist: 'Solstice Youth',
        year: 2026,
        genre: 'Indie Pop',
        accentColor: Color(0xFF10B981),
        secondaryColor: Color(0xFFF59E0B),
        pattern: CoverPattern.vinyl,
        trackIds: ['t_5'],
      ),
    ]);

    playlists.addAll([
      const Playlist(
        id: 'pl_1',
        title: 'Ночной кодинг & Фокус',
        description: 'Спокойная электроника 80–100 BPM без отвлекающего вокала',
        accentColor: Color(0xFF06B6D4),
        secondaryColor: Color(0xFF3B82F6),
        pattern: CoverPattern.grid,
        trackIds: ['t_2', 't_7', 't_3', 't_8'],
      ),
      const Playlist(
        id: 'pl_2',
        title: 'Кибер-драйв 2026',
        description: 'Неоновый синтвейв и энергичные биты для дороги и тренировок',
        accentColor: Color(0xFFEC4899),
        secondaryColor: Color(0xFFF97316),
        pattern: CoverPattern.waves,
        trackIds: ['t_1', 't_4', 't_6'],
      ),
      const Playlist(
        id: 'pl_3',
        title: 'Совместный · Группа ПИ-23',
        description: 'Общий плейлист одногруппников — добавляй свои треки',
        accentColor: Color(0xFF10B981),
        secondaryColor: Color(0xFF6366F1),
        pattern: CoverPattern.vinyl,
        trackIds: ['t_5', 't_1', 't_3'],
        isCollaborative: true,
      ),
    ]);
  }

  Track? getTrackById(String id) {
    for (final t in tracks) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<Track> getTracksByIds(List<String> ids) {
    return ids
        .map(getTrackById)
        .whereType<Track>()
        .toList();
  }
}
