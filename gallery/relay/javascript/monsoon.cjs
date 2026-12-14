'use strict'
// Picture time is always zero at the first visible frame. The incoming auto
// reaches the near edge of the puddle at picture frame 103 and leaves at 120.
module.exports = ({rate,length,roll,left,right,tau,place,rng,ramp,clamp,lowPass,highPass,band}) => {
  const {sin,cos,exp,sqrt,tanh,abs,min,max,round,floor,hypot} = Math
  const tAt = i=>i/rate-roll
  const sample = t=>round((t+roll)*rate)
  const frame = 143/24
  const shutter = t=>ramp(-.688,.114,t)*ramp(7.21,5.968,t)
  // Very short, rising bubble modes. Large drops ring at a lower pitch.
  function drop(time,pan,pitch,amp,life=.006,rise=.38) {
    let start=sample(time), count=round(life*rate*6), scale=1/(rate*life)
    for(let n=0;n<count;n++) {
      let i=start+n
      if(i<0||i>=length) continue
      let u=n*scale
      let x=tau*pitch*life*(u+rise*(u-1+exp(-u)))
      let y=amp*(1-exp(-30*u))*exp(-u)
      place(i,y*(sin(x)+.31*sin(1.713*x+.36)+.27*exp(-3.67*u)*sin(3.32*x)),pan)
    }
  }
  function street() {
    const rnd=rng(1572), rumble=lowPass(134), hp=highPass(47)
    const sheet=band(1380,.53)
    for(let i=0;i<length;i++) {
      const t=tAt(i)
      let a=shutter(t)*(.32+.05*cos(t*4.2)+.019*cos(t*9))
      place(i,a*(.58*hp(rumble(rnd(-1,1)))+.027*sheet(rnd(-1,1))),.03)
    }
    for(let sign of [-1,1]) {
      const blur=lowPass(6870), cut=highPass(302), air=band(5800,.94), low=band(422,.46)
      for(let i=0;i<length;i++) {
        let t=tAt(i), noise=rnd(-1,1)
        let wind=.84+.12*cos(t*6.27+sign)+.09*cos(t*9.13)+.078*cos(t*15.61+1.3*sign)
        let sound=.029*cut(blur(noise))+.015*air(noise)+.046*low(noise)
        place(i,sound*wind*shutter(t),.84*sign)
      }
      // Drops on taut canvas at the upper left and shop awnings across the street.
      let roof=band(sign<0?432:937,3.33), spoke=band(sign<0?1102:2140,4.27)
      let room=band(3403,1.68), pinch=highPass(720), hit=0
      for(let i=0;i<length;i++) {
        let t=tAt(i)
        if(rnd()<(sign<0?134:227)/rate) hit+=rnd(.007,.063)*rnd(.11,1)
        hit*=.981
        let x=hit*rnd(-1,1)
        let tap=.27*pinch(x)+2.3*roof(x)+1.37*spoke(x)+.83*room(x)
        place(i,tap*shutter(t)*(sign===-1?1.12-.089*t:.64),sign*.56)
      }
    }
    // Water ticking into the street and large drops off the near umbrella.
    for(let n=0;n<2218;n++) {
      const t=rnd(-.689,7.14)
      let z=rnd()
      drop(t,rnd(-.97,.97),rnd(1602,4110),(.003+.037*z*z)*shutter(t),rnd(.00069,.0032),.12)
    }
    for(let n=0;n<89;n++) {
      const t=rnd(-.465,6.81)
      let z=rnd(), pitch=1260-z*791
      drop(t,rnd(-.79,.39),pitch,rnd(.011,.047)*shutter(t),.003+.0043*z,.31)
    }
  }
  function engine(hero) {
    const rand=rng(hero?891:1853)
    const base=band(123,1.29), box=band(291,1.75), pipe=band(523,2.03)
    const ring=band(1398,6.81), chain=band(2471,3.25), panel=band(779,3.72)
    const mouth=lowPass(1732), back=lowPass(456), tire=band(2887,.48)
    const thin=band(632,.64), road=lowPass(169), rumble=highPass(36)
    let phase=.28, drift=1, gain=.88, tdc=0
    const direct = new Float32Array(length)
    for(let i=0;i<length;i++) {
      let t=tAt(i), u=clamp(t/frame), z=.226/max(.085,.95-1.01*u)
      let x=790-163*z-188*z*z
      let distance=hypot(1,(4.891-t)/.351)
      const near=hero?1/distance:.126+.086*u*u
      let level=hero?near**.796:.135+.109*u*u
      const pan=hero?clamp((x-780)/941,-.817,.0):.215+.126*u
      const behind=hero?ramp(4.89,5.37,t):0
      let rpm=hero?2820+753*ramp(-.17,1.52,t)-549*ramp(1.501,1.749,t)
                      +1160*ramp(1.79,4.24,t)-791*ramp(4.72,5.8,t):
                  2695+213*sin(1.49*t)+268*ramp(4.6,6.32,t)
      rpm+=12.3*sin(33.71*t)+33*cos(11*t)
      const shift=hero?1+.046*(4.891-t)/(.351*distance):1
      phase+=shift*rpm*drift/(120*rate)
      if(phase>=1) {
        phase-=1; drift=rand(.975,1.026); gain=rand(.682,1.242); tdc=rand(.29,.43)
      }
      let noise=rand(-1,1), q=phase*tau
      let pulse=gain*exp(-phase*10.26)*(1-exp(-191*phase))
      let burst=pulse*(sin(q*4.06)+.51*noise+.46)
      let cylinder=.51*base(burst)+.28*box(burst)+.16*pipe(burst)
      let knock=exp(-84*phase)+(phase>tdc?.48*exp(-112*(phase-tdc)):0)
      let mech=knock*(noise+.177*sin(13.6*q))+.109*noise*pulse
      let clatter=1.29*ring(mech)+1.02*chain(mech)+.89*panel(mech)
      let drive=.042*sin(q*2)+.023*sin(q*4+.22)+.014*sin(6*q)
      let full=mouth(.76*cylinder+.21*burst+.49*clatter+drive)+.36*clatter
      let muffled=back(full)
      let brightness=(.26+.72*sqrt(near))*(1-.57*behind)
      let motor=muffled+brightness*(full-muffled)+.24*clatter*brightness
      let agitation=.72+.68*ramp(.47,.70,u)
      let n=rand(-1,1)
      let hiss=(.035*tire(n)+.072*thin(n)+.384*rumble(road(n)))*agitation
      let wash=hiss*near**1.36
      let v=shutter(t)*((hero?.966:.75)*motor*level+wash*.53)
      direct[i]=v
      place(i,v,pan)
      if(i>1043) place(i,.148*direct[i-1043],.49)
      if(i>1553) place(i,.059*direct[i-1553],-.086)
    }
  }
  // The loose metal frame answers sharp wheel jolts. It has two distinct
  // contact points, one of them bouncing a little later than the other.
  function rattle(){
    const rnd=rng(1921)
    for(let t=.035;t<5.56;t+=rnd(.053,.139)){
      let d=hypot(1,(4.879-t)/.78), pan=-.74*ramp(1.39,4.8,t)
      let w=rnd(.36,.77)/d,p=rnd(.93,1.04)
      for(let j=0;j<3;j++){
        let i0=sample(t+j*rnd(.0067,.0096))
        let k=w*(j===0?.074:j===1?.058:.023)
        for(let i=0;i<2450;i++){
          let u=i/rate, q=tau*u*p
          let brass=.52*sin(q*891)*exp(-213*u)+.34*sin(q*1723)*exp(-129*u)+.41*sin(q*2362)*exp(-196*u)
          let felt=.69*rnd(-1,1)*exp(-933*u)
          place(i0+i,(brass+felt)*k*ramp(0,.0004,u),pan)
        }
      }
    }
  }
  // A muted taxi horn from far inside the queue, heard between the two engines.
  function horn() {
    for(let i=0;i<length;i++) {
      let t=tAt(i)-1.726
      if(t<0||t>.47)continue
      let a=ramp(0,.029,t)*ramp(.161,.133,t)+.61*ramp(.211,.232,t)*ramp(.31,.274,t)
      let v=tau*(387*t-.28*(1-exp(-48*t))+.056*sin(33*t))
      let x=sin(v)+.76*sin(v*1.218)+.34*sin(2*v)+.117*sin(v*3.65)
      place(i,.0214*a*x,.38)
      if(i+2245<length)place(i+2245,.0042*a*x,-.41)
    }
  }
  function puddle() {
    // Each impact has a broad, low thump, then a delayed sheet of spray.
    const rand=rng(839)
    for(let [start,amount,pan,width] of [
         [91/24,.241,-.29,.179],[99/24,.39,-.46,.236],
         [103/24,.82,-.57,.241],[109/24,.59,-.43,.159],
         [114/24,.81,-.635,.263],[118/24,.43,-.64,.291]]) {
      let thud=band(rand(90,167),1.59), water=band(rand(275,460),.726)
      let mist=band(rand(1591,2661),.83), grains=band(4651,1.74)
      let ripple=lowPass(24)
      for(let i=sample(start);i<length;i++) {
        let t=tAt(i)-start, u=max(0,t/width)
        let n=rand(-1,1)
        let depth=.763*thud(n)+.445*water(n)
        let foam=.127*mist(n)+.074*grains(n)
        let wobble=clamp(.884+ripple(rand(-1,1))*11,.22,1.61)
        let weight=ramp(0,.15,u)*exp(-u*1.39)
        let splash=ramp(0,.33,u)*exp(-u*.843)
        let v=amount*wobble*(depth*weight+foam*splash)
        place(i,v*shutter(tAt(i)),pan+.331*ramp(0,2.6,u))
      }
    }
    // Short collisions of trapped air with the tyre. Burst length expands
    // towards the edge of the fan and the resonance drops with bubble size.
    const jets=rng(738)
    for(let [frameNo,amt,centre] of [[91,.36,-.21],[99,.61,-.38],[103,1.04,-.52],[112,.79,-.62],[116,.56,-.71]]) {
      for(let k=0;k<193;k++) {
        let t=jets()**2
        let onset=frameNo/24+t*.529
        let pan=clamp(centre+jets(-.212,.66)*(t+.31),-.91,.51)
        let p=jets(163,883)*(1.41-.68*t)
        let life=jets(.002,.017)
        drop(onset,pan,p,amt*jets(.012,.053)*(1-.58*t),life,jets(.12,.53))
      }
    }
    // Reconstruct the picture's exact ballistic drops from the scene's seed.
    // Skip the reflection samples before the first water jet. Height returns
    // to the launch plane for the second time at vy / 1851.
    const ballistic=rng(164)
    for(let j=0;j<127;j++) ballistic()
    for(let j=0;j<1120;j++) {
      const delay=ballistic(-.02,.414), origin=ballistic(62,519)
      const vx=ballistic(140,1222), vy=ballistic(335,1600)
      const w=ballistic(.8,4.7), opacity=ballistic(.2,.79)
      const birth=(.644+.41*delay)*frame
      const landing=birth+frame*.41*vy/1851
      const pan=clamp((origin+vx*vy/1851-800)/856,-.86,.81)
      drop(birth,(origin-800)/846,rand(1653,4112),w*.011*opacity,.0026,.087)
      const pitch=593+1927/(w+.27)+rand(-133,204)
      drop(landing,pan,pitch,.0124*w*opacity*shutter(landing),.0034+w*.00143,.317)
    }
  }
  street()
  horn()
  engine(false)
  engine(true)
  rattle()
  puddle()
}
