#!/usr/bin/env python3
"""Run from a studio. Generate a contact sheet spanning one or more full shots."""
import argparse, time, subprocess
from pathlib import Path
from PIL import Image, ImageDraw
p = argparse.ArgumentParser()
p.add_argument('ids', nargs='+', type=int)
p.add_argument('-w','--width', type=int, default=480)
p.add_argument('-n','--count', type=int, default=5)
p.add_argument('-c','--cols', type=int, default=0)
p.add_argument('-o','--output',type=Path)
p.add_argument('--start', type=int, default=0)
p.add_argument('--total', type=int)
p.add_argument('--build',action='store_true')
a = p.parse_args()
Path('.work').mkdir(exist_ok=True)
if a.build and Path('build').is_file(): subprocess.run(['./build'],check=True)
w,h=a.width,round(a.width*9/16)
cols=a.cols or min(a.count,5)
rows=(a.count+cols-1)//cols
dest=a.output or Path('.work')/('proof-'+'-'.join(f'{i:02}' for i in a.ids)+'.jpg')
sheet=Image.new('RGB',((w+2)*cols-2,(h+18)*len(a.ids)*rows),(12,14,16))
draw=ImageDraw.Draw(sheet)
for j,i in enumerate(a.ids):
    start=time.monotonic()
    proc=subprocess.Popen(['./render',*map(str,[i,w,h,a.start,a.count,a.total or a.start+a.count])],stdout=subprocess.PIPE)
    for k in range(a.count):
        line=proc.stdout.read(w*h*3)
        if len(line)!=w*h*3: raise RuntimeError(f'{i}: short frame {k}, {len(line)} bytes, exit {proc.wait()}')
        x=(k%cols)*(w+2);y=(j*rows+k//cols)*(h+18)
        sheet.paste(Image.frombytes('RGB',(w,h),line),(x,y))
        draw.text((x+1,y+h+1),f'{Path.cwd().name} {i:02}  /  {a.start+k:03}', fill=(214,214,214))
    if proc.stdout.read(1): proc.kill(); raise RuntimeError(f'{i}: trailing bytes')
    if proc.wait(): raise RuntimeError(f'{i}: exit {proc.returncode}')
    print(f'{i} at {w}x{h}: {(time.monotonic()-start)/a.count:.3f}s/frame',flush=True)
sheet.save(dest,quality=94,subsampling=0)
print(dest.resolve())
