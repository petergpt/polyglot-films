'use strict';
// Stereo synthesis for Cloudburst. Every time is in seconds.
const fs=require('node:fs');
const {sin,cos,exp,sqrt,tanh,abs,min,max,pow,PI}=Math;
const hz=48000,seconds=80,N=seconds*hz,tau=2*PI,step=tau/hz;
let seed=0x74d041f1;
function rand(){seed^=seed<<13;seed^=seed>>>17;seed^=seed<<5;return (seed>>>0)/4294967296}
const rng=(l,h)=>l+(h-l)*rand(),noise=()=>rand()*2-1;
const unit=x=>max(0,min(1,x));
function smooth(x){x=unit(x);return x*x*(3-2*x)}
const ramp=(a,b,t)=>smooth((t-a)/(b-a));
const bell=x=>exp(-x*x);
const edge=(t,d,a,b)=>smooth(t/a)*smooth((d-t)/b);
const zeros=n=>new Float32Array(n);
const L=zeros(N),R=zeros(N),W=zeros(N),D=zeros(N);
function draw(at,length,gain,pan,fn,send=.22){
 const i0=Math.round(at*hz),n=Math.round(length*hz);
 const fixed=typeof pan==='number';
 let l,r;
 if(fixed){l=sqrt(.5-.5*pan);r=sqrt(.5+.5*pan)}
 const end=min(N,i0+n);
 for(let i=i0;i<end;i++){
  const t=(i-i0)/hz,u=t/length;
  if(!fixed){const p=max(-1,min(1,pan(t,u)));l=sqrt(.5-.5*p);r=sqrt(.5+.5*p)}
  const v=fn(t,u)*gain;
  if(i>=0){
   L[i]+=l*v;R[i]+=r*v;W[i]+=send*v*l;D[i]+=send*v*r
  }
 }
}
// A broad noise band followed by two further poles to contain the top octave.
function band(low,high){
 const a=-Math.expm1(-low*step),b=-Math.expm1(-high*step);
 const k=1/sqrt((b/(2-b)+a/(2-a)-2*a*b/(a+b-a*b))/3);
 let x=0,y=0,j=0,z=0;
 const c=-Math.expm1(-high*1.68*step),m=k*(1+.28*exp(-high/6600));
 return ()=>{
  const q=noise();x+=a*(q-x);y+=b*(q-y);
  j+=c*(y-x-j);z+=c*(j-z);
  return z*m
 }
}
function air(at,d,lo,hi,g,attack=.22,tail=.32,pan=0,width=.8,motion=.25,wet=.15){
 for(const side of [-1,1]){
  const gust=band(.62,2.7),wind=band(lo,hi),hush=band(lo*.7,hi*.51);
  const p=typeof pan==='number'?pan+side*width*(1-abs(pan)):(t,u)=>pan(t,u)+side*width*(1-abs(pan(t,u)));
  let env=0;
  draw(at,d,g*.68,p,(t,u)=>{
   env+=.0008*(gust()-env);
   const f=1+motion*tanh(env);
   return edge(t,d,attack,tail)*f*(wind()+.36*hush()*f);
  },wet)
 }
}
function rush(at,d,g,pan,width=.78,hi=3300,send=.18){
 const a=.37*d;
 air(at,d,150,hi,g*.61,a,.66*d,pan,width,.22,send);
 air(at+.024*d,d*1.05,46,420,g,a*1.2,.64*d,pan,width,.23,send)
}
function grain(at,d,lo,hi,g,pan=0,wet=.2,attack=.0014){
 const b=band(lo,hi);
 draw(at,d,g,pan,t=>b()*smooth(t/attack)*exp(-6*t/d),wet)
}
function tone(at,d,f,g,pan=0,attack=.15,decay=.45,wet=.4,v=.0025){
 const p=rng(0,tau),a=rng(1.5,3.1);
 let phase=rng(0,1);
 draw(at,d,g,pan,(t,u)=>{
   phase+=step*f*(1+v*(sin(a*t+p)+.29*sin(11.5*t-.9)));
   return edge(t,d,attack,decay)*sin(phase)
 },wet)
}
function choir(at,d,harm,g,pan=0){
 for(const [i,f] of harm.entries()){
  for(const dir of [-1,1]){
   const v=g*(1-.09*i)*rng(.75,1.1);
   const j=f*(1+rng(.001,.004)*dir);
   const p=pan+dir*(1-abs(pan))*rng(.32,.9);
   const dt=rng(0,.38);
   tone(at+dt,d-dt,j,v*.62,p,d*.33,d*.55,.73,.0037);
   tone(at+dt,d-dt,j*2.008,v*.09,p,d*.48,d*.50,.68,.002);
  }
 }
}
// Damped partials with independent phase. Secondary pairs produce a slowly beating tail.
function chime(at,f,g,pan,deep=false){
 const partials=[[.499,.54,2.1],[1,.97,2.7],[1.186,.52,1.52],[1.502,.33,1.94],[2.016,.41,1.72],
                 [2.648,.27,1.32],[3.012,.18,1.07],[3.777,.18,.74],[4.171,.1,.70],[5.372,.08,.54],[6.742,.08,.35],[8.901,.07,.26]];
 for(const [r,v,dec] of partials)for(const dir of [-1,1]){
  const F=f*r+dir*(.095*r+.013*r*r+.013);
  const d=dec*(deep?1.34:1),level=g*v*.54*(deep?1/(1+.062*r*r):1+.23*min(2,r));
  const offset=rng(0,.15);
  draw(at+rng(0,.004),d*6,level,pan+dir*.13,t=>sin(tau*F*t+offset)*smooth(t/(deep?.039:.0025))*exp(-t/d),.67)
 }
 grain(at,.31,100,deep?550:3600,g*.23,pan,.54);
 grain(at+.002,.17,35,160,g*.56,pan,.51)
}
// A fragment of air trapped underwater rings up as the bubble changes shape.
function drop(at,f,g,pan=0,wet=.22,bend=.22){
 const d=.046+22/f;
 const a=.0006+1/f;
 let p=0;
 draw(at,d*2,g,pan,(t,u)=>{
  p+=step*f*(1+bend*(1-exp(-53*t)));
  return smooth(t/a)*exp(-3.6*t/d)*(sin(p)+.20*sin(2*p-.3))
 },wet)
}
function drops(at,d,count,g,low=530,high=3400,focus=0,wet=.22,mask=null){
 for(let i=0;i<count;i++){
  const u=rand(),f=low*pow(high/low,rand());
  const p=focus+(1-abs(focus))*noise();
  const v=g*(.17+.83*pow(rand(),3))*(mask?mask(u):smooth(u*11)*smooth(10-10*u));
  drop(at+d*u,f,v,p,wet,rng(.04,.48))
 }
}
// A high passed diffuser. Separate delay lengths, damping and cross-feed keep long
// tones spatially distinct. The orthogonal mixing step conserves energy before loss.
function room(){
 const lengths=[1601,1871,2179,2377,2617,2953,3217,3541,3889,4099,4271,4621];
 const z=lengths.map(zeros),n=lengths.length;
 const a=zeros(n),p=new Uint32Array(n);
 const fed=lengths.map(l=>pow(.001,l/(hz*2.36)));
 const coeff=lengths.map(l=>1-exp(-step*(4250-0.44*l)));
 let low1=0,low2=0;
 const pre=1369;
 for(let i=0;i<N;i++){
  const left=i>pre?W[i-pre]:0,right=i>pre?D[i-pre]:0;
  low1+=.0068*(left-low1);low2+=.0068*(right-low2);
  let avg=0;
  for(let j=0;j<n;j++){
   a[j]+=coeff[j]*(z[j][p[j]]-a[j]);avg+=a[j]
  }
  avg*=2/n;
  for(let j=0;j<n;j++){
   const v=j%2?right-low2:left-low1;
   z[j][p[j]]=(j%4<2?.35:-.35)*v+fed[j]*(avg-a[j]);
   if(++p[j]===lengths[j])p[j]=0
  }
  L[i]+=.39*(a[1]+a[4]+a[6]-a[8]-a[9]+a[11]);
  R[i]+=.39*(a[2]+a[3]+a[5]-a[7]+a[8]-a[10])
 }
}
function master(path,makeup=1){
 room();
 // Remove DC and level gently, preserving the rise of the swell and the quiet dives.
 let peak=0,rms=0,loL=0,loR=0;
 const add=.00314;
 for(let i=0;i<N;i++){
  loL+=add*(L[i]-loL);loR+=add*(R[i]-loR);
  const edgeFade=smooth(i/(hz*.21))*smooth((N-1-i)/(hz*1.25));
  L[i]=(L[i]-loL)*edgeFade;R[i]=(R[i]-loR)*edgeFade;
  peak=max(peak,abs(L[i]),abs(R[i]));
  rms+=L[i]*L[i]+R[i]*R[i]
 }
 rms=sqrt(rms/(2*N));
 if(!(rms>0&&peak<100))throw Error('Invalid sound synthesis');
 const out=Buffer.alloc(44+N*6);
 out.write('RIFF',0);out.writeUInt32LE(out.length-8,4);out.write('WAVEfmt ',8);out.writeUInt32LE(16,16);
 out.writeUInt16LE(1,20);out.writeUInt16LE(2,22);out.writeUInt32LE(hz,24);out.writeUInt32LE(hz*6,28);
 out.writeUInt16LE(6,32);out.writeUInt16LE(24,34);out.write('data',36);out.writeUInt32LE(N*6,40);
 const ratio=.145*makeup/rms;
 let pk=0,ss=0,mean=0,env=0;
 for(let i=N-1;i>=0;i--){
  const v=ratio*max(abs(L[i]),abs(R[i]));
  env=max(v,env*.9977);
  W[i]=env
 }
 env=0;
 for(let i=0;i<N;i++){
  env=max(W[i],env*.99985);
  mean+=.00019*(ratio*ratio*(L[i]**2+R[i]**2)*.5-mean);
  const gain=ratio/(pow(1+pow(mean/.042,2),.088)*pow(1+pow(env/.93,8),.102));
  const put=(v,pos)=>{
   let x=.845*tanh(gain*v/.845);
   pk=max(pk,abs(x));ss+=x*x;
   out.writeIntLE(Math.round(x*8388606+rand()-rand()),pos,3)
  };
  put(L[i],44+i*6);put(R[i],47+i*6)
 }
 fs.writeFileSync(path,out);
 console.log(path,'80 seconds, stereo, 24-bit PCM, 48 kHz. Peak',pk.toFixed(4),'RMS',sqrt(ss/(2*N)).toFixed(4))
}
module.exports={hz,tau,step,rand,rng,noise,smooth,ramp,bell,edge,draw,band,air,rush,grain,tone,choir,chime,drop,drops,master};
