#!/usr/bin/env python3
"""Re-expose exact ranges directly from their scene code in Ultra HD, then join."""
from edl import *
from concurrent.futures import ThreadPoolExecutor,as_completed
import argparse,traceback
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('action',choices=('render','join','status','verify'))
p.add_argument('keys',nargs='*',help='Optionally limit rendering to particular films')
p.add_argument('--sheet',type=Path,default=ROOT/'music/cut.json')
p.add_argument('--device',choices=('cpu','gpu','all'),default='cpu')
p.add_argument('--jobs',type=int,default=1)
p.add_argument('--build',action='store_true')
p.add_argument('--force',action='store_true')
p.add_argument('--replace-take',help='Join one newly rendered take into an existing verified master. Requires --force.')
p.add_argument('--score',type=Path)
p.add_argument('--gain',type=float)
p.add_argument('--output',type=Path)
p.add_argument('--width',type=int,choices=(640,960,1920,3840),default=3840)
p.add_argument('--crf',type=int,default=15)
args=p.parse_args()
cuts=edit(args.sheet)
work=profile(args.sheet)
concert=work['id']=='relay'
total=work['seconds']*24
if concert and (args.action=='render' or args.width!=3840):
    sys.exit('Relay uses full 4K films. Make these with tools/ultra.py, then run master.py join --sheet relay/cut.json.')
if not args.score:args.score=work['score']
if args.gain is None:args.gain=work['defaultGain']
W=args.width; H=W*9//16
cache=ROOT/'build'/('takes'+str(W))
cache.mkdir(exist_ok=True,parents=True)
master=ROOT/'review'/('takes'+str(W))
master.mkdir(exist_ok=True,parents=True)
if not args.output:args.output=ROOT/(work['file']+'-4K.mp4') if W==3840 else ROOT/'build'/(work['id']+f'-test-{W}.mp4')
if args.replace_take and (args.action!='join' or not args.force or W!=3840):
    p.error('--replace-take requires join --force at native resolution')
if W!=3840 and args.output.name in ('Showreel-4K.mp4','Cloudburst-4K.mp4','Relay-4K.mp4'):raise ValueError('The 4K masters require 3840 pixels')
g=__import__('threading').Lock()
peak=64 if W==3840 else 20
def render_cmd(c):
    w=W
    if 'crop' in c:w=round(c['crop'][0]*W/(3840*32))*32
    return ['./render',*map(str,(identify(c['key'])[1],w,w*9//16,c['start'],c['count'],144))]
encoder=FF+['-f','rawvideo','-s',f'{W}x{H}','-pix_fmt','rgb24','-framerate','24','-i','pipe:0','-an','-vf','scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p,setsar=1',
    '-c:v','libx264','-preset','medium','-threads','3','-crf',str(args.crf),'-maxrate',f'{peak}M','-bufsize',f'{2*peak}M','-g','48','-bf','3','-video_track_timescale','24000']+COLOR+['-movflags','+faststart','-y']
def settings(c):
    if 'crop' not in c:return encoder
    ow,x,y=c['crop']
    w=int(render_cmd(c)[2]);h=w*9//16
    x=round(x*w/ow);y=round(y*w/ow)
    assert 0<=x<=w-W and 0<=y<=h-H
    opts=encoder.copy()
    opts[opts.index('-s')+1]=f'{w}x{h}'
    # Crop the original RGB pixels before colour conversion, with no scaling.
    i=opts.index('-vf')+1
    opts[i]=f'crop={W}:{H}:{x}:{y},'+opts[i]
    return opts
def signature(key):
    lang,n=identify(key)
    sources=sourcehashes(lang)
    # These studios form a translation unit for each independent movie.
    # An edit to a different film should not invalidate this one.
    if lang in ('c','arm64','cpp'):
        sources={name:h for name,h in sources.items() if not re.match(r'^[01]\d[-_]',name) or name.startswith(f'{n:02d}')}
    return hashlib.sha256(json.dumps(sources,sort_keys=True).encode()).hexdigest()
def basename(c):
    return f"{c['key']}-{c['start']:03d}-{c['count']:03d}"+('-crop-'+'-'.join(map(str,c['crop'])) if 'crop' in c else '')
def path(c):return ROOT/'ultra'/(c['key']+'.mp4') if concert else cache/(basename(c)+'.mp4')
def receipt(c):return ROOT/'review/ultra'/(c['key']+'.json') if concert else master/(basename(c)+'.json')
def clean(c):
    m=receipt(c); f=path(c)
    if not m.is_file() or not f.is_file():return False
    record=json.loads(m.read_text())
    if concert:
        return (record['key']==c['key'] and record['command']==render_cmd(c) and
                record['width']==3840 and record['height']==2160 and record['rate']==24 and
                record['frames']==144 and record['audio']==False and record['sha256']==digest(f))
    return (record['command']==render_cmd(c) and record['encoder']==settings(c) and
            record['sourceHash']==signature(c['key']) and record['sha256']==digest(f))
def valid(f,n):
    m=probe(f);v=m['streams'][0]
    assert (v['width'],v['height'],v['pix_fmt'],v['color_space'],v['avg_frame_rate'],int(v['nb_frames']))==(W,H,'yuv420p','bt709','24/1',n),v
    assert [v[q] for q in ('color_primaries','color_transfer','color_space','color_range')]==['bt709','bt709','bt709','tv']
    assert abs(float(v['duration'])-n/24)<.001
    if n==total:
        sound=m['streams'][1]
        assert sound['codec_name']=='aac' and sound['channels']==2 and int(sound['sample_rate'])==48000
        assert abs(float(sound['duration'])-work['seconds'])<.002 and float(sound['start_time'])==0
    else: assert len(m['streams'])==1
    # Separately verify each display timestamp across the entire edit, including B-frames.
    packet=json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_packets','-show_entries','packet=pts,dts,duration','-of','json',str(f)]))['packets']
    assert len(packet)==n
    assert sorted(int(x['pts']) for x in packet)==[i*1000 for i in range(n)],f
    assert all(int(packet[i]['dts'])-int(packet[i-1]['dts'])==1000 for i in range(1,n)),f
    return m
def expose(c):
    if clean(c) and not args.force:return
    lang,_=identify(c['key'])
    file=path(c); tmp=file.with_name(f'.{file.stem}.{os.getpid()}.mp4')
    if shutil.disk_usage(ROOT).free<2.6*2**30:raise OSError('Less than 2.6 GiB available')
    command=render_cmd(c)
    source=signature(c['key'])
    start=time.monotonic()
    env=dict(os.environ)
    if lang in {'java','kotlin'}:env['_JAVA_OPTIONS']='-Xmx1400m'
    log('Start',basename(c))
    render=codec=None
    try:
        render=subprocess.Popen(command,cwd=studio(lang),env=env,stdout=subprocess.PIPE)
        codec=subprocess.Popen(settings(c)+[str(tmp)],stdin=render.stdout)
        render.stdout.close()
        assert render.wait(timeout=7200)==0,render.returncode
        assert codec.wait(timeout=360)==0,codec.returncode
        valid(tmp,c['count'])
    finally:
        for proc in [render,codec]:
            if proc and proc.poll() is None:proc.terminate();proc.wait()
    elapsed=round(time.monotonic()-start,2)
    assert source==signature(c['key']),basename(c)+' changed during rendering'
    tmp.replace(file)
    atomic(receipt(c),dict(key=c['key'],width=W,height=H,rate=24,frames=c['count'],first=c['start'],
        sha256=digest(file),bytes=file.stat().st_size,elapsed=elapsed,command=command,
        encoder=settings(c),sourceHash=source))
    log('Finished',basename(c),elapsed,'seconds',round(file.stat().st_size/1e6,2),'MB')
def slices(file):
    # MP4 edits may repeat parameter sets at cuts. Compare the encoded picture
    # slices themselves, preserving display order even across different time bases.
    hashes=subprocess.check_output(FF+['-i',str(file),'-map','0:v:0','-c:v','copy',
        '-bsf:v','h264_mp4toannexb,filter_units=pass_types=1-5','-f','framehash','-hash','sha256','-'])
    packets={}
    for line in hashes.decode().splitlines():
        if line.startswith('#'):continue
        values=[q.strip() for q in line.split(',')]
        pts=int(values[2])
        assert pts not in packets and int(values[4])>0 and re.fullmatch('[a-f0-9]{64}',values[5])
        packets[pts]=values[5]
    return [packets[i] for i in sorted(packets)]
def verify_copy(file):
    expected=[]
    for c in cuts:
        x=slices(path(c))
        assert len(x)==c['count'] and len(expected)==c['frame'],c
        expected.extend(x)
    assert len(expected)==total and expected==slices(file),'Picture data changed during assembly'
    log('All',total,'pictures have the same encoded slices as their source takes')
    return dict(frames=total,sha256=digest(file),perFrame=expected,edit=digest(args.sheet))
def replace_take():
    """Replace just one internal closed GOP range, preserving every other picture and sound packet."""
    dest=args.output.resolve()
    assert dest==ROOT/(work['file']+'-4K.mp4')
    saved=master/(work['note']+'.json')
    ledger=master/(work['note']+'-slices.json')
    prior=json.loads(saved.read_text())
    proof=json.loads(ledger.read_text())
    c,=[cut for cut in cuts if cut['key']==args.replace_take]
    start=c['frame'];end=start+c['count']
    assert 0<start<end<total and clean(c)
    assert prior['edit']==proof['edit']==digest(args.sheet)
    assert prior['sha256']==proof['sha256']==digest(dest)
    assert prior['gain']==args.gain and prior['audioSource']==digest(args.score)
    assert len(prior['takes'])==len(cuts)
    for shot,old in zip(cuts,prior['takes']):
        assert old==dict(**shot,sha256=old['sha256'])
    expected=proof['perFrame']
    assert len(expected)==total and expected==slices(dest)
    new=slices(path(c))
    assert len(new)==c['count']
    if new==expected[start:end]:sys.exit('Selected pictures already match the current take.')
    expected[start:end]=new
    assert shutil.disk_usage(ROOT).free>dest.stat().st_size+int(1.25*2**30)
    def audio(file):
        return subprocess.check_output(FF+['-i',str(file),'-map','0:a','-c','copy','-f','hash','-hash','sha256','-'])
    # The concat demuxer compares outpoints against decoding time. Use the
    # midpoint between the last accepted DTS and the new keyframe's DTS.
    packets=json.loads(subprocess.check_output(['ffprobe','-v','error','-select_streams','v',
        '-show_entries','packet=pts,dts,flags','-of','json',str(dest)]))['packets']
    for pos in (start,end):
        assert 'K' in packets[pos]['flags'] and packets[pos]['pts']==pos*1000
    stop=(packets[start-1]['dts']+packets[start]['dts'])/48000
    listing=ROOT/f'.replace-{os.getpid()}.ffconcat'
    tmp=dest.with_name('.'+dest.stem+f'-{os.getpid()}.mp4')
    atomic(listing,'ffconcat version 1.0\n'+
        f'file {dest.name}\noutpoint {stop:.9f}\nduration {start/24:.9f}\n'+
        f"file {path(c).relative_to(ROOT)}\nduration {c['count']/24:.9f}\n"+
        f'file {dest.name}\ninpoint {end/24:.9f}\nduration {(total-end)/24:.9f}\n')
    try:
        log('Joining',c['key'],start,end)
        subprocess.run(FF+['-copyts','-f','concat','-safe','1','-i',str(listing),'-i',str(dest),
            '-map','0:v','-map','1:a','-map_metadata','1','-c','copy','-video_track_timescale','24000',
            '-movflags','+faststart','-y',str(tmp)],check=True)
        streams=valid(tmp,total)['streams']
        assert slices(tmp)==expected and audio(tmp)==audio(dest)
        subprocess.run(FF+['-i',str(tmp),'-f','null','-'],check=True)
        old=prior['sha256']
        backup=master/'history'/old[:16]
        backup.mkdir(exist_ok=True,parents=True)
        for receipt in (saved,ledger):shutil.copy2(receipt,backup/receipt.name)
        prior['takes'][c['index']]['sha256']=digest(path(c))
        prior.update(sha256=digest(tmp),bytes=tmp.stat().st_size,streams=streams,
            replacement=dict(original=old,key=c['key'],first=start,end=end,identicalPictures=total-c['count'],identicalSound=True))
        proof['sha256']=prior['sha256']
        tmp.replace(dest)
        atomic(ledger,proof);atomic(saved,prior)
        log('Checked all',total,'pictures and the complete audio track',prior['sha256'][:12])
    finally:
        listing.unlink(missing_ok=True)
        tmp.unlink(missing_ok=True)
def joinFilm():
    for c in cuts:assert clean(c),basename(c)+' needs rendering'
    assert args.score.is_file()
    dest=args.output.resolve()
    if dest.exists() and not args.force:sys.exit('Use --force to replace '+str(dest))
    tmp=dest.with_name('.'+dest.stem+f'-{os.getpid()}.mp4')
    listing=ROOT/f'.relay-{os.getpid()}.ffconcat' if concert else cache/(work['id']+'.ffconcat')
    assert all(path(c).name.replace('-','').replace('.','').isalnum() for c in cuts)
    atomic(listing,'ffconcat version 1.0\n'+''.join(f"file {path(c).relative_to(listing.parent)}\nduration {c['count']/24:.9f}\n" for c in cuts))
    try:
        subprocess.run(FF+['-f','concat','-safe','1','-i',str(listing),'-i',str(args.score),'-c:v','copy','-video_track_timescale','24000']+audio_opts(args.gain,args.sheet)+[str(tmp)],check=True)
    finally:
        if concert:listing.unlink(missing_ok=True)
    streams=valid(tmp,total)['streams']
    proof=verify_copy(tmp)
    # Require complete decode of picture and sound before a master is exposed.
    subprocess.run(FF+['-i',str(tmp),'-f','null','-'],check=True)
    tmp.replace(dest)
    atomic(master/(work['note']+'-slices.json'),proof)
    atomic(master/(work['note']+'.json'),dict(file=dest.name,bytes=dest.stat().st_size,sha256=digest(dest),
        streams=streams,audioSource=digest(args.score),gain=args.gain,edit=digest(args.sheet),
        takes=[{**c,'sha256':digest(path(c))} for c in cuts]))
    log(dest.name,round(dest.stat().st_size/1e6,2),'MB',len(cuts),'cuts',W,H)
def worker(c):
    if identify(c['key'])[0] in GPU:
        with g:expose(c)
    else:expose(c)
if args.action=='verify':
    dest=args.output.resolve()
    saved=json.loads((master/(work['note']+'.json')).read_text())
    assert digest(dest)==saved['sha256'] and saved['edit']==digest(args.sheet)
    for t,c in zip(saved['takes'],cuts):assert clean(c) and t=={**c,'sha256':digest(path(c))}
    valid(dest,total)
    atomic(master/(work['note']+'-slices.json'),verify_copy(dest))
elif args.action=='join' and args.replace_take:replace_take()
elif args.action=='join': joinFilm()
else:
    jobs={}
    for c in cuts:
        l,_=identify(c['key'])
        if args.device!='all' and (l in GPU)!=(args.device=='gpu'):continue
        if args.keys and c['key'] not in args.keys:continue
        jobs[basename(c)]=c
    if args.action=='status':
        pending=[c for c in jobs.values() if not clean(c)]
        log('Current',len(jobs)-len(pending),'of',len(jobs),'remaining',sum(c['count'] for c in pending),'frames')
        print(' '.join(basename(c) for c in pending))
    else:
        assert 1<=args.jobs<=6
        if args.build:
            for l in sorted(set(identify(c['key'])[0] for c in jobs.values())):
                if (studio(l)/'build').is_file():subprocess.run(['./build'],cwd=studio(l),check=True)
        errors=[]
        with ThreadPoolExecutor(max_workers=args.jobs) as pool:
            todo={pool.submit(worker,c):k for k,c in jobs.items()}
            for fut in as_completed(todo):
                try:fut.result()
                except Exception:traceback.print_exc();errors.append(todo[fut])
        if errors:sys.exit('Failed '+', '.join(errors))
        log(len(jobs),'takes ready')
