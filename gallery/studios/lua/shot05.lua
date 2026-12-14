-- 05 / Meridian. Sky charts are kept at the bottom of the sea.
local R=require('reef')
local S=require('shoal')
local F=require('forge')
local scene={}
local shaft,capital,band,stone,bronze,enamel,paving,glaze,block,gear,rim,edge,crown,solar
local ochre=rgb(0xeea958,1.45)
local brass=rgb(0xfbc264,1.44)
local dark=rgb(0x253936)
local jasper=rgb(0x66a7a1)
local marble=rgb(0xa49c79)
local relief=rgb(0x537a65)
local signal={1.61,.444,.026}
function scene.prepare()
  R.build()
  F.init()
  S.build()
  local weathered=texture(288,384,function(u,v)
    local patina=noise(cos(tau*u)*3,sin(tau*u)*3,v*11,5)
    local speckle=noise(u*69,v*119,22,3)
    local c=.21+1.02*smooth(.29,.69,patina)+.22*speckle
    local green=smooth(.39,.31,patina)
    return c,c+.27*green,c+.17*green
  end)
  stone=material{texture=weathered,spec=.041,rough=.67,bump=.42,rim=.019,ambient=.78,frequency=6}
  bronze=material{spec=.71,shine=.37,mirror=.34,caustic=.79,rough=.42,bump=.16,rim=.15,emit=.11}
  enamel=material{spec=.34,shine=.71,rim=.21,mirror=.32,rough=.19,bump=.041}
  glaze=material{spec=.34,shine=.58,mirror=.21,rough=.48,bump=.22,rim=.071}
  solar=material{spec=.68,mirror=.13,rim=.17,shine=.61,rough=.17,emit=.19}
  block=material{rough=.51,bump=.43,frequency=3.73,spec=.059,rim=.018}
  shaft=F.turn(64,{{0,.6},{.079,.676},{.16,.676},{.276,.54},{.51,.499},{.82,.47},{1.28,.46},{2.43,.451},{3.7,.428},{4.66,.41},{5.08,.437},{5.23,.47},{5.28,.51}},function(a,r,y,c,u,v)
    local s=r+.024*sin(16*a)^2+.009*sin(5*a+4*v)
    local q=.71+.29*sin(a*16)^2
    return s*cos(a),y,s*sin(a),q,q,q
  end)
  capital=F.turn(40,{{0,.385},{.08,.56},{.19,.51},{.29,.645},{.46,.777},{.54,.7},{.6,.71},{.64,.84},{.78,.84},{.79,.09}})
  band=F.turn(48,{{0,.96},{.22,1.01},{.34,.92},{.51,1.03},{.77,.91},{1,.983}})
  rim=F.turn(108,{{-.05,.951},{-.06,.962},{-.057,.988},{-.034,1},{.034,1},{.053,.987},{.053,.952},{.041,.946},{-.05,.951}})
  edge=ring(96,7,1,.009)
  gear=mesh(144,5,function(u,v,i,j)
    local a=tau*u
    local y=({-.04,-.04,-.03,.03,.04,.04})[j+1]
    local r=({.925,.973,1,1,.973,.925})[j+1]*(i%4<2 and 1.04 or 1)
    return r*cos(a),y,r*sin(a)
  end,true)
  crown=F.turn(80,{{0,.89},{.144,.92},{.19,.62},{.41,.55},{.49,.43},{.62,.312},{.73,.23},{.86,.21},{1,.29}})
  paving=mesh(99,114,function(u,v)
    local x,z=(u-.5)*41,(v-.5)*43+5
    local y=-.347+.18*sin(x*.71+z*.55)+.24*noise(x*.9,z*.9,506,4)
    return x,y,z
  end)
end

local function pillar(x,y,z,index,scale,tilt)
  local m=pose(x,y,z,.19*index,tilt*.44,tilt,scale)
  put(m,shaft,stone,marble)
  put(child(m,0,5.23,0),capital,stone,marble)
  put(child(m,0,.202,0,0,0,0,.756,.121,.756),band,bronze,relief)
  put(child(m,0,.822,0,0,0,0,.532,.161,.532),band,bronze,ochre)
  put(child(m,0,5.03,0,0,0,0,.501,.225,.501),band,bronze,ochre)
  put(child(m,0,5.74,0,0,0,0,.753,.122,.753),band,bronze,relief)
  put(child(m,0,.027,0,0,0,0,.862,.39,.862),F.tile,stone,marble)
  put(child(m,0,6.065,0,0,0,0,.861,.22,.861),F.tile,stone,marble)
  for j=1,4 do
    local h=1.11+j*.82
    put(child(m,0,h,0,0,0,0,.516-.011*j,.81,.516-.011*j),edge,bronze,relief)
  end
  for k=1,9 do
    local a=tau*k/9
    local p=child(m,.556*sin(a),5.446,.556*cos(a),a,.44,0,.086,.23,.141)
    put(p,grainOrb,bronze,relief)
  end
end

local function rotunda()
  put(nil,paving,R.sand,rgb(0x73644a))
  for s=-1,1,2 do
    for i=1,7 do
      local m=pose(4.37*s,0,-10.45+i*3.89)
      local z=m[12]
      pillar(m[4],-.075,z,0,1,(i==5 and s==1) and .36 or .0)
      if i~=5 then
        put(pose(m[4],6.46,z,0,0,0,.72,.79,2.07),F.tile,stone,marble)
        put(pose(m[4],6.93,z,0,0,0,.81,.12,2.09),F.tile,bronze,relief)
      end
    end
  end
  for s=-1,1,2 do
    for j=1,6 do
      local z=-9.12+j*3.37
      local x=s*(4.02+.39*cos(j))
      put(pose(x,5.99,z,j,.28,.12,.69,.25,.54),R.plate,R.living,R.foliage[1+j])
      if j%2==0 then
        R.multi(R.fans[2],pose(x,.25,z,.27*s,.09,.17*s,1.63),R.soft,R.foliage[1+j])
      end
    end
  end
  for k=1,9 do
    local a=(k-5)*.297
    pillar(9.35*sin(a),-.01,10.6*cos(a),k,.84,.043*sin(k))
  end
  for k=0,4 do
    put(pose(0,k*.127,0,0,0,0,3.74-.29*k,.17,3.74-.29*k),F.disc,block,marble)
    put(pose(0,k*.127+.082,0,0,0,0,3.62-.29*k,.79,3.62-.29*k),edge,bronze,ochre)
  end
  put(pose(0,.57,0,0,0,0,1.48,.41,1.48),crown,stone,relief)
  for j=1,18 do
    local p=pose(0,.6,0,tau*j/18)
    put(child(p,0,0,1.81,0,0,0,.063,.03,.54),F.tile,bronze,ochre)
  end
  local rand=rng(399)
  for k=1,90 do
    local x,z=rand(-8,8),rand(-8,13)
    if x*x+z*z>14 then
      local s=rand(.14,.86)
      put(pose(x,-.06,z,rand(tau),rand(-.24,.11),rand(-.29,.19),s,s*.61,s*.82),R.rocks[k%4+1],R.stone,R.stones[k%7+1])
    end
  end
  for k=1,8 do
    local side=k%2==1 and -1 or 1
    R.mound(81*k,side*(3.98+.52*sin(k)),.021,-6.6+3.6*floor((k-1)/2),.94+.27*cos(k),k<=4 and 1 or 0)
  end
  for k=1,4 do
    local side=k%2==1 and -1 or 1
    R.multi(R.fans[2],pose(side*(3.4+.48*sin(k)),.26,-5.71+3.66*floor((k-1)/2),.32,.14,.24*side,1.07),R.soft,rgb(0xc34f44))
  end
end

local function armillary(t,u)
  local unlock=smooth(.15,.57,u)
  local flare=gauss((u-.64)*7.9)
  local glow=smooth(.39,.62,u)
  local p=pose(0,3.24+.163*unlock+.086*sin(3*t),0,.11*t,0,.062*cos(t))
  local radiance={.091+2.06*glow+2.81*flare,.217+.75*glow+1.42*flare,.281+.16*glow+.49*flare}
  local radius=.33+.051*glow+.069*flare
  bead(p,solar,radiance,0,0,0,radius,radius,radius,t*.36,0,0,ball)
  for k=1,5 do
    local r=2.13-.292*(k-1)
    local m=child(p,0,0,0,
      .19*k+.11*t+unlock*(k-3)*.49,
      1.04+.17*k+unlock*(k-3)*.58+.21*sin(t+k)+.23*smooth(.77,1,u)*k,
      .14*(k-3)+.28*t*(k%2==1 and -1 or 1))
    local spun=child(m,0,0,0,t*(.3+k*.073)*(k%2==1 and 1 or -1),0,0,r,r,r)
    put(spun,k%2==1 and rim or gear,bronze,k%2==1 and brass or ochre)
    for side=-1,1,2 do
      put(child(spun,0,.058*side,0,0,0,0,.984,1,.984),edge,glaze,jasper)
    end
    for j=1,48 do
      local a=tau*j/48
      local w=j%4==0 and .091 or .055
      local g=child(spun,sin(a)*1.003,0,cos(a)*1.003,a,0,0,.009,w,.004)
      put(g,F.tile,glaze,relief)
    end
    for j=1,24 do
      local a=tau*j/24
      local x,z=sin(a),cos(a)
      local scale=j%6==0 and .072 or .026
      local stone=j%6==0 and hue(jasper,signal,glow) or ochre
      bead(spun,j%6==0 and solar or bronze,stone,x,0,z,scale,scale,scale,a,t,0,pearl)
      if j%6==0 and glow>0 then point(spun,x,0,z,.19,signal,.71*glow,3,13) end
    end
  end
  local energy=glow+flare
  lamp(p,0,0,0,6.1,tint(signal,.53+2.62*energy))
  lamp(p,.72,.65,-2.24,6.6,tint(brass,1.14+energy))
  point(p,0,0,0,1.16,signal,.24+energy*.79,3,7)
  local random=rng(177)
  for i=1,333 do
    local a=random(tau)+t*1.24
    local r=random(1.77,2.38)
    local h=random(-1,1)
    local e=r*sqrt(1-h*h)
    local push=1+smooth(.53,.89,u)*random(.32,1.6)
    local x,z=e*cos(a),e*sin(a)
    point(p,x*push,h*r*push,z*push,random(.006,.028),signal,random(.4,1.61)*energy,0,2.2)
  end
end

function scene.camera(t,u)
  return {eye={-2.46+4.03*u,1.29+1.72*u+.26*sin(pi*u),-13.04+6.96*u},
    at={.13*sin(2*u),3.01+.32*u,0},fov=65+6.3*u,roll=-.051+.073*u,
    haze={.002,.082,.17},top={.113,.79,1.13},sky=.72,
    density=.064,sun={.58,.92,.32},key={1.39,1.39,1.03},fill={.28,.42,.36},
    absorb={1.97,1.09,.91},shafts=1.12,breaks=1.37,shaftTint={.18,.85,.95},
    caustic=.61,causticSize=7.31,contrast=1.24,exposure=1.15,scatter=.34,
    grain=1.1,focus=13.4-7*u,lens=.006,shadows=984,shadowAt={0,2.61,0},shadowWidth=16,
    bloom=.34,vignette=.61}
end
function scene.frame(t,u)
  rotunda()
  armillary(t,u)
  S.begin()
  S.river(23,t,76,-5.81,4.24,3.7,4.35,1.17,1.6,1.82,.52,S.silver,S.gold)
  S.river(38,t,34,4.39,1.24,-3.71,3.41,.24,.41,-1.83,.327,S.blue,S.gold)
  particles(532,t,3470,0,3.19,-1.32,13,9.8,21,{.94,1.34,.98},.017)
  bubbles(18,t,88,pose(-2.13,.27,.34),{.72,.91,.74},.36,7.44,.21,.042)
  bubbles(19,t,63,pose(3.21,.17,-3.71),{.99,1.42,1.19},.32,8.02,.17,.059)
end
return scene
