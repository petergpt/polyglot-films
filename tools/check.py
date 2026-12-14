"""Verify the source inventories, data arithmetic, documentation links and caption timings."""
import ast,csv,hashlib,json,re,subprocess,sys
from pathlib import Path
from urllib.parse import unquote,urlsplit


root=Path(__file__).resolve().parents[1]
def read(p): return json.loads((root/p).read_text(encoding='utf8'))
def lines(p): return len(p.read_text(encoding='utf8').splitlines())
def table(name,key):
    with (root/'data'/name).open(encoding='utf8',newline='') as f:
        return {r[key]:r for r in csv.DictReader(f)}
def check(value,label):
    if not value: raise SystemExit('Check failed for '+str(label))

def verify_sources():
    comp=read('comparison/films.json')
    films=table('films.csv','film')
    scenes=table('scenes.csv','scene')
    check(len(comp)==150 and comp.keys()==films.keys(),'comparison')
    with (root/'comparison/frame-checks.csv').open(encoding='utf-8',newline='') as handle:
        replay=list(csv.DictReader(handle))
    check(len(replay)==150 and {row['film'] for row in replay}==set(comp),'comparison replay inventory')
    for row in replay:
        check((row['width'],row['height'],row['frame'])==('320','180','72'),'comparison dimensions')
        check(re.fullmatch('[0-9a-f]{64}',row['rgb24_sha256']),'comparison frame digest')
    ast.parse((root/'comparison/replay.py').read_text(encoding='utf-8'))
    for key,item in comp.items():
        folder=root/'comparison'
        check((folder/item['folder']).is_dir(),key)
        for v in [item['source'],*item['files'],*item['countedFiles']]:
            check((folder/v).is_file() and (folder/v).resolve().is_relative_to(folder),v)
        check(item['lines']==int(films[key]['lines'])==sum(lines(folder/p) for p in item['countedFiles']), key+' source')
        check((folder/item['prompt']).read_text(encoding='utf8').strip()==scenes[str(item['scene'])]['prompt'],key+' prompt')
    records=table('files.csv','path')
    check(len(records)==408, 'file inventory')
    for name,r in records.items():
        f=root/name
        check(lines(f)==int(r['lines']) and hashlib.sha256(f.read_bytes()).hexdigest()==r['release_sha256'],name)
    original=read('gallery/index.json')
    base=root/'gallery'
    gallery=table('gallery.csv','number')
    check(len(original['films'])==300 and len(original['worlds'])==20,'gallery')
    for k,t in {**original['films'],**original['worlds']}.items():
        check((base/t['folder']).is_dir() and lines(base/t['source'])==t['lines'],k)
        if k in original['films']:
            check(gallery[str(t['number'])]['title']==t['title'],k)
    replays=list(csv.DictReader((base/'replays.csv').open(encoding='utf8')))
    check({r['film'] for r in replays}==set(original['films']) and sum(int(r['count']) for r in replays)==600,'gallery samples')
    check(sum(r['rerendered']=='True' for r in replays)==9,'replay coverage')
    for f in (root/'film/evidence/frames').glob('*.json'):
        spec=comp[f.stem]
        info=read(f)
        check(len(info['raw'])==144,f)
        for filename,sha in info['source'].items():
            check(hashlib.sha256((root/'comparison'/spec['folder']/filename).read_bytes()).hexdigest()==sha,f.name+' '+filename)
    print('Verified 150 benchmark programs, 300 gallery programs, 20 additional scenes and 600 gallery frame references.')

def verify_docs():
    for directory in (root,root/'data',root/'comparison',root/'gallery',root/'film',root/'website',root/'docs'):
        for page in directory.glob('*.md'):
            for path in re.findall(r'\]\(([^)]+)\)',page.read_text(encoding='utf8')):
                ref=urlsplit(path)
                if not ref.scheme:
                    check((page.parent/unquote(ref.path)).exists(),str(page.relative_to(root))+' '+path)
    for path in (root/'tools').glob('*.py'):ast.parse(path.read_text(encoding='utf8'))
    check(hashlib.sha256((root/'film/src/cpp-opening.wav').read_bytes()).hexdigest()=='104f2627d505dc4b033fadf95682784c21256c2a7e4f249a443937bc2dd8c1cd','C++ narration take')
    for t in ['*.py','src/*.py','frontier/*.py']:
        for path in (root/'film').glob(t):ast.parse(path.read_text(encoding='utf8'))
    chapters=read('website/chapters.json')
    check(len(chapters)==12 and chapters[0]['start']==0 and chapters[-1]['end']*24==8667,'chapters')
    for a,b in zip(chapters,chapters[1:]):check(a['end']==b['start'],'chapter boundary')
    check((root/'website/explainer.vtt').read_bytes()==(root/'film/Twenty-Five Ways.vtt').read_bytes(),'subtitle copy')
    for name,length in [('explainer',361.125),('air-mail',80),('air-mail-cinema',84),('glasshouse',80),('cloudburst',80),('relay',120)]:
        cues=(root/'website'/(name+'.vtt')).read_text(encoding='utf8')
        times=re.findall(r'((?:\d\d:)?\d\d:\d\d\.\d{3}) --> ((?:\d\d:)?\d\d:\d\d\.\d{3})',cues)
        def sec(t):return sum(float(k)*a for a,k in zip([1,60,3600],reversed(t.split(':'))))
        check(times and all(0<=sec(a)<sec(b)<=length+.005 for a,b in times),name)
    print('Verified relative document links, chapters and six caption tracks.')

if __name__=='__main__':
    verify_sources()
    verify_docs()
    subprocess.run([sys.executable,'-B',root/'tools/index.py','--check'],check=True)
    subprocess.run([sys.executable,'-B',root/'tools/boards.py','--check-seating'],check=True)
    subprocess.run([sys.executable,'-B',root/'data/analyze.py'],check=True,stdout=subprocess.DEVNULL)
    subprocess.run([sys.executable,'-B',root/'film/src/facts.py'],check=True)
    print('Data checksums, vote weights, token prices and the on-screen figures passed.')
