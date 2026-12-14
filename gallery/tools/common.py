from __future__ import annotations
import os, sys, shutil, subprocess, time, hashlib, json, re
from pathlib import Path
from datetime import datetime,timezone
for key in ('OPENBLAS_NUM_THREADS','OMP_NUM_THREADS','VECLIB_MAXIMUM_THREADS','MKL_NUM_THREADS','NUMEXPR_NUM_THREADS'):
    os.environ[key]='1'
os.environ["PYTHONDONTWRITEBYTECODE"]="1"
sys.dont_write_bytecode=True
ROOT=Path(__file__).resolve().parents[1]
def imglib():
    try:
        import PIL, numpy
    except ImportError as err:
        raise SystemExit("Install NumPy and Pillow in the current Python environment.") from err
LANGS={
    "c":("C","Wildlife"),
    "glsl":("GLSL","Other worlds"),
    "javascript":("JavaScript","City life"),
    "metal":("Metal","Deep space"),
    "cpp":("C++","Human stories"),
    "python":("Python","Microscopy"),
    "go":("Go","Wilderness"),
    "arm64":("ARM64 Assembly","Light sculpture"),
    "java":("Java","Flight"),
    "opencl":("OpenCL C","Food & drink"),
    "lua":("Lua","Underwater"),
    "kotlin":("Kotlin","Interiors"),
    "objc":("Objective-C","Botany"),
    "postscript":("PostScript","Travel prints"),
    "swift":("Swift","Jewellery"),
    "fortran":("Fortran","Earth in motion"),
    "typescript":("TypeScript","Miniatures"),
    "ruby":("Ruby","Decorative arts"),
    "r":("R","Mathematics"),
    "perl":("Perl","Folklore")
}
GPU={'glsl','metal','opencl'}
def identify(key):
    lang,n=key.rsplit('-',1)
    assert lang in LANGS and n.isdigit() and 1<=int(n)<=15 and key==f'{lang}-{int(n):02}'
    return lang,int(n)
def studio(lang):
    assert lang in LANGS
    return ROOT/'studios'/lang
def details(key):
    lang,n=identify(key)
    records=json.loads((studio(lang)/'catalog.json').read_text())
    record,=[r for r in records if r['id']==n]
    for k in ('title','description','technique'): assert record[k].strip()
    assert type(record['poster'])==int and 0<=record['poster']<144
    assert type(record['loop'])==bool
    return dict(record,key=key,studio=lang,language=LANGS[lang][0],category=LANGS[lang][1],number=(n-1)*len(LANGS)+list(LANGS).index(lang)+1)
def digest(f):
    with open(f,'rb') as h:return hashlib.file_digest(h,'sha256').hexdigest()
def atomic(outfile,data):
    target=Path(outfile)
    target.parent.mkdir(exist_ok=True,parents=True)
    tmp=target.with_name(f'.{target.name}-{os.getpid()}.new')
    tmp.write_text(data if isinstance(data,str) else json.dumps(data,ensure_ascii=False,indent=2)+'\n')
    tmp.replace(target)
def log(*a):
    print(datetime.now(timezone.utc).strftime('%H:%M:%S'),*a,flush=True)
def sourcefiles(lang):
    top=studio(lang)
    for dirpath,dirs,files in os.walk(top):
        dirs[:]=[k for k in dirs if k not in ('__pycache__','node_modules','target','build') and not k.startswith('.')]
        for name in sorted(files):
            if name.startswith('.') or name.endswith(('~','.tmp','.o','.class','.mp4','.png','.jpg','.webp','.pyc','.log','.zip','.jar')):continue
            obj=Path(dirpath)/name
            if not obj.is_symlink() and obj.is_file():yield obj.relative_to(top).as_posix(),obj
def sourcehashes(lang):
    return {name:digest(obj) for name,obj in sourcefiles(lang) if name not in ['catalog.json','README.md']}
