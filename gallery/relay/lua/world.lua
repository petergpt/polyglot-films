-- The arm choreography uses picture-relative seconds throughout this file.
local function locate(t)
  return sample(.75+t)
end
local function mix(i,x,l,r)
  if i>=1 and i<=samples then left[i]=left[i]+x*l; right[i]=right[i]+x*r end
end
local seed=704195
local function noise()
  seed=seed+101
  return rng(seed)
end

-- Very distant water, respirations of the mantle and the near current over stone.
local function tide()
  local a,b,c=noise(),noise(),noise()
  local low1,low2=curve(79),curve(127)
  local kin1,kin2=curve(37),curve(41)
  local rockA,rockB=resonator(176,181),resonator(351,227)
  local gravelA,gravelB=resonator(673,317),resonator(537,461)
  local twinkle=resonator(1167,413)
  for i=1,samples do
    local t=(i-1)/sr-.75
    local motion=.63+.18*sin(t*2.38)+.26*gaussian((t-1.16)/.52)+.14*gaussian((t-3.97)/.29)
    local soft=ramp(-.72,.31,t)*ramp(7.16,5.84,t)
    local w=a()
    local m=low2(low1(w))*motion*.221
    local rush=(rockA(w)*.026+rockB(w)*.011)*(.76+.24*cos(t*3.03))
    local dust=twinkle(w)*.00191
    local x,y=b(),c()
    local d=kin1(x)*.089+gravelA(x)*.004
    local h=kin2(y)*.091+gravelB(y)*.0038
    left[i]=soft*(m+rush+dust+d+.28*h)
    right[i]=soft*(m+rush+dust+h+.28*d)
  end
end

-- Pressure builds ahead of a moving arm. A short turbulent edge trails it.
local function sweep(start,duration,from,to,amp,hz)
  local white=noise()
  local lpf=curve(hz*1.07)
  local muffled=curve(hz*2.1)
  local low=resonator(hz,1.37*hz)
  local high=resonator(hz*2.91,hz*1.57)
  local fine=resonator(hz*5.83,hz*2.614)
  local flux=curve(19)
  local k=locate(start)
  local n=floor(sr*duration)
  for j=0,n do
    local u=j/n
    local x=white()
    local scalar=flux(x)*16.1
    local p=from+(to-from)*ease(u)
    local l,r=pan(p)
    local crest=ramp(0,.54,u)*ramp(1,.54,u)
    local shape=crest*(.831+.27*scalar+.119*sin(13*u))
    local push=lpf(x)+.719*low(x)+.21*high(x)
    local spray=fine(x)*.116*ramp(.39,.71,u)
    mix(k+j,muffled(push+spray)*shape*amp*.497,l,r)
  end
end

-- A gas pocket rings at a different pitch as its radius relaxes.
local function bubble(t,hz,amp,p,life,slide)
  local air=noise()
  local l,r=pan(p)
  local k=locate(t)
  local decay=life*.214
  local phase=0
  local alpha=tau*hz/sr
  local skin=resonator(hz*1.91,hz*.94)
  for j=0,floor(life*sr) do
    local s=j/sr
    local unseal=1-exp(-s/(life*.154))
    phase=phase+alpha*(1+slide*unseal+.011*sin(tau*s*41)*exp(-s/.046))
    local w=skin(air())
    local e=ramp(0,.000871,s)*exp(-s/decay)*ramp(life,life*.73,s)
    local b=sin(phase)+.21*sin(phase*1.826)*exp(-s/.0071)+.24*w
    mix(k+j,b*amp*e,l,r)
  end
end

-- The soft seal contracts first. A small cavity opens, the lip gives, then
-- the water refills the empty space with a lower, noisier knock.
local function cup(t,p,size,amp)
  local rand=noise()
  local k=locate(t-.041*size)
  local l,r=pan(p)
  local low=resonator(157/size,124/size)
  local rasp=resonator(771/size,451/size)
  local bright=resonator(1627/size,639/size)
  local phase,after=0,0
  local kind=rand(0,1)
  local f=rand(137,292)/size
  local elasticity=rand(.009,.024)
  local sustain=rand(.017,.036)
  local crack=rand(.26,.61)
  local trailing=rand(97,197)
  local closure=kind<.37
  local drop=kind>.694
  local flick=rand(-.37,.71)
  for j=0,floor(.181*size*sr) do
    local x=rand()
    local s=j/(sr*size)-.041
    local q=max(0,s)
    local open=ramp(-.041,.002,s)
    local settle=ramp(.139,.041,q)
    local up=1-exp(-q/elasticity)
    local lipHz=closure and (1.81-1.043*up) or (.71+.27*open+up*(drop and 1.47 or .46))
    phase=phase+tau*f/sr*(lipHz+flick*.073*sin(q*183))
    after=after+tau*trailing/(size*sr)*(1-.57*ramp(0,.072,q))
    local mouth=(.039+(drop and .73 or .57)*ramp(-.002,.003,s))*exp(-q/sustain)
    local suction=sin(phase)*mouth+.19*sin(phase*1.73)*exp(-q/.0171)*ramp(-.002,.002,s)
    local lip=.73*exp(-q/.054)*ramp(0,.015,s)*sin(after)
    local texture=.67*low(x)+crack*rasp(x)+.27*bright(x)*exp(-q/.011)
    local stage=texture*exp(-q/.037)+suction+lip
    mix(k+j,amp*open*settle*stage,l,r)
  end
  bubble(t+rand(.004,.022)*size,rand(424,973)/size,amp*crack,p+.027,.045*size,drop and .547 or -.107)
  if size>.827 then
    bubble(t+rand(.029,.047)*size,rand(936,1467)/size,amp*.26,p-.042,.037*size,.26)
  end
end
local function peel(t,d,amount,side,finish,size,level)
  local r=noise()
  for i=1,amount do
    local u=(i-1)/(amount-1)
    local place=side+(finish-side)*ease(u)
    local when=t+d*(1-(1-u)^1.43)+r(-.021,.021)
    local volume=level*r(.53,1.09)*(1-.53*u)
    local scale=size*(1-.34*u)*r(.86,1.11)
    cup(when,place,scale,volume)
    if i%2==1 then
      bubble(when+r(.016,.031),r(667,1073)/scale,volume*.24,place-.081,.052*scale,.21)
    end
  end
end

-- Irregular grains shift across the rock under the foremost pair of arms.
local function brush(t,d,first,last,level)
  local r=noise()
  for j=1,73 do
    local u=r(0,1)
    local time=t+d*u
    local p=first+(last-first)*ease(u)+r(-.04,.04)
    local l,h=pan(p)
    local k=locate(time)
    local fr=r(218,1531)
    local length=r(.008,.031)
    local vol=level*r(.041,.67)*sin(math.pi*u)^.67
    local chip=resonator(fr,fr*.77)
    local phase=0
    for i=0,floor(length*sr) do
      local s=i/sr
      phase=phase+tau*fr/sr*(.83-.17*s/length)
      local envelope=ramp(0,.0018,s)*exp(-4.91*s/length)*ramp(length,.68*length,s)
      local z=chip(r())+.117*sin(phase)
      mix(k+i,z*envelope*vol,l,h)
    end
  end
end

-- A moving band of microscopic bubbles follows the change of skin colour.
local function pigment()
  local r=noise()
  for j=1,114 do
    local u=r(0,1)
    local p=(j%2==1 and 1 or -1)*(.03+.64*u)+r(-.07,.07)
    local f=r(658,1916)*(1+.47*u)
    local amp=r(.002,.014)*(.53+.51*sin(math.pi*u))
    bubble(.853+u*2.47+r(-.09,.11),f,amp,p,r(.017,.053),r(.071,.52))
  end
end

return function()
  tide()
  -- The open eye and the slow upward extension of the mantle.
  sweep(-.18,1.49,-.147,.106,.347,119)
  peel(.23,.477,4,-.52,-.217,.871,.073)
  bubble(.874,421,.054,-.196,.132,.88)
  bubble(.91,787,.042,.19,.077,.43)
  sweep(.564,1.303,-.081,-.14,.337,174)
  pigment()
  -- Near left arm coils towards the lens and unwraps across the rock.
  sweep(1.017,1.23,-.71,-.19,.351,156)
  peel(1.231,.617,6,-.61,-.23,1.193,.103)
  brush(1.41,.98,-.54,-.17,.071)
  sweep(1.871,1.46,-.219,.463,.319,139)
  peel(2.241,.471,5,.17,.519,.831,.089)
  brush(2.72,.79,-.23,.24,.048)
  -- The right arm stretches out and the pupil briefly narrows.
  sweep(2.667,1.371,.116,.61,.421,104)
  peel(3.031,.419,5,.31,.673,1.349,.113)
  sweep(3.621,.68,.107,-.086,.26,281)
  cup(3.96,-.074,.769,.057)
  bubble(4.048,981,.043,.104,.06,.32)
  sweep(4.163,.341,.287,.407,.421,217)
  -- Release rolls up the raised arm from broad cups to the tip.
  sweep(3.798,1.57,.33,.63,.394,175)
  peel(4.271,.841,7,.317,.731,1.237,.123)
  sweep(4.632,1.423,-.216,-.63,.251,127)
  peel(4.851,.531,4,-.217,-.473,.884,.076)
  sweep(5.137,1.224,.596,.32,.37,112)
  sweep(5.291,.391,.497,.617,.241,347)
  bubble(5.577,471,.073,.59,.138,.91)
  bubble(5.681,817,.039,.61,.097,.61)
  bubble(5.833,1236,.028,.627,.061,.417)
end
