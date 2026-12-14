"""Identify far-wing samples visible only when the camera depth test is disabled."""
from pathlib import Path as P
import hashlib, os, tempfile, subprocess as sp, json
import numpy as np
os.chdir(P(__file__).resolve().parents[1])
s=P('../comparison/pelican/javascript/rider.js').read_text()
def change(s,old,new):
    assert s.count(old)==1,old
    return s.replace(old,new)
# Record the range of indices emitted for wing -1, then track who made
# the final write at each camera sub-sample. Leave all lighting passes alone.
s=change(s,'function pelican(){','let beginWing,endWing;const wingID=new Uint8Array(SW*SH);\nfunction pelican(){')
s=change(s,'wing(bird,-1);','beginWing=nf;wing(bird,-1);endWing=nf;')
s=change(s,'paint[idx]=','wingID[idx]=Number(i>=beginWing && i<endWing);paint[idx]=')
s=change(s,'frame(6*k/total);','frame(6*k/total);fs.writeFileSync(1,wingID);continue;')
sets=[]
W,H=3840,2160
with tempfile.TemporaryDirectory() as folder:
    path=P(folder,'measure.js')
    for variant in (s,change(s,'if(z<=zbuffer[idx])continue;','if(shadow&&z<=zbuffer[idx])continue;')):
        path.write_text(variant)
        raw=sp.check_output(['node',path,'6',str(W),str(H),'94','1','144'])
        sets.append(np.frombuffer(raw,dtype=np.uint8))
diff=(sets[1]>sets[0])
ss=round(np.sqrt(len(diff)/(W*H)))
stable=diff.reshape(H,ss,W,ss).sum(axis=(1,3))
rgba=np.empty((H,W,4),dtype=np.uint8)
rgba[:,:,:3]=(253,79,16)
rgba[:,:,3]=np.rint(255*stable/(ss*ss))
out=P('evidence/hidden-feathers.png')
sp.run(['ffmpeg','-v','error','-f','rawvideo','-pixel_format','rgba','-video_size','3840x2160','-i','pipe:0','-frames:v','1','-y',out],input=rgba.tobytes(),check=True)
print(int(diff.sum()),'extra samples at frame 94,',ss**2,'samples per pixel.')
P('evidence/hidden-feathers.json').write_text(json.dumps({'frame':94,'samples_per_pixel':ss**2,'revealed_samples':int(diff.sum()),
'normal':hashlib.sha256(sets[0]).hexdigest(),'disabled':hashlib.sha256(sets[1]).hexdigest(),'png':hashlib.sha256(out.read_bytes()).hexdigest()},indent=2)+'\n')
