#!/usr/bin/env python3
"""Make a fresh 3840x2160 still from the scene, never from a scaled movie."""
from common import *
imglib()
import numpy as np
from PIL import Image,ImageOps
import argparse
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('keys',nargs='*')
p.add_argument('--device',choices=['cpu','gpu','all'],default='cpu')
p.add_argument('--force',action='store_true')
p.add_argument('--from-tree',type=Path)
p.add_argument('--frame',type=int)
p.add_argument('--width',type=int,default=3840)
a=p.parse_args()
os.chdir(ROOT)
for d in ['prints','review/large','build']:Path(d).mkdir(parents=True,exist_ok=True)
def expose(key):
    lang,n=identify(key)
    if a.device!='all' and (lang in GPU)!=(a.device=='gpu'):return
    receipt=Path('review/prints')/(key+'.json')
    data=json.loads(receipt.read_text())
    frame=a.frame if a.frame is not None else data['poster']
    dest=Path('prints')/(key+'.jpg')
    note=Path('review/large')/(key+'.json')
    if dest.exists() and note.exists() and not a.force:
        old=json.loads(note.read_text())
        if old['film']==data['sha256'] and frame==old['frame']:return
    if shutil.disk_usage(ROOT).free<2.5*2**30:sys.exit('Less than 2.5 GiB available')
    top=studio(lang) if not a.from_tree else a.from_tree.resolve()/'studios'/lang
    w=a.width;h=w*9//16
    assert w>=1920 and w%32==0
    cmd=['./render',*map(str,[n,w,h,frame,1,144])]
    start=time.monotonic()
    env=os.environ.copy()
    if lang in {'java','kotlin'}: env['_JAVA_OPTIONS']='-Xmx1400m'
    raw=subprocess.check_output(cmd,cwd=top,timeout=270,env=env)
    assert len(raw)==w*h*3, (key,len(raw))
    image=Image.frombytes('RGB',(w,h),raw)
    del raw
    ref=Image.open(Path('stills')/(key+'.jpg'))
    def tiny(im):return np.array(im.resize((192,108),Image.Resampling.LANCZOS),dtype=np.float32)
    r=tiny(ref);s=tiny(image)
    error=float(np.abs(r-s).mean())
    corr=float(np.corrcoef(r.ravel(),s.ravel())[0,1])
    if s.std()<1 or (error>30 and corr<.65):raise RuntimeError(f'Inspect frame {key} MAD {error} corr {corr}')
    tmp=dest.with_suffix('.new.jpg')
    image.save(tmp,quality=94,subsampling=0,optimize=True)
    with Image.open(tmp) as check: check.load();assert check.size==(w,h)
    if w!=3840:tmp.rename(Path('build')/(key+f'-{w}.jpg'));return
    tmp.replace(dest)
    seconds=round(time.monotonic()-start,2)
    atomic(note,dict(key=key,film=data['sha256'],sha256=digest(dest),width=w,height=h,frame=frame,
        command=cmd,renderSeconds=seconds,thumbnailMAD=round(error,3),correlation=round(corr,4),bytes=dest.stat().st_size))
    log(key,f'{w}x{h}',frame,round(dest.stat().st_size/1e6,2),'MB',seconds,'s','MAD',round(error,2),'correlation',round(corr,3))
failed=[]
for k in a.keys or sorted(f.stem for f in Path('review/prints').glob('*.json')):
    try: expose(k)
    except Exception as exc:
        log('Failed',k,repr(exc))
        failed.append(k)
if failed:sys.exit('Failed: '+', '.join(failed))
