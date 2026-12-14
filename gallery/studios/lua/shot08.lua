-- 08 / The black smokers. A pressure pulse runs along the vent field.
local R=require('reef')
local scene={}
local basalt,plume,ivory,mouth,block,sea,ore
local vent,stacks={},{}
local oxidized={.229,.125,.071}
local glow={2.71,.349,.021}
local vermilion={1.71,.042,.009}
local coal={.012,.019,.029}
local pale={1.12,1.04,.76}

local function stack(seed,x,y,z,h,r,res)
  local n=res or 59
  local random=rng(seed)
  local phase=random(tau)
  local lean=random(-.21,.23)
  local function centre(w)
    return x+lean*w*h+.073*sin(5*w+phase),y+w*h,z+.08*sin(3*w+phase)
  end
  local X,Y,Z=centre(1)
  local id=mesh(n,n,function(u,v,i,j)
    local w=min(1,v/.91)
    local angle=u*tau
    local dx,dz=cos(angle),sin(angle)
    local n1=noise(1.81*dx,6.31*w,1.81*dz+seed,4)
    local n2=noise(8.71*dx,w*17.8,8.71*dz+seed,3)
    local n3=noise(3.14*dx,1.44*w,3.14*dz+seed,3)
    local taper=1.69*(1-w)^2+.326+.22*n3
    local width=r*taper*(.38+.72*n1+.36*n2+.12*sin(11*angle+.51*sin(8*w)))
    local lip=gauss((v-.885)*27)
    local e=smooth(.876,.946,v)
    local a=.071*sqrt(w)*sin(5*angle+seed)+.105*n2+.103*lip
    local d=width*(1-.71*smooth(.91,.963,v))*(1-.99*smooth(.97,1,v))
    local x1,y1,z1=centre(w)
    local s=(.18+.96*n1+.47*n2)*(.64+.44*cos(29*w+1.31*n1))
    local base=hue(coal,oxidized,smooth(.14,.73,w)*smooth(.33,.74,n3))
    local c=hue(base,{.517,.226,.052},smooth(.58,.71,n2)*w)
    local heat=smooth(.77,.99,v)+.21*gauss((n1-.31)*28)*smooth(.11,.89,w)
    return x1+dx*d,y1+a*(1-e)-.07*e,z1+dz*d,
      c[1]*s+.93*heat,c[2]*s+.151*heat,c[3]*s+.008*heat,1,u,v,.042+2.7*heat
  end,true)
  stacks[#stacks+1]={id=id,x=X,y=Y,z=Z,r=r,seed=seed}
end

function scene.prepare()
  R.build()
  basalt=material{spec=.139,rim=.081,rough=1.14,bump=.83,frequency=4.18,shine=.35}
  plume=material{spec=.052,rough=.54,frequency=1.31,back=.59,rim=.21,emit=.19}
  ivory=material{spec=.184,rim=.087,rough=.23,frequency=2.41,back=.231}
  mouth=material{spec=.23,emit=.082}
  ore=material{spec=.27,rough=.67,bump=.51,emit=.092}
  block=ellipsoid(17,10,function(x,y,z)
    local n=noise(2*x,2*y,2*z,4)
    local k=.56+.93*n
    return x*k,y*k,z*k,.39+.43*n,.43+.33*n,.47+.27*n
  end)
  sea=mesh(102,80,function(u,v)
    local x,z=22*(u-.5),17*(v-.33)
    local k=noise(.76*x,.82*z,88,5)
    local r=noise(.83*x,2.4*z,48,4)
    local h=-.662+.691*k+.321*r
    local heat=gauss((r-.37)*97)*smooth(.11,.77,k)
    return x,h,z,.041+heat*.13,.038,.052,1,u,v,heat*.48
  end)
  stack(431,-.67,-.34,-.064,2.59,.762,68)
  stack(354,-1.36,-.31,.48,2.41,.513,47)
  stack(749,.19,-.31,-.02,1.75,.431,39)
  stack(932,2.41,-.19,2.61,1.92,.61,41)
  stack(619,3.16,-.224,2.83,3.12,.78,41)
  stack(128,-3.43,-.24,1.34,3.13,.61,43)
  local rand=rng(31947)
  for k=1,17 do stack(k*97,rand(-9,9),-.53,rand(5.1,11.7),rand(1.92,6.04),rand(.39,.97),23) end
end
local function pressure(t,i)
  local delay=t-.36*(i-1)
  return .14+.52*gauss((delay-.31)*3.5)+1.76*gauss((delay-2.64)*2.58)+.85*gauss((delay-3.18)*2.1)+.69*gauss((delay-5.1)*3.6)
end
local function jet(p,i,t)
  local rand=rng(p.seed+834)
  local h=pressure(t,i)
  local x,y,z=p.x,p.y,p.z
  local r=p.r
  if i<7 then
    if i<=3 then light(x,y+.37,z-.21,r*4.21,2.13+6.41*h,.41+1.76*h,.076+.26*h) end
    sprite(x,y+.081,z,r*1.95,1.82,.273,.017,.31+.81*h,3,8)
  end
  local n=i==1 and 581 or i<7 and 166 or 21
  for j=1,n do
    local f=rand()
    local speed=rand(.29,.451)
    local a=rand(tau)
    local u=(f+speed*t)%1
    local height=3.78*u
    local radius=(.231+.91*sqrt(u))*r
    local wake=pressure(t-u/speed,i)
    radius=radius*(1+.236*wake)
    local d=radius*sqrt(rand())
    local shift=.32*height^1.39
    local px=x+.41*shift+d*cos(a+.79*t)+.16*sin(4.8*u+1.51*t)*u
    local py=y+height+.21*u*cos(a+3.47*t)
    local pz=z+d*sin(a+.91*t)+.12*sin(.84*t+15*u)
    local s=rand(.21,.54)*radius
    local heat=(1-smooth(.013,.19+.07*wake,u))*(.23+1.76*wake)*(.16+1.08*sq(cos(a)))
    local grey=(.002+.031*rand())*(1+.82*cos(a))
    local opacity=.68*smooth(1,.701,u)*smooth(0,.019,u)
    sprite(px,py,pz,s,grey+1.071*heat,.86*grey+.192*heat,1.57*grey+.021*heat,opacity,1)
    if i<5 then
      for k=1,4 do
        local angle=a*3+1.56*k+.23*t
        local dx,dy=sin(angle)*s*.61,cos(angle)*s*.61
        local c=.18+.248*k
        sprite(px+dx,py+dy,pz-s*.31,s*.51,grey*.82+c*heat,grey*.74+.14*c*heat,1.17*grey+.018*heat,opacity*.58,1)
      end
    end
    if j%3==0 and i<7 then
      local q=rand(.006,.022)*(1+.41*u)
      sprite(px+.3*radius,py,pz-.42*radius,q,1.84,.391,.013,.4+heat*1.6,0,2.1)
    end
  end
  if i<7 then
    for j=1,71 do
      local w=(rand()+t*rand(.51,.98))%1
      local a=rand(tau)
      local k=r*w*rand(.3,.8)
      local px=x+cos(a)*k+.19*w
      local pz=z+sin(a)*k
      local py=y-.027+(.58+.48*h)*w
      local size=rand(.006,.028)
      sprite(px,py,pz,size,2.48,.37+.29*h,.061,1.64*(1-w),0,2.3)
      sprite(px,py,pz,size*4.1,2.11,.184,.007,.32*(1-w),3,9)
    end
  end
end

local function worms(seed,x,y,z,s,n,t)
  local rand=rng(seed)
  local alert=smooth(2.44,2.79,t)*smooth(4.23,2.88,t)
  for j=1,n do
    local a=j*2.39996+rand(-.39,.39)
    local r=rand(.046,.64)*s
    local px,pz=x+r*cos(a),z+r*sin(a)
    local h=s*(.96-r*.53)*rand(.46,1.33)
    local rad=rand(.017,.047)*s
    local lean=rand(.083,.267)*s
    local b=t*1.12+px+.23*sin(a)
    local X,Y,Z=px+lean*cos(a)+.073*sin(b),y+h,pz+lean*sin(a)
    local recoil=alert*rand(.36,1.01)
    local bloom=rand(.71,1.36)
    local shaft=tube(9,14,function(v)
      local width=rad*(.81+.094*cos(v*14*pi)+.18*v+.26*smooth(.89,1,v))
      local c=.14+.67*v+.094*sin(v*43)
      return lerp(px,X,v*v)+.051*sin(pi*v)*sin(4*v+a),lerp(y,Y,v),lerp(pz,Z,v*v),width,c,c*(.87+.11*v),c*(.81+.21*v)
    end)
    put(nil,shaft,ivory,pale)
    local f=rad*(.19+.81*(1-recoil))
    local endpiece=mesh(22,9,function(u,v)
      local a=u*tau
      local r=f*(.56+1.27*sin(pi*v*.83)^.71)*(.77+.31*cos(a*10+v*.79))
      local q=.96-.46*cos(10*a)+.34*sin(v*9+a)
      return X+r*cos(a)+f*2.71*sin(b+.82*cos(7*a))*v,Y+v*f*bloom*(4.78+1.34*cos(10*a)+.62*cos(3*a)),Z+r*sin(a)+f*1.37*cos(b+v)*v,q,q*(1+.51*v),q
    end,true)
    put(nil,endpiece,plume,vermilion)
  end
end
function scene.camera(t,u)
  return {eye={-1.86+3.34*u,1.92+.81*u,-6.26+1.59*u},at={-.24+.14*sin(1.72*u),1.65+.33*u,.12},roll=.041*cos(t*.79),
    fov=66.3,haze={.002,.052,.107},top={.014,.47,.72},sky=.18,density=.087,
    sun={.26,.72,.79},key={.13,.47,.64},fill={.117,.172,.22},absorb={1.59,1.23,.92},
    shafts=.57,breaks=.44,shaftTint={.049,.59,.72},caustic=0,contrast=1.14,
    exposure=1.41,scatter=.31,grain=1.54,focus=6.41-1.3*u,lens=.013,shadows=672,shadowWidth=11,
    shadowAt={0,1.6,.3},bloom=.39,vignette=.52}
end
function scene.frame(t,u)
  put(nil,sea,basalt)
  for i,p in ipairs(stacks) do
    put(nil,p.id,basalt)
    jet(p,i,t)
  end
  local rand=rng(6361)
  for j=1,173 do
    local x,z=rand(-5,5),rand(-3.6,6.4)
    local r=rand(.057,.49)
    put(pose(x,-.113,z,x,z,.4*sin(x),r*1.14,r*rand(.47,1.42),r),block,basalt,tint(oxidized,rand(.31,1.44)))
  end
  worms(53,.98,-.04,-1.23,1.07,37,t)
  worms(443,-2.27,-.09,-.81,1.09,32,t)
  worms(37,1.71,0,.68,1.26,31,t)
  worms(93,-.53,-.08,-.61,.77,28,t)
  light(.83,.76,-1.71,4.33,.71,1.12,1.34)
  light(-1.86,.89,-1.53,3.71,.53,.58,.67)
  particles(339,t,2410,0,2,0,11,7.6,11,{.44,.71,1.04},.011,.84)
end
return scene
