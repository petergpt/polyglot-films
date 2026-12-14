"""Shared rendering I/O only. All visual choices belong to each scene."""
from pathlib import Path as P
import io,time,runpy,re
ROOT=P(__file__).resolve().parents[1]
from PIL import Image
def engine(folder):return folder.name.split('-')[0]
def sql_start(folder,width,height,final):
 import duckdb,resvg_py
 setup,query=re.split(r'(?im)^[ \t]*--[ \t]+FRAME[ \t]*\r?$',(folder/'scene.sql').read_text())
 db=duckdb.connect(':memory:',config={'enable_external_access':'false','threads':1,'memory_limit':'900MB','max_temp_directory_size':'0B'})
 db.execute('CREATE TEMP TABLE shot(t DOUBLE, frame INTEGER, w INTEGER, h INTEGER, final BOOLEAN)')
 db.execute('INSERT INTO shot VALUES (0,0,?,?,?)',[width,height,final])
 if setup.strip():db.execute(setup)
 def svg(i):
  db.execute('UPDATE shot SET t=?,frame=?',[i/24,i])
  result=db.execute(query).fetchmany(2)
  assert len(result)==len(result[0])==1
  s=result[0][0]
  assert type(s)==str and '<svg' in s and not re.search(r'<(?:text|image|script|foreignObject)\b|(?:xlink:)?href\s*=\s*["\'](?!#)|<!DOCTYPE|url\(\s*[^#\s]',s,re.I), 'Unexpected SVG reference or content'
  return s
 def draw(i):
  s=svg(i)
  b=resvg_py.svg_to_bytes(svg_string=s,width=width,height=height,skip_system_fonts=True)
  with Image.open(io.BytesIO(b)) as img:
   assert img.size==(width,height),img.size
   return img.convert('RGB')
 return draw,svg
def frames(folder,width,indices,final,log):
 folder=folder.resolve()
 assert width%16==0 and width<=3840 and min(indices)>=0 and max(indices)<144
 code=engine(folder);height=width*9//16
 with open(log,'w') as out:
  if code=='sql':
   draw,_=sql_start(folder,width,height,final)
   data='DuckDB SQL 1.4.3 + resvg-py 0.5.0'
  elif code=='torch':
   import torch
   torch.set_num_threads(1)
   if torch.get_num_interop_threads()!=1:torch.set_num_interop_threads(1)
   torch.manual_seed(1)
   with torch.inference_mode():
    scene=runpy.run_path(str(folder/'scene.py'),run_name='studio')['build'](width,height,final)
   def draw(i):
    with torch.inference_mode():
     frame=scene(i/24)
     assert isinstance(frame,torch.Tensor) and frame.dtype==torch.uint8 and frame.device.type=='cpu' and tuple(frame.shape)==(height,width,3),(type(frame),getattr(frame,'shape',None),getattr(frame,'dtype',None))
     return Image.frombytes('RGB',(width,height),frame.contiguous().numpy().tobytes())
   data='PyTorch '+torch.__version__+' CPU '+str(torch.get_num_threads())+' threads'
  else:raise ValueError(code)
  print('ENGINE',data,file=out,flush=True)
  for i in indices:
   start=time.monotonic();im=draw(i)
   print('EXPOSE',i,round(time.monotonic()-start,4),file=out,flush=True)
   yield i,im
