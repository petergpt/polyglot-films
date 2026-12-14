"""Capture the final depth relation of an actual SQL exposure, before string_agg."""
from pathlib import Path as P
import re,os,hashlib,sys,io,json
R=P(__file__).resolve().parents[1];os.chdir(R)
import duckdb,resvg_py
from PIL import Image
src=P('../comparison/pair/studios/sql-06/scene.sql')
def h(raw):return hashlib.sha256(raw).hexdigest()
def capture(n=91):
 head,body=src.read_text().split('-- FRAME')
 db=duckdb.connect(':memory:',config={'enable_external_access':'false','threads':2,'memory_limit':'900MB','max_temp_directory_size':'0B'})
 db.execute('CREATE TEMP TABLE shot(t DOUBLE, frame INTEGER, w INTEGER, h INTEGER, final BOOLEAN)')
 db.execute('INSERT INTO shot VALUES (0,0,3840,2160,true)')
 db.execute(head)
 db.execute('UPDATE shot SET t=?,frame=?',[n/24,n])
 drawing,=db.execute(body).fetchall()
 parts=db.execute("select z,count(*),string_agg(art,'' order by seq) from scene group by z order by z").fetchall()
 print(n,db.execute('select count(*),count(distinct(z,seq)),count(distinct z) from scene').fetchone(),len(drawing[0]))
 print('equal',(''.join(x[2] for x in parts)+'</svg>')==drawing[0])
 return parts,drawing[0]
if __name__=="__main__" and 'probe' in sys.argv:
 parts,drawing=capture()
 depth=0
 for z,n,p in parts:
  d=p.count('<g ')+p.count('<g>')-p.count('</g>');depth+=d
  print('%d:%d/%d'%(z,n,depth),end=' ')
 print()
def plates():
 out=P('evidence/layers')
 out.mkdir(parents=True,exist_ok=True)
 parts,drawing=capture()
 assert sum(x[1] for x in parts)==7170 and len(parts)==101 and drawing==''.join(x[2] for x in parts)+'</svg>'
 info=dict(src=h(src.read_bytes()),rows=7170,depths=101,frame=91,drawing=h(drawing.encode()),length=len(drawing),plates=[])
 head=parts[0][2]
 cam=next(piece.split('>')[0]+'>' for z,num,piece in parts if z==30)
 assert cam.startswith('<g ')
 depth=[(-1000,7),(10,16),(19,27),(30,79),(80,91),(100,112),(120,131),(160,850),(855,990)]
 sample=Image.new('RGB',(1440,810),(69,57,74))
 preview=Image.new('RGBA',(1920,1080))
 for i,(a,b) in enumerate(depth):
  selected=[(z,num,piece) for z,num,piece in parts if a<=z<=b]
  raw=''.join(v for z,num,v in selected if z!=-1000)
  if 30<a<850:raw=cam+raw
  if 30<=b<850:raw+='</g>'
  svg=head+raw+'</svg>'
  c=resvg_py.svg_to_bytes(svg_string=svg,width=1920,height=1080,skip_system_fonts=True)
  image=Image.open(io.BytesIO(c)).convert('RGBA')
  preview.alpha_composite(image)
  scene=image.resize((480,270),Image.Resampling.LANCZOS)
  sample.paste(scene,(480*(i%3),270*(i//3)),scene)
  (out/(str(i)+'.png')).write_bytes(c)
  info['plates'].append(dict(depth=[a,b],rows=sum(n for z,n,p in selected),sha256=h(c)))
 assert sum(x['rows'] for x in info['plates'])==7170
 sample.save('build/layers.jpg',quality=89)
 preview.convert("RGB").resize((864,486)).save('build/merged.jpg',quality=92)
 original=Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=drawing,width=1920,height=1080,skip_system_fonts=True))).convert('RGB')
 import numpy as np
 diff=np.abs(np.asarray(preview.convert('RGB')).astype(float)-np.asarray(original).astype(float))
 info['loss']=dict(mean=float(diff.mean()),p999=float(np.quantile(diff,.999)),max=int(diff.max()))
 print('mean layer composite change',info['loss'])
 assert diff.mean()<1.25
 P('evidence/SQL.json').write_text(json.dumps(info,indent=2)+'\n')
if __name__=='__main__' and 'plates' in sys.argv:plates()
