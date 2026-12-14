"""Stream one scene through a local pipe."""
from pathlib import Path as P
import os,sys,json,struct,subprocess as sp,io,hashlib
ROOT=P(__file__).resolve().parents[1]
from PIL import Image
def digest(p):
 with open(p,'rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def engine(folder):return folder.name.split('-')[0]
def rust(folder,width,indices,final,log):
 import shutil
 work=folder/'.work';work.mkdir(exist_ok=True)
 src=folder/'scene.rs';main=work/'main.rs';program=work/'app'
 entry=ROOT/'tools/main.rs';exe=shutil.which('rustc')
 if not exe:raise RuntimeError('Install rustc on PATH')
 key=digest(src)+digest(entry)
 if not program.is_file() or not (work/'key').exists() or (work/'key').read_text()!=key:
  shutil.copyfile(entry,main)
  sp.run([exe,'--edition','2021','-O','-C','target-cpu=native','-A','warnings',main,'-o',program],check=True,cwd=folder)
  (work/'key').write_text(key)
 h=width*9//16
 with open(log,'wb') as d:
  p=sp.Popen([program,str(width),str(int(final)),*map(str,indices)],cwd=folder,stdout=sp.PIPE,stderr=d)
  try:
   for idx in indices:
    raw=p.stdout.read(width*h*3)
    if len(raw)!=width*h*3:raise RuntimeError(P(log).read_text()[-1100:])
    yield idx,Image.frombytes('RGB',(width,h),raw)
   assert not p.stdout.read(1)
   assert p.wait()==0
  finally:
   if p.poll() is None:p.terminate();p.wait()
def frames(folder,width,indices,final,log):
 folder=folder.resolve()
 assert width%16==0 and width<=3840 and min(indices)>=0 and max(indices)<144
 settings=dict(width=width,height=width*9//16,frames=list(indices),final=bool(final))
 code=engine(folder)
 if code=='rust':
  yield from rust(folder,width,indices,final,log)
  return
 if code=='blender':
  cmd=[os.environ.get('BLENDER','blender'),'--background','--factory-startup','--disable-autoexec','-t','1','--python-exit-code','27','--python',str(ROOT/'tools/blender.py'),'--']
 elif code=='three':cmd=['node',str(ROOT/'tools/three.cjs')]
 else:raise ValueError(code)
 work=folder/'.work';work.mkdir(exist_ok=True)
 with P(log).open('wb') as dst:
  rd,wr=os.pipe()
  opts={**os.environ,'PYTHONDONTWRITEBYTECODE':'1','FRAME_FD':str(wr),'OMP_NUM_THREADS':'1','OPENBLAS_NUM_THREADS':'1'}
  child=sp.Popen([*cmd,json.dumps(settings,separators=(',',':'))],cwd=folder,stdout=dst,stderr=sp.STDOUT,pass_fds=[wr],env=opts)
  os.close(wr)
  try:
   with os.fdopen(rd,'rb') as r:
    for idx in indices:
     head=r.read(4)
     if not head:
      ret=child.wait(timeout=75)
      raise RuntimeError(f'{code} stopped before frame {idx}. Exit {ret}')
     size,=struct.unpack('>I',head);assert 0<size<width*width*4+100000
     raw=r.read(size)
     assert len(raw)==size
     img=Image.open(io.BytesIO(raw)).convert('RGB');assert img.size==(width,settings['height'])
     yield idx,img
    assert r.read(1)==b''
   ret=child.wait(timeout=120)
   if ret:raise RuntimeError(f'{code} exit {ret}')
  except BaseException:
   if child.poll() is None:
    child.terminate()
    try:child.wait(timeout=15)
    except sp.TimeoutExpired:child.kill();child.wait()
   dst.flush()
   print(P(log).read_text(errors='replace')[-2500:],file=sys.stderr)
   raise
