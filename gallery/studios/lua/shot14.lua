-- 14 / The Last Watch. A searchlight passes across the deck of a lost ship.
local scene={}
local R=require('reef')
local F=require('forge')
local S=require('shoal')
local oak,iron,paint,glass,rubber,barnacle,canvas,cabinWall,shadow,visor
local hull,frame,porthole,ringWheel,grip,prop,corrosion,drum
local sand=rgb(0x9f6a3d)
local cedar=rgb(0xa46737)
local goldRust={.79,.381,.112}
local slate={.074,.113,.128}
local glassBlue={.012,.106,.146}
local brass={1.14,.57,.146}
local amber={3.47,.89,.13}
local lime={.21,1.71,.79}
local beamColour={.41,1.29,1.74}
local charcoal={.011,.022,.027}
local chalk={.74,.83,.76}
local yellow={1.42,.57,.013}
local coral={.68,.103,.047}
local pi2=pi*.5

function scene.prepare()
  F.init()
  S.build()
  R.build()
  local grain=texture(431,288,function(u,v)
    local s=noise(sin(u*tau)*17,cos(u*tau)*17,4*v,4)
    local k=noise(u*71,v*7,27,4)
    local l=.34+.71*s+.36*k
    local m=.15*sin(167*u+4*k)^2+.21*gauss((k-.47)*17)
    return l-m,l-.31*m,l+.07
  end)
  local flakes=texture(413,363,function(u,v)
    local k=noise(sin(u*tau)*4,cos(u*tau)*4,v*9,5)
    local q=noise(u*281,v*211,19,3)
    local p=smooth(.587,.729,k+.32*(q-.51))
    return 1-.81*p,1-.89*p,1+.71*p
  end)
  cabinWall=mesh(37,11,function(u,v)
    local a=tau*u
    local r=.208*v
    local x,z=r*cos(a),r*sin(a)
    local light=smooth(1,.73,v)*(.53+.43*sin(a)*v)
    local strip=.6*gauss((z-.13)*172)+.52*gauss((x+.14)*162)
    return x,.066,z,.24+2.31*light+strip,.031+.71*light+.81*strip,.018+.19*light+.41*strip
  end,true)
  shadow=material{unlit=1}
  visor=material{spec=.61,mirror=.31,opacity=.138,shine=.62,rim=.21,shadow=0}
  oak=material{texture=grain,spec=.097,rough=.79,bump=.62,frequency=3.16,rim=.071,shine=.21}
  paint=material{texture=flakes,mirror=.14,spec=.39,rough=.31,bump=.23,shine=.61,rim=.16}
  glass=material{mirror=.61,spec=.81,shine=.87,rim=.27,emit=.13}
  iron=material{spec=.26,mirror=.15,rim=.081,bump=.31,rough=.53,frequency=1.24,shine=.47}
  rubber=material{spec=.13,rim=.076,rough=.38,bump=.31}
  barnacle=material{spec=.19,rim=.17,rough=.57,back=.34,bump=.59,frequency=1.33}
  canvas=material{spec=.09,rim=.046,back=.54,rough=.44,bump=.31}
  hull=F.turn(82,{{-1.08,.031},{-1.041,.143},{-.91,.261},{-.81,.371},
    {-.62,.471},{-.53,.509},{-.21,.563},{.11,.573},{.31,.548},{.48,.513},
    {.51,.474},{.51,.026}})
  frame=F.turn(72,{{-.081,.867},{-.083,.963},{-.051,1},{.041,1},
    {.077,.979},{.081,.843},{.063,.807},{-.063,.806},{-.081,.867}})
  porthole=ring(46,8,.239,.0181)
  ringWheel=F.turn(96,{{-.087,.891},{-.086,.974},{-.071,1},{.071,1},{.087,.974},
    {.087,.877},{.066,.856},{-.071,.856},{-.087,.891}})
  grip=F.turn(27,{{0,.063},{.171,.084},{.206,.086},{.227,.067},{.29,.043},{.48,.041},
    {.651,.064},{.702,.074},{.73,.056},{.951,.039},{1,.067},{1.036,.064},{1.059,.043},
    {1.21,.059},{1.27,.041},{1.29,.009}})
  prop=mesh(18,12,function(u,v)
    local a=tau*u
    local w=.081*sin(pi*v)^.53+.021*(1-v)
    return .098*v*v+w*cos(a),v*.297,.019*sin(a)+.049*cos(a)*sin(pi*v)
  end,true)
  corrosion=F.turn(11,{{0,.71},{.43,1},{.83,.88},{1,.77},{1,.61},{.37,.2}})
  drum=F.turn(42,{{-.47,.014},{-.452,.731},{-.39,1},{-.28,1.049},{.27,1.049},{.39,1},{.463,.71},{.47,.014}})
end
local function box(m,x,y,z,w,h,d,c,mat,a,b,g)
  put(child(m,x,y,z,a,b,g,.5*w,h,.5*d),F.tile,mat or iron,c)
end
local function wheel(m,t)
  local o=child(m,0,1.316,-.09,0,pi2,0)
  local rand=rng(752)
  box(m,0,.613,.127,.284,1.37,.371,cedar,oak)
  put(child(m,0,.087,.137,0,0,0,.316,.271,.336),F.cylinder,iron,slate)
  put(child(m,0,1.278,.128,0,pi2,0,.237,.58,.237),F.cylinder,oak,cedar)
  put(o,ringWheel,oak,cedar)
  put(child(o,0,.084,0,0,0,0,.918),F.torus,gold,brass)
  put(child(o,0,-.082,0,0,0,0,.974),F.torus,iron,goldRust)
  put(child(o,0,.052,0,0,0,0,.198,.216,.198),F.disc,iron,goldRust)
  put(child(o,0,.141,0,0,0,0,.161,.071,.161),F.cylinder,gold,brass)
  put(child(o,0,.192,0,0,0,0,.077,.044,.077),F.bolt,iron,slate)
  F.rivet(o,F.bolt,12,gold,brass,.141,.181,.018)
  F.rivet(o,F.bolt,24,iron,goldRust,.961,.092,.022)
  for j=1,8 do
    local a=tau*j/8+.17
    local spoke=child(o,0,0,0,a,0,-pi2)
    put(spoke,grip,oak,tint(cedar,rand(.71,1.13)))
    for _,d in ipairs{.237,.704,1.031} do
      put(child(spoke,0,d,0,0,0,0,.081,.035,.081),F.compact,iron,goldRust)
    end
  end
  for j=1,183 do
    local a=rand(2.71,5.93)
    local k=rand(.89,1.03)
    local r=rand(.008,.041)
    put(child(o,k*sin(a),.091,k*cos(a),a,rand(-.31,.37),rand(-.37,.31),r,r*.97,r),corrosion,barnacle,tint(chalk,rand(.21,.71)))
  end
  for j=1,14 do
    local x,z=rand(-1.04,1.08),rand(-.67,.39)
    local k=rand(.127,.328)
    put(child(m,x,.019,z,rand(6),.21,.14,k,.81*k,k),R.rocks[j%4+1],R.stone,{.29,.24,.123})
    if j%3==1 then
      R.multi(R.corals[2],child(m,x,.13,z,rand(6),.12,.19,k),R.soft,coral)
    else
      for i=1,4 do
        local h=rand(.14,.61)
        put(child(m,x+.046*i,.061,z,.91*i,.14,.31,h,h,h),R.sponge,barnacle,tint(chalk,rand(.21,.58)))
      end
    end
  end
  R.multi(R.fans[2],child(m,1,.13,-.72,.26,.18,-.39+.046*sin(t),.87),R.soft,coral)
end

local function wreck(m,t)
  local rand=rng(93)
  wheel(m,t)
  for j=0,22 do
    local x=-1.31+j*.247
    local q=rand(-.52,.731)
    local z=2.56+q
    box(m,x,-.037,z,.242,.131,7.29+q*1.06,tint(cedar,rand(.37,.89)),oak,0,rand(-.024,.024),.013)
    local r=rand(.24,.62)
    box(m,x,-.34,-1.06+q*.534,.226,r,.144,tint(sand,.64),oak,.033,rand(-.37,.23),-.04)
    if j%2==0 then
      local h=rand(.63,1.47)
      box(m,x,-1.29,-.91+q*.54,.164,2.74,.15,sand,oak,0,.11,-.079)
    end
  end
  for j=1,3 do
    local twist=tube(8,96,function(v)
      local r=.291+.093*sin(3*v*tau)
      return -.716+r*cos(4.61*v*tau),.051+.051*j+.039*v,-.516+r*.63*sin(4.61*v*tau),.029
    end)
    put(m,twist,oak,{.389,.311,.174})
  end
  for j=1,6 do
    local x=-1.41+.73*j
    box(m,x,-1.709,-.814,.091,1.91,.13,tint(cedar,.64),oak)
  end
  for i=1,9 do
    box(m,.81+.121*sin(i),-.86-.251*i,-.69+.013*i,4.27+.21*cos(i),.247,.217,tint(cedar,rand(.36,.87)),oak)
  end
  box(m,1.41,-.639,-.75,5.37,.129,.193,goldRust,iron)
  for k=1,7 do
    local z=-.74+(k-1)*.97
    local x=-1.18-.183*k
    local r=rand(.061,.081)
    line(m,oak,cedar,x,-.156,z,x-.16,.594,z,r)
    line(m,iron,goldRust,x-.16,.574,z,x-.336,.574,z+.981,.044)
    local cable=tube(6,13,function(v)
      return x-.13-.186*v,.46-.116*sin(pi*v),z+.97*v,.016
    end)
    put(m,cable,rubber,sand)
  end
  local mast=child(m,.68,.091,2.16,0,.11,-.143)
  put(child(mast,0,3.17,0,0,0,0,.21,7.91,.21),F.cylinder,oak,sand)
  for i=1,19 do put(child(mast,0,i*.316,0,0,0,0,.221,.043,.221),F.compact,iron,slate) end
  line(mast,oak,cedar,-3.97,3.741,.013,4.18,3.741,.011,.132)
  for side=-1,1,2 do
    local rope=tube(8,37,function(v)
      return .16*side+3.96*v*side,5.4-5.38*v-.4*sin(v*pi),.06+2.07*v,.033
    end)
    put(mast,rope,rubber,sand)
    for j=1,5 do
      local p=tube(6,26,function(v)
        return side*(.21+v*(1.42+.276*j)),5.54-5.39*v-.153*sin(pi*v),-.321*v-.16*j*v,.0181
      end)
      put(mast,p,oak,cedar)
    end
    for j=1,17 do
      local v=j/18
      local y=5.54-5.39*v-.153*sin(pi*v)
      line(mast,oak,cedar,side*(.21+v*1.67),y,-.481*v,side*(.21+2.81*v),y,-1.121*v,.012,nil,tinyRod)
    end
  end
  for k=1,9 do
    local a=rand(-3.71,3.34)
    local w=rand(.15,.71)
    local d=rand(1.14,2.57)
    local rag=mesh(18,17,function(u,v)
      local q=1-.62*v^2
      return a+w*q*u+.33*v^2*sin(1.7*t+a+3*v),
        3.71-d*v*(1-.17*sin(7*u+a)-.031*sin(17*u)),
        .026-.31*sin(pi*v)-.51*v*v-.096*sin(u*13+v*2+t),q,q,q
    end)
    put(mast,rag,canvas,{.26,.22,.16})
  end
end

local function thruster(m,t)
  put(child(m,-1.06,0,0,0,0,-pi2,.119,.34,.119),F.compact,iron,slate)
  local base=child(m,-1.237,0,0,0,0,pi2)
  put(child(base,0,0,0,0,0,0,.37,.98,.37),frame,iron,slate)
  put(child(base,0,0,0,0,0,0,.328,.24,.328),frame,gold,brass)
  for j=1,3 do
    local a=tau*j/3+t*8.03
    local p=child(base,0,0,0,a,0,-pi2)
    put(p,prop,gold,brass)
  end
  put(child(base,0,.023,0,0,0,0,.091,.124,.091),F.cylinder,iron,slate)
  for i=1,4 do
    local a=tau*i/4+.41
    line(m,iron,slate,-1.201,.327*sin(a),.327*cos(a),-.86,.224*sin(a),.224*cos(a),.026)
  end
end

local function pilot(port,t)
  put(port,cabinWall,shadow)
  local d={.041,.016,.014}
  local p=child(port,-.041,.103,.033+.006*sin(1.81*t),.21*cos(1.61*t))
  bead(p,shadow,d,0,.001,0,.061,.019,.078,0,0,0,orb)
  bead(p,shadow,d,.027,.001,-.033,.044,.013,.041,0,0,0,pearl)
  bead(p,shadow,d,.062,.002,-.006,.012,.012,.008,0,0,0,pearl)
  bead(p,shadow,d,-.012,.001,-.091,.033,.011,.049,0,0,0,pearl)
  bead(port,shadow,d,-.058,.099,-.124,.101,.018,.054,0,0,0,orb)
  bead(port,shadow,d,-.034,.101,-.154,.071,.018,.047,0,0,0,orb)
  bead(p,shadow,{.129,.084,.051},-.019,.024,-.004,.027,.011,.033,0,0,0,pearl)
  bead(p,gleam,lime,-.022,.036,-.001,.006,.004,.005,0,0,0,pearl)
  local cable=tube(4,17,function(v)
    return -.019+.073*v,.034,-.022-.014*sin(v*pi),.004
  end)
  put(p,cable,shadow,d)
  local tilt=.17+.21*sin(1.31*t)
  local hand=child(port,-.028,.113,-.081,tilt,0,0)
  line(hand,shadow,d,0,0,0,.067,0,-.037,.019)
  line(hand,shadow,d,.067,0,-.037,.121,0,.021,.015)
  bead(hand,shadow,d,.121,0,.021,.021,.01,.014,0,0,0,pearl)
  box(port,.101,.076,-.073,.103,.016,.044,d,shadow,-.67)
  line(port,shadow,d,.079,.086,-.169,.097,.086,-.066,.021)
  for j=1,4 do
    local v=.018*j
    box(port,.066+v,.084,-.121+.018*j,.019,.014,.021,d,shadow)
    bead(port,gleam,amber,.071+v,.092,-.107+.018*j,.006,.006,.006,0,0,0,grainOrb)
  end
  bead(port,visor,glassBlue,0,.097,0,.216,.059,.216,0,0,0,orb)
end

local function cabin(m,t)
  put(child(m,0,0,0,0,0,-pi2),hull,paint,yellow)
  for j,x in ipairs{-.771,-.446,.411} do
    local r=({.401,.538,.539})[j]
    put(child(m,x,0,0,0,0,-pi2,r,.451,r),frame,iron,j==2 and slate or goldRust)
  end
  local front=child(m,.493,0,0,0,0,-pi2)
  put(child(front,0,.058,0,0,0,0,.498,.72,.498),frame,iron,slate)
  F.rivet(front,F.bolt,18,gold,brass,.451,.131,.029)
  bead(m,glass,glassBlue,.539,0,0,.434,.414,.414,0,0,0,ball)
  for side=-1,1,2 do
    local port=child(m,-.027,.114,side*.529,0,-side*pi2,0)
    put(child(port,0,.013,0,0,0,0,.284,.74,.284),frame,iron,slate)
    put(child(port,0,.089,0),porthole,gold,brass)
    F.rivet(port,F.bolt,12,gold,brass,.268,.081,.016)
    pilot(port,t)
    for i=1,3 do
      local x=-.613+.051*i
      box(m,x,.083,side*.52,.021,.221,.036,slate,rubber,0,0,-.19)
    end
    local pipe=tube(8,32,function(v)
      return -.89+1.73*v,-.293+.187*sin(v*pi)-.16*v,.39*side*(1+.29*sin(v*pi)),.029
    end)
    put(m,pipe,iron,slate)
    local tank=child(m,-.047,-.383,.432*side,0,0,-pi2)
    put(child(tank,0,0,0,0,0,0,.132,1.61,.132),drum,paint,yellow)
    for _,y in ipairs{-.471,.47} do
      put(child(tank,0,y,0,0,0,0,.151,.66,.151),frame,iron,slate)
      line(tank,iron,slate,.12,y,0,.296,y,0,.036)
    end
    local skid=tube(9,33,function(v)
      return -.979+1.86*v,-.693+.16*(1-v)^16+.187*v^11,.424*side,.043
    end)
    put(m,skid,iron,slate)
    local p=child(m,.561,.263,side*.471)
    bead(p,iron,slate,0,0,0,.124,.113,.102)
    point(p,.073,0,side*.056,.26,amber,.46,3,12)
    bead(p,gleam,amber,.077,0,side*.043,.053,.049,.054)
  end
  put(child(m,-.147,.529,0,0,0,0,.313,.176,.313),F.cylinder,iron,slate)
  put(child(m,-.147,.661,0,0,0,0,.291,.121,.291),F.disc,paint,yellow)
  F.rivet(child(m,-.147,.704,0),F.bolt,16,iron,slate,.26,.017,.021)
  local beacon=child(m,-.221,.776,0)
  put(child(beacon,0,.017,0,0,0,0,.07,.141,.07),F.cylinder,gleam,amber)
  point(beacon,0,.051,0,.461,amber,.17+.31*cos(t*3.21)^8,3,11)
  put(child(beacon,0,.086,0,0,0,0,.084,.029,.084),F.compact,iron,slate)
  line(m,iron,slate,-.47,.52,.029,-.47,.911,.029,.017)
  line(m,iron,slate,-.46,.911,.029,-.54,1.16,.029,.009)
  bead(m,gleam,lime,-.54,1.16,.029,.018,.024,.019,0,0,0,pearl)
  for j=0,8 do
    local x=-.341+.079*j
    bead(m,iron,slate,x,.409,-.362,.016,.016,.016,0,0,0,grainOrb)
  end
  for j=1,5 do
    local a=tau*j/5
    local rail=tube(6,16,function(v)
      local u=v*1.57
      return .528+.446*sin(u),.426*cos(a)*cos(u),.426*sin(a)*cos(u),.014
    end)
    put(m,rail,iron,slate)
  end
  bead(m,iron,slate,.97,0,0,.036,.061,.061)
  thruster(m,t)
end

local function beam(m,tx,ty,tz,t)
  local x,y,z=transform(m,.839,-.226,-.284)
  local rx,ry,rz=unit(tx-x,ty-y,tz-z)
  local xx,xy,xz=unit(cross(rx,ry,rz,0,1,.013))
  local zx,zy,zz=cross(xx,xy,xz,rx,ry,rz)
  local g=affine(x,y,z,xx,xy,xz,rx,ry,rz,zx,zy,zz)
  local d=sqrt(sq(tx-x)+sq(ty-y)+sq(tz-z))
  line(m,iron,slate,.54,-.249,-.319,.83,-.226,-.284,.063)
  put(child(g,0,.071,0,0,0,0,.15,.271,.15),F.cylinder,iron,slate)
  put(child(g,0,.17,0,0,0,0,.161,.73,.161),frame,paint,yellow)
  put(child(g,0,.233,0,0,0,0,.138,.051,.138),F.disc,gleam,tint(beamColour,4.71))
  point(g,0,.286,0,.61,beamColour,.99,3,18)
  point(g,0,.283,0,.276,beamColour,1.19,3,6)
  local rMax=.83+.39*sin(t*.91)^2
  for j=1,42 do
    local v=j/42
    local r=.179+rMax*v
    local f=.18/(1+v*4.59)
    point(g,0,.24+(d-.26)*v,0,r,beamColour,f,3,4)
  end
  local rand=rng(374)
  for i=1,481 do
    local w=(rand()+t*.16)%1
    local a=rand(tau)+w*3
    local r=(.086+rMax*w)*sqrt(rand())
    point(g,r*cos(a),.21+w*(d-.21),r*sin(a),rand(.002,.011),beamColour,.68*sin(pi*w)^.51,0,2)
  end
  lamp(g,0,d-1.14,0,4.67,{3.01,3.66,3.76})
  lamp(g,0,.57,0,2.01,{.19,.83,1.24})
end

local function flush(t,m)
  local rand=rng(347)
  S.begin(6,.13)
  for i=1,99 do
    local x,y,z=rand(-1.12,1.14),rand(-.74,.92),rand(-.79,-.41)
    local d=rand(.49,1.1)
    local f=smooth(2.09+rand(.73),4.67+rand(.74),t)
    local a=rand(tau)
    local side=x>0 and 1 or -1
    local X,Y,Z=transform(m,x+.147*cos(t*1.77+a)+side*d*f*3.14,
      1.241+y+.083*sin(2.47*t+a)+f*d*2.81,z+f*rand(-.71,.47))
    S.swim(X,Y,Z,side*pi2,.21*cos(a+t)+.71*f,.36*sin(t*2+a),d*.221,a+t*11,S.silver,S.gold,true)
  end
end
function scene.camera(t,u)
  return {eye={-1.87+2.94*u,.131+.72*sin(t*.67),-7.51+.957*sin(pi*u)},
    at={-.334+.89*u,-.11+.31*u,1.07},roll=-.065+.093*sin(t*.57),fov=61-.83*sin(t*.51),
    top={.089,.42,.58},haze={.003,.043,.077},sun={-.49,.87,.51},fill={.137,.181,.181},
    key={.231,.59,.711},shafts=.87,breaks=.63,shaftTint={.071,.47,.587},sky=.37,
    density=.119,absorb={1.47,1.04,.91},caustic=.19,causticSize=6.43,contrast=1.24,bloom=.43,exposure=1.43,
    focus=7.51-.83*sin(pi*u),lens=.008,grain=.86,scatter=.16,vignette=.64,
    shadows=960,shadowAt={0,.26,.37},shadowWidth=10.73}
end
function scene.frame(t,u)
  local g=pose(2.11,-1.43,1.497,.44,.071,-.156)
  wreck(g,t)
  local m=pose(-2.31+1.14*smooth(.03,.91,u),.591-.37*sin(t*.97)-.38*u,-.19+.067*cos(t),
    .34-.51*u,.089*sin(t),-.126+.109*sin(t*1.19+.73),1.01)
  cabin(m,t)
  local scan=smooth(.23,3.576,t)
  local X,Y,Z=transform(g,-1.14+1.54*scan+.281*sin(t*1.24),
    -.076+1.41*scan+.267*cos(t*2.43),-.23)
  beam(m,X,Y,Z,t)
  lamp(m,-.49,1.04,-1.47,4.14,{2.31,1.13,.47})
  lamp(m,.19,-.41,-.91,2.34,{.37,.53,.79})
  flush(t,g)
  R.pinnacles(941,41,0,-9,11.81,13,9.87,5.81,slate)
  bubbles(318,t,107,child(m,-.61,.47,.13),beamColour,.23,3.61,.31,.027)
  particles(165,t,3187,.34,.08,1.14,17,9,13,{.33,.71,.83},.012,.54)
  particles(189,t,279,0,.31,-.461,12,8,10,{.81,.53,.31},.024,.48)
end
return scene
