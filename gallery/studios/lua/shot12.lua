-- 12 / A Visit to the Lily. A logarithmic shell and a crown of individually retracting cirri.
local scene={}
local R=require('reef')
local shell,lip,nacre,meat,hood,mantle,iris,viscera
local plume,petiole,fern
local chalk=rgb(0xffebca)
local bronze=rgb(0xad592c)
local ink={.012,.006,.004}
local goldLeaf={1.24,.61,.123}
local function chamber(u,v)
  local a=tau*u
  local strip=(v-1)*15.1
  local r=.943*exp(.175*strip)*(.01+.99*smooth(-15.1,-12.71,strip))
  local angle=strip-1.37
  local tilt=.17*sin(a)^2
  local d=cos(a)*.591*(1+tilt)
  local t=angle+.107*max(0,cos(a))^2+.008*sin(23*strip)*sin(a)^2
  return r*(1+d)*cos(t),r*(1+d)*sin(t),r*.498*sin(a)*(1+.184*cos(a))
end

local function prepareShell()
  local bands=texture(512,896,function(u,v)
    local a=tau*u
    local phase=(v-1)*15.1
    local s=cos(a)
    local n=noise(s*11,phase*7.1,127,4)
    local f=noise(s*48,phase*17,371,4)
    local fade=smooth(-.53,.23,s+.31*(n-.5))
    local b=21.23*phase+3.48*cos(a)-4.09*sin(s*2.14)+1.67*sin(5*phase+.8*s)
    b=b+(n-.5)*2.82+.483*sin(b*1.498+s*5.3)
    local band=cos(b)
    local fine=.041*cos(b*11)+.071*(f-.48)
    local strip=smooth(.43,-.37,band-.53*s-(n-.5)*1.4)*fade
    local border=smooth(.42,-.19,band-.47*s-.32)*fade
    local speck=max(.57,1+fine-.17*border+.23*(f-.51))
    local a0=lerp(1.25,.77-.23*n,strip)
    local b0=lerp(1.03,.084+.076*f,strip)
    local c0=lerp(.91,.012+.047*n,strip)
    local centre=smooth(-.58,-1,s)
    local shade=speck*min(1,.71+phase*.041+.32)
    return shade*a0,shade*(b0+.143*centre),shade*(c0+.261*centre)
  end)
  nacre=material{texture=bands,shine=.73,spec=.33,rim=.093,mirror=.083,bump=.081,rough=.128,frequency=1.24,back=.11}
  shell=mesh(76,341,function(u,v)
    local x,y,z=chamber(u,v)
    local q=.36+.64*smooth(.39,.87,v)
    local s=smooth(.64,.93,v)
    return x,y,z,q,q,q,1,u,v,.037*s
  end,true)
  lip=tube(12,112,function(u)
    local x,y,z=chamber(u,1)
    return x,y,z,.027+.009*cos(tau*u)^2
  end)
end

local function prepareMantle()
  local spots=texture(276,218,function(u,v)
    local x=cos(u*tau)
    local y=sin(u*tau)
    local k=noise(x*7.1,y*8.14,13*v,3)
    local q=noise(x*18,y*19,37*v,3)
    local a=smooth(.469,.587,k+.24*(q-.54))
    local b=.61+.52*q
    return b*(.48+.69*a),b*(.096+.64*a),b*(.044+.49*a)
  end)
  mantle=material{texture=spots,spec=.19,shine=.69,bump=.39,rough=.62,rim=.07,back=.41,frequency=2.71}
  meat=material{spec=.21,shine=.53,back=.21,rough=.42,bump=.17,rim=.11,emit=.042}
  viscera=ellipsoid(49,32,function(x,y,z,u,v)
    local q=.89+.14*noise(x*3,y*3,z*3,4)
    return .51+.573*x,-.921+.427*y*q,z*.449*q
  end)
  hood=ellipsoid(56,36,function(x,y,z,u,v)
    local q=.967+.086*noise(4*x,y*6,z*4,4)
    return .716+.605*x,-.572+.271*y*q-.169*x*x+.021*x,z*.451*q*(1-.21*x)
  end)
  iris=mesh(58,12,function(u,v)
    local r=.031+.104*v
    local k=(.75+.19*sin(u*tau*23+v)+.16*cos(u*tau*31+v*6))*(.21+.73*sin(v*pi))
    local l=.34+.64*smooth(.34,.67,cos(u*tau+.4))
    return r*cos(tau*u),r*sin(tau*u),-.07*(1-v*v),1.13*k,.74*k,.41*l*k
  end,true)
end

local function prepareLily()
  fern=material{back=.61,rough=.41,bump=.22,spec=.14,rim=.071,emit=.21}
  petiole=tube(10,87,function(v)
    local ripple=.71+.42*cos(tau*v*39)^2
    return .14*sin(tau*v),v*2.97-2.97,.111*cos(tau*v),
      .059*ripple+.041*(1-v)^5,.81*ripple,.61*ripple,.29*ripple
  end)
  plume={}
  local function path(v)
    local a=1.92*v+.67*v^6
    return .374*(1-cos(a)),.781*sin(a)+.073*v,.107*sin(pi*v)
  end
  plume[#plume+1]=tube(5,27,function(v)
    local x,y,z=path(v)
    local q=.47+.53*sin(v*36*pi)^2
    return x,y,z,.034*(1-.89*v),.71*q,.57*q,.34*q
  end)
  for j=1,28 do
    local v=.03+j*.032
    local x,y,z=path(v)
    local a=1.92*v+.67*v^6
    for side=-1,1,2 do
      local reach=.187*(.36+.64*sin(pi*v))
      plume[#plume+1]=mesh(1,4,function(u,t)
        local p=reach*t
        local d=(u-.5)*.024*(1-t^.91)
        local q=.47+.53*t
        return x+.42*p*sin(a)+d*cos(a),y+p*.62*cos(a)-d*sin(a),z+side*p*(1-.21*t),
          q*1.41,q*.94,q*.44
      end)
    end
  end
end
function scene.prepare()
  R.build()
  prepareShell()
  prepareMantle()
  prepareLily()
end

local function head(m,t,hide)
  put(child(m,-.07*hide,0,0),viscera,meat,rgb(0xeaad7d))
  put(child(m,-.12*hide,.033*hide,0,0,0,-.104*hide),hood,mantle)
  for side=-1,1,2 do
    local e=child(m,.657,-.859,.411*side,side<0 and -.12 or pi+.12,.036,.19)
    bead(e,mantle,chalk,0,0,.046,.222,.214,.128,0,0,0,ball)
    bead(e,wet,ink,0,0,-.028,.153,.153,.061)
    put(child(e,0,0,-.054),iris,meat)
    bead(e,blackGlass,ink,.012*sin(1.7*t),-.021,-.117,.069,.081,.029)
    bead(e,gleam,chalk,.006,.013,-.146,.014,.014,.008,0,0,0,pearl)
    for k=1,5 do
      local ruffle=tube(7,19,function(v)
        local x=.097+.21*v
        local y=-.173+.078*k-.097*v+.043*sin(pi*v+.43*k)
        return x,y,.004+.106*v-.078*sin(pi*v),.029-.007*v
      end)
      put(e,ruffle,meat,rgb(0xd08a5a))
    end
    local fold=tube(8,27,function(v)
      local a=-.47*pi+1.41*pi*v
      local q=.71+.27*cos(7*a)
      return .174*cos(a),.164*sin(a),-.058,.019+.017*v,q,q*.63,q*.37
    end)
    put(e,fold,meat)
  end
  local rng=rng(132)
  for j=1,62 do
    local a=j*2.39996
    local r=.137+.194*sqrt(j/62)
    local len=rng(.517,1.23)*(.91+.19*sin(a))
    local l=1-hide*(.41+.23*rng())
    local p=rng(tau)
    local loss=.034+rng(.016)
    local spread=rng(.36,.82)
    local tentacle=tube(6,22,function(v)
      local q=v*l
      local reach=.864-.079*hide+q*len
      local wobble=.123*sin(3.81*t+p-4.71*v)+.097*cos(t*4.71+4*a-8.6*v)
      local angle=a+q*wobble+.31*hide*v
      local d=r*(1+q*spread)*(1-.37*hide*v)
      local x=reach-.18*q^4*(1+.36*sin(t*3+p))
      local y=-1.026+d*sin(angle)+q*(wobble-.041)-.097*q*q
      local z=d*cos(angle)+q*.11*cos(t*2.21+4*a-5*v)
      local thick=loss*(1-.89*v^.75)*(.95+.051*cos(v*16*pi))
      local k=smooth(.21,.96,v)
      local c=.71+.24*cos(11*pi*v)^2
      return x,y,z,thick,c*(.81+.49*k),c*(.39+.54*k),c*(.27+.46*k),.07+.083*k
    end)
    put(m,tentacle,meat)
  end
  local siphon=tube(15,16,function(v)
    local r=.106-.04*v+.027*v^9
    return .534+.531*v,-1.209-.206*sin(v*1.81),-.071,r
  end)
  put(m,siphon,meat,rgb(0xd88957))
  bead(m,meat,rgb(0xdd9a61),1.059,-1.408,-.071,.032,.098,.102,0,0,-.18)
  bead(m,meat,ink,1.092,-1.408,-.071,.013,.071,.078,0,0,-.18)
end

local function lily(m,t,seed,c,arms,swat)
  local rand=rng(seed)
  put(m,petiole,fern,c)
  bead(m,meat,c,0,-.012,0,.181,.152,.178)
  if arms>12 then
    for i=1,27 do
      local h=i/28
      local a=2.39996*i
      local y=2.97*(h-1)
      local r=.031+.04*h^8
      local rachis=tube(5,9,function(v)
        return .14*sin(h*tau)+.213*v*cos(a),y-.186*v+.107*v^4,.111*cos(h*tau)+.213*v*sin(a),r*(1-.94*v)
      end)
      put(m,rachis,fern,c)
    end
    for i=1,35 do
      local h=1-(i-.3)/35
      local a=i*2.39996
      local z=sqrt(1-h*h)
      bead(m,fern,c,z*.146*cos(a),-.17*h,z*.142*sin(a),.038,.074,.046,a,0,0,pearl)
    end
  end
  for j=1,arms do
    local a=j*tau/arms+.086*sin(t*1.64+j)+.013*seed
    local h=.097*sin(t*2.43+1.36*j)+rand(-.46,.52)+swat
    local r=rand(.74,1.23)
    R.multi(plume,child(m,.073*cos(a),0,-.073*sin(a),a,0,h,r),fern,c)
  end
end
local function swim(t,u)
  local jet=smooth(3.06,3.91,t)
  local back=smooth(3.68,6.29,t)
  local lean=.392+.097*sin(1.45*t)-.14*jet+.07*back
  return pose(-1.64+1.14*smooth(-.21,3.04,t)-1.36*jet-.83*back,
    .106-.263*sin(t*.91)+.34*jet+.143*back,.29-.31*sin(1.41*t)+.52*back,
    .26+.21*sin(t*1.82)+.13*jet,.039*cos(1.19*t),lean)
end
function scene.camera(t,u)
  local jet=smooth(3.178,4.93,t)
  return {eye={.91-.67*u-1.69*jet,.274+.337*sin(1.27*t),-5.81+.81*sin(pi*u)},
    at={.04+.19*sin(.61*t)-1.92*jet,-.17+.54*jet,0},fov=55.1-.7*sin(t),roll=-.03+.047*sin(t*1.03),
    sun={.49,.83,-.26},top={.15,.72,.85},haze={.004,.066,.139},fill={.21,.34,.42},key={1.36,1.06,.86},
    density=.094,absorb={1.49,1.14,.89},shafts=.91,breaks=.51,shaftTint={.13,.47,.52},caustic=.67,causticSize=3.91,
    vignette=.71,exposure=1.25,bloom=.27,contrast=1.24,lens=.021,focus=5.5-.81*sin(pi*u)+.33*jet,
    grain=.76,scatter=.14,shadows=1200,shadowAt={-.71,.13,0},shadowWidth=7.41}
end
function scene.frame(t,u)
  local m=swim(t,u)
  local hide=smooth(2.94,3.471,t)*smooth(5.46,3.64,t)
  put(m,shell,nacre)
  bead(m,meat,rgb(0x623527),0,0,0,.069,.069,.047)
  put(m,lip,meat,chalk)
  head(m,t,hide)
  local swat=smooth(2.29,3.07,t)*smooth(4.21,3.37,t)
  local primary=pose(2.31,-1.043,.04,.26,.21,.17+.12*sin(t*1.44)-swat*.19,1.23)
  lily(primary,t,241,{1.47,.513,.104},15,-swat*.51)
  local rand=rng(5821)
  local p={{.071,.184,.204},{.174,.249,.113},{.42,.132,.059},{.46,.27,.103}}
  for j=1,26 do
    local x,z=rand(-11,11),rand(3.37,13.7)
    local y=-2.38+rand(-1.31,2.81)
    local h=rand(.94,2.27)
    local a=rand(-.49,.41)+.063*sin(.91*t+j)
    local f=pose(x,y,z,rand(tau),rand(-.28,.32),a,h)
    lily(f,t,763+j,p[1+j%4],9,0)
  end
  R.pinnacles(251,37,0,-9,8.91,12.51,8.19,3.71,{.092,.134,.056})
  local pulse=gauss((t-3.073)*3.2)
  lamp(m,.71,1.83,-1.97,5.17,{1.12,.497,.176})
  lamp(m,1.61,-.83,-1.36,3.1,{.51+.13*pulse,.241,.136})
  for j=1,214 do
    local age=t-3.096-rand(.45)
    local x=rand(.91,1.67)
    local a=rand(tau)
    local r=rand(.003,.014)
    local v=rand(.52,1)
    if age>0 then
      local trail=swim(t-age)
      point(trail,1.07+x*age,-1.4+.71*age*cos(a),-.071+.49*age*sin(a),r,chalk,v*smooth(1.56,.33,age)*smooth(0,.113,age),0,2)
    end
  end
  particles(43,t,1721,0,0,.71,12,8,13,{.75,.61,.29},.007,.7)
  particles(251,t,271,-2,.14,-1.18,14,7,8,{.92,.54,.29},.018,.52)
end
return scene
