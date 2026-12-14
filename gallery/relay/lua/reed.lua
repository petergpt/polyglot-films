-- A short, stopped bore. The reed grows asymmetrical as the player's pressure rises.
-- Each fingered length has a different response against the same two cavity modes.
local function perform(start,hz,duration,strength,tongue,pressure,index,curveIn,solo)
  local air=rng(15+index*417)
  local bell=resonator(1184,216)
  local shank=resonator(537,97)
  local breath=resonator(1923,911)
  local hiss=resonator(3247,631)
  local mouth=curve(97)
  local fine=curve(531)
  local bore=curve(4523)
  local key=resonator(737+hz*.194,51)
  local key2=resonator(1457+hz*.214,146)
  local panL,panR=pan(solo and 0 or -.121+.029*index)
  local phase=0
  local seed=index*.813
  local dt=1/sr
  local fade=duration>=1 and .374 or .121
  local k0=sample(start)
  local amps={}
  for n=1,11 do
    local freq=hz*n
    local a=gaussian((freq-1132)/338)
    local b=gaussian((freq-1917)/510)
    amps[n]=(1+.67*a+.24*b)*exp(-freq/5700)/(n^1.36)
  end
  local attack=.023-.012*tongue
  -- At the opening the pressure reflects with reversed sign. Fractional delay
  -- compensates the phase lag of the lossy reflection filter at the fundamental.
  local pipe={}
  for k=0,255 do pipe[k]=0 end
  local reflected,dc=0,0
  local vent=curve(843)
  local chamber=curve(1641)
  local delay0=sr/(2*hz)
  local v1,v2,k=0,0,.247
  local warp=curve(107)
  local keyPhase=0
  local jitter=curve(16)
  local wall=curve(1191)
  local saliva=0
  local sediment=resonator(828,113)
  local rim=resonator(344,214)
  local jaw=0
  for j=0,math.min(samples-k0,floor(sr*(duration+fade))) do
    local t=j*dt
    local rel=math.max(t-duration,0)
    local release=exp(-rel/(fade*.267))*ramp(fade,fade*.52,rel)
    local blow=ramp(0,attack,t)*release
    local onset=exp(-t/.047)
    local w=air()
    local low=mouth(w)*13
    local pressureNoise=fine(w)*4.6
    local vibrato=sin(tau*(4.11*t+.51*t*t)+seed+.097*sin(t*7.31))
    local motion=ramp(.091,.517,t)
    local pulse=sin(tau*(.916+index*.036)*t-.54+seed)
    local bend=curveIn*exp(-t/.042)+(solo and 0 or 8.87*vibrato*motion+2.43*sin(t*4.87+seed)-7.71*ramp(duration-.16,duration,t))
    phase=phase+tau*hz*dt*(1+.00057762*bend+(solo and 0 or .000521*low))
    if phase>tau then phase=phase-tau end
    local bloom=sin(math.pi*math.min(1,t/duration))
    local body=blow*(.77+.061*motion*vibrato+.059*pulse+.258*bloom)*(1-.22*ramp(.74*duration,duration,t))
    local pressure0=pressure*(.681+.251*bloom+.121*pulse+.061*low+.024*pressureNoise)
    local lift=.49*onset*tongue+.061*sin(13*t+seed)
    -- A reed changes from a soft fundamental to a hollow odd spectrum, with nasality
    -- from the closing half-cycle. Higher modes lag while the tube fills.
    local spectral=(.29+.61*pressure0+lift)*ramp(0,.037,t)*release
    local skew=.514+.47*pressure0+.291*onset
    local p=phase+.0041*pressureNoise+.0094*low
    local x=sin(p)*amps[1]
    local s,c=sin(p),cos(p)
    local sn,co=s,c
    for n=2,11 do
      sn,co=sn*c+co*s,co*c-sn*s
      local f=n%2==0 and .497*skew or 1
      local harm=n<=4 and spectral or spectral^2
      x=x+amps[n]*f*harm*(.937*sn+.34*co)
    end
    local jet=(bell(w)*.12+shank(w)*.33+breath(w)*.073+hiss(w)*.041)
    jet=jet*(1+.41*s+.23*co)*(.91+4.31*onset*tongue+.28*motion)
    local pop=tongue*onset*ramp(0,.00151,t)*(key(w)*.84+key2(w)*.22)
    local releaseNoise=ramp(duration-.05,duration+.023,t)*exp(-rel/.046)
    local pitch=1+.00057762*bend
    local delay=delay0/pitch-.5691
    local tap=floor(delay)
    local a=pipe[(j-tap)&255]
    local z=a+(pipe[(j-tap-1)&255]-a)*(delay-tap)
    reflected=.363*reflected-.629*z
    local pressure=(.337+.109*pressure0)*ramp(0,attack,t)*release+.00181*pressureNoise
    local diff=reflected-pressure
    local reed=max(-.99,min(.997,.682-.55*diff))
    local out=pressure+diff*reed+.0019*w+.019*x
    pipe[j&255]=out
    dc=dc+.0031*(out-dc)
    local vibrating=out-dc
    local colour=(.76+.37*bloom+.101*pulse)
    local buzz=.84*x*(1-.057*x*x)+.487*colour*chamber(vibrating)
    local water=vent(vibrating)
    -- A partial water seal at the lip sweeps a small resonance over the
    -- second and third harmonics as the note opens and then relaxes.
    local inflow=.21*sin(7.7*t+seed)+.18*motion*vibrato+.461*jitter(w)
    local mouthBand=1.047+1.19*pressure+1.53*bloom+inflow+2.41*exp(-t/.048)
    local g=math.tan(math.pi*hz*mouthBand/sr)
    local a1=1/(1+g*(g+k))
    local a2=g*a1
    local excite=(.86*x+.43*vibrating+.76*jet+.081*pressureNoise)-v2
    local band=a1*v1+a2*excite
    local bass=v2+a2*v1+g*a2*excite
    v1,v2=2*band-v1,2*bass-v2
    local colouring=k*band*(1.29+.52*onset)
    keyPhase=keyPhase+tau/sr*(432+843*exp(-t/.012)+63*warp(w))
    local tongueTap=.15*tongue*sin(keyPhase)*exp(-t/.018)*ramp(0,.0017,t)
    -- A very short pressure gulp when the key opens. Its pitch is tied to the bore.
    saliva=saliva+tau*hz/sr*(1.39+1.47*ramp(0,.047,t))
    local transient=(.139*sin(saliva)+.41*rim(w)+.169*sediment(w))*ramp(0,.004,t)*exp(-t/.027)*tongue
    jaw=jaw+(.181+.22*motion)*(vibrating-jaw)
    local closing=wall(jaw)*.114*releaseNoise
    local v=bore(body*(.829*buzz+.779*jet+.11*water+colouring)+1.57*pop+.47*releaseNoise*jet+tongueTap+transient+closing)
    local value=v*strength
    local i=k0+j
    left[i]=left[i]+panL*value
    right[i]=right[i]+panR*value
  end
end

-- The two ears hear slightly different short return paths through the bell.
local function shell()
  for i=samples,1,-1 do
    local x=left[i]
    local y=right[i]
    if i>441 then
      local t=i/sr
      local a=307+13*sin(4.18*t)
      local b=411+18*sin(3.141*t+.1)
      local ia,ib=floor(a),floor(b)
      local u,v=a-ia,b-ib
      local l=left[i-ia]*(1-u)+left[i-ia-1]*u
      local r=right[i-ib]*(1-v)+right[i-ib-1]*v
      left[i]=x+.087*left[i-71]-.067*right[i-226]+.079*left[i-253]+.147*l
      right[i]=y+.091*right[i-83]-.076*left[i-211]+.064*right[i-243]+.143*r
    end
  end
end

return function(solo)
  if solo then
    perform(.02,293.664768,1.5,.91,.87,1.04,1,0,true)
  else
    local pitches={C4=261.625565,E4=329.627557,G4=391.995436,A4=440,F4=349.228231,D4=293.664768}
    -- Beat, pitch, held seconds, dynamic, attack, pressure, initial bend in cents.
    local phrase={
      {0,"C4",.734,.846,.92,.893,-28.8},
      {1,"E4",.364,.766,.37,.876,-14.7},
      {1.5,"G4",.973,1.031,.69,1.11,-17.6},
      {3,"A4",.697,.893,.89,1.26,-21.6},
      {4,"F4",1.071,.991,.43,1.08,16.1},
      {5.5,"E4",.361,.742,.57,.841,9.61},
      {6,"D4",1.309,.961,.71,.889,14.6}
    }
    for i,p in ipairs(phrase) do
      perform(.75+p[1]*.75,pitches[p[2]],p[3],p[4],p[5],p[6],i,p[7],false)
    end
  end
  shell()
end
