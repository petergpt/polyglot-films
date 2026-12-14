"""Two independent experiments. Never writes a raw frame sequence."""
from pathlib import Path as P
import argparse,os,json,hashlib,subprocess as sp,tempfile,shutil,sys,re,gzip
ROOT=P(__file__).resolve().parents[1];os.chdir(ROOT)
HOME=ROOT.parent/'comparison/pelican'
def digest(p):
    with open(p,'rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def record(k):
    return json.loads((ROOT/f'evidence/frames/{k}-06.json').read_text())
def output(file,data):
    p=P(file);p.parent.mkdir(exist_ok=True,parents=True)
    p.with_suffix('.part').write_text(json.dumps(data,indent=2)+'\n')
    p.with_suffix('.part').replace(p)
def trial(base,experiment):
    def prepare(k):
        d=base/'Pelican/studios'/k
        rec=record(k)
        assert all(digest(d/s)==sha for s,sha in rec['source'].items())
        sp.run(['./build'],check=True,cwd=d)
        return d
    trans=experiment=='translate'
    (ROOT/'build').mkdir(exist_ok=True)
    (ROOT/'evidence').mkdir(exist_ok=True)
    r=record('cpp')
    common=dict(source="comparison/pelican",frameBytes=3840*2160*3,frames=144,toolchain=sp.check_output(['clang++','--version'],text=True).splitlines()[0],encoder=r['encoder'])
    runs=[];env={**os.environ,'CLANG_MODULE_CACHE_PATH':str(base/'mods')}
    if trans:
        d=prepare('cpp')
        opts=['clang++','-O3','-std=c++17','-ffast-math','-fno-math-errno','-Wall','-S','rider.cpp','-o','rider.s']
        def compile(cmd):sp.run(cmd,check=True,cwd=d,env=env)
        compile(opts)
        s=d/'rider.s'
        rows=s.read_text().splitlines()
        inst=sum(bool(re.match(r'^\s+[a-z][a-z0-9.]*([ \t]|$)',line)) for line in rows)
        compile(['clang++','-c','rider.s','-o','rider.o'])
        compile(['clang++','rider.o','-o','fromlisting'])
        dis=sp.check_output(['otool','-tv','rider.o'],cwd=d,text=True)
        disinst=sum(bool(re.match(r'^[a-f0-9]{16}\s+',line)) for line in dis.splitlines())
        artifact=P('evidence/rider.s.gz')
        artifact.write_bytes(gzip.compress(s.read_bytes(),mtime=0))
        common.update(compiler=opts,assembly=digest(s),assemblyLines=len(rows),listedInstructionLines=inst,disassembledRows=disinst)
        runs=[('cpp',0,144,d)]
        print('assembly',len(rows),inst,disinst,flush=True)
    else:
        for k,start,end in [('cpp',0,48),('java',48,96),('arm64',96,144)]:
            d=prepare(k)
            assert record(k)['encoder']==r['encoder']
            runs.append((k,start,end,d))
    out=base/'film.mp4'
    stream=hashlib.sha256()
    logs=[]
    enc=sp.Popen([*r['encoder'],str(out)],stdin=sp.PIPE)
    for k,a,b,d in runs:
        cmd=['./render','6','3840','2160',str(a),str(b-a),'144']
        procs=[sp.Popen(cmd,cwd=d,stdout=sp.PIPE)]
        if trans: procs.append(sp.Popen(['./fromlisting',*cmd[1:]],cwd=d,stdout=sp.PIPE))
        ref=record(k)['raw']
        for i in range(a,b):
            frames=[p.stdout.read(common['frameBytes']) for p in procs]
            h=hashlib.sha256(frames[-1]).hexdigest()
            assert len(frames[0])==common['frameBytes'] and frames[0]==frames[-1] and ref[i]==h,(k,i,h)
            stream.update(frames[-1]);enc.stdin.write(frames[-1])
            logs.append(dict(source=k,frame=i,sha256=h,identicalToRelease=True))
            if i%24==23:print(experiment,i+1,'of 144',flush=True)
        for p in procs:
            assert not p.stdout.read(1)
            p.stdout.close()
            assert p.wait()==0
    enc.stdin.close()
    assert enc.wait()==0
    common.update(sha256=digest(out),rawSHA256=stream.hexdigest(),bytes=len(logs)*common['frameBytes'],verified=logs)
    if trans:
        orig=ROOT.parent/'masters/study/cpp-06.mp4'
        common['equalRawFrames']=len(logs)
        common['equalMP4']=common['sha256']==digest(orig)==r['sha256']
        print('full MP4 also identical',common['equalMP4'])
        if not common['equalMP4']:out.replace('build/fromlisting.mp4')
    else:
        common['segments']=[dict(language=k,start=a,endExclusive=b) for k,a,b,_ in runs]
        out.replace('evidence/Three programs.mp4')
    output('evidence/'+experiment+'.json',common)
    print(experiment,common['bytes'],common['sha256'])
if __name__=='__main__':
    P('build').mkdir(exist_ok=True)
    for what in sys.argv[1:] or ['translate','switch']:
        assert what in {'translate','switch'}
        with tempfile.TemporaryDirectory(dir=ROOT/'build',prefix='verify-') as tmp:
            for k in (['cpp'] if what=='translate' else ['cpp','java','arm64']):
                dst=P(tmp)/'Pelican/studios'/k
                shutil.copytree(HOME/k,dst,ignore=shutil.ignore_patterns('.work'))
                for cmd in ['build','render']:(dst/cmd).chmod(0o755)
            trial(P(tmp),what)
