import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../data/music_repository.dart';
import '../domain/models/music_models.dart';
import '../services/synth_audio_service.dart';

class PlayerController extends ChangeNotifier {
  PlayerController(this._repository, this._audio) {
    // Preload initial queue so mini-player is ready
    _queue = List<Track>.from(_repository.tracks);
    if (_queue.isNotEmpty) {
      _currentIndex = 0;
    }
  }

  final MusicRepository _repository;
  final SynthAudioService _audio;

  List<Track> _queue = [];
  int _currentIndex = -1;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  bool _isShuffle = false;
  RepeatMode _repeatMode = RepeatMode.all;
  double _playbackSpeed = 1.0;

  // Equalizer state (5 bands)
  String _activeEqPresetId = 'flat';
  List<double> _eqBands = [0.0, 0.0, 0.0, 0.0, 0.0];

  // Sleep timer
  Duration? _sleepTimerRemaining;
  Timer? _tickTimer;

  List<Track> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  Track? get currentTrack =>
      (_currentIndex >= 0 && _currentIndex < _queue.length)
          ? _queue[_currentIndex]
          : null;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => currentTrack?.duration ?? Duration.zero;
  double get progress {
    final total = duration.inMilliseconds;
    if (total <= 0) return 0.0;
    return (_position.inMilliseconds / total).clamp(0.0, 1.0).toDouble();
  }

  bool get isShuffle => _isShuffle;
  RepeatMode get repeatMode => _repeatMode;
  double get playbackSpeed => _playbackSpeed;
  String get activeEqPresetId => _activeEqPresetId;
  List<double> get eqBands => List.unmodifiable(_eqBands);
  Duration? get sleepTimerRemaining => _sleepTimerRemaining;

  int get activeLyricIndex {
    final track = currentTrack;
    if (track == null || track.lyrics.isEmpty) return -1;
    int idx = 0;
    for (int i = 0; i < track.lyrics.length; i++) {
      if (_position >= track.lyrics[i].timestamp) {
        idx = i;
      } else {
        break;
      }
    }
    return idx;
  }

  Future<void> playTrack(Track track, {List<Track>? contextQueue}) async {
    if (contextQueue != null && contextQueue.isNotEmpty) {
      _queue = List<Track>.from(contextQueue);
      _currentIndex = _queue.indexWhere((t) => t.id == track.id);
      if (_currentIndex == -1) {
        _queue.insert(0, track);
        _currentIndex = 0;
      }
    } else {
      final existingIdx = _queue.indexWhere((t) => t.id == track.id);
      if (existingIdx != -1) {
        _currentIndex = existingIdx;
      } else {
        _queue.insert(0, track);
        _currentIndex = 0;
      }
    }

    _position = Duration.zero;
    _isPlaying = true;
    _startTicker();
    notifyListeners();

    await _audio.playTrack(track, speed: _playbackSpeed);
  }

  Future<void> togglePlayPause() async {
    final track = currentTrack;
    if (track == null) return;

    if (_isPlaying) {
      _isPlaying = false;
      _tickTimer?.cancel();
      notifyListeners();
      await _audio.pause();
    } else {
      _isPlaying = true;
      _startTicker();
      notifyListeners();
      if (_position == Duration.zero) {
        await _audio.playTrack(track, speed: _playbackSpeed);
      } else {
        await _audio.resume();
      }
    }
  }

  Future<void> seek(Duration newPosition) async {
    final maxMs = duration.inMilliseconds;
    final clampedMs = newPosition.inMilliseconds.clamp(0, maxMs).toInt();
    _position = Duration(milliseconds: clampedMs);
    notifyListeners();
  }

  Future<void> next() async {
    if (_queue.isEmpty) return;
    if (_isShuffle && _queue.length > 1) {
      final rnd = Random();
      int nextIdx = _currentIndex;
      while (nextIdx == _currentIndex) {
        nextIdx = rnd.nextInt(_queue.length);
      }
      _currentIndex = nextIdx;
    } else if (_currentIndex + 1 < _queue.length) {
      _currentIndex++;
    } else if (_repeatMode == RepeatMode.all) {
      _currentIndex = 0;
    } else {
      _isPlaying = false;
      _tickTimer?.cancel();
      await _audio.pause();
      notifyListeners();
      return;
    }

    _position = Duration.zero;
    _isPlaying = true;
    _startTicker();
    notifyListeners();
    await _audio.playTrack(_queue[_currentIndex], speed: _playbackSpeed);
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      _currentIndex--;
    } else if (_repeatMode == RepeatMode.all) {
      _currentIndex = _queue.length - 1;
    } else {
      await seek(Duration.zero);
      return;
    }

    _position = Duration.zero;
    _isPlaying = true;
    _startTicker();
    notifyListeners();
    await _audio.playTrack(_queue[_currentIndex], speed: _playbackSpeed);
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void cycleRepeatMode() {
    switch (_repeatMode) {
      case RepeatMode.off:
        _repeatMode = RepeatMode.all;
        break;
      case RepeatMode.all:
        _repeatMode = RepeatMode.one;
        break;
      case RepeatMode.one:
        _repeatMode = RepeatMode.off;
        break;
    }
    notifyListeners();
  }

  Future<void> setPlaybackSpeed(double speed) async {
    _playbackSpeed = speed;
    notifyListeners();
    await _audio.setSpeed(speed);
  }

  // --- Queue management ---
  void addToQueue(Track track) {
    _queue.add(track);
    notifyListeners();
  }

  void playNext(Track track) {
    final insertAt = (_currentIndex + 1).clamp(0, _queue.length).toInt();
    _queue.insert(insertAt, track);
    notifyListeners();
  }

  void removeFromQueue(int index) {
    if (index < 0 || index >= _queue.length || index == _currentIndex) return;
    _queue.removeAt(index);
    if (index < _currentIndex) {
      _currentIndex--;
    }
    notifyListeners();
  }

  void reorderQueue(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) newIndex -= 1;
    final moved = _queue.removeAt(oldIndex);
    _queue.insert(newIndex, moved);

    if (oldIndex == _currentIndex) {
      _currentIndex = newIndex;
    } else if (oldIndex < _currentIndex && newIndex >= _currentIndex) {
      _currentIndex--;
    } else if (oldIndex > _currentIndex && newIndex <= _currentIndex) {
      _currentIndex++;
    }
    notifyListeners();
  }

  // --- Equalizer ---
  void applyEqPreset(EqPreset preset) {
    _activeEqPresetId = preset.id;
    _eqBands = List<double>.from(preset.bands);
    _updateVolumeFromEq();
    notifyListeners();
  }

  void setEqBand(int index, double value) {
    if (index < 0 || index >= _eqBands.length) return;
    _eqBands[index] = value.clamp(-1.0, 1.0).toDouble();
    _activeEqPresetId = 'custom';
    _updateVolumeFromEq();
    notifyListeners();
  }

  void _updateVolumeFromEq() {
    final avgBoost = _eqBands.reduce((a, b) => a + b) / _eqBands.length;
    final vol = (0.75 + avgBoost * 0.2).clamp(0.35, 1.0).toDouble();
    _audio.setVolume(vol);
  }

  // --- Sleep timer ---
  void setSleepTimer(Duration? duration) {
    _sleepTimerRemaining = duration;
    notifyListeners();
  }

  void _startTicker() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!_isPlaying) return;

      final stepMs = (500 * _playbackSpeed).round();
      _position += Duration(milliseconds: stepMs);

      if (_sleepTimerRemaining != null) {
        final nextRem = _sleepTimerRemaining! - const Duration(milliseconds: 500);
        if (nextRem <= Duration.zero) {
          _sleepTimerRemaining = null;
          togglePlayPause();
          return;
        } else {
          _sleepTimerRemaining = nextRem;
        }
      }

      if (_position >= duration && duration > Duration.zero) {
        if (_repeatMode == RepeatMode.one) {
          _position = Duration.zero;
        } else {
          next();
          return;
        }
      }

      notifyListeners();
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _audio.dispose();
    super.dispose();
  }
}
