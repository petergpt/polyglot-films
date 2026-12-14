"""Recreate an anonymous five-film judging panel, or verify the complete set."""
import argparse
import csv
import hashlib
import json
import subprocess
import tempfile
from collections import defaultdict
from itertools import combinations
from pathlib import Path

root=Path(__file__).resolve().parents[1]
seats=('TL','TC','TR','BL','BR')


def rows(name):
    with (root/'data'/(name+'.csv')).open(encoding='utf-8',newline='') as f:
        return list(csv.DictReader(f))


def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()


def panels():
    arrangements=defaultdict(dict)
    for row in rows('ballots'):
        key=(row['judge'],row['board'])
        if row['seat'] in arrangements[key]:
            raise ValueError('Duplicate position')
        arrangements[key][row['seat']]=row['film']
    samples={(r['judge'],r['board']):r for r in rows('sampling')}
    if arrangements.keys()!=samples.keys() or len(samples)!=120:
        raise ValueError('Panel inventory differs from voting records')
    checked=set()
    positions=set()
    result={}
    for key,layout in sorted(arrangements.items()):
        films=tuple(layout[s] for s in seats)
        if len(set(films))!=5 or any(int(k[-2:])!=int(samples[key]['scene']) for k in films):
            raise ValueError(key)
        checked.update(combinations(sorted(films),2))
        positions.update(layout.items())
        result[key]=(films,samples[key]['sha256'])
    if len(checked)!=1200 or len(positions)!=600:
        raise ValueError('A pair or position was repeated')
    return result


def render(paths,dest):
    args=['ffmpeg','-v','error','-nostdin','-filter_complex_threads','2']
    for path in paths:
        args+=['-threads','1','-i',str(path)]
    graph=';'.join(f'[{i}:v]scale=672:378:flags=lanczos,setsar=1[v{i}]' for i in range(5))
    graph+=';[v0][v1][v2][v3][v4]xstack=inputs=5:layout=0_0|672_0|1344_0|336_378|1008_378:fill=black[v]'
    args+=['-filter_complex',graph,'-map','[v]','-an','-map_metadata','-1','-map_chapters','-1',
           '-c:v','libx264','-threads','3','-preset','veryfast','-crf','15','-pix_fmt','yuv420p',
           '-color_trc','bt709','-colorspace','bt709','-color_primaries','bt709','-movflags','+faststart',dest]
    subprocess.run(args,check=True)
    stream,=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-of','json',dest]))['streams']
    if (stream['width'],stream['height'],stream['nb_frames'],stream['avg_frame_rate'])!=(2016,756,'144','24/1'):
        raise ValueError('Unexpected video output')
    return sha(dest)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('judge',nargs='?',help='Judge code, A1 to F4')
    p.add_argument('board',nargs='?',type=int,help='Board number, 1 to 5')
    p.add_argument('-o','--output',type=Path,help='New .mp4 path. Default uses the judge and board number.')
    p.add_argument('--verify-all',action='store_true',help='Build, check and discard each board in turn')
    p.add_argument('--check-seating',action='store_true',help='Check the viewing plan without the films or FFmpeg')
    p.add_argument('--masters',type=Path,default=root/'masters/study')
    args=p.parse_args()
    matrix=panels()
    if args.check_seating:
        print('120 panels, 600 unique film positions and 1,200 unique pairs.')
        return
    if args.verify_all:
        if args.output or args.judge or args.board is not None:
            p.error('Use --verify-all on its own')
        out=None
    else:
        key=((args.judge or '').upper(),f'{args.board or 0:02d}')
        if key not in matrix:
            p.error('Supply the judge and board, for example A1 1')
        out=args.output or Path('-'.join(key)+'.mp4')
        if out.exists() or out.suffix.lower()!='.mp4':
            p.error('Choose a new MP4 path')
        out.parent.mkdir(parents=True,exist_ok=True)
        matrix={key:matrix[key]}
    masters={r['film']:r['sha256'] for r in rows('masters')}
    verified=set()
    failures=[]
    for (judge,board),(films,expected) in matrix.items():
        inputs=[]
        for film in films:
            path=args.masters/(film+'.mp4')
            if path not in verified:
                if not path.exists():
                    raise SystemExit(f'Extract study-{film[-2:]}.zip first.')
                if sha(path)!=masters[film]:
                    raise SystemExit('Master differs from data/masters.csv')
                verified.add(path)
            inputs.append(path)
        with tempfile.TemporaryDirectory(dir=out.parent if out else None) as temp:
            target=Path(temp)/'board.mp4'
            digest=render(inputs,target)
            if out:
                target.replace(out)
            match=digest==expected
            print(judge,board,'match' if match else 'different',digest,flush=True)
            if not match:
                failures.append((judge,board))
    if failures:
        raise SystemExit(f'{len(failures)} compressed file hashes differ. Verify the FFmpeg, libx264 and CPU versions.')
    print(f'{len(matrix)} of {len(matrix)} boards matched the original SHA-256.')


if __name__=='__main__':
    main()
