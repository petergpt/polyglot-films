-- 15 / Daughter of the Tide. An ocean dragon exhales a flight of living lights.
local scene={}
local R=require('reef')
local coat,skin,horn,silk,jewel,enamel,pearlDust
local skull,mandible,iris,scale,fin,jowl
local ink={.0081,.004,.017}
local sapphire={.034,.121,.337}
local lagoon={.016,.41,.61}
local aquamarine={.127,1.97,1.63}
local amber={2.49,.73,.094}
local ember={1.16,.113,.047}
local bone={1.19,1.01,.74}
local vein={1.83,.48,.092}
local mist={.214,.462,.971}
local blushing={.91,.146,.259}
local knots={
 [-10]={-2.6,3.4,8.4},[-9]={-5.1,1.22,7.2},[-8]={-4.7,-.71,7.1},[-7]={-3.31,-1.49,6.14},
 [-6]={-.81,-1.9,4.01},[-5]={1.46,-1.55,2.83},[-4]={2.67,.27,2.09},[-3]={1.36,1.84,2.19},
 [-2]={-.937,2.07,3.19},[-1]={-3.11,1.21,3.79},[0]={-3.19,-.586,2.67},
 [1]={-1.996,-.61,1.43},[2]={-.84,.09,.463},[3]={-.27,.241,-.916},
 [4]={.587,-.156,-1.98},[5]={1.72,-.174,-2.143},[6]={2.87,.46,-1.87},
 [7]={3.63,.749,-.834},[8]={3.64,.69,.51},[9]={3.32,.341,1.76}}
local function curve(u)
  local k=floor(u)
  local f=u-k
  local function s(i)
    local a,b,c,d=knots[k-1][i],knots[k][i],knots[k+1][i],knots[k+2][i]
    return b+.5*f*(c-a+f*(2*a-5*b+4*c-d+f*(3*b-a-3*c+d)))
  end
  return s(1),s(2),s(3)
end
local length={}
local function measure()
  local x,y,z=curve(-9)
  length[-900]=0
  for i=-899,799 do
    local a,b,c=curve(i*.01)
    length[i]=length[i-1]+sqrt(sq(x-a)+sq(y-b)+sq(z-c))
    x,y,z=a,b,c
  end
  local origin=length[0]
  for i=-900,799 do length[i]=length[i]-origin end
end
local function atDistance(s)
  local a,b=-900,799
  while a+1<b do
    local mid=(a+b)//2
    if s<length[mid] then b=mid else a=mid end
  end
  local v=clamp((s-length[a])/(length[b]-length[a]))
  return curve((a+v)*.01)
end
local function path(t,d)
  local u=clamp(d/17.2)
  local s=1.402*t-d+.223*sin(t*.993)+.146
  local x,y,z=atDistance(s)
  local a=d*1.08-t*2.91
  return x+.182*sin(a)*u,y+.12*sin(a*1.17)*sqrt(u),z+.34*sin(a)*u
end
local function headFrame(t)
  local x,y,z=path(t,0)
  local a,b,c=path(t,-.084)
  local dx,dy,dz=unit(a-x,b-y,c-z)
  local yaw=atan(-dz,dx)
  local tilt=atan(dy,sqrt(dx*dx+dz*dz))
  local m=pose(x,y,z,yaw,0,tilt)
  return child(m,0,0,0,0,.147*sin(1.71*t),0)
end

local function prepareScale()
  -- Stagger the tesserae by half a cell and taper their crescent tips into one another.
  local bands=texture(672,672,function(u,v)
    local a=u*22
    local j=floor(a)
    local s=a-j-.5
    local b=v*14+.5*(j%2)
    local p=(b+.79*s*s)%1
    local q=.42+.51*smooth(.96,.18,p)+.34*sin(pi*(s+.5))
    local edge=(gauss((p-.944)*14)+.41*gauss((abs(s)-.48)*26))
    local noise0=noise(u*93,v*93,829,3)
    local fleck=.69+.47*noise0+.19*sin(j*4.91+floor(b)*2.69)
    local tone=q*fleck
    return tone+1.87*edge,tone+.496*edge,tone+.214*edge
  end)
  coat=material{texture=bands,spec=.41,back=.19,rough=.239,frequency=2.19,bump=.143,rim=.17,shine=.61,mirror=.15}
  skin=material{rough=.37,bump=.19,frequency=1.37,spec=.41,rim=.17,back=.21,shine=.58,emit=.093}
  horn=material{rough=.341,bump=.19,frequency=.914,spec=.22,rim=.191,back=.47,shine=.48,emit=.134}
  silk=material{back=.71,spec=.24,rim=.21,shine=.57,opacity=.83,rough=.191,bump=.12,emit=.231,shadow=0}
  jewel=material{spec=.79,rim=.091,shine=.87,mirror=.41}
  enamel=material{spec=.31,rim=.13,shine=.76,back=.41,emit=.33}
  pearlDust=material{unlit=1,opacity=.871,shadow=0}
  scale=ellipsoid(12,8,function(x,y,z)
    local f=1+.18*x
    local q=1+.31*sin(8*y)
    return x,y*f,z*(1-.41*x),q*.71,q*.9,q,1,0,0,.079
  end)
  fin=mesh(13,8,function(u,v)
    local r=v*(.24+.76*sin(pi*(u*.827+.065))^.52)
    local a=2.56*(u-.51)
    local q=.41+.59*sin(7*pi*u)^2
    return r*cos(a),r*sin(a),.17*sin(pi*v),q+.531,q*.98,q
  end)
end

local function faceGeometry()
  skull=mesh(66,61,function(u,v)
    local a=tau*u
    local y,z=sin(a),cos(a)
    local x=-.454+1.466*v
    local k=sqrt(max(0,1-abs(v*2-1)^6))
    local q=noise(x*7,y*4,z*4,3)
    local w=.47-.201*smooth(.431,.76,v)+.051*gauss((v-.891)*13)
    local r=k*(.959+.081*q)
    local crown=.09+.097*gauss((v-.42)*5)
    local h=y>0 and .329-.196*smooth(.39,.76,v)+.081*gauss((v-.931)*15) or .39-.23*smooth(.076,.641,v)
    local b=smooth(-.21,.74,y)
    local c=hue(lagoon,sapphire,b)
    local tint=.51+.39*q+.34*gauss((q-.51)*23)+.23*gauss((q-.61)*33)
    return x,crown+h*r*y-.081*v,r*w*z,c[1]*tint,c[2]*tint,c[3]*tint
  end,true)
  jowl=ellipsoid(61,36,function(x,y,z,u,v)
    local c=hue(lagoon,bone,smooth(-.21,-.71,y))
    local k=.74+.25*cos(x*27)^2
    return -.071+.469*x,-.114+.257*y,.358*z,c[1]*k,c[2]*k,c[3]*k
  end)
  mandible=ellipsoid(53,31,function(x,y,z)
    local k=.91-.14*x
    local c=hue({.32,.71,.72},bone,smooth(.11,-.71,y))
    return .421+.584*x,-.146-.042*x+.143*y*k,.337*z*k,c[1],c[2],c[3]
  end)
  iris=mesh(74,17,function(u,v)
    local a=u*tau
    local k=gauss((v-.57)*2.69)*(.81+.19*cos(41*a+v*3)+.17*sin(61*a-v*2))
    local c=hue(amber,{1.62,.194,.043},smooth(.36,.91,v))
    local r=.018+.111*v
    return r*cos(a),r*sin(a),.055*(1-v*v),c[1]*k,c[2]*k,c[3]*k,1,u,v,.861+.49*k
  end,true)
end

function scene.prepare()
  measure()
  R.build()
  prepareScale()
  faceGeometry()
end

local count=204
local function spine(t)
  local coords={}
  local p=headFrame(t)
  local zx,zy,zz=p[3],p[7],p[11]
  for i=0,count do
    local v=i/count
    local d=17.2*v
    local x,y,z=path(t,d)
    local a,b,c=path(t,d+.02)
    local dx,dy,dz=unit(x-a,y-b,z-c)
    if i==0 then dx,dy,dz=p[1],p[5],p[9] end
    local yx,yy,yz=unit(cross(zx,zy,zz,dx,dy,dz))
    zx,zy,zz=cross(dx,dy,dz,yx,yy,yz)
    local m=affine(x,y,z,dx,dy,dz,yx,yy,yz,zx,zy,zz)
    local r=.396*(.617+.383*smooth(0,.71,d))*sqrt(1-.999*v^1.73)*(1+.14*sin(3.83*v)-.24*v)
    local intensity=gauss((d-4.06*(t-2.96))*.87)
    coords[i]={m=m,r=r,shine=intensity}
  end
  return coords
end
local function train(path,t)
  local skinMesh=mesh(52,count,function(u,v,i,j)
    local p=path[j]
    local a=u*tau
    local y,z=sin(a),cos(a)
    local r=p.r*(1+.019*cos(8*a)*sin(v*31))
    local x,y0,z0=transform(p.m,0,1.14*r*y,r*z)
    local belly=smooth(-.61,-.793,y)
    local side=gauss((y-.017)*13)
    local c=hue(hue(lagoon,sapphire,smooth(-.41,.87,y)),bone,belly)
    c=hue(c,amber,clamp(.47*side+.64*p.shine))
    local q=.71+.29*cos(v*141)^2
    return x,y0,z0,c[1]*q,c[2]*q,c[3]*q,1,u,v*9,.074+.57*side+.21*belly+.38*p.shine
  end,true)
  put(nil,skinMesh,coat)
  local sail=mesh(10,count,function(u,v,i,j)
    local p=path[j]
    local r=p.r
    local d=(.89+.24*sin(v*19+2*t)+.26*cos(tau*17*v)^2)*r
    local x,y,z=transform(p.m,-.28*u,r*1.036+d*u,.29*r*u*sin(t*3-v*52))
    local q=.51+.49*cos(v*51*pi)^4
    local c=hue(ember,amber,u^2)
    return x,y,z,c[1]*q,c[2]*q,c[3]*q,1,u,v,.16+.56*u+.71*p.shine
  end)
  put(nil,sail,silk)
  for i=3,count-1,2 do
    local p=path[i]
    for side=-1,1,2 do
      local m=p.m
      local r=p.r
      local c=tint(hue(aquamarine,amber,p.shine),.73+.19*sin(3*t-i*.31))
      local h=sin(i*.41+t)*.036
      bead(m,gleam,c,0,h,side*r,.039,.031,.029,0,0,0,pearl)
      point(m,0,h,side*(r+.019),.169,c,.56,3,13)
      for k=1,3 do
        local a=.277+.311*(k-1)
        local l=p.r*.894
        local col=hue(lagoon,amber,p.shine*.68)
        put(child(m,0,1.11*l*sin(a),side*l*cos(a),.051,-side*a,.156,.139,.34*r,.196*r),scale,skin,col)
      end
    end
    if i%4==3 then
      local q=tube(6,9,function(v)
        local c=hue(ember,amber,v)
        return -.41*v, p.r*(.88+.94*v),.046*v*sin(t*2-i*.29),.042*(1-.98*v),c[1],c[2],c[3],.46
      end)
      put(p.m,q,horn)
    end
  end
end

local function crown(m,side,t)
  local function stalk(v)
    return -.123-.741*v+.043*sin(tau*v),.301+.781*v+.097*sin(3*pi*v),side*(.197+.243*v+.073*sin(5*v))
  end
  local main=tube(11,32,function(v)
    local x,y,z=stalk(v)
    local c=hue({.41,.13,.048},amber,v^.93)
    return x,y,z,.107*(1-.974*v^.81),c[1],c[2],c[3],.37*v
  end)
  put(m,main,horn)
  for i=1,4 do
    local w=i*.163
    local x,y,z=stalk(w)
    local d=(i%2==0 and 1 or -1)
    local prong=tube(8,13,function(v)
      local c=hue({.834,.29,.043},bone,v^2)
      return x-.21*v+.14*v*d,y+(.43+.143*d)*v,z+side*.19*sin(2*v),
        .045*(1-.957*v)^.87,c[1],c[2],c[3],.19+.66*v
    end)
    put(m,prong,horn)
  end
end
local function fins(m,t,side,b)
  for layer=1,2 do
    local function shape(u,v)
      local k=.5+.5*sin(pi*u)
      local a=-.71+1.63*u+.113*sin(2.66*t+layer-u*4)
      local q=layer==1 and .914 or .679
      local l=q*v*(.74+.49*k+.16*sin(11*pi*u)^2)
      local flank=.58+.36*sin(2.07*t+layer)+.31*b
      local x=-.13-.21*layer-l*cos(a)
      local y=.04+l*sin(a)+.216*sin(v*pi+.17)
      local z=side*(.311+l*flank*(.74+.26*k)+.129*v*sin(t*3.76+v*4+u))
      return x,y,z
    end
    local membrane=mesh(65,15,function(u,v)
      local x,y,z=shape(u,v)
      local c=hue(hue(blushing,ember,v),amber,v^5)
      local q=.45+.55*cos(11*pi*u)^2
      return x,y,z,c[1]*q,c[2]*q,c[3]*q,1,u,v,.31+.42*b
    end)
    put(m,membrane,silk)
    for j=0,11 do
      local ray=tube(5,14,function(v)
        local x,y,z=shape(j/11,v)
        local c=hue({.39,.214,.196},amber,v^2)
        return x,y,z,.029*(1-.93*v),c[1],c[2],c[3],.19+.57*v
      end)
      put(m,ray,horn)
    end
  end
end

local function eyes(m,t,side)
  local e=child(m,.291,.181,side*.385,side==1 and .337 or pi-.337,.061,.13*side)
  bead(e,skin,sapphire,0,0,-.032,.221,.197,.103,0,0,0,ball)
  bead(e,jewel,ink,0,0,.013,.151,.141,.077)
  put(child(e,0,0,.073),iris,enamel)
  bead(e,jewel,ink,.027*side*sin(.89*t),-.006,.127,.039,.101,.027)
  bead(e,gleam,bone,-.033,.044,.151,.017,.019,.008,0,0,0,pearl)
  for i=1,3 do
    local brow=tube(9,27,function(v)
      local a=pi*v
      local c=hue(amber,hue(lagoon,sapphire,.41),v)
      return side*(.161*cos(a)-.213*v),.071+.056*sin(a)+.057*v+.032*i,.059-.169*v,
        (.041-.007*i)*(.48+.52*sin(a)),c[1],c[2],c[3],.14
    end)
    put(e,brow,skin)
  end
  local cheek=tube(7,26,function(v)
    local k=.31+.69*sin(pi*v)^.62
    return .327-.579*v,.014-.051*sin(pi*v)+.161*v*v,side*(.391+.077*sin(pi*v)),.027*k,
      .11+.91*v,.72-.17*v,.94-.79*v,.17+.34*v
  end)
  put(m,cheek,enamel)
  for j=1,7 do
    local q=j/8
    local x=.211-.423*q
    local y=-.061+.061*q*q
    local z=.411+.036*sin(q*pi)
    local k=.81+.27*sin(t*2.76+q*6)
    bead(m,enamel,tint(amber,k*.681),x,y,side*z,.021,.019,.019,0,0,0,pearl)
  end
end
local function face(m,t,b)
  put(m,skull,skin)
  put(m,jowl,skin)
  local jaw=child(m,0,-.064*b,0,0,0,-.169*b)
  put(jaw,mandible,horn)
  bead(m,skin,ink,.589,-.106-.103*b,0,.409,.049+.119*b,.243)
  bead(jaw,skin,{.31,.036,.061},.674,-.136,0,.267,.079,.219)
  for side=-1,1,2 do
    crown(m,side,t)
    fins(m,t,side,b)
    eyes(m,t,side)
    bead(m,horn,{.143,.425,.399},.831,.146,side*.177,.103,.069,.071,0,0,0,orb)
    bead(m,jewel,ink,.851,.183,side*.217,.052,.033,.031,0,0,-.24,pearl)
    local lip=tube(9,23,function(v)
      return .17+.779*v,-.049-.036*sin(v*pi),side*(.301-.119*v),(.037-.014*v)*(.39+.61*sin(pi*v)^.41)
    end)
    put(m,lip,horn,{.89,.593,.176})
    local under=tube(8,19,function(v)
      return .101+.781*v,-.146-.021*v,side*(.263-.091*v),(.031-.012*v)*(.41+.59*sin(pi*v)^.41)
    end)
    put(jaw,under,horn,bone)
    for j=1,8 do
      local w=j/9
      local tooth=tube(6,7,function(v)
        return .17+.782*w-.033*v,-.036-.036*sin(w*pi)-(.089+.051*w)*v,side*(.296-.151*w),.024*(1-.97*v)
      end)
      put(m,tooth,enamel,bone)
    end
    for j=1,2 do
      local whisker=tube(7,69,function(v)
        local l=1-.26*(j-1)
        local c=hue({1.94,.724,.218},aquamarine,smooth(.14,.73,v))
        local x=.737+.411*sin(4.32*v)-2.14*v*l
        local y=-.009-.041*(j-1)-.316*sin(5.01*v)*(.74+.41*j)+.259*v*sin(v*6.3-2.49*t+j*1.24)
        local z=side*(.201+.457*sin(2.441*v)+v*.594*l+.143*v*sin(5*v-t*2.67+j))
        return x,y,z,(j==1 and .027 or .018)*(1-.931*v)^.873,c[1],c[2],c[3],.271+.56*v
      end)
      put(m,whisker,enamel)
    end
  end
  for j=1,9 do
    local x=-.23+.068*j
    local q=.114+.067*sin(pi*j/11)
    put(child(m,x,.468-.43*x*x-.064*smooth(.19,.461,x),0,0,0,.34,q*.73,q*.41,q*.51),scale,horn,tint(amber,.37+.44*b))
  end
end

local function lights(t)
  local rand=rng(91)
  for i=1,67 do
    local birth=3.33+rand(.861)
    local age=t-birth
    local m=headFrame(birth)
    local a=rand(tau)
    local v=rand(1.33,2.87)
    local r=rand(.37,1.31)
    local size=rand(.019,.054)
    local c=hue(amber,{2.41,1.37,.631},rand())
    if age>0 then
      local h=age*v
      local x,y,z=transform(m,.872+.84*h,-.211+r*age*sin(a+1.3*age),r*age*cos(a+1.3*age))
      local p=pose(x+1.21*age,y+.67*age^2,z+.76*age^2,.56*sin(t+a),a,.47*t+a,size)
      local k=smooth(0,.123,age)*smooth(2.91,1.32,age)
      point(p,0,0,0,size*3.94,c,.31*k,3,11)
      point(p,0,0,0,size*.836,c,.83*k,0,3)
      for side=-1,1,2 do
        put(child(p,0,0,0,0,side*sin(11*t+a),side*1.71,2.31,1.19,1.49),fin,pearlDust,c,.67*k)
      end
    end
  end
end
function scene.camera(t,u)
  local x,y,z=path(t,0)
  return {eye={-1.379+4.17*u,.51-.73*sin(3*u),-7.14+.161*sin(4.73*u)},at={x*.71+.16,.073+.123*sin(1.42*t),.1},
    fov=60.3+.89*sin(t)+1.11*smooth(4.71,5.91,t),roll=.041*sin(1.26*t),
    sun={-.26,.84,.37},key={.63,1.04,1.14},fill={.21,.35,.47},top={.27,.27,.74},
    haze={.016,.011,.093},density=.079,absorb={1.57,1.14,.91},sky=.61,shafts=.861,shaftTint={.151,.21,.741},
    breaks=.49,caustic=.69,causticSize=5.13,exposure=1.29,bloom=.334,contrast=1.24,vignette=.67,scatter=.14,
    focus=6.96+z,lens=.011,shadows=0,grain=.81}
end
function scene.frame(t,u)
  local chain=spine(t)
  local m=headFrame(t)
  local b=.073+.061*sin(t*2.74)+.91*smooth(2.96,3.44,t)*smooth(4.641,4.23,t)
  train(chain,t)
  face(m,t,b)
  lights(t)
  lamp(m,.91,-.14,0,2.31,tint(amber,1.49*b))
  lamp(m,.213,.74,-1.47,4.31,{.743,.79,1.23})
  lamp(m,-1.03,.81,.91,3.41,{1.62,.26,.117})
  R.pinnacles(15,37,0,-11,12,15,14.71,3.29,{.061,.124,.26})
  local rand=rng(822)
  for i=1,17 do
    local x,z=rand(-9,9),rand(6.81,10.34)
    local y=rand(-5.7,-2.81)+.631*abs(x)
    local s=rand(.74,1.73)
    local g=pose(x,y,z,rand(-.52,.46),.22,-.17+.091*sin(1.61*t+i),s)
    R.multi(R.fans[2],g,R.soft,tint(hue(mist,blushing,rand()),.61))
    put(child(g,0,-3.61,0,.41,.011,.133,1.041,4.67,.87),R.rocks[i%4+1],R.stone,{.044,.083,.147})
    for j=1,11 do
      local a=rand(tau)
      local c=tint(mist,.57+.431*sin(2*t+j)^2)
      point(g,.641*cos(a),.87+.63*sin(a),rand(-.29,.29),rand(.017,.071),c,.69,3,4)
    end
  end
  particles(145,t,3617,0,.33,1.94,18,12,17,{.137,.73,.99},.013,.81)
  particles(734,t,649,-1,.61,1.31,17,9,15,{1.41,.33,.184},.021,.54)
end
return scene
