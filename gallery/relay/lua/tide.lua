-- Cinnabar, two bars for a flooded reed and a forest of suckers.
local mode=...
if mode~="music" and mode~="world" and mode~="note" then
  io.stderr:write("usage: ./play music|world|note\n")
  os.exit(2)
end
sr=48000
samples=sr*8
tau=2*math.pi
sin,cos,sqrt,abs,exp,min,max=math.sin,math.cos,math.sqrt,math.abs,math.exp,math.min,math.max
floor=math.floor
function ease(t)
  if t<=0 then return 0 end
  if t>=1 then return 1 end
  return t*t*(3-2*t)
end
function ramp(a,b,t) return ease((t-a)/(b-a)) end
function gaussian(t) return exp(-t*t) end
function rng(seed)
  local x=seed
  return function(a,b)
    x=(1664525*x+1013904223)&0xffffffff
    local u=x*2.3283064365386963e-10
    if a==nil then return 2*u-1 end
    return a+u*(b-a)
  end
end
-- Two-pole resonators for coloured turbulence. Constant peak gain for a sinusoid.
function resonator(hz,width)
  local r=exp(-math.pi*width/sr)
  local a,b=2*r*cos(tau*hz/sr),r*r
  local u,v,last,before=0,0,0,0
  local norm=(1-b)*.5
  return function(x)
    local y=(x-before)*norm+a*u-b*v
    before,last,v,u=last,x,u,y
    return y
  end
end
function curve(hz)
  local alpha=1-exp(-tau*hz/sr)
  local y=0
  return function(x)
    y=y+alpha*(x-y)
    return y
  end
end

left,right={},{}
for i=1,samples do left[i],right[i]=0,0 end
function pan(p)
  return sqrt(.5-.5*p),sqrt(.5+.5*p)
end
function sample(t)
  return floor(t*sr+.5)+1
end
if mode=="world" then require("world")() else require("reed")(mode=="note") end

-- The high-pass sits comfortably below the instrument and removes static pressure.
-- A weighted final correction leaves digital silence at the boundaries and in rests.
local function finish(buffer)
  local slow=curve(20)
  local offset,weight=0,0
  local edge=(mode=="world" and .09 or .013)*sr
  for i=1,samples do
    local x=buffer[i]
    local e=ramp(1,edge,i)*ramp(samples,samples-.21*sr,i)
    local z=e*(x-slow(x))
    assert(z==z and abs(z)<1e6)
    buffer[i]=z
    offset=offset+z
    weight=weight+z*z
  end
  local peak=0
  local bias=offset/max(1e-15,weight)
  for i=1,samples do
    local x=buffer[i]
    local y=x-bias*x*x
    peak=max(peak,abs(y))
    buffer[i]=y
  end
  return peak
end
local peak=max(finish(left),finish(right))
local gain=(mode=="world" and .704 or .729)*32767/peak
assert(peak>.001)
local pack=string.pack
local chunk={}
for i=1,samples do
  local l,r=floor(.5+left[i]*gain),floor(.5+right[i]*gain)
  chunk[#chunk+1]=pack("<i2i2",l,r)
  if #chunk==4096 then io.write(table.concat(chunk));chunk={} end
end
io.write(table.concat(chunk))
