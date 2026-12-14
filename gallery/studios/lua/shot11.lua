-- 11 / A Night in June. The same travelling impulse opens every calyx and releases its eggs.
local R=require('reef')
local scene={}
local limestone,calyx,egg,frond,bed,basalt
local mantle,rosette,thread,iris={},{},{},{}
local turquoise={.094,.94,.97}
local raspberry={.89,.16,.31}
local moon={.21,.72,1.09}
local purple={.48,.17,.83}
local orange={2.8,.61,.19}
local colours={turquoise,moon,purple,{.21,.917,.46},raspberry}
local function floorY(x,z)
  return -1.41+2.41*(noise(x*.21,z*.19,2.63,4)-.46)+.63*noise(x*.38,z*.68,17,4)
end
local function polyp(low,b)
  local petals=low and 6 or 10
  return mesh(petals*(low and 2 or 4),low and 4 or 8,function(u,v,i,j)
    local a=tau*u
    local k=low and 2*j+1 or j+1
    local r=({1.18,1.21,1.08,.96,.854,.754,.58,.21,.018})[k]
    local y=({-.53,-.07,.11,.25,.29,.16,.091,0,-.21})[k]
    local q=.5+.5*cos(petals*a+1.3*v)
    local lip=gauss((v-.45)*6)
    local sig=gauss((v-.74)*15)
    local edge=gauss((v-.5)*8)
    local p=smooth(.4,.78,v)
    y=y+.064*lip*q+.045*sin(3*a)*r
    r=(r+.087*q*lip)*(.77+.19*b+.11*sin(5*a+v)+.056*sin(8*a-v))
    local f=(.19+.58*lip+.33*p+.13*edge)*(.56+.86*q-.19*cos(24*a))*smooth(1,.81,v)
    local e=.034+(.571+.89*b)*lip+.81*sig
    return r*cos(a),y+.36*(1-b),r*sin(a), f+2.3*sig+.81*edge*q,f+.31*sig+.41*edge,f+.16*sig,1,u,v,e
  end,true)
end
local function fan(n)
  local geometry={}
  local tips={}
  local rand=rng(991+n)
  local function bud(x,y,z,a,l,r,k)
    local ax=a+rand(-.09,.09)
    local xx=x+sin(ax)*l
    local yy=y+cos(ax)*l
    local zz=z+.17*l*sin(x*4.2)+rand(-.12,.12)*l
    geometry[#geometry+1]=tube(4,3,function(u)
      local sr=k==0 and 1-u*.97 or 1-.28*u
      local q=(1+.7*u)/(1+.35*k)
      return lerp(x,xx,u)+sin(pi*u)*l*.046,lerp(y,yy,u),lerp(z,zz,u),r*sr,q*.54,q*.93,q*1.31, .19+1.16*q
    end)
    if k==0 then
      tips[#tips+1]={xx,yy,zz}
      return
    end
    local tr=rand(.29,.513)
    local main=cos(ax)<.29 and .54 or .91
    bud(xx,yy,zz,ax*main-tr,l*rand(.69,.89),r*.74,k-1)
    bud(xx,yy,zz,ax*main+tr,l*rand(.72,.93),r*.72,k-1)
    if k>=3 and k%2==1 then
      bud(lerp(x,xx,.67),lerp(y,yy,.67),lerp(z,zz,.67),ax+rand(-.22,.22),l*.64,r*.61,k-2)
    end
  end
  bud(0,0,0,.02,.37,.032,n)
  return {mesh=geometry,tips=tips}
end
local fans={}
function scene.prepare()
  R.build()
  bed=R.floor(34,22,0,7,floorY,126)
  basalt=material{unlit=1}
  limestone=material{rough=.71,bump=.62,frequency=2,spec=.028,rim=.03}
  calyx=material{spec=.17,back=.53,rough=.51,bump=.12,rim=.11,shine=.61}
  frond=material{caustic=0,spec=.13,back=.36,emit=.28,rim=.16}
  egg=material{spec=.62,caustic=0,back=.51,rim=.24,emit=.96}
  for i=1,4 do
    mantle[i]=ellipsoid(29,19,function(x,y,z)
      local l=noise(4*x,4*y,4*z+31*i,3)
      local q=.89+.24*l
      local k=.35+.67*l
      return x*q,y*q,z*q,k*.37,k*.64,k*.72
    end)
  end
  for i=0,60 do
    rosette[i]=polyp(false,i/60)
    iris[i]=polyp(true,i/60)
    local b=i/60
    thread[i]=tube(4,4,function(v)
      return .44+.25*b+(.21+.61*b)*v-.136*v^3,
        .09+.28*(1-b)+(.94-.41*b)*v,.163*v^2,.093-.068*v,
        .81+v*.61,.53+.63*v,.72+.68*v,.13+v^3
    end)
  end
  fans[1]=fan(7)
  fans[2]=fan(6)
end

-- A frame at the colony surface makes the radial mouth and the first part of its trajectory agree.
local function attachment(m,a,y,r)
  local d=sqrt(1-y*y)
  local x,z=cos(a)*d,sin(a)*d
  local ax,ay,az=unit(x,y*1.37,z)
  local px,py,pz=sin(a),0,-cos(a)
  local qx,qy,qz=cross(px,py,pz,ax,ay,az)
  return times(m,affine(x,y*.73,z,r*px,r*py,r*pz,r*ax,r*ay,r*az,r*qx,r*qy,r*qz))
end
local function colony(t,seed,x,y,z,r,n,c,near)
  local rand=rng(seed)
  local g=pose(x,y,z,rand(tau),rand(-.17,.08),rand(-.21,.21),r)
  put(child(g,0,-.049,0,0,0,0,.986,.719,.98),mantle[seed%4+1],limestone,c)
  local pulse=2.38+.34*x-.19*z+rand(-.27,.27)
  local b=gauss((t-pulse+.43)*1.81)
  local w=.28+.37*sin(t*2+seed)^2+.59*b
  local color=tint(c,w)
  local rr=1.52/sqrt(n)
  for i=1,n do
    local a=i*2.39996+.27*rand(-rr,rr)
    local h=.986-(i-.5)*1.21/n
    local m=attachment(g,a,h,rr*rand(.83,1.06))
    local X,Y,Z=transform(m,0,.391,0)
    local event=pulse+.39*(X-x)-.34*(Z-z)+rand(-.22,.37)
    local k=t-event
    local open=smooth(-1.64,-.06,k)*smooth(1.616,.31,k)
    local stage=floor(open*60+.5)
    local pigment=tint(color,rand(.67,1.09)*(.62+.74*open))
    put(m,(near and rosette or iris)[stage],near and calyx or frond,pigment)
    if near==2 then
      for j=1,10 do
        put(child(m,0,0,0,tau*j/10+.076*sin(t*2.1+X*13+j),0,.052*sin(t*3+Z*14+j)),thread[stage],frond,pigment)
      end
    end
    local nEggs=near and 3 or 2
    for j=1,nEggs do
      local age=k-(j-1)*rand(.164,.346)
      local phase=rand(tau)
      local velocity=rand(.61,1.31)
      local size=rand(.51,1.19)*(.011+r*.012)
      local col=hue(orange,{2.73,.174,.49},rand(.07,.84))
      local volume=rand(.61,1.18)
      if age>-.36 then
        local v=max(0,age)
        local e=1-exp(-3.16*v)
        local q=1-exp(-1.56*v)
        local dx=v*.134+e*(.126*cos(phase)+.18*sin(2.47*v+Z)+.21*(X-x))
        local dy=v*velocity+.041*e*sin(phase+3.41*v)+.09*e
        local dz=.13*v*sin(phase)+q*(.114*sin(phase+3.42*v)+.21*(Z-z))
        local x0,y0,z0=X+dx,Y+dy,Z+dz
        local sz=size*smooth(-.36,.033,age)
        local brightness=volume*(.84+.31*cos(phase+3.13*t))
        if near and sz>.003 then
          bead(nil,egg,tint(col,.57*brightness),x0,y0,z0,sz,sz*1.07,sz,0,0,0,pearl)
          point(nil,x0-.31*sz,y0+.49*sz,z0-sz,.29*sz,{1.61,1.21,.79},brightness,0,2)
        else
          point(nil,x0,y0,z0,sz*1.19,col,brightness,0,4)
        end
        point(nil,x0,y0,z0-sz,sz*4.13,col,.23*brightness,3,11)
      end
    end
  end
end
function scene.camera(t,u)
  local rise=smooth(.47,1,u)
  return {eye={1.18-2.49*u,.891+.68*rise+.41*sin(pi*u),-4.36+.69*sin(pi*u)},
    at={-.41+.84*u,.39+.03*u+1.02*rise,0},fov=65-.7*sin(pi*u),roll=.061*sin(t*.93),
    top={.12,.45,.84},haze={.006,.018,.102},density=.137,sun={-.31,.84,.61},key={.18,.37,.73},
    fill={.071,.109,.21},caustic=.91,causticSize=3.9,absorb={1.63,1.08,.71},shafts=.92,shaftTint={.056,.213,.71},
    breaks=.42,sky=.56,contrast=1.14,scatter=.17,exposure=1.34,bloom=.36,lens=.009,focus=3.84-.67*sin(pi*u),
    shadows=0,grain=.91,vignette=.68}
end
function scene.frame(t,u)
  put(nil,bed,basalt,{.016,.039,.09})
  local rand=rng(139)
  for j=1,66 do
    local x,z=rand(-11,11),rand(.47,13.4)
    local h=floorY(x,z)
    local r=rand(.36,1.71)
    put(pose(x,h+.034,z,rand(6),.18,.39,r,.64*r,.84*r),R.rocks[j%4+1],basalt,{.031,.046,.089})
  end
  for j=1,11 do
    local x,z=rand(-7.41,7.39),rand(2.91,10.62)
    local r=rand(.61,2.43)
    if j==1 then x,z,r=-2.41,1.11,2.29 end
    if j==2 then x,z,r=2.58,1.48,2.06 end
    local m=pose(x,floorY(x,z),z,rand(-.67,.49),rand(-.12,.18),rand(-.48,.38)+.054*sin(1.37*t+j),r)
    local c=colours[j%#colours+1]
    local fan=fans[1+j%2]
    R.multi(fan.mesh,m,frond,tint(c,rand(.13,.42)))
    for i,p in ipairs(fan.tips) do
      point(m,p[1],p[2],p[3],r*.011,c,.71+.29*sin(t*2+i*8),0,2)
    end
  end
  for j=1,12 do
    local x,z=rand(-6.7,6.7),rand(3.41,8.81)
    local r=rand(.84,1.31)
    colony(t,j+611,x,floorY(x,z)+.24*r,z,r,52,colours[1+j%5])
  end
  colony(t,497,-2.16,-.387,.11,1.09,102,moon,true)
  colony(t,308,1.91,-.371,.17,1.29,96,purple,true)
  colony(t,137,-.26,-.431,-.41,1.254,107,turquoise,2)
  colony(t,962,1.29,-.749,-1.13,.981,76,raspberry,true)
  colony(t,521,-1.58,-.68,-1.61,.882,61,purple,true)
  for i=1,6 do
    local x=(i%2==0 and 1 or -1)*rand(.53,3.1)
    local z=rand(1.11,3.7)
    local r=rand(.56,1.31)
    local m=pose(x,floorY(x,z)+.51,z,rand(tau),.26,-.23,r)
    R.multi(R.corals[2],m,frond,tint(moon,.18))
  end
  local glow=gauss((t-2.73)*1.07)
  light(.26,.61,-.86,2.71,1.02*glow,.21*glow,.19*glow)

  particles(179,t,1789,0,1.2,1.71,12,8,11,{.19,.71,.93},.009,.83)
end
return scene
