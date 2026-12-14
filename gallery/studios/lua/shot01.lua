-- 01 / The passage. A ray turns into a shoal before overtaking the camera.
local reef=require('reef')
local fish=require('shoal')
local scene={}
local skin,belly,iris,back,under,cliff,eyeMesh,nacre
local white=rgb(0xf8efe0,1.22)
local dark=rgb(0x15212c)
local pearlEye=rgb(0xdcc8a0)
local leading=rgb(0x304052)
local function seabed(x,z)
  return -3.7+.036*sin(3.9*x+.63*z)+.14*sin(z*.96+x*.6)+.62*noise(.54*x,.31*z,11,4)+.121*min(3,max(0,abs(x)-2))
end
function scene.prepare()
  reef.build()
  fish.build()
  skin=material{spec=.17,shine=.46,rough=.37,frequency=6,bump=.047,rim=.087,caustic=.88}
  local freckle=texture(512,256,function(u,v)
    local x=abs(2*u-1)
    local m=noise(x*35,v*24,785,2)
    local paint=smooth(.545,.31,x)*smooth(.63,.52,v)*smooth(.04,.15,v)
    local spots=paint*smooth(.66,.748,m)
    local lines=gauss((x-.106)*10)*gauss((v-.72)*6)*(.75+.25*sin(v*49+x*3))
    local c=1-.91*spots-.29*lines
    return c,c,c
  end)
  belly=material{spec=.068,rough=.25,frequency=6,back=.49,rim=.21,caustic=.6,texture=freckle}
  eyeMesh=mesh(44,12,function(u,v)
    local a=tau*u
    local k=.51+.32*sin(59*a+2*v)+.15*cos(37*a-3*v)
    local r=.014+.047*v
    local t=smooth(0,.38,v)*smooth(1,.81,v)*k+.032
    return r*sin(a),r*cos(a)*.92,.067-.022*v*v,t,.79*t,.39*t
  end,true)
  nacre=material{spec=.28,shine=.67,emit=.31,rim=.027}
  iris=material{spec=.26,shine=.83,mirror=.07}
  back=rgb(0x182634)
  under=rgb(0xe2dace,1.31)
  cliff=reef.floor(37,35,0,9,seabed,104)
end

-- Assemble the paired oscillating fins as a continuous foil from tip to tip.
local function manta(m,t,phase)
  local beat=t*2.45+phase
  local function surface(a,v,side)
    local w=abs(a)
    local root=smooth(.06,.24,w)
    local endcap=max(.0001,1-w)
    local wave=beat-1.63*w+.52*v*(1-w)
    local x=3.31*a*(1-.062*w*w*(1-cos(2*wave)))
    local leadingEdge=1.082-.06*gauss(a*11)-1.4*root*w^1.16-.14*w
    local trailingEdge=-1.42+.81*smooth(.0,.31,w)+.48*gauss((w-.46)*4.5)-.47*w
    local z=lerp(trailingEdge,leadingEdge,v)
    local tip=smooth(.82,1,w)
    z=lerp(z,-.46+.12*cos(wave),tip)
    local h=sin(pi*v)^.52
    local thickness=(.028+.273*gauss(w*4.15)+.073*(1-w)^2)*h
    local y=.88*sq(w)*sin(wave)+.44*w^3*sin(wave-.41)+.11*w-.13*w^2
           +(.081*sin(v*pi)*w-.097*cos(v*pi)*w)*(1-tip)+.075*gauss(w*4)
           +side*thickness*(1-.97*tip)
    return x,y,z
  end
  for side=-1,1,2 do
    local id=mesh(92,32,function(u,v)
      local a=2*u-1
      local x,y,z=surface(a,v,side)
      local w=abs(a)
      local noise1=noise(13*a,10*v,42,3)
      local white1=smooth(.18,.29,w)*smooth(.86,.5,w)*smooth(.44,.78,v)
      local band=gauss((v-.68+.43*w)*9)*smooth(.91,.67,w)*smooth(.08,.23,w)
      local tip=smooth(.88,.98,w)
      local boundary=smooth(.10,.015,v)
      local patch=gauss((w-.2-.115*(1-v))*22)*smooth(.56,.72,v)
      local fleck=smooth(.69,.79,noise(a*78,v*34,952,2))
      local c
      if side>0 then
        local pale=clamp(white1*.28+patch*.73+band*.17+.12*boundary+.34*fleck)
        c=hue(back,white,pale^1.8)
      else
        local swathe=smooth(.56,.97,w)+.64*boundary+.81*smooth(.89,.995,v)
        local mark=smooth(.69,.89,noise(a*24,v*14,744,2))*smooth(.71,.22,w)
        c=hue(under,back,clamp(swathe+mark))
      end
      local s=.83+.34*noise1
      return x,y,z,c[1]*s,c[2]*s,c[3]*s,1,u,v,side<0 and .07 or 0
    end)
    put(m,id,side>0 and skin or belly)
  end

  -- The cephalic lobes roll away from a wide filtering mouth.
  bead(m,skin,dark,0,.008,.85,.639,.249,.37,0,0,0,ball)
  bead(m,matte,rgb(0x07131f),0,.015,1.167,.488,.102,.074,0,0,0,ball)
  for side=-1,1,2 do
    local horn=mesh(15,26,function(u,v)
      local b=(u-.5)*(4.73-.55*v)
      local r=.118*(1-.94*v^3)
      local x=side*(.507+.132*v+.065*sin(pi*v)+r*cos(b))
      local y=.012-.14*v+.062*sin(v*pi)+r*1.35*sin(b)
      local z=.899+.686*v+.048*sq(2*u-1)*(1-v)
      local c=hue(dark,white,smooth(.48,.92,-sin(b)))
      return x,y,z,c[1],c[2],c[3]
    end)
    put(m,horn,skin)
    bead(m,skin,leading,.636*side,.03,.886,.109,.107,.124)
    local em=child(m,.697*side,.051,.924,side*1.08,.23,0)
    bead(em,iris,dark,0,0,0,.067,.063,.059)
    put(em,eyeMesh,nacre)
    bead(em,blackGlass,{.006,.011,.021},0,0,.05,.035,.028,.027)
    bead(em,gleam,{1.61,1.68,1.59},.016,.015,.073,.008,.006,.005,0,0,0,pearl)
    bead(em,gleam,{.37,.54,.58},-.013,-.019,.071,.004,.004,.003,0,0,0,pearl)
    for l=1,5 do
      local gill=tube(5,11,function(w)
        local u=side*(.056+.135*w)
        local p=.52+.073*l-.052*sin(w*pi)
        local x,y,z=surface(u,p,-1)
        return x,y-.004,z,.013*sqrt(sin(w*pi))
      end)
      put(m,gill,skin,dark)
    end
    local lip=tube(6,19,function(v)
      local r=sin(pi*v)^.54
      return (v-.5)*1.02,.006+side*.065*r^.46-.018,1.173+.067*r,.017*r
    end)
    put(m,lip,belly,side>0 and leading or white)
  end
  local tail=tube(8,36,function(u)
    return .34*u*u*sin(beat*.66-6*u),.055+.21*u*u*cos(beat*.67-4*u),-1.17-3.21*u,.067*(1-.94*u)^1.31
  end)
  put(m,tail,skin,back)
  local fin=mesh(10,6,function(u,v)
    return .015*sin(pi*u),.136+.361*sin(pi*u)*v,-.64-.73*u-.16*v
  end)
  put(m,fin,skin,dark)
end

local function trajectory(t,u)
  local x=-2.42+5.46*u+.31*u^3
  local z=6.26-8.45*u
  local y=.35-.42*sin(pi*u)+.88*u^4
  local yaw=pi-.53+.22*cos(1.48*pi*u)
  local pitch=.18*(u-.5)+.22*u^3
  local roll=.37*sin(1.68*pi*u+.13)
  return pose(x,y,z,yaw,pitch,roll)
end
function scene.camera(t,u)
  local p=trajectory(t,u)
  local x,y,z=p[4],p[8],p[12]
  return {eye={-.41+u*1.09,.37-.79*u,-4.71+.57*u},
    at={x*.65,y-.09,z+.65},roll=.071*sin(t*.79),fov=61+8*u,
    top={.055,.82,1.86},haze={.0006,.052,.17},sky=.87,density=.069,
    sun={.41,.61,.77},key={1.88,1.49,1.21},fill={.49,.46,.39},absorb={1.87,1.23,.89},
    shafts=1.14,breaks=.82,shaftTint={.156,.97,1.38},caustic=.79,causticSize=5.8,
    contrast=1.21,exposure=1.23,scatter=.28,grain=1.32,focus=10.8-8*u,lens=.009,
    shadowAt={x,-1,z},shadowWidth=14,bloom=.39,vignette=.56,shadows=960}
end
function scene.frame(t,u)
  fish.begin()
  put(nil,cliff,reef.sand,rgb(0xd4b87b))
  for s=-1,1,2 do
    reef.pinnacles(71+s,10,s*12,-6.7,16,2.31,8.7,7,rgb(0x234251))
    for i=1,6 do
      local x=s*(3.87+.71*sin(i*1.6+s*.41))
      local z=-.48+2.83*(i-1)+.57*s
      local y=seabed(x,z)
      local size=1.51+.46*sin(i*1.42+s*1.8)
      reef.mound(321*i+s,x,y,z,size,i<3 and 2 or (i<4 and 1 or 0))
    end
  end
  reef.pinnacles(428,14,0,-5.31,30,19,5,4,rgb(0x184454))
  local rand=rng(9358)
  for i=1,137 do
    local x,z=rand(-10,10),rand(1.6,23)
    local y=seabed(x,z)
    local s=rand(.081,.46)
    put(pose(x,y,z,x,0,.14,s*1.4,s*.73,s),reef.rocks[i%4+1],reef.stone,reef.stones[i%7+1])
  end
  reef.multi(reef.fans[1],pose(-2.27,-2.39,1.24,-.12,0,.34,1.54),reef.soft,rgb(0xff5c39,1.83))
  reef.multi(reef.fans[1],pose(4.78,-2.41,-.47,.22,-.12,-.31,1.62),reef.soft,rgb(0xff8539,1.59))
  fish.river(123,t,87,6,1.09,9,4.7,1.38,2.5,-1.49,.53,fish.silver,fish.gold)
  fish.river(884,t,63,-6,-1.54,2,3.48,.46,1.72,1.32,.327,fish.blue,fish.gold)
  local m=trajectory(t,u)
  manta(m,t,0)
  for i=1,3 do
    local x,y,z=transform(m,.19*i-.46,-.39-.072*cos(t*3+i),-.68*i+.48)
    fish.swim(x,y,z,pi-.52+.14*sin(t*1.9+i),.15*sin(t*1.38+i),.1,.52+.051*i,t*11+i,fish.blue)
  end
  lamp(m,1.46,-.74,1.61,3.22,{.56,.61,.52})
  particles(51,t,3100,0,1,4,17,9,16.3,{.73,1.02,1.09},.012)
  bubbles(312,t,90,pose(-3.72,-1.4,2),{.52,.84,1.08},.41,7.6,.15,.042)
end
return scene
