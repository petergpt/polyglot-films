"""Picture, narration, score, subtitles and chapters all use this clock."""
from pathlib import Path as P
import os,math,wave,json,re
R=P(__file__).resolve().parents[1];os.chdir(R)
B=P('build');B.mkdir(exist_ok=True)
edit=json.loads(P("src/edit.json").read_text())
parts=edit["parts"]
names=[r["name"] for r in parts]
pre=[r["pre"] for r in parts]
post=[r["post"] for r in parts]
holds=[r["holds"] for r in parts]
caps=[];shots=[];start=[0];t=0
def clock(a,ch=','):
 m=round(a*1000);return f'{m//3600000:02}:{m//60000%60:02}:{m//1000%60:02}{ch}{m%1000:03}'
def wrap(text):
 if len(text)<=40:return text
 p=[m.start() for m in re.finditer(' ',text)]
 ix=min(p,key=lambda n:abs(n-len(text)*.51)-3*(text[n-1] in ',.?'))
 return text[:ix]+'\n'+text[ix+1:]
for i,part in enumerate(parts):
 name=part["name"]
 key=part["id"]
 take=P("voice",part["take"]+".wav")
 first=part.get("start",0)
 with wave.open(str(take),"rb") as w:
  assert (w.getsampwidth(),w.getframerate(),w.getnchannels())==(2,24000,1)
  w.setpos(round(first*24000))
  last=round(part["end"]*24000) if "end" in part else w.getnframes()
  audio=bytearray(w.readframes(last-w.tell()))
 for a,b in reversed(holds[i]):
  j=round((a-first)*24000)
  # Each insertion is on a silent beat. Fade both edges over 6 ms.
  import struct
  for delta in range(-144,144):
   here=2*(j+delta)
   s=struct.unpack_from('<h',audio,here)[0]
   assert abs(s)<450,(i,j,s)
   struct.pack_into('<h',audio,here,round(s*abs(delta)/144))
  audio[j*2:j*2]=bytes(2000*b)
 (B/f'voice{i}.raw').write_bytes(audio)
 sec=len(audio)/48000
 stop=t+pre[i]+math.ceil(sec*24-.0000001)+post[i]
 def at(s):return s-first+sum(b for a,b in holds[i] if a<=s)/24
 pairs=part['captions']
 cues=[((t+pre[i])/24+at(float(r)),line) for r,line in pairs]
 for j,(a,line) in enumerate(cues):
  end=cues[j+1][0] if j+1<len(cues) else (t+pre[i])/24+sec
  b=min(end-.022,a+max(2.35,len(line)*.072))
  assert b-a>.54 and b>a and (not caps or caps[-1][1]<a),(line,b-a)
  caps.append((a,b,wrap(line)))
 d={'name':name,'id':key,'frame':t,'end':stop,'speech':pre[i]+t,'rawSamples':len(audio)//2,'holds':holds[i],'seconds':round((stop-t)/24,3)}
 shots.append(d)
 print(i,name,t,stop,round((stop-t)/24,2),[round(x-(t+pre[i])/24,2) for x,_ in cues])
 t=stop;start.append(t)
assert len(shots)==len(names)==len(pre)==len(post)==len(holds)
with open(B/'timeline.h','w') as f:
 def arr(name,a):f.write('constexpr int '+name+'[]={'+','.join(map(str,a))+'};\n')
 f.write("namespace Scene{enum Part{"+",".join({"union":"meet","asm":"assembly"}.get(x["id"],x["id"]) for x in parts)+"};}\n")
 arr('cuts',start);arr('speech',[s['speech'] for s in shots]);arr('samples',[s['rawSamples'] for s in shots])
 f.write('constexpr int acts='+str(len(names))+';\n')
 f.write('constexpr int frames='+str(t)+';\n')
(B/'timing.json').write_text(json.dumps(shots,indent=2)+'\n')
(B/'count').write_text(str(t)+'\n')
(B/'chapters.txt').write_text(';FFMETADATA1\n'+''.join(f"[CHAPTER]\nTIMEBASE=1/24\nSTART={q['frame']}\nEND={q['end']}\ntitle={q['name']}\n" for q in shots if q['end']>q['frame']))
for vtt in (False,True):
 fmt='.' if vtt else ','
 P('Twenty-Five Ways.'+('vtt' if vtt else 'srt')).write_text(('WEBVTT\n\n' if vtt else '')+''.join(f'{n}\n{clock(a,fmt)} --> {clock(b,fmt)}\n{s}\n\n' for n,(a,b,s) in enumerate(caps,1)))
print(t,'frames',clock(t/24),len(caps),'captions')
P('chapters.js').write_text('window.filmCuts='+json.dumps(shots,separators=(',',':'))+';\nwindow.filmCC='+json.dumps([[round(a,3),round(b,3),s] for a,b,s in caps],ensure_ascii=False,separators=(',',':'))+';\n')
