import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/game_assets.dart';

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _bgmPlayer = AudioPlayer(playerId: 'bgm_player');
  final AudioPlayer _ambientPlayer = AudioPlayer(playerId: 'ambient_player');

  final List<AudioPlayer> _laserPool = List.generate(
    4,
    (i) => AudioPlayer(playerId: 'laser_$i'),
  );
  final List<AudioPlayer> _explosionPool = List.generate(
    3,
    (i) => AudioPlayer(playerId: 'explosion_$i'),
  );

  int _laserIndex = 0;
  int _explosionIndex = 0;

  DateTime _lastLaserTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastExplosionTime = DateTime.fromMillisecondsSinceEpoch(0);

  Uint8List? _ambientWavBytes;
  bool isMuted = false;
  bool _initialized = false;
  bool _inBattle = false;

  // AudioContext for music/ambient (holds focus)
  static final AudioContext _musicContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.gain,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  // AudioContext for SFX (NEVER steals audio focus from BGM/Ambient)
  static final AudioContext _sfxContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      // Configure BGM
      await _bgmPlayer.setAudioContext(_musicContext);
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.28);

      // Configure procedural Space Ambient
      await _ambientPlayer.setAudioContext(_sfxContext);
      await _ambientPlayer.setReleaseMode(ReleaseMode.loop);
      await _ambientPlayer.setVolume(0.22);
      _ambientWavBytes = _generateSpaceAmbientWav(durationSeconds: 4);

      // Configure SFX pools without stealing AudioFocus
      for (final player in [..._laserPool, ..._explosionPool]) {
        await player.setAudioContext(_sfxContext);
        await player.setPlayerMode(PlayerMode.lowLatency);
        await player.setReleaseMode(ReleaseMode.stop);
      }
    } catch (e) {
      debugPrint('AudioService init warning: $e');
    }
  }

  Future<void> startBgm() async {
    if (isMuted) return;
    try {
      if (_bgmPlayer.state != PlayerState.playing) {
        await _bgmPlayer.play(AssetSource(GameAssets.bgmSound));
      }
      if (_ambientPlayer.state != PlayerState.playing &&
          _ambientWavBytes != null) {
        await _ambientPlayer.play(BytesSource(_ambientWavBytes!));
      }
      await _applyMixVolumes();
    } catch (e) {
      debugPrint('BGM/Ambient play error: $e');
    }
  }

  Future<void> setBattleMode(bool inBattle) async {
    _inBattle = inBattle;
    if (!isMuted) {
      await startBgm();
      await _applyMixVolumes();
    }
  }

  Future<void> _applyMixVolumes() async {
    try {
      await _bgmPlayer.setVolume(_inBattle ? 0.36 : 0.24);
      await _ambientPlayer.setVolume(_inBattle ? 0.16 : 0.26);
    } catch (_) {}
  }

  Future<void> pauseAll() async {
    try {
      await _bgmPlayer.pause();
      await _ambientPlayer.pause();
    } catch (_) {}
  }

  Future<void> resumeAll() async {
    if (isMuted) return;
    try {
      if (_bgmPlayer.state == PlayerState.paused) {
        await _bgmPlayer.resume();
      } else if (_bgmPlayer.state != PlayerState.playing) {
        await _bgmPlayer.play(AssetSource(GameAssets.bgmSound));
      }

      if (_ambientPlayer.state == PlayerState.paused) {
        await _ambientPlayer.resume();
      } else if (_ambientPlayer.state != PlayerState.playing &&
          _ambientWavBytes != null) {
        await _ambientPlayer.play(BytesSource(_ambientWavBytes!));
      }
    } catch (_) {}
  }

  void playLaser({double volume = 0.45}) {
    if (isMuted) return;
    final now = DateTime.now();
    if (now.difference(_lastLaserTime).inMilliseconds < 45) return;
    _lastLaserTime = now;

    final player = _laserPool[_laserIndex];
    _laserIndex = (_laserIndex + 1) % _laserPool.length;
    _triggerSfx(player, GameAssets.laserSound, volume);
  }

  void playExplosion({double volume = 0.65}) {
    if (isMuted) return;
    final now = DateTime.now();
    if (now.difference(_lastExplosionTime).inMilliseconds < 65) return;
    _lastExplosionTime = now;

    final player = _explosionPool[_explosionIndex];
    _explosionIndex = (_explosionIndex + 1) % _explosionPool.length;
    _triggerSfx(player, GameAssets.explosionSound, volume);
  }

  Future<void> _triggerSfx(
    AudioPlayer player,
    String assetPath,
    double volume,
  ) async {
    try {
      await player.stop();
      await player.setVolume(volume);
      await player.play(AssetSource(assetPath));
    } catch (_) {}
  }

  Future<void> toggleMute() async {
    isMuted = !isMuted;
    if (isMuted) {
      await pauseAll();
    } else {
      await resumeAll();
    }
  }

  Future<void> dispose() async {
    await _bgmPlayer.dispose();
    await _ambientPlayer.dispose();
    for (final p in [..._laserPool, ..._explosionPool]) {
      await p.dispose();
    }
  }

  /// Generates a seamless deep-space orbital drone (16-bit mono PCM WAV)
  Uint8List _generateSpaceAmbientWav({int durationSeconds = 4}) {
    const int sampleRate = 22050;
    final int numSamples = sampleRate * durationSeconds;
    final int dataSize = numSamples * 2;
    final ByteData buffer = ByteData(44 + dataSize);

    // RIFF WAV Header
    void writeString(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        buffer.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeString(0, 'RIFF');
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    writeString(8, 'WAVE');
    writeString(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little); // PCM chunk size
    buffer.setUint16(20, 1, Endian.little); // PCM format
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
    buffer.setUint16(32, 2, Endian.little); // Block align
    buffer.setUint16(34, 16, Endian.little); // Bits per sample
    writeString(36, 'data');
    buffer.setUint32(40, dataSize, Endian.little);

    // Seamless harmonic frequencies (integer cycles per durationSeconds)
    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      final double lfo = 0.75 + 0.25 * sin(2 * pi * (1 / durationSeconds) * t);

      // Deep reactor hum (55 Hz) + fifth (82.5 Hz) + subtle airy pad (165 Hz)
      final double sample =
          (0.50 * sin(2 * pi * 55.0 * t) +
              0.30 * sin(2 * pi * 82.5 * t) +
              0.12 * sin(2 * pi * 165.0 * t) +
              0.08 * sin(2 * pi * 220.0 * t)) *
          lfo *
          0.42;

      final int pcm = (sample.clamp(-1.0, 1.0) * 32767).round();
      buffer.setInt16(44 + i * 2, pcm, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }
}
