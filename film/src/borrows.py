"""An actual rustc demonstration on a copy of the pelican driver. No original is edited."""
from pathlib import Path as P
import tempfile,os,subprocess as sp,shutil,sys,json,hashlib,difflib
R=P(__file__).resolve().parents[1];os.chdir(R)
A=R.parent/'comparison/engines'
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def experiment(dest):
 rustc=shutil.which("rustc")
 if not rustc:raise RuntimeError("Install the Rust compiler first")
 scene=A/'studios/rust-06/scene.rs'
 runner=A/'tools/main.rs'
 shutil.copyfile(scene,dest/'scene.rs')
 raw=runner.read_text()
 entry=dest/'test'
 entry.mkdir()
 normal='    scene::render(w,h,n as f64/24.,final_pass,&mut pixels);'
 two='''    let picture=&mut pixels;
    let preview=&mut pixels;
    scene::render(w,h,n as f64/24.,final_pass,picture);
    preview.reverse();'''
 fixed='''    let picture=&mut pixels;
    scene::render(w,h,n as f64/24.,final_pass,picture);
    let preview=&mut pixels;
    preview.reverse();'''
 assert raw.count(normal)==1
 case={'source':digest(scene),'runner':digest(runner),'tool':sp.check_output([rustc,'--version'],text=True).strip(),'tests':{}}
 for label,change in [('original',normal),('overlap',two),('successive',fixed)]:
  code=raw.replace(normal,change)
  (entry/'main.rs').write_text(code)
  log=sp.run([rustc,'--edition','2021','--emit=metadata','-A','warnings','main.rs'],cwd=entry,text=True,capture_output=True)
  assert (log.returncode!=0)==(change==two)
  if change==two:assert 'E0499' in log.stderr
  case['tests'][label]={'patch':''.join(difflib.unified_diff(raw.splitlines(True),code.splitlines(True),'runner.rs','test.rs')),'compiled':log.returncode==0,'diagnostics':log.stderr}
  print(label,log.returncode,log.stderr[:130])
 assert digest(runner)==case['runner'] and digest(scene)==case['source']
 P('evidence/Rust borrowing.json').write_text(json.dumps(case,indent=2)+'\n')
if __name__=='__main__':
 assert shutil.disk_usage('.').free>1_800_000_000
 with tempfile.TemporaryDirectory(dir='tmp') as folder:experiment(P(folder).resolve())
