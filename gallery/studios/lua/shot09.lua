-- 09 / The greeting. A juvenile follows a seahorse into a gap in the kelp.
local scene={}
local kelp,armour,gold,lace,iris,ridge,ringlet
local bronze={1.48,.376,.021}
local cream={1.32,.97,.44}
local copper={.761,.174,.023}
local olive={.142,.264,.026}
local ink={.006,.009,.008}
function scene.prepare()
  local patina=texture(216,479,function(u,v)
    local t=noise(37*u,77*v,29,3)
    local g=noise(11*u,44*v,722,3)
    local k=.37+.54*g+.53*t
    local c=.85*gauss((t-.71)*23)
    return k+c,k+1.33*c,k+2.81*c
  end)
  armour=material{texture=patina,spec=.17,rough=.34,rim=.11,wrap=.23,frequency=3.73,bump=.18,emit=.132}
  ridge=material{rough=.31,frequency=2.89,bump=.084,rim=.107,back=.31,emit=.127}
  gold=material{spec=.61,mirror=.27,shine=.43,emit=.19,rim=.15}
  lace=material{back=.89,opacity=.71,caustic=.5,shadow=0,emit=.23}
  kelp=material{spec=.034,back=.71,rim=.039,rough=.53,frequency=4,bump=.21,wrap=.19,caustic=.51}
  iris=mesh(52,12,function(u,v)
    local a=tau*u
    local r=.021+.036*v
    local l=.67+.28*cos(a*31+.47*v)+.24*cos(a*64-2.91*v)
    local q=l*(.24+.86*sin(v*pi)^.31)
    return r*cos(a),r*sin(a),.029*(1-v*v),q*1.45,q*.77,q*.13
  end,true)
  ringlet=ring(32,7,1,.17)
end

local function spline(points,t)
  t=clamp(t)*(#points-1)
  local i=min(#points-1,1+floor(t))
  local a,b,c,d=points[max(1,i-1)],points[i],points[i+1],points[min(#points,i+2)]
  local u=t-i+1
  local function f(k)
    return .5*(2*b[k]+(-a[k]+c[k])*u+(2*a[k]-5*b[k]+4*c[k]-d[k])*u*u+(-a[k]+3*b[k]-3*c[k]+d[k])*u*u*u)
  end
  return f(1),f(2),f(3)
end
local function greeting(m,t)
  local h=child(m,.114+.041*sin(2.67*t+.21),.664,0,0,0,-.061+.097*cos(1.97*t))
  return transform(h,.471,-.195,0)
end
local function horse(m,t,hue1,kid)
  local bend=.041*sin(2.67*t+.21)
  local q=.17*cos(1.64*t)
  local pts={
    {.127+bend,.694,.147},{-.033+bend,.59,.114},{-.094+bend,.413,.101},
    {-.042+bend*.8,.246,.144},{.027,.073,.192},{.031,-.086,.181},
    {-.057,-.221,.114},{-.154,-.339,.068},{-.224,-.483,.054},
    {-.223,-.609,.046}
  }
  for k=1,14 do
    local a=(k/14)*(tau*1.11+.69*q)
    local r=.219*(1-.86*k/14)
    pts[#pts+1]={-.012-r*cos(a),-.617-r*sin(a),.047*(1-.93*k/14)}
  end
  local function frame(v)
    local x,y,r=spline(pts,v)
    local X,Y=spline(pts,min(1,v+.001))
    local a,b=spline(pts,max(0,v-.001))
    local dx,dy=unit(X-a,Y-b,0)
    return x,y,r,-dy,dx
  end
  local function surf(a,v)
    local x,y,r,nx,ny=frame(v)
    local seam=cos(v*22.61*tau)^10
    local side=cos(4*a)^16
    local w=r*(1+.094*seam+.112*side+.021*sin(5*a+21*v))
    return x+w*nx*cos(a),y+w*ny*cos(a),w*.718*sin(a),seam,side
  end
  local body=mesh(kid and 18 or 32,kid and 93 or 171,function(u,v)
    local x,y,z,line,r=surf(tau*u,v)
    local speckle=noise(21*x,24*y,21*z,3)
    local bright=clamp(.091+.62*line+.32*r+smooth(.641,.82,speckle))
    local c=hue(copper,cream,bright)
    local b=.74+.28*cos(tau*u)+.34*speckle
    return x,y,z,c[1]*b,c[2]*b,c[3]*b
  end,true)
  put(m,body,armour,hue1)
  for i=1,24 do
    local v=.016+.0158*i
    local x,y,r,nx,ny=frame(v)
    local f=smooth(.45,.12,v)
    local p=tube(7,6,function(w)
      return x-nx*r*(.92+.59*w*f),y-ny*r*(.86+.61*w*f)+.089*w*w*f,.026*sin(.73*i)*w,r*.144*(1.04-w)
    end)
    put(m,p,ridge,tint(bronze,.58+.46*sin(i*.7)^2))
    for side=-1,1,2 do
      local x,y,z=surf(pi*.51*side,v)
      bead(m,ridge,cream,x,y,z,.009+.007*f,.013+.005*f,.008+.009*f,0,0,0,grainOrb)
    end
  end
  local h=child(m,.114+bend,.664,0,0,0,-.061+.097*cos(1.97*t))
  bead(h,armour,hue1,.019,.014,0,.196,.144,.127,0,0,-.29,ball)
  local pipe=tube(23,27,function(v)
    local r=.048+.027*gauss((v-.16)*5)+.012*gauss((v-.96)*13)
    local l=.64+.24*sin(17*v+.7)
    return .109+.362*v,-.024-.171*v+.018*sin(pi*v),0,r,l,l,l
  end)
  put(h,pipe,armour,hue1)
  local lips=child(h,.471,-.195,0,0,0,-2.009,.049,.067,.049)
  put(lips,ringlet,ridge,cream)
  bead(lips,matte,ink,0,.024,0,.92,.12,.94)
  for side=-1,1,2 do
    local e=child(h,.067,.025,.103*side,side==1 and .29 or pi-.29,.21,.06)
    bead(e,ridge,tint(copper,1.62),0,0,-.02,.084,.082,.054)
    bead(e,blackGlass,ink,0,0,.013,.061,.061,.041)
    put(child(e,0,0,.033),iris,gold)
    bead(e,blackGlass,ink,.008*cos(t),.004,.066,.033,.033,.014)
    bead(e,gleam,{1.8,1.72,1.41},.014,.017,.083,.007,.007,.004,0,0,0,pearl)
    local flap=mesh(9,13,function(u,v)
      local s=.54+.46*sin(u*9*pi)^2
      return -.017-.099*v,-.047-.091*u*v,side*(.121+.071*sin(t*21+v+2*u)*v),s,s,s
    end)
    put(h,flap,lace,bronze)
  end
  for j=1,11 do
    local a=tau*j/11
    local r=.067
    local tip=tube(6,9,function(v)
      local x=-.073-.097*v+r*cos(a)*(1+.46*v)
      return x,.082+.111*v+.021*sin(a*3)*v,r*sin(a)*(1+.54*v),.032*(1-.91*v)
    end)
    put(h,tip,ridge,bronze)
  end
  local fin=mesh(34,9,function(u,v)
    local x,y,z=surf(pi,.113+.145*u)
    local flap=sin(21*t+2*pi*u-v)
    local d=.127*sqrt(sin(pi*u))*(1+.13*sin(42*u))
    local c=.63+.37*sin(13*pi*u)^2
    return x-v*d,y-.026*v,v*flap*.066,c,c,c
  end)
  put(m,fin,lace,cream)
end

local function blade(t,x,y,z,h,r,a,k,c)
  local ph=t*.94+a
  local function path(w)
    local u=ph-5*w
    return x+.39*w*sin(u)+.17*cos(3.61*w+ph),y+h*w,z+.23*sin(u*1.31)
  end
  local stem=tube(5,17,function(w)
    local X,Y,Z=path(w)
    return X,Y,Z,r*(1-.62*w)
  end)
  put(nil,stem,kelp,c)
  for i=1,k do
    local f=.047+.87*i/k
    local X,Y,Z=path(f)
    local length=h*(.11+.17*sin(2.83*i+a)^2)
    local angle=a+i*2.4
    local dir=cos(angle)
    local leaf=mesh(4,16,function(u,w)
      local q=(u-.5)*2
      local r=length*.109*sin(w*pi)^.56*(1+.18*cos(17*w))
      local twist=angle+1.38*w+.46*cos(4*w+ph)
      local bend=.29*sin(3.8*w+ph+.27*i)
      local x=X+w*length*(.32*dir+bend)+q*r*cos(twist)
      local z=Z+w*length*(.38*sin(angle)+.14*cos(ph-4*w))+q*r*sin(twist)
      local y=Y+w*length*(.91+.11*sin(ph+w))+.057*q*q*sin(w*23+a)
      local q=.59+.42*abs(q)+.41*gauss(q*7)
      return x,y,z,q,q,q
    end)
    put(nil,leaf,kelp,c)
    if z<2.66 then bead(nil,kelp,tint(c,1.31),X,Y,Z,r*1.51,r*2.34,r*1.51,0,0,.14,pearl) end
  end
end

function scene.camera(t,u)
  return {eye={-.29+.58*u,.011+.064*sin(t*.89),-3.69+.42*sin(pi*u)},at={-.011,.006,.074},fov=61.3,roll=.027*sin(1.1*t),
    haze={.004,.124,.105},top={.69,1.03,.449},sky=.67,density=.119,
    sun={.49,.751,.72},key={1.63,1.48,.84},fill={.436,.381,.253},absorb={1.61,1.24,.84},
    shafts=.84,breaks=1.26,shaftTint={1.23,1.11,.51},caustic=.39,causticSize=2.73,contrast=1.26,
    exposure=1.16,scatter=.24,grain=1.07,focus=3.56-.41*sin(pi*u),lens=.027,shadows=698,shadowWidth=5.27,
    shadowAt={0,.03,.07},bloom=.36,vignette=.62}
end
function scene.frame(t,u)
  local rand=rng(344)
  for k=1,41 do
    local x,z=rand(-6.1,6.1),rand(1.47,9.17)
    local c=hue({.016,.112,.027},{.44,.414,.047},rand())
    blade(t,x,-3.21,z,rand(5.11,8.89),rand(.016,.041),rand(tau),9,c)
  end
  for s=-1,1,2 do
    for k=1,3 do
      local c=hue({.024,.123,.016},{.349,.291,.046},rand())
      blade(t,s*(1.61+.18*k),-2.84,.63-k*.46,5.08,.031,rand(tau),11,c)
    end
  end
  local approach=smooth(.09,.79,u)
  local meet=gauss((u-.721)*7.4)
  local m=pose(-.636+.196*approach,.003+.086*sin(2.14*t)-.038*meet,
    -.11+.046*sin(1.93*t),.19+.28*sin(t*.83),0,-.081+.091*cos(t*2.1))
  horse(m,t,bronze,false)
  local other=pose(1.21-.47*approach,
    -.416+.68*approach+.079*sin(2.37*t),.18-.27*approach,pi+.181*cos(t),0,.126*sin(t*1.63),.584)
  local x,y,z=greeting(m,t)
  local X,Y,Z=greeting(other,t+.81)
  local nod=smooth(.39,.712,u)*smooth(.97,.763,u)
  other[4]=other[4]+(x-X+.043)*nod
  other[8]=other[8]+(y-Y+.009)*nod
  other[12]=other[12]+(z-Z)*nod
  horse(other,t+.81,{1.31,.72,.23},true)
  light(-.94,.93,-1.12,4.1,1.14,.81,.51)
  local r=rng(4524)
  for j=1,147 do
    local x,y,z=r(-2.4,2.4),r(-1.1,1.2),r(.4,2.3)
    local q=r(tau)
    sprite(x+.15*sin(q+t*.7),y+.033*t,z,r(.004,.019),1.37,1.07,.384,.66+.31*cos(2*t+q),3,3)
  end
  particles(257,t,2130,0,0,1.21,7,4.31,9.14,{.77,.91,.44},.009,.23)
  bubbles(433,t,29,pose(.56,-1.18,.71),{1.04,1.07,.68},.22,2.9,.22,.016)
end
return scene
