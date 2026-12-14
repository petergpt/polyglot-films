"""Cut narration only on quiet edges. Align the three spoken names with a two-second handover."""
from pathlib import Path as P
import os,struct,wave,math
R=P(__file__).resolve().parents[1];os.chdir(R)
def edit(source,out,cuts):
 # cuts specify input seconds, end seconds and silence frames inserted in their place
 with wave.open('voice/'+source+'.wav','rb') as w:
  assert (w.getsampwidth(),w.getframerate(),w.getnchannels())==(2,24000,1)
  audio=bytearray(w.readframes(w.getnframes()))
 for a,b,insert in reversed(cuts):
  j,k=round(a*24000),round(b*24000)
  for i in range(180):
   for pos in (2*(j-1-i),2*(k+i)):
    val=struct.unpack_from('<h',audio,pos)[0]
    assert abs(val)<470,(source,a,b,i,val)
    struct.pack_into('<h',audio,pos,round(val*i/180))
  audio[j*2:k*2]=bytes(2000*insert)
 with wave.open('build/'+out+'.wav','wb') as w:
  w.setparams((1,2,24000,0,'NONE','NONE'));w.writeframes(audio)
 def offset(s):
  assert not any(a<s<b for a,b,d in cuts)
  return s+sum(a-b+d/24 for a,b,d in cuts if s>=b)
 captions=[]
 for line in P('src/'+source+'.txt').read_text().strip().splitlines():
  t,text=line.split(' ',1)
  captions.append(f'{offset(float(t)):.4f} {text}')
 P('build/'+out+'.txt').write_text('\n'.join(captions)+'\n')
 return offset
at=edit('06e','06',[(2.136,2.621,0),(4.782,5.006,0),(6.631,7.045,0),(9.966,10.419,0),(13.324,13.790,24),(14.958,15.248,0),(19.184,19.442,0),(21.58,21.713,0),(22.874,23.20,0),(25.151,25.409,0),(27.210,27.210,22),(27.847,27.847,34),(28.756,28.756,20)])
start=round(at(26.25)*24)
assert max(abs(at(t)*24-(start+i*48)) for i,t in enumerate([26.25,27.33,27.924]))<1
P('build/switch.h').write_text('constexpr int switching='+str(start)+';\n')
