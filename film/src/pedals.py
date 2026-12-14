"""Make the moving demonstration from the unchanged clock, leg and SVG expressions of sql-06."""
from query import *
import subprocess as sp,math
s=src.read_text()
head,body=s.split('-- FRAME')
clock=body[:body.index('insert into scene\nselect 0,0,rect')]
limbs=body[body.index('-- Articulated legs.'):body.index('create or replace temp table bird as')]
shine=body[body.index('insert into scene\nselect z1+4,4+j,'):body.index('-- Resolve layers just once')]
trial=P('evidence/frames/sql-06.json')
master=json.loads(trial.read_text())
assert master['source']['scene.sql']==h(src.read_bytes())
d=duckdb.connect(':memory:',config={'enable_external_access':'false','threads':1,'max_temp_directory_size':'0B'})
d.execute('create temp table shot(t double,frame integer,w integer,h integer,final boolean)')
d.execute('insert into shot values (0,0,3840,2160,true)')
d.execute(head)
def take(n):
 d.execute('update shot set t=?,frame=?',[n/24.,int(n)])
 # Execute only the clock and the requested layers when very fine motion is needed.
 d.execute(clock+limbs+shine)
 fields=('px','py','mx','my','ax','ay','tx','ty','bx','byy','degrees(fa)')
 values=d.execute("select "+','.join("fp("+k+")" for k in fields)+",camera from legs where p=1").fetchone()
 rec=dict(zip((*fields,'camera'),values))
 segs=dict(d.execute("select z,string_agg(art,'' order by seq) from scene group by z order by z").fetchall())
 foot=d.execute("select art from scene where z=70 and seq=0").fetchone()[0]
 pose,art=foot.split('>',1)
 tag='translate('+rec['px']+' '+rec['py']+' )'
 assert pose.startswith('<g transform="'+tag) and tag in segs[66] and tag in segs[71]
 assert 'translate('+rec['mx']+' '+rec['my']+' )' in segs[67]
 rec.update(frame=n,seconds=n/24,svg=pose+'>',shape=h(art.encode()))
 return rec,segs,art
if __name__=='__main__' and '--probe' in sys.argv:
 for n in [57,64,74,83,91]:
  r,levels,art=take(n)
  print(n,r['svg'],r['mx'],r['my'],r['camera'],r['shape'][:10])
 print(art[:180]);print(levels.keys())
 sys.exit()

def artprint(seg,content,box,w,h):
 start=seg[-1000].replace('viewBox="0 0 1920 1080"',f'viewBox="{box}"')
 start=start.replace('width="3840" height="2160"',f'width="{w}" height="{h}"')
 assert box in start and f'width="{w}" height="{h}"' in start
 svg=start+content+'</svg>'
 return resvg_py.svg_to_bytes(svg_string=svg,width=w,height=h,skip_system_fonts=True)
def assemble():
 native=[take(n)[0] for n in range(144)]
 assert len({r['shape'] for r in native})==1
 assert len({r['svg'] for r in native})==144
 checks=[]
 # At three different positions compare the trimmed SQL rows against the complete
 # unmodified query, then compare those three renders with their production raw digests.
 for n in [64,74,91]:
  row,seg,art=take(n)
  full,drawing=capture(n)
  for z in [66,67,68,69,70,71]:
   assert seg[z] in drawing,(n,z)
  assert row['svg']+art in drawing and row['camera'] in drawing
  rgb=Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_string=drawing,width=3840,height=2160,skip_system_fonts=True))).convert('RGB')
  raw=h(rgb.tobytes())
  assert raw==master['raw'][n],n
  checks.append(dict(frame=n,svg=h(drawing.encode()),raw=raw))
  print('Whole exposure checked',n,flush=True)
  if n==64:
   path=art[:art.index('/>')+2]
   core=path.split('d="',1)[1].split('"',1)[0]
   assert core in s
   # The centre of this crop is in the untransformed local frame of the original foot.
   P('evidence/Foot.png').write_bytes(artprint(seg,'<g>'+art,'-88 -86 200 125',1800,1125))
   line=path.split(' fill=')[0]+' fill="none" stroke="#ffda49" stroke-width="1.5"/>'
   P('evidence/Outline.png').write_bytes(artprint(seg,line,'-88 -86 200 125',1800,1125))
   P('evidence/foot.svg').write_text(seg[-1000].replace('viewBox="0 0 1920 1080"','viewBox="-88 -86 200 125"').replace('width="3840" height="2160"','width="1800" height="1125"')+'<g>'+art+'</svg>')
   assert not re.search('animate|<image|href=',drawing)
 w,ht=1536,1728
 tmp=P('build/pedal.part.mp4')
 cmd=['ffmpeg','-nostdin','-v','error','-y','-filter_threads','1','-f','image2pipe','-vcodec','png','-framerate','24','-i','pipe:0','-an','-vf','scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p,setsar=1','-c:v','libx264','-threads','2','-preset','fast','-g','12','-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709','-crf','12','-movflags','+faststart',str(tmp)]
 encoder=sp.Popen(cmd,stdin=sp.PIPE)
 frames=[]
 try:
  for f in range(217):
   n=64+f/8.
   r,levels,art=take(n)
   if f%8==0:assert native[int(n)]==r
   assert r['shape']==native[64]['shape']
   background='<rect x="598" y="383" width="552" height="621" fill="#221929"/>'
   chunks=''.join(levels[z] for z in range(66,72))
   png=artprint(levels,background+chunks,'598 383 552 621',w,ht)
   encoder.stdin.write(png)
   frames.append(dict(**r,sample=f,bytes=h(png)))
 finally:
  encoder.stdin.close()
 assert encoder.wait()==0
 stream,=json.loads(sp.check_output(['ffprobe','-v','error','-show_streams','-of','json',tmp]))['streams']
 assert (int(stream['nb_frames']),stream['width'],stream['height'])==(217,w,ht)
 tmp.replace('evidence/Pedal.mp4')
 record=dict(source=h(src.read_bytes()),full=checks,path=path,pose_query=limbs[:limbs.index('insert into scene')].strip(),svg_template=limbs.split('select z1+4,0,')[1].split('\n')[0],outline=art,originals=native,study=frames,assets={k:h(P('evidence',k).read_bytes()) for k in ('Foot.png','Outline.png','Foot.svg','Pedal.mp4')},note='Native joint and foot placements at all 144 original times. 217 samples re-evaluate the original SQL for the near leg at 1/8 speed between exposures 64 and 91. The separate backdrop and crop reveal the exact SVG output in scene coordinates, before the animated camera transform.')
 P('evidence/pedal.json').write_text(json.dumps(record,indent=2)+'\n')
 print('One unchanging foot,',len(set(r['svg'] for r in native)),'placements. Close view',len(frames),'samples')
if __name__=='__main__':assemble()
