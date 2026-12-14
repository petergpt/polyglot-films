#!/usr/bin/env python3
"""Print twenty original scenes at 4K and arrange them in the order of the voyage."""
from compose import *
route=HERE/'route.json'
program=json.loads(route.read_text())['worlds']
w,h=3840,2160
folder=ROOT/'air-prints'
ledger=ROOT/'review/air-prints'
for d in [folder,ledger]:d.mkdir(parents=True,exist_ok=True)
def read(f):return json.loads(f.read_text()) if f.is_file() else {}
def small(im,sz=(160,90)):
    return np.asarray(im.resize(sz,Image.Resampling.BOX),dtype=np.int16)
def still(k,frame,position,force=False):
    assert 48<=frame<96
    prev=program[position-1][0]
    sourceFiles=source(k)
    data=BUILD/'3840'/(prev+'--'+k+'.json')
    rec=read(data)
    t=position*96-48+frame
    final=folder/(k+'.jpg')
    receipt=ledger/(k+'.json')
    old=read(receipt)
    if not force and old and final.is_file() and old['sha256']==sha(final) and old['source']==sourceFiles and old['frame']==t:
        result=old
    else:
        # All stills come from opaque parts of the shot, so no other world is needed.
        with stream(k,w,h,frame,1) as p:
            rgba=readframe(p,w,h,4)
        assert np.all(rgba[:,:,3]==255)
        rgb=np.ascontiguousarray(rgba[:,:,:3])
        del rgba
        raw=hashlib.sha256(rgb).hexdigest()
        image=Image.fromarray(rgb)
        temp=final.with_suffix('.part.jpg')
        image.save(temp,quality=97,subsampling=0,optimize=True)
        expected=small(image)
        with Image.open(temp) as ret:
            assert ret.size==(w,h) and ret.format=='JPEG'
            delta=float(abs(expected-small(ret)).mean())
        assert delta<1 and sourceFiles==source(k)
        temp.replace(final)
        result=dict(key=k,frame=t,local=frame,file=str(final.relative_to(ROOT)),source=sourceFiles,raw=raw,
                 sha256=sha(final),width=w,height=h,meanPrintError=round(delta,4))
        note('Native print',k,t,'RGB error',result['meanPrintError'])
    if rec:
        assert rec['artists'][k]==sourceFiles and rec['settings']['w']==w
        at=rec['frames'][frame]
        assert at['frame']==frame and not at['old']
        result['take']=rec['sha256']
        result['match']=result['raw']==at['raw']
        if not result['match']:
            # Some rasterisers have minor rounding changes between isolated
            # and batched frames. Check the exact timestamp against the movie.
            mp4=data.with_suffix('.mp4')
            assert sha(mp4)==result['take']
            cmd=FF+['-ss',f'{frame/24:.9f}','-i',str(mp4),'-frames:v','1','-vf','scale=160:90:flags=area',
                    '-pix_fmt','rgb24','-threads','1','-f','rawvideo','-']
            ref=np.frombuffer(subprocess.check_output(cmd),np.uint8).reshape(90,160,3)
            with Image.open(final) as im:delta=float(abs(ref-small(im)).mean())
            result['movieError']=round(delta,4)
            note('Compare separate render',k,result['movieError'])
            assert delta<3,k
    atomic(receipt,result)
    return result
def sheet(photos):
    assert len(photos)==20
    unit=(1280,720)
    page=Image.new('RGB',(unit[0]*5,unit[1]*4))
    mini=[]
    for i,p in enumerate(photos):
        with Image.open(ROOT/p['file']) as im:
            im=im.resize(unit,Image.Resampling.LANCZOS)
        page.paste(im,(unit[0]*(i%5),unit[1]*(i//5)))
        mini.append(small(im))
    temp=ROOT/'.Air-Mail.jpg'
    page.save(temp,quality=96,subsampling=0,optimize=True)
    del page
    errors=[]
    with Image.open(temp) as image:
        assert image.size==(6400,2880)
        for i,test in enumerate(mini):
            x=unit[0]*(i%5);y=unit[1]*(i//5)
            got=small(image.crop((x,y,x+unit[0],y+unit[1])))
            errors.append(round(float(abs(test-got).mean()),4))
    assert max(errors)<1
    out=ROOT/'Air-Mail.jpg'
    temp.replace(out)
    atomic(ledger.parent/'airmail-sheet.json',dict(width=6400,height=2880,sha256=sha(out),
        route=sha(route),errors=errors,prints={p['key']:p['sha256'] for p in photos}))
    note('Checked all twenty prints',round(out.stat().st_size/1e6,1),'MB')
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('keys',nargs='*',help='Optionally limit the run to certain worlds')
    p.add_argument('--build',action='store_true',help='Compile the artists before printing')
    p.add_argument('--force',action='store_true',help='Remake even unchanged prints')
    a=p.parse_args()
    assert not set(a.keys)-{k for k,_,_ in program}
    photos=[]
    for i,(k,_,f) in enumerate(program):
        if a.keys and k not in a.keys:continue
        if a.build and (HERE/k/'build').is_file():subprocess.run(['./build'],cwd=HERE/k,check=True)
        photos.append(still(k,f,i,a.force))
    if len(photos)==20:sheet(photos)
