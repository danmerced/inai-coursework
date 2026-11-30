import 'package:flutter/material.dart';

enum TrackMood {
  focus(
    label: 'Фокус',
    icon: Icons.center_focus_strong_rounded,
    color: Color(0xFF06B6D4),
    bpmRange: '80–105 BPM',
  ),
  chill(
    label: 'Ночной чилл',
    icon: Icons.nights_stay_rounded,
    color: Color(0xFF8B5CF6),
    bpmRange: '68–90 BPM',
  ),
  energy(
    label: 'Энергия',
    icon: Icons.bolt_rounded,
    color: Color(0xFFF97316),
    bpmRange: '122–140 BPM',
  ),
  cyber(
    label: 'Киберпанк',
    icon: Icons.memory_rounded,
    color: Color(0xFFEC4899),
    bpmRange: '108–126 BPM',
  ),
  indie(
    label: 'Инди-вайб',
    icon: Icons.wb_twilight_rounded,
    color: Color(0xFF10B981),
    bpmRange: '92–115 BPM',
  );

  const TrackMood({
    required this.label,
    required this.icon,
    required this.color,
    required this.bpmRange,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String bpmRange;
}

enum CoverPattern { vinyl, waves, prism, aurora, grid }

enum RepeatMode { off, all, one }

class LyricLine {
  const LyricLine({
    required this.timestamp,
    required this.text,
  });

  final Duration timestamp;
  final String text;
}

class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.albumId,
    required this.albumTitle,
    required this.genre,
    required this.mood,
    required this.bpm,
    required this.duration,
    required this.playsCount,
    required this.accentColor,
    required this.secondaryColor,
    required this.pattern,
    required this.baseFrequencyHz,
    required this.lyrics,
    this.isExplicit = false,
  });

  final String id;
  final String title;
  final String artist;
  final String albumId;
  final String albumTitle;
  final String genre;
  final TrackMood mood;
  final int bpm;
  final Duration duration;
  final int playsCount;
  final Color accentColor;
  final Color secondaryColor;
  final CoverPattern pattern;

  /// Root note frequency used by the built-in procedural audio synth.
  final double baseFrequencyHz;
  final List<LyricLine> lyrics;
  final bool isExplicit;
}

class Album {
  const Album({
    required this.id,
    required this.title,
    required this.artist,
    required this.year,
    required this.genre,
    required this.accentColor,
    required this.secondaryColor,
    required this.pattern,
    required this.trackIds,
  });

  final String id;
  final String title;
  final String artist;
  final int year;
  final String genre;
  final Color accentColor;
  final Color secondaryColor;
  final CoverPattern pattern;
  final List<String> trackIds;
}

class Playlist {
  const Playlist({
    required this.id,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.secondaryColor,
    required this.pattern,
    required this.trackIds,
    this.isUserCreated = false,
    this.isCollaborative = false,
  });

  final String id;
  final String title;
  final String description;
  final Color accentColor;
  final Color secondaryColor;
  final CoverPattern pattern;
  final List<String> trackIds;
  final bool isUserCreated;
  final bool isCollaborative;

  Playlist copyWith({
    String? title,
    String? description,
    List<String>? trackIds,
  }) {
    return Playlist(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      accentColor: accentColor,
      secondaryColor: secondaryColor,
      pattern: pattern,
      trackIds: trackIds ?? this.trackIds,
      isUserCreated: isUserCreated,
      isCollaborative: isCollaborative,
    );
  }
}

class EqPreset {
  const EqPreset({
    required this.id,
    required this.name,
    required this.bands,
  });

  final String id;
  final String name;

  /// 5 bands (60Hz, 230Hz, 910Hz, 3.6kHz, 14kHz), range -1.0 .. 1.0
  final List<double> bands;
}
