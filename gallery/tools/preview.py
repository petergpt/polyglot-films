#!/usr/bin/env python3
"""Preview the exact cut and mix using the six-second gallery films."""
from edl import *
import argparse
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('sheet',type=Path,default=ROOT/'music/cut.json',nargs='?')
p.add_argument('--score',type=Path)
p.add_argument('--width',type=int,default=960)
p.add_argument('--gain',type=float)
p.add_argument('--out',type=Path)
a=p.parse_args()
work=profile(a.sheet)
if not a.score:a.score=work['score']
if a.gain is None:a.gain=work['defaultGain']
w=a.width;h=w*9//16
assert w%32==0 and 320<=w<=1920
dest=(a.out or ROOT/'build'/((work['id'] if a.sheet.stem=='cut' else a.sheet.stem)+'.mp4')).resolve()
dest.parent.mkdir(exist_ok=True,parents=True)
cuts=edit(a.sheet)
tmp=dest.with_name('.'+dest.name)
assert a.score.is_file()
paths=[ROOT/f"films/{c['key']}.mp4" for c in cuts]
for path in paths:assert path.exists(),path
enc=FF+['-f','rawvideo','-s',f'{w}x{h}','-pix_fmt','yuv420p','-framerate','24','-i','pipe:0','-i',str(a.score),'-c:v','libx264','-threads','2','-preset','veryfast','-crf','16','-g','48']+COLOR+audio_opts(a.gain,a.sheet)+[str(tmp)]
with subprocess.Popen(enc,stdin=subprocess.PIPE) as movie:
    for c,file in zip(cuts,paths):
        n=c['count']
        log(c['frame']/24,file.name,c['start'],n)
        dec=FF+['-ss',f"{c['start']/24:.9f}",'-i',str(file),'-frames:v',str(n),'-vf',framing(c)+f'scale={w}:{h}:flags=lanczos','-pix_fmt','yuv420p','-threads','1','-f','rawvideo','pipe:1']
        with subprocess.Popen(dec,stdout=subprocess.PIPE) as take:
            shutil.copyfileobj(take.stdout,movie.stdin,256*1024)
            if take.wait():raise RuntimeError('Decode failed')
    movie.stdin.close()
    if movie.wait():raise RuntimeError('Encode failed')
v,a=probe(tmp)['streams']
assert int(v['nb_frames'])==work['seconds']*24 and abs(float(a['duration'])-work['seconds'])<.01
tmp.replace(dest)
log(dest.name,dest.stat().st_size,'bytes')
