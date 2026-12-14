#!/usr/bin/env python3
"""Assemble the revolving camera move and check the two editions of Air Mail."""
from compose import *
import re
ROUTE=HERE/'route.json'
ROUTE_DATA=json.loads(ROUTE.read_text())
ORDER=[k for k,_,_ in ROUTE_DATA['worlds']]
assert len(set(ORDER))==len(ORDER)==20 and ORDER[0]=='fortran'
N=96*len(ORDER)
SECONDS=N//24
REVIEW=ROOT/'review'
REVIEW.mkdir(exist_ok=True)
LABEL='Air-Mail'
UHD=ROOT/(LABEL+'-4K.mp4')
HD=ROOT/(LABEL+'.mp4')
MASTER=REVIEW/'airmail-master.json'
def read(file):
    return json.loads(file.read_text())
def sections():
    # At t=0 we are in the middle of Fortran's shot. The first 48 frames
    # of that transition appear at the end of the film, completing the loop.
    for i,k in enumerate(ORDER+[ORDER[0]]):
        lo=48 if i==0 else 0
        hi=48 if i==len(ORDER) else 96
        yield dict(previous=ORDER[i-1],stage=k,first=lo,end=hi,frame=i*96-48+lo,count=hi-lo)
def frames(file):
    data=subprocess.check_output(FF+['-i',str(file),'-map','0:v:0','-c:v','copy',
          '-bsf:v','h264_mp4toannexb,filter_units=pass_types=1-5','-f','framehash','-hash','sha256','-'],text=True)
    rows={}
    for line in data.splitlines():
        if line.startswith('#'):continue
        vals=[q.strip() for q in line.split(',')]
        pts=int(vals[2])
        assert pts not in rows and int(vals[4])>0 and re.fullmatch('[a-f0-9]{64}',vals[5])
        rows[pts]=vals[5]
    assert sorted(rows)==list(range(0,len(rows)*1000,1000))
    return [rows[k] for k in sorted(rows)]
def inspect(file,w):
    v,s=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-of','json',str(file)]))['streams']
    assert (v['codec_name'],v['width'],v['height'],v['pix_fmt'],v['avg_frame_rate'])==('h264',w,w*9//16,'yuv420p','24/1')
    assert [v[q] for q in ('color_primaries','color_transfer','color_space','color_range')]==['bt709','bt709','bt709','tv']
    assert (v['time_base'],int(v['nb_frames']),float(v['duration']),float(v['start_time']))==('1/24000',N,SECONDS,0)
    assert (s['codec_name'],s['channels'],int(s['sample_rate']),float(s['start_time']))==('aac',2,48000,0)
    assert abs(float(s['duration'])-SECONDS)<.002
    packets=json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams','v','-show_entries','packet=pts,dts,duration,flags','-of','json',str(file)]))['packets']
    assert len(packets)==N and sorted(p['pts'] for p in packets)==list(range(0,N*1000,1000))
    assert all(a['dts']+1000==b['dts'] for a,b in zip(packets,packets[1:]))
    keyframes=[p['pts']//1000 for p in packets if 'K' in p['flags']]
    assert keyframes==list(range(0,N,48)),keyframes
    return dict(file=file.name,width=w,height=w*9//16,rate=24,frames=N,keyframes=keyframes,channels=2,sampleRate=48000,
                sha256=sha(file),bytes=file.stat().st_size)
def levels(file):
    out=subprocess.run(['ffmpeg','-nostdin','-threads','1','-i',str(file),'-vn','-af','ebur128=peak=true','-f','null','-'],check=True,capture_output=True,text=True).stderr.split('Summary:')[-1]
    peak=float(re.search(r'Peak:\s*([-+0-9.]+) dBFS',out)[1])
    lufs=float(re.search(r'\bI:\s*([-+0-9.]+) LUFS',out)[1])
    span=float(re.search(r'\bLRA:\s*([-+0-9.]+) LU',out)[1])
    note('Sound',lufs,'LUFS',peak,'dBTP',span,'LU range')
    assert peak<-.6 and -19<=lufs<=-13
    return dict(truePeak=peak,LUFS=lufs,LRA=span)
def pcm(file):
    raw=subprocess.check_output(FF+['-i',str(file),'-vn','-ac','2','-ar','48000','-f','f32le','-'])
    return np.frombuffer(raw,dtype='<f4').reshape(-1,2)
def alignment(file,score):
    original=pcm(score);decoded=pcm(file)
    assert len(original)==SECONDS*48000 and len(original)<=len(decoded)<len(original)+2048
    hits=[]
    for i in range(0,len(original),96000):
        x=original[i:i+96000].astype('d');y=decoded[i:i+96000].astype('d')
        value=(x*y).sum(axis=0)/np.sqrt((x*x).sum(axis=0)*(y*y).sum(axis=0))
        hits.append(np.round(value,6).tolist())
    low=float(np.min(hits))
    assert low>.973,low
    return dict(score=sha(score),sampleFrames=len(original),minCorrelation=low,twoSecondWindows=hits,**levels(file))
def scan(file):
    # All frames, not just the head and tail of each scene. Include the loop seam.
    raw=subprocess.check_output(FF+['-i',str(file),'-an','-vf','scale=128:72:flags=area,format=yuv420p,extractplanes=y',
             '-fps_mode','passthrough','-threads','1','-f','rawvideo','-'])
    pixels=np.frombuffer(raw,dtype=np.uint8).reshape(N,72,128).astype(np.int16)
    motion=np.abs(pixels-np.roll(pixels,1,axis=0)).mean(axis=(1,2))
    assert np.min(motion)>0
    avg=pixels.mean(axis=(1,2))
    assert min(avg)>16.1 and max(avg)<235
    seams=[]
    for s in sections():
        f=s['frame']
        near=motion[(f+np.array([-3,-2,-1,1,2,3]))%N]
        seams.append(dict(**s,error=round(float(motion[f]),4),factor=round(float(motion[f]/np.median(near)),3)))
    worst=max(seams,key=lambda x:x['factor'])
    note('Motion per frame',round(float(min(motion)),3),'to',round(float(max(motion)),3),
         'largest relative step at a join',worst['frame'],worst['factor'])
    return pixels,dict(motion=motion.round(4).tolist(),average=avg.round(4).tolist(),seams=seams)
def install(a):
    w=a.width
    if w==3840:
        assert not a.rough and not a.name
        dest=UHD;proof=MASTER
    else:
        assert re.fullmatch('[A-Za-z0-9_-]+',a.name) if a.name else True
        dest=BUILD/((a.name or ('Air-Mail-'+str(w)))+'.mp4')
        proof=dest.with_suffix('.json')
    if dest.exists() and not a.force:sys.exit('Use --force to replace '+dest.name)
    cache=BUILD/str(w)
    expected=[];raw=[];settings={};files={};cost=0
    listing=cache/f'journey-{os.getpid()}.ffconcat'
    text='ffconcat version 1.0\n'
    for s in sections():
        x,y=s['previous'],s['stage']
        name=x+'--'+y
        file=cache/(name+'.mp4')
        if name not in files:
            stamp=read(file.with_suffix('.json'))
            opts=stamp['settings']
            assert (opts['previous'],opts['stage'],opts['w'],opts['first'],opts['end'])==(x,y,w,0,96)
            assert stamp['sha256']==sha(file)
            if not a.rough:
                assert opts['compositor']==sha(HERE/'window.cpp') and stamp['outside']==0,name
                assert stamp['artists']=={k:source(k) for k in (x,y)},name+' needs a new render'
            shots=frames(file)
            assert len(stamp['frames'])==len(shots)==96
            assert [f['frame'] for f in stamp['frames']]==list(range(96))
            cost+=file.stat().st_size
            files[name]=(shots,[q['raw'] for q in stamp['frames']])
            settings[name]=dict(sha256=stamp['sha256'],receipt=sha(file.with_suffix('.json')),
                outside=stamp['outside'],maxError=max(stamp['encodedError']),seconds=stamp['seconds'])
        i,j=s['first'],s['end']
        assert len(expected)==s['frame']
        expected.extend(files[name][0][i:j]);raw.extend(files[name][1][i:j])
        text+='file '+file.name+'\n'
        if i:text+='inpoint 2.0\n'
        # The second intra frame has DTS 46/24, two frames earlier than PTS.
        # Place the decoding cut strictly between the two groups of pictures.
        if j==48:text+='outpoint 1.895833333\n'
        text+=f"duration {s['count']/24:.9f}\n"
    assert len(expected)==len(set(raw))==N
    assert shutil.disk_usage(ROOT).free>cost+int(1.2*2**30)
    tmp=dest.with_name('.'+dest.stem+f'-{os.getpid()}.mp4')
    listing.write_text(text)
    try:
        note('Joining',N,'frames from',len(files),'live transitions',w)
        subprocess.run(FF+['-f','concat','-safe','1','-i',str(listing),'-i',str(a.score),'-map','0:v:0','-map','1:a:0',
             '-c:v','copy','-video_track_timescale','24000','-c:a','aac','-b:a','320k','-ar','48000','-ac','2',
             '-metadata','title=Air Mail','-metadata','artist=Polyglot',
             '-metadata','comment=The voyage of a letter. Twenty worlds in twenty languages. Music and sound made with Tcl and C.',
             '-movflags','+faststart','-y',str(tmp)],check=True)
        info=inspect(tmp,w)
        assert expected==frames(tmp),'Assembled picture data differ from the exposures'
        _,activity=scan(tmp)
        sound=alignment(tmp,a.score)
        info.update(file=dest.name,route=sha(ROUTE),takes=settings,perFrame=expected,raw=raw,
           audio=sound,rough=a.rough,**activity)
        tmp.replace(dest)
        atomic(proof,info)
        note('Installed',dest.name,round(info['bytes']/1e6,1),'MB',info['sha256'][:12])
    finally:
        listing.unlink(missing_ok=True);tmp.unlink(missing_ok=True)

def stills(file):
    dest=ROOT/'stills'
    out=dest/'air'
    out.mkdir(parents=True,exist_ok=True)
    shots=list(sections())
    wanted={s['frame']+hero-s['first']:k for (k,_,hero),s in zip(ROUTE_DATA['worlds'],shots)}
    assert len(wanted)==20
    wanted[96*2-48+87]='cover'
    choice='select='+'+'.join('eq(n\\,'+str(f)+')' for f in sorted(wanted))
    result={}
    with subprocess.Popen(FF+['-i',str(file),'-an','-vf',choice,'-pix_fmt','rgb24','-fps_mode','passthrough',
                             '-threads','1','-f','rawvideo','-'],stdout=subprocess.PIPE) as proc:
        for frame,k in sorted(wanted.items()):
            pic=Image.fromarray(readframe(proc.stdout,1920,1080,3))
            path=dest/'airmail.jpg' if k=='cover' else out/(k+'.jpg')
            if k!='cover':pic=pic.resize((480,270),Image.Resampling.LANCZOS)
            tmp=path.with_suffix('.part.jpg')
            pic.save(tmp,quality=95,subsampling=0,optimize=True)
            tmp.replace(path)
            result[k]=dict(frame=frame,sha256=sha(path))
        assert proc.stdout.read()==b'' and proc.wait()==0
    return result
def gallery(a):
    proof=read(MASTER)
    assert sha(UHD)==proof['sha256'] and proof['route']==sha(ROUTE) and not proof['rough']
    assert sha(a.score)==proof['audio']['score']
    if a.check:tmp=HD
    else:
        if HD.exists() and not a.force:sys.exit('Use --force to replace '+HD.name)
        tmp=HD.with_name('.Air-Mail-out.mp4')
        if a.resume:
            assert tmp.is_file() and tmp.stat().st_mtime>=UHD.stat().st_mtime
        else:
            note('Encoding',HD.name)
            subprocess.run(FF+['-i',str(UHD),'-map','0:v:0','-map','0:a:0','-vf',
                'scale=1920:1080:flags=lanczos+accurate_rnd,format=yuv420p,setsar=1','-c:v','libx264','-preset','slow',
                '-crf','15','-threads','3','-maxrate','24M','-bufsize','48M','-g','48','-keyint_min','48','-sc_threshold','0',
                '-video_track_timescale','24000','-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709','-color_range','tv',
                '-x264-params','colorprim=bt709:transfer=bt709:colormatrix=bt709','-c:a','copy','-movflags','+faststart','-y',str(tmp)],check=True)
    note('Checking all frames and both soundtracks')
    h=inspect(tmp,1920)
    m=inspect(UHD,3840)
    assert m['sha256']==proof['sha256'] and proof['perFrame']==frames(UHD)
    large,_=scan(UHD)
    small,activity=scan(tmp)
    error=np.abs(large-small).mean(axis=(1,2))
    assert error.max()<3.5,error.max()
    assert np.array_equal(pcm(tmp),pcm(UHD))
    sound=alignment(tmp,a.score)
    assert sound==proof['audio']
    pictures=stills(tmp)
    data=dict(master=m['sha256'],masterBytes=m['bytes'],gallery=h['sha256'],galleryBytes=h['bytes'],
              captures=pictures,route=sha(ROUTE),audio=dict(**sound,pcmEqual=True),frames=N,
              widths=[h['width'],m['width']],maxError=round(float(error.max()),4),
              meanError=round(float(error.mean()),4),errors=error.round(4).tolist(),**activity)
    if not a.check:tmp.replace(HD)
    atomic(REVIEW/'airmail-check.json',data)
    note('Checked both copies, largest mean luma difference',data['maxError'],'HD',h['sha256'][:12])
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('-w','--width',type=int,default=3840,choices=(480,960,1920,3840))
    p.add_argument('--score',type=Path,default=BUILD/'Air-Mail.wav')
    p.add_argument('--name',default='',help='Name of the draft under build/outward')
    p.add_argument('--rough',action='store_true',help='Allow rough footage for a reduced-size draft only')
    p.add_argument('--force',action='store_true')
    p.add_argument('--hd',action='store_true',help='Prepare and check the HD and still editions after a successful 4K join')
    p.add_argument('--resume',action='store_true',help='Continue checking an encoded HD copy')
    p.add_argument('--check',action='store_true',help='Verify the final pair and refresh stills')
    a=p.parse_args()
    if a.hd or a.check:gallery(a)
    else:install(a)
