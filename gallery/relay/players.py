#!/usr/bin/env python3
"""Perform and measure the twenty instruments without playing audio on the computer."""
from pathlib import Path
import os,sys,json,hashlib,subprocess,time,math,re
os.environ.update(OPENBLAS_NUM_THREADS='1',OMP_NUM_THREADS='1',VECLIB_MAXIMUM_THREADS='1',MKL_NUM_THREADS='1')
sys.dont_write_bytecode=True
import numpy as np

HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
PARTS=json.loads((HERE/'parts.json').read_text())
LANG=[q[0].split('-')[0] for q in PARTS]
assert len(set(LANG))==len(LANG)==20
assert json.loads((HERE/'cut.json').read_text())['takes']==[[q[0],0,144] for q in PARTS]
MODES=['note','music','world']
CACHE=ROOT/'build/players'
DOCS=ROOT/'review/players'
RATE=48000
LIBRARY=8*RATE
def digest(raw):return hashlib.sha256(raw).hexdigest()
def read(path):return json.loads(path.read_text()) if path.exists() else {}
def write(path,raw):
    path.parent.mkdir(exist_ok=True,parents=True)
    tmp=path.with_name(f'.{path.name}-{os.getpid()}')
    tmp.write_bytes(raw if type(raw)==bytes else (json.dumps(raw,indent=2,ensure_ascii=False)+'\n').encode())
    tmp.replace(path)
def paper(lang):
    assert lang in LANG
    directory=HERE/lang
    files=sorted(f for f in directory.iterdir() if not f.name.startswith('.') and f.is_file())
    assert {'README.md','play'}<={f.name for f in files},lang
    assert os.access(directory/'play',os.X_OK)
    for f in files:
        assert not f.is_symlink() and f.stat().st_size<800000
        assert '\0' not in f.read_text()
    return {f.name:digest(f.read_bytes()) for f in files}
def log(*args):print(time.strftime('%H:%M:%S'),*args,flush=True)
def pcm(lang,part):return CACHE/f'{lang}-{part}.pcm'
def levels(raw):
    assert len(raw)==LIBRARY*4,f'{len(raw)} bytes, expected {LIBRARY*4}'
    return np.frombuffer(raw,dtype='<i2').reshape(-1,2).astype(np.float64)/32768.
def measure(raw,part):
    x=levels(raw)
    peak=np.abs(x).max()
    rms=np.sqrt((x*x).mean())
    mono=x.mean(axis=1)
    fold=np.sqrt(np.square(mono).mean())/max(rms,1e-12)
    edge=np.abs(x[[0,-1]]).max()
    dc=np.abs(x.mean(axis=0)).max()
    assert .05<peak<.99995 and .0005<rms<.55,(peak,rms)
    assert edge<.005 and dc<.014 and fold>.45,(edge,dc,fold)
    block=np.mean(x.reshape(-1,RATE//100,2)**2,axis=(1,2))**.5
    active=np.flatnonzero(block>max(block.max()*.008,1e-5))
    report=dict(bytes=len(raw),sha256=digest(raw),peak=round(float(peak),6),rms=round(float(rms),6),
                mono=round(float(fold),4),dc=round(float(dc),7),edge=round(float(edge),7),
                onset=int(active[0])/100,tail=(int(active[-1])+1)/100,
                level90=round(float(np.percentile(block,90)),6))
    if part=='note':
        # Check the requested D4. A struck body can have a higher mode louder than its fundamental.
        onset=round(.02*RATE)
        section=mono[onset:onset+RATE]
        spec=abs(np.fft.rfft(section*np.hanning(len(section))**.32,n=RATE*4))
        band=spec[1092:1264]
        f=(1092+int(band.argmax()))/4.
        report.update(fundamental=f,maxFreq=float(spec.argmax())/4,
            strength=round(float(band.max()/max(spec.max(),.0001)),4))
    return report
def current(lang):
    doc=read(DOCS/(lang+'.json'))
    if not doc or doc['files']!=paper(lang):return False
    return all(pcm(lang,m).is_file() and doc['stems'][m]['sha256']==digest(pcm(lang,m).read_bytes()) for m in MODES)
def perform(lang,part):
    return subprocess.run(['./play',part],cwd=HERE/lang,stdout=subprocess.PIPE,check=True,timeout=600).stdout
def capture(lang,repeat=False,force=False):
    if not force and current(lang) and (not repeat or read(DOCS/(lang+'.json')).get('repeated')):
        log(lang,'up to date')
        return
    folder=HERE/lang
    music=paper(lang)
    results={}
    two={}
    for part in MODES:
        log('Performing',lang,part)
        raw=perform(lang,part)
        stats=measure(raw,part)
        if repeat:
            extra=perform(lang,part)
            if extra!=raw:
                diff=levels(extra)-levels(raw)
                stats['repeatDifference']=float(np.sqrt((diff*diff).mean()))
                assert stats['repeatDifference']<.0001
            two[part]=digest(extra)
        log(lang,part,'peak',stats['peak'],'rms',stats['rms'],'start',stats['onset'],'end',stats['tail'],
            ('D4 '+str(stats['fundamental'])+' Hz') if part=='note' else '')
        write(pcm(lang,part),raw)
        results[part]=stats
    assert music==paper(lang)
    assert len({row['sha256'] for row in results.values()})==3
    write(DOCS/(lang+'.json'),dict(language=lang,film=PARTS[LANG.index(lang)][0],
                                    files=music,stems=results,repeated=repeat,check=two))
if __name__=='__main__':
    import argparse,traceback
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('players',nargs='*',help='Studio names in the score. Default is all twenty.')
    p.add_argument('--repeat',action='store_true',help='Make a second recording and compare the samples.')
    p.add_argument('--force',action='store_true')
    p.add_argument('--status',action='store_true')
    a=p.parse_args()
    names=a.players or LANG
    assert set(names)<=set(LANG)
    failed=[]
    for lang in names:
        try:
            if a.status:
                docdir=HERE/lang
                ready=(docdir/'README.md').is_file() and (docdir/'play').is_file()
                print(lang,('recorded' if current(lang) else 'ready to record') if ready else 'pending')
            else:capture(lang,a.repeat,a.force)
        except Exception:
            traceback.print_exc()
            failed.append(lang)
    if failed:sys.exit('Please check '+', '.join(failed))
