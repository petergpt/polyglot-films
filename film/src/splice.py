"""Match raw 24 kHz takes and their cue sheets without stretching the narration."""
from pathlib import Path as P
import os,sys,wave,struct
os.chdir(P(__file__).resolve().parents[1])
result=bytearray();captions=[]
def extend(tag,offset):
 path=P('voice/'+tag+'.wav')
 with wave.open(str(path),'rb') as f:
  assert (f.getsampwidth(),f.getframerate(),f.getnchannels())==(2,24000,1)
  audio=bytearray(f.readframes(f.getnframes()))
 for i in range(196):
  for p in [i*2,len(audio)-2-i*2]:
   struct.pack_into('<h',audio,p,round(struct.unpack_from('<h',audio,p)[0]*i/196))
 n=round(offset*24000)*2
 assert len(result)<=n,(tag,n,len(result))
 result.extend(bytes(n-len(result)));result.extend(audio)
 for pair in P('src/'+tag+'.txt').read_text().strip().splitlines():
  t,s=pair.split(' ',1);captions.append(f'{offset+float(t):.3f} {s}')
extend('03a',0)
isPreview=os.environ.get('REHEARSAL')=='1'
if not isPreview or P('src/03b.txt').exists():extend('03b',11.625)
phase=max(279,round(len(result)/2000+8))
P('build/marker.h').write_text(f'constexpr int clockChange={phase};\n')
extend('03c',phase/24)
with wave.open('build/03.wav','wb') as out:
 out.setparams((1,2,24000,0,'NONE','NONE'));out.writeframes(result)
P('build/03.txt').write_text('\n'.join(captions)+'\n')
