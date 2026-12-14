-- 07 / Silver Run. The shadow of a hunting blacktip opens a path through a bait ball.
local S=require('shoal')
local scene={}
local skin,fins,shadow
local dorsal={.024,.044,.071}
local belly={.47,.54,.61}
local dark={.008,.017,.022}
function scene.prepare()
  S.build()
  skin=material{rough=.24,bump=.048,spec=.142,shine=.49,back=.042,rim=.061,caustic=.38}
  fins=material{spec=.09,rough=.14,bump=.029,rim=.071,back=.071}
  shadow=material{spec=.86,shine=.71,mirror=.19,rim=.014}
end
local function hunter(m,t)
  local function spine(v)
    local q=1-v
    return .49*q^2*sin(4.23*t-4.81*q),-.09*q+.046*sin(v*pi),-2.11+4.83*v
  end
  local function surf(a,v)
    local x,y,z=spine(v)
    local width=.113+.413*sin(v*pi*.849)^1.28*smooth(.01,.56,v)
    width=width*max(0,1-(max(0,v-.689)/.311)^1.97)^.61
    local height=(.101+.457*sq(sin(v*pi*.84))+.072*v)*max(0,1-(max(0,v-.685)/.315)^1.74)^.58
    local yn=sin(a)
    return x+cos(a)*width,y+height*yn,z
  end
  local body=mesh(54,84,function(u,v)
    local a=tau*u
    local x,y,z=surf(a,v)
    local side=-sin(a)+.073*cos(21*v)
    local white=smooth(.047,.35,side)
    local c=hue(dorsal,belly,white)
    return x,y,z,c[1],c[2],c[3]
  end,true)
  put(m,body,skin)
  for side=-1,1,2 do
    for i=1,2 do
      local base=i==1 and .613 or .336
      local x,y,z=surf(side==1 and -.31 or pi+.31,base)
      local length=i==1 and 1.36 or .44
      local wing=mesh(22,18,function(u,v)
        local a=u*tau
        local w=.91*v+.09*sin(pi*.5*v)
        local dx=length*(w-.089)
        local dy=length*(.079*sin(a)*(1-w)-.556*w+.103*w*w)
        local dz=length*(.341*cos(a)*(1-w)^1.51-.716*w-.082*sin(pi*w))
        local c=hue(hue(dorsal,belly,smooth(.13,-.13,sin(a))),dark,smooth(.739,.936,v))
        return x+side*dx,y+dy,z+dz,c[1],c[2],c[3]
      end,true)
      put(m,wing,fins)
    end
    local angle=side==1 and 0 or pi
    local x,y,z=surf(angle+.119*side,.857)
    bead(m,fins,{.19,.254,.271},x,y,z,.064,.071,.086)
    bead(m,shadow,dark,x+.045*side,y,z,.036,.044,.057)
    bead(m,gleam,{.49,.79,1.04},x+.081*side,y+.016,z+.017,.007,.006,.012,0,0,0,pearl)
    for j=1,5 do
      local g=tube(5,13,function(w)
        local a=angle+.91*side*(w-.43)
        local x,y,z=surf(a,.62+j*.019+.009*sin(pi*w))
        return x+.003*side,y,z,.012*sin(w*pi)^.52
      end)
      put(m,g,fins,dark)
    end
    local lip=tube(7,18,function(w)
      local a=angle-side*(.422+1.16*w)
      local x,y,z=surf(a,.798+.118*(1-(1-w)^1.86))
      return x+.003*side,y-.003,z,.019*sin(pi*w)^.3
    end)
    put(m,lip,fins,dark)
  end
  for j=1,2 do
    local x,y,z=surf(pi*.5,j==1 and .471 or .186)
    local r=j==1 and 1.12 or .32
    local blade=mesh(20,17,function(u,v)
      local a=tau*u
      local c=hue(dorsal,dark,smooth(.67,.91,v))
      return x+.091*r*cos(a)*(1-v),y+r*(v-.11),z+r*(.54*sin(a)*(1-v)^1.61-.51*v),c[1],c[2],c[3]
    end,true)
    put(m,blade,fins)
  end
  local tail=mesh(26,45,function(u,v)
    local x,y,z=spine(0)
    local a,w=tau*u,v*2-1
    local chord=.41*(1-abs(w))^1.31*cos(a)
    local rake=(.67+.224*w)*abs(w)^1.1
    local bend=.41*sin(4.23*t-5.68)
    local c=hue(dorsal,dark,smooth(.75,.91,abs(w)))
    return x+.079*sin(a)*(1-abs(w))+bend*(rake-chord),
      y+w*(.946+.191*w),z+chord-rake,c[1],c[2],c[3]
  end,true)
  put(m,tail,fins)
end

-- Every minnow follows a curved trajectory, banking around an opening that moves
-- from one side of the school to the other. Its body follows the local tangent.
local function bait(t,a,r,d,phase,speed)
  local theta=a+speed*t+.119*sin(a*3+t*.83)+.129*sin(phase+t*.87)
  local radius=r+.149*sin(phase+t*2.61)+.19*cos(4*theta-t*.59)+.11*sin(phase+theta)
  local x=radius*cos(theta)
  local y=radius*sin(theta)
  local centre=3.07+.197*x
  local pulse=exp(-((t-centre)/1.19)^4)
  local rise=smooth(1.2,2.6,t-.14*x)*smooth(5.94,3.87,t-.14*x)
  local lift=.22*sin(.6*t+phase+theta)
  local gap=(1.04+.411*pulse+.391*rise)*(1-.1*cos(theta*2))
  local depth=d*(1+.36*pulse)+.42*cos(theta*2-.67*t)+.15*sin(t+phase)
  local v=y*gap+lift+.29*sin(t*1.78+.55*x)
  local px=x*(1.41+.499*pulse)+.11*sin(2.61*t+phase)+.94*smooth(4.27,6,t)*sin(1.33*phase+theta)
  return px,.812*v+.584*depth,-.584*v+.812*depth
end

function scene.camera(t,u)
  return {eye={-.61+1.25*u,-4.33+.61*sin(pi*u),-6.39+.82*sin(pi*u)},at={0,.34-.29*sin(pi*u),.13},
    fov=69+6*sin(pi*u),roll=.176*sin(t*.91)-.221*u,
    sun={.11,.726,.812},haze={.0004,.027,.109},top={.019,.471,1.36},sky=.78,
    key={1.18,1.43,1.66},fill={.12,.22,.33},density=.051,absorb={2.91,1.2,.83},
    shafts=.54,breaks=.82,shaftTint={.117,.727,1.32},caustic=.44,causticSize=6.1,
    contrast=1.29,exposure=.94,scatter=.08,grain=1.19,focus=6.68,lens=.0031,
    shadows=0,bloom=.34,vignette=.95,glint={2.21,2.63,2.84}}
end
function scene.frame(t,u)
  local x=(t-3.11)*3.56
  local y=.163*(t-3.11)+.21*sin(1.84*t)
  local yaw=pi*.5+.11*cos(1.03*t)
  local h=pose(x,y,.38+.71*cos(.9*t),yaw,.134*cos(1.61*t),.218*sin(1.74*t)-.119,1.078)
  hunter(h,t)
  lamp(h,1.16,-.87,2.02,3.71,{.083,.161,.212})
  S.begin(5,.084)
  local rand=rng(5124)
  for i=1,3710 do
    local a=rand(tau)
    local r=.571+1.43*(rand()+rand())+.39*rand()
    local d=rand(-1.74,2.43)
    local phase=rand(tau)
    local speed=rand(.73,1.12)
    local x,y,z=bait(t,a,r,d,phase,speed)
    local X,Y,Z=bait(t+.016,a,r,d,phase,speed)
    local dx,dy,dz=unit(X-x,Y-y,Z-z)
    local heading=atan(dx,dz)
    local slope=math.asin(min(1,max(-1,dy)))
    local tilt=.74*sin(2.64*t+phase)+.21*cos(1.67*t+a)
    local length=rand(.19,.37)
    local flash=.04+1.37*abs(sin(a*4-2.17*t+.31*phase))^10
    local c={.033+.81*flash,.051+1.07*flash,.072+1.21*flash}
    S.swim(x,y,z,heading,slope,tilt,length,phase+t*16.6,c,c)
  end
  particles(783,t,1840,0,0,0,17,12,14,{.61,.83,1.14},.011,.79)
end
return scene
