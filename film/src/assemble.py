"""Edit at the silent intervals between complete phrases. No audio retiming."""
import struct,os,wave,json
from pathlib import Path as P
os.chdir(P(__file__).resolve().parents[1])
times={}
def cut(where,parts):
 track=bytearray()
 titles=[]
 def samples(time):return round(time*24000)
 for name,file,begin,end,gap in parts:
  with wave.open('voice/'+file+'.wav') as f:
   assert f.getparams()[:3]==(1,2,24000)
   base=samples(begin);limit=f.getnframes() if not end else samples(end)
   assert base<limit<=f.getnframes()
   f.setpos(base)
   block=bytearray(f.readframes(limit-base))
  for j in range(156):
   for n in (j,len(block)//2-1-j):
    v=struct.unpack_from('<h',block,n*2)[0]
    if (n==j and base) or (n!=j and end):assert abs(v)<355,(file,n,v)
    struct.pack_into('<h',block,n*2,round(v*j/156))
  track.extend(bytes(2000*gap))
  anchor=len(track)/48000
  times[name]=anchor-begin
  textname='08' if file=='08c' else file
  for t in P('src/'+textname+'.txt').read_text().strip().splitlines():
   sec,line=t.split(' ',1)
   if base<=samples(float(sec))<limit:titles.append(f'{anchor+float(sec)-begin:.5f} '+line)
  track.extend(block)
 with wave.open('build/'+where+'.wav','wb') as w:
  w.setparams((1,2,24000,0,'NONE','NONE'))
  w.writeframes(track)
 P('build/'+where+'.txt').write_text('\n'.join(titles)+'\n')
cut('05',[
 ('startCost','05f',0,0,0),
 ('competition','05',0,20.12,6),
 ('formula','05e',0,6.26,0),
 ('roundup','05',20.12,0,0),
 ('typescript','05d',0,0,2)])
cut('11',[('foot','11d',0,0,0),('sourceText','11e',0,0,4)])
cut('08',[('arm','08d',0,3.91,0),('memory','08c',3.91,0,0)])
P('build/act.h').write_text('#pragma once\nnamespace Act{\n'+''.join(f'constexpr double {name}={sec:.7f};\n' for name,sec in times.items())+'}\n')
P('build/cues.json').write_text(json.dumps(times,indent=2)+'\n')
