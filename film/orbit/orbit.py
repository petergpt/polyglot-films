#!/usr/bin/env python3
"""Run from the orbit folder with python3 orbit.py [render|check]."""
import hashlib
import json
import os
from pathlib import Path
import struct
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ENGINE = HERE.parent.parent / 'comparison/engines'
SCENE = ENGINE / 'studios/three-06/scene.js'
DRIVER = ENGINE / 'tools/three.cjs'
OUTPUT = HERE / 'arc.mp4'
assert hashlib.sha256(SCENE.read_bytes()).hexdigest() == '74d327e3062520536379595d845e46b23eab40d859cac19b80259cb5e016ea2a'
assert hashlib.sha256(DRIVER.read_bytes()).hexdigest() == '225c797d0481d49ebf6c74dfbcb88f8df9f03b092cb3d832b4f272124b6cedaf'


def patched():
    source = SCENE.read_text()
    first = '  return function(t){\n    const th='
    last = '    draw();\n  };\n}'
    assert source.count(first) == source.count(last) == 1
    source = source.replace(first, '  let frozen;\n  function freeze(t){\n    const th=')
    return source.replace(last, '    return {theta,range,target,start:cam.position.clone()};\n  }\n'
                          + (HERE/'camera.js').read_text() + '}')


def expose(source, frames, out=None):
    # This driver reads scene.js in its working directory. Leave the studio alone.
    path = HERE / 'scene.js'
    with path.open('x') as f:
        f.write(source)
    hashes = {}
    try:
        key = dict(width=3840, height=2160, final=True, frames=list(frames))
        rd, wr = os.pipe()
        with os.fdopen(rd, 'rb') as stream:
            child = subprocess.Popen(['node', str(DRIVER), json.dumps(key)],
                                     env=dict(os.environ, FRAME_FD=str(wr)), pass_fds=[wr], cwd=HERE)
            os.close(wr)
            try:
                for n in frames:
                    head = stream.read(4)
                    if len(head) != 4:
                        raise RuntimeError(f'Renderer stopped before frame {n}')
                    size, = struct.unpack('>I', head)
                    frame = stream.read(size)
                    if len(frame) != size:
                        raise RuntimeError('Short frame')
                    hashes[n] = hashlib.sha256(frame).hexdigest()
                    if out is not None:
                        out.write(frame)
                if child.wait():
                    raise RuntimeError('Renderer failed')
            finally:
                if child.poll() is None:
                    child.terminate()
                    child.wait()
    finally:
        path.unlink()
    return hashes


def render():
    scratch = HERE / 'arc.encoding.mp4'
    cmd = ['ffmpeg', '-hide_banner', '-v', 'error', '-n', '-threads', '2',
           '-f', 'image2pipe', '-framerate', '24', '-c:v', 'png', '-i', 'pipe:0', '-an',
           '-vf', 'scale=in_range=full:out_range=tv:out_color_matrix=bt709:flags=lanczos+accurate_rnd,format=yuv420p',
           '-color_range', 'tv', '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709',
           '-c:v', 'libx264', '-preset', 'fast', '-threads', '4', '-crf', '15',
           '-maxrate', '75M', '-bufsize', '75M', '-g', '48', '-video_track_timescale', '24000', str(scratch)]
    with subprocess.Popen(cmd, stdin=subprocess.PIPE) as encoder:
        hashes = expose(patched(), range(144), encoder.stdin)
        encoder.stdin.close()
        if encoder.wait():
            raise RuntimeError('Encode failed')
    verify(hashes)
    # Explicitly set both the AVC VUI and MP4 colour record. Some FFmpeg
    # builds discard user-specified transfer and primaries during PNG import.
    tagged = HERE / 'arc.tagged.mp4'
    subprocess.run(['ffmpeg', '-v', 'error', '-n', '-i', str(scratch),
                    '-map', '0:v:0', '-an', '-c:v', 'copy', '-bsf:v',
                    'h264_metadata=video_full_range_flag=0:colour_primaries=1:transfer_characteristics=1:matrix_coefficients=1',
                    '-color_range', 'tv', '-colorspace', 'bt709', '-color_primaries', 'bt709',
                    '-color_trc', 'bt709', '-video_track_timescale', '24000', '-movflags', '+write_colr',
                    str(tagged)], check=True)
    tagged.replace(OUTPUT)
    scratch.unlink()


def verify(hashes):
    original = expose(SCENE.read_text(), [86])[86]
    assert len(hashes) == 144
    assert all(hashes[i] == original for i in range(7))
    assert all(hashes[i] == hashes[143] for i in range(132, 144))
    assert len(set(hashes.values())) == 127
    print(f'Uncompressed join PNG {original}\nUncompressed last PNG {hashes[143]}')
    print('Original 86 = arc 0–6. 127 unique camera views. End hold 132–143.')


if __name__ == '__main__':
    mode = sys.argv[1] if len(sys.argv) > 1 else 'render'
    if mode == 'render':
        render()
    elif mode == 'check':
        verify(expose(patched(), range(144)))
    else:
        raise SystemExit('Expected render or check')
