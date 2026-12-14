"""Make a deterministic, offline Polyglot explorer ZIP. Pass the site.py output directory."""
import argparse
import hashlib
import json
import shutil
import tempfile
import zipfile
from pathlib import Path


def sha(stream):
    return hashlib.file_digest(stream, 'sha256').hexdigest()


def pack(site, output):
    if not (site/'index.html').is_file() or not (site/'media/cinema/explainer.mp4').is_file():
        raise SystemExit('Run tools/site.py without --stream first.')
    if output.is_relative_to(site):
        raise SystemExit('Keep the archive outside the website.')
    allowed = {
        'index.html', 'LICENSE', 'mark.svg', 'foot.svg', 'app.css', 'app.js', 'data.js', 'source.js', 'source.css',
        'labels.js', 'results.js', 'collection.js', 'compare.js', 'stream.js',
        'tokens.js', 'gallery.js', 'motion.js', 'gallery.css',
        'air-mail.vtt', 'air-mail-cinema.vtt', 'cloudburst.vtt', 'explainer.vtt',
        'glasshouse.vtt', 'relay.vtt',
    }
    files = {}
    for f in site.rglob('*'):
        rel = f.relative_to(site)
        if f.is_symlink():
            raise SystemExit(f'Refusing link {rel}')
        if not f.is_file() or f.name == '.DS_Store':
            continue
        if any(s.startswith('.') for s in rel.parts):
            raise SystemExit(f'Unexpected hidden path {rel}')
        direct = rel.as_posix() in allowed
        data = rel.parent == Path('data') and (rel.suffix == '.csv' or rel.name == 'cost-vs-quality.png')
        source = rel.parent == Path('source') and rel.suffix == '.js'
        media = len(rel.parts)==3 and rel.parts[0]=='media' and rel.parts[1] in ('study','gallery','wall','cinema','languages') and rel.suffix in ('.mp4','.jpg')
        if not (direct or data or source or media):
            raise SystemExit(f'Unexpected path {rel}')
        files[rel.as_posix()] = f
    if not allowed.issubset(files) or len(files) != 1473:
        raise SystemExit('Unexpected files or an incomplete player. Start from a clean build.')
    for kind,n in [('study',150),('gallery',300),('wall',7),('cinema',7),('languages',20)]:
        if len(list((site/'media'/kind).glob('*.mp4'))) != n:
            raise SystemExit(f'Incomplete media in {kind}')
    data = json.loads(files['data.js'].read_text(encoding='utf8').split('=',1)[1].strip().removesuffix(';'))
    languages = data['languages']
    if len(languages)!=20 or set(languages)!=set(data['sheets']):
        raise SystemExit('Rebuild the language sheets with tools/languages.py, then rebuild the site.')
    seen = set()
    for studio,group in languages.items():
        if len(group)!=15 or 'media/languages/'+studio+'.mp4' not in files:
            raise SystemExit(f'Incomplete language sheet for {studio}')
        for key in group:
            film = data['gallery'][key]
            if key in seen or film['studio']!=studio or 'media/gallery/'+film['film']+'.mp4' not in files:
                raise SystemExit(f'Invalid gallery entry {key}')
            seen.add(key)
    if seen!=set(data['gallery']):
        raise SystemExit('Gallery and language lists disagree.')
    output.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as scratch:
        temp = Path(scratch)/'player.zip'
        with zipfile.ZipFile(temp, 'w') as archive:
            for key,path in sorted(files.items()):
                info=zipfile.ZipInfo(key,(2026,12,14,0,0,0))
                info.external_attr=0o100644<<16
                if path.suffix not in ('.mp4','.jpg','.png'):
                    info.compress_type=zipfile.ZIP_DEFLATED
                with archive.open(info,'w') as dst, path.open('rb') as src:
                    shutil.copyfileobj(src,dst,1024*1024)
        with zipfile.ZipFile(temp) as archive:
            for key,path in files.items():
                with archive.open(key) as reader, path.open('rb') as src:
                    if sha(reader)!=sha(src):
                        raise ValueError(f'File changed during packaging {key}')
        temp.replace(output)
    with output.open('rb') as stream:
        print(f'{len(files)} files verified. SHA-256 {sha(stream)}  {output.name}')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('site',type=Path,nargs='?',default=Path('dist'))
    parser.add_argument('--out',type=Path,default=Path('polyglot-explorer.zip'))
    args=parser.parse_args()
    pack(args.site.resolve(),args.out.resolve())
