#!/usr/bin/env python3
"""Rebuild Air Mail independently of the gallery and all the individual films."""
from pathlib import Path
import argparse,sys,subprocess,json,os
here=Path(__file__).resolve().parent
root=here.parent
cache=root/'build/outward'
order=[k for k,_,_ in json.loads((here/'route.json').read_text())['worlds']]
def run(*argv):
    subprocess.run([str(x) for x in argv],cwd=root,check=True)
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--width','-w',type=int,default=480,choices=(480,960,1920,3840))
    p.add_argument('--force',action='store_true',help='Replace the assembled movie. Current scene renders are reused.')
    p.add_argument('--fresh',action='store_true',help='Recompute all scene renders even when their source and settings match.')
    p.add_argument('--hd',action='store_true',help='After the native 4K version also create the HD playback copy, cover and thumbnails.')
    a=p.parse_args()
    if a.hd and a.width!=3840:p.error('Use --hd with -w 3840')
    final=root/'Air-Mail-4K.mp4' if a.width==3840 else cache/f'Air-Mail-{a.width}.mp4'
    for path in [final]+([root/'Air-Mail.mp4'] if a.hd else []):
        if path.exists() and not a.force:p.error(f'Use --force to replace {path.name}')
    cache.mkdir(exist_ok=True,parents=True)
    py=[sys.executable,'-B']
    width=['--width',a.width]
    protect=['--force'] if a.force else []
    options=['--crf',15,'--rate',58] if a.width==3840 else []
    if a.fresh:options+=['--force']
    run(here/'conductor/play',cache/'Air-Mail.wav',20,48,3.8)
    run(*py,here/'compose.py',*order,order[0],*width,'--build',*options)
    run(*py,here/'join.py',*width,*protect)
    if a.hd:
        run(*py,here/'join.py','--hd',*protect)
        run(*py,here/'prints.py')
if __name__=='__main__':main()
