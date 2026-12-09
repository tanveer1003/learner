import 'dart:typed_data';

/// Minimal MP3 frame reader/joiner. Pure Dart, no Flutter imports.
///
/// The voice clips are written by tool/voice_fmt.py as constant-bitrate MP3 with no ID3
/// tag, no Xing/Info header and no bit reservoir, so each file is a plain run of
/// independent frames. Joining is then just putting frames end to end, and the length is
/// the number of frames times the samples per frame.
class Mp3Info {
  final int sampleRate;
  final int samplesPerFrame;

  /// Start offset and length of every audio frame.
  final List<(int, int)> frames;
  final Uint8List bytes;
  const Mp3Info(this.sampleRate, this.samplesPerFrame, this.frames, this.bytes);

  Duration get duration => Duration(
    microseconds: frames.length * samplesPerFrame * 1000000 ~/ sampleRate,
  );

  /// The audio frames only (any tag or Xing/Info frame left out).
  Uint8List get audio => frames.isEmpty
      ? Uint8List(0)
      : Uint8List.sublistView(
          bytes,
          frames.first.$1,
          frames.last.$1 + frames.last.$2,
        );
}

// Layer III bitrates in kbit/s, by bitrate index.
const _brV1 = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320];
const _brV2 = [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160];
const _srV1 = [44100, 48000, 32000];

bool _tagAt(Uint8List b, int o, String t) {
  if (o + t.length > b.length) return false;
  for (var i = 0; i < t.length; i++) {
    if (b[o + i] != t.codeUnitAt(i)) return false;
  }
  return true;
}

Mp3Info parseMp3(Uint8List b) {
  var pos = 0;
  // Skip an ID3v2 tag if one is there.
  if (_tagAt(b, 0, 'ID3') && b.length >= 10) {
    pos = 10 + ((b[6] & 0x7f) << 21 | (b[7] & 0x7f) << 14 | (b[8] & 0x7f) << 7 | (b[9] & 0x7f));
  }
  int? rate, spf;
  final frames = <(int, int)>[];
  while (pos + 4 <= b.length) {
    if (b[pos] != 0xff || (b[pos + 1] & 0xe0) != 0xe0) {
      if (frames.isEmpty) {
        pos++; // junk before the first frame
        continue;
      }
      break; // trailing tag or junk
    }
    final ver = (b[pos + 1] >> 3) & 3; // 3 = MPEG1, 2 = MPEG2, 0 = MPEG2.5
    final layer = (b[pos + 1] >> 1) & 3; // 1 = Layer III
    final bri = b[pos + 2] >> 4;
    final sri = (b[pos + 2] >> 2) & 3;
    final pad = (b[pos + 2] >> 1) & 1;
    if (ver == 1 || layer != 1 || bri == 0 || bri == 15 || sri == 3) {
      throw const FormatException('Not a Layer III MP3 frame');
    }
    final v1 = ver == 3;
    final sr = _srV1[sri] ~/ (v1 ? 1 : (ver == 2 ? 2 : 4));
    final br = (v1 ? _brV1 : _brV2)[bri] * 1000;
    final len = (v1 ? 144 : 72) * br ~/ sr + pad;
    rate ??= sr;
    spf ??= v1 ? 1152 : 576;
    if (sr != rate) throw const FormatException('Sample rate changes mid-file');
    if (pos + len > b.length) break; // cut-off last frame
    frames.add((pos, len));
    pos += len;
  }
  if (frames.isEmpty) throw const FormatException('No MP3 frames');
  // A Xing/Info frame carries no audio.
  final f0 = frames.first;
  for (final t in const ['Xing', 'Info']) {
    for (var o = f0.$1 + 4; o < f0.$1 + 40; o++) {
      if (_tagAt(b, o, t)) {
        frames.removeAt(0);
        return Mp3Info(rate!, spf!, frames, b);
      }
    }
  }
  return Mp3Info(rate!, spf!, frames, b);
}

/// Joins clips (all must share one sample rate) with [gapMs] of silence between them,
/// cut from [silence] (a clip of digital silence in the same format).
Uint8List joinMp3s(List<Uint8List> clips, {required Uint8List silence, int gapMs = 45}) {
  if (clips.isEmpty) throw ArgumentError('no clips to join');
  final parsed = clips.map(parseMp3).toList();
  final sil = parseMp3(silence);
  final rate = parsed.first.sampleRate;
  if (parsed.any((p) => p.sampleRate != rate) || sil.sampleRate != rate) {
    throw const FormatException('All clips must share one sample rate');
  }
  final frameUs = sil.samplesPerFrame * 1000000 / rate;
  final n = (gapMs * 1000 / frameUs).round().clamp(0, sil.frames.length);
  final gap = n == 0
      ? Uint8List(0)
      : Uint8List.sublistView(
          silence,
          sil.frames.first.$1,
          sil.frames[n - 1].$1 + sil.frames[n - 1].$2,
        );
  final out = BytesBuilder(copy: false);
  for (var i = 0; i < parsed.length; i++) {
    out.add(parsed[i].audio);
    if (i < parsed.length - 1) out.add(gap);
  }
  return out.toBytes();
}
