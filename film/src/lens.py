"""Repeat a real PyTorch exposure while removing and then restoring the angular deflection of rays.
The submitted code and original production films stay untouched. Only a multiplier of one line varies."""
import os,sys,hashlib,math,json,subprocess as sp,random,time,shutil
from pathlib import Path as P
R=P(__file__).resolve().parents[1];os.chdir(R)
trial=P('../comparison/pair')
sys.path.insert(0,str((trial/'tools').resolve()))
for k in ['OMP_NUM_THREADS','OPENBLAS_NUM_THREADS','MKL_NUM_THREADS','NUMEXPR_NUM_THREADS','VECLIB_MAXIMUM_THREADS']:os.environ[k]='1'
import torch
torch.set_num_threads(4);torch.set_num_interop_threads(1)
def h(data):return hashlib.sha256(data).hexdigest()
f=trial/'studios/torch-03/scene.py';text=f.read_text()
parent=json.loads((R/'evidence/frames/torch-03.json').read_text())
assert h(f.read_bytes())==parent['source']['scene.py']
warping='step=height*k/(eta+k*nz)'
assert text.count(warping)==1
scope={'__name__':'studio'}
exec(compile(text.replace(warping,warping+'*refraction_amount'),str(f),'exec'),scope)
def build(w):
 torch.manual_seed(1)
 return scope['build'](w,w*9//16,True)
def animate(t,a,b):
 x=min(1,max(0,(t-a)/(b-a)));return x*x*x*(10+x*(6*x-15))
def run():
 scope['refraction_amount']=1
 origin=build(1920)
 assert h(origin(86/24).contiguous().numpy().tobytes())==parent['raw'][86]
 del origin
 assert shutil.disk_usage('.').free>600000000
 orig=P('evidence/Refraction.mp4');assert not orig.exists()
 out=P('build/refraction.part.mp4')
 cmd=['ffmpeg','-nostdin','-loglevel','error','-y','-filter_threads','1','-f','rawvideo','-vcodec','rawvideo','-s','3840x2160','-pix_fmt','rgb24','-r','24','-i','pipe:0','-an','-vf','scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p,setsar=1','-c:v','libx264','-crf','13','-maxrate','70M','-bufsize','140M','-threads','2','-preset','fast','-g','12','-colorspace','bt709','-color_trc','bt709','-color_primaries','bt709','-movflags','faststart',str(out)]
 scene=build(3840)
 proc=sp.Popen(cmd,stdin=sp.PIPE)
 frames=[];start=time.monotonic()
 try:
  for i in range(144):
   t=i/24.;weight=1.-animate(t,1.42,2.45)+animate(t,3.89,4.87)
   scope['refraction_amount']=weight
   # Let the wave travel through the scales during the demonstration.
   v=(86+26*animate(t,0,5.98))/24
   pixels=scene(v).contiguous().numpy().tobytes()
   frames.append(dict(t=v,direction=weight,sha256=h(pixels)))
   proc.stdin.write(pixels)
   if i%12==0:print(i,weight,round(time.monotonic()-start,3),flush=True)
  proc.stdin.close();assert proc.wait()==0
 finally:
  if proc.poll() is None:proc.terminate();proc.wait()
 stream,=json.loads(sp.check_output(['ffprobe','-v','error','-show_streams','-of','json',out]))['streams']
 assert (stream['width'],stream['height'],stream['nb_frames'])==(3840,2160,'144')
 out.replace(orig)
 P('evidence/Refraction.json').write_text(json.dumps(dict(src=h(f.read_bytes()),controlFrame86=parent['raw'][86],patch=warping,frames=frames,sha256=h(orig.read_bytes())),indent=2)+'\n')
if __name__=='__main__':
 with torch.inference_mode():run()
