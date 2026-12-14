"""Convert the same edit used by the printer into integer frame cues for C++."""
import json, re, sys
from pathlib import Path
data=json.loads(Path(sys.argv[1]).read_text())
frame=0
for key,index,length in data['takes']:
    assert re.fullmatch('[a-z0-9]+-[0-9]{2}',key)
    assert type(index)==type(length)==int and 0<=index<index+length<=144
    print(key,frame,index,length)
    frame+=length
assert frame==1920
