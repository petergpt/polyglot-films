-- 06 / Cinnabar. A ripple of colour starts at the eye and runs into eight arms.
local R=require('reef')
local F=require('forge')
local scene={}
local skin,cup,iris,eye,mantle,head,rim,cups,spotted,sea,rock
local black={.009,.005,.008}
local rust={1.37,.137,.041}
local red={.55,.014,.018}
local coral={1.07,.372,.237}
local dull={.096,.126,.107}
local lightDull={.41,.46,.312}
local function chromatophores(x,y,z,s,u,mark)
  local a=noise(4*x,4*y,4*z,3)
  local b=noise(15*x,15*y,15*z,2)
  local p=smooth(.13,.41,u-.21*s-.18*(a-.44))
  local k=.21+.94*a+.48*b
  local w=smooth(.66,.82,b)
  local c=hue(hue(dull,lightDull,smooth(.41,.72,a)),hue(red,rust,a),p)
  local e=clamp(.39*w+(mark or 0))
  return lerp(c[1],1.92,e)*k,lerp(c[2],.85,e)*k,lerp(c[3],.42,e)*k
end

function scene.prepare()
  R.build()
  local grain=texture(314,366,function(u,v)
    local n=noise(u*61,v*67,5,3)
    local h=noise(16*u,13*v,53,4)
    local p=smooth(.67,.77,n)
    local v0=.14+.81*n+.51*h
    return v0+p*.36,v0+.53*p,v0+.68*p
  end)
  skin=material{texture=grain,spec=.207,rim=.11,shine=.69,rough=.7,bump=.28,frequency=3.24,caustic=.56,emit=.081,wrap=.201}
  rim=material{texture=grain,spec=.074,rough=.32,bump=.23,frequency=1.8,rim=.119,emit=.09}
  cup=material{spec=.181,rim=.071,back=.32,rough=.23,shine=.41}
  eye=material{spec=.46,shine=.78,mirror=.29,rim=.066}
  iris=mesh(76,14,function(u,v)
    local a=u*tau
    local r=.017+v*.173
    local n=noise(cos(a)*36,sin(a)*36,v*3,2)
    local q=(.083+1.29*n+.16*sin(7*a+2*v))*(.38+.62*smooth(1,.89,v))
    local e=.061+.18*n
    return cos(a)*r,sin(a)*r*.87,.056*(1-v*v),q*1.5,q*.693,q*.096,1,u,v,e
  end,true)
  cups=F.turn(21,{{-.46,.14,.43},{-.33,.77,.51},{-.06,.84,.81},{.21,.98,1.1},{.45,.96,1.3},{.51,.69,1.17},{.33,.53,.6},{.09,.46,.29},{-.04,.03,.11}})
  sea=R.floor(23,23,0,7,function(x,z)
    return -1.53-.19*z+.21*noise(3*x,3*z,37,3)
  end,58)
  rock=mesh(88,43,function(u,v)
    local a=u*tau
    local n=noise(2.7*cos(a),2.4*sin(a),4*v,4)
    local m=noise(8*cos(a),8*sin(a),9*v,4)
    local r=(.21+2.03*v^.72)*(.82+.37*n)
    local h=-.764-.186*v-.431*v^9+.184*(m-.46)
    local c=.07+.14*n+.19*m
    return r*cos(a),h,r*sin(a)*.74,.51*c,.71*c,.51*c
  end,true)
end

local function arm(m,t,progress,side,k)
  local n=85
  local xx,yy,zz,bx,by,bz=0,0,0,0,-.74,-.66
  local azimuth=({.43,1.01,1.81,2.67})[k]*side
  local len=({2.396,3.38,3.17,2.74})[k]*(1+.061*side)
  xx,yy,zz=.38*sin(azimuth),-.227,-.42*cos(azimuth)
  local p={}
  local breathe=.07*cos(3*t+azimuth)
  local flare=smooth(.18,.78,progress-.057*side)
  for j=0,n do
    local w=j/n
    local idle=sin(5.29*w-t*1.6+azimuth)
    local curl=smooth(.51,.99,w)
    local pitch=-1.29+.85*smooth(0,.24,w)+.41*smooth(.1,.41,w)
    local yaw=azimuth+.15*idle
    if k==1 then
      pitch=-1.086+.99*smooth(0,.31,w)+.41*idle*w+curl*(1.07+.98*flare+.53*side)
      yaw=azimuth+side*(.33*sin(6.81*w+1.46*t+side)+smooth(.41,.89,w)*(2.01-.54*flare))
    elseif k==2 then
      local high=side==1 and flare or .45-.51*flare
      pitch=-.82+1.1*smooth(0,.33,w)+.35*sin(7*w-1.26*t)+.57*high*smooth(.1,.45,w)
      pitch=pitch+curl*(4.34-.78*high)
      yaw=azimuth+side*(.63*smooth(.22,.74,w)+.27*idle)
    elseif k==3 then
      pitch=-.91+1.02*smooth(0,.31,w)+.14*idle+curl*(3.41+.52*idle)
      yaw=azimuth+side*(.14+.38*sin(6*w+t))
    else
      pitch=-.81+.68*smooth(0,.29,w)+.26*idle+curl*(1.13+.26*flare)
      yaw=azimuth-.215*side+.12*idle
    end
    local dx,dy,dz=sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch)
    if j>0 then
      local step=len/n*(1-.31*smooth(n-4,n,j))
      xx,yy,zz=xx+dx*step,yy+dy*step,zz+dz*step
    end
    local radius=(.247*(1-w)^.91+.013)*sqrt(1-smooth(n-3,n,j))
    local floorH=-.856-.083*zz*zz-.072*xx*xx+radius
    local h=.5*(yy+floorH+sqrt((yy-floorH)^2+.0013))+breathe*.29
    p[j]={xx,h,zz,radius}
  end
  -- The seafloor compresses the path. Parallel transport has to follow the
  -- *displaced* centreline or the rings can fold back over one another.
  for j=0,n do
    local r=p[j]
    local before,after=p[max(0,j-1)],p[min(n,j+1)]
    local dx,dy,dz=unit(after[1]-before[1],after[2]-before[2],after[3]-before[3])
    local cx,cy,cz=unit(cross(dx,dy,dz,bx,by,bz))
    bx,by,bz=cross(cx,cy,cz,dx,dy,dz)
    local w=j/n
    local angle=(k==1 and side*1.09 or -side*.16)*w+.24*sin(t*1.44+azimuth+3*w)
    local ca,sa=cos(angle),sin(angle)
    local u,v,q=bx*ca+cx*sa,by*ca+cy*sa,bz*ca+cz*sa
    r[5],r[6],r[7]=u,v,q
    r[8],r[9],r[10]=cross(dx,dy,dz,u,v,q)
    r[11],r[12],r[13]=dx,dy,dz
  end
  -- Leave a continuous red web between the mantle and the pale oral
  -- surface. The colour break follows the roots of the two rows.
  local start=({side==1 and 30 or 35,side==1 and 20 or 29,23,25})[k]
  local armMesh=mesh(24,n,function(u,w,i,j)
    local r=p[j]
    local a=tau*u
    local q=r[4]*(1+.019*cos(8*a+7*w))
    local x=r[1]+q*(cos(a)*r[5]+sin(a)*r[8])
    local y=r[2]+q*(cos(a)*r[6]+sin(a)*r[9])
    local z=r[3]+q*(cos(a)*r[7]+sin(a)*r[10])
    local exposed=smooth(start-11,start+1,j)
    local r0,g0,b0=chromatophores(x,y,z,w+.17,progress,.24*exposed*gauss(3.2*sin(w*37))*sq(sin(a)))
    local k0=.77*exposed*smooth(.46,.943,cos(a))
    return x,y,z,lerp(r0,1.24,k0),lerp(g0,.37,k0),lerp(b0,.194,k0),1,u,w
  end,true)
  put(m,armMesh,skin)
  -- Keep both rows outside the crown. Place fewer large cups at the
  -- shoulder and progressively closer ones towards the thin tip. Each
  -- cup keeps the same tissue coordinate for the duration of the shot.
  local last=({77,76,79,79})[k]
  local intervals=({16,side==1 and 23 or 22,24,21})[k]
  local function gap(a,b)
    return sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2)
  end
  for row=-1,1,2 do
    local anchors={}
    for i=0,intervals do
      local l=(1-exp(-1.43*i/intervals))/(1-exp(-1.43))
      local j=lerp(start,last,l)
      local index=floor(j)
      local here,next=p[index],p[index+1]
      local r={}
      for h=1,13 do r[h]=lerp(here[h],next[h],j-index) end
      local u,v,w=unit(.91*r[5]+.387*row*r[8],.91*r[6]+.387*row*r[9],.91*r[7]+.387*row*r[10])
      local a,b,c=unit(cross(u,v,w,r[11],r[12],r[13]))
      local d,e,f=cross(a,b,c,u,v,w)
      local rise=(k==1 and 1.041 or 1.009)*r[4]
      anchors[i]={x=r[1]+rise*u,y=r[2]+rise*v,z=r[3]+rise*w,
        axis={u,v,w},across={a,b,c},along={d,e,f},r=r[4],j=j}
    end
    for i=0,intervals do
      local r=anchors[i]
      -- A cup fits inside a sphere of radius 1.079 times its scale.
      -- Reserve a small gap even where curling bunches up the skin.
      local scale=r.r*(.309+.014*cos(i*2.13))*(.81+.19*smooth(0,2,i))
      scale=scale*(1-.184*smooth(intervals-2,intervals,i))
      if i>0 then scale=min(scale,.413*gap(r,anchors[i-1])) end
      if i<intervals then scale=min(scale,.413*gap(r,anchors[i+1])) end
      local a,b,c=r.across,r.axis,r.along
      local q=affine(r.x,r.y,r.z,a[1]*scale,a[2]*scale,a[3]*scale,b[1]*scale,b[2]*scale,b[3]*scale,
        c[1]*scale,c[2]*scale,c[3]*scale)
      put(times(m,q),cups,cup,coral)
    end
  end
end

local function octopus(t,u)
  local m=pose(-.11+.19*u,-.03+.022*sin(t*2.7),.16-.19*u,-.216+.23*u,0,.047*sin(t*1.71))
  local look=smooth(.04,.26,u)
  local stretch=.605+.068*sin(t*2.38)+.327*look
  local bulb=ellipsoid(72,43,function(x,y,z,a,b)
    local s=noise(x*5,y*5,z*5,4)
    local r=.94+.126*s
    local R,G,B=chromatophores(x,y,z,0,u,.09*s)
    return x*r*(.69-.063*y),y*stretch*r+.43,z*.93*r+.27+.37*y,R,G,B
  end)
  put(m,bulb,skin)
  local hood=ellipsoid(69,37,function(x,y,z)
    local s=noise(x*5,y*5,z*5,4)
    local r=.947+.126*s
    local R,G,B=chromatophores(x,y,z,.16,u,0)
    return x*r*(.64+.14*y),y*.514*r+.086,z*.67*r-.167,R,G,B
  end)
  put(m,hood,skin)
  local skirt=mesh(146,35,function(a,v)
    local angle=a*tau
    local d=sin(4*angle+.16*cos(t))^2
    local hem=smooth(.84,1,v)^2
    local h=.187-.804*v+.039*d*v^3+.031*hem+.126*(1-d)^2*v^2
    local r=.614-.057*sin(v*pi)+v*v*(.026+.238*d)-.137*hem
    local x,z=r*sin(angle),-r*cos(angle)-.102
    local R,G,B=chromatophores(x,h,z,.23+.23*v,u,0)
    return x,h,z,R,G,B,1,5*a,v
  end,true)
  put(m,skirt,skin)
  for side=-1,1,2 do
    for k=4,1,-1 do arm(m,t,u,side,k) end
    local e=child(m,side*.476,.264+.066*look,-.513,pi-.93*side,.143,0,.897)
    local c=hue(dull,rust,smooth(.14,.29,u))
    bead(e,rim,c,0,.016,-.066,.348,.318,.261,0,0,0,ball)
    for j=1,15 do
      local a=pi*j/15
      local r=.021+.013*sin(j*2.31)
      bead(e,rim,tint(c,1.36),.21*cos(a),.148+.096*sin(a),.082+.012*sin(3*a),.023,.026,r,a,.21,0,pearl)
    end
    local open=.116+.76*look-.41*gauss((t-3.96)*5)
    local lid=child(e,.014*sin(t)*side,0,.177,-.075*cos(t),0,.046*sin(t*.63),1,open,1)
    bead(lid,eye,black,0,0,-.011,.211,.169,.054)
    put(lid,iris,cup)
    bead(lid,eye,black,0,0,.054,.152,.033+.009*sin(1.6*t),.019,0,0,0,ball)
    bead(lid,gleam,{1.24,1.64,1.42},-.046,.029,.074,.027,.011,.007,0,0,0,pearl)
    local arch=tube(9,24,function(w)
      local a=pi*w
      return .221*cos(a),.041+.141*sin(a)*open,.16+.051*sin(a),.044+.039*sin(a)
    end)
    put(e,arch,rim,c)
    local lower=tube(9,22,function(w)
      local a=pi*w
      return .228*cos(a),-.029-.152*sin(a)*open,.157+.022*sin(a),.031+.041*sin(a)
    end)
    put(e,lower,rim,tint(c,.71))
  end
end

function scene.camera(t,u)
  return {eye={-1.37+1.48*u,1.47-1.04*u,-5.64+.76*u},at={.059*sin(t),.041,-.191},fov=63,
    haze={.001,.042,.071},top={.081,.52,.64},sky=.18,roll=.047*sin(.82*t),
    sun={-.48,.81,.22},key={1.62,1.33,1.07},fill={.26,.21,.29},density=.094,
    absorb={1.84,1.31,.97},shafts=.42,breaks=.78,shaftTint={.086,.66,.67},caustic=.44,causticSize=3.64,
    contrast=1.18,exposure=1.19,scatter=.38,grain=1.43,focus=5.1-.73*u,lens=.016,
    shadows=910,shadowAt={0,.02,0},shadowWidth=7.2,bloom=.31,vignette=.59}
end
function scene.frame(t,u)
  put(nil,sea,R.stone,rgb(0x435849))
  put(nil,rock,R.stone)
  octopus(t,u)
  R.pinnacles(151,7,-7.41,-4.21,9.8,1.84,4.41,2.69,rgb(0x305040))
  R.pinnacles(328,9,8.4,-4.21,10.34,2.94,5.71,3.2,rgb(0x355345))
  for s=-1,1,2 do
    R.mound(341+s,3.56*s,-1.69,1.15+.83*s,1.31+.29*s,0)
    R.multi(R.fans[1],pose(s*2.93,-1.34,2.53,.13,.42,-.51*s,1.88-.31*s),R.soft,rgb(0x97572d))
  end
  local rand=rng(41)
  for i=1,45 do
    local x,z=rand(-4,4),rand(-3.5,4.4)
    if x*x+z*z>3.07 then
      local s=rand(.091,.54)
      put(pose(x,-1.32,z,x,0,z,s*1.34,s,s*1.11),R.rocks[i%4+1],R.stone,R.stones[i%7+1])
    end
  end
  light(-1.43,.96,-1.74,4.86,.65,.46,.32)
  light(.91,.77,1.21,3.85,.067,.41,.52)
  particles(579,t,2300,0,.37,1,11,6,12,{.46,.71,.67},.012,.52)
end
return scene
