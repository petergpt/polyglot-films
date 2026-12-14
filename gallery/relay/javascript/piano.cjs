'use strict'

// A steel cantilever and its resonating bar. The transient and pickup distance
// depend on the hammer speed. A soft key-off lets the damper find the tine.
module.exports = ({mode,rate,length,roll,left,right,tau,rng,ramp,lowPass,band}) => {
  const {sin,cos,exp,PI,tanh,min,max,round,log2} = Math
  const names={D4:62,F4:65,G4:67,Bb3:58,G3:55,E3:52}
  const score=[
    // Beat, key, key-down time in seconds, hammer speed
    [ .5,'D4', .761,.89], [1.5,'F4',.381,.96],
    [2,  'G4', .796,.742], [3,  'D4',.703,.608],
    [4, 'Bb3',1.141,.744], [5.5,'G3',.359,.94],
    [6,  'E3', .785,.719], [7,  'G3',1.071,.666]
  ]
  function key(start,f,hold,velocity,seed) {
    const v=velocity, hard=v*v*v, rnd=rng(seed)
    const i0=round(start*rate), i1=min(length,i0+round((hold+.67)*rate))
    const strike=band(1580+2.2*f,.89), contact=band(602+f,2.72)
    const bridge=band(2570,2.67)
    const position=log2(f/260)*.118, lag=rnd(.39,1.47)
    const a1=tau*f
    for(let i=i0;i<i1;i++) {
      let t=(i-i0)/rate, release=max(0,t-hold)
      let ping=exp(-17*t), bell=exp(-6.72*t), open=exp(-2.25*t)
      let touch=1-exp(-514*t), swell=1-.067*sin(tau*(2.42+f*.0009)*t)
      let damping=exp(-release*(5+7*ramp(.001,.13,release)))
      let amp=touch*damping*v*exp(-t*(.76+.00087*f))
      // Short nonlinear stretch of the first cycles after the hammer rebounds.
      let phase=a1*(t+.00027*hard*(1-exp(-37*t)))
      let bar=phase+tau*t*(.61+f*.0028)+lag
      let tine=.90*sin(phase)+.128*sin(bar)
      let edge=hard*(1.16*ping+.71*bell+.32*open)
      let gap=amp*(1.037+edge)
      let displacement=gap*(tine+(.099+.156*hard)*open*sin(phase*2.002-.66))
      // Off-centre pickup compresses the primary and generates the bark.
      let pickup=tanh(.99*displacement+.23)-tanh(.23)
      let metal=(.31*hard*ping+.139*open)*sin(phase*6.267+.31)
                +(.093*open+.145*hard*ping)*sin(phase*2.995+1.91)
                +.099*bell*sin(phase*3.987)+(.103+.092*hard)*exp(-.85*t)*sin(phase*2.004-.32)+.062*open*sin(phase*5.021+1.5)
                +.196*hard*exp(-42*t)*sin(phase*10.08+.77)
      // Felt on steel and a much quieter key-off, both filtered through the case.
      let s=rnd(-1,1)*touch
      let front=exp(-176*t)
      let off=release>0?26*release*exp(-69*release):0
      let mechanics=(strike(s)*.233+contact(s)*.22+bridge(s)*.125)*(v*front+.184*off)
      let voice=.581*pickup+.495*amp*tine+amp*metal+mechanics*.91
      let side=amp*.082*sin(bar*2.006)+.058*amp*sin(phase+1.71*sin(12*t))
      left[i]+=(voice*(1-position)-side)*swell
      right[i]+=(voice*(1+position)+side)*swell
    }
  }
  if(mode==='note') key(.02,293.664768,1.5,.813,62)
  else for(let [beat,name,hold,velocity] of score) {
    let k=names[name]
    key(roll+beat*.75,440*2**((k-69)/12),hold,velocity,k)
  }

  // A small amount of stereo tremolo after the pickup preamp. The time origin
  // belongs to the player, so the vibrato carries on between notes.
  for(let ch of [left,right]) {
    let cone=lowPass(4810), cabinet=band(490,.66), bronze=band(1630,1.31)
    let p=ch===left?-1:1, copy=ch.slice()
    for(let i=0;i<length;i++) {
      const signal=ch[i], c=cone(signal)+.149*cabinet(signal)+.036*bronze(signal)
      // Small pitch drift in the second pickup path. Modulation is continuous
      // between voices, with a short offset and no feedback or ambience.
      const point=i-353-19*sin(tau*.81*i/rate+p*1.4)
      let ix=Math.floor(point)
      const secondary=ix>0?copy[ix]+(copy[ix+1]-copy[ix])*(point-ix):0
      ch[i]=tanh(.832*c+.119*secondary)*(1+.086*sin(tau*3.33*i/rate+p*.96))
    }
  }
}
