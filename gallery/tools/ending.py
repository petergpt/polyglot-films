"""Give the continuous Air Mail camera move an optional four-second ending for single play."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'outward'))
from join import *
import tempfile, wave
FILM=ROOT/'Air-Mail-Cinema-4K.mp4'
SCORE=BUILD/'Cinema.wav'
SHORE=BUILD/'Shore.mp4'
PROOF=REVIEW/'cinema.json'
def shade(rgb,j):
    # The bird has passed the lens by 120. Keep the counter-wave in light,
    # then close the shutter progressively in the last 18 frames.
    if j<=125:return rgb
    t=(j-125.)/18.
    return np.rint(np.arange(256)*(1.-t*t*(3.-2.*t))).astype(np.uint8)[rgb]
def sea(w,force=False):
    h=w*9//16
    file=SHORE if w==3840 else BUILD/f'Shore-{w}.mp4'
    record=file.with_suffix('.json')
    artist=source('fortran')
    if not force and file.is_file() and record.is_file():
        take=read(record)
        if take['artist']==artist and take['sha256']==sha(file) and take['fade']==18:
            note('Shore already exposed',w)
            return
    note('Continuing the original camera out to sea',w)
    tmp=file.with_name('.'+file.name)
    encoder=subprocess.Popen(encode(tmp,w,h,15,58 if w==3840 else 6,'medium'),stdin=subprocess.PIPE)
    raw=[];refs=[]
    try:
        with stream('fortran',w,h,48,96) as sourceFrames:
            for f in range(48,144):
                rgba=readframe(sourceFrames,w,h,4)
                assert np.all(rgba[:,:,3]==255)
                rgb=np.ascontiguousarray(rgba[:,:,:3])
                raw.append(hashlib.sha256(rgb).hexdigest())
                rgb=shade(rgb,f)
                refs.append(luma(rgb))
                encoder.stdin.write(memoryview(rgb))
                if f in (48,71,95,119,143):note('Fortran',f,'of 143')
        encoder.stdin.close()
        assert encoder.wait()==0
        assert len(set(raw))==96 and source('fortran')==artist
        if w==3840:
            master=read(MASTER)
            assert master['raw'][:48]==raw[:48] and master['raw'][48]==raw[48]
        errors=compare(tmp,refs,w,h)
        shots=frames(tmp)
        assert len(shots)==len(raw) and max(errors)<1.4
        tmp.replace(file)
        atomic(record,dict(file=file.name,sha256=sha(file),raw=raw,encodedError=errors,perFrame=shots,artist=artist,fade=18))
        note('Verified the return to sea',w,max(errors),sha(file)[:12])
    finally:
        if encoder.poll() is None:encoder.terminate();encoder.wait()
        tmp.unlink(missing_ok=True)

CINEMA=ROOT/'cinema'
LENGTH=84
COUNT=LENGTH*24
def music(dest=SCORE):
    # Render with pre-roll. Reprise the lighthouse part once after the
    # pop-up scene. All other parts play only once, including their tails.
    data=subprocess.check_output(['tclsh',str(CINEMA/'coda.tcl')],text=True)
    notes=[];reprise=[]
    for line in data.splitlines():
        a=line.split()
        assert len(a)==10
        i=int(a[0])
        if i<2000:
            b=a.copy()
            b[1]=f'{float(b[1])+80.:.9f}'
            if i==910:b[5]='-23.5'
            reprise.append(' '.join(b))
        # Set the far bubbles behind the melody, then bring the clink forward.
        if i in (22901,22905,22906):
            a[5]=f'{float(a[5])-3.4:.3f}'
        if 20916<=i<=20920 or 22908<=i<=22914:
            a[5]=f'{float(a[5])-(6.6 if float(a[4])>800 else 4.6):.3f}'
            a[8]='0.31'
        # Follow the swinging weight to the left. The pawl catches behind it.
        if i==30902:a[6:8]=['.12','-.54']
        if i in (30903,30904,30905):continue
        notes.append(' '.join(a))
    assert len(reprise)==32 and len(notes)>850
    text='\n'.join(notes+reprise)+'\n'
    with tempfile.TemporaryDirectory(dir=BUILD) as temp:
        exe=Path(temp)/'voice'
        subprocess.run(['cc','-std=c11','-O3','-ffp-contract=off',str(HERE/'conductor/synth.c'),'-lm','-o',str(exe)],check=True)
        out=subprocess.check_output([str(exe),'94','-96','3.8'],input=text.encode())
    # Six seconds of pre-roll until frame 48, then 84 seconds of music.
    assert len(out)==94*288000+44 and out[:4]==b'RIFF'
    body=bytearray(out[44+6*288000:44+90*288000])
    for start,length,rise in [(0,8640,True),(len(body)//6-31000,31000,False)]:
        raw=np.frombuffer(body,dtype='u1',offset=start*6,count=length*6).reshape(length,2,3)
        aligned=np.zeros((length,2,4),dtype='u1')
        aligned[:,:,1:]=raw
        env=np.linspace(0.,1.,length)
        env=env*env*(3.-2.*env)
        if not rise:env=env[::-1]
        shaped=np.rint((aligned.view('<i4').reshape(length,2)>>8)*env[:,None]).astype('<i4')
        raw[:]=shaped.view('u1').reshape(length,2,4)[:,:,:3]
    tmp=dest.with_suffix('.part.wav')
    with wave.open(str(tmp),'wb') as f:
        f.setparams((2,3,48000,0,'NONE','uncompressed'))
        f.writeframes(body)
    v=pcm(tmp)
    assert len(v)==48000*LENGTH and np.max(abs(v[[0,-1]]))==0 and np.max(abs(v))<.95
    levels(tmp)
    tmp.replace(dest)
    dest.with_suffix('.wav.notes').write_text(text)
    note('Built',dest.name,len(notes)+len(reprise),'gestures',sha(dest)[:12])

def alternate(w,force=False):
    """Render the launch sequence with a separately built GLSL camera."""
    name=BUILD/'cinema'/str(w)
    name.mkdir(parents=True,exist_ok=True)
    option=['--crf','15','--rate','58'] if w==3840 else []
    pair=['arm64--glsl','glsl--metal']
    with tempfile.TemporaryDirectory(dir=BUILD,prefix='Other lens ') as temp:
        where=Path(temp)/'outward'
        where.mkdir()
        for f in ['compose.py','window.cpp']:shutil.copy2(HERE/f,where/f)
        targets={}
        for lang in ['arm64','glsl','metal']:
            src=(CINEMA if lang=='glsl' else HERE)/lang
            dest=where/lang
            dest.mkdir()
            entries={}
            for f in sorted(src.iterdir()):
                if f.name.startswith('.') or f.suffix=='.md':continue
                assert f.is_file() and not f.is_symlink()
                shutil.copy2(f,dest/f.name)
                entries[f.name]=sha(f)
            targets[lang]=entries
        for take in pair:
            x,y=take.split('--')
            previous=name/(take+'.json')
            movie=name/(take+'.mp4')
            artists={x:targets[x],y:targets[y]}
            if not force and previous.is_file() and movie.is_file():
                rec=read(previous)
                if rec['artists']==artists and rec['sha256']==sha(movie) and rec['settings']['compositor']==sha(HERE/'window.cpp'):
                    note('Reusing',take);continue
            subprocess.run([sys.executable,'-B',str(where/'compose.py'),x,y,'-w',str(w),'--build',*option],cwd=temp,check=True)
            built=Path(temp)/'build/outward'/str(w)
            doc=read(built/previous.name)
            assert doc['artists']==artists and doc['outside']==0
            (built/movie.name).replace(movie)
            (built/previous.name).replace(previous)
            note('New shot',take,'max luma error',max(doc['encodedError']))
    return [name/(t+'.mp4') for t in pair]


def timing(file,w):
    probe=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-of','json',str(file)]))
    v,s=probe['streams']
    assert (v['codec_name'],v['width'],v['height'],v['pix_fmt'],v['avg_frame_rate'])==('h264',w,w*9//16,'yuv420p','24/1')
    assert [v[q] for q in ('color_primaries','color_transfer','color_space','color_range')]==['bt709','bt709','bt709','tv']
    assert (v['time_base'],int(v['nb_frames']),float(v['duration']),float(v['start_time']))==('1/24000',COUNT,LENGTH,0)
    assert (s['codec_name'],s['channels'],int(s['sample_rate']),float(s['start_time']))==('aac',2,48000,0)
    assert abs(float(s['duration'])-LENGTH)<.002
    packets=json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams','v','-show_entries','packet=pts,dts,flags','-of','json',str(file)]))['packets']
    assert len(packets)==COUNT and sorted(p['pts'] for p in packets)==list(range(0,COUNT*1000,1000))
    assert all(a['dts']+1000==b['dts'] for a,b in zip(packets,packets[1:]))
    keys=[p['pts']//1000 for p in packets if 'K' in p['flags']]
    assert keys==list(range(0,COUNT,48)),keys
    note('Picture clock',len(packets),'frames and',len(keys),'keyframes')
    return dict(width=w,height=w*9//16,rate=24,frames=COUNT,keyframes=keys,channels=2,sampleRate=48000)
def check_music(movie):
    original=pcm(SCORE)
    mix=pcm(movie)
    assert len(original)==LENGTH*48000<=len(mix)<len(original)+2048
    audible=mix[:len(original)]
    x=audible.astype('d').reshape(-1,96000,2)
    y=original.astype('d').reshape(-1,96000,2)
    corr=np.sum(x*y,axis=1)/np.sqrt(np.sum(x*x,axis=1)*np.sum(y*y,axis=1))
    assert corr.min()>.975
    ending=np.sqrt(np.mean(audible[-48000:].reshape(10,-1)**2,axis=1))
    assert ending[-1]<.0002 and max(abs(audible[-1]))<.0001
    note('Stereo correlation',round(float(corr.min()),6),'final 100 ms',round(20*math.log10(ending[-1]),1),'dB')
    return dict(score=sha(SCORE),notes=sha(SCORE.with_suffix('.wav.notes')),frames=len(original),
                minCorrelation=float(corr.min()),correlations=corr.round(6).tolist(),endingRMS=ending.tolist(),**levels(movie))
def continuity(file,cuts):
    data=subprocess.check_output(FF+['-i',str(file),'-an','-vf','scale=128:72:flags=area,format=yuv420p,extractplanes=y',
             '-fps_mode','passthrough','-threads','1','-f','rawvideo','-'])
    v=np.frombuffer(data,dtype='u1').reshape(COUNT,72,128).astype('i2')
    motion=np.abs(np.diff(v,axis=0)).mean(axis=(1,2))
    light=v.mean(axis=(1,2))
    assert len(motion)==COUNT-1 and motion.min()>0 and max(light)<235 and min(light[:-18])>16.1
    assert light[-1]<16.2 and np.max(np.diff(light[-18:]))<.3
    shifts={}
    for f in cuts:
        adjacent=motion[f-1+np.array([-3,-2,-1,1,2,3])]
        step=motion[f-1]/np.median(adjacent)
        shifts[str(f)]=round(float(step),4)
    note('Relative steps at changes',shifts)
    assert max(shifts.values())<2.2
    return dict(shifts=shifts,motion=motion.round(4).tolist(),brightness=light.round(4).tolist())
def assemble(w,original,shore,alternate_files,dest):
    assert w in (480,3840) and len(alternate_files) in (0,2)
    if w==3840:
        assert dest==FILM and original==UHD
        main=read(MASTER)
        assert main['sha256']==sha(original) and not main['rough']
    original_frames=frames(original)
    assert len(original_frames)==N
    if w==3840:assert original_frames==main['perFrame']
    inputs=[original,*alternate_files,shore]
    expected=original_frames.copy()
    clips={}
    for f in inputs[1:]:
        r=read(f.with_suffix('.json'))
        shots=frames(f)
        assert sha(f)==r['sha256'] and len(shots)==96 and max(r['encodedError'])<3.6
        if f==shore:assert shots==r['perFrame']
        else:assert r['outside']==0
        clips[f.name]=dict(file=str(f.relative_to(ROOT)),sha256=r['sha256'],perFrame=shots,receipt=sha(f.with_suffix('.json')))
    lines=['ffconcat version 1.0']
    def part(f,start=0,end=4):
        rel=os.path.relpath(f,ROOT)
        assert re.fullmatch(r'[a-zA-Z0-9._/-]+',rel) and '..' not in rel
        lines.append('file '+rel)
        if start:lines.append(f'inpoint {start}.0')
        # The I frame is decoded two frames before its presentation time.
        if f==original and end<80:lines.append(f'outpoint {end-2.5/24.:.9f}')
        lines.append(f'duration {end-start}.0')
    if alternate_files:
        cut,back=58,66
        part(original,0,cut)
        for i,f in enumerate(alternate_files):
            part(f)
            pos=cut*24+i*96
            expected[pos:pos+96]=clips[f.name]['perFrame']
        part(original,back,80)
    else:part(original,0,80)
    expected+=clips[shore.name]['perFrame']
    part(shore)
    assert len(expected)==COUNT
    listing=ROOT/('.air-join-'+str(os.getpid())+'.ffconcat')
    tmp=dest.with_name('.cinema-'+str(os.getpid())+'.mp4')
    assert shutil.disk_usage(dest.parent).free>original.stat().st_size+1000*2**20
    try:
        listing.write_text('\n'.join(lines)+'\n')
        note('Assembling',dest.name,COUNT,'frames')
        # The original MP4 carries an AAC priming packet before PTS zero.
        # Keep the true video clock while replacing the soundtrack.
        subprocess.run(FF+['-copyts','-f','concat','-safe','0','-i',str(listing),'-i',str(SCORE),
           '-map','0:v:0','-map','1:a:0','-c:v','copy','-video_track_timescale','24000','-c:a','aac','-b:a','320k','-ar','48000','-ac','2',
           '-metadata','title=Air Mail','-metadata','artist=Polyglot','-metadata','comment=Single performance. Twenty worlds in twenty languages.',
           '-movflags','+faststart','-y',str(tmp)],check=True,cwd=ROOT)
        info=timing(tmp,w)
        assert frames(tmp)==expected
        audio=check_music(tmp)
        scan=continuity(tmp,[58*24,62*24,66*24,78*24,80*24])
        info.update(file=dest.name,bytes=tmp.stat().st_size,sha256=sha(tmp),audio=audio,perFrame=expected,
                    original=sha(original),takes=clips,**scan)
        tmp.replace(dest)
        atomic(PROOF if w==3840 else dest.with_suffix('.json'),info)
        note('Installed',dest.name,info['sha256'][:12],round(info['bytes']/1e6,1),'MB')
    finally:
        tmp.unlink(missing_ok=True);listing.unlink(missing_ok=True)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('-w','--width',type=int,default=3840,choices=(480,3840))
    p.add_argument('--force',action='store_true',help='Replace the single-play movie')
    p.add_argument('--fresh',action='store_true',help='Re-render the alternate lens and the last four seconds')
    a=p.parse_args()
    w=a.width
    original=UHD if w==3840 else BUILD/'Air-Mail-480.mp4'
    shore=SHORE if w==3840 else BUILD/'Shore-480.mp4'
    dest=FILM if w==3840 else BUILD/'Air-Mail-Cinema-480.mp4'
    if dest.is_file() and not a.force:p.error('Use --force to replace '+dest.name)
    if not original.is_file():p.error(f'First run python3 -B outward/render.py -w {w}')
    if w==3840 and not MASTER.is_file():p.error('The 4K build needs the record produced by outward/render.py')
    subprocess.run(['./build'],cwd=HERE/'fortran',check=True)
    sea(w,a.fresh)
    music()
    replacement=alternate(w,a.fresh)
    assemble(w,original,shore,replacement,dest)

if __name__=='__main__':main()
