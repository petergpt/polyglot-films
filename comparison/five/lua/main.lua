-- The shot clock and output protocol are independent of the films.
package.cpath="./.work/?.so"
package.path="./?.lua"
local scene,width,height,first,count,total=table.unpack(arg)
scene,width,height,first,count,total=tonumber(scene),tonumber(width),tonumber(height),tonumber(first),tonumber(count),tonumber(total)
assert(width>1 and height>1 and count>=0 and first>=0 and first+count<=total and total>0)
require("palette")
local shot=require(({"courser","matinee","rain","offshore","court"})[scene])
W,H=width,height
for frame=first,first+count-1 do
    g.begin(W,H,1920,1080)
    local grain=shot(6*frame/total)
    g.output(grain or 3)
    collectgarbage("collect")
end
