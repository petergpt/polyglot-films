-- 03 / The anemone's door. Two cinnamon anemonefish trade hiding places.
local scene={}
local coat,fin,polyp,stem,eye,iris,school
local vermilion={1.44,.123,.013}
local tangerine={1.51,.368,.019}
local cream={1.34,1.49,1.57}
local ink={.009,.007,.015}
local goldRing={1.01,.291,.001}
local base={.018,.046,.075}
local function silhouette(v)
  return (.4+.81*v)*max(.00001,sin(pi*v))^.61+.195*(1-v)^4
end
local function waves(u,v)
  local scx,scy=26*u,43*v
  local frac=scy%1
  local scallop=gauss((frac-(.57+.25*cos(tau*(scx+.5*floor(scy)))))*8)
  return scallop
end
function scene.prepare()
  local scales=texture(256,384,function(u,v)
    local a=u*tau
    local y=sin(a)
    local g=noise(u*43,v*46,13,2)
    local scale=waves(u,v)*smooth(.06,.33,v)*smooth(.89,.74,v)
    local body=hue({.27,.012,.018},vermilion,.91*smooth(.22,.85,v)+.48*smooth(.47,.02,v))
    local belly=smooth(.23,-.96,y)
    body=hue(body,tangerine,.47*belly+.36*smooth(.69,.96,v))
    local stripe=abs(v-(.719-.041*y+.022*sin(y*3)))
    local bd=smooth(.071,.057,stripe)
    local white=smooth(.055,.043,stripe)
    body=hue(hue(body,ink,.88*bd),cream,white)
    local arc=gauss((v-.812+.059*abs(y-.05))*123)
    local shade=(.68+.26*g+.35*belly+.37*scale)*(1-.24*arc)
    return body[1]*shade,body[2]*shade,body[3]*shade
  end)
  coat=material{texture=scales,spec=.132,rough=.172,frequency=3,shine=.59,rim=.092,emit=.185}
  fin=material{spec=.077,rim=.071,back=.52,shine=.4,emit=.21}
  polyp=material{spec=.19,shine=.76,rough=.11,back=.48,rim=.15,wrap=.29,ambient=.81}
  stem=material{spec=.054,rim=.027,shadow=0,rough=.22}
  eye=material{mirror=.44,shine=.82,spec=.54,rim=.012}
  iris=mesh(56,7,function(u,v)
    local a=u*tau
    local r=.033+.024*v
    local light=(.6+.32*sin(a*37+.46*v)+.09*cos(7*a))*(.61+.39*cos(a+1.2))
    local b=smooth(.98,.68,v)*smooth(.01,.24,v)
    return r*cos(a),r*sin(a),.046-.015*v,
      .91*light*b+.015,.47*light*b+.01,.035*light*b+.006,1,u,v,.57
  end,true)
end

local function fish(m,t,k,bodyTint)
  local speed=13.8+k
  local beat=t*speed+4*k
  local function flex(v)
    return .11*(1-v)^2.03*sin(beat-4*v)
  end
  local function shape(v)
    return -.416+.877*v,-.027*(1-v)+.016*sin(v*pi)
  end
  local body=mesh(45,60,function(u,v)
    local a=tau*u
    local r=silhouette(v)
    local z,y=shape(v)
    local x=flex(v)+r*cos(a)*.127
    local h=y+r*sin(a)*.262
    return x,h,z+.018*cos(2*a)*v^9,1,1,1,1,u,v
  end,true)
  put(m,body,coat,bodyTint)
  local tail=mesh(14,24,function(w,u)
    local v=2*u-1
    local z=-.412-(.266-.054*abs(v)^3)*w
    local h=-.027+v*(.043+.141*w^.66)
    local x=flex(0)+w*.12*sin(beat+.89)+.007*cos(21*u*pi)*w
    local edge=smooth(.76,.96,w)+smooth(.88,1,abs(v))
    local c=hue(hue(vermilion,tangerine,w),ink,clamp(edge)*.88)
    local q=.64+.36*abs(sin(11*u*pi))
    return x,h,z,c[1]*q,c[2]*q,c[3]*q
  end)
  put(m,tail,fin,bodyTint)
  for s=-1,1,2 do
    local border=mesh(54,8,function(u,w)
      local v=.13+(s==1 and .67 or .406)*u
      local z,y=shape(v)
      local spines=.85+.15*cos(24*u*pi)^2
      local h=(s==1 and .093 or .074)*(1+.21*sin(3*pi*u))*sin(pi*u)^.54
      local q=y+s*(.248*silhouette(v)+w*h*spines)
      local c=hue(vermilion,ink,smooth(.43,.89,w)*.94)
      local b=.69+.31*spines
      return flex(v)+.019*w*sin(beat-v*8),q,z-.085*w,c[1]*b,c[2]*b,c[3]*b
    end)
    put(m,border,fin,bodyTint)
    local fan=mesh(16,19,function(u,w)
      local a=lerp(-.69,.67,u)
      local reach=w*(.207+.067*sin(u*pi))
      local flap=.6+.37*sin(beat*.76+1.73*s)
      local x=s*(.107+reach*sin(flap))
      local y=-.02+reach*sin(a-.24)
      local z=.14-reach*cos(a)*cos(flap)
      local c=hue(tangerine,vermilion,u*.42)
      local r=(.55+.43*sin(u*8*pi)^2)*(1-.76*smooth(.81,.97,w))
      return x,y,z,c[1]*r,c[2]*r,c[3]*r
    end)
    put(m,fan,fin,bodyTint)
    local em=child(m,s*.084,.064,.302,1.13*s,.23,0,.814)
    bead(em,eye,ink,0,0,.002,.067,.067,.043)
    put(em,iris,matte)
    bead(em,eye,ink,.002,.001,.035,.036,.036,.018)
    bead(em,gleam,{1.46,1.55,1.89},.013,.017,.051,.009,.009,.006,.1,.1,0,pearl)
    bead(em,gleam,{.41,.74,.89},-.013,-.014,.053,.004,.004,.003,.1,.1,0,pearl)
  end
  for sign=-1,1,2 do
    local lip=tube(7,18,function(u)
      local a=u*2-1
      local gape=.009+.004*sin(t*7+k)
      return .077*a,-.021+sign*gape*(1-.49*a*a)+.011*a*a,.458-.068*a*a,.009*(1-.65*a*a)
    end)
    put(m,lip,fin,sign==1 and ink or tangerine)
  end
end

local function animalA(t,u)
  local s=smooth(.02,.78,u)
  return -1.22+1.04*s+.98*u+.29*sin(t*1.21),
    .044+.38*sin(u*pi)-.095*cos(t*1.8),
    .013+.33*s+.036*sin(t*2.03)
end
local function animalB(t,u)
  return 1.023-2.06*smooth(.17,.83,u)+.12*cos(t*1.32),
    -.41+.59*smooth(.12,.33,u)-.197*sin(u*pi)+.078*sin(t*1.78),
    -.326-.142*sin(t*.62)
end

local function garden(t,u)
  local rand=rng(4401)
  local ax,ay,az=animalA(t,u)
  local bx,by,bz=animalB(t,u)
  local function stemAt(x,z,r,h,n,b,phase,tip)
    local push1=gauss((x-ax)*2)*gauss((z-az)*3.1)
    local push2=gauss((x-bx)*2)*gauss((z-bz)*3.1)
    local q=t*1.63+.75*x+.41*z
    local dx=.19*sin(q)+.11*sin(phase+t*.89)+.32*(push1*(x-ax)+push2*(x-bx))
    local dz=.09*cos(q)+.12*sin(phase+t*.92)+.53*(push1*(z-az)+push2*(z-bz))
    local p=tube(n,b,function(w)
      w=1-(1-w)^1.74
      local wave=w^1.37
      local bend=(dx+.172*sin(q+phase-5.17*w))*wave
      local y=-1.41+w*(h-.11*(push1+push2))
      local bell=gauss((w-.945)*11.01)
      local width=r*(.84-.46*w+.79*bell)*sqrt(1-sq(max(0,(w-.945)/.0550001)))
      local f=smooth(.18,.99,w)
      local c=smooth(.752,.94,w)
      local e=.038+.27*bell
      return x+bend,y,z+dz*wave,width,
       lerp(.023+.047*f,tip[1],c),lerp(.034+.79*f,tip[2],c),lerp(.093+.37*f,tip[3],c),e
    end)
    put(nil,p,n==5 and stem or polyp)
  end
  for i=1,618 do
    local x=rand(-2.86,2.86)
    local z=rand(-1.63,1.76)
    local r=rand(.034,.078)
    local height=1.092+.19*sin(z*2.9+x*.42)+.42*abs(x)^1.3*.51+rand(-.26,.34)
    if z<-.62 then height=height-.282 end
    local tip=hue({1.33,.092,.421},{.88,.62,1.31},rand())
    stemAt(x,z,r,height,z>.66 and 5 or 9,z>.66 and 10 or 18,rand(tau),tip)
  end
end
function scene.camera(t,u)
  local ax,ay,az=animalA(t,u)
  return {eye={-.42+.67*u,.21+.13*cos(t*.72),-3.42+.47*sin(u*pi)},at={ax*.42,.025+.146*sin(u*pi),0},roll=.049*sin(t*.81),
    fov=60,top={.19,1.37,.93},haze={.001,.11,.141},sky=.55,density=.144,
    sun={-.79,.93,.49},key={1.76,1.44,1.18},fill={.38,.34,.42},absorb={1.61,1.12,.79},
    shafts=.82,breaks=2.31,shaftTint={.17,1.04,.77},caustic=.46,causticSize=2.7,
    contrast=1.24,exposure=1.11,grain=1.22,focus=3.44-.49*sin(pi*u)-.37*smooth(.4,.72,u),lens=.031,
    shadows=816,shadowWidth=5,shadowAt={0,.01,0},bloom=.33,vignette=.47}
end
function scene.frame(t,u)
  garden(t,u)
  local x,y,z=animalA(t,u)
  local m=pose(x,y,z,1.62+.43*sin(t*1.72)+.07*sin(t*14),.22*cos(1.47*t)+.053*sin(t*8),.071*cos(1.63*t),1.39)
  fish(m,t,0,{1,.9,.86})
  local X,Y,Z=animalB(t,u)
  local other=pose(X,Y,Z,-1.63-.37*cos(t*1.94)-.083*sin(t*16),.28*sin(t*1.4)+.27*(1-smooth(.26,.37,u)),.079*cos(t*1.4),.91)
  fish(other,t,2,{1.27,1.58,.92})
  lamp(m,.67,.59,.10,2.63,{1.01,.673,.37})
  local r=rng(798)
  for i=1,127 do
    local x,y,z=r(-4.1,4.1),r(-.72,2.11),r(1.92,5.29)
    local a=r(tau)
    sprite(x+.14*sin(a+t),y+.032*t,z,r(.01,.081),.71,1.4,.85,.52*(.6+.4*sin(a+2*t)),3,2)
  end
  particles(621,t,1600,0,.49,.14,7.2,4.4,6.3,{.29,.74,.78},.008,.34)
  bubbles(631,t,27,pose(-.2,-.69,.114),{.59,.88,1.03},.34,2.41,.29,.029)
end
return scene
