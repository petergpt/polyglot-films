-- Reusable pelagic minnows. Positive local z faces the nose.
local S={}
function S.build()
  S.body=material{spec=.72,rim=.19,shine=.43,caustic=.56,mirror=.23,back=.23,shadow=0}
  S.silhouette=material{spec=.15,rim=.06,caustic=.1,shadow=0}
  S.fin=material{spec=.25,rim=.2,shine=.36,caustic=.52,back=.49,shadow=0}
  S.dark=rgb(0x070f1c)
  S.blue=rgb(0xa5ddeb)
  S.silver=rgb(0xdce5f3)
  S.gold=rgb(0xfeb12d,1.6)
end

local function fish(n,h,beat,d)
  local f={}
  local height=d or .112
  f.body=mesh(n,h,function(u,v)
    local a=tau*u
    local tail=(1-v)^2
    local rad=sin(v*pi)^.66*(.59+.81*v)+.13*tail
    local x=rad*cos(a)*.056+tail*.095*sin(beat-3*v)
    local y=rad*sin(a)*height-.008
    local z=v*.81-.34
    local side=smooth(.44,.11,sin(a))
    local silver=gauss(sin(a)*3)
    local c=.17+.61*side+.46*silver
    return x,y,z,c+.024,c+.11+.1*silver,c+.26,.99999
  end,true)
  f.tail=mesh(3,4,function(u,v)
    local a=(v-.5)*2
    local l=u*(.09+.15*abs(a))
    local q=sin(beat)*.095+sin(beat+1.05)*l*.81
    return q*u+sin(beat)*.095*(1-u),a*(.018+.11*u)-.008,-.337-l,.9,.88,.8
  end)
  return f
end

function S.begin(detail,d)
  local frames=10
  S.phase={}
  for i=1,frames do S.phase[i]=fish(detail or 6,detail and detail+2 or 6,tau*i/frames,d) end
end

function S.swim(x,y,z,yaw,pitch,roll,length,phase,c,fin,eye,depth)
  local p=pose(x,y,z,yaw,pitch,roll,length)
  local model=S.phase[1+floor((phase/tau%1)*#S.phase)]
  put(p,model.body,depth and S.silhouette or S.body,c or S.silver)
  put(p,model.tail,S.fin,fin or c or S.silver)
  if eye then
    for side=-1,1,2 do bead(p,matte,S.dark,.038*side,.026,.301,.015,.021,.021,0,0,0,grainOrb) end
  end
end

function S.river(seed,t,n,cx,cy,cz,w,h,d,speed,size,c,fin)
  local random=rng(seed)
  for i=1,n do
    local a=random(tau)
    local x0=random(-1,1)
    local s=random(.74,1.15)*size
    local dx=speed*t*(1+.085*cos(a))
    local x=cx+w*x0+dx
    local z=cz+random(-1,1)*d+.2*sin(a+t*.91)
    local y=cy+random(-1,1)*h*sqrt(1-x0*x0)+.15*sin(x*.83+t*.84)+.07*cos(a+t*1.57)
    local yaw=speed>0 and pi*.5+.22*sin(a+t*1.1) or -pi*.5+.22*cos(a+t*.74)
    S.swim(x,y,z,yaw,.1*sin(a+t),.27*sin(a+5*t),s,a+13*t,c,fin,true)
  end
end

return S
