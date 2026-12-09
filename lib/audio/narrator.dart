import 'dart:io' show Directory, File;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'mp3_join.dart';

/// A narration clip that is loaded and ready to play, with its exact length.
class PreparedClip {
  final Uint8List bytes;
  final Duration duration;
  const PreparedClip(this.bytes, this.duration);
}

/// Plays pre-recorded neural-voice clips (assets/voice/*.mp3) and soft UI sounds
/// (assets/sounds/*.wav). Nothing in here ever throws: a missing clip or an audio
/// failure only means silence, so audio can never block a lesson.
class Narrator extends ChangeNotifier {
  Narrator._();
  static final Narrator I = Narrator._();

  bool _muted = false;
  bool get muted => _muted;
  set muted(bool v) {
    if (_muted == v) return;
    _muted = v;
    if (v) stop();
    notifyListeners();
  }

  AudioPlayer? _voice;
  AudioPlayer? _sfx;
  final Map<String, PreparedClip?> _cache = {};
  int _fileSeq = 0;

  /// Loads assets/voice/[name].mp3. Returns null when muted or the clip does not exist.
  Future<PreparedClip?> prepare(String name) async {
    if (_muted) return null;
    if (_cache.containsKey(name)) return _cache[name];
    try {
      final data = await rootBundle.load('assets/voice/$name.mp3');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      return _cache[name] = PreparedClip(bytes, parseMp3(bytes).duration);
    } catch (_) {
      return _cache[name] = null;
    }
  }

  /// Joins several recorded clips into one ([gapMs] of silence between them) and prepares it.
  Future<PreparedClip?> prepareJoined(
    List<String> names, {
    int gapMs = 45,
  }) async {
    if (_muted) return null;
    try {
      final parts = <Uint8List>[];
      for (final n in names) {
        final c = await prepare(n);
        if (c != null) parts.add(c.bytes);
      }
      if (parts.isEmpty) return null;
      if (parts.length == 1) return PreparedClip(parts.first, parseMp3(parts.first).duration);
      final silence = await prepare('_silence');
      if (silence == null) return null;
      final joined = joinMp3s(parts, silence: silence.bytes, gapMs: gapMs);
      return PreparedClip(joined, parseMp3(joined).duration);
    } catch (_) {
      return null;
    }
  }

  Future<Source> _source(Uint8List bytes) async {
    if (kIsWeb) return BytesSource(bytes, mimeType: 'audio/mpeg');
    // iOS and macOS cannot play raw bytes, so write a temp file (two names, alternating).
    final path =
        '${Directory.systemTemp.path}/smc_academy_voice_${_fileSeq++ % 2}.mp3';
    await File(path).writeAsBytes(bytes, flush: true);
    return DeviceFileSource(path);
  }

  Future<void> play(PreparedClip? clip, {double rate = 1}) async {
    if (clip == null || _muted) return;
    try {
      final p = _voice ??= AudioPlayer();
      await p.stop();
      await p.play(await _source(clip.bytes), volume: 1);
      await p.setPlaybackRate(rate);
    } catch (_) {}
  }

  Future<void> setRate(double rate) async {
    try {
      await _voice?.setPlaybackRate(rate);
    } catch (_) {}
  }

  Future<void> pause() async {
    try {
      await _voice?.pause();
    } catch (_) {}
  }

  Future<void> resume() async {
    if (_muted) return;
    try {
      await _voice?.resume();
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _voice?.stop();
    } catch (_) {}
  }

  /// Soft UI sounds: step, respect, success, correct, wrong.
  Future<void> sfx(String name, {double volume = .45}) async {
    if (_muted) return;
    try {
      final p = _sfx ??= AudioPlayer();
      await p.stop();
      await p.play(AssetSource('sounds/$name.wav'), volume: volume);
    } catch (_) {}
  }
}
