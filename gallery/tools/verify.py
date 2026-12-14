#!/usr/bin/env python3
"""Decode every delivered frame. Capture a full-size still, a tile and a review strip."""
from common import *
imglib()
import numpy as np
from PIL import Image
import argparse
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('key')
p.add_argument('--input',type=Path)
p.add_argument('--receipt',type=Path)
p.add_argument('--install',action='store_true')
p.add_argument('--poster',type=int)
a=p.parse_args()
key=a.key;d=details(key)
master=ROOT/'films'/f'{key}.mp4'
clip=a.input or master
poster=a.poster if a.poster is not None else d['poster']
record=ROOT/'review/prints'/f'{key}.json'
r=json.loads(a.receipt.read_text()) if a.receipt else json.loads(record.read_text()) if record.exists() else {}
data=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(clip)]))
s,=data['streams']
assert (s['width'],s['height'],s['codec_name'],s['pix_fmt'],s['avg_frame_rate'],int(s['nb_frames']))==(1920,1080,'h264','yuv420p','24/1',144),s
assert abs(float(s['duration'])-6)<1e-5 and s['color_space']=='bt709'
if '-x264-params' in r.get('encoder',[]):
    assert s.get('color_primaries')==s.get('color_transfer')=='bt709' and s.get('color_range')=='tv'
r['color']=[s.get(k,'unspecified') for k in ('color_primaries','color_transfer','color_space','color_range')]
base=['ffmpeg','-nostdin','-v','error','-xerror','-threads','2','-filter_threads','1','-i',str(clip)]
out=['-pix_fmt','rgb24','-f','rawvideo','-']
raw=subprocess.check_output(base+['-vf','scale=256:144:flags=area','-fps_mode','passthrough']+out)
imgs=np.frombuffer(raw,dtype=np.uint8).reshape(144,144,256,3)
small=imgs[:,::2,::2].astype(np.int16)
tops=small.max(axis=(1,2,3)); low=small.min(axis=(1,2,3))
delta=np.abs(np.diff(small,axis=0)).mean(axis=(1,2,3))
mean=small.mean(axis=(1,2,3))
dark=small.std(axis=(1,2,3))
frozen=np.where(delta==0)[0].tolist()
seam=float(np.abs(small[0]-small[-1]).mean())
motion=np.abs(small[::12]-small[0]).mean(axis=(1,2,3))
warnings=[]
if frozen: warnings.append(f'{len(frozen)} matching consecutive samples')
if delta.mean()<0.2 or max(motion)<1.5: warnings.append('low motion')
if max(delta)>max(8,np.median(delta)*8): warnings.append('abrupt change')
if min(dark)<3 or min(tops-low)<22: warnings.append('near-blank frame')
if d['loop'] and seam>max(2,np.percentile(delta,99)*1.5):warnings.append('loop join')
assert len(frozen)<132 and max(motion)>.2,(key,'no movement')
assert min(tops-low)>2,(key,'blank')
sha=digest(clip)
if not a.install and r.get('sha256'):assert sha==r['sha256'],f'{key} changed'
r.update(key=key,sha256=sha,bytes=clip.stat().st_size,width=1920,height=1080,fps=24,frames=144,duration=6,audio=False,
    codec=s['codec_name'],poster=poster,title=d['title'],motion=round(float(delta.mean()),4),
    seam=round(seam,4),frozen=frozen,warning=warnings,frameMAD=np.round(delta,4).tolist(),
    lumaRange=np.round([min(mean),max(mean)],2).tolist(),maxDisplacement=round(float(motion.max()),3))
still=Image.frombytes('RGB',(1920,1080),subprocess.check_output(base+['-vf',f'select=eq(n\\,{poster})','-frames:v','1']+out))
strip=Image.new('RGB',(256*6,144*2))
for j,i in enumerate([0,12,24,36,48,60,72,84,96,108,120,143]):
    strip.paste(Image.fromarray(imgs[i]),(j%6*256,j//6*144))
for path,art,q in [(f'stills/{key}.jpg',still,95),(f'thumbs/{key}.jpg',still.resize((640,360),Image.Resampling.LANCZOS),87),(f'review/panels/{key}.jpg',strip,90)]:
    target=ROOT/path
    target.parent.mkdir(exist_ok=True,parents=True)
    t=target.with_name('.'+target.name)
    art.save(t,quality=q,subsampling=0 if q>=95 else 2,optimize=True)
    t.replace(target)
if a.install:clip.replace(master)
atomic(record,r)
log('Verified',key,'144 frames',sha[:12],'MAD',r['motion'],' '.join(warnings))
