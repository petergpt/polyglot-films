local id,w,h,first,count,total=...
require('water')
local scene=assert(loadfile(('shot%02d.lua'):format(id)))()
commons()
scene.prepare()
D.keep()
for k=first,first+count-1 do
  local u=k/math.max(1,total-1)
  local t=u*6
  local env=scene.camera(t,u)
  env.time=env.time or t
  D.begin(env)
  scene.frame(t,u)
  D.finish()
  collectgarbage("step",500)
end
