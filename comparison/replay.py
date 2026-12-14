"""Render a small frame from distributed scene code and compare it with the published sample."""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile

root=Path(__file__).resolve().parent


def frame_digest(picture):
    return hashlib.sha256(picture.tobytes()).hexdigest()


def reference(path,width,height,n):
    from PIL import Image
    cmd=['ffmpeg','-nostdin','-v','error','-filter_threads','1','-threads','2','-ss',str(n/24),'-i',path,
         '-vf',f'scale={width}:{height}:flags=area,format=rgb24','-frames:v','1','-f','rawvideo','pipe:1']
    return Image.frombytes('RGB',(width,height),subprocess.check_output(cmd))


def measurements(original,preview):
    from PIL import Image
    import numpy as np
    def small(x):
        return np.asarray(x.resize((40,24),Image.Resampling.BOX),np.float32)
    a,b=small(original),small(preview)
    delta=float(np.abs(a-b).mean())
    corr=float(np.corrcoef(a.flatten(),b.flatten())[0,1])
    return round(delta,4),round(corr,5)


def replay(key,masters=None):
    from PIL import Image
    n,w,h=72,320,180
    with tempfile.TemporaryDirectory() as temp:
        image=Path(temp)/'check.png'
        subprocess.run([sys.executable,'-B',root/'render.py',key,'--frame',str(n),'--width',str(w),'-o',image],
                       cwd=root,check=True,stdout=subprocess.DEVNULL)
        with Image.open(image) as file:
            picture=file.convert('RGB')
    if picture.size!=(w,h):
        raise ValueError('Wrong image size')
    row=dict(film=key,frame=n,width=w,height=h,rgb24_sha256=frame_digest(picture))
    if masters:
        original=reference(masters/(key+'.mp4'),w,h,n)
        row['mean_error'],row['correlation']=measurements(original,picture)
    return row


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('films',nargs='*',help='One or more film IDs, such as c-01')
    p.add_argument('--all',action='store_true',help='Requires every supported renderer')
    p.add_argument('--masters',type=Path,help='Directory of full-size MP4s for an optional visual comparison')
    p.add_argument('--strict',action='store_true',help='Exit with an error for a different RGB digest')
    args=p.parse_args()
    if not args.all and not args.films:
        p.error('Supply a film ID or --all')
    with (root/'frame-checks.csv').open(encoding='utf-8',newline='') as f:
        hashes={r['film']:r['rgb24_sha256'] for r in csv.DictReader(f)}
    ids=sorted(hashes) if args.all else args.films
    if not set(ids)<=hashes.keys():
        p.error('Unknown film ID')
    different=0
    for key in ids:
        row=replay(key,args.masters)
        match=row['rgb24_sha256']==hashes[key]
        row['matches_reference_rgb']=match
        different+=not match
        print(json.dumps(row),flush=True)
    if different:
        print(f'{different} sample hashes differ. Graphics hardware, random sampling and library versions can affect pixels.',file=sys.stderr)
        if args.strict:
            raise SystemExit(1)


if __name__=='__main__':
    main()
