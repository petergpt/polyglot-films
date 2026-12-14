-- Le facteur des îles
-- Original six second miniature. All dimensions in metres, camera looks down -z.
package.cpath = ".work/?.so;"..package.cpath
local R = require "raster"
local W,H,first,count,total = tonumber(arg[2]),tonumber(arg[3]),tonumber(arg[4]),tonumber(arg[5]),tonumber(arg[6])
assert(W>0 and H>0 and first>=0 and count>=0 and first+count<=total)
local sin,cos,tan,asin,acos,atan,sqrt,abs,pi,exp = math.sin,math.cos,math.tan,math.asin,math.acos,math.atan,math.sqrt,math.abs,math.pi,math.exp
local min,max,floor,ceil = math.min,math.max,math.floor,math.ceil
local tau = pi*2
local function lerp(a,b,t) return a+(b-a)*t end
local function clamp(t) return min(1,max(0,t)) end
local function smooth(a,b,t) t=clamp((t-a)/(b-a)); return t*t*(3-2*t) end
local function peak(t,r) return exp(-t*t/(r*r)) end
local function noise(i) local h=((i*1664525+1013904223)&0xffffffff);h=((h~(h>>16))*0x45d9f3b)&0xffffffff;return ((h~(h>>16))&0xffffff)/0xffffff end
local Vmt={}
local function V(x,y,z) return setmetatable({x,y,z},Vmt) end
local O,X,Y,Z=V(0,0,0),V(1,0,0),V(0,1,0),V(0,0,1)
function Vmt.__add(a,b) return V(a[1]+b[1],a[2]+b[2],a[3]+b[3]) end
function Vmt.__sub(a,b) return V(a[1]-b[1],a[2]-b[2],a[3]-b[3]) end
function Vmt.__unm(a) return V(-a[1],-a[2],-a[3]) end
function Vmt.__mul(a,b)
 if type(a)=="number" then return V(a*b[1],a*b[2],a*b[3]) end
 return V(a[1]*b,a[2]*b,a[3]*b)
end
function Vmt.__div(a,b) return a*(1/b) end
local function dot(a,b) return a[1]*b[1]+a[2]*b[2]+a[3]*b[3] end
local function cross(a,b) return V(a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1]) end
local function len(a) return sqrt(dot(a,a)) end
local function unit(a) return a/max(.00000001,len(a)) end
local function rotate(a,n,t) return a*cos(t)+cross(n,a)*sin(t)+n*((1-cos(t))*dot(a,n)) end
local function xy(angle) return V(cos(angle),sin(angle),0) end
local function spline(points,s)
 local n=#points
 s=clamp(s)*(n-1)
 local j=min(floor(s)+1,n-1)
 local t=s-j+1
 local a,b,c,d=points[max(1,j-1)],points[j],points[j+1],points[min(n,j+2)]
 return b+((c-a)+((a*2-b*5+c*4-d)+(-a+b*3-c*3+d)*t)*t)*(.5*t)
end
local colors={}
local function C(hex)
 local c=colors[hex]
 if not c then c=V((((hex>>16)&255)/255)^2,(((hex>>8)&255)/255)^2,((hex&255)/255)^2);colors[hex]=c end
 return c
end
local function add(arr,a)
 local n=#arr
 arr[n+1],arr[n+2],arr[n+3]=a[1],a[2],a[3]
end
local function args(...)
 local arr={}
 for i=1,select("#",...) do
   local a=select(i,...)
   if type(a)=="table" then add(arr,a) else arr[#arr+1]=a end
 end
 return arr
end
local function ell(m,c,h,x,y,z,n,s) R.ball(m,c,X*x,Y*y,Z*z,h,n or 24,s or 15) end
local function ball(m,c,h,r,n) ell(m,c,h,r,r,r,n or 16,n and ((n+1)//2) or 10) end
local function pod(m,c,h,axis,l,w,d,n)
 local p=unit(axis)
 local q=unit(cross(abs(p[3])>.94 and Y or Z,p))
 R.ball(m,c,p*l,q*w,cross(p,q)*(d or w),h,n or 20,n and (n//2) or 12)
end
local function rod(m,a,b,c,r,s,n,closed) R.rod(m,a,b,r,s or r,c,n or 12,closed~=false) end
local function grid(m,u,v,fn,wu,wv)
 local arr={}
 for j=0,v-(wv and 1 or 0) do
  for i=0,u-(wu and 1 or 0) do
   local p,c=fn(i/u,j/v,i,j)
   add(arr,p);add(arr,c)
  end
 end
 R.grid(m,u+(wu and 0 or 1),v+(wv and 0 or 1),arr,wu,wv)
end
local function sweep(m,st,n,fn,closed,cap)
 local ar={}
 for i=0,st-(closed and 1 or 0) do
  local p,a,b,c=fn(i/st,i)
  add(ar,p);add(ar,a);add(ar,b);add(ar,c)
 end
 R.sweep(m,n,closed,cap~=false,ar)
end
local function pipe(m,points,c,r,n,total,axis)
 local st=total or (#points-1)*5
 local near=axis or Z
 sweep(m,st,n or 10,function(t)
    local p=spline(points,t)
    local f=unit(spline(points,t+.0005)-spline(points,t-.0005))
    if abs(dot(near,f))>.998 then near=abs(f[2])>.98 and X or Y end
    local q=unit(cross(near,f));near=cross(f,q)
    local rad=type(r)=="number" and r or spline(r,t)
    return p,q*rad,near*rad,c
 end)
end
local function ring(m,p,a,b,r,h,c,nu,nv,start,stop)
 local axis=unit(cross(a,b))
 sweep(m,nu or 72,nv or 8,function(u)
   local theta=lerp(start or 0,stop or tau,u)
   local d=a*cos(theta)+b*sin(theta)
   return p+d*r,d*h,axis*h,c
 end,not start)
end
local function box(m,p,a,b,d,c)
 for _,q in ipairs{{a,b,d},{b,d,a},{d,a,b}} do
  local e,f,g=table.unpack(q)
  for side=-1,1,2 do
   grid(m,1,1,function(u,v)return p+g*side+e*(u*2-1)+f*(v*2-1),c end)
  end
 end
end
local function bevel(m,p,d,c,r,l,facets)
 local f=unit(d);local a=unit(cross(f,abs(f[1])>.95 and Y or X));local b=cross(f,a)
 local k={{-1,.83},{-.95,.96},{-.84,1},{.84,1},{.95,.96},{1,.83}}
 sweep(m,5,facets or 24,function(_,i)
  local h=k[i+1]
  return p+f*(l*h[1]),a*(r*h[2]),b*(r*h[2]),c
 end)
end

local T,travel,cadence,crank,turn,bob
local cam,up,right,forward,focus,solar
local sweepMat,dropletMat,vaneMat,wall,flat,lit,plaster,stone,paint,brass,chrome,rubber,leather,plume,silk,horn,glass,water,mist
local red,vermilion,steel,gold,cream,black=C(0xe21c2c),C(0xff4331),C(0xb1d0dc),C(0xe8ab50),C(0xffe8b4),C(0x142339)
local radius,gear,span=.596,1.625,1.066
local function setup(frame)
 T=frame*6/total
 local crosswind=smooth(2.72,3.42,T)-smooth(3.65,4.94,T)
 cadence=T*.858-.062*(smooth(2.97,3.84,T)-smooth(4.14,5.54,T))
 crank=.28-tau*cadence
 turn=-tau*cadence*gear
 travel=-turn*radius
 bob=sin(2*crank+.25)
 local swing=1-smooth(-.2,3.09,T)
 local az=.442*swing-.022*smooth(3.85,6,T)
 local distance=7.58+.525*crosswind
 local target=V(.021-.151*crosswind+.048*smooth(4.7,6,T),1.677-.033*swing+.052*crosswind,0)
 cam=target+V(sin(az)*distance,.235-.09*swing,cos(az)*distance)
 forward=unit(target-cam);right=unit(cross(forward,Y));up=cross(right,forward)
 focus=H*7.58/(3.567+.184*swing)
 solar=unit(V(-.282,.119,-1))
 local sr=unit(cross(Y,solar))
 local shadow= W>=2300 and 2312 or 1512
 R.init(W,H,W>=2050 and 2 or 4,shadow,
   args(cam,right,up,forward,focus),args(V(0,1.55,0),sr,cross(solar,sr),solar,shadow/10.38),
   args(V(.31,.49,.797),V(.37,.24,.215),V(3.14,1.97,.796),V(.648,.594,.484),
        unit(V(.70,.75,.42)),V(1.93,.981,.35),V(.98,1.32,1.52),V(.49,.27,.19),
        C(0xf6bc91),C(0xfece9a),9.0,50.0,1.048,.72,1.83,.203,.0045,2.12,.185,.85,.43,2.38))
 -- shininess, specular, metal, diffuse wrap, transmission, emission,
 -- occlusion strength, shadow casting, clear coat, micrograin
 flat=R.material(1,0,0,0,0,1,0,0,0,0)
 lit=R.material(1,0,0,0,0,2.86,0,0,0,0)
 plaster=R.material(16,.05,0,.14,0,0,.83,1,.09,.026)
 wall=R.material(21,.071,0,.15,0,0,.51,0,.051,.046)
 stone=R.material(50,.18,.03,.16,0,0,.72,1,.19,.062)
 paint=R.material(86,1.13,.07,.06,0,0,1,1,.67,.025)
 brass=R.material(54,1.57,.86,.16,0,0,1,1,.78,.017)
 chrome=R.material(74,1.60,.95,.05,0,0,.88,1,.83,.017)
 rubber=R.material(23,.039,0,.13,0,0,1,1,.054,.032)
 leather=R.material(22,.125,0,.13,0,0,.92,1,.19,.087)
 plume=R.material(18,.050,0,.124,.119,0,1,1,.135,.035)
 sweepMat=R.material(1,0,0,0,0,1,0,0,0,0,0,.131)
 dropletMat=R.material(98,2.4,.031,.163,.51,.014,0,0,.51,.016,0,.51)
 vaneMat=R.material(30,.078,0,.132,.101,0,1,1,.165,.031,.049)
 silk=R.material(41,.12,0,.13,.067,0,.96,1,.20,.063)
 horn=R.material(41,.29,.035,.13,.116,0,1,1,.32,.035)
 glass=R.material(95,.66,.08,0,0,0,.92,1,.31,.02)
 water=R.material(125,1.41,.133,.15,.035,.14,.52,0,.27,.028)
 mist=R.material(27,.67,.02,.19,.45,.05,.45,0,.25,.013)
end

-- The bay. The sky dome, sea highlights and headlands are drawn in world
-- directions. Nothing on the horizon is painted on the camera.
local function sky()
 local p=cam+forward*116
 local wx,wy=116*W/focus,116*H/focus
 local a,b,c,d=C(0xffc576),C(0xf5b080),C(0x82b9c0),C(0x285e94)
 grid(flat,184,92,function(u,v)
   local point=p+right*((u-.5)*wx*1.04)+up*((v-.5)*wy*1.04)
   local ray=unit(point-cam)
   local h=ray[2]
   local s=dot(ray,solar)
   local r=sqrt(max(0,2-2*s))
   local col=lerp(a,b,smooth(-.01,.053,h))
   col=lerp(col,c,smooth(.038,.143,h))
   col=lerp(col,d,smooth(.083,.222,h))
   local x=ray[1]+T*.00094
   local f=sin(22*x+sin(56*x)*.38)
   local w=sin(198*h+f*1.6+sin(x*45)) + .30*sin(540*h+46*x)
   local m=peak(h-.076-.015*sin(x*11),.034)*smooth(.21,1.19,w)*(.46+.54*f*f)
   col=lerp(col,C(0xffc39f),m*.65)
   col=col+V(1,.44,.112)*(.97*peak(r,.12)+.26*peak(r,.28)+2.47*peak(r,.033))
   return point,col
 end)
 local beam=cam+solar*92
 local sr=unit(cross(Y,solar))
 grid(lit,88,1,function(u,v)
   return beam+(sr*cos(u*tau)+cross(solar,sr)*sin(u*tau))*(1.72*(1-.999*v)),V(4,3.1,1.34)
 end,true)
end
local function bay()
 local s=travel
 local haze=C(0xe9c0a6)
 -- Layered limestone, warm on the west faces and blue on the east.
 local function isle(depth,x0,width,peakheight,horizon,tone,cut)
   local x=x0-s
   local points={}
   for i=0,138 do
    local u=i/138
    local a=sin(u*pi)^.89
    local f=1-.118*cos(i*.164+cut)-.066*sin(i*.82+cut)-.122*cos(u*9+.9)+.047*cos(i*1.967)
    points[i+1]=V(x+width*(u-.5),-.664+(horizon+peakheight*a*f)*smooth(0,.146,min(u,1-u)),-depth+.26*sin(i*.91))
   end
   grid(flat,138,6,function(u,v,i)
     local pt=points[i+1]
     local c=lerp(haze,tone,.64+.36*sqrt(v))
     local wave=sin(i*.59+cut+sin(v*3))*.012+.015*cos(i*.994+cut)*v
     return V(pt[1],lerp(-1.18,pt[2],v),pt[3]+1-v),c*(1+wave)
   end)
 end
 isle(74,47,65,6.23,1.6,C(0xb1979a),5)
 isle(79,-48,68,4.31,1.38,C(0xe8a782),0)
 isle(66,-49,54,3.49,1.28,C(0xc49186),7)
 isle(53,43,51,5.14,.81,C(0x827f94),3)
 isle(46,43,36,3.73,.65,C(0x686f86),2)
 local function point(x)
   local edge=smooth(28.63,30.97,x)
   local f=.102*sin(x*5)+.16*cos(x*1.61)+.24*cos(x*1.1)+.067*sin(x*11.7)
   local y=-.695+edge*(2.22+1.44*smooth(33.6,44,x)+f)
   return V(x-s,y,-37+.53*sin(x*.96)+.11*cos(x*3.2)+.83*cos(x*.25))
 end
 local rock=C(0x696576)
 local brush=C(0x506579)
 local function stonecolor(x,t) return lerp(C(0x8a8892),rock,.27+.23*sin(x*2.75)+.4*t) end
 grid(flat,192,7,function(u,v)
   local x=28+27*u
   local pt=point(x)
   local ridge=sin(4*x+2.9*v)*.16+cos(9*x-6*v)*.14
   local t=1-v
   local tint=stonecolor(x+ridge,v)
   if v>.71 then tint=lerp(tint,brush,.38+.27*sin(x*2.17)) end
   return V(pt[1],lerp(-1,pt[2],v),pt[3]+t*(1.5+ridge*2)),tint
 end)
 if s<8 then return end
 for k=1,88 do
   local x=29+noise(911+k)*18.4
   local p=point(x)
   local o=.189+.29*noise(k+712)
   local y=.34+noise(k+45)*.8
   local c=lerp(C(0x978985),brush,noise(k+81))
   ell(flat,p+V(0,-y*.58,.0),c,o,y*.66,o*.48,8,5)
   local r=.167+noise(k+286)*.623
   local q=V(p[1],-.723+.079*noise(k+1),p[3]+1.336+noise(k+31)*.67)
   ell(flat,q,stonecolor(x,.23),r,r*.57,r*.62,7,4)
   ell(flat,q-Y*.039,C(0x92b5ba),r*1.43,.076,r*1.47,7,4)
 end
 -- Stacked terracotta roofs, cypress trees and a coast light.
 for k=1,72 do
  local x=32.48+noise(k+24)*14
  local foot=point(x)
  local w=.123+noise(100+k)*.286
  local d=.204+.456*noise(112+k)
  local pos=foot+V(0,d*.55,-.67-noise(k*3)*1.58)
  local col=lerp(C(0xbfa297),C(0xfce0aa),noise(k+550))
  box(flat,pos,X*w,Y*d,Z*.27,col*.89)
  box(flat,pos+X*w,Z*.282,Y*d,X*.014,col*.62)
  box(flat,pos+Y*d,X*(w*1.11),Y*.053,Z*.308,lerp(C(0xb66554),C(0xd58661),noise(k+71)))
  for i=-1,1,2 do
   box(flat,pos+V(i*w*.49,d*.456,.275),X*(w*.143),Y*.081,Z*.012,C(0x77677a))
  end
  if k%3==0 then
    local p=foot+V(-w,.14,-.178)
    local h=.346+noise(k+868)*.591
    ell(flat,p+Y*(h*.656),C(0x435769),.126,h,.122,8,6)
  end
 end
 local p=point(31.43)+V(0,-.18,-.33)
 local white=C(0xfde2af)
 local cap=C(0x824958)
 rod(plaster,p,p+Y*2.43,white,.414,.236,16)
 rod(plaster,p+Y*1.58,p+Y*1.842,C(0xc6493b),.308,.291,16)
 bevel(plaster,p+Y*2.415,Y,cap,.374,.072)
 rod(plaster,p+Y*2.455,p+Y*2.84,C(0x565360),.205,.2,12)
 rod(plaster,p+Y*2.84,p+Y*3.103,cap,.319,.017,16)
 rod(plaster,p+Y*3.07,p+Y*3.26,cap,.021,.015,7)
 for i=0,2 do box(flat,p+V(0,.526+i*.475,.397-i*.036),X*.057,Y*.093,Z*.02,C(0x614b57)) end
 ball(lit,p+Y*2.654+Z*.203,C(0xffad43),.074,8)
end
local function sea()
 local h=-.695
 -- Grazing ripples get progressively denser towards the horizon.
 -- Use an analytically filtered colour for the farthest swell.
 local pale,deep=C(0xffb277),C(0x147696)
 local count=214
 local cols=268
 local start=10.23;local far=102
 local forward0=unit(V(forward[1],0,forward[3]))
 grid(flat,cols,count,function(u,v)
    local distance=1/lerp(1/start,1/far,v)
    local dir=forward0+right*((u-.5)*W/focus*1.065)
    local x,z=cam[1]+dir[1]*distance,cam[3]+dir[3]*distance
    local q=x+travel
    local f=sin(q*2.0+z*5.2+T*1.7)+.4*sin(z*9.7-3.8*q+T*1.36)
    local g=cos(z*12+sin(3.5*q)+T*2.14)+.58*sin(z*20+2*q+T)
    local ripple=.39*cos(3*q-18*z+T*.86)+.3*sin(6.3*q+39*z+T*3)
    local fade=smooth(41,13,distance)
    local rad=abs(x-cam[1]-(z-cam[3])*solar[1]/solar[3])
    local glare=peak(rad,distance*.057)
    local light=peak(rad,distance*.139)
    local wave=.5+.5*sin(2.1*f+1.5*g+ripple)
    local base=lerp(C(0x095672),deep,.28+.54*wave)
    base=lerp(base,C(0x81bbc0),.07+.32*wave+.20*(1-fade))
    base=lerp(base,C(0xd1ada0),smooth(26,99,distance)*.9)
    local color=lerp(base,pale,light*(.18+.26*wave))
    local glint=glare*clamp((wave-.63)*4)*(.5+.5*cos(3*g))*fade
    color=color+V(1,.51,.18)*(glint*3.9+glare*.19)
    return V(x,h+fade*(f*.053+g*.026+ripple*.016),z),color
 end)
 -- Thin warm flecks sit on the local crests. Brightness rises and falls
 -- continuously even when the corresponding highlight is out of frame.
 for i=1,488 do
    local z=-2.35-17*noise(3892+i)
    local x=noise(811+i)*47-9-travel
    local r=x-cam[1]-(z-cam[3])*solar[1]/solar[3]
    local hot=peak(r,(cam[3]-z)*.094)
    local f=sin(T*2.41+12*noise(i+103))^4
    if x<10 and x>-19 and f>.015 then
      local p=V(x,h+.045+.078*sin(z*2.6+T+noise(i+214)*6),z)
      ell(flat,p,lerp(C(0x94cece),V(4.1,2.4,.68),hot*f),(.081+.23*noise(i+318))*sqrt(f),.007+.013*f,.017,6,4)
    end
 end
end
local function promenade()
 local function paving(row,z,w,l,level,depth,base,edge,slip)
   local idx=floor(travel/l)
   for i=idx-8,idx+6 do
     local p=V((i+.5+slip)*l-travel,level,z)
     local color=base*(.876+.18*noise((i+200)*1001+row))
     if level==0 then
       local steps=row==10 and 38 or 10
       grid(stone,steps,steps//2,function(u,v)
         local pt=p+V((u-.5)*(l-.012),0,(v-.5)*(2*w-.014))
         local x,z=pt[1],pt[3]
         local sh=peak(abs(x)-span,.159)*peak(z,.072)
         local long=peak(abs(x-z*.21)-span,.33)*peak(z-.097,.285)
         local shade=1-.82*sh-.23*long-.221*peak(x,1.08)*peak(z,.463)
         return pt,color*shade
       end)
     else
       box(wall,p-Y*depth,X*(l*.5-.006),Y*depth,Z*(w-.007),color)
     end
     if edge then
       rod(wall,p+Z*(w-.015)-Y*.012-X*(l*.5-.02),p+Z*(w-.015)-Y*.012+X*(l*.5-.02),color*1.04,.023,nil,8)
     end
   end
 end
 box(stone,V(-1,-.175,0),X*8,Y*.15,Z*2.65,C(0x69504e))
 for i=-3,2 do
   paving(i+10,i*.625,.3125,1.33,0,.034,i%2==0 and C(0xb48169) or C(0xba8a71),false,(i%2)*.5)
 end
 box(wall,V(-1,.242,-1.946),X*8,Y*.246,Z*.172,C(0xa08171))
 paving(3,-1.926,.166,1.22,.42,.197,C(0xdca681),false,.5)
 paving(4,-1.92,.238,1.22,.564,.065,C(0xffdfad),true,0)
 box(wall,V(-1,.44,-1.733),X*8,Y*.02,Z*.034,C(0x72423a))
 box(wall,V(-1,.479,-1.731),X*8,Y*.024,Z*.036,C(0xeac083))
 box(stone,V(-1,.008,-1.372),X*8,Y*.007,Z*.044,C(0x7b7570))
 box(stone,V(-1,.009,-1.278),X*8,Y*.008,Z*.029,C(0xedba86))
end

-- A step-through touring bicycle with a sprung hide seat and an exposed drive.
local front,rear=V(span,radius,0),V(-span,radius,0)
local axle,seat=V(-.075,radius,0),V(-.375,1.205,0)
local top,bottom=V(.746,1.254,0),V(.835,.943,0)
local crankr=.241
local function wheel(p)
 local rim=V(.34,.375,.41)
 local leatherwall=C(0xe3ba80)
 local spoke=C(0x9ab1c1)
 -- An inflated section with the lower contact patch compressed.
 grid(rubber,112,22,function(u,v)
   local a=tau*u
   local b=tau*v
   local r=.548+.054*cos(b)
   local y=max(.001,p[2]+sin(a)*r)
   return V(p[1]+r*cos(a),y,.046*sin(b)),lerp(C(0x162333),C(0x2e333f),.48+.51*sin(3*b))
 end,true,true)
 for side=-1,1,2 do
   local x=p+Z*(side*.0435)
   ring(rubber,x,X,Y,.542,.0068,leatherwall,116,8)
   ring(rubber,x-Z*(side*.003),X,Y,.526,.0088,cream,116,8)
   ring(rubber,x-Z*(side*.009),X,Y,.51,.0063,black,116,8)
   ring(rubber,x-Z*(side*.006),X,Y,.573,.0027,C(0x5c4c40),116,6)
   ring(chrome,p+Z*(side*.019),X,Y,.498,.009,C(0xefffff),112,8)
   ring(brass,p+Z*(side*.026),X,Y,.493,.0035,gold,112,6)
 end
 ring(chrome,p,X,Y,.493,.023,steel,112,14)
 ring(chrome,p,X,Y,.476,.008,rim,112,8)
 bevel(chrome,p,Z,steel,.041,.098,20)
 for side=-1,1,2 do
   bevel(brass,p+Z*(.065*side),Z,gold,.058,.012,24)
   bevel(chrome,p+Z*(.113*side),Z,steel,.028,.021,6)
 end
 for i=0,23 do
   local side=i%2==0 and 1 or -1
   local a=tau*i/24+turn
   local q=p+xy(a)*.478
   local start=p+xy(a+.71*(i%4<2 and 1 or -1))*.047+Z*(.059*side)
   rod(chrome,start,q,spoke,.00148,nil,6,false)
   -- A short angular exposure follows every metal spoke.
   grid(sweepMat,2,4,function(u,v)
     local theta=(u-.5)*.029
     local a0=p+rotate(start-p,Z,theta)
     local a1=p+rotate(q-p,Z,theta)
     return lerp(a0,a1,v),lerp(C(0x5c6072),steel,1.0-abs(2*u-1))
   end)
   rod(brass,lerp(q,start,.038),q,gold,.0044,.0036,6,false)
 end
 local valve=p+xy(turn+.13)*.469
 rod(brass,valve,valve-xy(turn+.13)*.039,gold,.0045,.004,7)
 ball(rubber,valve-xy(turn+.13)*.04,black,.0065,8)
end
local function fender(p,a,b)
 grid(paint,65,12,function(u,v)
   local l=lerp(a,b,u)
   local q=(v-.5)*2.51
   return p+xy(l)*(.582+.068*cos(q))+Z*(.079*sin(q)),lerp(red,vermilion,cos(q)*.49)
 end)
 for side=-1,1,2 do
  ring(brass,p+Z*(side*.075),X,Y,.604,.005,gold,68,7,a,b)
  ring(paint,p+Z*(side*.052),X,Y,.628,.0045,vermilion,68,6,a,b)
  local hub=p+Z*(.086*side)
  local endpt=p+xy(p==rear and b-.23 or a+.18)*.604+Z*(side*.071)
  rod(chrome,hub,endpt,steel,.0053,nil,7)
  ball(brass,endpt,gold,.011,9)
 end
end
local function chainring(p,r,teeth,phase,large)
 ring(chrome,p,X,Y,r-.015,.013,steel,teeth*2,9)
 ring(brass,p+Z*.006,X,Y,r-.026,.005,gold,teeth*2,7)
 for i=0,teeth-1 do
  local d=xy(phase+i*tau/teeth)
  rod(chrome,p+d*(r-.011),p+d*(r+.011),steel,.008,.0045,5)
 end
 for i=0,(large and 4 or 3) do
   local n=xy(phase+i*tau/(large and 5 or 4))
   local z=V(-n[2],n[1],0)
   local start=p+n*.013
   local endpt=p+n*(r-.023)
   rod(chrome,start,endpt,steel,.023,.012,10)
   if large then
     pipe(brass,{start+n*.033,endpt+z*.04-n*.035,endpt+z*.073-n*.021},gold,.0059,7,10)
     bevel(brass,endpt+Z*.014,Z,gold,.011,.005,9)
   end
 end
 bevel(chrome,p,Z,steel,.052,.027,24)
end
local function drive()
 local p,q=axle+Z*.112,rear+Z*.112
 local r=.174
 local s=r/gear
 chainring(p,r,39,crank,true)
 chainring(q,s,24,turn,false)
 local sep=len(p-q)
 local angle=pi*.5+asin((r-s)/sep)
 local tangent=sqrt(sep^2-(r-s)^2)
 local arc=angle*2*r
 local length=2*tangent+arc+2*(pi-angle)*s
 local path=function(t)
   local d=(t-crank*r)%length
   if d<tangent then return lerp(q+xy(angle)*s,p+xy(angle)*r,d/tangent) end
   d=d-tangent
   if d<arc then return p+xy(angle-d/r)*r end
   d=d-arc
   if d<tangent then return lerp(p+xy(-angle)*r,q+xy(-angle)*s,d/tangent) end
   return q+xy(-angle-(d-tangent)/s)*s
 end
 local links=102
 for i=0,links-1 do
   local a,b=path(i*length/links),path((i+1)*length/links)
   rod(rubber,a,b,C(0x302331),.012,nil,7,false)
   rod(i%2==0 and brass or chrome,a+Z*.008,b+Z*.008,i%2==0 and C(0xc28a47) or C(0x798898),.0077,nil,6,false)
   rod(chrome,a+Z*.008,a+Z*.017,cream,.005,nil,7)
 end
end
local function pedal(side)
 return axle+xy(crank)*(side*crankr)+Z*(side*.297)
end
local function bicycle()
 wheel(rear);wheel(front)
 fender(rear,.818,3.40);fender(front,.66,2.833)
 local function pipeframe(a,b,w)
   local f=unit(b-a)
   rod(paint,a,b,red,w,nil,20)
   for _,u in ipairs{0,1} do
     local v=(1-u*2)
     bevel(paint,lerp(a,b,u)+f*(.044*v),f,red,w*1.14,.043,24)
     bevel(brass,lerp(a,b,u)+f*(.089*v),f,gold,w*1.119,.005,18)
     bevel(paint,lerp(a,b,u)+f*(.109*v),f,C(0xfe5940),w*1.014,.006,18)
   end
 end
 pipeframe(axle,seat,.037)
 pipeframe(axle,bottom+V(.0,.043,0),.043)
 pipeframe(seat-Y*.052,top-Y*.047,.035)
 pipeframe(bottom,top,.049)
 for side=-1,1,2 do
   local off=Z*side
   local x=rear+off*.084
   pipe(paint,{axle+off*.053,axle+off*.082-X*.23-Y*.019,x-X*.002},red,.024,12,15)
   pipe(paint,{x,lerp(x,seat,.54)+off*.05,seat-Y*.047+off*.021},red,.019,10,12)
   pipe(paint,{bottom+off*.045,bottom-Y*.068+off*.085+X*.019,front-X*.132+Y*.077+off*.086,front+off*.086},red,{.034,.031,.023,.019},14,16)
   bevel(chrome,front+off*.093,Z,steel,.042,.014,18)
   bevel(brass,rear+off*.102,Z,gold,.044,.013,15)
   bevel(paint,bottom+off*.061,Y,red,.042,.033,14)
 end
 bevel(paint,axle,Z,red,.068,.073)
 bevel(brass,axle,Z,gold,.056,.088)
 -- Headset, swan-neck stem and swept back bars.
 local f=unit(top-bottom)
 bevel(chrome,top+f*.073,f,steel,.029,.087,18)
 bevel(brass,top+f*.013,f,gold,.055,.018,24)
 local clamppt=top+f*.156+X*.155
 pipe(chrome,{top+f*.076,top+f*.152,clamppt},steel,.025,15,14)
 bevel(brass,clamppt,Z,gold,.036,.041,18)
 for side=-1,1,2 do
   local hand=clamppt+V(-.11,.145,side*.349)
   local endpt=hand-X*.16+Y*.005+Z*(.043*side)
   pipe(chrome,{clamppt,clamppt+Z*(.139*side),hand+V(.135,-.024,-side*.05),hand,endpt},steel,.018,12,26,Y)
   local d=unit(endpt-hand)
   bevel(leather,(hand+endpt)*.5,d,C(0x733322),.031,.091,18)
   for k=0,9 do bevel((k==0 or k==9) and brass or leather,lerp(hand,endpt,k/9),d,k%9==0 and gold or C(0x99442a),.0325,.0036,15) end
   bevel(brass,endpt+d*.012,d,gold,.031,.009)
   local lock=hand-d*.026
   bevel(chrome,lock,d,steel,.025,.012)
   local lever=lock+X*.013-Y*.044
   rod(chrome,lock,lever,steel,.012,.01)
   pipe(chrome,{lever,lever-X*.063-Y*.029,lever-X*.145-Y*.036+Z*(.055*side)},steel,.0087,9,11)
   if side==1 then
    local bell=lock+X*.031+Y*.048
    rod(chrome,lock,bell,steel,.012)
    ell(brass,bell,gold,.053,.042,.053)
    bevel(brass,bell-Y*.019,Y,gold,.057,.004)
    ball(chrome,bell+Y*.043,steel,.008,10)
    pipe(rubber,{lever,lever+X*.255-Y*.09-Z*.105,top+X*.23-Z*.09,top+X*.019-Y*.223},black,.006,8,29)
   end
 end
 local lamp=bottom+V(.221,.313,0)
 rod(chrome,top-Y*.076,lamp,steel,.012)
 pod(brass,lamp,gold,X,.105,.078,.078)
 bevel(chrome,lamp+X*.061,X,steel,.078,.014)
 ell(horn,lamp+X*.084,C(0xffdc8d),.027,.069,.069)
 for k=-2,2 do
  local a=k*.023
  local z=sqrt(.006-a*a)
  rod(brass,lamp+X*.11+Y*a-Z*z*.79,lamp+X*.11+Y*a+Z*z*.79,gold,.0018,nil,6,false)
 end
 -- Under-seat coils flex a few millimetres on the downstroke.
 local base=V(-.448,1.372+bob*.007,0)
 local hide=C(0x8f3622)
 rod(chrome,seat-Y*.041,base,steel,.027)
 bevel(chrome,seat+Y*.03,f,steel,.044,.015)
 for side=-1,1,2 do
   local p=base+V(-.137,-.068,.12*side)
   local pts={}
   for i=0,42 do
    local a=tau*3.33*i/42
    pts[i+1]=p+V(.038*cos(a),i/42*(.083+.007*bob),.038*sin(a))
   end
   pipe(chrome,pts,steel,.006,6,42,Y)
   rod(chrome,p,seat+V(-.04,.066,.016*side),steel,.008)
 end
 ell(leather,base+Y*.053,hide,.274,.069,.231,32,14)
 ell(leather,base+X*.196+Y*.032,hide,.19,.047,.087,24,10)
 for k=1,15 do
  local t=pi*(k-1)/14
  ball(brass,base+V(.271*cos(t),.035,.218*sin(t)),gold,.008,8)
 end
 drive()
 for side=-1,1,2 do
   local c=pedal(side)
   local start=axle+Z*(.154*side)
   local finish=c-Z*(.143*side)
   rod(chrome,start,finish,steel,.027,.018,12)
   bevel(brass,start,Z,gold,.034,.017)
   bevel(chrome,finish,Z,steel,.026,.018)
   rod(chrome,finish,c+Z*(.102*side),steel,.013)
   box(rubber,c,X*.093,Y*.021,Z*.089,black)
   for k=-1,1,2 do
     box(chrome,c+Z*(k*.088),X*.093,Y*.016,Z*.007,steel)
     box(brass,c+Z*(k*.099),X*.069,Y*.009,Z*.005,C(0xf08a29))
   end
 end
end

-- The pilot's centre of mass lifts over alternate downstrokes. The neck
-- compresses in anticipation, rebounds, and lengthens for the final salute.
local ivory,white,bluegrey=C(0xfff8e3),C(0xfffdf4),C(0xd6dfde)
local amber,tangerine,saffron,carmine=C(0xffaf25),C(0xff7211),C(0xffcb3f),C(0xd3371f)
local ink,slate=C(0x19253a),C(0x36485a)
local body,head,angle,swivel,pride,alarm,gust,recoil,blink,look,flutter
local function action()
 local function wink(t0,width)
  return smooth(1,.11,abs((T-t0)/width))
 end
 blink=max(wink(.836,.083),wink(2.555,.073),wink(3.116,.124),wink(4.53,.094),wink(5.84,.062))
 gust=smooth(2.94,3.28,T)-smooth(3.58,4.69,T)
 recoil=peak(T-3.25,.247)-.37*peak(T-3.67,.223)+.25*peak(T-3.97,.237)
 pride=smooth(4.43,5.40,T)+.123*peak(T-5.18,.19)
 alarm=peak(T-3.46,.461)
 look=peak(T-1.36,.48)+.46*peak(T-2.83,.265)-.37*peak(T-3.58,.45)
 local twist=sin(crank-.33)
 flutter=sin(12.4*T)+.35*cos(17.5*T)
 body=V(-.413+.018*sin(crank*2)+.078*recoil,1.944+.013*bob-.037*recoil,.039*twist+.053*gust)
 local duck=peak(T-3.112,.158)
 head=V(.293+.028*cos(crank*2+.3)-.118*alarm+.064*recoil-.04*pride,
     2.861+.026*sin(crank*2-.29)+.049*alarm-.185*duck+.096*pride-.037*look+.006*flutter,
     .04*twist+.114*look+.073*gust)
 angle=-.088+.023*sin(crank*2-.71)-.057*look-.172*duck+.132*alarm+.157*pride+.018*gust*flutter
 swivel=.049+.119*(1-smooth(.05,1.36,T))+.242*look+.104*gust-.063*pride
end
local function birdlegs()
 for side=-1,1,2 do
   local p=pedal(side)
   local pitch=.14*sin(crank+.65)*side-.004
   local along=unit(xy(pitch)+Z*(.108*side))
   local heel=p-along*.129+Y*.095
   local hip=body+V(.215,-.264,.269*side)
   local d=heel-hip
   local l=len(d)
   local back=unit(V(d[2],-d[1],0))
   local reach=.657
   local knee=(heel+hip)*.5+back*sqrt(max(.009,reach^2-(l*.5)^2))+Z*(side*.076)
   local function joint(a,b,t) return lerp(a,b,t) end
   local f=unit(knee-hip)
   local c1=joint(hip,knee,.932)
   local c2=joint(knee,heel,.087)
   pipe(horn,{joint(hip,knee,.37),joint(hip,knee,.746),c1},C(0xfd8b1c),{.068,.043,.047},17,11)
   pod(plume,joint(hip,knee,.18),ivory,f,.344,.168,.151,24)
   for i=1,7 do
     local t=tau*i/7
     local n=unit(cross(f,Z))*cos(t)+Z*sin(t)
     pod(plume,joint(hip,knee,.34)+n*.106,lerp(bluegrey,white,.55+.31*sin(t)),f-n*.19,.185+.018*sin(t*4),.061,.052,12)
   end
   local crease=lerp(knee,(c1+c2)*.5,.28)
   pipe(horn,{c1,crease,c2},C(0xf3801e),{.047,.053,.047},18,12)
   pod(horn,crease,C(0xf48020),c2-c1,.06,.054,.052,20)
   pipe(horn,{c2,joint(knee,heel,.39)+X*.015,joint(knee,heel,.79),heel},C(0xff891b),{.047,.035,.033,.041},18,16)
   local down=unit(heel-knee)
   local normal=unit(cross(Z,down))
   for i=1,14 do
     local t=.18+.033*i
     local p=joint(knee,heel,t)+X*(.014*sin(t*4.63))
     local r=.034+.014*(1-t)^3
     local color=lerp(C(0xff931c),C(0xf88724),noise(i*70))
     R.ball(horn,p+normal*r,down*.011,normal*.0036,cross(down,normal)*.021,color,11,6)
   end
   for i=1,7 do
     local c=joint(knee,heel,.66+.045*i)
     bevel(horn,c,down,C(0xf57821),.036+.00073*i,.0051,16)
   end
   ell(horn,heel,C(0xf4781b),.057,.054,.055)
   -- Four articulated rays carry a single scalloped web. The sole
   -- rides the top of the pedal, with compliant pads curling over it.
   local rays={}
   for i=0,3 do
     local spread=(i-1.5)/1.5
     local r=.387-.056*spread*spread
     local roll=.096+.019*sin(crank+.66)*side
     local toe=heel+along*r-Y*(.053+roll*spread*side)+Z*(spread*.18)
     local mid=heel+along*(r*.586)-Y*(.038+.017*spread*side)+Z*(spread*.103)
     rays[i+1]={heel,mid,toe}
     pipe(horn,{heel,mid,toe-Y*.005},lerp(C(0xff8c14),C(0xf46413),abs(spread)*.74),{.025,.018,.011},9,11)
     pod(horn,toe+along*.008-Y*.006,C(0xcb481e),along-Y*.32,.023,.011,.013,11)
   end
   for i=1,3 do
     grid(horn,9,11,function(u,v)
       local t=v*(1-.145*sin(pi*u))
       local q=lerp(spline(rays[i],t),spline(rays[i+1],t),u)
       q=q+Y*(.009*sin(t*pi)-.008*sin(pi*u)*t-.001)
       return q,lerp(C(0xf2850e),C(0xffc833),.77*u*(1-u)*4+.22*t)
     end)
   end
   pod(horn,p+Y*.049,amber,along,.118,.027,.074,19)
 end
end
local function trunk()
 local function torso(s,t)
   local a=clamp(s)
   local w=(.00015+sin(pi*a))^.574
   local h=.527*w*(.84+.32*a)
   local r=.511*w*(.81+.33*a)
   local dx=lerp(-1.047,.887,a)
   local dy=.162*(1-a)^3-.013
   local v=body+V(dx,dy+h*cos(t),r*sin(t))
   return v,unit(V(-.24+.5*a,cos(t),sin(t)))
 end
 grid(plume,50,43,function(u,v)
   local p,n=torso(v,u*tau)
   return p,lerp(C(0xe6d5c3),ivory,.3+.6*v)
 end,true)
 -- Pinions beneath the folded wings and plump down along the breast.
 for i=-6,6 do
   local q=i/6
   local a=body+V(-.727,.083,q*.164)
   local b=body+V(-1.289+.192*abs(q),.161-.171*q*q+.032*flutter*gust,.151*q)
   pod(plume,lerp(a,b,.46),lerp(bluegrey,white,.48+.4*q),b-a,len(b-a)*.549,.061,.089,19)
 end
 for k=1,5 do
   for i=-8,8 do
     local t=pi+(i+.42*(k%2))*.206+.054*sin(i*27+k)
     local u=.404+k*.089+.017*sin(34*i+k)
     local pt,n=torso(u,t)
     local q=torso(u-.13,t)
     local f=unit(pt-q)
     local tangent=unit(cross(n,f))
     R.ball(plume,pt+n*.0001,f*(.194-.017*k),tangent*.063,n*.013,lerp(C(0xf3e4d5),ivory,.28+.145*k+.071*sin(i)),12,8)
   end
 end
 -- Continuous, tapered neck. Section centres bend back under the crown.
 local centres={body+V(.303,.004,0),body+V(.497,.116,0),V(.214,2.242,body[3]),V(.236,2.413-.045*recoil,(body[3]+head[3])*.5),head+V(-.109,-.232,0),head+V(-.092,-.024,0)}
 local widths={.452,.436,.351,.231,.214,.211}
 local depths={.396,.37,.312,.259,.233,.211}
 local function neck(u,v)
   local c=spline(centres,u)
   local d=unit(spline(centres,u+.001)-spline(centres,u-.001))
   local nx=unit(cross(d,Z))
   local pos=c+nx*(spline(widths,u)*cos(v))+Z*(spline(depths,u)*sin(v))
   return pos,unit(nx*cos(v)+Z*sin(v))
 end
 grid(plume,40,38,function(u,v)
  local pt,n=neck(v,u*tau)
  return pt,lerp(C(0xf8e5c6),white,.34+.58*v-.094*cos(u*4*tau))
 end,true)
 for _,k in ipairs{0,1,4} do
  for i=-3,9 do
   local b=(i+.48*(k%2))*.276+.045*cos(i*16+k)
   local t=.313+.106*k+.019*sin(i*13+k)
   local p,n=neck(t,b)
   local q=neck(t-.018,b)
   local f=unit(p-q-n*dot(p-q,n))
   local side=unit(cross(f,n))
   R.ball(plume,p+n*.004,f*(.105+.013*sin(b*4)),side*(.073-.004*k),n*.013,lerp(cream,white,.65+.041*k),14,8)
  end
 end
end

local function portrait()
 local F=V(cos(angle)*cos(swivel),sin(angle),cos(angle)*sin(swivel))
 local J=V(-sin(angle)*cos(swivel),cos(angle),-sin(angle)*sin(swivel))
 local K=V(-sin(swivel),0,cos(swivel))
 local function P(x,y,z) return head+F*x+J*y+K*z end
 local function shape(m,c,h,l,y,z,n)
   R.ball(m,c,F*l,J*y,K*z,h,n or 24,n and n//2 or 14)
 end
 -- Rounded crown and a wind-combed crest that springs up after the splash.
 shape(plume,P(-.027,0,0),white,.371,.332,.324,48)
 shape(plume,P(-.017,-.048,0),ivory,.347,.301,.339,39)
 for i=-4,4 do
   local b=i/4
   local k=(1-abs(b))
   local a=P(-.082,.249-.061*b*b,.179*b)
   local tip=P(-.484+.147*abs(b)-.024*sin(i*6+T),.196+.104*k-.086*b*b+.087*gust+.013*flutter+.031*sin(8*T+i*.62)*gust,.225*b)
   local d=unit(tip-a)
   local h=unit(cross(K,d))
   R.ball(plume,lerp(a,tip,.44),d*(len(tip-a)*.57),h*.047,K*.066,lerp(cream,white,.62+.26*k),18,11)
 end
 for s=-1,1,2 do
   for i=0,6 do
     local a=P(-.109,.121-i*.038,.246*s)
     local b=P(-.403+.038*abs(i/3-1),.102-i*.038+.014*sin(i*5)+.034*gust,.133*s)
     pod(plume,lerp(a,b,.51),i%2==0 and white or ivory,b-a,len(b-a)*.61,.038,.043,16)
   end
   -- Bare skin around the eye wraps onto the root of the bill.
   local n=unit(K*s+F*.36+J*.098)
   local u=unit(cross(J,n))*s
   local v=unit(cross(n,u))*s
   local pos=P(.128,.074,s*.258)
   local function at(x,y,z)return pos+u*x+v*y+n*z end
   local function eyeform(m,c,h,x,y,z)
     R.ball(m,c,u*x,v*y,n*z,h,28,18)
   end
   eyeform(horn,at(.034,-.029,.002),C(0xffa933),.178,.147,.031)
   eyeform(horn,at(.003,-.009,.009),C(0xe06c23),.118,.119,.029)
   eyeform(horn,at(0,0,.019),C(0xffc35e),.108,.114,.029)
   local rx,ry=.105,.106+.008*alarm
   local function dome(x,y,d)
    return at(x,y,.047+.048*sqrt(max(.002,1-(x/rx)^2-(y/ry)^2))+d)
   end
   eyeform(glass,at(0,0,.047),C(0xfff1ce),rx,ry,.048)
   local ox=.022-.033*look-.024*alarm+.003*pride
   local oy=.000-.016*look+.008*alarm+.005*pride
   local function disk(m,x,y,r,extra,center,edge)
     grid(m,32,6,function(a,b)
       local t=r*(.001+.999*b)
       return dome(x+cos(a*tau)*t,y+sin(a*tau)*t,extra),lerp(center,edge,b)
     end,true)
   end
   disk(glass,ox,oy,.072,.0024,ink,C(0x102033))
   disk(horn,ox,oy,.066,.004,C(0x81faba),C(0x2488a0))
   disk(glass,ox+.003,oy+.004,.049-.004*alarm,.0063,C(0x060919),C(0x141b2b))
   disk(lit,ox-.016,oy+.026,.0145,.009,white,white)
   disk(lit,ox+.024,oy-.015,.0058,.0095,white,white)
   -- Both lids travel on the same ellipsoid, covering the moving iris.
   for top=-1,1,2 do
      local opening=top==1 and (.79+.18*alarm+.077*pride) or .948
      local function lid(a,b,offset)
         local x=(a*2-1)*rx
         local radius=ry*sqrt(max(0,1-(x/rx)^2))
         local close=-.062+.077*x/rx
         local y=lerp(lerp(top*opening-.128*pride*x/rx,close,blink),top,b)
         return dome(x,y*radius,offset)
      end
      grid(horn,36,8,function(a,b)
       return lid(a,b,.0127),lerp(C(0xffab47),C(0xe57528),b)
      end)
      local list={}
      for i=0,22 do list[i+1]=lid(i/22,0,.0145) end
      pipe(rubber,list,ink,top==1 and .0063 or .002,7,22,n)
   end
   local rise=.014*alarm-.018*pride
   pipe(plume,{at(-.143,.076+rise,.025),at(-.072,.145+rise,.028),at(.016,.15+rise,.027),at(.082,.134+rise-.016*pride,.023)},
        ivory,{.004,.022,.024,.003},9,15,n)
 end

 local gape=.007+.009*sin(7*T)+.113*alarm+.026*peak(T-4.75,.15)
 local bounce=.012*sin(4*crank+.7)+.011*cos(13*T)+.061*alarm+.029*sin(21*T)*gust
 local lenbill=1.553
 local function profile(t)
    local law=sin(pi*t)
    local x=.152+lenbill*t
    local y=-.061-.029*law+.038*t-.034*smooth(.884,1,t)
    local width=spline({.247,.222,.186,.153,.117,.09,.069,.006},t)
    local height=spline({.159,.133,.102,.079,.066,.069,.068,.015},t)
    return x,y,width,height
 end
 -- Pleats in the elastic gular sac radiate from each end of the mandible.
 local function pouch(t,theta)
   local x,y,w=profile(t)
   local d=spline({.173,.288,.338,.312,.245,.153,.084,.013},t)
   local inflate=sin(pi*t)^1.3
   local wrinkles=.0045*cos(18*theta+.39*sin(7*t+T*3))*inflate
   local z=w*(1+.278*inflate)*cos(theta)+wrinkles
   local down=max(0,sin(theta))^.86*(d+bounce*inflate)
   return P(x-.167*(1-t)^5,y-.023-t*gape-down+wrinkles,z)
 end
 grid(horn,26,46,function(u,t)
   local warm=lerp(saffron,tangerine,.36+.35*t+.16*cos(t*6.8))
   return pouch(t,pi*u),lerp(warm,C(0xe75c29),.32*sin(pi*u)+.13*cos(18*pi*u)*sin(pi*t))
 end)
 for s=-1,1,2 do
   local function lower(t)
    return pouch(t,(s==1 and 0 or pi))
   end
   local function seam(t)
     local x,y,w,h=profile(t)
     return P(x,y+.003,w*s)
   end
   local pts,qpts,mandible={},{},{}
   for i=0,36 do
     pts[i+1]=seam(i/36)
     qpts[i+1]=lower(i/36)
     mandible[i+1]=lower(i/36)-K*(.008*s)-J*.008
   end
   pipe(rubber,pts,C(0x7d261d),{.017,.009,.007,.004},8,36,K)
   pipe(horn,qpts,C(0xff9121),{.019,.014,.014,.011},9,36,K)
   pipe(horn,mandible,C(0xcc441e),{.017,.011,.008,.006},8,36,K)
   for i=1,3 do
      local pt={}
      for j=0,20 do
        local t=.091+j/20*.748
        local q=i*.156+.047*sin(t*pi*2+i)
        pt[j+1]=pouch(t,s==1 and q or pi-q)
      end
      pipe(horn,pt,lerp(C(0xffc039),tangerine,.61),{.0009,.0021,.0012},6,20,K)
   end
 end
 grid(rubber,12,36,function(u,t)
   local x,y,w=profile(t)
   return P(x-.153*(1-t)^5,y-.024-gape*t-.015*sin(pi*u),w*(2*u-1)),C(0x9b3025)
 end)
 grid(rubber,16,36,function(u,t)
   local x,y,w=profile(t)
   return P(x,y+.003,w*(2*u-1)),C(0x89271c)
 end)
 grid(horn,26,54,function(u,t)
   local x,y,w,h=profile(t)
   local a=u*pi
   local hump=sin(a)^.78
   local color=lerp(tangerine,amber,.03+.84*hump)
   color=lerp(color,C(0xe7461a),smooth(.76,.955,t)*.85)
   return P(x,y+hump*h,w*cos(a)),color
 end)
 grid(rubber,16,17,function(u,t)
   local x,y,w=profile(t*.19)
   return P(x,y-t*(.022+.19*gape),(.85-.29*t)*w*(2*u-1)),C(0xa03924)
 end)
 local ridge={}
 for i=0,36 do
    local x,y,w,h=profile(i/36)
    ridge[i+1]=P(x,y+h,.0)
 end
 pipe(horn,ridge,C(0xffb41a),{.021,.012,.009,.005},8,36,K)
 for s=-1,1,2 do
   local a=P(.318,.014,s*.197)
   local b=P(.452,-.015,s*.189)
   pipe(rubber,{a,lerp(a,b,.5)+J*.006,b},C(0xb33d1e),{.003,.009,.002},8,11,K)
 end
 -- Scarlet terminal nail curls down over the lower mandible.
 sweep(horn,17,16,function(t)
    local c=P(1.587+.124*sin(t*1.85),.004-.119*t^1.83,0)
    local stem=unit(F*(.23*cos(t*1.85))-J*(.218*t^.83))
    local r=.011+.041*sin(pi*(t*.73+.23))
    return c,K*r,cross(K,stem)*(.667*r),lerp(tangerine,carmine,t)
 end)
end

-- Wing lofts are carried on individually posed humerus, wrist and fingertip
-- curves. Each vane follows its own bent centre line with a raised quill,
-- cupped section, split ends and a slight delay at the trailing edge.
local foldedA={V(.246,2.026,.287),V(.002,2.259,.379),V(-.348,2.403,.314),V(-.766,2.369,.269),V(-1.111,2.285,.202)}
local foldedB={V(.132,1.834,.357),V(-.433,1.573,.422),V(-1.038,1.595,.39),V(-1.558,1.779,.281),V(-1.847,2.099,.172)}
local nearA={V(.252,2.112,.367),V(-.011,2.434,.771),V(-.447,2.522,1.114),V(-.922,2.451,1.31),V(-1.294,2.452,1.42)}
local nearB={V(-.172,1.622,.461),V(-.83,1.45,.867),V(-1.533,1.61,1.229),V(-2.055,1.947,1.49),V(-2.186,2.619,1.48)}
local farA={V(.15,2.143,.342),V(.028,2.442,.674),V(-.108,2.761,.914),V(-.258,2.914,1.226),V(-.431,3.106,1.34)}
local farB={V(-.217,1.824,.414),V(-.949,2.072,.86),V(-1.473,2.759,1.237),V(-1.438,3.352,1.479),V(-.497,3.579,1.644)}
local function wing(side)
 local near=side==1
 local a,b=near and nearA or farA,near and nearB or farB
 local offset=body-V(-.413,1.944,0)
 local function movement(s,trail)
   local t=T-(near and .041 or 0)-.108*s-.09*trail
   local open=smooth(2.982,3.391,t)-smooth(3.92,4.711,t)
   local vibration=.271*peak(t-3.45,.165)-.234*peak(t-3.743,.143)+.155*peak(t-4.032,.148)
   local flex=near and vibration or -.452*vibration
   return open,flex
 end
 local function station(s)
   local start=spline(foldedA,s)
   local finish=spline(foldedB,s)
   local lift,f=movement(s,0)
   local spread,g=movement(s,1)
   local ruffle=(.017*sin(18*T-8*s)+.012*flutter)*(.3+.7*s)
   local liftA=lerp(start,spline(a,s),lift)
   local liftB=lerp(finish,spline(b,s),spread)
   local u=liftA+Y*(s*f+ruffle*(.52+lift))
   local v=liftB+Y*(s*g+ruffle*(.88+spread))
   local arch=lerp(spline({.058,.196,.242,.188,.087},s),.123,lift)
   local normal=unit(V(.125*(1-2*s),near and .091+.312*lift or -.193*lift,near and 1 or -1))
   u[3]=u[3]*side;v[3]=v[3]*side
   return u+offset,v+offset,normal,arch,spread
 end
 local function place(s,t,puff)
   local u,v,n,h=station(s)
   return lerp(u,v,t)+n*(h*sin(t*pi)+puff)
 end
 -- Upper arm. A hidden, rounded inner surface maintains a solid silhouette
 -- when the wing is seen from behind.
 grid(plume,26,32,function(u,s)
   local a=u*tau
   local root,tip,n,r=station(s)
   local t=.346-.334*cos(a)
   return lerp(root,tip,t)+n*(r*sin(t*pi)-.143+.125*sin(a)),lerp(bluegrey,ivory,.53+.3*sin(a))
 end,true)
 local function vane(s,layer,index,amount,lining)
   local u,v,n,h,spread=station(s)
   local rand=noise(654*layer+index*29)
   local dark=layer==1 and s>.596
   local e=layer==1 and (1+(rand-.5)*.096+.041*spread*sin(index*1.477)) or (layer==2 and .715-.143*s or (layer==3 and .478-.127*s or .262-.076*s))
   if layer~=1 then e=e+.045*(rand-.5) end
   local root=layer==1 and .107 or layer==2 and .03 or layer==3 and .009 or -.026
   local center=layer==1 and .0 or layer==2 and .036 or layer==3 and .065 or .082
   local wave=sin(16.7*T-13*s+rand)*(.014+.042*gust)
   local width=1/amount
   local p0,p1=place(s-width*.5,e,0),place(s+width*.5,e,0)
   local wEnd=len(p1-p0)*.664
   local wBase=len(place(s-width*.5,.15,0)-place(s+width*.5,.15,0))*.72
   local size=layer==1 and max(.076,wEnd) or max(.059,wEnd)
   if dark then size=size*lerp(.96,.81,spread) end
   local function point(t)
     local z=lerp(root,e,t)
     local curl=wave*t^3+(.019+.011*rand)*t^5
     local pulse=layer==1 and (.016*gust*sin(T*17+index)*t^4) or 0
     local outer=center+.026*t+curl
     return lerp(u,v,z)+n*(h*sin(pi*z)+(lining and -.254-outer or outer))+Y*pulse
   end
   local hue=lerp(C(0xe8e2d5),white,.33+.66*rand)
   if dark then hue=lerp(C(0x101d32),C(0x26384d),rand)
   elseif layer==1 then hue=lerp(C(0xbccfda),ivory,.21+.63*rand)
   elseif layer==2 then hue=lerp(C(0xe1e3df),white,.34+.57*rand) end
   local ar={}
   local spine={}
   local seg=layer==1 and 27 or 17
   local sides=16
   for j=0,seg do
     local t=1-(1-j/seg)^1.488
     local c=point(t)
     local dir=unit(point(t+.0001)-point(t-.0001))
     local across=unit(cross(n,dir))
     local top=unit(cross(dir,across))*(lining and -1 or 1)
     local ratio=sin(pi*(.064+.936*t))
     local r=lerp(wBase,size,smooth(0,.77,t))*(max(.0002,ratio)^(.346+.104*(dark and 1 or 0)))
     local height=(.013+.013*sin(pi*t))*(.061+.94*ratio^.38)
     local highlight=dark and lerp(slate,hue,smooth(.15,.426,t)) or hue
     spine[j+1]=c+top*(height*1.18)
     for i=0,sides-1 do
       local f=i*tau/sides
       local x,y=cos(f),sin(f)
       local cleft=1-(abs(x)>.94 and rand>.21 and (j==(index%4+6) or j==(index%4+12)) and .113 or 0)
       local dr=r*x*cleft*(1+.052*sin(2.28*j+2*index)*x)
       local shaft=top*(height*(y+.184*y^7))
       local q=c+across*dr+shaft+dir*(.048*abs(x)*ratio*min(1,e*1.6))
       local tone=.925+.096*y-.146*x*x+.057*t+.022*cos(2.5*j+x*7)*ratio
       local base=lerp(highlight,dark and C(0x536977) or C(0xfff8d8),.077*x^6+.071*t^3)
       add(ar,q);add(ar,base*tone)
       ar[#ar+1]=tau*((layer==1 and 78 or layer==2 and 47 or 29)*t-(3.74+1.3*t)*abs(x)*ratio+.64*x*x+.19*sin(8*t+index+2*x))
     end
   end
   R.grid(vaneMat,sides,seg+1,ar,true,false,false,true)
   if layer<=2 then
     local hcol=dark and C(0x59687a) or C(0xfff2d9)
     pipe(plume,spine,hcol,{.0037,.0027,.002,.0004},5,seg,n)
   end
 end
 for layer,num in ipairs{22,19,16,13} do
   for i=0,num-1 do
     local s=(i+.47+.16*(layer%2))/num
     vane(s,layer,i,num)
     if not near and layer>=2 then vane(s,layer,i,num,true) end
   end
 end
end

-- One advancing swell and the fans of water shed when it meets the wall.
-- The roots of the plumes share a world position, so the camera actually
-- passes the spray. Free droplets continue along ballistic trajectories.
local function breaker()
 local dt=T-2.917
 if dt<-.81 or dt>1.59 then return end
 local x0=tau*gear*radius*.858*3-travel-1.306
 local swell=smooth(-.8,-.004,dt)-smooth(.016,.45,dt)
 local foam=C(0xddfcfb)
 local pale=C(0x9bdfe3)
 local blue=C(0x19939c)
 local h=lerp(-.69,1.049,swell)
 local function base(x)
   local envelope=peak(x,1.84)
   local w=.067*sin(11*x+dt*6)+.033*sin(24*x+dt*12)+.035*sin(x*38+dt*21)
   local height=-.78+(h+.78+w*swell)*envelope
   local z=-2.32+min(0,dt+.018)*3.67+.136*sin(x*2.71)+.07*sin(x*9)
   return V(x0+x,height,z)
 end
 if dt<.45 then
   grid(water,121,22,function(u,v)
    local x=lerp(-3.34,3.34,u)
    local p=base(x)
    local q=sin(pi*v)
    local d=1-v
    local col=lerp(C(0x0c8195),C(0x6cd8da),.108+.723*v)
    local crest=smooth(.724+.064*sin(x*17),.978,v)
    local pt=V(p[1],lerp(-.874,p[2],sqrt(v)),p[3]-.78*d+.23*q+.093*sin(8*v+x*7)*q)
    return pt,lerp(col,foam,crest)
   end)
   grid(water,121,20,function(u,v)
    local x=lerp(-3.34,3.34,u)
    local p=base(x)
    local q=sin(pi*v)
    local col=lerp(C(0x0c6180),pale,.176+.472*v)
    local crest=smooth(.872+.053*sin(x*17),.985,v)
    local pt=V(p[1],lerp(-.788,p[2],v),p[3]+.448*(1-v)-.32*q+.094*sin(13*v+x*8)*q)
    return pt,lerp(col,foam,crest)
   end)
   for i=1,166 do
     local x=noise(i+101)*4.34-2.17
     local p=base(x)
     local r=.018+.068*noise(i+126)
     ell(mist,p+V(.02*sin(dt*7+i),.062*noise(i*18),.111*sin(i*49+dt*11)),lerp(foam,pale,noise(i+565)),r*1.31,r*.89,r,8,4)
   end
 end
 if dt<-.044 then return end
 local function origin(q)
    return V(x0+q,.563,-2.238+.061*cos(7*q))
 end
 -- Corrugated, turning plumes. Narrowing the top breaks the crest into
 -- individual streamers without creating a flat curtain of blue.
 for j=1,23 do
   local q=(j-12)*.134
   local t=dt+.044-.091*abs(q)-.05*noise(j+798)
   local scale=peak(q,1.43)*(.72+.39*noise(j+417))
   local reach=.273+.141*scale
   if t>0 and t<reach then
     local endtime=smooth(reach,reach-.167,t)
     local launch=3.85+4.83*scale+.58*sin(7*j)
     local xvel=q*(1.47+.96*noise(j+99))-.83+1.46*noise(j+16)+.62*cos(4*j)
     local zvel=.28+1.3*noise(j+281)
     local r=(.151+.109*noise(923+j))*sqrt(endtime)
     local function crest(u,v)
        local angle=u*2-1
        local ripple=sin(j+u*14)+.6*sin(j*9+u*22)
        local d=t*(.362+.638*v)*(1+.085*ripple*v)
        local y=.528*(1-v)+(launch*d-6.27*d*d)*v^.72
        local curl=(.193*sin(3.5*v+j)+.068*sin(9*v-2*j))*sin(v*pi)*min(1,t*7)
        local p=origin(q)
        local w=r*(1.27-.826*v+.21*cos(t*17+v*6+.6*j))
        return p+V(xvel*d*v+angle*w+curl,(y-.574*(1-v))*(.81+.19*endtime),zvel*d*v+curl*.61+.078*angle^2+.076*ripple*v)
     end
     grid(water,9,13,function(u,v)
       local a=sin(pi*u)
       local whiten=.34+.47*v+.127*sin(u*11+v*7+j)+.185*(1-a)
       local col=lerp(blue,pale,whiten)
       col=lerp(col,foam,smooth(.46+.235*sin(u*15+j),.86,v))
       return crest(u,v),col
     end)
     for k=0,7 do
       local u=k/7
       local r=(.012+.053*noise(j*101+k))*endtime*smooth(.004,.058,t)
       local pt=crest(u,1)
       local f=V(xvel,launch-12.6*t,zvel)
       pod(mist,pt,lerp(foam,white,noise(j*991+k)),f,1.87*r,r,.95*r,7)
     end
     for k=1,23 do
       local u=noise(j*237+k)
       local v=.24+.76*noise(k*13+j*991)^.49
       local point=crest(u,v)+Z*(.018+.03*noise(k*979+j))
       local dir=V(xvel+.18*sin(k),launch-12.6*t,zvel)
       local rad=(.009+.033*noise(k*21+j*531))*endtime
       pod(mist,point,lerp(pale,foam,.27+.64*v),dir,rad*1.82,rad,rad,7)
     end
   end
 end
 for i=1,2240 do
   local phase=noise(1717+i)
   local q=lerp(-1.626,1.688,noise(147+i))
   local age=dt+.031-.073*abs(q)-.219*phase^2
   if age>.0 then
     local diffuse=i%8==0
     local speed=lerp(3.19,9.38,noise(741+i))*peak(q,2.89)
     local fwd=lerp(-2.71,4.598,noise(i+716))+.83*q
     local vz=lerp(-.65,diffuse and 5.29 or 3.385,noise(i+114)) 
     local fade=smooth(0,.037,age)*smooth(diffuse and 1.35 or 1.12,.421,age)
     local y=age*(speed-5.483*age)
     local p=origin(q)+V(age*fwd,y,age*vz)
     if y>-.155 and p[1]>-5.17 and p[2]<4.29 and fade>0 then
       local vel=V(fwd,speed-10.966*age,vz)
       local lum=noise(933+i)
       local r=(.003+.023*noise(i+91)^3)*fade
       local sunhot=peak(p[1]+(cam[3]-p[3])*.282,1.35)
       local spec=lum>.91 or lum+.32*sunhot>.918
       local hue=spec and lerp(C(0xfff1b0),white,noise(i+45)) or lerp(C(0xb4e0e4),C(0xf5fefa),lum)
       local streak=min(r*4.45,r+.00309*len(vel))
       pod(spec and lit or dropletMat,p,hue,vel,streak,r,r,8)
     end
   end
 end
end

-- A hand-rolled silk neckerchief. Two free ends lag in the airstream.
local function cravat()
 local turquoise=C(0x018897)
 local teal=C(0x00506f)
 local silkblue=C(0x05a6ab)
 local braid=C(0xffcf68)
 local center=V(.228-.028*alarm,2.448-.041*recoil-.021*alarm+.014*pride,(body[3]+head[3])*.5)
 local function wrap(theta,t)
   local f=cos(theta);local g=sin(theta)
   local y=.158*(t-.491)-.028*f+.009*sin(theta*3+5*t)
   local dr=.014*sin(11*t+.61*sin(3*theta))-.017*(t-.38)+.016*sin(t*pi)
   local pos=center+V((.327+dr-.042*t)*f,y,(.329+dr-.034*t)*g)
   return pos
 end
 grid(silk,52,18,function(u,t)
   local c=lerp(teal,turquoise,.61+.25*sin(12*t+sin(u*7)))
   return wrap(u*tau,t),c
 end,true)
 for _,t in ipairs{.004,.127,.93} do
   sweep(silk,56,6,function(u)
    local a=u*tau
    local r=t==.127 and .0045 or .0061
    return wrap(a,t),Y*r,V(cos(a),0,sin(a))*r,t==.127 and braid or silkblue
   end,true)
 end
 for edge=0,1 do
   grid(silk,52,2,function(u,v)
     local a=u*tau
     local p=wrap(a,edge)
     local radial=V(cos(a),0,sin(a))
     return p-radial*(.11*v)+Y*((1-2*edge)*.012*v),lerp(turquoise,teal,v)
   end,true)
 end
 local knot=center+V(-.252,.028,.213)
 pod(silk,knot,turquoise,V(.25,1,.32),.119,.087,.086,23)
 pod(silk,knot+V(-.03,.003,.028),teal,V(-.32,1,.15),.123,.069,.075,24)
 -- The cloth twists through the turn rather than translating a silhouette.
 for j=1,2 do
   local span=j==1 and 1.025 or .751
   local function cloth(u,v)
    local t=T-.17*u
    local wind=smooth(2.79,3.231,t)-smooth(3.82,4.63,t)
    local phi=11*u-8.3*T+2.23*j+wind*sin(23*t+5*u)
    local twist=.37+.42*sin(phi*.61+1.4*j)+.4*wind
    local x=-span*u+.039*cos(v*pi*2)*u^7
    local y=u*(j==1 and .113 or -.023)+(.053+.057*wind)*sin(phi)*u+.128*wind*u
    local z=((j==1 and .112 or .067)+.285*wind)*u+.035*u*cos(phi*.82)
    local w=(.072+.019*sin(u*pi))*(.62+.38*smooth(0,.21,u))*(j==1 and 1 or .79)
    return knot+V(x,y,z)+V(0,cos(twist),sin(twist))*(w*(v*2-1))+Z*(.009*sin(v*tau-4*u))
   end
   grid(silk,44,12,function(u,v)
      local c=lerp(j==1 and teal or C(0x01546b),j==1 and silkblue or turquoise,.44+.391*sin(v*4.6+.39*sin(7*u)))
      if u>.873 and u<.912 then c=braid end
      return cloth(u,v),c
   end)
   for _,v in ipairs{.011,.885,.988} do
     local pts={}
     for i=0,41 do pts[i+1]=cloth(i/41,v)+Z*.001 end
     pipe(silk,pts,v==.885 and braid or turquoise,v==.885 and .003 or .004,6,41,Z)
   end
 end
end

local function subject()
 local group=R.mark()
 bicycle(); birdlegs(); trunk(); wing(-1); wing(1); cravat(); portrait()
 -- Roll about the tyre contact line. A small yaw correction lags the lean.
 local lean=-.017*cos(crank-.12)+.076*peak(T-3.384,.222)-.061*peak(T-3.72,.207)+.030*peak(T-4.072,.211)-.012*peak(T-4.31,.184)
 local yaw=.008*sin(crank+.26)-.036*peak(T-3.526,.196)+.025*peak(T-3.953,.202)
 local function basis(a) return rotate(rotate(a,X,lean),Y,yaw) end
 R.pose(group,O,basis(X),basis(Y),basis(Z))
 return group
end

for frame=first,first+count-1 do
 setup(frame); action()
 sky(); bay(); sea(); breaker(); promenade()
 subject()
 R.frame()
end
