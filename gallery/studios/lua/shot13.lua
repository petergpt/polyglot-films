-- 13 / Blue Hour. A sprint beneath a broken ceiling of pack ice.
local scene={}
local pack,glacier,feather,horn,body,bill,toes,eye,tail
local ink={.0071,.0091,.012}
local blue={.022,.041,.067}
local white={.88,.97,1.13}
local saffron={1.51,.41,.028}

-- Build a clipped convex cell around each floe seed. The uncapped gaps admit daylight.
local function partition(sites)
  local polys={}
  for j,p in ipairs(sites) do
    local x,z=p[1],p[2]
    local shape={{-3,-3},{3,-3},{3,3},{-3,3}}
    for i,q in ipairs(sites) do
      local a,b=q[1]-x,q[2]-z
      if i~=j and abs(a)<6 and abs(b)<6 then
        local h=.5*(a*a+b*b)
        local prev=shape[#shape]
        local c=a*prev[1]+b*prev[2]-h
        local out={}
        for _,v in ipairs(shape) do
          local k=a*v[1]+b*v[2]-h
          if (c<0)~=(k<0) then
            local u=c/(c-k)
            out[#out+1]={lerp(prev[1],v[1],u),lerp(prev[2],v[2],u)}
          end
          if k<0 then out[#out+1]=v end
          prev,c=v,k
        end
        shape=out
      end
    end
    polys[#polys+1]=shape
  end
  return polys
end

local function buildIce()
  local rand=rng(1982)
  local sites={}
  for z=-2,10 do
    for x=-10,10 do
      sites[#sites+1]={2.18*x+rand(-.89,.89),2.18*z+rand(-.89,.89)}
    end
  end
  pack={}
  for n,shape in ipairs(partition(sites)) do
    local cx,cz=table.unpack(sites[n])
    local thickness=rand(.44,1.48)+smooth(7.41,18.3,cz)*rand(.56,3.12)
    local scale=rand(.903,.996)
    local shift=rand(.17,.51)
    local facets=#shape
    local floe=mesh(facets*4,11,function(u,v,i,j)
      local k=floor(i/4)
      local p,q=shape[k%facets+1],shape[(k+1)%facets+1]
      local s=i%4*.25
      local r=({.001,.24,.51,.72,.84,.88,.91,.94,.96,.98,1,1})[j+1]*scale
      local d=({1.07,1,1,1,.99,.93,.91,.86,.66,.53,.44,0})[j+1]
      local ax=lerp(p[1],q[1],s)*r
      local az=lerp(p[2],q[2],s)*r
      local x,z=cx+ax,cz+az
      local a=noise(x*.74,z*.74,823,4)
      local b=noise(x*3.47,z*3.47,n*.936,3)
      local c=.47+.41*a+.37*b
      local bottom=4.16-d*thickness-.21*a-.097*b-r*.027*sin(12*u)
      local glow=smooth(.28,.89,v)
      local t=clamp((1.39-thickness)*.89)
      local l=c*(.58+t*.53)*(.19+.71*glow)
      return x+shift*(1-d),bottom,z,l*(.49+.44*t),l*(.84+.34*t),l*(1.03+.31*t),
        1,x*.322,z*.316,.12+.34*t+.327*glow
    end,true)
    if abs(cz-(3.86+.17*cx+sin(cx*.81)*1.19))>1.61+1.63*smooth(3.68,7.11,cx) then pack[#pack+1]=floe end
  end
  local maps=texture(396,396,function(u,v)
    local x,y=u*2*pi,v*2*pi
    local a=noise(cos(x)*3,sin(x)*3,cos(y)*3,4)
    local b=noise(cos(y)*11,sin(y)*11,sin(x)*6,4)
    local c=gauss(41*(a-.536))*smooth(.27,.71,b)
    local d=.42+.74*a+.41*b+c*.74
    return d*d,d,d
  end)
  glacier=material{texture=maps,spec=.15,shine=.4,back=.64,rough=.55,bump=.36,frequency=.73,rim=.23,shadow=1}
end

local stations={
  {-1.086,.096,.018,.015},{-.928,.038,.071,.114},{-.78,.023,.149,.17},
  {-.542,-.012,.248,.247},{-.232,-.014,.302,.276},{.03,.002,.306,.276},
  {.251,.012,.277,.229},{.399,.047,.207,.173},{.497,.067,.174,.152},
  {.608,.082,.173,.158},{.732,.079,.171,.147},{.859,.066,.133,.123},
  {.934,.053,.074,.083},{.967,.038,.027,.024}}
local function fishProfile(v)
  local t=(#stations-1)*v
  local k=floor(t)+1
  local a,b,c,d=stations[max(1,k-1)],stations[k],stations[min(#stations,k+1)],stations[min(#stations,k+2)]
  local f=t+1-k
  local function cubic(i)
    local A,B,C,D=a[i],b[i],c[i],d[i]
    return B+.5*f*((C-A)+f*(2*A-5*B+4*C-D+f*(3*B-A-3*C+D)))
  end
  return cubic(1),cubic(2),cubic(3),cubic(4)
end
local function warmPatch(x,y,h)
  local a=gauss((x-.574+.29*(y+.016))/.097)*gauss((y+.007)/.102)
  local b=smooth(-.05,-.47,h)*gauss((x-.42)/.192)
  return max(smooth(.27,.69,a),b)
end
local function prepareBird()
  feather=material{spec=.114,rough=.273,frequency=2.8,bump=.087,shine=.75,rim=.061,back=.031,wrap=.16}
  horn=material{spec=.23,rim=.046,shine=.63,back=.24,rough=.13}
  eye=material{spec=.67,shine=.93,rim=.04,mirror=.23}
  body=mesh(79,78,function(u,v)
    local a=u*tau
    local x,cy,ry,rz=fishProfile(v)
    local h=sin(a)
    local y=cy+h*ry
    local z=rz*cos(a)
    local patch=warmPatch(x,y,h)
    local base=hue(blue,ink,smooth(.08,.49,x))
    local demarcation=-.11+.19*gauss((x+.42)*2)-.49*gauss((x-.397)/.21)-.61*smooth(.42,.65,x)
    local breast=smooth(.026,-.034,h-demarcation)*smooth(.617,.491,x)*smooth(-.91,-.53,x)
    local c=hue(hue(base,white,breast),saffron,patch)
    local k=.91+.13*noise(5*x,19*y,13*z,3)+.046*cos(32*tau*v+3*sin(4*a))
    return x,y,z,k*c[1],k*c[2],k*c[3],1,u,v,.044+.145*patch
  end,true)
  bill=mesh(31,26,function(u,v)
    local a=tau*u
    local x=.818+.477*v
    local radius=(1-.943*v^.987)*(.89+.11*cos(5*v))
    local y=.046-.021*v-.064*v^5+.069*radius*sin(a)
    local z=.083*radius*cos(a)
    local amber=smooth(-.17,-.49,sin(a))*smooth(.11,.31,v)*smooth(.94,.71,v)
    local c=hue(ink,{1.43,.191,.053},amber)
    return x,y,z,c[1],c[2],c[3],1,u,v,.24*amber
  end,true)
  toes=mesh(32,11,function(u,v)
    local a=tau*u
    local q=.053+.039*v
    local w=sin(a)
    local taper=smooth(1,.78,v)
    local k=1-.09*sin(7*pi*v)^2
    local c=hue(ink,{.073,.041,.031},smooth(.11,-.71,w))
    return -.22*v-.067*v^6*(1+cos(cos(a)*5.91)),.024*w*k*taper,q*cos(a),c[1],c[2],c[3]
  end,true)
  tail=mesh(15,7,function(u,v)
    local k=(u-.5)*2
    return -.727-.39*v+.127*v*k*k,.054+.049*v+.016*cos(7*u*tau),k*(.116-.025*v)
  end)
end
function scene.prepare()
  buildIce()
  prepareBird()
end

local function penguin(m,t,phase,detail)
  put(m,body,feather)
  put(m,bill,horn)
  put(m,tail,feather,blue)
  local wave=t*6.07-.383*sin(2*t+phase)+phase
  local glide=1-.67*smooth(2.43,3.16,t)*smooth(4.18,3.22,t)
  for side=-1,1,2 do
    local e=child(m,.762,.097,.149*side)
    bead(e,eye,ink,0,0,0,.034,.031,.016,0,0,0,detail and orb or pearl)
    if detail then
      bead(e,gleam,white,.011,.011,.014*side,.006,.006,.005,0,0,0,pearl)
      local seam=tube(4,17,function(v)
        local h=.861+.366*v
        return h,.033-.013*v-.031*v^5,side*(.082-.069*v^.594),.0037
      end)
      put(m,seam,horn,ink)
    end
    local pad=child(m,-.819,-.086,.103*side,.11*side,.013,.13+.123*sin(3.51*t+phase))
    bead(pad,feather,blue,0,0,0,.146,.059,.069,0,0,0,pearl)
    put(child(pad,-.039,0,0),toes,horn)
    local wing=mesh(detail and 23 or 13,detail and 29 or 14,function(u,v)
      local a=tau*u
      local w=wave-1.04*v
      local angle=.16+.831*glide*sin(w)
      local attack=.31*cos(w)*glide+.17*v
      local chord=(.151+.022*sin(pi*v)-.082*v)*sqrt(1-.998*v^4)
      local d=chord*cos(a)
      local e=.047*(1-.92*v)*sin(a)+d*attack+.026*sin(pi*v)
      local span=.079+.719*v
      local x=.231-.284*v-.461*v*v+d
      local y=-.026+span*sin(angle)+e*cos(angle)
      local z=side*(.151+span*cos(angle)-e*sin(angle))
      local underside=smooth(.11,-.47,sin(a))*smooth(.86,.2,cos(a))
      local edge=smooth(-.73,-.962,cos(a))
      local c=hue(ink,white,max(underside,edge*.81))
      return x,y,z,c[1],c[2],c[3]
    end,true)
    put(m,wing,feather)
  end
end
local function course(t,id)
  local phase=id*.91
  local x=t*2.34-6.64
  local y=-.19+.41*sin(1.379*t-1.164+phase)+1.69*smooth(4.41,6.63,t)
  local z=.54+1.344*cos(.99*t+phase*.32)
  if id==0 then
    local dive=smooth(4.68,6.27,t)
    y=y+1.07*dive
    z=z+1.81*dive
  end
  if id>0 then
    x=x+(id%2==1 and 1 or -1)*(.76+id*.36)+sin(t*.83+id)
    y=y+1.48*cos(id*3.9)+.11*id-.47-.61*smooth(4.07,6,t)
    z=z+2.17+1.39*id
  end
  return x,y,z
end
local function swim(t,id)
  local x,y,z=course(t,id)
  local X,Y,Z=course(t+.014,id)
  local yaw=atan(z-Z,X-x)
  local rise=atan(Y-y,sqrt(sq(X-x)+sq(Z-z)))
  local bank=.43*sin(1.94*t+.87*id)+.29*smooth(4.53,5.57,t)
  local m=pose(x,y,z,yaw,0,rise)
  return child(m,0,0,0,0,bank,0)
end
local function wake(t,id)
  local rand=rng(518+id)
  for j=1,id==0 and 733 or 234 do
    local age=(rand()+t*.727)%1
    local q=age*1.42
    local m=swim(t-q,id)
    local angle=rand(tau)+age*3.17
    local d=rand(.063,.241)*(.78+2*age)
    local r=rand()^3*.018+.004
    local k=rand(.56,1.24)*smooth(0,.076,age)*smooth(1,.236,age)
    local xx=-.804+.19*age*rand()
    point(m,xx,d*sin(angle)+.61*age^2,d*cos(angle),r,white,k,2)
    point(m,xx,d*sin(angle)+.61*age^2,d*cos(angle),r*.76,white,k*.39,0,1)
  end
end
function scene.camera(t,u)
  local x,y,z=course(t,0)
  return {eye={x+.61+.34*sin(t*.86),-.991+.19*sin(t)+.34*u,-4.37+.29*sin(1.17*t)},
    at={x+.21,y+.196,z},fov=58.1+.72*cos(t),roll=.039*sin(1.26*t),
    sun={.217,.557,.81},key={1.04,1.45,1.87},fill={.33,.46,.79},top={.23,.91,1.63},
    haze={.001,.061,.219},density=.075,absorb={2.11,1.22,.98},shafts=.62,shaftTint={.21,.69,1.13},
    breaks=1.07,sky=.81,caustic=.87,causticSize=4.71,contrast=1.34,bloom=.41,exposure=1.23,glint={5.71,6.72,6.98},
    vignette=.59,focus=4.128+z,lens=.009,scatter=.081,shadows=1344,shadowWidth=19,shadowAt={0,.67,1.47},grain=.77}
end
function scene.frame(t,u)
  for _,shape in ipairs(pack) do put(nil,shape,glacier) end
  for i=0,7 do
    local m=swim(t,i)
    penguin(m,t,.77*i,i<2)
    wake(t,i)
  end
  local x,y,z=course(t,0)
  light(x-1.23,y-1.71,z-2.87,6.29,.68,.83,1.01)
  for j=1,11 do
    local px=-8+1.54*j
    local pz=3.86+.17*px+sin(px*.81)*1.19
    local q=.53+.41*sin(3*t+.36*j)^2
    point(nil,px,4.61,pz,1.26,{.74,1.14,1.76},q,3,4)
  end
  particles(493,t,2917,0,.43,2.67,26,11,14,{.67,.91,1.3},.009,.34)
end
return scene
