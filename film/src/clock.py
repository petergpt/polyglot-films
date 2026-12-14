"""Picture, narration, score, subtitles and chapters all use this clock."""
from pathlib import Path as P
import os,math,wave,json,textwrap,re
R=P(__file__).resolve().parents[1];os.chdir(R)
B=P('build');B.mkdir(exist_ok=True)
names=['One brief, 25 versions','What each pelican cost','Time and blind scores','Five more tests','Cost, quality and the Pareto frontier','How SQL describes a drawing','Where the routes meet','What the C++ compiler did','Assembly and Rust','JavaScript with and without Three.js','Python, Blender and PyTorch','The last word']
# Marks are measured on the raw takes. Add breathing room only at silence.
holds=[[],[(3.28,15),(6.72,15)],[],[(4.88,10),(8.31,30),(16.96,39),(18.56,12)],[],[],[],[(16.58,9)],[],[],[(29.92,27)],[]]
pre=[8,5,6,5,8,3,3,1,6,6,5,6]
post=[6,6,6,30,8,6,26,49,9,6,23,74]
idlist=['01','02','03','04','05','11','06','07','08','09','10','12']
edited=['03','05','08','11','06']
part_files=[(B if key in edited else P('src'))/(key+'.txt') for key in idlist]
script=[f.read_text().strip() if f.exists() else None for f in part_files]
partial=os.getenv('REHEARSAL')=='1'
assert partial or all(script)
caps=[];shots=[];start=[0];t=0
def clock(a,ch=','):
 m=round(a*1000);return f'{m//3600000:02}:{m//60000%60:02}:{m//1000%60:02}{ch}{m%1000:03}'
def wrap(text):
 if len(text)<=40:return text
 p=[m.start() for m in re.finditer(' ',text)]
 ix=min(p,key=lambda n:abs(n-len(text)*.51)-3*(text[n-1] in ',.?'))
 return text[:ix]+'\n'+text[ix+1:]
for i,(name,part) in enumerate(zip(names,script)):
 if not part:
  assert partial
  shots.append(dict(name=name,frame=t,end=t,speech=t,rawSamples=0,holds=[],seconds=0.));start.append(t);continue
 key=idlist[i]
 take=(B if key in edited else P('voice'))/(key+'.wav')
 data=take.read_bytes()
 assert data[:4]==b'RIFF' and data[36:40]==b'data'
 with wave.open(str(take),'rb') as f:
  assert (f.getsampwidth(),f.getframerate(),f.getnchannels())==(2,24000,1)
 audio=bytearray(data[44:])
 if key=='07':
  # One replacement line from the same Cedar voice, with fades and gain
  # applied. It ends in the breath before sentence two, preserving sync.
  import hashlib
  pickup=P('src/cpp-opening.wav')
  assert hashlib.sha256(pickup.read_bytes()).hexdigest()=='104f2627d505dc4b033fadf95682784c21256c2a7e4f249a443937bc2dd8c1cd'
  with wave.open(str(pickup),'rb') as w:
   assert (w.getnchannels(),w.getframerate(),w.getsampwidth(),w.getnframes())==(1,24000,2,79200)
   audio[:2*w.getnframes()]=w.readframes(w.getnframes())
 for a,b in reversed(holds[i]):
  j=round(a*24000)
  # Each insertion is on a silent beat. Fade both edges over 6 ms.
  import struct
  for delta in range(-144,144):
   here=2*(j+delta)
   s=struct.unpack_from('<h',audio,here)[0]
   assert abs(s)<330,(i,j,s)
   struct.pack_into('<h',audio,here,round(s*abs(delta)/144))
  audio[j*2:j*2]=bytes(2000*b)
 (B/f'voice{i}.raw').write_bytes(audio)
 sec=len(audio)/48000
 stop=t+pre[i]+math.ceil(sec*24-.0000001)+post[i]
 def at(s):return s+sum(b for a,b in holds[i] if a<=s)/24
 pairs=[row.split(' ',1) for row in part.strip().splitlines()]
 cues=[((t+pre[i])/24+at(float(r)),line) for r,line in pairs]
 for j,(a,line) in enumerate(cues):
  end=cues[j+1][0] if j+1<len(cues) else (t+pre[i])/24+sec
  b=min(end-.022,a+max(2.35,len(line)*.072))
  assert b-a>.54,(line,b-a)
  caps.append((a,b,wrap(line)))
 d={'name':name,'frame':t,'end':stop,'speech':pre[i]+t,'rawSamples':len(audio)//2,'holds':holds[i],'seconds':round((stop-t)/24,3)}
 shots.append(d)
 print(i,name,t,stop,round((stop-t)/24,2),[round(x-(t+pre[i])/24,2) for x,_ in cues])
 t=stop;start.append(t)
assert len(shots)==len(names)==len(pre)==len(post)==len(holds)
with open(B/'timeline.h','w') as f:
 def arr(name,a):f.write('constexpr int '+name+'[]={'+','.join(map(str,a))+'};\n')
 arr('cuts',start);arr('speech',[s['speech'] for s in shots]);arr('samples',[s['rawSamples'] for s in shots])
 f.write('constexpr int acts='+str(len(names))+';\n')
 f.write('constexpr int frames='+str(t)+';\n')
(B/'timing.json').write_text(json.dumps(shots,indent=2)+'\n')
(B/'count').write_text(str(t)+'\n')
(B/'chapters.txt').write_text(';FFMETADATA1\n'+''.join(f"[CHAPTER]\nTIMEBASE=1/24\nSTART={q['frame']}\nEND={q['end']}\ntitle={q['name']}\n" for q in shots if q['end']>q['frame']))
for vtt in (False,True):
 fmt='.' if vtt else ','
 P(('build/rehearsal.' if partial else 'Twenty-Five Ways.')+('vtt' if vtt else 'srt')).write_text(('WEBVTT\n\n' if vtt else '')+''.join(f'{n}\n{clock(a,fmt)} --> {clock(b,fmt)}\n{s}\n\n' for n,(a,b,s) in enumerate(caps,1)))
print(t,'frames',clock(t/24),len(caps),'captions')
(B/'rehearsal.js' if partial else P('chapters.js')).write_text('window.filmCuts='+json.dumps(shots,separators=(',',':'))+';\nwindow.filmCC='+json.dumps([[round(a,3),round(b,3),s] for a,b,s in caps],ensure_ascii=False,separators=(',',':'))+';\n')
