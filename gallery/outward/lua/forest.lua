-- Giant kelp. Blades grow in a helix around each moving stipe. Their
-- corrugations run along the margin and a pale gas float lifts each base.
local F={}
local blade,slender,stem,float,shade,schools
local leaves={}
local stipes={}
local umber={.254,.137,.021}
local ochre={.633,.362,.051}
local dark={.089,.111,.027}
local olive={.314,.367,.049}
local brass={.891,.686,.161}
local mint={.831,1.481,1.033}

local function bladeMesh(n,k,random)
  local turn=random(-1.67,1.67)
  local swing=random(-.31,.31)
  local sag=random(.149,.491)
  local crimp=random(7.63,15.1)
  local omega=random(tau)
  local bend=random(-.319,.319)
  local tint=random(.663,1.19)
  return mesh(n,k,function(u,v)
    local a=(u-.5)*2
    local edge=abs(a)
    local r=.014+sin(v*pi)^.614*(1-.437*v)
    local w=(.084+.031*sin(omega))*r
    local ridge=sin(omega+v*crimp*pi+.83*a)
    local rib=.194*exp(-47*a*a)
    local riblets=sin(v*71-edge*4.31+omega)
    local h=w*a*(1+edge^2*(.179*ridge+.071*riblets))
    local z=w*(.791*edge^2*ridge+.137*riblets+rib)-.041*r
    local t=v*turn+.27*sin(omega+5.81*v)
    local x=v*v*swing+h*cos(t)-z*sin(t)+.031*r*sin(omega+13*v)
    local y=v-sag*v^3
    local d=v*v*bend+h*sin(t)+z*cos(t)+.031*r*sin(omega+7.73*v)
    local f=tint*(.51+.429*v+.223*edge+.411*edge^6+.61*rib+.057*ridge+.099*riblets)
    return x,y,d,f,f*(1.23-.293*v),f*(.967-.21*v)
  end)
end
function F.build()
  local random=rng(8513)
  blade=material{spec=.093,rim=.067,shine=.51,rough=.41,frequency=1.43,bump=.121,back=.517,caustic=.746,shadow=0,wrap=.09}
  slender=material{spec=.039,rim=.031,shine=.51,back=.271,caustic=.37,shadow=0}
  stem=material{spec=.067,rim=.059,rough=.191,bump=.097,back=.24,caustic=.42,shadow=0}
  float=material{spec=.21,rough=.29,bump=.16,shine=.69,rim=.193,back=.37,caustic=.67,shadow=0}
  for j=1,21 do
    local n,k=3,12
    if j<=7 then n,k=10,41 elseif j<=14 then n,k=6,23 end
    leaves[j]=bladeMesh(n,k,random)
  end
  -- A scalloped valley of open water, with crooked pillars on either side.
  local function add(x,z,yTop,size,amp,drift,level)
    local p={x=x,z=z,y=yTop,l=size,a=amp,drift=drift,
      phase=random(tau),angle=random(tau),bend=random(.57,1.1),level=level,items={}}
    local tone=hue(dark,olive,random(.097,.971))
    local y=yTop
    local step=size*random(.134,.206)
    while y> -3.97-z*.14 do
      local climb=(yTop-y)/size
      local warmth=clamp(.61-climb*.091+random(-.251,.197))
      local c=hue(tone,random()<.61 and ochre or brass,warmth)
      local k=random(.741,1.27)*(.673+.461*smooth(0,.87,climb))
      local gain=level==1 and .57 or (level==2 and .69 or .38)
      local g={y=y,k=k*size,width=random(.67,1.474),phase=random(tau),tone=tint(c,gain),tilt=random(.327,1.034),blade=leaves[7*(level-1)+1+floor(random(7))]}
      table.insert(p.items,g)
      y=y-step*random(.671,1.37)
    end
    table.insert(stipes,p)
  end
  for i=1,29 do
    local z=random(9.1,22)
    local x=random(-.643,.691)*(z+5)
    local slope=abs(x)/(z+5)
    add(x,z,random(-4.1,-1.53)+slope^2*19,random(1.043,1.941),random(.241,.67),random(-.63,.97),3)
  end
  for side=-1,1,2 do
    for i=1,13 do
      local z=random(2.7,10.71)
      local x=random(.351,.692)*(z+5)*side
      local yTop=random(-2.617,3.47)
      if i<5 then yTop=yTop+2.17 end
      add(x,z,yTop,random(.861,1.41),random(.21,.73),random(-.931,.941),3)
    end
  end
  add(-3.53,.49,1.83,1.21,.417,.914,2)
  add(-2.87,1.11,1.1,1.47,.291,-.314,2)
  add(-5.33,2.49,3.45,1.163,.511,.711,2)
  add(-2.86,-.63,.33,.776,.417,.673,1)
  add(-2.18,-2.14,-.412,.79,.277,-.393,1)
  add(-2.37,-2.66,.79,.913,.271,.13,1)
  add(5.041,3.41,3.45,1.34,.517,-1.47,2)
  add(4.33,2.93,2.77,.963,.173,-.83,2)
  add(3.57,.633,.69,1.19,.243,-.751,2)
  add(3.37,-.533,.833,.961,.257,.437,1)
  add(3.19,-1.21,1.331,1.034,.137,-.36,1)
  add(2.27,-2.261,-.963,.979,.351,-.311,1)
end

local function sway(p,t,y)
  local a=p.phase+y*p.bend
  local q=.797*t+a
  local x=p.x+p.a*(.611*sin(a*1.11)+.33*sin(q)+.23*cos(a*2.49-.391*t))+
    p.drift*smooth(-3.61,p.y,y)
  local z=p.z+.483*p.a*sin(q-.71)+.117*sin(a*2.07)+.037*y
  return x,z
end
local function plant(p,t)
  local big=p.level==1
  local middle=p.level==2
  local radius=p.l*(big and .0131 or .0091)
  local rope=tube(big and 7 or 5,big and 49 or 31,function(v)
    local y=lerp(-4.43-p.z*.14,p.y,v)
    local x,z=sway(p,t,y)
    return x,y,z,radius*(1.304-.677*v)
  end)
  put(nil,rope,stem,umber)
  for j,g in ipairs(p.items) do
    local x,z=sway(p,t,g.y)
    local t0=.93*t+g.phase
    local yaw=p.angle+2.431*j+.277*sin(t0+.613*g.y)
    local pitch=.314*sin(t0*.613+.67*g.y)
    local tilt=.073+g.tilt*(.31+.83*smooth(1,6,j))+.231*cos(.793*t+.91*g.y)
    local scale=g.k
    local m=pose(x,g.y,z,yaw,pitch,-tilt)
    local k=(big or middle) and .087 or .013
    put(child(m,0,k*scale,0,0,0,0,g.width*scale,scale,scale),g.blade,big and blade or slender,g.tone)
    if big or middle then
      local r=scale*(big and .0261 or .023)
      bead(m,float,ochre,0,.051*scale,0,r,.061*scale,r,0,0,0,big and pearl or grainOrb)
    end
  end
end
function F.draw(f)
  local t=f/24
  for _,p in ipairs(stipes) do plant(p,t) end
  particles(7837,t,1281,-.91,-.31,1.379,13,8,10.63,mint,.0091,.447)
  particles(2261,t,386,-1.04,-.97,-2.881,8.7,6.3,3.47,{.614,.696,.541},.0071,.693)
end
return F
