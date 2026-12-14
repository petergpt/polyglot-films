"""Check the on-screen values against the public study and build the C++ tables."""
import csv, hashlib, json, math, os, shutil, statistics
from pathlib import Path as P
os.chdir(P(__file__).resolve().parents[1])
P("build").mkdir(exist_ok=True)
def read(p):return json.loads(P(p).read_text())
def can(value):return json.dumps(value,ensure_ascii=False,separators=(",",":"))
def table(name):
 with P("../data",name+".csv").open(encoding="utf8",newline="") as f:return list(csv.DictReader(f))
def same(left,right):assert math.isclose(left,float(right),abs_tol=5.1e-7),(left,right)
facts=read("evidence/numbers.json")
row,six,q=[facts[k] for k in ("pelicans","six","scores")]
wall=next(r for r in read("../website/wall.json") if r["scene"]==6)
b={"wallOrder":wall["artists"][:20]}
titles={k:v["name"] for k,v in row.items()}
assert len(row)==len(six)==25 and len(q)==150 and set(row)==set(wall["artists"])
scores={}
for r in table("ballots"):scores.setdefault(r["film"],[]).append(float(r["score"]))
for r in table("films"):
 key=r["film"]
 assert len(scores[key])==4
 same(q[key],r["quality"]);same(q[key],statistics.mean(scores[key]))
 if r["scene"]=="6":
  z=row[r["studio"]]
  for a,v in [("score","quality"),("lines","lines"),("usd","estimated_usd"),("author","artist_seconds"),("render","render_seconds"),("tokens","tokens")]:same(z[a],r[v])
for r in table("studios"):
 z=six[r["studio"]]
 for a,v in [("quality","quality"),("index","all_round"),("usd","estimated_usd"),("renderSeconds","render_seconds"),("seconds","artist_seconds"),("lines","lines")]:same(z[a],r[v])
for r in table("masters"):
 if r["film"].endswith("-06"):assert r["sha256"]==row[r["film"][:-3]]["sha256"]
# Check the judge, board and seat order of the anonymous panel shown on screen.
lineup=json.loads("["+P("src/panel.hpp").read_text().split("blindLine={")[1].split("}")[0]+"]")
seats={r["seat"]:r["film"] for r in table("ballots") if r["judge"]=="F3" and int(r["board"])==3}
assert [seats[t] for t in ("TL","TC","TR","BL","BR")]==[k+"-06" for k in lineup]
for p in P("evidence/type").glob("*.map"):shutil.copyfile(p,P("build",p.name))
# The Java illustration uses a separate, unscored one-frame trial.
runtime=read('evidence/runtime.json')
assert runtime['arguments']==['Pelican','6','3840','2160','79','1','144']
for file,digest in runtime['source_sha256'].items():
 assert hashlib.sha256(P('../comparison/pelican/java',file).read_bytes()).hexdigest()==digest
calls=runtime['runs']
assert len(calls)==6 and all(r['matches_first'] for r in calls)
trace=runtime['additional_untimed_run']
assert {r['rgb24_sha256'] for r in calls}=={trace['rgb24_sha256']}
assert 'Light::triangle' in trace['renderer_methods_compiled']
for mode in ['-Xmixed','-Xint']:
 clocks=[r['seconds'] for r in calls if r['mode']==mode]
 assert len(clocks)==3 and statistics.median(clocks)==runtime['median_seconds'][mode]
fast,slow=(runtime['median_seconds'][k] for k in ('-Xmixed','-Xint'))
assert .75<fast<1.4 and 50<slow<60
with P('build/facts.h').open('w') as out:
 def line(t):print(t,file=out)
 line('constexpr int jvmFrame=79, jvmPixels=3840*2160;')
 line(f'constexpr double jvmFast={fast}, jvmSlow={slow};')
 line('struct Fact{Str name;int lines;double author,toPrint,render,usd,readUSD;int requests;double score;int tokens;Str sha;};')
 line('const map<Str,Fact> dataMap={')
 for k,z in row.items():
  cells=[z.get(a,-1) for a in 'name lines author toPrint render usd readUSD requests score tokens sha256'.split()]
  line('{'+can(k)+',{'+can(cells)[1:-1]+'}},')
 line('};')
 line('const vector<Str> wallOrder={'+can(b['wallOrder'])[1:-1]+'};')
 line('const map<Str,Str> titleMap={'+','.join('{'+can([k,t])[1:-1]+'}' for k,t in titles.items())+'};')
 line('const map<Str,double> points={'+','.join('{'+can([k,t])[1:-1]+'}' for k,t in q.items())+'};')
 line('struct Aggregate{double quality,index,usd,render,author;int lines;};')
 line('const map<Str,Aggregate> fullSet={')
 for k,r in six.items():line('{'+can(k)+',{'+can([r[f] for f in 'quality index usd renderSeconds seconds lines'.split()])[1:-1]+'}},')
 line('};')
print(len(row),'pelican records',len(q),'scored movies')
# Text on the pedal close-up comes from the same query rows as its pixels.
pedal=read('evidence/pedal.json')
tokens=read('evidence/sql-text-map.json')
assert len(tokens)==1129 and [sum(n for a in tokens for k,n in a if k==i) for i in [1,2,3]]==[37405,8134,7636]
assert len(pedal['study'])==217 and len(pedal['originals'])==144
assert len(set(p['shape'] for p in pedal['originals']+pedal['study']))==1
assert len(set(p['svg'] for p in pedal['originals']))==144
with P('build/pedals.h').open('w') as f:
 print('struct Joint{double n,px,py,mx,my,ax,ay;const char *x,*y,*angle;};\nconst Joint sequence[]={',file=f)
 for index,r in enumerate(pedal['study']):
  assert r['frame']==64+index/8
  assert 'translate('+r['px']+' '+r['py']+' )' in r['svg']
  data=[float(r[k]) for k in ('frame','px','py','mx','my','ax','ay')]+[r[k] for k in ('px','py','degrees(fa)')]
  print('{'+can(data)[1:-1]+'},',file=f)
 print('};\nstruct InkRun{int line,start,count,kind;};\nconst InkRun wordmap[]={',file=f)
 for i,row in enumerate(tokens):
  x=0
  for kind,n in row:
   print('{'+','.join(map(str,[i,x,n,kind]))+'},',file=f)
   x+=n
 print('};',file=f)

