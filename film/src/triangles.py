"""Turn on edge shading for the original TypeScript triangle stream. Never modify the artist's files."""
from pathlib import Path as P
import tempfile,shutil,json,hashlib,os,sys,subprocess as sp
root=P(__file__).resolve().parents[1];os.chdir(root)
studio=root.parent/'comparison/pelican/typescript'
receipt=json.loads(P('evidence/frames/typescript-06.json').read_text())
def sha(p):return hashlib.sha256(P(p).read_bytes()).hexdigest()
def H(b):return hashlib.sha256(b).hexdigest()
at='     float alpha=a.a+u*(b.a-a.a)+v*(c.a-a.a);'
edge="""     if(S){
      float d0=(1-u-v)/sqrtf((ux+vx)*(ux+vx)+(uy+vy)*(uy+vy)+1e-16f);
      float d1=u/sqrtf(ux*ux+uy*uy+1e-16f);
      float d2=v/sqrtf(vx*vx+vy*vy+1e-16f);
      float dist=min(d0,min(d1,d2))/res;
      float w0=sat((1.10f-dist)*1.24f)*sat(sqrtf(fabsf(d))/res*.16f);
      C rim{102.0f,37.f,11.f}, light{254.f,199.f,86.f};
      float grey=sat((top.r*.2f+top.g*.65f+top.b*.15f)/255.f);
      C base=top*.34f+C{116.f,84.f,62.f}*(.28f+.97f*grey);
      top=base*(1-w0)+(light*(1-grey)+rim*grey)*w0;
     }
"""
out=P('evidence/Triangles.mp4');tmp=P('build/edge.part.mp4')
with tempfile.TemporaryDirectory(dir='tmp') as work:
 wd=P(work).resolve()
 hashes={}
 for name in ['rider.mts','raster.cpp','render','build']:
  shutil.copy2(studio/name,wd/name);hashes[name]=sha(wd/name)
 assert len((wd/'raster.cpp').read_text().splitlines())==191 and len((wd/'rider.mts').read_text().splitlines())==1051
 for script in ['build','render']:(wd/script).chmod(0o755)
 def render(n,ct=1,w=3840):
  return ['./render','6',str(w),str(w*9//16),str(n),str(ct),'144']
 controls={}
 for n in (40,72,108):
  original=sp.check_output(render(n),cwd=wd)
  controls[n]=H(original);assert controls[n]==receipt['raw'][n]
  print(n,'matched',flush=True)
 code=(wd/'raster.cpp').read_text();assert code.count(at)==1
 (wd/'raster.cpp').write_text(code.replace(at,edge+at))
 sp.run(['./build'],check=True,cwd=wd)
 if '--check' in sys.argv:
  raw=sp.check_output(render(78),cwd=wd)
  sp.run(['ffmpeg','-y','-v','error','-f','rawvideo','-s','3840x2160','-pix_fmt','rgb24','-i','pipe:0','-frames:v','1','-vf','scale=870:-2','build/edge.jpg'],input=raw,check=True)
  sys.exit()
 assert not out.exists()
 proc=sp.Popen(render(0,144),cwd=wd,stdout=sp.PIPE)
 enc=sp.Popen(['ffmpeg','-nostdin','-v','error','-y','-filter_threads','1','-f','rawvideo','-pix_fmt','rgb24','-s','3840x2160','-r','24','-i','pipe:0','-vf','scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p','-c:v','libx264','-threads','2','-preset','fast','-crf','13','-g','12','-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709','-movflags','+faststart',str(tmp)],stdin=sp.PIPE)
 prints=[]
 try:
  for i in range(144):
   raw=proc.stdout.read(3840*2160*3);assert len(raw)==3840*2160*3
   prints.append(H(raw));enc.stdin.write(raw)
   if i%24==0:print(i,'edges',flush=True)
  assert not proc.stdout.read(1)
 finally:proc.stdout.close();enc.stdin.close()
 assert proc.wait()==0 and enc.wait()==0 and len(set(prints))==144
 tx=json.loads(sp.check_output(['ffprobe','-v','error','-show_streams','-of','json',str(tmp)]))['streams'][0]
 assert int(tx['nb_frames'])==144
 tmp.replace(out)
 P('evidence/Triangles.json').write_text(json.dumps(dict(source=hashes,rawControl=controls,shaderInsertion=edge,unchanged=at,rendered=prints,sha256=sha(out)),indent=2)+'\n')

