'use strict'
const {min,max,abs,sin,cos}=Math
const step=(a,b,t)=>{let x=min(1,max(0,(t-a)/(b-a)));return x*x*(3-2*x)}
// A Hermite curve with velocities measured in stage units per frame.
function curve(t,p) {
 if(t<=p[0][0])return p[0][1]
 for(let i=1;i<p.length;i++)if(t<=p[i][0]){
   let [a,y,m]=p[i-1],[b,z,n]=p[i],x=(t-a)/(b-a),w=x*x*(3-2*x)
   return y*(1-w)+z*w+(b-a)*x*(1-x)*(m*(1-x)-n*x)
 }
 return p.at(-1)[1]
}
function model(f) {
 const s=curve(f,[[0,3.34,0],[6,3.05,-.092],[15,2.01,-.113],[25,1.208,-.052],[38,.795,-.0201],[50,.637,-.0103],[70,.496,-.0044],[86,.464,0],[108,.524,.0044],[143,.704,.0051]])
 const drift=step(11,82,f)
 const x=800-221*drift+116*step(89,152,f)
 const y=450+57*step(11,52,f)-82*step(45,105,f)+57*step(94,161,f)
 const ratio=.38*s
 let z=min(1,ratio)-max(0,.057-abs(1-ratio))**2/(4*.057)
 return {f,s,x,y,track:[x/1600,y/900,z,0]}
}
const road=z=>z*.065+693*sin((z+1640)/2480)
function camera(f){
 let c=model(f),{s,x,y}=c
 const F=1080, vp=885-16*step(20,143,f), horizon=283-22*step(40,133,f)
 const van=horizon+124,eye=488+(y-van)/s
 const za=F/s,front=310-28*f,retreat=za-front,xx=road(front)-(x-vp)/s
 const size=z=>F/max(12,z+retreat)
 const pt=(z,u=0,h=0)=>[vp+size(z)*(road(z)+u-xx),van+size(z)*(eye-h)]
 return {...c,F,vp,horizon,van,eye,front,retreat,xx,road,size,pt}
}
module.exports={model,curve,camera,step}
