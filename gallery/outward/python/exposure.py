"""Print a shot of Air Mail as straight RGBA."""
import sys,os
try:os.nice(14)
except OSError:pass
from light import *
import letter,bench,night

def plate(t,w,h,top,bottom):
    f=Camera(t,w,h,top,bottom)
    bench.desk(f)
    bench.tray(f)
    letter.back(f)
    if t<47:
        letter.flap(f)
        letter.wet(f)
    letter.face(f)
    if t>=47:letter.flap(f)
    night.field(f)
    bench.barrel(f,True)
    bench.barrel(f,False)
    night.air(f)
    return f.expose()

def picture(t,w,h):
    if t==0:return np.zeros((h,w,4),np.uint8)
    if h<=1200:return plate(t,w,h,0,h)
    # Bound memory at UHD. Overlap is wider than the halation kernel.
    unit=max(1,h//240)
    pad=unit*11
    rows=unit*32
    out=np.empty((h,w,4),np.uint8)
    for begin in range(0,h,rows):
        end=min(begin+rows,h)
        a=max(0,begin-pad)
        b=min(h,end+pad)
        out[begin:end]=plate(t,w,h,a,b)[begin-a:end-a]
    return out

if __name__=='__main__':
    w,h,first,count=map(int,sys.argv[1:])
    for t in range(first,first+count):
        sys.stdout.buffer.write(picture(t,w,h).tobytes())
