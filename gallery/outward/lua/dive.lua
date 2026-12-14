-- Projection of the world above the water. The apparent horizon is unchanged
-- until the lip of the wave has cleared the edges of the incoming frame.
local function curve(a,b,x)
  local t=math.min(1,math.max(0,(x-a)/(b-a)))
  return t*t*(3-2*t)
end
return function(f)
  local t=curve(10,44,f)
  local d=curve(10,42,f)
  local s=1-.567*t
  local x=.5+.127*d
  local y=.5-.124*d+.023*curve(32,49,f)
  local a=-2.61*d+4.41*curve(27,47,f)
  return x,y,s,a
end
