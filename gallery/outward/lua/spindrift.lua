-- Entrained air. Small bubbles separate from a wave, the pup's nose and the
-- glass. Drag rapidly arrests the horizontal component of their impulse.
local path=require("dive")
local C=require("camera")
local P=require("post")
local air={1.31,2.21,1.971}
local sun={2.41,2.69,2.097}
local foam={.813,1.96,1.791}

local function blow(x,y,z,f,emit,seed,n,h,v,lr,sz)
  local rand=rng(seed)
  for j=1,n do
    local phi=rand(tau)
    local drift=rand(.24,1.25)
    local speed=rand(.397,1.49)
    local pause=rand()^2*.23
    local rngZ=rand(-.93,.27)
    local r=sz*(.143+.847*rand()^5)
    local age=(f-emit)/24-pause
    local dt=max(.0,age)
    local glide=1-exp(-3.74*dt)
    local width=(.041+.87*glide)*drift*h
    local wobble=(.017*glide+.006)*sin(13*dt+phi)
    local a=smooth(-.011,.031,age)*smooth(2.69,.97,age)
    if a>0 then
      local X=x+width*cos(phi)+lr*glide+wobble
      local Y=y+width*sin(phi)*.741+v*speed*(.31*glide+dt)+.027*dt*dt
      local Z=z+rngZ*width+.031*cos(19*dt+phi)
      local R=r*(.63+.4*glide)
      if j%4==0 then point(nil,X,Y,Z,R*.49,sun,a,0,3)
      else point(nil,X,Y,Z,R,air,a,2) end
    end
  end
end

local function trail(f,start,finish,seed,n,amount)
  local random=rng(seed)
  for j=1,n do
    local emission=random(start,finish)
    local age=(f-emission)/24
    local a=random(tau)
    local p=random(-.45,.067)
    local r=random(.004,.024)
    local lift=random(.341,.911)
    if age>0 and age<1.83 then
      local m=P.location(emission,C.scene(emission))
      local x,y,z=transform(m,p,.171*sin(a),.171*cos(a))
      local k=1-exp(-3.19*age)
      point(nil,x-.07*k+.031*sin(13*age+a),y+age*lift,z-.067*k,r*(.593+.59*k),
        foam,amount*smooth(0,.034,age)*smooth(1.81,.691,age),2)
    end
  end
end

return function(f)
  if f>25 and f<79 then
    blow(.641,.253,-.261,f,29,6619,219,.77,.631,.13,.041)
    blow(1.279,.347,.177,f,38,391,167,.61,.72,.09,.054)
  end
  trail(f,32,58,4394,53,.741)
  trail(f,78,91,633,127,.961)
  if f>=78 then
    blow(.343,.034,-.479,f,78,171,168,.567,.861,.136,.069)
    blow(.49,.257,-.596,f,81,408,71,.491,1.07,.263,.04)
  end
  if f>=103 then
    blow(.487,.147,-2.401,f,103,14678,54,.237,.914,.163,.057)
  end
end
