-- The letter has become a little paper yacht. Everything in the model uses
-- the length of the glass bottle as one unit, with the stopper on local +x.
local P={}
local F=require("forge")
local C=require("camera")
local track=require("dive")
local glass,wall,wide,base,neck,stringLoop,stopper,cord,linen,paper,seal,boat
local mint={.193,.982,.807}
local amber={1.77,.929,.269}
local white={1.111,.941,.661}
local shade={.81,.641,.447}
local red={.931,.007,.009}
local blue={.017,.107,.411}
local cork={1.147,.463,.119}
local warm={2.13,.77,.239}
local pi2=pi/2
local edge={.657,1.32,1.11}
local fillet,etching,threads

local function wave(f)
  local hit=max(0,(f-78)/24)
  local rebound=1-exp(-2.891*hit*hit/(.059+hit))
  local swing=rebound*(.77+.74*sin(hit*2.63)*exp(-.66*hit))
  return hit,rebound,swing
end

function P.location(f,c)
  local t=f/24
  local x,y,s,angle=track(min(f,47))
  local carry=smooth(35,74,f)
  local h,d,swing=wave(f)
  local tilt=(.309-.054*sin(2.47*t))-angle*pi/180-.163*carry
  local depth=3.764+1.37*smooth(6,51,f)+.331*smooth(50,103,f)
  local drift=.017*carry-.014*smooth(73,114,f)
  local cx=x+drift+.094*d+.041*h
  local cy=y+.071*carry-.183*d-.029*math.sin(h*3.09)
  -- At the instant we cross the foam the swimmer sees the same vessel as
  -- above the wave, through a thin layer of sparkling turquoise water.
  local uncovered=smooth(38,56,f)
  local ax=(.01313+.000291*(f-34))*s
  local ay=(-.00901-.000337*(f-34))*s
  cx=lerp(x+ax,cx,uncovered)
  cy=lerp(y+ay,cy,uncovered)
  tilt=lerp((20.106+.254*(f-34)-angle)*pi/180,tilt,uncovered)-1.013*swing
  local plane,width=C.project(c,cx,cy,depth)
  local L=lerp((.4297-.002036*(f-34))*s*width,1.234,smooth(38,52,f))
  local m=child(plane,0,0,0,.092*cos(t*1.21)-.081*d,.109*sin(t*2.14)+.47*swing,tilt,L)
  return m,L
end

local function plane(m,points,c,material)
  local shape=mesh(1,1,function(u,v,i,j)
    local p=points[1+i+2*j] or points[3]
    return p[1],p[2],p[3]
  end)
  put(m,shape,material or paper,c)
end

function P.build()
  F.init()
  glass=material{opacity=.999-1e-4,glass=.017,rim=1.37,shadow=0}
  wall=material{spec=.73,rim=.76,mirror=.31,opacity=.674,rough=.037,shine=.84,back=.391,emit=.22,shadow=0}
  stopper=material{rough=.84,bump=.67,frequency=1.13,spec=.093,emit=.364}
  cord=material{rough=.34,bump=.37,frequency=.81,back=.267,emit=.357}
  paper=material{spec=.043,rough=.191,bump=.071,back=.51,emit=.493,shadow=0}
  seal=material{spec=.19,rough=.26,bump=.143,back=.31,emit=.371}
  local profile={
    {-.499,.002},{-.496,.101},{-.491,.139},{-.486,.149},{-.479,.161},
    {-.469,.168},{-.448,.172},{-.412,.172},{-.131,.171},{.026,.171},{.056,.167},
    {.087,.161},{.117,.149},{.141,.136},{.167,.116},{.187,.097},{.207,.078},
    {.223,.069},{.251,.064},{.354,.063},{.371,.066},{.377,.078},{.391,.081},
    {.413,.081},{.423,.073},{.423,.056},{.413,.052}}
  wide=F.turn(107,profile)
  fillet=material{spec=.81,mirror=.177,opacity=.857,rough=.037,shine=.813,back=.513,emit=.857,shadow=0}
  etching={}
  for side=-1,1,2 do
    local g=mesh(6,#profile-1,function(u,v,i,j)
      local q=profile[j+1]
      local a=(u-.5)*.114-.39
      local w=(.81+.127*sin(17*v))*sin(pi*v)^.23
      return side*(q[2]+.002)*cos(a),q[1],(q[2]+.002)*sin(a),w,w,w,.87*(1-(2*u-1)^2)
    end)
    etching[#etching+1]=g
  end
  threads={}
  for j=1,3 do
    local twist=tube(7,199,function(v)
      local a=tau*v
      local b=2*pi*j/3+tau*19*v
      local r=.067+.005*cos(b)
      local shade=.737+.31*cos(b)
      return r*cos(a),.005*sin(b),r*sin(a),.0067,shade,shade,shade
    end)
    threads[j]=twist
  end
  base=ring(69,9,.154,.012)
  neck=ring(59,10,.073,.0081)
  stringLoop=ring(63,9,.068,.008,function(x,y,z,a,b)
    local s=.93+.134*sin(29*a+b)
    return x,y+.002*cos(17*a+b),z,s,s,s
  end)
  boat=F.turn(19,{{-.48,.014},{-.44,.951},{-.38,1},{.429,.982},{.51,.841},{.52,.01}})
end

local function letter(m,t)
  local p=child(m,-.143,-.024,.001,.084*sin(t*1.9),-.061,.009)
  local mast=child(p,.006,.045,.008,0,0,.021)
  put(child(mast,0,.001,0,0,0,0,.0047,.221,.0047),F.compact,cord,cork)
  local streamer=mesh(14,4,function(u,v)
    local a=v-.5
    local q=.67+.29*sin(pi*u)
    return .002+.097*u,.11+.046*(1-u)*a+.004*sin(6*u)+.002,.011*sin(7*u),q,q,q
  end)
  put(mast,streamer,paper,red)
  plane(p,{{-.239,-.029,.014},{0,-.036,-.028},{.001,.139,.001}},
    white)
  plane(p,{{.011,-.036,-.026},{.222,-.029,.014},{.012,.126,-.004}},
    shade)
  plane(p,{{-.001,-.026,-.031},{.137,-.033,-.029},{.011,.114,-.01}},
    white)
  local A,B={-.278,-.011,-.031},{.261,-.012,-.031}
  local D,E={-.163,-.099,-.031},{.167,-.104,-.031}
  plane(p,{A,B,D,E},shade)
  plane(p,{{-.278,-.011,-.032},{.159,-.103,-.034},{-.133,-.073,-.043}},white)
  plane(p,{{-.167,-.099,-.036},{.261,-.012,-.036},{.09,-.039,-.059}},white)
  plane(p,{{-.091,-.092,-.049},{.131,-.101,-.041},{.006,.031,-.069}},
    white)
  for i=0,13 do
    local a=-.24+i*.035
    local x0,x1=a-.003,a+.017
    local y0,y1=-.017,-.033
    plane(p,{{x0,y0,-.055},{x1,y0,-.055},{x0+.011,y1,-.056},{x1+.011,y1,-.056}},i%2==0 and red or blue)
  end
  bead(p,seal,red,0,-.014,-.082,.037,.034,.009,0,0,0,orb)
  bead(p,seal,red,0,-.014,-.091,.029,.026,.004,0,0,0,orb)
end
function P.draw(m,L,f)
  local t=f/24
  local g=child(m,0,0,0,0,0,-pi2)
  put(g,wide,glass,mint)
  for j,k in ipairs(etching) do
    put(g,k,fillet,j==1 and {2.01,2.267,2.191} or edge)
  end
  put(child(g,0,-.479,0),base,wall,edge)
  put(child(g,0,-.448,0,0,0,0,1.081,.437,1.081),base,wall,mint)
  for j=0,1 do
    put(child(g,0,.381+j*.029,0),neck,wall,edge)
    local loop=child(g,0,.269+j*.023,0,0,.021,.031)
    put(loop,stringLoop,cord,amber)
    for _,thread in ipairs(threads) do put(loop,thread,cord,amber) end
  end
  local stopperShape=child(g,0,.441,0,0,0,0,.056,.123,.056)
  put(stopperShape,boat,stopper,cork)
  put(child(g,0,.494,0,0,0,0,.052,.012,.052),F.compact,stopper,amber)
  local tie=tube(6,24,function(v)
    return .016+.076*v,.278+.013*sin(6*v)-.077*v^2,-.062-.034*v,.005
  end)
  put(g,tie,cord,amber)
  bead(g,cord,amber,.014,.277,-.079,.023,.019,.019,.37,-.53,.37,pearl)
  for side=-1,1,2 do
    local bow=tube(8,31,function(v)
      return .014+side*.041*sin(pi*v),.277+.023*sin(tau*v),-.08-.016*sin(pi*v),.0057
    end)
    put(g,bow,cord,amber)
  end
  for side=-1,1,2 do
    local shine=tube(7,42,function(v)
      local l=sin(v*pi)^.61
      return side*(.132+.0015*sin(12*v+t)),-.478+.536*v,-.108,.0061*l+.0012
    end)
    put(g,shine,wall,{.861,1.37,1.24})
  end
  letter(m,t)
  local pulse=.31+.27*sin(3.47*t)^4+.78*gauss((f-79)*.319)
  point(m,-.461,.139,-.118,L*.137,{1.24,1.61,1.26},pulse,3,18)
  point(m,.391,.067,-.068,L*.097,{.74,1.41,1.26},.61*pulse,3,9)
  lamp(m,-.144,.073,-.151,L*.417,tint(warm,.37))
end
return P
