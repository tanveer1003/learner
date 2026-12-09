import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smc_academy/audio/mp3_join.dart';

/// [n] MPEG-2 Layer III frames, 24 kHz mono 48 kbit/s (144 bytes, 24 ms each),
/// the format tool/voice_fmt.py writes. Payload bytes are [fill].
Uint8List frames(int n, {int fill = 0, bool xing = false}) {
  final out = BytesBuilder();
  for (var i = 0; i < n + (xing ? 1 : 0); i++) {
    final f = Uint8List(144)..fillRange(4, 144, fill);
    f.setAll(0, [0xff, 0xf3, 0x64, 0xc0]);
    if (xing && i == 0) f.setAll(21, 'Info'.codeUnits);
    out.add(f);
  }
  return out.toBytes();
}

void main() {
  test('reads frame count and duration', () {
    final info = parseMp3(frames(50));
    expect(info.sampleRate, 24000);
    expect(info.frames.length, 50);
    expect(info.duration, const Duration(milliseconds: 1200));
  });

  test('skips an Info frame and an ID3 tag', () {
    final id3 = Uint8List(10 + 20)..setAll(0, [0x49, 0x44, 0x33, 4, 0, 0, 0, 0, 0, 20]);
    final info = parseMp3(Uint8List.fromList([...id3, ...frames(10, xing: true)]));
    expect(info.frames.length, 10);
    expect(info.audio.length, 10 * 144);
  });

  test('joins clips with silence frames between them', () {
    final joined = joinMp3s(
      [frames(10, fill: 1), frames(5, fill: 2)],
      silence: frames(100),
      gapMs: 240,
    );
    final info = parseMp3(joined);
    expect(info.frames.length, 10 + 10 + 5);
    expect(info.duration, const Duration(milliseconds: 600));
    expect(joined[4], 1); // first clip, then the gap, then the second clip
    expect(joined[10 * 144 + 4], 0);
    expect(joined[20 * 144 + 4], 2);
  });

  test('rejects data that is not MP3', () {
    expect(() => parseMp3(Uint8List(64)), throwsFormatException);
  });
}
