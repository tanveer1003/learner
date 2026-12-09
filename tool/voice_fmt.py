"""The one place that decides the voice clip format, shared by every voice tool.

Clips are MP3, 24 kHz mono, constant 48 kbit/s, with no ID3 tag, no Xing/Info header
and no bit reservoir. That makes every file a plain run of independent frames, so the app
(lib/audio/mp3_join.dart) can join clips by putting their bytes end to end and get the exact
length by counting frames. Speech at this setting is about 8x smaller than 16-bit WAV.
"""
import os, shutil, subprocess

EXT = '.mp3'
BITRATE = '48k'


def ffmpeg():
    """ffmpeg on PATH, else the binary bundled with `pip install imageio-ffmpeg`."""
    exe = shutil.which('ffmpeg')
    if exe:
        return exe
    try:
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except ImportError:
        raise SystemExit('ffmpeg not found: install ffmpeg or `pip install imageio-ffmpeg`')


def encode(src, dst):
    """Any audio file -> a clip in the app's format (written to a temp name, then renamed)."""
    tmp = dst + '.part'
    subprocess.run([ffmpeg(), '-y', '-loglevel', 'error', '-i', src,
                    '-ar', '24000', '-ac', '1', '-c:a', 'libmp3lame', '-b:a', BITRATE,
                    '-reservoir', '0', '-write_xing', '0', '-id3v2_version', '0',
                    '-map_metadata', '-1', '-f', 'mp3', tmp], check=True)
    if os.path.getsize(tmp) < 200:
        os.remove(tmp)
        raise RuntimeError(f'empty output for {src}')
    os.replace(tmp, dst)
