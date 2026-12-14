#!/usr/bin/env python3
"""Make the smaller showreel, confirm every cut against its film and measure the sound."""
from edl import *
imglib()
from PIL import Image
import numpy as np
import argparse
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--sheet',type=Path,default=ROOT/'music/cut.json')
p.add_argument('--score',type=Path)
p.add_argument('--gain',type=float)
p.add_argument('--crf',type=int,default=15)
p.add_argument('--poster',type=int,default=11,help='Frame number in the showreel')
p.add_argument('--force',action='store_true')
p.add_argument('--check-only',action='store_true')
p.add_argument('--resume',action='store_true',help='Continue checking an existing, fully encoded staging file before installation')
a=p.parse_args()
os.chdir(ROOT)
work=profile(a.sheet)
duration=work['seconds']
total=duration*24
if not a.score:a.score=work['score']
if a.gain is None:a.gain=work['defaultGain']
src=ROOT/(work['file']+'-4K.mp4');dest=ROOT/(work['file']+'.mp4')
takes=edit(a.sheet)
master=json.loads((Path('review/takes3840')/(work['note']+'.json')).read_text())
assert master['sha256']==digest(src)
assert master['audioSource']==digest(a.score) and master['gain']==a.gain
assert master['edit']==digest(a.sheet)
assert len(set(identify(t['key'])[0] for t in takes))==work['languages']
if dest.exists() and not (a.force or a.check_only):sys.exit('Use --force to replace '+dest.name)
tmp=dest if a.check_only else dest.with_name('.'+work['file']+'-out.mp4')
if a.resume:
    assert not a.check_only and tmp.is_file() and tmp.stat().st_mtime>=src.stat().st_mtime
    log('Resuming checks for',tmp.name)
elif not a.check_only:
    log('Preparing gallery copy from 4K')
    subprocess.run(FF+['-i',str(src),'-map','0:v:0','-map','0:a:0','-vf','scale=1920:1080:flags=lanczos+accurate_rnd,format=yuv420p,setsar=1',
        '-c:v','libx264','-preset','slow','-crf',str(a.crf),'-threads','3','-maxrate','24M','-bufsize','48M','-g','48','-bf','3',
        '-force_key_frames',','.join(f"{c['frame']/24:.9f}" for c in takes),'-video_track_timescale','24000']+
        COLOR+['-c:a','copy','-movflags','+faststart','-y',str(tmp)],check=True)
for f,w in ((src,3840),(tmp,1920)):
    v,s=probe(f)['streams']
    assert (v['width'],v['height'],v['avg_frame_rate'],v['pix_fmt'],v['color_space'])==(w,w*9//16,'24/1','yuv420p','bt709')
    assert [v[q] for q in ('color_primaries','color_transfer','color_space','color_range')]==['bt709','bt709','bt709','tv']
    assert int(v['nb_frames'])==total and float(v['duration'])==duration and float(v['start_time'])==0
    assert (s['codec_name'],s['channels'],s['sample_rate'])==('aac',2,'48000')
    assert abs(float(s['duration'])-duration)<.002 and float(s['start_time'])==0
    packet=json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_packets','-show_entries','packet=pts,dts,flags','-of','json',str(f)]))['packets']
    assert sorted(int(q['pts']) for q in packet)==list(range(0,total*1000,1000))
    assert set(c['frame']*1000 for c in takes)<={int(q['pts']) for q in packet if 'K' in q['flags']}
log('Comparing all',total,'frames with source selections')
def overview(file,start=0,count=total,cut=None):
    cmd=FF+['-ss',f'{start/24:.9f}','-i',str(file),'-frames:v',str(count),'-an','-vf',framing(cut)+'scale=128:72:flags=area,format=yuv420p,extractplanes=y','-fps_mode','passthrough','-threads','1','-f','rawvideo','-']
    return np.frombuffer(subprocess.check_output(cmd),dtype=np.uint8).reshape(count,72,128)
m=overview(src);d=overview(tmp)
motion=np.abs(np.diff(m.astype(np.int16),axis=0)).mean(axis=(1,2))
assert m.std(axis=(1,2)).min()>2 and motion.min()>0
report=[];suspect=[]
for cut in takes:
    key=cut['key'];n=cut['count'];i=cut['frame'];k=cut['start']
    high=m[i:i+n].astype(np.int16);low=d[i:i+n].astype(np.int16)
    full=Path('films',key+'.mp4')
    if full.is_file():
        ref=overview(full,k,n,cut)
        delta=np.abs(high-ref).mean(axis=(1,2))
        if np.percentile(delta,95)>11 or delta.max()>25:suspect.append(key)
        picture=dict(film=digest(full),average=round(float(delta.mean()),4),worst=round(float(delta.max()),4),frame=int(delta.argmax()+i))
    else:picture=None
    difference=np.abs(high-low).mean(axis=(1,2))
    if difference.max()>3.5:suspect.append(key)
    report.append(dict(**cut,comparison=picture,proxyMean=round(float(difference.mean()),4),proxyMax=round(float(difference.max()),4)))
log('Measuring AAC and source time alignment')
def audio_file(f):
    raw=subprocess.check_output(FF+['-i',str(f),'-vn','-ac','2','-ar','48000','-f','f32le','-'])
    return np.frombuffer(raw,dtype='<f4').reshape(-1,2)
x=audio_file(src)
y=audio_file(tmp)
assert len(x)>=duration*48000 and len(x)-duration*48000<2048
assert np.array_equal(x,y)
original=audio_file(a.score)*10**(a.gain/20)
assert len(original)==duration*48000
decoded=x[:len(original)]
correlation=(decoded*original).sum(axis=0)/np.sqrt((decoded**2).sum(axis=0)*(original**2).sum(axis=0))
assert correlation.min()>.985
parts=[]
for i in range(0,duration,4):
    sl=slice(i*48000,(i+4)*48000)
    parts.append(round(float(np.corrcoef(original[sl].ravel(),decoded[sl].ravel())[0,1]),6))
assert min(parts)>.97
meter=subprocess.run(['ffmpeg','-v','info','-nostdin','-threads','1','-i',str(tmp),'-vn','-af','ebur128=peak=true','-f','null','-'],check=True,capture_output=True,text=True).stderr.split('Summary:')[-1]
print(meter)
peak=float(re.search(r'Peak:\s*([-+0-9.]+) dBFS',meter)[1])
lufs=float(re.search(r'\bI:\s*([-+0-9.]+) LUFS',meter)[1])
assert peak<-.6 and -19<=lufs<=-13
stats=dict(master=digest(src),gallery=digest(tmp),masterBytes=src.stat().st_size,galleryBytes=tmp.stat().st_size,
   sourceComparisons=sum(c['comparison'] is not None for c in report),audio=dict(sampleRate=48000,score=digest(a.score),pcmEqual=True,
   correlation=correlation.tolist(),fourSecondWindows=parts,truePeak=peak,LUFS=lufs),suspect=suspect,cuts=report)
if suspect:
    atomic(Path('review')/(work['id']+'-inspect.json'),stats)
    sys.exit('Inspect '+', '.join(suspect))
if not a.check_only:
    raw=subprocess.check_output(FF+['-ss',f'{a.poster/24:.9f}','-i',str(tmp),'-an','-frames:v','1','-pix_fmt','rgb24','-f','rawvideo','-'])
    pic=Image.frombytes('RGB',(1920,1080),raw)
    out=ROOT/'stills'/(work['id']+'.jpg')
    out.parent.mkdir(parents=True,exist_ok=True)
    pic.save(out.with_suffix('.part.jpg'),quality=95,subsampling=0,optimize=True)
    out.with_suffix('.part.jpg').replace(out)
    tmp.replace(dest)
atomic(Path('review')/(work['id']+'-check.json'),stats)
log('Verified HD and 4K copies of',work['title'],stats['sourceComparisons'],'of',len(takes),'source films compared.')
