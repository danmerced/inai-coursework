import 'package:flutter/material.dart';
import '../data/music_repository.dart';
import '../domain/models/music_models.dart';

class LibraryController extends ChangeNotifier {
  LibraryController(this._repository) {
    _likedTrackIds.addAll(['t_1', 't_3', 't_5']);
    _offlineTrackIds.addAll(['t_1', 't_2', 't_3']);
  }

  final MusicRepository _repository;

  final Set<String> _likedTrackIds = {};
  final Set<String> _offlineTrackIds = {};
  bool _offlineModeOnly = false;

  String _searchQuery = '';
  TrackMood? _selectedMood;
  RangeValues _bpmRange = const RangeValues(65, 140);

  List<Track> get allTracks => _offlineModeOnly
      ? _repository.tracks.where((t) => _offlineTrackIds.contains(t.id)).toList()
      : List.unmodifiable(_repository.tracks);

  List<Album> get albums => List.unmodifiable(_repository.albums);
  List<Playlist> get playlists => List.unmodifiable(_repository.playlists);

  bool get offlineModeOnly => _offlineModeOnly;
  String get searchQuery => _searchQuery;
  TrackMood? get selectedMood => _selectedMood;
  RangeValues get bpmRange => _bpmRange;

  bool isLiked(String trackId) => _likedTrackIds.contains(trackId);
  bool isDownloaded(String trackId) => _offlineTrackIds.contains(trackId);

  List<Track> get likedTracks =>
      _repository.tracks.where((t) => _likedTrackIds.contains(t.id)).toList();

  List<Track> get downloadedTracks =>
      _repository.tracks.where((t) => _offlineTrackIds.contains(t.id)).toList();

  List<Track> get filteredTracks {
    final q = _searchQuery.trim().toLowerCase();
    return allTracks.where((t) {
      if (_selectedMood != null && t.mood != _selectedMood) return false;
      if (t.bpm < _bpmRange.start || t.bpm > _bpmRange.end) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.artist.toLowerCase().contains(q) ||
          t.albumTitle.toLowerCase().contains(q) ||
          t.genre.toLowerCase().contains(q);
    }).toList();
  }

  List<Track> tracksByMood(TrackMood mood) =>
      allTracks.where((t) => t.mood == mood).toList();

  List<Track> getTracksByIds(List<String> ids) =>
      _repository.getTracksByIds(ids);

  void toggleLike(String trackId) {
    if (!_likedTrackIds.add(trackId)) {
      _likedTrackIds.remove(trackId);
    }
    notifyListeners();
  }

  void toggleDownload(String trackId) {
    if (!_offlineTrackIds.add(trackId)) {
      _offlineTrackIds.remove(trackId);
    }
    notifyListeners();
  }

  void setOfflineModeOnly(bool value) {
    if (_offlineModeOnly == value) return;
    _offlineModeOnly = value;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void selectMood(TrackMood? mood) {
    _selectedMood = mood;
    notifyListeners();
  }

  void setBpmRange(RangeValues range) {
    _bpmRange = range;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedMood = null;
    _bpmRange = const RangeValues(65, 140);
    notifyListeners();
  }

  void createPlaylist({
    required String title,
    required String description,
    bool isCollaborative = false,
  }) {
    final colors = [
      const Color(0xFF8B5CF6),
      const Color(0xFF06B6D4),
      const Color(0xFFEC4899),
      const Color(0xFF10B981),
      const Color(0xFFF97316),
    ];
    final accent = colors[_repository.playlists.length % colors.length];
    final playlist = Playlist(
      id: 'pl_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim().isEmpty
          ? 'Пользовательский плейлист'
          : description.trim(),
      accentColor: accent,
      secondaryColor: const Color(0xFF1E293B),
      pattern: CoverPattern.values[_repository.playlists.length % CoverPattern.values.length],
      trackIds: likedTracks.take(3).map((t) => t.id).toList(),
      isUserCreated: true,
      isCollaborative: isCollaborative,
    );
    _repository.playlists.insert(0, playlist);
    notifyListeners();
  }

  void addTrackToPlaylist(String playlistId, String trackId) {
    final idx = _repository.playlists.indexWhere((p) => p.id == playlistId);
    if (idx == -1) return;
    final pl = _repository.playlists[idx];
    if (pl.trackIds.contains(trackId)) return;
    _repository.playlists[idx] = pl.copyWith(
      trackIds: [...pl.trackIds, trackId],
    );
    notifyListeners();
  }
}
