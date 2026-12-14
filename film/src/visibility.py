"""Render a controlled variation of the 4K JavaScript pelican without changing the scored entry."""
import hashlib, json, os, subprocess as sp, tempfile
from pathlib import Path
os.chdir(Path(__file__).resolve().parents[1])
source = Path('../comparison/pelican/javascript/rider.js')
dest = Path('inputs/visibility.mp4')
if dest.exists():
    raise SystemExit(f'Keep the original {dest}. Run in a fresh working copy.')
dest.parent.mkdir(exist_ok=True)
old = 'if(z<=zbuffer[idx])continue;'
new = 'if(shadow && z<=zbuffer[idx])continue;'
text = source.read_text()
assert text.count(old) == 1
sha = lambda b: hashlib.sha256(b).hexdigest()
with tempfile.TemporaryDirectory(dir='.') as tmp:
    variant = Path(tmp,'test.js')
    variant.write_text(text.replace(old,new))
    args = ['6','3840','2160']
    summary = {'entry':str(source),'original_sha256':sha(source.read_bytes()),
               'variant_sha256':sha(variant.read_bytes()),'original':old,'variant':new,
               'shadow_pass':'unchanged','test_frames':{}}
    for i in (39,72,97):
        pair = [sp.check_output(['node',f,*args,str(i),'1','144']) for f in (source,variant)]
        assert len(pair[0])==len(pair[1])==3840*2160*3 and pair[0]!=pair[1]
        summary['test_frames'][i]=[sha(p) for p in pair]
    with sp.Popen(['node',variant,*args,'0','144','144'],stdout=sp.PIPE) as proc:
        result=Path(tmp,'test.mp4')
        sp.run(['ffmpeg','-nostdin','-loglevel','error','-f','rawvideo','-s','3840x2160',
                '-pix_fmt','rgb24','-r','24','-i','-','-vf','scale=out_color_matrix=bt709:flags=accurate_rnd+full_chroma_int+bicubic,format=yuv420p',
                '-c:v','libx264','-preset','fast','-threads','4','-crf','13','-color_primaries','bt709',
                '-colorspace','bt709','-color_trc','bt709','-g','24','-movflags','+faststart',result],stdin=proc.stdout,check=True)
        assert proc.wait()==0
    assert int(sp.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_entries','stream=nb_frames','-of','csv=p=0',result]))==144
    result.rename(dest)
    summary['output_sha256']=sha(dest.read_bytes())
    Path('evidence/visibility.json').write_text(json.dumps(summary,indent=2)+'\n')
    print(dest,summary['output_sha256'])
