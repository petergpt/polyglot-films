"""Rebuild the explorer's H.264 screenings, posters and movie walls from the full masters."""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
FF = ['ffmpeg','-v','error','-xerror','-nostdin','-filter_threads','1','-filter_complex_threads','1']
COLOR = ['-color_range','tv','-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709']
HERO = {'three','rust','cpp','glsl','torch','blender','objc','sql','javascript'}
# Release filename, width, peak rate (kbps), still time, number of frames.
CUTS = {
    'pareto':        ('Pareto-4K.mp4',1920,5900,15.9,1080),
    'glasshouse':    ('Glasshouse-4K.mp4',1280,1930,3.2,1920),
    'cloudburst':    ('Cloudburst-4K.mp4',1280,1930,16.5,1920),
    'relay':         ('Relay-4K.mp4',1280,1330,4.2,2880),
    'air-mail':      ('Air-Mail-4K.mp4',1280,1930,6.6,1920),
    'air-mail-cinema':('Air-Mail-Cinema-4K.mp4',1280,1870,45,2016),
    'explainer':     ('Twenty-Five-Ways-4K.mp4',1600,1850,None,8667),
}


def read(path):
    return json.loads((root/path).read_text(encoding='utf-8'))


def inventory(path):
    with (root/path).open(encoding='utf-8',newline='') as source:
        return {r['film']:r for r in csv.DictReader(source)}


def master(path,expected):
    if not path.is_file():
        raise SystemExit(f'Missing master {path}. Check the release downloads.')
    with path.open('rb') as src:
        if hashlib.file_digest(src,'sha256').hexdigest()!=expected:
            raise SystemExit(f'Master digest differs from the published record for {path.name}.')
    return path


def output(path,crf,rate,sound=False):
    opts=['-map_metadata','-1','-map_chapters','-1']
    if not sound:
        opts+=['-an','-sn']
    opts+=['-c:v','libx264','-preset','fast','-threads','2','-crf',str(crf),'-maxrate',str(rate)+'k',
           '-bufsize',str(2*rate)+'k','-g','48','-keyint_min','12','-bf','3' if sound else '2',*COLOR]
    if sound:
        opts+=['-c:a','aac','-b:a','160k','-ar','48000','-ac','2']
    return opts+['-movflags','+faststart',path]


def inspect(movie,frames,width,sound=False):
    streams=json.loads(sp.check_output(['ffprobe','-v','error','-show_streams','-of','json',movie]))['streams']
    v=streams[0]
    assert v['width']==width and v['codec_name']=='h264' and int(v['nb_frames'])==frames
    assert len(streams)==1+sound and v['pix_fmt']=='yuv420p'
    assert v['avg_frame_rate']==('48/1' if frames==1080 else '24/1')
    if sound:
        assert streams[1]['codec_name']=='aac' and abs(float(streams[1]['duration'])-float(v['duration']))<.05


def clip(source,movie,poster,frame,width,quality,rate):
    graph=f"[0:v]scale={width}:-2:flags=lanczos:out_color_matrix=bt709,format=yuv420p,setsar=1,split=2[v][p];"
    graph+=f"[p]select='eq(n,{frame})',scale=576:324:flags=lanczos:out_color_matrix=bt601:out_range=full,format=yuvj420p[still]"
    sp.run(FF+['-threads','2','-i',source,'-filter_complex',graph,'-map','[v]']+
           output(movie,quality,rate)+['-map','[still]','-map_metadata','-1','-an','-frames:v','1',
           '-threads','1','-q:v','3','-update','1',poster],check=True)
    inspect(movie,144,width)


def still(source,poster,seconds,width):
    seek=['-ss',str(seconds)] if seconds else []
    sp.run(FF+['-threads','2']+seek+['-i',source,'-map','0:v:0','-map_metadata','-1','-an',
               '-frames:v','1','-vf',f'scale={width}:-2:flags=lanczos:out_color_matrix=bt601:out_range=full,format=yuvj420p',
               '-q:v','2','-update','1',poster],check=True)
    if not poster.is_file():
        raise RuntimeError(f'No poster for {source.name}')


def feature(name,folder,movie,poster):
    file,width,rate,seconds,frames=CUTS[name]
    source=folder/file
    graph=f'scale={width}:-2:flags=lanczos:out_color_matrix=bt709,format=yuv420p,setsar=1'
    crf=17.5 if name in ('explainer','pareto') else 18
    sp.run(FF+['-threads','2','-i',source,'-map','0:v:0','-map','0:a:0','-vf',graph]+output(movie,crf,rate,True),check=True)
    inspect(movie,frames,width,True)
    if seconds is None:
        still(root/'docs/cover.jpg',poster,0,1440)
    else:
        still(source,poster,seconds,1440)


def grid(inputs,cols,tile_width,movie,poster=None):
    # One decoder at a time. The largest grid needs about 570 MiB in RAM.
    # Write the scaled tiles directly into Y, U and V planes for each picture.
    w=tile_width
    h=w*9//16
    W,H=w*cols,h*(len(inputs)//cols)
    n=W*H*3//2
    plate=memoryview(bytearray(n*144))
    for j,f in enumerate(inputs):
        cmd=FF+['-threads','2','-i',f,'-an','-sn','-vf',f'scale={w}:{h}:flags=area,format=yuv420p',
                '-f','rawvideo','pipe:1']
        tile=memoryview(sp.check_output(cmd))
        assert len(tile)==w*h*3//2*144
        if j and j%50==0:
            print(f'  {j}/{len(inputs)} films scaled',flush=True)
        row,col=divmod(j,cols)
        p=0
        for i in range(144):
            for stride,width,height,start in [(W,w,h,0),(W//2,w//2,h//2,H*W),(W//2,w//2,h//2,H*W*5//4)]:
                top=i*n+start+row*height*stride+col*width
                for at in range(top,top+height*stride,stride):
                    plate[at:at+width]=tile[p:p+width]
                    p+=width
        assert p==len(tile)
    cmd=FF+['-f','rawvideo','-video_size',f'{W}x{H}','-pixel_format','yuv420p','-framerate','24',
            '-i','pipe:0','-vf','setsar=1']+output(movie,20,11000 if poster else 5300)
    with sp.Popen(cmd,stdin=sp.PIPE) as proc:
        proc.stdin.write(plate)
        proc.stdin.close()
        if proc.wait():
            raise SystemExit('Failed to encode grid')
    inspect(movie,144,W)
    if poster:
        still(movie,poster,3,W)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('items',nargs='+',help='study/cpp-06, gallery/c-01, wall/6, wall/mosaic, cinema/pareto, a section name, or all')
    p.add_argument('--out',type=Path,default=root/'media')
    p.add_argument('--masters',type=Path,default=root/'masters')
    p.add_argument('--cuts',type=Path,help='Folder containing the seven release MP4s. Defaults to masters/cinema.')
    p.add_argument('--replace',action='store_true',help='Replace existing output after validation')
    args=p.parse_args()
    study=inventory('data/masters.csv')
    gallery=inventory('gallery/replays.csv')
    titles=read('gallery/index.json')['films']
    wall={str(r['scene']):[f"{s}-{r['scene']:02d}" for s in r['artists']] for r in read('website/wall.json')}
    mosaic=read('website/mosaic.json')
    sections={'study':study,'gallery':gallery,'wall':{**wall,'mosaic':mosaic['keys']},'cinema':CUTS}
    all_keys=[group+'/'+name for group,items in sections.items() for name in items]
    chosen=set()
    for arg in args.items:
        if arg=='all':
            chosen.update(all_keys)
        elif arg in sections:
            chosen.update(k for k in all_keys if k.split('/')[0]==arg)
        elif arg in all_keys:
            chosen.add(arg)
        else:
            p.error(f'Unknown item {arg}')
    def verified(group,name):
        index=study if group=='study' else gallery
        return master(args.masters/group/(name+'.mp4'),index[name]['sha256' if group=='study' else 'movie_sha256'])
    for key in all_keys:
        if key not in chosen:
            continue
        group,name=key.split('/')
        target=args.out/(key+'.mp4')
        image=target.with_suffix('.jpg')
        need_still=group!='wall' or name=='mosaic'
        if not args.replace and target.is_file() and (not need_still or image.is_file()):
            continue
        print(key,flush=True)
        target.parent.mkdir(parents=True,exist_ok=True)
        with tempfile.TemporaryDirectory(dir=target.parent) as scratch:
            movie=Path(scratch)/'web.mp4'
            poster=Path(scratch)/'poster.jpg'
            if group=='study':
                main=name.split('-')[0] in HERO
                clip(verified(group,name),movie,poster,int(study[name]['poster']),1280 if main else 960,20 if main else 21,2400 if main else 1550)
            elif group=='gallery':
                clip(verified(group,name),movie,poster,titles[name]['poster'],768,21.75,1150)
            elif group=='cinema':
                feature(name,args.cuts or args.masters/'cinema',movie,poster)
            elif name=='mosaic':
                grid([verified('gallery',k) for k in mosaic['keys']],mosaic['cols'],128,movie,poster)
            else:
                grid([verified('study',k) for k in wall[name]],5,384,movie)
            if need_still:
                assert poster.stat().st_size>550
                poster.replace(image)
            movie.replace(target)


if __name__=='__main__':
    main()
