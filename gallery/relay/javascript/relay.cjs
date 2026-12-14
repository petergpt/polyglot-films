'use strict'

// Monsoon Matinee. The score, pickups, engine and every raindrop run at audio rate.
const fs = require('node:fs')
const { PI, exp, sin, cos, sqrt, tanh, abs, min, max, floor, round } = Math
const rate = 48000, length = rate * 8, tau = 2 * PI, roll = .75
const left = new Float64Array(length), right = new Float64Array(length)
const clamp = (u, l=0, h=1) => min(h,max(l,u))
function ramp(a,b,t) {
  const u = clamp((t-a)/(b-a))
  return u*u*(3-2*u)
}
function rng(seed) {
  return function(a=0,b=1) {
    seed|=0
    seed=seed+0x6D2B79F5|0
    let z=Math.imul(seed^seed>>>15,1|seed)
    z=z+Math.imul(z^z>>>7,61|z)^z
    return a+(b-a)*((z^z>>>14)>>>0)/4294967296
  }
}
function place(i,v,p) {
  left[i] += v*sqrt(1-p)
  right[i] += v*sqrt(1+p)
}
function lowPass(hz) {
  const pole=exp(-tau*hz/rate)
  let a=0
  return x => a=(1-pole)*x+pole*a
}
function highPass(hz) {
  const low=lowPass(hz)
  return x => x-low(x)
}
function band(hz,q) {
  const w=tau*hz/rate, z=sin(w)/(2*q)
  const a=z/(1+z), b=2*cos(w)/(1+z), c=(z-1)/(z+1)
  let y=0,y2=0,x1=0,x2=0
  return x=>{
    let n=a*(x-x2)+b*y+c*y2
    x2=x1; x1=x; y2=y; y=n
    return n
  }
}
function mixdown(target) {
  // Subsonic pole on each channel. Both channels use the same gain.
  const l=highPass(15), r=highPass(15)
  let peak=0
  for(let i=0;i<length;i++) {
    const envelope=ramp(0,.012,i/rate)*ramp(7.9999,7.81,i/rate)
    left[i]=l(left[i])*envelope
    right[i]=r(right[i])*envelope
    peak=max(peak,abs(left[i]),abs(right[i]))
  }
  if(!Number.isFinite(peak)||peak<1e-8) throw Error('Invalid synthesis output')
  const out=Buffer.alloc(length*4), scale=32767*target/peak
  for(let i=0;i<length;i++) {
    out.writeInt16LE(round(left[i]*scale),4*i)
    out.writeInt16LE(round(right[i]*scale),4*i+2)
  }
  for(let n=0;n<out.length;) n+=fs.writeSync(1,out,n,out.length-n)
}
const mode=process.argv[2]
if(mode==='world') {
  require('./monsoon.cjs')({rate,length,roll,left,right,tau,place,rng,ramp,clamp,lowPass,highPass,band})
  mixdown(.76)
} else if(mode==='music'||mode==='note') {
  require('./piano.cjs')({mode,rate,length,roll,left,right,tau,place,rng,ramp,clamp,lowPass,highPass,band})
  mixdown(.73)
} else throw Error('Choose music, world or note')
