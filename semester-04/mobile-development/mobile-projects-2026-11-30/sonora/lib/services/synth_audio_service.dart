import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../domain/models/music_models.dart';

class SynthAudioService {
  SynthAudioService();

  final AudioPlayer _player = AudioPlayer(playerId: 'sonora_main_player');
  final Map<String, Uint8List> _wavCache = {};
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: true,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
          ),
        ),
      );
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(0.75);
    } catch (e) {
      debugPrint('SynthAudioService init warning: $e');
    }
  }

  Future<void> playTrack(Track track, {double speed = 1.0}) async {
    await init();
    try {
      final bytes = _wavCache.putIfAbsent(
        track.id,
        () => _generateTrackLoopWav(
          baseFreq: track.baseFrequencyHz,
          bpm: track.bpm,
          mood: track.mood,
        ),
      );
      await _player.stop();
      await _player.play(BytesSource(bytes));
      await _player.setPlaybackRate(speed.clamp(0.5, 2.0).toDouble());
    } catch (e) {
      debugPrint('SynthAudioService play error: $e');
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (_) {}
  }

  Future<void> resume() async {
    try {
      await _player.resume();
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  Future<void> setSpeed(double speed) async {
    try {
      await _player.setPlaybackRate(speed.clamp(0.5, 2.0).toDouble());
    } catch (_) {}
  }

  Future<void> setVolume(double volume) async {
    try {
      await _player.setVolume(volume.clamp(0.0, 1.0).toDouble());
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _player.dispose();
  }

  /// Generates a 4-bar seamless musical loop (16-bit mono PCM WAV)
  Uint8List _generateTrackLoopWav({
    required double baseFreq,
    required int bpm,
    required TrackMood mood,
  }) {
    const int sampleRate = 22050;
    final double beatSec = 60.0 / bpm;
    final double loopDuration = beatSec * 8; // 8 beats (2 bars)
    final int numSamples = (sampleRate * loopDuration).round();
    final int dataSize = numSamples * 2;
    final ByteData buffer = ByteData(44 + dataSize);

    void writeString(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        buffer.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    // Standard RIFF WAV header
    writeString(0, 'RIFF');
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    writeString(8, 'WAVE');
    writeString(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little); // PCM
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);
    writeString(36, 'data');
    buffer.setUint32(40, dataSize, Endian.little);

    // Musical scale ratios (minor pentatonic / ambient)
    const List<double> arpRatios = [1.0, 1.189, 1.335, 1.498, 1.782, 1.498, 1.335, 1.189];
    final bool hasPunchyKick = mood == TrackMood.energy || mood == TrackMood.cyber;

    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      final double beatPos = t / beatSec;
      final int step = beatPos.floor() % arpRatios.length;
      final double stepFrac = beatPos - beatPos.floor();

      // 1. Warm Bass Pad (root + fifth)
      final double bassFreq = baseFreq * 0.5;
      final double pad = 0.28 * sin(2 * pi * bassFreq * t) +
          0.16 * sin(2 * pi * (bassFreq * 1.5) * t);

      // 2. Pluck / Arpeggio note
      final double noteFreq = baseFreq * arpRatios[step];
      final double env = exp(-stepFrac * (hasPunchyKick ? 5.5 : 3.2));
      final double pluck = (0.30 * sin(2 * pi * noteFreq * t) +
              0.10 * sin(2 * pi * noteFreq * 2.0 * t)) *
          env;

      // 3. Soft Kick drum on every beat
      double kick = 0.0;
      if (stepFrac < 0.18) {
        final double kEnv = exp(-stepFrac * 24.0);
        final double kFreq = 110.0 * exp(-stepFrac * 14.0) + 42.0;
        kick = (hasPunchyKick ? 0.34 : 0.16) * sin(2 * pi * kFreq * t) * kEnv;
      }

      // Smooth fade at loop edges to prevent clicks
      double edgeFade = 1.0;
      if (i < 300) edgeFade = i / 300.0;
      if (i > numSamples - 300) edgeFade = (numSamples - i) / 300.0;

      final double mix = (pad + pluck + kick) * 0.58 * edgeFade;
      final int pcm = (mix.clamp(-1.0, 1.0) * 32767).round();
      buffer.setInt16(44 + i * 2, pcm, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }
}
