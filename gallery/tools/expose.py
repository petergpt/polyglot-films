#!/usr/bin/env python3
"""Stream one shot from its original generator into an H.264 master."""
from common import *
import argparse,signal
P=argparse.ArgumentParser(description=__doc__)
P.add_argument('key',help='studio-number e.g. python-01')
P.add_argument('--width',default=1920,type=int)
P.add_argument('--crf',type=int,default=16)
P.add_argument('--preset',default='medium')
P.add_argument('--maxrate',type=int,default=15,help='peak Mbit/s')
P.add_argument('--force',action='store_true')
P.add_argument('--build',action='store_true')
P.add_argument('--proof',action='store_true')
P.add_argument('--label',default='')
a=P.parse_args()
key=a.key
lang,n=identify(key)
entry=details(key)
folder=studio(lang)
(ROOT/'build').mkdir(exist_ok=True)
assert re.fullmatch(r'[-_.A-Za-z0-9]*',a.label)
if a.width>=3840 and lang in ('java','kotlin'):os.environ['_JAVA_OPTIONS']='-Xmx1400m'
if a.build and (folder/'build').exists():subprocess.run(['./build'],cwd=folder,check=True)
w=a.width; h=w*9//16
assert w%32==0 and 320<=w<=7680 and (a.proof or w==1920)
N=144
prefix=ROOT/'build' if a.proof else ROOT/'films'
prefix.mkdir(exist_ok=True)
dest=prefix/f'{key}{a.label}.mp4'
if dest.exists() and not a.force:sys.exit(f'{dest.name} already exists')
assert a.proof or not a.label
if shutil.disk_usage(ROOT).free<1.8*2**30:sys.exit('Less than 1.8 GiB available')
tmp=prefix/f'.{key}{a.label}-{os.getpid()}.part.mp4'
src=sourcehashes(lang)
cmd=['./render',*map(str,(n,w,h,0,N,N))]
args=['ffmpeg','-nostdin','-hide_banner','-v','error','-filter_threads','1','-f','rawvideo','-pixel_format','rgb24',
    '-video_size',f'{w}x{h}','-framerate','24','-i','pipe:0','-an','-vf','scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p,setsar=1',
    '-c:v','libx264','-preset',a.preset,'-threads','2','-crf',str(a.crf),
    '-maxrate',f'{a.maxrate}M','-bufsize',f'{2*a.maxrate}M','-g','48','-bf','3','-pix_fmt','yuv420p',
    '-colorspace','bt709','-color_trc','bt709','-color_primaries','bt709','-color_range','tv',
    '-x264-params','colorprim=bt709:transfer=bt709:colormatrix=bt709',
    '-metadata','title='+entry['title'],'-metadata','artist=Polyglot','-metadata','comment='+entry['language']+' · '+entry['technique'],
    '-movflags','+faststart','-y']
start=time.monotonic()
log('Starting',key,entry['title'],w,h)
r=e=None
try:
    r=subprocess.Popen(cmd,stdout=subprocess.PIPE,cwd=folder)
    e=subprocess.Popen(args+[str(tmp)],stdin=r.stdout)
    r.stdout.close()
    if r.wait(timeout=3000): raise RuntimeError(f'Render failed with {r.returncode}')
    if e.wait(timeout=180): raise RuntimeError(f'Encode failed with {e.returncode}')
    elapsed=time.monotonic()-start
    log('Rendered',key,f'{elapsed:.1f}s',f'{tmp.stat().st_size/1e6:.2f}MB')
    if a.proof:
        tmp.replace(dest)
    else:
        record=dict(key=key,renderSeconds=round(elapsed,2),source=src,render=cmd,encoder=args,
            created=datetime.now(timezone.utc).isoformat(timespec='seconds'))
        receipt=ROOT/'build'/f'{key}.receipt.json'
        atomic(receipt,record)
        subprocess.run([sys.executable,'-B',str(ROOT/'tools/verify.py'),key,'--input',str(tmp),'--receipt',str(receipt),'--install'],check=True)
        receipt.unlink(missing_ok=True)
finally:
    for task in [r,e]:
        if task and task.poll() is None:task.terminate();task.wait()
    if tmp.exists():log('Retained incomplete render for inspection',tmp)
