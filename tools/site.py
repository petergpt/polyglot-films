"""Build a static study from the audited CSVs, film sources and screening copies."""
import argparse,csv,json,os,shutil,re,hashlib
from pathlib import Path
from collections import defaultdict
root=Path(__file__).resolve().parents[1]
web=root/'website'
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def parse(t):
 if t=='True':return True
 if t=='False':return False
 if re.fullmatch(r'-?[0-9]+',t):return int(t)
 if re.fullmatch(r'-?[0-9]+\.[0-9]+',t):return float(t)
 return t
def table(name):
 with (root/'data'/(name+'.csv')).open(encoding='utf-8',newline='') as stream:
  return [{k:parse(v) for k,v in row.items()} for row in csv.DictReader(stream)]
def indexed(name,key):return {r[key]:r for r in table(name)}
def put(p,data):
 b=data.encode()
 if not p.exists() or p.read_bytes()!=b:p.write_bytes(b)
def link(source,target,fast=False):
 target.parent.mkdir(parents=True,exist_ok=True)
 if target.is_file() and source.samefile(target):return
 if fast and not target.exists():
  try:os.link(source,target);return
  except OSError:pass
 if target.is_file() and source.stat().st_size==target.stat().st_size and source.stat().st_mtime_ns==target.stat().st_mtime_ns:return
 shutil.copy2(source,target)
def as_js(v):return json.dumps(v,ensure_ascii=False,separators=(',',':')).replace('\u2028','\\u2028').replace('\u2029','\\u2029')
def make(out,media,fast,partial=False):
 out.mkdir(parents=True,exist_ok=True);(out/'source').mkdir(exist_ok=True)
 for name in ('index.html','app.css','app.js','results.js','compare.js','collection.js','mark.svg','labels.js','explainer.vtt','air-mail.vtt','air-mail-cinema.vtt','relay.vtt','glasshouse.vtt','cloudburst.vtt'):
  src=web/name
  if src.is_file() or not partial:link(src,out/name)
 link(root/'docs/cost-vs-quality.png',out/'data/cost-vs-quality.png')
 for path in (root/'data').glob('*.csv'):link(path,out/'data'/path.name)
 studios=indexed('studios','studio')
 credits=indexed('credits','film')
 lines=defaultdict(dict)
 for r in table('source-lines'):
  if r['film']:lines[r['film']][r['file_type']]=r['lines']
 notes=defaultdict(list)
 for b in table('ballots'):notes[b['film']].append(b)
 films=indexed('films','film')
 sceneFiles=read(root/'comparison/films.json')
 sceneDir=root/'comparison'
 def source(key,base,v):
  src=base/v['source']
  assert src.is_file() and src.resolve().is_relative_to(base)
  text=src.read_text(encoding='utf-8')
  put(out/'source'/(key+'.js'),'window.polySource('+as_js(key)+','+as_js(text)+');\n')
  return {k:base.name+'/'+v[k] for k in ('source','folder')}
 for k,f in films.items():
  f.update(credits[k],lines_by_type=lines[k],notes=notes[k],**source(k,sceneDir,sceneFiles[k]))
  assert len(f['notes'])==4
 works=read(root/'gallery/index.json')['films']
 galleryRows=indexed('gallery','number')
 gallery={}
 for k,v in works.items():
  item=galleryRows[v['number']]
  assert item['title']==v['title'] and item['studio']==v['studio']
  item.update(id='g-'+k,film=k,topics=v['topics'],**source('g-'+k,root/'gallery',v))
  gallery['g-'+k]=item
 assert (len(films),len(gallery),len(studios))==(150,300,25)
 scene=indexed('scenes','scene')
 walls=read(web/'wall.json')
 for v in walls:
  s=scene[v['scene']];s.update(v)
  assert len(set(v['artists']))==25 and set(v['artists'])==set(studios)
  assert s['prompt']==(sceneDir/sceneFiles['rust-0'+str(v['scene'])]['prompt']).read_text().strip()
 pedal=read(root/'film/evidence/pedal.json')
 assert len(pedal['originals'])==144 and len({r['shape'] for r in pedal['originals']})==1
 assert hashlib.sha256((root/'film/evidence/foot.svg').read_bytes()).hexdigest()==pedal['assets']['Foot.svg']
 link(root/'film/evidence/foot.svg',out/'foot.svg')
 positions=[{k:r[k] for k in ('px','py','ax','ay','svg')} for r in pedal['originals']]
 w=read(web/'mosaic.json');assert len(w['keys'])==w['rows']*w['cols']==300 and set(w['keys'])==set(works)
 captions={f.stem:f.read_text(encoding='utf-8') for f in web.glob('*.vtt')}
 d={'captions':captions,'positions':positions,'mosaic':w,'scenes':scene,'studios':studios,'films':films,'gallery':gallery,'leave':table('leave-one-out'),'sql':indexed('sql-text','film'),'chapters':read(web/'chapters.json')}
 put(out/'data.js','window.polyData='+as_js(d)+';\n')
 copied=0
 if media:
  assert media.is_dir()
  for p in sorted(media.rglob('*')):
   if p.suffix not in ('.mp4','.jpg','.webp','.vtt') or '.partial.' in p.name:continue
   link(p,out/'media'/p.relative_to(media),fast)
   copied+=1
 if not partial:
  for key,directory in [('study',films),('gallery',works)]:
   for k in directory:
    for ext in ['jpg','mp4']:assert (out/'media'/key/(k+'.'+ext)).is_file(),(k,ext)
  for ext in ['jpg','mp4']:assert (out/'media/wall'/('mosaic.'+ext)).is_file()
  for j in range(1,7):assert (out/'media/wall'/f'{j}.mp4').is_file()
  for c in ['pareto','explainer','air-mail','cloudburst','glasshouse','relay','air-mail-cinema']:
   for ext in ['jpg','mp4']:assert (out/'media/cinema'/(c+'.'+ext)).is_file(),(c,ext)
 print(f'Static site in {out}. {len(films)} comparisons, {len(gallery)} gallery films, {len(table("ballots"))} ratings, {copied} media files.')
if __name__=='__main__':
 a=argparse.ArgumentParser(description=__doc__)
 a.add_argument('--out',type=Path,default=root/'dist')
 a.add_argument('--media',type=Path,default=root/'media')
 a.add_argument('--hardlink',action='store_true',help='Share unchanged local media on the same volume')
 a.add_argument('--partial',action='store_true',help='Preview as media are generated')
 x=a.parse_args();make(x.out.resolve(),x.media.resolve(),x.hardlink,x.partial)
