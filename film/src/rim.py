"""Trace one line from the exact SQL to its SVG and the wheel it paints, at the production size."""
from query import *
from collections import OrderedDict
import numpy as np
n=91
s=src.read_text()
parts,drawing=capture(n)
meta=json.loads(P('evidence/SQL.json').read_text())
assert meta['src']==h(src.read_bytes()) and meta['drawing']==h(drawing.encode())
piece=OrderedDict((z,v) for z,m,v in parts)
rule="hoop(0,0,177,vv('rim'),8.5)"
assert s.count(rule)==1
macro=next(line for line in s.splitlines() if line.startswith('create macro hoop('))
v=re.findall(r'<g transform="translate\(1360\.0 803\.0 \) ">',piece[35])
assert len(v)==1
anchor=v[0]
layer=piece[35].split(anchor)[-1]
rim=next(x for x in re.findall(r'<circle [^>]+/>',layer) if 'r="177.0"' in x)
assert rim=='<circle cx="0.0" cy="0.0" r="177.0" fill="none" stroke="url(#rim)" stroke-width="8.5"/>',rim
# Re-run just this one rule so the result is derived from the source, not inferred from a visual.
db=duckdb.connect(':memory:',config={'enable_external_access':'false','threads':1,'max_temp_directory_size':'0B'})
db.execute('create temp table shot(t double,frame integer,w integer,h integer,final boolean)')
db.execute('insert into shot values (91/24,91,3840,2160,true)')
db.execute(s.split('-- FRAME')[0])
emitted=db.execute('select '+rule).fetchone()[0]
assert emitted==rim
cam=piece[30].split('>')[0]+'>'
def png(txt):return resvg_py.svg_to_bytes(svg_string=txt,width=3840,height=2160,skip_system_fonts=True)
original=Image.open(io.BytesIO(png(drawing))).convert('RGB')
u=h(original.tobytes())
assert u==json.loads(P('evidence/frames/sql-06.json').read_text())['raw'][n]
# Compare one print to the same print missing only this element.
ix=drawing.index(anchor+layer)+len(anchor)+layer.index(rim)
assert drawing[ix:ix+len(rim)]==rim
reduced=drawing[:ix]+drawing[ix+len(rim):]
altered=Image.open(io.BytesIO(png(reduced))).convert('RGB')
delta=np.any(np.asarray(original)!=np.asarray(altered),axis=2)
ys,xs=np.nonzero(delta)
box=[int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1)]
print('One rim',int(delta.sum()),box)
assert delta.sum()>14000 and box[0]>1920
shapes={'Rim':anchor+rim+'</g>','Wheels':''.join(piece[z] for z in (33,34,35,36))}
trace={}
for label,chunk in shapes.items():
 c=png(piece[-1000]+cam+chunk+'</g></svg>')
 file=P('evidence',label+'.png');file.write_bytes(c);trace[label]=h(c)
 if label=='Rim':
  mask=np.asarray(Image.open(io.BytesIO(c)).convert('RGBA'))[:,:,3]
  assert (mask[delta]>0).mean()>.99
assert '<circle' in macro
record=dict(frame=n,clock=n/24,source=h(src.read_bytes()),macro=macro,sql=rule,svg=rim,group=anchor,drawing=h(drawing.encode()),raw=u,offset=ix,removedBox=box,changedPixels=int(delta.sum()),isolated=trace)
P('evidence/Rim.json').write_text(json.dumps(record,indent=2)+'\n')

