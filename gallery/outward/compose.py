#!/usr/bin/env python3
"""Stream two adjacent worlds directly from their own programs to a single camera."""
from pathlib import Path
import os,sys,subprocess,ctypes,hashlib,math,json,time,shutil,argparse,contextlib
os.environ['PYTHONDONTWRITEBYTECODE']='1'
sys.dont_write_bytecode=True
for k in ('OPENBLAS_NUM_THREADS','OMP_NUM_THREADS','VECLIB_MAXIMUM_THREADS','MKL_NUM_THREADS','NUMEXPR_NUM_THREADS'):os.environ[k]='1'
HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
BUILD=ROOT/'build/outward'
BUILD.mkdir(exist_ok=True,parents=True)
from PIL import Image
import numpy as np
def note(*items):print(time.strftime('%H:%M:%S'),*items,flush=True)
def sha(path):
    with Path(path).open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def atomic(file,data):
    part=file.with_name('.'+file.name+str(os.getpid()))
    part.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
    part.replace(file)
def executable():
    src=HERE/'window.cpp'
    binary=BUILD/('window-'+sha(src)[:16]+'.dylib')
    if not binary.is_file():
        tmp=binary.with_name('.'+str(os.getpid())+'.part')
        subprocess.run([os.environ.get('CXX','c++'),'-std=c++17','-O3','-fPIC','-dynamiclib' if sys.platform=='darwin' else '-shared',str(src),'-o',str(tmp)],check=True)
        tmp.replace(binary)
    handle=ctypes.CDLL(str(binary))
    fn=handle.window_rgba
    fn.argtypes=[ctypes.c_void_p]*3+[ctypes.c_int]*2+[ctypes.c_void_p]*2
    fn.restype=ctypes.c_int
    return fn
def source(studio):
    base=HERE/studio
    assert studio and base.is_dir() and base.resolve().parent==HERE and not base.is_symlink()
    return {str(p.relative_to(base)):sha(p) for p in sorted(base.rglob('*')) if p.is_file() and not any(q.startswith('.') or q in ('node_modules', '__pycache__') for q in p.relative_to(base).parts) and p.suffix not in ('.md','.pyc','.class','.o','.log','.jpg','.png')}
def path(studio):
    rows=subprocess.check_output(['./track'],cwd=HERE/studio,text=True).strip().splitlines()
    track=np.array([[float(n) for n in r.split()] for r in rows],dtype='d',order='C')
    assert track.shape==(48,4) and np.isfinite(track).all() and (track[:,2]>0).all(),(studio,track.shape)
    assert np.array_equal(track[0],[.5,.5,1,0]),(studio,track[0])
    return track
def over(fn,back,front,pose):
    h,w,c=front.shape
    assert c==4 and front.flags.c_contiguous and front.dtype==np.uint8
    if back is not None:assert back.shape==front.shape and back.flags.c_contiguous and back.dtype==np.uint8
    pose=np.asarray(pose,dtype='d',order='C')
    assert pose.shape==(4,)
    rgb=np.empty((h,w,3),dtype=np.uint8)
    stats=np.zeros(4,dtype='d')
    status=fn(back.ctypes.data if back is not None else None,front.ctypes.data,rgb.ctypes.data,w,h,pose.ctypes.data,stats.ctypes.data)
    if status:raise ValueError({-1:'Bad track',-2:'Transparent outgoing scene',-3:'Uncovered second half'}.get(status))
    return rgb,stats
FF=['ffmpeg','-hide_banner','-nostdin','-v','error','-xerror','-threads','1','-filter_threads','1']
def encode(dest,w,h,crf,rate,preset):
    filt='scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p,setsar=1'
    return FF+['-f','rawvideo','-pixel_format','rgb24','-video_size',f'{w}x{h}','-framerate','24','-i','pipe:0','-an','-vf',filt,
        '-c:v','libx264','-threads','3','-preset',preset,'-g','48','-keyint_min','48','-sc_threshold','0','-crf',str(crf),'-maxrate',str(rate)+'M','-bufsize',str(2*rate)+'M',
        '-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709','-color_range','tv','-x264-params','colorprim=bt709:transfer=bt709:colormatrix=bt709',
        '-video_track_timescale','24000','-movflags','+faststart','-y',str(dest)]
def readframe(stdout,w,h,c):
    data=stdout.read(w*h*c)
    if len(data)!=w*h*c:raise EOFError(f'Expected {w*h*c} bytes, received {len(data)}')
    return np.frombuffer(data,np.uint8).reshape(h,w,c)
@contextlib.contextmanager
def stream(studio,w,h,first,count):
    if count<=0:yield None;return
    args=['./render',*map(str,[w,h,first,count])]
    p=subprocess.Popen(args,stdout=subprocess.PIPE,cwd=HERE/studio)
    try:
        yield p.stdout
        if p.stdout.read(1):raise ValueError(f'Extra bytes from {studio}')
        if p.wait(timeout=30):raise ValueError(f'Failed to render {studio}')
    finally:
        p.stdout.close()
        if p.poll() is None:
            p.terminate()
            try:p.wait(timeout=15)
            except subprocess.TimeoutExpired:p.kill();p.wait()
def moving(fn,prev,stage,w,h,start,stop,loose=False):
    track=path(stage)
    with stream(stage,w,h,start,stop-start) as fg,stream(prev,w,h,96+start,min(stop,48)-start) as bg:
        for k in range(start,stop):
            front=readframe(fg,w,h,4)
            back=readframe(bg,w,h,4) if k<48 else None
            if k==0 and np.any(front[:,:,3]):raise ValueError('The first frame of '+stage+' is not clear')
            if k==47 and not np.all(front[:,:,3]==255):raise ValueError('The last view of '+prev+' has not closed')
            pose=track[min(k,47)]
            rgb,stats=over(fn,back,front,pose)
            if k==0:assert np.array_equal(rgb,back[:,:,:3])
            if not loose and stats[1]>0:
                raise ValueError(f'{stage} frame {k}. {int(stats[1])} matte pixels outside the track, by up to {stats[2]:.4f} pixels.')
            yield k,rgb,stats,pose
def luma(rgb):
    # A whole number of input pixels per cell gives equivalent coverage to
    # libswscale's area filter even for a 480-pixel-wide rehearsal.
    grid=next(i for i in range(8,0,-1) if rgb.shape[1]%(16*i)==0)
    image=Image.fromarray(rgb).resize((16*grid,9*grid),Image.Resampling.BOX)
    c=np.asarray(image,dtype='f')
    return c[:,:,0]*.2126+c[:,:,1]*.7152+c[:,:,2]*.0722
def compare(file,refs,w,h):
    streams=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-show_packets','-show_entries','stream=width,height,color_space,avg_frame_rate,duration,nb_frames,time_base:packet=pts_time,flags','-of','json',str(file)]))
    v,=streams['streams']
    assert (v['width'],v['height'],v['color_space'],v['avg_frame_rate'],int(v['nb_frames']))==(w,h,'bt709','24/1',len(refs))
    frames=sorted((float(p['pts_time']),p['flags']) for p in streams['packets'])
    assert len(frames)==len(refs) and all(abs(t-i/24)<.00001 for i,(t,_) in enumerate(frames)) and 'K' in frames[0][1]
    mads=[]
    rows,cols=refs[0].shape
    with subprocess.Popen(FF+['-i',str(file),'-an','-vf',f'scale={cols}:{rows}:flags=area,format=yuv420p,extractplanes=y','-pix_fmt','gray','-threads','1','-f','rawvideo','-'],stdout=subprocess.PIPE) as p:
        for ref in refs:
            decoded=(readframe(p.stdout,cols,rows,1)[:,:,0].astype('f')-16)*(255./219.)
            mads.append(round(float(np.abs(decoded-ref).mean()),4))
        assert p.stdout.read()==b'' and p.wait()==0
    assert max(mads)<3.6,max(mads)
    return mads
def make(stage,prev,a,fn):
    w=a.width;h=w*9//16
    name=f'{prev}--{stage}'+(f'-{a.start}-{a.stop}' if (a.start,a.stop)!=(0,96) else '')
    folder=BUILD/str(w)
    folder.mkdir(exist_ok=True)
    final=folder/(name+'.mp4')
    receipt=final.with_suffix('.json')
    partial=folder/('.'+name+'-'+str(os.getpid())+'.mp4')
    begin=time.monotonic()
    settings=dict(w=w,h=h,first=a.start,end=a.stop,previous=prev,stage=stage,metric='709-luma',
        compositor=sha(HERE/'window.cpp'),crf=a.crf,maxrate=a.rate,preset=a.preset)
    artists={x:source(x) for x in (prev,stage)}
    if not a.force and final.is_file() and receipt.is_file():
        rec=json.loads(receipt.read_text())
        if rec['settings']==settings and rec['artists']==artists and rec['sha256']==sha(final) and (not rec['outside'] or a.inspect):
            note('Up to date',final.name)
            return
    assert shutil.disk_usage(BUILD).free>1.9*2**30,'Insufficient working space'
    log=[];refs=[];outside=0;last=None
    note('Begin',prev,'to',stage,w)
    encoder=subprocess.Popen(encode(partial,w,h,a.crf,a.rate,a.preset),stdin=subprocess.PIPE)
    try:
        for k,rgb,stats,pose in moving(fn,prev,stage,w,h,a.start,a.stop,a.inspect):
            old=float(stats[0])
            if stats[1]:
                outside+=int(stats[1]);note(stage,k,'outside',int(stats[1]),'by',round(stats[2],2))
            ref=luma(rgb);refs.append(ref)
            delta=float(abs(ref-last).mean()) if last is not None else None
            last=ref
            log.append(dict(frame=k,old=round(old,8),outside=int(stats[1]),extent=round(stats[2],6),track=pose.tolist(),
                mad=None if delta is None else round(delta,4),mean=round(float(ref.mean()),4),raw=hashlib.sha256(rgb).hexdigest()))
            encoder.stdin.write(memoryview(rgb))
            if k in (0,24,47,71,95):note(stage,k,'old image',round(100*old,2),'%')
        encoder.stdin.close()
        assert encoder.wait()==0
        mad=compare(partial,refs,w,h)
        stable=artists=={x:source(x) for x in (prev,stage)}
        if not stable and not a.inspect:raise RuntimeError('Artist changed during take')
        record=dict(settings=settings,artists=artists if stable else {},sha256=sha(partial),frames=log,outside=outside,
            encodedError=mad,seconds=round(time.monotonic()-begin,3),bytes=partial.stat().st_size)
        partial.replace(final)
        atomic(receipt,record)
        note('Checked',name,'max error',max(mad),'elapsed',record['seconds'])
    finally:
        if encoder.poll() is None:encoder.terminate();encoder.wait()
        if partial.exists():partial.unlink()
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('studios',nargs='+',help='The first studio supplies the opening picture, each subsequent one reveals its world')
    p.add_argument('-w','--width',type=int,default=480)
    p.add_argument('--start',type=int,default=0)
    p.add_argument('--stop',type=int,default=96)
    p.add_argument('--crf',type=int,default=14)
    p.add_argument('--rate',type=int)
    p.add_argument('--preset',default='medium')
    p.add_argument('--build',action='store_true')
    p.add_argument('--force',action='store_true')
    p.add_argument('--inspect',action='store_true',help='Allow and measure a rough matte')
    a=p.parse_args()
    assert 0<=a.start<a.stop<=96 and a.width%32==0 and 320<=a.width<=7680
    assert len(a.studios)>1
    if not a.rate:a.rate=64 if a.width>=3840 else (24 if a.width>=1920 else 12)
    if a.build:
        for k in dict.fromkeys(a.studios):
            if (HERE/k/'build').is_file():subprocess.run(['./build'],cwd=HERE/k,check=True)
    fn=executable()
    for prev,stage in zip(a.studios,a.studios[1:]):make(stage,prev,a,fn)
