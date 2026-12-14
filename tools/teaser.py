"""Cut six clips into the unlabelled motion study at the top of the README."""
from pathlib import Path
import argparse,subprocess,tempfile

root=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--films',type=Path,default=root/'media/study')
a=p.parse_args()
winners=['three-01','rust-06','torch-04','objc-03','blender-02','torch-05']
inputs=[]
layers=[]
for i,key in enumerate(winners):
    inputs+=['-threads','1','-i',str(a.films/(key+'.mp4'))]
    layers.append(f'[{i}:v]fps=12,scale=352:198:flags=lanczos,setsar=1[v{i}]')
layers.append('[v0][v1][v2][v3][v4][v5]xstack=inputs=6:layout=0_0|354_0|708_0|0_200|354_200|708_200:fill=white,format=rgb24')
with tempfile.TemporaryDirectory() as tmp:
    out=Path(tmp)
    subprocess.run(['ffmpeg','-nostdin','-loglevel','error','-filter_complex_threads','1',
                    *inputs,'-filter_complex',';'.join(layers),'-frames:v','72','-threads','1',
                    '-compression_level','2',str(out/'%02d.png')],check=True)
    frames=sorted(out.glob('*.png'))
    assert len(frames)==72
    args=['img2webp','-loop','0','-lossy','-q','68','-m','4']
    for i,path in enumerate(frames):
        args+=['-d',str(84 if i%3==1 else 83),str(path)]
    subprocess.run([*args,'-o',str(root/'docs/six-films.webp')],check=True)
