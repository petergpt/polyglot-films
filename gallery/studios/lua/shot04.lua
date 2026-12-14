-- 04 / Constellation. The shelf drops out beneath a whale shark.
local scene={}
local S=require('shoal')
local pelt,fin,sand,reef,rock,ledge,shore,zigzag
local dark=rgb(0x08181a)
local seafoam=rgb(0x81ae9e)
local function edge(x,z)
  return x+1.4*sin(.45*z+.4)+.4*sin(1.33*z)+.17*z
end
local function ground(x,z)
  local e=edge(x,z)
  local v=noise(.7*x,.7*z,31,4)
  return -3.36+.26*v+.037*sin(12*x+5*z+2*sin(z*.84)) - 32*smooth(-.29,5.8,e)
end

function scene.prepare()
  S.build()
  local pigment=texture(512,832,function(u,v)
    local a=u*tau
    local bottom=smooth(.02,-.42,sin(a)+.06*sin(31*v+.43*sin(9*a)))
    local x=u*23+.29*sin(13*v)+.155*sin(18*v+4*a)+.24*noise(u*14,v*13,3)
    local y=v*37+1.06*sin(a)+.23*sin(6*a+24*v)+.58*noise(8*u,19*v,31)
    local j,k=floor(x),floor(y)
    local x0,y0=.31+.38*noise(57*j,31*k,2),.3+.4*noise(79*j,97*k,12)
    local d=sqrt(sq((x-j-x0)*.86)+sq((y-k-y0)*1.12))
    local spot=smooth(.183,.084,d-.094*(noise(j*9,k*11,73)-.42))
    local l=sin(6*a+.4*sin(13*v))
    local mottles=.37+.7*noise(u*34,v*42,85,4)
    local stripe=(.073*gauss(6*sin(tau*x*.25))+.042*gauss(8*sin(tau*y*.33)))*(.61+.67*noise(u*29,v*33,78))
    local c=.83*spot+stripe+.17*smooth(.75,.91,noise(u*112,v*177,34))
    local q=.026+.073*l*l*mottles
    return lerp(.51*q+.97*c,.89,bottom),lerp(.84*q+1.08*c,.89,bottom),lerp(q+.89*c,.83,bottom)
  end)
  pelt=material{texture=pigment,spec=.12,shine=.63,rough=.28,bump=.039,rim=.094,caustic=.61}
  fin=material{spec=.13,shine=.59,rough=.23,bump=.048,rim=.071,caustic=.76}
  sand=material{spec=.019,rough=.26,frequency=43,caustic=.85,rim=.001,shadow=1}
  reef=material{spec=.03,bump=.67,rough=.87,frequency=4,caustic=.71,rim=.027}
  shore=mesh(185,141,function(u,v)
    local x,z=(u-.5)*49+58*smooth(.77,1,u),(v-.5)*41+61*smooth(.825,1,v)-39*smooth(.18,0,v)
    local d=edge(x,z)
    local s=smooth(-2.1,1.3,d+.31*sin(x*3+z))
    local a=noise(x*.46,z*.46,16,4)
    local b=smooth(.56,.72,a)
    local c=hue({1.19,1.01,.62},{.042,.25,.16},clamp(s+.72*b))
    local k=(.83+.2*a)*(1-.91*smooth(-.6,2,d))
    return x,ground(x,z),z,c[1]*k,c[2]*k,c[3]*k
  end)
  rock={}
  for k=1,4 do
    rock[k]=ellipsoid(18,11,function(x,y,z,u,v)
      local d=noise(2*x,2*y,2*z+k*61,4)
      local r=.62+.72*d
      local c=.26+.69*noise(x*6,y*7,z*6+31*k,4)+.23*y
      return r*x,r*y,r*z,c,c,c
    end)
  end
  ledge=mesh(38,12,function(u,v)
    local a=tau*u
    local r=v*(1+.16*sin(6*a)+.068*cos(17*a))
    local c=.37+.54*v*v+.34*noise(r*sin(a)*5,r*cos(a)*5,46)
    return sin(a)*r,.21*v*v+.17*noise(r*sin(a)*6,r*cos(a)*6,644),cos(a)*r,c,c,c
  end,true)
  zigzag=mesh(9,6,function(u,v)
    local c=.77+.92*cos(6*v*pi)^2
    return (u-.5)*2,sin(v*pi)*.18,v,c,c,c
  end)
end

local function bodyRadius(v)
  local mid=.153+.728*smooth(.015,.72,v)
  local nose=sqrt(max(0,1-(max(0,v-.851)/.149)^3.14))
  local width=(mid+.158*gauss((v-.875)*8.93))*nose
  local h=mid*(1-.48*smooth(.72,1,v))*nose
  return width,h
end
local function shark(m,t)
  -- Propagate the tail backwards from the head instead of pivoting at the centre.
  local function spine(v)
    local q=(1-v)
    return 1.13*q^2.03*sin(2.36*t-4.8*q),.081*sin(v*4.1+t*.86),-3.66+7.86*v
  end
  local function surface(a,v)
    local x,y,z=spine(v)
    local w,h=bodyRadius(v)
    local groove=.036*cos(12*a)*smooth(.11,.52,v)*smooth(.9,.42,v)
    local k=sin(a)
    return x+(w+groove)*cos(a),y+(.876*h+groove)*k,z
  end
  local id=mesh(68,124,function(u,v)
    local x,y,z=surface(u*tau,v)
    return x,y,z,1,1,1,1,u,v
  end,true)
  put(m,id,pelt)
  for side=-1,1,2 do
    -- Falcate pectoral and pelvic fins.
    for i=1,2 do
      local v=i==1 and .627 or .297
      local k=i==1 and 1 or .44
      local x,y,z=spine(v)
      local w,h=bodyRadius(v)
      local wing=mesh(28,19,function(u,w1)
        local r=w1^1.1
        local d=sin(u*tau)
        local outer=sin(.5*pi*r)
        local X=x+side*(w*.7+k*(1.72*outer+.052*cos(u*tau)*(1-r)))
        local Z=z+k*(.68*cos(tau*u)*(1-r)^1.4-1.81*r+.09*sin(t*.7)*r)
        local Y=y-h*.38+k*(.16*d*(1-r)^.68+.14*sin(pi*r)+r*.17*cos(t*.91))
        local q=.077+.046*noise(r*17,u*21,5)
        local spot=gauss((r*12%1-.5)*5)*gauss((u*12%1-.5)*4.9)*smooth(.7,.17,r)
        return X,Y,Z,q*.46+.56*spot,q*.91+.67*spot,q+.76*spot
      end,true)
      put(m,wing,fin)
    end
    local angle=side>0 and 0 or pi
    local x,y,z=surface(angle,.885)
    bead(m,fin,dark,x,y+.064,z,.088,.084,.136)
    bead(m,blackGlass,{.028,.041,.035},x+side*.041,y+.115,z+.022,.068,.054,.079)
    for j=1,5 do
      local gill=tube(5,14,function(u)
        local a=angle+side*(u-.41)*1.23
        local x,y,z=surface(a,.653+j*.023+.006*sin(u*pi))
        return x*1.006,y,z,.019*sin(pi*u)^.56
      end)
      put(m,gill,fin,dark)
    end
  end
  for i=1,2 do
    local v,size=i==1 and .474 or .194,i==1 and 1 or .43
    local x,y,z=spine(v)
    local w,h=bodyRadius(v)
    local dorsal=mesh(23,17,function(u,w1)
      local a=tau*u
      local c=.049+.082*noise(u*13,w1*19,451)
      return x+.121*size*cos(a)*(1-w1)+.031*sin(t)*w1,
        y+.58*h+size*w1*1.16,z+.67*size*sin(a)*(1-w1)^1.36-.81*size*w1,
        .57*c,.84*c,c
    end,true)
    put(m,dorsal,fin)
  end
  local tail=mesh(23,46,function(u,v)
    local a=tau*u
    local w=2*v-1
    local x,y,z=spine(0)
    local flex=.4*sin(2.36*t-5.1)
    local r=.414*(1-abs(w))^.53
    local q=.091+.041*noise(w*4,u*7,38)
    return x+flex*(abs(w)*1.69-.42*sin(a)*sqrt(1-abs(w)))+.12*cos(a)*(1-abs(w)),
      y+w*(1.39+.26*w),z+r*sin(a)-1.13*abs(w)^1.36-.155*w,
      q*.49,q*.84,q
  end,true)
  put(m,tail,fin)
end

function scene.camera(t,u)
  local s=smooth(0,1,u)
  return {eye={-3.31+6.22*s,9.31+1.32*sin(pi*u),-3.91+3.73*s},
    at={-3.48+6.92*s,-.54,-1.31+2.96*s},fov=67-1.32*sin(t),
    roll=.26-.08*u+.041*sin(u*pi),top={.11,.64,1.14},haze={.002,.111,.265},sky=.27,
    sun={-.59,.97,.38},key={1.41,1.74,1.63},fill={.16,.27,.38},density=.033,
    absorb={2.67,1.18,.77},shafts=.14,breaks=.11,shaftTint={.11,.82,.97},caustic=.73,causticSize=6.02,
    contrast=1.18,exposure=1.24,scatter=.27,grain=1.07,focus=9,lens=.003,
    shadows=1024,shadowAt={0,-2,.55},shadowWidth=21,bloom=.27,vignette=.47}
end

function scene.frame(t,u)
  put(nil,shore,sand)
  local rand=rng(739)
  local palette={rgb(0x284f41),rgb(0x37453d),rgb(0xb78638),rgb(0x56452e),rgb(0xc8774d)}
  for i=1,206 do
    local z=rand(-9.8,10.7)
    local x=-edge(0,z)+rand(-1.81,1.75)
    local y=ground(x,z)
    local k=rand(.14,.88)
    put(pose(x,y,z,x,0,z,k*1.27,k*.71,k),rock[i%4+1],reef,palette[i%4+1])
    if i%3==0 then
      local col=palette[3+(i%5)%3]
      for j=1,5 do
        put(pose(x+k*.62*sin(j*2.6),y+k*(.37+.07*j),z+k*.53*cos(j*2.6),j,.17,.11,k*rand(.44,.85)),ledge,reef,col)
      end
    end
  end
  S.begin(6)
  local x=-4.41+9.43*u
  local z=-1.46+2.86*u
  local yaw=.92+.62*u+.036*sin(t*2.36)
  local m=pose(x,.12+.44*sin(t*.91),z,yaw,.044*cos(t),.17*sin(t*.78))
  shark(m,t)
  for i=1,14 do
    local side=i%2==0 and 1 or -1
    local a=.73*i
    local X,Y,Z=transform(m,side*(1.45+.69*sin(a)*sin(a)),.68+.21*sin(a+2*t),-2.43+.43*i+.13*sin(a+t*1.21))
    S.swim(X,Y,Z,yaw+.17*sin(5*a+t),.14*sin(a+t),.14*sin(a+t*2),.34+.14*abs(sin(a)),a+t*11,S.silver,S.blue)
  end
  for i=1,237 do
    local X0=rand(-2.61,3.67)
    local Z0=rand(-3.54,3.11)+1.25*sin(.63*X0)
    local X=X0+.39*sin(t+i)+.29*t
    local Z=Z0+.41*cos(.63*X+.2*t)
    local wake=smooth(-3.4,.23,x-X)
    local side=Z0>.23 and 1 or -1
    local q=-1.94+rand(-.47,.51)-.31*sin(i+t)
    local h=Z+side*(2.74+.86*sin(i))*wake
    S.swim(X,q,h,1.12-1.07*side*wake+.23*sin(t*1.2+i),.14*sin(i+t),.43*sin(t*3.8+i),rand(.22,.45),i+t*9,S.silver,S.gold)
  end
  particles(77,t,1850,0,2.5,0,19,10,17,{.54,1.01,.87},.014)
end
return scene
