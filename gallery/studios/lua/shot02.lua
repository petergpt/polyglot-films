-- 02 / A current of lanterns. A travelling pulse lights an entire bloom.
local scene={}
local film,skin,vein,thread,gut,small,filigree
local amber={1.14,.174,.044}
local rose={1.1,.058,.019}
local ivory={1.35,.56,.166}
local aqua={.031,.57,1.16}
local ice={.075,.46,.75}
local ruby={.92,.066,.22}
function scene.prepare()
  local vitrail=texture(768,192,function(u,v)
    local ripple=sin(50*v+tau*8*u)*.0025
    local n=noise(u*73,v*29,sin(16*tau*u),2)
    local n2=noise(234*u,57*v,8.7)
    local star=smooth(.69,.86,n2)*smooth(.18,.77,v)
    local ribs=abs(sin(tau*56*(u+ripple)))^10
    local c=.59+.61*n+star*4+.42*ribs
    return c,c+.38*ribs+star*3,c+1.44*ribs+star*7,.84+star+.32*ribs
  end)
  film=material{texture=vitrail,spec=.72,shine=.64,back=.76,rim=.94,shadow=0,opacity=.43,ambient=.8,emit=.27,rough=.22,frequency=4}
  skin=material{spec=.36,shine=.42,rim=.44,shadow=0,opacity=.41,ambient=.64,emit=.24}
  vein=material{emit=.81,spec=.26,rim=.42,back=.58,caustic=.15,shadow=0}
  thread=material{emit=.49,spec=.17,rim=.29,back=.42,shadow=0}
  gut=material{emit=.24,spec=.13,back=.73,rim=.19,shadow=0,opacity=.76}
  small=material{emit=.51,spec=.16,rim=.32,shadow=0,opacity=.39}
  filigree=material{emit=.68,spec=.08,rim=.11,shadow=0,opacity=.84}
end

local function cycle(t)
  return (.5-.5*cos(t*2.64))^2.6
end
local function cap(a,u,t)
  local curve=.04+u*1.81
  local beat=cycle(t-u*.105)
  local flutes=(.016+.017*u)*sin(16*a+.21*sin(7*u+t))+.012*cos(32*a-.24*sin(5*u))
  local r=sin(curve)*(1-.19*beat-.18*beat*u*u+flutes)+.027*u^8*sin(48*a)
  local y=(1+.24*beat)*.793*cos(curve)+.025*sin(8*a+.68*t)*u^3+.035*cos(16*a)*u^5
  local x,z=r*cos(a),r*sin(a)
  return x,y,z
end
local function tether(a,w,t,offset)
  local r0,y,z0=cap(a,.99,t-w*.38)
  local f=w*w
  local wave=sin(a*5-11*w+t*2.14)
  local x=r0*(1-.39*w)+.21*w*sin(a+8*w-1.8*t)+.14*f*sin(9*w+2*t+offset)
  local z=z0*(1-.35*w)+.16*w*cos(a*4+6*w-1.7*t)+.095*f*wave
  return x-.21*f,y-w*(1.19+offset)-.09*w*wave,z
end
local function jelly(t,high)
  local model={}
  local function add(id,mat,c,alpha)
    model[#model+1]={id,mat,c or {1,1,1},alpha or 1}
  end
  local n=high and 144 or 48
  local body=mesh(n,high and 35 or 13,function(u,w)
    local a=tau*u
    local x,y,z=cap(a,w,t)
    local edge=gauss((w-.944)*22)
    local bright=cos(8*a+.32*w+.18*sin(3.3*t))^12
    local grain=noise(x*17,y*17,z*17,2)
    local q=.34+.93*bright+.37*edge+.26*grain
    local e=1.12*edge+.13*bright
    return x,y,z,q,q*(.63+.56*bright),q*(.52+edge),.72+.28*(edge+bright),u,w,e
  end,true)
  add(body,high and film or small,{1,.95,.94})
  local curl=mesh(n,high and 14 or 4,function(u,w)
    local a=tau*u
    local x,y,z=cap(a,1,t)
    local k=(1-w*.28)*(1+.045*w*sin(45*a+6*w+2*t))
    local h=(.086+.045*sin(a*16+2*t)+.015*cos(26*a+t))*w^.74
    local q=.78+.3*sin(18*a+2*w+t)^2
    return x*k,y-h,z*k,q,q,q,1,u,w,.25+.59*w
  end,true)
  add(curl,skin,{1.44,1.86,2.82})
  local inside=mesh(high and 80 or 24,high and 14 or 5,function(u,w)
    local a=tau*u
    local b=w*pi
    local r=(.47+.079*sin(4*a+2*w+t*.3)+.056*cos(12*a+w*3+t*.31))*(1-.29*cycle(t))*sin(b)
    local x,z=r*cos(a),r*sin(a)
    local y=.19+.376*cos(b)+.067*sin(8*a+4*w)
    local q=.27+.43*sin(6*a+3*w)^2+.38*noise(x*9,z*9,y*4)
    return x,y,z,q,q*.83,q,1,u,w,.16+1.47*gauss((w-.31)*6)
  end,true)
  add(inside,gut,{1.04,.52,.52})
  local threads=high and 48 or 9
  for k=1,threads do
    local a=k*tau/threads
    local offset=.28+.29*(1+sin(k*3.13))+.74*cos(11*a)^2
    local rad=high and (.008+.0022*cos(k)) or .017
    local id=tube(high and 4 or 3,high and 50 or 19,function(w)
      local x,y,z=tether(a,w,t,offset)
      local c=.47+.46*cos(k+14*w-2*t)^2
      local pulses=gauss((w-((t*.54+k*.08)%1))*21)
      return x,y,z,rad*(1-.63*w),c,c,c,.18+.12*cos(k)+pulses*3.1
    end)
    add(id,thread,k%4==0 and {1.6,2.94,5.8} or {.91,.57,.94})
  end
  for k=1,high and 8 or 3 do
    local a=k*tau/(high and 8 or 3)
    local lean=.24*sin(4*a)
    local wavy=mesh(high and 10 or 4,high and 100 or 29,function(u,w)
      local b=6.4*w-1.23*t+a
      local r=.23+.158*w+.084*sin(b)
      local x=r*cos(a)+.163*w*sin(9*w-2*t+a)
      local z=r*sin(a)+.104*w*cos(6*w-1.5*t+a)
      local width=((u-.5)*.38+.046*sin(77*w+2*u+t))*(1-.88*w)*(.83+.17*sin(56*w+2.5*t))
      local phase=a+.77*sin(b)+8.2*w+.48*sin(41*w+.7*t)
      local l=cos(22*w+a+t)
      local y=.11-(1.83+lean)*w+.053*sin(w*tau*12-2*u+t)*(u-.5)*2
      local q=.69+.51*sq(l)+.47*sq(2*u-1)
      return x+width*cos(phase)-.16*w*w,y,z+width*sin(phase),
        q,q,q,.94,u,w,.16+sq(2*u-1)*.6
    end)
    add(wavy,gut,k%2==1 and {1,.54,.59} or {1.1,.93,1.13})
  end
  if high then
    for k=1,16 do
      local angle=k*tau/16
      local id=tube(4,30,function(w)
        local a=angle+.018*sin(w*7+t*.83+k)
        local x,y,z=cap(a,w,t)
        local r=.0059*(.52+sin(w*pi))
        return x*1.003,y+.001,z*1.003,r,1,.94,1,.38+.92*cos(w*6-t*3.45)^8
      end)
      add(id,filigree,{1.28,1.52,2.96})
      for s=-1,1,2 do
        local id=tube(4,21,function(w)
          local a=angle+s*.095*sin(w*pi*.58)
          local x,y,z=cap(a,.53+.46*w,t)
          return x*1.006,y+.002,z*1.006,.0043*(1-.58*w)
        end)
        add(id,thread,{1.09,1.62,2.2})
      end
    end
  end
  return model
end
local function cast(m,model,colour,alpha)
  for _,p in ipairs(model) do
    local c=p[3]
    draw(p[1],p[2],m,c[1]*colour[1],c[2]*colour[2],c[3]*colour[3],alpha*p[4])
  end
end
function scene.camera(t,u)
  return {eye={-.81+1.13*u,.14*sin(t*.57),-5.33+.44*sin(pi*u)},at={.035,.18,0},roll=.042*sin(t*.81),
    fov=61,top={.08,.58,1.31},haze={.002,.024,.062},sky=.1,density=.096,
    sun={-.61,.86,.34},key={1.02,.72,.58},fill={.29,.41,.73},absorb={1.21,1.05,.86},
    shafts=.29,breaks=.94,shaftTint={.025,.61,1.15},caustic=.21,causticSize=9.7,
    contrast=1.16,exposure=1.15,grain=1.3,focus=4.78-.52*sin(pi*u),lens=.0036,
    shadows=0,bloom=.46,vignette=.51}
end
function scene.frame(t,u)
  local high=jelly(t+.36,true)
  local wave=cycle(t+.25)
  
  local m=pose(-.58+1.27*u-.062*sin(t*2.64),.23+.28*u-.084*sin(2.64*t),-.13+.19*cos(.83*t),
    1.16*u,.19*sin(.62*t)-.12,-.57+.19*cos(1.13*t),1.012)
  local hue1=hue(amber,ivory,.055+.14*wave)
  cast(m,high,tint(hue1,.92+.72*wave),1)
  lamp(m,0,.41,0,2.23,tint(rose,.77+1.3*wave))
  point(m,0,.17,0,1.27,amber,.25+.28*wave,3,6)
  for k=1,120 do
    local a=tau*k/120
    for j=1,3 do
      local u=.75+.067*j+.042*sin(18*a+j*.81)
      local x,y,z=cap(a,u,t+.36)
      local c=1.39+.85*cos(6*a-3.87*t+j*1.31)
      point(m,x*1.02,y,z*1.02,.011+.0022*j,ivory,c,3,1.7)
    end
  end
  for j=1,112 do
    local x,y,z=cap(j*tau/112,.976,t+.36)
    point(m,x*1.07,y,z*1.07,.02+.008*cos(j),ivory,1.42,3,2)
  end
  local models={}
  for i=1,4 do models[i]=jelly(t*.86+i*.61,false) end
  local random=rng(907)
  for i=1,41 do
    local x,y,z=random(-8.2,8.2),random(-5.6,3.9),random(2.5,14.3)
    local s=random(.18,.81)
    local a=random(tau)
    if i==1 then x,y,z,s=-2.1,-.57,1.3,.48 end
    if i==2 then x,y,z,s=2.23,-1.39,1.84,.74 end
    if i==3 then x,y,z,s=1.57,.76,3.14,.56 end
    local speed=.16+.28*s
    local beat=t*.86+(i%4+1)*.61
    local lift=t*speed-.102*s*sin(beat*2.64)
    local px=x+.19*sin(a+t*.51)+.18*sin(a)*t
    local pm=pose(px,y+lift,z,a+.15*t,.28*cos(a+t*.39),-.16+.31*sin(a+t*.49)+.24*cos(a*3),s)
    local fire=smooth(1.46,2.2,t-.27*z-.09*abs(x))
    local flare=(.55+.97*fire)*(1+.56*cycle(beat))
    local col=hue(i%2==0 and aqua or ice,i%3==0 and ruby or ivory,.23*fire)
    cast(pm,models[i%4+1],tint(col,flare),.85)
    point(pm,0,.1,0,s*1.46,col,flare*.41,3,8)
  end
  particles(981,t,3200,0,0,2,15,9,14,{.46,.79,1.1},.009,.58)
  particles(478,t,812,0,.21,0,7,4,8,{1.41,.39,.088},.006,.65)
end
return scene
