"""Build a static study from the audited CSVs, film sources and screening copies."""
import subprocess,tempfile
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
def token_usage(name, films, studios=None):
 """Request counts include cache input and put reasoning within output."""
 columns=('ordinary','read','write','output','reasoning')
 targets=list(films.values())+list((studios or {}).values())
 for item in targets:item['usage']=dict.fromkeys(columns,0)
 for record in table(name):
  assert sum(record[k] for k in columns[:4])==record['total']
  assert 0<=record['reasoning']<=record['output']
  assert record['total']-record['output']<=272000, 'Update the explorer for extended pricing'
  cost=sum(record[k]*rate for k,rate in zip(columns,(8,.4,10,40)))/1000000
  assert abs(cost-record['estimated_usd'])<1e-8
  # Group requests with no film id belong only in the six-film totals.
  recipients=[studios[record['studio']]] if studios else []
  if record['film']:
   film=films[record['film']]
   assert film['studio']==record['studio']
   recipients.append(film)
  assert recipients
  for target in recipients:
   for k in columns:target['usage'][k]+=record[k]
 for item in targets:
  assert sum(item['usage'][k] for k in columns[:4])==item['tokens']
def put(p,data):
 b=data.encode()
 if not p.exists() or p.read_bytes()!=b:p.write_bytes(b)
def link(source,target,fast=False):
 target.parent.mkdir(parents=True,exist_ok=True)
 if target.is_file() and source.samefile(target):return
 if target.is_file() and source.stat().st_size==target.stat().st_size and source.stat().st_mtime_ns==target.stat().st_mtime_ns:return
 # Avoid writing through an existing hard link to a previous media input.
 with tempfile.TemporaryDirectory(dir=target.parent) as stage:
  item=Path(stage)/target.name
  if fast:
   try:os.link(source,item)
   except OSError:shutil.copy2(source,item)
  else:shutil.copy2(source,item)
  item.replace(target)
def as_js(v):return json.dumps(v,ensure_ascii=False,separators=(',',':')).replace('\u2028','\\u2028').replace('\u2029','\\u2029')
def streaming(movie,folder):
 """Package the same H.264 and AAC samples for static hosts with small file limits."""
 if not movie.is_file():raise FileNotFoundError(movie)
 folder.mkdir(parents=True,exist_ok=True)
 if (folder.parent/'explainer.mp4').exists():raise ValueError('Choose a fresh output directory for a streaming build')
 with tempfile.TemporaryDirectory(dir=folder.parent) as temp:
  tmp=Path(temp)
  subprocess.run(['ffmpeg','-nostdin','-v','error','-i',movie,'-map','0:v:0','-map','0:a:0','-map_metadata','-1','-c','copy','-f','hls','-hls_time','6','-hls_playlist_type','vod','-hls_segment_type','fmp4','-hls_flags','independent_segments','-hls_segment_filename','part%03d.m4s','index.m3u8'],cwd=tmp,check=True)
  listing=(tmp/'index.m3u8').read_text()
  clock=0; parts=[]
  for seconds,name in re.findall(r'#EXTINF:([0-9.]+),\s*(part\d+\.m4s)',listing):
   assert (tmp/name).stat().st_size>100
   parts.append([round(clock,6),name]);clock+=float(seconds)
  assert len(parts)>0 and abs(clock-read(web/"chapters.json")[-1]["end"])<.01
  init=(tmp/'init.mp4').read_bytes()
  pos=init.index(b'avcC')
  code='avc1.'+init[pos+5:pos+8].hex()+', mp4a.40.2'
  start=subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_entries','stream=start_time','-of','csv=p=0','index.m3u8'],cwd=tmp,text=True)
  offset=float(start.strip().splitlines()[0].strip(','))
  for f in tmp.iterdir():f.replace(folder/f.name)
  for f in folder.glob('part*.m4s'):
   if f.name not in {name for _,name in parts}:f.unlink()
 return {'parts':parts,'duration':round(clock,3),'mime':'video/mp4; codecs="'+code+'"','offset':offset}

def make(out,media,fast,partial=False,stream=False):
 out.mkdir(parents=True,exist_ok=True);(out/'source').mkdir(exist_ok=True)
 for name in ('index.html','app.css','gallery.css','source.css','app.js','source.js','tokens.js','stream.js','results.js','compare.js','collection.js','gallery.js','motion.js','mark.svg','labels.js','explainer.vtt','air-mail.vtt','air-mail-cinema.vtt','relay.vtt','glasshouse.vtt','cloudburst.vtt'):
  src=web/name
  if src.is_file() or not partial:link(src,out/name)
 link(root/'LICENSE',out/'LICENSE')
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
 # Pack each scene once and each shared studio library once. File URLs can
 # load local scripts even when fetch() is unavailable. The source stays text.
 bundles=defaultdict(dict)
 def add_file(name,path):
  path=Path(path);file=root/path
  assert file.is_file() and file.resolve().is_relative_to(root/path.parts[0])
  content=file.read_text(encoding='utf-8')
  bundles[name][path.as_posix()]=content
  return len(content.splitlines())
 for row in table('files'):
  name='studio-'+row['studio'] if row['film']=='shared' else row['film']
  count=add_file(name,row['path'])
  assert count==row['lines'],row['path']
 def source(key,base,v):
  paths={k:base.name+'/'+v[k] for k in ('source','folder')}
  assert paths['source'] in bundles[key]
  common='studio-'+key.rsplit('-',1)[0]
  if common in bundles and (base.name=='gallery' or v['folder'].startswith('five/')):
   paths['library']=common
  return paths
 for k,f in films.items():
  f.update(credits[k],lines_by_type=lines[k],notes=notes[k],**source(k,sceneDir,sceneFiles[k]))
  assert len(f['notes'])==4
 catalogue=read(root/'gallery/index.json')
 works=catalogue['films']
 primary={v['source']:'g-'+k for k,v in works.items()}
 extensions={Path(name).suffix for name in primary}|{'.c','.h','.hpp','.inc','.inl','.m'}
 for k,studio in catalogue['studios'].items():
  folder=root/'gallery'/studio['folder']
  paths=sorted(p for p in folder.rglob('*') if p.is_file() and
               not any(s.startswith('.') for s in p.relative_to(folder).parts) and
               (p.name in ('build','render') or p.suffix in extensions))
  count=0
  for path in paths:
   name=primary.get(path.relative_to(root/'gallery').as_posix(),'studio-g-'+k)
   count+=add_file(name,path.relative_to(root))
  assert len(paths)==studio['files'] and count==studio['lines'],studio['language']
 galleryRows=indexed('gallery','number')
 gallery={}
 for k,v in works.items():
  item=galleryRows[v['number']]
  assert item['title']==v['title'] and item['studio']==v['studio']
  item.update(id='g-'+k,film=k,topics=v['topics'],**source('g-'+k,root/'gallery',v))
  gallery['g-'+k]=item
 assert (len(films),len(gallery),len(studios))==(150,300,25)
 assert len(bundles)==490 and sum(map(len,bundles.values()))==833
 assert set(films)|set(gallery)|{v['library'] for v in [*films.values(),*gallery.values()] if 'library' in v}==set(bundles)
 for name,files in bundles.items():
  put(out/'source'/(name+'.js'),'window.polySource('+as_js(name)+','+as_js(files)+');\n')
 token_usage('requests',films,studios)
 token_usage('gallery-requests',{v['film']:v for v in gallery.values()})
 languages=defaultdict(list)
 for item in sorted(gallery.values(),key=lambda f:f['number']):
  languages[item['studio']].append(item['id'])
 assert len(languages)==20 and all(len(v)==15 for v in languages.values())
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
 d['languages']=languages
 d['shaders']=indexed('shader-text','film')
 d['sheets']=[lang for lang in languages if (media/'languages'/(lang+'.mp4')).is_file()]
 if stream:d['stream']=streaming(media/'cinema/explainer.mp4',out/'media/cinema/story')
 put(out/'data.js','window.polyData='+as_js(d)+';\n')
 copied=0
 if media:
  assert media.is_dir()
  for p in sorted(media.rglob('*')):
   if p.suffix not in ('.mp4','.jpg','.webp','.vtt') or '.partial.' in p.name:continue
   if stream and p==media/'cinema/explainer.mp4':continue
   link(p,out/'media'/p.relative_to(media),fast)
   copied+=1
 if not partial:
  for key,directory in [('study',films),('gallery',works)]:
   for k in directory:
    for ext in ['jpg','mp4']:assert (out/'media'/key/(k+'.'+ext)).is_file(),(k,ext)
  for ext in ['jpg','mp4']:assert (out/'media/wall'/('mosaic.'+ext)).is_file()
  for j in range(1,7):assert (out/'media/wall'/f'{j}.mp4').is_file()
  for c in ['pareto','explainer','air-mail','cloudburst','glasshouse','relay','air-mail-cinema']:
   for ext in (['jpg'] if stream and c=='explainer' else ['jpg','mp4']):assert (out/'media/cinema'/(c+'.'+ext)).is_file(),(c,ext)
 print(f'Static site in {out}. {len(films)} comparisons, {len(gallery)} gallery films, {len(table("ballots"))} ratings, {copied} media files.')
if __name__=='__main__':
 a=argparse.ArgumentParser(description=__doc__)
 a.add_argument('--out',type=Path,default=root/'dist')
 a.add_argument('--media',type=Path,default=root/'media')
 a.add_argument('--hardlink',action='store_true',help='Share unchanged local media on the same volume')
 a.add_argument('--stream',action='store_true',help='Split the explainer into small web segments with FFmpeg for HTTPS hosting')
 a.add_argument('--partial',action='store_true',help='Preview as media are generated')
 x=a.parse_args();make(x.out.resolve(),x.media.resolve(),x.hardlink,x.partial,x.stream)
