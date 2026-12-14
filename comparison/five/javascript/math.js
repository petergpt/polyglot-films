'use strict'
const {sin,cos,PI,abs,hypot,max,min,sqrt,pow,floor,exp,atan2}=Math
const tau=PI*2
function clamp(x,a=0,b=1){return x<a?a:x>b?b:x}
function smooth(a,b,t){let u=clamp((t-a)/(b-a));return u*u*(3-2*u)}
function mix(a,b,f){return a+(b-a)*f}
function fract(x){return x-floor(x)}
function wave(t){return sin(tau*t)}
function wrap(x,n=1){return x-n*floor(x/n)}
function rng(seed=810){return function(){seed=(Math.imul(1664525,seed)+1013904223)>>>0;return seed/4294967296}}
function hash(x,y=0) {
    let i=Math.imul(1533209,x)^Math.imul(6767123,y)
    i=Math.imul(i^(i>>>16),0x7feb352d)
    i=Math.imul(i^(i>>>15),0x846ca68b)
    return ((i^(i>>>16))>>>0)/4294967296
}
function noise(x,y=0){
    let u=floor(x),v=floor(y),a=x-u,b=y-v
    a*=a*(3-2*a); b*=b*(3-2*b)
    return mix(mix(hash(u,v),hash(u+1,v),a),mix(hash(u,v+1),hash(u+1,v+1),a),b)
}
function gauss(u){return exp(-u*u)}
function byte(x){return x<0?0:x>255?255:x}
module.exports={sin,cos,PI,abs,hypot,max,min,sqrt,pow,floor,exp,atan2,tau,clamp,smooth,mix,fract,wave,wrap,rng,hash,noise,gauss,byte}
