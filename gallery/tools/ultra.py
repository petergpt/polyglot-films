#!/usr/bin/env python3
"""Render full 4K films from source. Compare motion and fine detail to the original film and still."""
from edl import *
imglib()
import numpy as np
from PIL import Image,ImageDraw
import argparse,traceback
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('keys',nargs='*')
p.add_argument('--device',choices=['cpu','gpu','all'],default='cpu')
p.add_argument('--build',action='store_true')
p.add_argument('--crf',type=int,default=15)
p.add_argument('--maxrate',type=int,default=66)
p.add_argument('--force',action='store_true')
p.add_argument('--verify-only',action='store_true')
args=p.parse_args()
assert not (args.force and args.verify_only)
os.chdir(ROOT)
for d in ('build','ultra','review/ultra','review/comparison'):
    Path(d).mkdir(exist_ok=True,parents=True)
def read(file):
    p=Path(file)
    return json.loads(p.read_text()) if p.exists() else {}
def overview(file):
    cmd=FF+['-i',str(file),'-vf','scale=160:90:flags=area,format=yuv420p,extractplanes=y',
           '-fps_mode','passthrough','-f','rawvideo','-']
    raw=subprocess.check_output(cmd)
    return np.frombuffer(raw,dtype=np.uint8).reshape(144,90,160).astype(np.int16)
def poster(file,i):
    cmd=FF+['-ss',f'{i/24:.9f}','-i',str(file),'-frames:v','1','-vf','scale=3840:2160:flags=lanczos+accurate_rnd',
           '-pix_fmt','rgb24','-f','rawvideo','-']
    raw=subprocess.check_output(cmd)
    assert len(raw)==3840*2160*3
    return Image.frombytes('RGB',(3840,2160),raw)
def compare(key,hd,high,n):
    # These numbers measure how much of the detail of a separately rendered
    # native still survives compression, including alignment, grain and edges.
    photos=[poster(hd,n),poster(high,n),Image.open('prints/'+key+'.jpg')]
    assert all(x.size==(3840,2160) for x in photos)
    ref=np.asarray(photos[-1].convert('L'),dtype=np.float32)
    def metric(img):
        pix=np.asarray(img.convert('L'),dtype=np.float32)
        diff=pix-ref
        sq=diff*diff
        psnr=-10*np.log10(max(1.e-12,float(sq.mean()))/255**2)
        blocks=sq.reshape(6,360,8,480).mean(axis=(1,3))
        return blocks,dict(MAE=round(float(np.abs(diff).mean()),4),PSNR=round(float(psnr),3))
    a,low=metric(photos[0]);b,full=metric(photos[1])
    order=np.argsort((a-b).ravel())[::-1]
    gain=round(full['PSNR']-low['PSNR'],3)
    # Show a high-detail crop and a fixed, centred crop side by side.
    pos=(int(order[0])%8*480,int(order[0])//8*360)
    output=Image.new('RGB',(1440,748),(15,15,16))
    draw=ImageDraw.Draw(output)
    for j,(img,name) in enumerate(zip(photos,['1080p film, enlarged','Native 4K film','Native 4K still'])):
        draw.text((j*480+10,7),name,fill='white')
        for r,(x,y) in enumerate((pos,(1680,900))):output.paste(img.crop((x,y,x+480,y+360)),(j*480,28+r*360))
        img.close()
    output.save('review/comparison/'+key+'.jpg',quality=96,subsampling=0)
    return dict(hd=low,ultra=full,gainDB=gain,winningBlocks=int((b<a).sum()),totalBlocks=int(a.size),detailXY=pos)
def report(file,key,original):
    v,=probe(file)['streams']
    assert (v['width'],v['height'],v['avg_frame_rate'],v['pix_fmt'],v['codec_name'])==(3840,2160,'24/1','yuv420p','h264')
    assert v['color_space']==v['color_primaries']==v['color_transfer']=='bt709'
    assert [v[q] for q in ('color_primaries','color_transfer','color_space','color_range')]==['bt709','bt709','bt709','tv']
    assert float(v['duration'])==6 and int(v['nb_frames'])==144 and float(v['start_time'])==0
    data=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_packets','-show_entries','packet=pts_time','-of','json',str(file)]))
    times=sorted(float(x['pts_time']) for x in data['packets'])
    assert len(times)==144 and all(abs(x-i/24)<.00001 for i,x in enumerate(times))
    hd=Path('films')/(key+'.mp4')
    assert digest(hd)==original['sha256']
    high=overview(file)
    delta=np.abs(high-overview(hd)).mean(axis=(1,2))
    motion=np.abs(np.diff(high,axis=0)).mean(axis=(1,2))
    assert motion.min()>0 and high.std(axis=(1,2)).min()>2
    detail=compare(key,hd,file,original['poster'])
    log(key,'source comparison',round(float(delta.mean()),2),'worst',round(float(delta.max()),2),
        'poster PSNR gain',detail['gainDB'],'dB, improved blocks',detail['winningBlocks'],'of',detail['totalBlocks'])
    assert np.percentile(delta,95)<11 and delta.max()<25
    return dict(width=3840,height=2160,frames=144,rate=24,duration=6,audio=False,sha256=digest(file),bytes=file.stat().st_size,
                film=original['sha256'],poster=original['poster'],still=digest('prints/'+key+'.jpg'),detail=detail,
                meanDifference=round(float(delta.mean()),4),maximumDifference=round(float(delta.max()),4),
                maxAt=int(delta.argmax()),averageMovement=round(float(motion.mean()),4))
made=set()
def expose(key):
    lang,n=identify(key)
    if args.device!='all' and (lang in GPU)!=(args.device=='gpu'):return
    dst=Path('ultra')/(key+'.mp4')
    receipt=Path('review/ultra')/(key+'.json')
    src=read('review/prints/'+key+'.json')
    pic=read('review/large/'+key+'.json')
    assert src and pic.get('film')==src['sha256']
    earlier=read(receipt)
    if args.verify_only:
        assert earlier['sha256']==digest(dst) and earlier['film']==src['sha256']
        earlier.update(report(dst,key,src))
        atomic(receipt,earlier)
        return
    if dst.exists() and not args.force:
        assert earlier.get('sha256')==digest(dst) and earlier.get('film')==src['sha256'],'Use --force to replace '+key
        log('Current',key)
        return
    if shutil.disk_usage(ROOT).free<2.6*2**30:raise OSError('Less than 2.6 GiB free')
    start=time.monotonic()
    label='-native-'+str(os.getpid())
    temporary=Path('build')/(key+label+'.mp4')
    description=sourcehashes(lang)
    cmd=[sys.executable,'-B','tools/expose.py',key,'--proof','--width','3840','--crf',str(args.crf),'--maxrate',str(args.maxrate),'--label='+label]
    if args.build and lang not in made:cmd.append('--build')
    subprocess.run(cmd,check=True)
    made.add(lang)
    data=report(temporary,key,src)
    assert description==sourcehashes(lang),'Source changed during rendering'
    assert src['sha256']==read('review/prints/'+key+'.json')['sha256']
    data.update(key=key,source=description,crf=args.crf,maxrate=args.maxrate,seconds=round(time.monotonic()-start,2),
                command=['./render',str(n),'3840','2160','0','144','144'])
    temporary.replace(dst)
    atomic(receipt,data)
    log('Checked',key,data['sha256'][:12],round(data['bytes']/1e6,1),'MB')
failed=[]
for key in args.keys or [row[0] for row in read('relay/cut.json')['takes']]:
    try:expose(key)
    except Exception:traceback.print_exc();failed.append(key)
if failed:sys.exit('Failed '+str(failed))
