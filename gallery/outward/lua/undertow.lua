local W,H,first,count=...
require("water")
local camera=require("camera")
local meniscus=require("meniscus")
commons()
local P=require("post")
P.build()
local S=require("seal")
S.build(W)
local forest=require("forest")
forest.build()
local spindrift=require("spindrift")
D.keep()
for f=first,first+count-1 do
  if f==0 then D.clear() else
    local c=camera.scene(f)
    D.begin(c)
    local m,L=P.location(f,c)
    P.draw(m,L,f)
    local head=S.draw(f)
    forest.draw(f)
    spindrift(f)
    D.finish(meniscus(f,W,c))
  end
end
