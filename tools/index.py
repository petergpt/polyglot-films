"""Build the illustrated source index from published results. No movie download needed for --check."""
import argparse
import csv
import json
from pathlib import Path
import re
from urllib.parse import quote

root=Path(__file__).resolve().parents[1]
docs=root/'docs'


def rows(name):
    with (root/'data'/(name+'.csv')).open(encoding='utf-8',newline='') as f:
        return list(csv.DictReader(f))


def picture(media,keys,dest):
    from PIL import Image
    page=Image.new('RGB',(3*576+8,2*324+4),'#ffffff')
    for i,key in enumerate(keys):
        with Image.open(media/'study'/(key+'.jpg')) as thumb:
            if thumb.size!=(576,324):
                raise ValueError(key)
            page.paste(thumb,((i%3)*580,(i//3)*328))
    page.save(dest,quality=90,subsampling=0,optimize=True)


def gallery_index(media,check):
    g=json.loads((root/'gallery/index.json').read_text(encoding='utf-8'))
    entries=[]
    links=[]
    for j,(key,studio) in enumerate(g['studios'].items(),1):
        group=sorted(((code,r) for code,r in g['films'].items() if r['studio']==key),key=lambda z:z[1]['scene'])
        assert [r['scene'] for _,r in group]==list(range(1,16))
        label=f"{j}. {studio['language']}"
        anchor=re.sub('[^a-z0-9 -]','',label.lower()).replace(' ','-')
        links.append(f"[{studio['language']}](#{anchor})")
        path=docs/'frames'/('gallery-'+key+'.jpg')
        if not check:
            from PIL import Image
            img=Image.new('RGB',(5*384+16,3*216+8),'white')
            for number,(code,_) in enumerate(group):
                with Image.open(media/'gallery'/(code+'.jpg')) as thumb:
                    img.paste(thumb.resize((384,216),Image.Resampling.LANCZOS),((number%5)*388,(number//5)*220))
            img.save(path,quality=87,subsampling=0,optimize=True)
        if not path.is_file():
            raise ValueError(path)
        entries+=['## '+label,'',f"![The fifteen {studio['language']} scenes](frames/{path.name})",'']
        for row in range(3):
            line=[f"[{v['title']}](../gallery/{quote(v['source'])})" for _,v in group[row*5:row*5+5]]
            entries+=['| '+' | '.join(line)+' |']
            if not row:
                entries+=['| --- | --- | --- | --- | --- |']
        entries+=['',f"[Studio code](../gallery/{studio['folder']}/) · [Back to the gallery](#the-first-300-films)",'']
    return '\n'.join(['# The first 300 films','',
        'Twenty AI coders each chose fifteen subjects. Each six-second film was made from code. The titles match the pictures above them, left to right. Choose a title to open the program that made it.','',
        ' · '.join(links),'',
        '[Play the films](https://github.com/petergpt/polyglot-films/releases/download/v1.2.0/polyglot-explorer.zip) · [Studio guide](../gallery/) · [Compare the six shared briefs](results.md)','',*entries])


def duration(seconds):
    seconds=round(float(seconds)/6)
    return f'{seconds//60}m {seconds%60:02d}s' if seconds>=60 else f'{seconds}s'


def render(media,check):
    studios=sorted(rows('studios'),key=lambda a:-float(a['quality']))
    scenes=sorted(rows('scenes'),key=lambda a:int(a['scene']))
    index=json.loads((root/'comparison/films.json').read_text(encoding='utf-8'))
    if not check:
        (docs/'frames').mkdir(exist_ok=True)
    lines=[
        '# All 25 results','',
        'Choose an approach to see its six films and open the code that drew each one. The [interactive explorer](https://github.com/petergpt/polyglot-films/releases/download/v1.2.0/polyglot-explorer.zip) also plays them in sync and lets you change the scoring weights.','',
        'Quality is the mean of 24 blind AI ratings per approach, out of 100. Estimated AI cost, authoring time and render time are means per six-second film. Lines cover all six films, including shared helpers. The [all-round score](../data/README.md#blind-comparison) rewards lower cost and faster rendering.','',
        '| Rank | Approach | Quality | AI cost | Authoring | Render | Lines | All-round |',
        '| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: |',
    ]
    entries=[]
    for i,s in enumerate(studios,1):
        key=s['studio']
        version={'metal':'Metal','opencl':'OpenCL'}.get(key,s['version'])
        label=f'{i}. {version}'
        anchor=re.sub('[^a-z0-9 -]','',label.lower()).replace(' ','-')
        fields=[f"{float(s['quality']):.2f}",f"${float(s['estimated_usd'])/6:.2f}",duration(s['artist_seconds']),
                duration(s['render_seconds']),f"{int(s['lines']):,}",f"{float(s['all_round']):.2f}"]
        for j,name in enumerate(['quality','estimated_usd','artist_seconds','render_seconds','lines','all_round']):
            best=max if name in ('quality','all_round') else min
            if float(s[name])==best(float(x[name]) for x in studios):
                fields[j]='**'+fields[j]+'**'
        lines.append(f'| {i} | [{version}](#{anchor}) | '+' | '.join(fields)+' |')
        films=[f"{key}-{int(scene['scene']):02d}" for scene in scenes]
        path=docs/'frames'/(key+'.jpg')
        if not check:
            picture(media,films,path)
        if not path.is_file():
            raise ValueError(path)
        art=f'![{version} versions of the horse, cinema, butterfly, wave, dancer and pelican](frames/{key}.jpg)'
        links=[f"[{title}](../comparison/{quote(index[k]['source'])})" for title,k in zip(['Horse','Cinema','Butterfly','Wave','Dancer','Pelican'],films)]
        prose=(s['work']+' '+s['pixels']).replace('@napi-rs/canvas','`@napi-rs/canvas`')
        entries+=['## '+label,'',art,'',prose,'',' · '.join(links)+' · [Back to results](#all-25-results)','']
    lines+=['','The panels use each film’s selected still. Read left to right across each row. The links below each panel open the main scene file. See [the full credits](../data/credits.csv) for individual renderer details and [the run guide](../comparison/) for dependencies.','']
    return '\n'.join(lines+entries)


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--media',type=Path,default=root/'media')
    p.add_argument('--check',action='store_true')
    opts=p.parse_args()
    result=render(opts.media,opts.check)
    file=docs/'results.md'
    if opts.check:
        if file.read_text(encoding='utf-8')!=result:
            raise SystemExit('Refresh the illustrated results index.')
    else:
        file.write_text(result,encoding='utf-8')
    gallery=gallery_index(opts.media,opts.check)
    gallery_path=docs/'gallery.md'
    if opts.check:
        if gallery_path.read_text(encoding='utf-8')!=gallery:
            raise SystemExit('Refresh the illustrated gallery index.')
    else:
        gallery_path.write_text(gallery,encoding='utf-8')
    print('Illustrated guides cover 150 comparison programs and 300 gallery films.')
