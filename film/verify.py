"""Check production inputs and optionally compare decoded 4K samples and PCM to the edit."""
import argparse,csv,hashlib,json,os,subprocess
from pathlib import Path
base=Path(__file__).resolve().parent
os.chdir(base)

def stream_hash(proc):
    digest=hashlib.sha256()
    while data:=proc.stdout.read(1024*1024):
        digest.update(data)
    if proc.wait():
        raise SystemExit('Renderer failed')
    return digest.hexdigest()

def confirm(name,expected):
    p=Path(name)
    if not p.is_file():
        raise SystemExit('Missing '+str(p))
    with p.open('rb') as f:
        digest=hashlib.file_digest(f,'sha256').hexdigest()
    if digest!=expected:
        raise SystemExit('Unexpected content in '+str(p))

def check(cmd,expected):
    actual=stream_hash(subprocess.Popen(cmd,stdout=subprocess.PIPE))
    if actual!=expected:
        raise SystemExit('Different output from '+' '.join(cmd)+'\n'+actual)

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--samples',action='store_true',help='Run both compiled C++ programs, checking raw 4K samples and both soundtracks')
parser.add_argument('--frontier-only',action='store_true',help='Require only the nine pelican masters used in the short')
options=parser.parse_args()
front={r['studio']+'-06' for r in csv.DictReader(Path('../data/frontier.csv').open())}
masters=list(csv.DictReader(Path('../data/masters.csv').open()))
for r in masters:
    if options.frontier_only and r['film'] not in front:continue
    confirm('../masters/study/'+r['film']+'.mp4',r['sha256'])
if not options.frontier_only:
    media=json.loads(Path('inputs.json').read_text())
    for f,r in media.items():confirm(f,r['sha256'])
print('Source hashes match the production files.')
if options.samples:
    ref=json.loads(Path('evidence/rebuild.json').read_text())
    for key,path in [('pareto','build/front/flip'),('explainer','build/film')]:
        if options.frontier_only and key=='explainer':continue
        for n,expected in ref[key].items():
            check([path,'3840',n,'1'],expected)
        sound=['build/front/song','6.35'] if key=='pareto' else ['build/mix','full','1.24']
        check(sound,ref[key+'_pcm'])
        print(key,len(ref[key]),'4K samples and the complete original PCM mix matched.')
