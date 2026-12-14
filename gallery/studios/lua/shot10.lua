-- 10 / False Star. A cold lantern moves in the dark, then a mouth opens beneath it.
local scene={}
local abyss,lip,throat,ivory,eye,iris,web,prey
local slate={.086,.064,.129}
local black={.0021,.002,.0054}
local flesh={.221,.037,.048}
local pearlBlue={.61,.83,.94}
local phosphor={.164,2.51,2.93}
local amber={1.42,.43,.048}
function scene.prepare()
  local scales=texture(383,332,function(u,v)
    local n=noise(sin(u*tau)*11,cos(u*tau)*11,v*23,4)
    local m=noise(u*83,v*43,812,3)
    local q=.21+.57*n+.38*m+.72*smooth(.56,.73,n)
    local p=gauss((m-.51)*63)
    return q+.27*p,q+.08*p,q+.31*p
  end)
  abyss=material{texture=scales,spec=.21,shine=.64,bump=.46,rough=.77,frequency=4.82,rim=.21}
  lip=material{spec=.21,shine=.61,bump=.24,rough=.41,rim=.16,emit=.041}
  ivory=material{spec=.31,rim=.35,back=.42,emit=.11,shine=.66}
  throat=material{unlit=1}
  eye=material{spec=.83,shine=.83,mirror=.24,rim=.13}
  web=material{spec=.14,rim=.18,opacity=.76,back=.71,shadow=0}
  prey=material{emit=.371,spec=.57,shine=.58,mirror=.23,rim=.38}
  iris=mesh(69,13,function(u,v)
    local a=u*tau
    local r=.055+.061*v
    local b=(.47+.32*sin(46*a+3*v)+.22*sin(93*a+5*v))*(.51+.47*sin(pi*v))
    return r*cos(a),r*sin(a),.041-.039*v,
           1.42*b,.69*b,.14*b,1,u,v,.61+.34*b
  end,true)
end

local function gape(t)
  return .26+.057*sin(t*3.4)+.71*smooth(2.61,3.67,t)-.977*smooth(3.832,4.026,t)+.188*smooth(4.16,5.36,t)
end
local function jaw(a,h)
  local s=sin(a)
  local x=-.97+.54*cos(a)^2-.14*max(0,-s)+.09*s
  local y=s*(s>0 and .172+.357*h or .103+.709*h)-.071
  local z=.656*cos(a)
  return x,y,z
end

local function mouth(m,h,t)
  local cavity=mesh(86,25,function(u,v)
    local x,y,z=jaw(tau*u,h)
    local radius=(1-.92*v)*(1+.039*cos(14*pi*v+3*u))
    local q=(.009+.161*(1-v)^5)*(1+.21*cos(23*u*tau+3*v))
    return lerp(x,.128,v),y*radius-.119*v,z*radius,q*.21,q*.021,q*.092,1,u,v,.08
  end,true)
  put(m,cavity,throat)
  local gum=tube(11,97,function(u)
    local x,y,z=jaw(tau*u,h)
    return x,y,z,.043+.021*sq(sin(u*tau))+.009*cos(13*u*tau)
  end)
  put(m,gum,lip,{.27,.059,.113})
  local random=rng(2546)
  for row=1,2 do
    local n=row==1 and 41 or 33
    for j=1,n do
      local a=tau*(j-.31+random(-.21,.21))/n
      local x,y,z=jaw(a,h)
      local sign=sin(a)>0 and 1 or -1
      local size=(.079+.192*abs(sin(a))^.84)*random(.59,1.23)*(row==1 and 1 or .72)
      local width=random(.013,.024)
      local tooth=tube(7,9,function(w)
        local q=x+.068*(row-1)-.039*sin(w*pi)+.136*w*w
        local v=y-sign*w*size*(1+.04*sin(t*2+a))
        return q,v,z*(1-.18*w),width*(1-.986*w)^1.09,.631+.43*w,.781+.24*w,.91+.1*w
      end)
      put(m,tooth,ivory)
    end
  end

end

local function beast(m,t,h)
  local function body(a,v)
    local x,y,z=jaw(a,h)
    local dx=cos(a)
    local dy=sin(a)
    local b=noise(5*dx,6*dy,v*19,3)
    local width=(.73+.24*sin(5*v))*(1-.91*smooth(.29,.91,v))
    local height=(.69+.37*sin(4.91*v))*(1-.73*smooth(.26,.91,v))
    local u=smooth(0,.274,v)
    local k=1+.092*(b-.5)+.029*sin(12*a+3*v)
    local bend=.21*v^2*sin(3.91*t-4.18*v)
    return lerp(x,1.81,v),lerp(y,dy*height*k+.13*(1-v),u),lerp(z,dx*width*k,u)+bend
  end
  local bodyMesh=mesh(88,61,function(u,v)
    local x,y,z=body(tau*u,v)
    local ridge=.041*sq(sin(8*u*tau+2*v))
    local freckles=smooth(.69,.81,noise(x*9,y*11,z*13,3))
    local q=.68+.41*sin(u*tau)+.34*noise(x*4,y*4,z*4,3)
    return x,y,z,.091*q+ridge,.057*q+freckles*.22,.113*q+freckles*.31,1,u,v,.016+.25*freckles
  end,true)
  put(m,bodyMesh,abyss)
  mouth(m,h,t)
  for side=-1,1,2 do
    local e=child(m,-.247,.548,side*.602,side==1 and -.61 or pi+.61,.29,.114)
    bead(e,abyss,slate,0,0,-.094,.239,.239,.208)
    bead(e,eye,black,0,0,.069,.163,.149,.081)
    put(child(e,0,0,.129),iris,ivory)
    bead(e,eye,black,.003,-.009,.164,.083,.083,.032)
    bead(e,gleam,phosphor,.019,.031,.196,.013,.012,.006,0,0,0,pearl)
    local brow=tube(9,27,function(w)
      local a=pi*w
      return .198*cos(a),.068+.134*sin(a)+.049*cos(a),.127+.02*sin(a),.056+.026*sin(a)
    end)
    put(e,brow,abyss,{.113,.089,.149})
    local pectoral=mesh(24,15,function(u,v)
      local c=sin(pi*u)^.57
      local phi=(-.73+1.32*u)+.23*sin(3.4*t-3*v)
      local reach=(.17+.59*c)*v
      local q=.42+.58*cos(tau*7*u)^2
      return .29+reach*cos(phi),-.168+reach*sin(phi),side*(.807+.37*v+.12*v*sin(t*2.27-5*u)),q*.14,q*.079,q*.26
    end)
    put(m,pectoral,web)
    for j=1,14 do
      local a=side==1 and .016 or pi-.031
      local x,y,z=body(a,.36+.041*j)
      local c=.31+.64*sin(3.1*t-j*.46)^6
      bead(m,gleam,tint(phosphor,c),x,y,z,.016,.019,.017,0,0,0,grainOrb)
      point(m,x,y,z+.023*side,.068,phosphor,.17*c,3,7)
    end
  end
  local tail=mesh(23,15,function(u,v)
    local a=(2*u-1)*.737
    local k=.58+.42*sin(u*17*pi)^2
    return 1.76+v*(.66-.19*a*a),.82*v*sin(a)+.09*a,.21*(1+v*.59)*sin(3.91*t-4.18-2*v),.11*k,.071*k,.137*k
  end)
  put(m,tail,web)
  for j=1,21 do
    local v=.28+j*.029
    local x,y,z=body(pi*.5,v)
    local fin=tube(5,9,function(w)
      return x+.23*w,y+.27*w*(.61+.29*cos(j)),z+.061*w*sin(3.41*t+j),.043*(1-w)^.96
    end)
    put(m,fin,abyss,slate)
  end
end

local function lure(m,t)
  local bend=sin(1.62*t)
  local function path(w)
    local x=-.02-1.71*smooth(0,.99,w)+.154*w*bend
    local y=.912+.766*sin(w*pi)-.57*w+.16*w*sin(2.63*t)
    local z=-.21-.19*w*cos(2.04*t)-.18*w
    return x,y,z
  end
  local hook=tube(9,46,function(w)
    local x,y,z=path(w)
    local q=smooth(.47,.96,w)
    return x,y,z,.044-.027*w,.076+.07*q,.063+.47*q,.131+.61*q,q*.391
  end)
  put(m,hook,lip)
  local x,y,z=path(1)
  local p=.64+.28*cos(5.2*t)+.214*gauss((t-3.42)*3.8)
  local c=tint(phosphor,p)
  bead(m,gleam,tint(c,2.63),x,y,z,.094,.121,.092,0,0,.17,ball)
  point(m,x,y,z-.041,.763,c,.39,3,17)
  point(m,x,y,z-.097,.29,c,.49,3,6)
  lamp(m,x,y,z,4.63,tint(c,1.06))
  for i=1,7 do
    local a=tau*i/7
    local hair=tube(4,12,function(u)
      return x+.071*cos(a)+.067*u*sin(2*t+a),y-.067-.119*u,z+.081*sin(a),.008*(1-.92*u)
    end)
    put(m,hair,gleam,c)
  end
  return x,y,z
end

local function lantern(m,t)
  local body=mesh(22,27,function(u,v)
    local a=tau*u
    local r=(.11*(1-v)+.82*sin(pi*v)^.69)*(.72+.6*v)
    local q=.54+.21*cos(a*2)+.34*sin(v*16)^2
    local shine=smooth(.113,-.31,sin(a))
    return -.191+.398*v,.091*r*sin(a),.044*r*cos(a)+.069*(1-v)^2*sin(17*t-4*v),q*1.14,.27*q+.47*shine,.061+.17*shine
  end,true)
  put(m,body,prey)
  local tail=mesh(6,9,function(u,v)
    local k=(v-.5)*2
    local q=.71+.29*cos(v*17)^2
    return -.181-(.071+.074*abs(k))*u,.067*k*(.17+u),.069*sin(17*t)+u*.053*sin(17*t+1.24*u),q,q,q
  end)
  put(m,tail,prey,amber)
  local fin=mesh(12,7,function(u,v)
    return -.014+.124*(u-.5)-.078*v,.056+.074*v*sin(pi*u)^.61,.031*v*sin(17*t-2*v)
  end)
  put(m,fin,web,amber)
  local fan=mesh(10,6,function(u,v)
    local a=(u-.5)*1.37
    return .057-v*.098*cos(a),-.016-.083*v*sin(a),-.033-v*.032*(.71+.54*sin(17*t))
  end)
  put(m,fan,web,amber)
  bead(m,matte,black,.128,.016,-.036,.018,.019,.011)
  bead(m,gleam,pearlBlue,.134,.026,-.047,.006,.006,.004,0,0,0,pearl)
  point(m,-.01,.004,-.046,.192,amber,.37,3,14)
end

function scene.camera(t,u)
  return {eye={-2.21+.89*u,.31+.22*sin(t*.94),-4.84+.52*sin(pi*u)},at={-.39+.085*sin(t),.146,0},
    fov=60.4+.97*sin(t),roll=-.021+.093*gauss((t-3.76)*2),
    haze={.001,.012,.039},top={.028,.164,.34},sky=.21,density=.086,sun={.48,.46,.91},
    key={.131,.259,.52},fill={.092,.064,.117},absorb={1.29,1.17,.91},shafts=.31,breaks=.4,
    shaftTint={.014,.13,.29},caustic=0,contrast=1.17,exposure=1.33,scatter=.23,
    focus=4.71-.62*sin(pi*u),lens=.008,shadows=0,bloom=.52,vignette=.71,grain=.94}
end
function scene.frame(t,u)
  local strike=smooth(3.47,3.84,t)*smooth(5.97,4.01,t)
  local m=pose(.72-.63*smooth(.16,.79,u)-.82*strike,
    -.126+.083*cos(t*1.97)-.117*strike,.23-.41*strike,
    -.063+.144*sin(1.4*t),0,.034*cos(t*1.8)+.054*strike)
  local h=gape(t)
  beast(m,t,h)
  local x,y,z=lure(m,t)
  local ingest=smooth(3.576,3.854,t)
  if ingest<1 then
    local approach=smooth(.13,2.98,t)
    local a=lerp(-3.84,x-.119,approach)+.073*cos(7*t)+.53*strike
    local b=lerp(-.583,y-.446,approach)+.061*cos(4.6*t)
    local c=z+.085*sin(4.71*t)+.27*strike
    lantern(child(m,lerp(a,-.134,ingest),lerp(b,-.159,ingest),lerp(c,0,ingest),.17*sin(t*5),0,.23*sin(t*2.67)),t)
  end
  lamp(m,.84,.59,-1.47,4.7,{.31,.094,.359})
  lamp(m,-1.34,-.356,-.39,2.17,{.43*h,.116*h,.053*h})
  local rand=rng(561)
  for j=1,241 do
    local a=rand(tau)
    local w=smooth(3.88,4.88,t)*rand(.38,1.73)
    local c=tint(phosphor,rand(.24,.71))
    local d=rand(.15,.67)
    if w>0 then point(m,-1.04-w*d,(w+.061)*cos(a),(.21+w)*sin(a),rand(.003,.017),c,smooth(3.88,4.07,t)*gauss((t-4.23)*2.14),0,2) end
  end
  particles(49,t,1860,0,0,.2,9,7,10,{.17,.51,.92},.009,.51)
  particles(842,t,175,0,0,.1,11,7,8,{.71,.16,.53},.021,.31)
end
return scene
