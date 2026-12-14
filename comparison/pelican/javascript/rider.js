'use strict';
/*
 * The Mouette • Pelican Express
 * Single-worker JavaScript scan converter and scene.
 * Coordinates: +X along the road, +Y up, +Z toward the promenade.
 */
const fs = require('fs');
const [id,W,H,first,count,total] = process.argv.slice(2).map(Number);
if (id!==6 || !W || !H || first<0 || count<1 || total<first+count) throw Error('render 6 WIDTH HEIGHT FIRST COUNT TOTAL');
const {sin,cos,tan,atan2,asin,sqrt,hypot,pow,abs,floor,round,max,min,exp,PI}=Math;
const TAU=PI*2, X=[1,0,0], Y=[0,1,0], Z=[0,0,1], O=[0,0,0];
const clamp=(x,a=0,b=1)=>x<a?a:x>b?b:x;
const mix=(a,b,f)=>a+(b-a)*f;
const smooth=(a,b,x)=>{let t=clamp((x-a)/(b-a)); return t*t*(3-2*t)};
const ease=(a,b,x)=>.5-.5*cos(PI*clamp((x-a)/(b-a)));
const bell=(t,c,w)=>{let d=(t-c)/w;return exp(-d*d)};
const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
const add=(a,b)=>[a[0]+b[0],a[1]+b[1],a[2]+b[2]];
const sub=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]];
const mul=(a,f)=>[a[0]*f,a[1]*f,a[2]*f];
const mad=(a,b,f)=>[a[0]+b[0]*f,a[1]+b[1]*f,a[2]+b[2]*f];
const len=v=>sqrt(dot(v,v)),unit=v=>mul(v,1/(len(v)||1));
const lerp=(a,b,t)=>[mix(a[0],b[0],t),mix(a[1],b[1],t),mix(a[2],b[2],t)];
const offset=(p,x,y,z)=>[p[0]+x,p[1]+y,p[2]+z];
function axes(p,x,y,z,u,v,w){return [p[0]+u*x[0]+v*y[0]+w*z[0],p[1]+u*x[1]+v*y[1]+w*z[1],p[2]+u*x[2]+v*y[2]+w*z[2]]}
function hash(k){
  k=Math.imul(k^(k>>>16),0x7feb352d); k=Math.imul(k^(k>>>15),0x846ca68b);
  return ((k^(k>>>16))>>>0)/4294967296;
}
function bez(a,b,c,d,t) {
  let u=1-t,A=u*u*u,B=3*u*u*t,C=3*u*t*t,D=t*t*t;
  return [a[0]*A+b[0]*B+c[0]*C+d[0]*D,a[1]*A+b[1]*B+c[1]*C+d[1]*D,a[2]*A+b[2]*B+c[2]*C+d[2]*D];
}
function spline(a,t) {
  let p=t*(a.length-1),i=floor(p),s=p-i,n=a.length-1,A=a[max(0,i-1)],B=a[i],C=a[min(n,i+1)],D=a[min(n,i+2)];
  return B.map((b,j)=>b+s*.5*(C[j]-A[j]+s*(2*A[j]-5*b+4*C[j]-D[j]+s*(3*(b-C[j])+D[j]-A[j]))));
}
const rgb=x=>[(x>>16)&255,(x>>8)&255,x&255];
const colorOf=c=>Array.isArray(c)?c:rgb(c);
const dye=(c,f)=>mul(colorOf(c),f);
const tint=(c,b,f)=>lerp(colorOf(c),colorOf(b),f);
const white=[255,255,255];
let time,cam,anim;
const SS=H<=600?3:2,SW=W*SS,SH=H*SS, samples=SW*SH;
const dep=new Float32Array(samples), normal=new Uint32Array(samples), paint=new Uint32Array(samples);
const pixels=Buffer.alloc(W*H*3);
const Matte=0, Plume=1, Velvet=2, Enamel=3, Metal=4, Brass=5, Rubber=6, Leather=7, Horn=8, Eye=9, Light=10, Skin=11, Fine=12, Blur=13;
const STRIDE=9, VERTS=600000, FACES=1060000;
const data=new Float32Array(VERTS*STRIDE),surface=new Uint8Array(VERTS);
const faces=new Int32Array(FACES*3);
const groove=new Float32Array(VERTS),threads=new Int8Array(16384);
for(let i=0;i<16384;i++){
  let a=i*TAU/256;
  threads[i]=round((3.2*sin(a)+1.91*sin(2*a+.75)+1.29*sin(a*3.15625))*(.63+.91*hash(10+(i>>8))));
}
const px=new Float32Array(VERTS),py=new Float32Array(VERTS),pz=new Float32Array(VERTS);
let nv=0,nf=0;
function point(p,c,m,n,grain=0) {
  groove[nv]=grain;
  let j=nv*STRIDE;
  data[j]=p[0];data[j+1]=p[1];data[j+2]=p[2];
  if(typeof c==='number'){data[j+3]=c>>16;data[j+4]=(c>>8)&255;data[j+5]=c&255}
  else {data[j+3]=c[0];data[j+4]=c[1];data[j+5]=c[2]}
  if (n) {data[j+6]=n[0];data[j+7]=n[1];data[j+8]=n[2]}
  surface[nv++]=m;
}
function tri(a,b,c){faces[nf++]=a;faces[nf++]=b;faces[nf++]=c}
function grid(first,n,m,closed=false,normals=true,loop=false) {
  let stride=m+1;
  for(let i=0;i<=n;i++)for(let j=0;j<=m;j++) {
    let k=first+i*stride+j;
    if(i<n&&j<m) {
      tri(k,k+stride,k+1);
      tri(k+stride,k+stride+1,k+1);
    }
    if(normals) {
      let a=(i?k-stride:loop?k+(n-1)*stride:k)*STRIDE,
        b=(i<n?k+stride:loop?k-(n-1)*stride:k)*STRIDE,
        c=(j?k-1:closed?k+m-1:k)*STRIDE,d=(j<m?k+1:closed?k-m+1:k)*STRIDE;
      let ax=data[b]-data[a],ay=data[b+1]-data[a+1],az=data[b+2]-data[a+2],
        bx=data[d]-data[c],by=data[d+1]-data[c+1],bz=data[d+2]-data[c+2],
        x=ay*bz-az*by,y=az*bx-ax*bz,z=ax*by-ay*bx,f=1/(sqrt(x*x+y*y+z*z)||1);
      k=k*STRIDE+6;data[k]=x*f;data[k+1]=y*f;data[k+2]=z*f;
    }
  }
}
function patch(n,m,fn,closed=false,loop=false) {
  let start=nv;
  for(let i=0;i<=n;i++)for(let j=0;j<=m;j++)fn(i/n,j/m,i,j);
  grid(start,n,m,closed,true,loop);
}
function ell(p,r,c,mat=Matte,m=24,n=14,x=X,y=Y,z=Z) {
  let start=nv,fn=typeof c==='function';
  for(let i=0;i<=n;i++) {
    let b=PI*(i/n-.5),s=sin(b),k=cos(b);
    for(let j=0;j<=m;j++){
      let a=j*TAU/m,u=k*cos(a),w=k*sin(a);
      let q=axes(p,x,y,z,u*r[0],s*r[1],w*r[2]);
      point(q,fn?c(u,s,w):c,mat,unit(axes(O,x,y,z,u/r[0],s/r[1],w/r[2])));
    }
  }
  grid(start,n,m,true,false);
}
function ball(p,r,c,mat=Matte,m=14){ell(p,[r,r,r],c,mat,m,max(5,m>>1))}
function pipe(path,rad,col,mat=Matte,m=10,up=null,loop=false) {
  let n=path.length-1,start=nv,x=up,fn=typeof col==='function',vary=typeof rad==='function';
  for(let i=0;i<=n;i++){
    let d=unit(sub(path[i<n?i+1:loop?1:n],path[i?i-1:loop?n-1:0]));
    if(!x)x=abs(d[2])<.93?Z:Y;
    let y=unit(cross(d,x));x=unit(cross(y,d));
    let r=vary?rad(i/n,i):rad;
    for(let j=0;j<=m;j++){
      let a=TAU*j/m,u=cos(a),v=sin(a);
      let q=mad(mul(x,u),y,v);
      point(mad(path[i],q,r),fn?col(i/n,u,v,i,j):col,mat,q);
    }
  }
  grid(start,n,m,true,false);
}
function line(a,b,r,c,mat=Matte,m=12){pipe([a,b],r,c,mat,m)}
function tube(curve,n,r,c,mat=Matte,m=12) {
  let path=[];for(let i=0;i<=n;i++)path.push(curve(i/n,i));pipe(path,r,c,mat,m);
}
function arc(a,b,c,d,r,col,mat=Matte,m=12,n=20){
  tube(t=>bez(a,b,c,d,t),n,r,col,mat,m);
}
function cylinder(a,b,r,c,mat=Matte,m=18){
  pipe([a,lerp(a,b,.005),lerp(a,b,.995),b],(s,i)=>i===0||i===3?.00001:r,c,mat,m);
}
function torus(p,R,r,col,mat=Matte,n=64,m=10,x=X,y=Y){
  let path=[];
  for(let i=0;i<=n;i++)path.push(mad(mad(p,x,R*cos(TAU*i/n)),y,R*sin(TAU*i/n)));
  pipe(path,r,col,mat,m,unit(cross(x,y)),true);
}
function box(p,r,c,mat=Matte,x=X,y=Y,z=Z){
  let axes3=[x,y,z];
  for(let i=0;i<3;i++)for(let s of [-1,1]) {
    let j=(i+1)%3,k=(i+2)%3,a=nv;
    for(let f of [-1,1])for(let g of [-1,1])point(mad(mad(mad(p,axes3[i],s*r[i]),axes3[j],f*r[j]),axes3[k],g*r[k]),c,mat,mul(axes3[i],s));
    tri(a,a+1,a+2);tri(a+1,a+3,a+2);
  }
}
// Dynamics shared by wheels, chain, crank, feet, scenery and the camera dolly.
const WR=.428, rear=[-.785,WR,0], front=[.785,WR,0], bb=[-.128,.483,0], seat=[-.398,1.035,0], headpost=[.56,1.012,0];
const crank=.211,ratio=44/30;
function cycle(t){return .62+TAU*(1.035*t+.018*sin(3*t)-.092*ease(3.07,3.63,t)+.062*ease(3.77,5.07,t))}
function pose(t) {
  let play=ease(.02,2.5,t),phase=cycle(t);
  let pulse=smooth(3.01,3.32,t),spread=pulse*(1-smooth(3.71,4.71,t)),gust=bell(t,3.27,.24);
  let sway=sin(phase-.52),proud=smooth(4.27,5.12,t),shake=t<3?0:sin((t-3)*12)*exp(-(t-3)*3);
  anim={t,phase,dist:WR*ratio*phase,pulse,spread,gust,proud,shake,
    lean:-.026*sway+.14*shake+.066*spread-.047*bell(t,3.87,.21),
    bob:.011*sin(2*phase+.4)+.009*cos(phase)-.052*bell(t,3.07,.11)+.039*bell(t,3.36,.17),
    sway,steer:.018*sin(phase)+.112*shake,
    pitch:.021*sin(phase-.45)+.074*spread+.018*shake};
  let angle=mix(.463,.055,play)-.038*ease(2.52,4.6,t),s=sin(angle),c=cos(angle);
  let d=mix(5.9,8.5,play),height=2.752-.107*play+.189*ease(2.62,3.44,t)-.109*ease(4.0,5.55,t);
  let target=.082-.075*play-.212*ease(2.7,3.5,t)+.225*ease(3.85,5.38,t);
  let horizon=.564+.028*play+.01*sin(t*1.35);
  let eye=(.941-horizon)*height-.016*(1-play);
  cam={s,c,d,height,horizon:horizon*H,eye,target,f:d*H/height,
    x:target+s*d,z:c*d,scale:H/height};
}
function project(p){
  let x=p[0]-cam.target,scale=cam.f/(cam.d-cam.s*x-cam.c*p[2]);
  return [W*.5+(cam.c*x-cam.s*p[2])*scale,cam.horizon-(p[1]-cam.eye)*scale,scale];
}
const red=0xef291f,wine=0x8d1222,scarlet=0xff4730,chrome=0xe2eaf0,brass=0xffc967,dark=0x273041,hide=0x87412c;
function wheel(pos,theta,steer){
  let x=[cos(steer),0,sin(steer)],z=[-sin(steer),0,cos(steer)];
  const P=(a,r,k=0)=>axes(pos,x,Y,z,r*cos(a),r*sin(a),k);
  const axle=(a,b,r,col,m)=>cylinder(mad(pos,z,a),mad(pos,z,b),r,col,m,24);
  torus(pos,WR-.034,.034,0x27202a,Rubber,152,16,x,Y);
  torus(pos,WR-.043,.031,0xeadca9,Matte,144,14,x,Y);
  torus(pos,WR-.066,.0185,chrome,Metal,144,12,x,Y);
  for(let sign of [-1,1]){
    for(let k of [0,.011])torus(mad(pos,z,sign*.033),WR-.049+k,.00125,0x402431,Rubber,144,5,x,Y);
    torus(mad(pos,z,sign*.0165),WR-.069,.0029,brass,Brass,128,5,x,Y);
    axle(.023*sign,.035*sign,.043,chrome,Metal);
    axle(.038*sign,.073*sign,.019,dark,Metal);
    axle(.066*sign,.081*sign,.022,chrome,Metal);
    ball(mad(pos,z,.08*sign),.014,brass,Brass);
  }
  axle(-.033,.033,.034,chrome,Metal);
  for(let i=0;i<28;i++){
    let a=i*TAU/28-theta,side=(i%2?1:-1),b=a+((i>>1)%2?.73:-.73);
    let start=P(b,.04,side*.032),end=P(a,.348,side*.005);
    // A short angular shutter, widening naturally toward the rim.
    patch(1,8,(t,v)=>{
      let sweep=(v-.5)*.063;
      let p=t?P(a+sweep,.347,side*.005):P(b+sweep,.04,side*.032);
      point(mad(p,z,-.0027),[round(245*(sin(v*PI)**3)),0,0],Blur);
    });
    line(start,end,.00167,0xdddce4,Fine,5);
    line(lerp(start,end,.932),end,.0031,brass,Brass,6);
  }
  line(P(-theta,.31),P(-theta,.35),.0045,dark,Rubber,6);
  // Rolled edges and a fluted central bead on the lacquered mudguard.
  let start=pos===rear?.19:.88,end=pos===rear?3.48:2.73;
  patch(86,14,(u,v)=>{
    let a=mix(start,end,u),q=2*v-1;
    point(P(a,WR+.026-.016*q*q,.044*q),abs(q)>.93?wine:red,Enamel);
  });
  for(let side of [-1,1]){
    tube(t=>P(mix(start,end,t),WR+.010,.044*side),76,.0038,brass,Brass,6);
    let a=pos===rear?3.04:2.58;
    line(P(a,.055,.05*side),P(a,WR+.016,.043*side),.005,chrome,Metal,7);
    ball(P(a,WR+.016,.044*side),.007,brass,Brass,9);
  }
  tube(t=>P(mix(start,end,t),WR+.026,0),76,.0022,scarlet,Enamel,5);
  if(pos===rear){
    ell(P(2.92,.474),[.025,.034,.029],dark,Metal);
    ell(P(2.925,.491),[.015,.023,.023],0xff5043,Enamel);
  }
}
function drive(theta){
  // Match the external tangents of both pitch circles to an integer number of links.
  let d=len(sub(bb,rear)),R=.123,r=R/ratio,a,b,L,circ;
  const links=112;
  for(let i=0;i<12;i++){
    let u=atan2(bb[1]-rear[1],bb[0]-rear[0]),v=Math.acos((r-R)/d);
    a=u+v;b=u-v;L=sqrt(d*d-(R-r)**2);circ=2*L+R*(a-b)+r*(TAU-a+b);
    R=circ*44/(TAU*links);r=R/ratio;
  }
  const z=.108;
  const P=(p,rad,t,depth=z)=>offset(p,rad*cos(t),rad*sin(t),depth);
  for(let [p,rad,count,phi] of [[bb,R,44,theta],[rear,r,30,theta*ratio]]){
    torus(mad(p,Z,z),rad-.011,.010,chrome,Metal,96,8);
    torus(mad(p,Z,z+.008),rad-.017,.004,brass,Brass,80,7);
    for(let i=0;i<count;i++){
      let t=TAU*i/count-phi+a;ball(P(p,rad-.003,t),.006,dark,Metal,7);
    }
    for(let i=0;i<5;i++){
      let t=i*TAU/5-phi;
      line(P(p,.012,t),P(p,rad-.013,t+.12),.010,brass,Brass,9);
      ball(P(p,rad-.016,t+.12,z+.009),.005,dark,Metal,8);
    }
  }
  const chain=u=>{
    u-=floor(u/circ)*circ;
    if(u<L)return lerp(P(rear,r,a),P(bb,R,a),u/L);
    u-=L;if(u<R*(a-b))return P(bb,R,a-u/R);
    u-=R*(a-b);if(u<L)return lerp(P(bb,R,b),P(rear,r,b),u/L);
    return P(rear,r,b-(u-L)/r);
  };
  for(let i=0;i<links;i++){
    let s=i*circ/links+theta*R,l=chain(s),q=chain(s+circ/links);
    let master=(i>=13&&i<=15)||(i>=74&&i<=76);
    line(l,q,.0077,master?0x9d531c:i%2?0x4e4550:0x2a2731,Metal,7);
    line(mad(l,Z,.005),mad(q,Z,.005),.0049,master?0xffa021:i%2?brass:chrome,master?Brass:Metal,6);
    ball(mad(l,Z,.01),master?.0047:.0036,master?0xffec9e:dark,master?Light:Metal,7);
  }
  cylinder(mad(bb,Z,-.145),mad(bb,Z,.145),.030,chrome,Metal);
  for(let sign of [-1,1]) {
    let p=pedal(sign),base=mad(bb,Z,.138*sign),q=[p[0],p[1],base[2]];
    line(base,q,.017,chrome,Metal);
    ball(base,.023,brass,Brass);
    ball(q,.021,chrome,Metal);
    line(q,mad(p,Z,.092*sign),.012,dark,Metal);
    let t=footAngle(sign),x=[cos(t),sin(t),0],y=[-sin(t),cos(t),0];
    box(p,[.081,.012,.098],0x351f26,Rubber,x,y);
    box(mad(p,Z,sign*.096),[.083,.014,.005],chrome,Metal,x,y);
    box(mad(p,Z,sign*.103),[.058,.009,.003],0xff9421,Horn,x,y);
    for(let i=-3;i<=3;i++)line(axes(p,x,y,Z,i*.021,.011,-.093),axes(p,x,y,Z,i*.021,.011,.093),.004,dark,Matte,6);
  }
}
function pedal(s){let a=anim.phase;return offset(bb,s*crank*cos(a),-s*crank*sin(a),s*.264)}
function footAngle(s){return -.074+.16*s*sin(anim.phase+.65)+.075*anim.shake}
function bicycle(){
  let a=anim.phase;
  wheel(rear,a*ratio,0);wheel(front,a*ratio+.52,anim.steer);
  // Oversized lugged diamond frame and fork.
  let crown=[.604,.888,0],steer=[.508,1.132,0],T=lerp(bb,seat,.925),top=lerp(crown,steer,.49);
  function frame(p,q,r) {
    line(p,q,r,red,Enamel,18);
    for(let t of [.077,.091,.908,.922])line(lerp(p,q,t),lerp(p,q,t+.006),r+.0008,brass,Brass);
    for(let s of [0,1])line(lerp(p,q,s*.94),lerp(p,q,s*.94+.06),r+.004,scarlet,Enamel);
    ball(p,r,red,Enamel);ball(q,r,red,Enamel);
  }
  frame(bb,seat,.032);frame(bb,crown,.034);
  frame(T,top,.026);frame(crown,lerp(crown,steer,.677),.039);
  line(lerp(crown,steer,.662),steer,.022,chrome,Metal);
  line(lerp(crown,steer,.658),lerp(crown,steer,.73),.04,brass,Brass);
  line(offset(crown,0,0,-.073),offset(crown,0,0,.073),.036,red,Enamel);
  for(let s of [-1,1]){
    let h=mad(rear,Z,.066*s),f=mad(front,Z,.064*s);
    line(h,mad(bb,Z,.056*s),.0165,red,Enamel);
    line(h,mad(T,Z,.022*s),.0145,red,Enamel);
    arc(mad(crown,Z,.061*s),[.683,.662,.069*s],[.676,.504,.070*s],f,u=>.025-.01*u,red,Enamel);
    ball(f,.021,brass,Brass);
  }
  line(seat,[-.436,1.135,0],.025,chrome,Metal);
  line([-.428,1.095,-.077],[-.428,1.095,.077],.028,brass,Brass);
  ell([-.485,1.099,0],[.242,.046,.178],0x713420,Leather,32,14);
  ell([-.316,1.106,0],[.171,.029,.073],hide,Leather);
  for(let s of [-1,1])for(let i=0;i<7;i++){
    let a=i*.19+1.55;ball([-.485+.238*cos(a),1.091,s*.177*sin(a)],.006,brass,Brass,8);
  }
  let u=[.637,1.183,0];
  line(steer,u,.023,chrome,Metal);ball(steer,.024,chrome,Metal);ball(u,.031,brass,Brass);
  for(let s of [-1,1]) {
    const P=(x,y,z)=>[x-s*z*anim.steer,y,s*z];
    let b=P(.467,1.202,.337),e=P(.302,1.194,.36);
    arc(u,P(.703,1.198,.306),P(.64,1.207,.302),b,.015,chrome,Metal);
    line(b,e,.024,hide,Leather);
    for(let j=0;j<9;j++)line(lerp(b,e,j/9),lerp(b,e,(j+.31)/9),.0247,0x5b3020,Leather,10);
    for(let p of [b,e])ball(p,.025,brass,Brass);
    let lever=P(.425,1.133,.351);
    line(P(.53,1.188,.32),lever,.008,chrome,Metal);
    ball(lever,.012,chrome,Metal);
    arc(P(.545,1.195,.313),P(.995,1.193,.27),P(.812,.938,.071),mad(crown,Z,.058*s),.005,0x392b34,Rubber,7);
  }
  ell([.545,1.253,.286],[.044,.037,.044],brass,Brass);
  line([.545,1.205,.286],[.545,1.273,.286],.01,chrome,Metal);
  // Headlamp with a polished bezel, lens and vertical flutes.
  line([.61,.898,0],[.753,.97,0],.012,chrome,Metal);
  ell([.753,1.006,0],[.097,.068,.068],wine,Enamel);
  torus([.796,1.006,0],.063,.007,brass,Brass,36,8,Y,Z);
  ell([.794,1.006,0],[.026,.06,.06],0xffedb3,Horn);
  for(let i=-3;i<=3;i++){
    let z=i*.014;
    arc([.797,.96,z],[.827,.988,z],[.827,1.026,z],[.797,1.05,z],.0016,0xfff2d3,Light,5,10);
  }
  drive(a);
}
// A depth-only orthographic pass for the low key light, followed by a
// multisampled, deferred perspective pass. Both render the same geometry.
const L=unit([-.77,.657,-.263]),lx=unit(cross(Y,L)),ly=cross(L,lx);
const RES=H>1100?2048:1152,LS=RES/5.45,lightZ=new Float32Array(RES*RES);
function projectHero() {
  if(nv>=VERTS || nf>=faces.length)throw Error('mesh overflow '+nv+' '+nf);
  let roll=anim.lean,s=sin(roll),c=cos(roll);
  for(let i=0,j=0;i<nv;i++,j+=STRIDE){
    let x=data[j],y=data[j+1],z=data[j+2],ny=data[j+7],nz=data[j+8];
    data[j+1]=y=c*y-s*z;data[j+2]=z=s*data[j+1]/c+data[j+2]/c;
    data[j+7]=c*ny-s*nz;data[j+8]=s*ny+c*nz;
    y-=1.22;
    px[i]=RES*.5+LS*(lx[0]*x+lx[2]*z);
    py[i]=RES*.5+LS*(ly[0]*x+ly[1]*y+ly[2]*z);
    pz[i]=4+L[0]*x+L[1]*y+L[2]*z;
  }
  lightZ.fill(0);raster(true,RES,RES,lightZ);
  let x0=W,x1=0,y0=H,y1=0;
  for(let i=0,j=0;i<nv;i++,j+=STRIDE){
    let x=data[j]-cam.target,y=data[j+1]-cam.eye,z=data[j+2],depth=cam.s*x+cam.c*z,s=cam.f/(cam.d-depth);
    let u=W*.5+s*(cam.c*x-cam.s*z),v=cam.horizon-s*y;
    px[i]=SS*u;py[i]=SS*v;pz[i]=4+depth;
    x0=min(x0,u);x1=max(x1,u);y0=min(y0,v);y1=max(y1,v);
  }
  dep.fill(0);raster(false,SW,SH,dep);
  return [max(0,floor(x0)),min(W,Math.ceil(x1)),max(0,floor(y0)),min(H,Math.ceil(y1))];
}
function raster(shadow,w,h,zbuffer){
  for(let i=0;i<nf;i+=3) {
    let ai=faces[i],bi=faces[i+1],ci=faces[i+2];
    let ax=px[ai],bx=px[bi],cx=px[ci],ay=py[ai],by=py[bi],cy=py[ci];
    let u=bx-ax,v=cx-ax,p=by-ay,q=cy-ay,det=u*q-v*p;
    if(abs(det)<.00001)continue;
    let x0=max(0,Math.ceil(min(ax,bx,cx)-.5)),x1=min(w-1,floor(max(ax,bx,cx)-.5)),
        y0=max(0,Math.ceil(min(ay,by,cy)-.5)),y1=min(h-1,floor(max(ay,by,cy)-.5));
    if(x0>x1||y0>y1)continue;
    let az=pz[ai],bz=pz[bi]-az,cz=pz[ci]-az,material=surface[ai]<<24;
    let f=1/det,dx=q*f,dy=-v*f,ex=-p*f,ey=u*f;
    let B=(x0+.5-ax)*dx+(y0+.5-ay)*dy,C=(x0+.5-ax)*ex+(y0+.5-ay)*ey;
    let j=ai*STRIDE,k=bi*STRIDE,l=ci*STRIDE;
    let ra=groove[ai],rb=groove[bi],rc=groove[ci];
    let r=data[j+3],g=data[j+4],b=data[j+5],nx=data[j+6],ny=data[j+7],nz=data[j+8];
    // Clip long, narrow triangles (especially the metalwork) to the
    // interval inside all three edge half-spaces on each scanline.
    let width=x1-x0,clip=width>18&&y1>y0+3,da=1/dx,db=1/ex,dc=1/(dx+ex),sum=dx+ex;
    for(let y=y0;y<=y1;y++,B+=dy,C+=ey){
      let lo=0,hi=width;
      if(clip){
        let u=(-.000001-B)*da,v=(-.000001-C)*db,d=(1.000001-B-C)*dc;
        if(dx>0)lo=max(lo,u);else if(dx<0)hi=min(hi,u);
        if(ex>0)lo=max(lo,v);else if(ex<0)hi=min(hi,v);
        if(sum<0)lo=max(lo,d);else if(sum>0)hi=min(hi,d);
        lo=Math.ceil(lo-1e-8);hi=floor(hi+1e-8);
        if(hi<lo)continue;
      }
      let a=B+lo*dx,c=C+lo*ex,idx=y*w+x0+lo;
      for(let x=lo;x<=hi;x++,idx++,a+=dx,c+=ex){
        if(a<-.000001||c<-.000001||a+c>1.000001)continue;
        let z=az+a*bz+c*cz;
        if(z<=zbuffer[idx])continue;
        zbuffer[idx]=z;
        if(shadow)continue;
        let t=1-a-c;
        let rr=r*t+data[k+3]*a+data[l+3]*c,gg=g*t+data[k+4]*a+data[l+4]*c,bb=b*t+data[k+5]*a+data[l+5]*c;
        let grad=ra&&h>1050?threads[(ra*t+rb*a+rc*c)&16383]:0;
        paint[idx]=min(255,rr)|(min(255,gg)<<8)|(min(255,bb)<<16)|(grad<<24);
        normal[idx]=material|((128+127*(nx*t+data[k+6]*a+data[l+6]*c))|0)|
          ((128+127*(ny*t+data[k+7]*a+data[l+7]*c))<<8)|((128+127*(nz*t+data[k+8]*a+data[l+8]*c))<<16);
      }
    }
  }
}
function litShadow(x,y,z,bias){
  y-=1.22;
  let i=(RES*.5+LS*(lx[0]*x+lx[2]*z))|0,j=(RES*.5+LS*(ly[0]*x+ly[1]*y+ly[2]*z))|0;
  if(i<3||i>=RES-3||j<3||j>=RES-3)return 1;
  let d=4+bias+L[0]*x+L[1]*y+L[2]*z,I=j*RES+i;
  return ((lightZ[I]<d)*2+(lightZ[I+1]<d)+(lightZ[I-1]<d)+(lightZ[I+RES]<d)+(lightZ[I-RES]<d)
        +(lightZ[I+RES+1]<d)+(lightZ[I-RES-1]<d)+(lightZ[I+RES-1]<d)+(lightZ[I-RES+1]<d))*.1;
}
function occlusion(d){
  return d>0&&d<.195 ? min(1,d*126)*(1-d*5.1) : 0;
}
function shade(bounds) {
  let [x0,x1,y0,y1]=bounds;
  let a=max(2,round(cam.scale*SS*.007)),b=max(3,round(cam.scale*SS*.018)),da=a*SW,db=b*SW;
  let sx=cam.s,cx=cam.c,invF=1/cam.f,ss2=SS*SS;
  for(let y=y0;y<y1;y++){
    for(let x=x0;x<x1;x++){
      let idx=(y*W+x)*3,I=y*SS*SW+x*SS;
      if(dep[I]===0&&dep[I+1]===0&&dep[I+SW]===0&&dep[I+SW+1]===0&&SS===2)continue;
      let tx=(x+.5-W*.5)*invF,ty=(y+.5-cam.horizon)*invF;
      let vv=1/sqrt(1+tx*tx+ty*ty),vx=(sx-cx*tx)*vv,vy=ty*vv,vz=(cx+sx*tx)*vv;
      let sumR=0,sumG=0,sumB=0,covered=0;
      let hx=vx+L[0],hy=vy+L[1],hz=vz+L[2],hi=1/sqrt(hx*hx+hy*hy+hz*hz);
      for(let j=0;j<SS;j++)for(let k=0;k<SS;k++){
        let i=I+SW*j+k,D=dep[i];if(!D)continue;
        let N=normal[i],m=N>>>24,col=paint[i];
        let nx=(N&255)-128,ny=((N>>8)&255)-128,nz=((N>>16)&255)-128;
        let f=1/(sqrt(nx*nx+ny*ny+nz*nz)||1),vis=(nx*vx+ny*vy+nz*vz)*f;
        if(vis<0){f=-f;vis=-vis}
        nx*=f;ny*=f;nz*=f;
        let fiber=(col>>24)*min(1.28,H/1760),r=(col&255)+fiber,g=((col>>8)&255)+fiber,b0=((col>>16)&255)+fiber;
        if(m===Light){sumR+=r;sumG+=g;sumB+=b0;covered++;continue}
        if(m===Blur){let a=r*.000933;sumR+=180*a;sumG+=173*a;sumB+=168*a;covered+=a;continue}
        let nd=nx*L[0]+ny*L[1]+nz*L[2];
        let d=D-4,z=cam.d-d,dx=z*(tx+((k+.5)/SS-.5)*invF),dy=z*(ty+((j+.5)/SS-.5)*invF);
        let a0=sx*d+cx*dx+cam.target,a1=cam.eye-dy,a2=cx*d-sx*dx;
        let light=nd>-.25?litShadow(a0,a1,a2,.0035+.0065*(1-max(0,nd))):0;
        let occ=occlusion(dep[i-a]-D)+occlusion(dep[i+a]-D)+occlusion(dep[i+da]-D)+occlusion(dep[i-da]-D)
          +occlusion(dep[i-db+b]-D)+occlusion(dep[i+db-b]-D)+occlusion(dep[i+db+b]-D)+occlusion(dep[i-db-b]-D);
        let ao=1-.045*occ;
        let nh=max(0,(nx*hx+ny*hy+nz*hz)*hi),q=nh*nh;q*=q;q*=q;let q8=q;q*=q;q*=q;let q32=q;q*=q;q*=q;
        let rim=(1-vis)*(1-vis),shine=light*(max(0,nd)*.94+.14);
        let rr,gg,bb;
        if(m===Metal||m===Brass||m===Fine) {
          let ry=2*ny*vis-vy,rx=2*nx*vis-vx;
          let lum=.18+.69*smooth(-.08,.15,ry)+.39*smooth(-.08,-.23,ry)+.114*rx;
          lum+=.49*max(0,1-abs(ry-.22)*5)+.33*max(0,1-abs(ry+.36)*11);
          lum=ao*lum*(.85+.15*light);
          let spec=(q32*143+q*220+rim*53)*light;
          rr=r*lum*(1-.09*ry)+spec;gg=g*lum+spec*.85;bb=b0*lum*(1+.13*ry)+spec*.71;
        } else {
          let base=.685+.076*ny+.061*nx+.061*vis,dr=.361*shine,sp=0;
          if(m===Plume||m===Velvet) {
            base+=.115+.067*ny+.029*vis;
            sp=light*(q8*14+rim*(m===Plume?67:112)*max(0,nd+.27));
            dr+=light*.116*max(0,nd+.29)+.046*max(0,nd+.31);
            if(m===Velvet)sp+=21*max(0,ny)*vis+15*rim;
          } else if(m===Enamel||m===Eye||m===Horn||m===Skin){
            let ry=2*ny*vis-vy,reflect=smooth(.14,.35,ry);
            base+=m===Eye?-.093:.108;
            if(m===Enamel)dr+=.157*max(0,ny);
            sp=(q32*45+q*183+rim*54)*light+(reflect*rim*44+reflect*10+max(0,1-abs(ry-.45)*13)*29)*(m===Horn?.37:m===Skin?.18:1);
            if(m===Horn||m===Skin){dr+=.129*light+.071;base+=.07}
          } else sp=(q32*27+rim*27)*light;
          let cool=(m===Plume?.733:.434)*max(0,1-shine);
          let warm=light*rim*max(0,nd+.2);
          rr=(r*(base+dr*1.12-.092*cool)+sp+warm*83+12*max(0,-ny))*ao;
          gg=(g*(base+dr*.94-.019*cool)+sp*.91+warm*38+3*max(0,-ny))*ao;
          bb=(b0*(base+dr*.67+.081*cool)+sp*.79+warm*9-7*max(0,-ny))*ao;
        }
        let alpha=m===Fine?.554:1;
        sumR+=clamp(rr,0,255)*alpha;sumG+=clamp(gg,0,255)*alpha;sumB+=clamp(bb,0,255)*alpha;covered+=alpha;
      }
      if(covered>0){
        let f=ss2-covered;
        pixels[idx]=(sumR+f*pixels[idx])/ss2+.5;pixels[idx+1]=(sumG+f*pixels[idx+1])/ss2+.5;pixels[idx+2]=(sumB+f*pixels[idx+2])/ss2+.5;
      }
    }
  }
}
// Hand-modelled vanes: bent shafts, arched cross sections, clipped barbs,
// offset overlap and a colour break at the rachis.
const ivory=0xfff8df,snow=0xfffbee,pearl=0xe3e4df,slate=0x253650;
function feather(p,a,b,e,width,side,c,seed,opts={}) {
  let {dark=false,n=13,m=8,curl=.18,shaft=false,base=.38,edge=.84,metallic=false}=opts;
  let S=typeof side==='function',C=typeof c==='function',phase=hash(seed)*6;
  let centers=[],span=[],out=[],th=[],distance=len(sub(e,p));
  for(let i=0;i<=n;i++)centers.push(bez(p,a,b,e,i/n));
  for(let i=0;i<=n;i++){
    let t=i/n,d=unit(sub(centers[min(n,i+1)],centers[max(i-1,0)])),w=S?side(t):side;
    let z=unit(cross(d,w));w=unit(cross(z,d));
    let widthFactor=pow(max(.0001,sin(PI*mix(base*.49,1,t))),edge);
    span.push(mul(w,width*widthFactor));out.push(mul(z,width*widthFactor*curl));
    th.push(widthFactor);
  }
  patch(n,m,(t,u,i,j)=>{
    let v=u*2-1,k=abs(v),cut=hash(i*11+seed*107);
    let q=1-(t>.47&&cut<.24?.21:0)*k*k*k*k;
    let point0=mad(mad(centers[i],span[i],v*q*(v<0?.87:1)),out[i],1-v*v);
    let col=C?c(t,v):c;
    let shade=(.791+.216*smooth(-.04,.59,t))*(1-.063*k*k+.024*sin(phase+25*t+5*k));
    if(j*2===m)shade+=dark?.16:.041;
    else if(j*2===m+2)shade-=dark?.07:.027;
    if(metallic)col=tint(col,0x507c8c,.18*bell(t,.63,.23));
    let barb=(distance*t-.871*k*th[i]*width+.003*phase+.0017*sin(phase+7*t+v*3))*(256/.0055)+24632;
    point(point0,dye(col,shade),dark?Velvet:Plume,null,barb);
  });
  if(shaft) {
    let ctr=centers.map((p,i)=>mad(p,out[i],1.03));
    pipe(ctr,s=>mix(.002,.0003,s),dark?0x68727b:ivory,dark?Velvet:Plume,5);
  }
}
function birdFrame() {
  let {t,sway,bob,proud,gust,shake,phase,spread,pitch}=anim;
  let body=[-.412,1.436+bob*.61,.023*sway];
  let head=[.407+.019*cos(phase)+.029*proud-.11*gust+.029*shake,2.039+bob+.067*proud+.023*spread-.058*bell(t,3.08,.123),.033*sway+.084*gust];
  let nod=-.078+.029*sin(phase+.43)+.224*proud-.091*bell(t,3.08,.127)+.21*bell(t,3.335,.213)+.025*shake;
  let yaw=-.063+.041*sin(t*3.3)+.224*bell(t,3.36,.295)+.105*bell(t,.34,.33);
  let x=[cos(nod)*cos(yaw),sin(nod),cos(nod)*sin(yaw)],y=[-sin(nod)*cos(yaw),cos(nod),-sin(nod)*sin(yaw)],z=[-sin(yaw),0,cos(yaw)];
  let F=(a,b,c)=>axes(head,x,y,z,a,b,c);
  return {body,head,nod,yaw,x,y,z,F};
}
function legs(bird){
  for(let s of [-1,1]){
    let p=pedal(s),a=footAngle(s),x=[cos(a),sin(a),0],y=[-sin(a),cos(a),0];
    let foot=(u,v,w)=>axes(p,x,y,Z,u,v-.31*w*smooth(-.11,.136,u)+.021*smooth(.031,.17,u),w*s);
    let ankle=foot(-.126,.09,.009),top=offset(bird.body,.117,-.204,.198*s);
    let d=sub(ankle,top),l=len(d),u=unit(d),v=unit([d[1],-d[0],0]);
    let A=.414,B=.474,t=clamp((l*l+A*A-B*B)/(2*l),.04,A-.003);
    let knee=mad(mad(top,u,t),v,sqrt(A*A-t*t));knee[2]+=.019*s;
    let tone=s===1?0xf68039:0xc65a30;
    tube(q=>lerp(knee,ankle,q),16,q=>.031+.016*(1-q)**3+.009*q**5,(q,r)=>dye(tone,.792+.215*q+.04*r),Skin,16);
    ball(knee,.048,tone,Skin);
    for(let j=1;j<13;j++){
      let f=.093+j*.067;
      line(lerp(knee,ankle,f),lerp(knee,ankle,f+.008),.032+.016*(1-f)**3+.009*f**5,dye(tone,.86),Skin);
    }
    let shaft=unit(sub(knee,top)),side=unit(cross(shaft,Z)),outward=cross(side,shaft);
    function thigh(q,a,h){
      let r=.041+.096*pow(max(.001,1-q),.74)+.014*sin(PI*q)+h;
      return axes(lerp(top,knee,q),side,outward,shaft,r*cos(a),r*sin(a),0);
    }
    patch(22,24,(q,t)=>point(thigh(q,t*TAU,0),tint(0xd5d8d3,ivory,.22+.62*q),Plume),true);
    for(let row=0;row<3;row++)for(let i=0;i<13;i++){
      let t=(i+.43*(row%2))*TAU/13,q=.068+.227*row;
      let dir=unit(sub(thigh(q,t+.04,0),thigh(q,t-.04,0)));
      let end=thigh(q+.47+.066*hash(i),t+.042,.013);
      feather(thigh(q,t,.001),thigh(q+.19,t,.027),thigh(q+.36,t,.031),end,.037+.013*(1-row*.5),dir,tint(pearl,ivory,.56+.29*hash(i)),i,{n:10,m:6,edge:.59});
    }
    ell(ankle,[.064,.047,.043],tone,Skin,18,12,x,y);
    // A load-bearing heel and four articulated digits joined by taut webbing.
    let sole=(u,w)=>{
      let k=abs(w),f=(w+1)*1.5,frac=f-floor(f);
      let reach=.351-.037*k-.059*sin(PI*frac);
      return foot(-.141+u*reach,.031+.045*(1-u)**3+.009*(1-k)+.018*u**5+.008*cos(TAU*f)*u,.008+.133*w*(.26+.74*u));
    };
    patch(18,24,(u,v)=>{let w=v*2-1;point(sole(u,w),tint(tone,0xffb13d,.45*u+.22*(1-abs(w))),Skin)});
    for(let w of [-1,-1/3,1/3,1]){
      tube(t=>sole(t,w),13,t=>.024-.012*t,t=>tint(tone,0xffac4d,t*.64),Skin,10);
      ball(sole(1,w),.012,0xf18b3b,Horn);
    }
    arc(ankle,foot(-.169,.084,.012),foot(-.17,.057,.012),foot(-.164,.045,.013),t=>.024-.019*t,tone,Skin);
  }
}
function torso(bird) {
  let {body,head}=bird,{bob,pitch,phase,spread,t,gust}=anim;
  let u0=.085+pitch,c=cos(u0),s=sin(u0),x=[c,s,0],y=[-s,c,0];
  let P=(a,b,h=0)=>{
    let r=sqrt(max(.000001,1-a*a))*(1+.12*a);
    return axes(body,x,y,Z,.745*a,((.341+.034*sin(b))*r+h)*sin(b),(.362*r+h)*cos(b));
  };
  patch(58,58,(u,v)=>{
    let a=sin(PI*(u-.5)),b=TAU*v;
    point(P(a,b),tint(0xd8d8d6,snow,.5+.41*sin(b)-.081*cos(b*2)),Plume);
  },true);
  // Staggered belly, scapular and breast coverts follow the rib volume.
  for(let row=0;row<9;row++)for(let i=0;i<30;i++){
    let n=30*row+i,b=i*TAU/30+.095*(row%2),a=.864-.155*row+.034*hash(n),r=hash(n+443);
    if(sin(b)>.5&&a<.34)continue;
    let start=P(a,b,-.01),end=P(a-.29-.08*r,b+.029*sin(5*b),.018);
    let dir=unit(sub(P(a,b+.01),P(a,b-.01)));
    let ruffle=.023*gust*sin(29*t+17*n);
    feather(start,P(a-.09,b,.034+ruffle),P(a-.204,b,.043+ruffle),end,.061+.014*r,dir,tint(0xe7e7de,snow,.55+.29*sin(b)+.17*r),n,{n:8,m:6,curl:.153,edge:.566,base:.57});
  }
  for(let j=0;j<13;j++){
    let q=(j-6)/6,tip=offset(body,-1.103+.104*q*q,.015+.052*sin(phase-.32)+.10*spread-.096*q*q,.266*q);
    let a=offset(body,-.494,.069,.173*q);
    feather(a,offset(a,-.2,.009,.052*q),offset(tip,.175,-.043,.006*q),tip,.078,Z,t=>tint(0xe2dfd2,ivory,t),600+j,{n:16,m:8,shaft:true});
  }
  let pos=[
    [...offset(body,.225,-.042,0),.301,.296],
    [...offset(body,.376,.044,0),.312,.29],
    [.071,1.549+bob,.013*anim.sway,.261,.244],
    [.111-.043*gust,1.672+bob,.018*anim.sway+.025*gust,.199,.196],
    [head[0]-.276,head[1]-.214,head[2]*.64,.162,.146],
    [head[0]-.218,head[1]-.075,head[2]*.857,.183,.167],
    [head[0]-.095,head[1]-.004,head[2],.193,.185],
    [...head,.175,.176]];
  function neck(t,b,dis){
    t=clamp(t);
    let p=spline(pos,t),a=spline(pos,clamp(t-.009)),c=spline(pos,clamp(t+.009)),v=unit([a[1]-c[1],c[0]-a[0],0]);
    let r=(p[3]+dis)*sin(b);
    return [p[0]+r*v[0],p[1]+r*v[1],p[2]+cos(b)*(p[4]+dis)];
  }
  patch(58,46,(u,v)=>point(neck(u,v*TAU,0),tint(0xe7e5dc,snow,.38+.43*u+.149*sin(v*TAU)),Plume),true);
  for(let j=0;j<9;j++)for(let i=0;i<18;i++){
    let n=j*18+i,t0=.35+.071*j+.014*hash(n),b=TAU*(i+.43*(j%2))/18;
    if(sin(b)<-.37&&t0>.72)continue;
    let r=hash(77+n),ruffle=(.05*gust+.021*spread)*(.56+.49*sin(31*t+9*i));
    let a=neck(t0,b,-.005),end=neck(t0-.13-.054*r,b+.069*cos(b),.009+ruffle);
    let side=unit(sub(neck(t0,b+.01,0),neck(t0,b-.01,0)));
    feather(a,neck(t0-.059,b,.018),neck(t0-.107,b,.029+ruffle),end,.031+.013*r,side,tint(pearl,snow,.28+.409*t0+.12*r),n,{n:8,m:6,curl:-.16,edge:.58});
  }
}
function bill(bird) {
  let {F,x,y,z}=bird,{t,gust,phase,proud}=anim;
  let gap=.003+.072*bell(t,3.266,.181)+.014*bell(t,3.67,.134);
  let puff=1+.047*sin(phase*2-.7)+.178*gust-.099*proud+.031*sin(13*t);
  function B(u,a,upper,offset=0){
    let v=cos(a),k=sin(a),width=(.183-.141*u+.016*sin(PI*u))*sqrt(clamp((1-u)*30,.003,1))*(.795+.205*smooth(0,.12,u));
    let len=1.218*u-.069;
    let seam=-.079+.077*smooth(0,.243,u)-.029*u-.051*u*u-.022*smooth(.933,1,u);
    if(upper){
      let h=(.068+.052*bell(u,.21,.212)-.05*u)*sqrt(clamp((1-u)*15,.02,1));
      return F(len,seam+.004+(k>0?h*k+.011*k**8:.006*k),v*(width+offset));
    }
    let ht=(.244*pow(1-u,.77)+.112*bell(u,.24,.223))*puff*(.78+.22*smooth(0,.267,u));
    let folds=1+.013*sin(a*24+u*3.61)+.017*sin(a*14+u*3);
    let swell=1+.057*gust*sin(5*u+t*28);
    return F(len-.009-.162*(1-smooth(.012,.342,u))*(.82-.18*k),seam-.011-gap*pow(u,.74)+(k<0?k*ht*folds*swell:k*.005),v*(width*(.978-.145*k*folds)*(.61+.39*smooth(.018,.174,u))+offset));
  }
  patch(56,52,(u,v)=>{
    let a=TAU*v,k=sin(a),h=cos(a);
    let color=tint(0xf37627,0xffbd3b,.62*smooth(.02,.3,u)+.29*max(0,k));
    color=tint(color,0xde4f20,.73*smooth(.84,1,u)+.21*bell(k,.444,.15));
    point(B(u,a,true),dye(color,.956+.05*sin(a*18+u*.6)+.044*max(0,k)**8),Horn,null,(96*v+1.25*sin(u*2.73+a)+5)*256);
  },true);
  patch(60,64,(u,v)=>{
    let a=TAU*v,k=sin(a),sun=.18+.41*smooth(.11,.76,u)+.31*(1+k);
    let col=tint(0xe05933,0xffbd32,sun);
    col=tint(col,0xfb9338,.42*bell(k,-.33,.33));
    point(B(u,a,false),dye(col,.94+.06*cos(a*24+u*3.61)+.023*sin(41*a-3*u)),Skin,null,(139*v+2.7*sin(a+u*3.15)+9)*256);
  },true);
  for(let s of [-1,1]){
    let a=s===1?0:PI;
    tube(u=>{
      let p=B(u,a,true,.0016);return mad(p,y,-.006);
    },42,u=>.0097-.006*u,0x672f26,Leather,8);
    tube(u=>B(u,a,false,.0006),40,u=>.012-.008*u,u=>tint(0xfba32f,0xffcf50,u),Horn,8);
    tube(u=>B(u*.92+.052,a+s*.201,true,.0006),32,u=>.0039-.002*u,0xffce65,Horn,6);
    // A narrow, dark nostril in its raised culmen.
    ell(F(.263,.078,s*.101),[.042,.008,.014],0xae4d23,Horn,18,8,x,y,z);
    for(let j=0;j<7;j++){
      let u=.221+.066*j;
      ball(B(u,a+s*.289,true,.0003),.0024,0xca6025,Skin,7);
    }
  }
  // The red hook is an extension of the upper mandible.
  let tip=F(1.142,-.084,0);
  arc(F(1.093,-.064,0),F(1.139,-.042,0),F(1.177,-.088,0),F(1.142,-.162,0),
    u=>.029*(1-u*u)+.003,u=>tint(0xfa7027,0xc93622,u),Horn,18,24);
}
function face(bird){
  let {F,x,y,z,head}=bird,{t,gust,spread,phase,proud,shake}=anim;
  let blink=0;
  for(let q of [.847,2.462,3.095,4.515,5.72])blink=max(blink,bell(t,q,.046));
  ell(head,[.274,.233,.209],(a,b,c)=>tint(0xefe7d9,snow,.605+.384*b),Plume,56,38,x,y,z);
  // Lifted plumes at the crown and along both cheeks.
  for(let j=0;j<21;j++){
    let a=hash(j+131),b=hash(j+224),r=(j-10)/10;
    let p=F(-.037,.161-.072*r*r,.118*r);
    let rise=.099*gust+.028*spread+.029*sin(phase+1.2*j)+.027*shake;
    let e=F(-.299-.124*a-.062*gust,.201-.191*r*r+.065*b+rise,.153*r);
    feather(p,F(-.071,.294-.102*r*r,.126*r),F(-.211,.211+.125*b+rise-.158*r*r,.15*r),e,.041+.017*a,add(z,mul(y,.38*r)),tint(pearl,ivory,.41+.38*a),j+292,{n:13,m:8,curl:-.27,edge:.657,shaft:true});
  }
  for(let s of [-1,1]){
    let cheek=(lon,lat,h)=>F((.274+h)*sin(lon)*cos(lat),(.233+h)*sin(lat),(.209+h)*cos(lon)*cos(lat)*s);
    for(let row=0;row<3;row++)for(let j=0;j<21;j++){
      let v=j/20,seed=383+row*21+j,lat=1.096-2.088*v+.036*hash(seed);
      let lon=.087+.55*(1-bell(lat,.271,.68))+.205*(hash(seed+13)-.5)-.277*row;
      let p=cheek(lon,lat,-.014),d=.461+.179*hash(seed+36)+.162*row;
      let end=cheek(lon-d,lat+.131*sin(lat+.26)+.068*hash(seed+78),.008+.011*gust);
      let a=cheek(lon-.262*d,lat+.013,.014-.001*row);
      let b=cheek(lon-.675*d,lat+.077*sin(lat+.26),.016+.007*row);
      let side=unit(sub(cheek(lon-d*.5,lat+.09,0),cheek(lon-d*.5,lat-.09,0)));
      feather(p,a,b,end,.014+.0075*hash(seed+8),side,tint(0xffedcf,snow,.82-.39*v),seed,{n:10,m:6,curl:-.22*s,edge:.654});
    }
  }
  bill(bird);
  for(let s of [-1,1]){
    let eye=F(.109,.067,.165*s),n=unit(axes(O,x,y,z,.304,.22,s)),v=unit(cross(n,x)),u=unit(cross(v,n));
    if(s<0)v=mul(v,-1);
    let P=(a,b,c)=>axes(eye,u,v,n,a,b,c);
    let h=1-.972*blink,wide=1+.138*gust-.068*proud;
    let lookX=.009+.011*sin(t*1.53)-.018*bell(t,3.276,.244);
    let lookY=-.007-.009*bell(t,.68,.73)+.013*gust+.004*proud;
    ell(P(.001,-.024,-.011),[.096,.108,.025],(a,b)=>tint(0xfeaa3e,0xffd16a,.54+.42*b),Skin,36,22,u,v,n);
    ell(P(0,0,.008),[.078,.083,.021],0x984521,Skin,34,18,u,v,n);
    ell(P(0,0,.022),[.072,.076*h*wide,.025],0x291925,Eye,36,21,u,v,n);
    ell(P(0,-.004,.027),[.067,.069*h*wide,.027],0xfff7dd,Eye,36,22,u,v,n);
    ell(P(lookX,lookY*h,.047),[.051,.054*h,.014],0x113444,Eye,36,22,u,v,n);
    patch(13,144,(w,q,i,j)=>{
      let a=q*TAU,r=mix(.42,1,w),l=sin(a),m=cos(a),fleck=hash((j%144)+37);
      let c=tint(0x144862,0x61d2be,.49-.344*l+.439*(fleck-.48));
      c=tint(c,0xfab355,(1-smooth(.601,.84,r))*(.67+.33*fleck));
      c=tint(c,0x113859,smooth(.887,1,r)*.75);
      point(P(lookX+.046*m*r,(lookY+.049*l*r)*h,.052+.014*sqrt(1-r*r)),c,Eye);
    },true);
    ell(P(lookX+.003,(lookY+.004)*h,.06),[.031,.037*h,.012],(a,b,c)=>tint(0x090c18,0x233955,smooth(.29,.67,b)*.61),Eye,40,22,u,v,n);
    if(h>.18){
      arc(P(lookX-.021,(lookY-.021)*h,.067),P(lookX-.013,(lookY-.037)*h,.066),P(lookX+.015,(lookY-.037)*h,.065),P(lookX+.024,(lookY-.016)*h,.067),.0013*h,0x537599,Eye,6,12);
      ell(P(lookX-.013,(lookY+.023)*h,.073),[.012,.012*h,.005],0xfff9db,Light,18,10,u,v,n);
      ball(P(lookX+.015,(lookY+.009)*h,.073),.0047*h,0xd3f9ff,Light,10);
    }
    arc(P(-.081,.039+.009*gust,.008),P(-.052,.105+.039*gust,.034),P(.037,.089+.032*gust,.044),P(.081,.032+.015*gust,.004),
      f=>.007+.014*sin(PI*f),ivory,Plume);
    arc(P(-.07,-.001,.036),P(-.04,.095*h,.047),P(.05,.112*h,.048),P(.071,.009,.029),f=>.002+.0057*sin(PI*f),0x572a21,Leather);
    if(blink>.035){
      for(let b of [-1,1])patch(24,8,(q,w)=>{
        let v=q*2-1,r=sqrt(max(.0001,1-v*v));
        point(P(v*.075,b*mix(h*.066,.081,w)*r,.084-.051*v*v-.056*w),tint(0xe48731,0xffcb55,w),Skin);
      });
    }
  }
}
function wing(bird,s) {
  let {t,phase,pitch,gust,shake}=anim,near=s===1;
  let delay=near?.051:0;
  let up=t0=>ease(3.03+delay,3.358+delay,t0)*(1-ease(near?3.798:3.931,near?4.637:4.791,t0));
  let fold0=[[-.072,.077,.226],[-.212,.213,.296],[-.422,.269,.316],[-.644,.25,.31],[-.846,.188,.294],[-1.09,.117,.258]];
  let fold1=[[-.096,-.028,.244],[-.236,-.159,.31],[-.463,-.201,.365],[-.748,-.193,.356],[-.978,-.145,.309],[-1.183,-.107,.273],[-1.368,-.058,.239],[-1.527,.054,.216]];
  let open0=near?[[-.062,.096,.247],[-.147,.199,.489],[-.31,.269,.786],[-.545,.218,1.061],[-.75,.12,1.191],[-1.003,.062,1.327]]:
    [[-.062,.096,.247],[-.127,.302,.465],[-.315,.495,.672],[-.522,.601,.839],[-.725,.653,.99],[-.991,.704,1.143]];
  let open1=near?[[-.096,-.026,.244],[-.229,-.122,.481],[-.454,-.186,.785],[-.673,-.252,1.061],[-.931,-.317,1.313],[-1.362,-.565,1.49],[-1.714,-.446,1.592],[-1.923,.126,1.67]]:
    [[-.092,.011,.248],[-.211,.038,.458],[-.361,.078,.701],[-.624,.146,.893],[-.856,.213,1.112],[-1.31,.209,1.296],[-1.75,.435,1.537],[-1.882,1.18,1.675]];
  let fly=(u,trailing)=>{
    let start=spline(trailing?fold1:fold0,u),e=spline(trailing?open1:open0,u);
    let lag=.145*u*u+(trailing?.063:0);
    let k=up(t-lag),p=lerp(start,e,k);
    p[1]+=(1-k)*(.021*sin(phase-.6*u)-pitch*.52)*u;
    let flap=near?.14*sin((t-3.36)*6.28-.52*u):.07*sin((t-3.65)*6.28-.48*u);
    p[1]+=k*u*(flap+shake*.104+.061*sin((t-3.17)*11-3*u));
    p[1]+=.084*bell(t,3.195+lag,.133)*u;
    p[1]+=bird.body[1];p[2]=p[2]*s+bird.body[2];return p;
  };
  function P(u,v,h=0){
    u=clamp(u);
    let p=lerp(fly(u,false),fly(u,true),v);
    p[2]+=s*((.072+.052*(1-up(t)))*sin(PI*v)*sin(.28+2.67*u))+h;
    p[1]+=.032*sin(PI*v);
    return p;
  }
  patch(45,24,(u,v)=>{
    let a=TAU*v;
    point(P(.813*u,.311+.314*cos(a),.026*sin(a)),tint(0xf7f5e4,0xa3a9ad,smooth(.703,.963,u)),Plume);
  },true);
  // Long separated primaries, secondaries, greater coverts, shoulder coverts.
  for(let row=0;row<5;row++) {
    let n=[32,26,23,21,19][row],extent=[1,.986,.942,.846,.757][row];
    for(let i=n-1;i>=0;i--){
      let u=extent*(i+.78)/n,seed=i+34*row,r=hash(seed+747),dark=row===0&&i>=20;
      let lift=[.043,.071,.093,.112,.127][row]*(.55+.45*sin(u*PI));
      let fv=[.993,.756,.501,.34,.21][row]+.028*r,sv=[.301,.128,.019,-.034,-.039][row];
      let root=max(.002,(u-.067)*(.961-.022*row));
      let farEdge=dark?1:0;
      let p=P(root,sv,lift*.49),a=P(mix(root,u,.25),mix(sv,fv,.31),lift+.028),
        b=P(mix(root,u,.65),mix(sv,fv,.74),lift+.027),e=P(u,fv,lift);
      if(dark){
        e[1]+=.038*sin(i*1.63)*up(t-.17)+.017*sin(t*18+i*.92)*gust;
        b[1]+=.023*up(t-.14);a[1]+=.028*up(t-.14);
      }
      let side=unit(sub(P(u+.015,fv),P(u-.015,fv))),d=unit(sub(e,p));
      let curve=dot(cross(d,side),Z)>0?.26:-.26;
      let span=dark?.055+.029*up(t-.08):(.052+.024*r)*(row===0||row===1?1.045:.925);
      let light=tint(0xe4e5e1,ivory,.34+.36*r+.059*row);
      let col=dark?(t=>tint(i<22?0xdee2db:0x576373,0x1b2337,smooth(i<22?.61:.275,i<22?.84:.694,t))):
        row===1&&u>.799?(t=>tint(light,slate,smooth(.772,.997,t))):light;
      feather(p,a,b,e,span,side,col,seed+51,{n:dark?26:12,m:dark?12:8,dark,metallic:dark,shaft:dark||row===1,edge:dark?.527:.537,base:.426,curl:curve*.644});
    }
  }
  for(let i=0;i<15;i++){
    let u=i*.045;
    feather(P(u,.11,.031),P(u+.042,-.072,.101),P(u+.083,-.091,.105),P(u+.168,.026,.085),.042,Y,ivory,i+950,{n:9,m:6,curl:-.25});
  }
}
function pelican(){
  let bird=birdFrame();
  legs(bird);torso(bird);face(bird);wing(bird,-1);wing(bird,1);
}
// Each painted layer lives on a different plane in the harbour. Directions
// are relative to the optical axis; the road, wave and sea stay in world space.
const noiseMap=new Float32Array(65536);
for(let i=0;i<65536;i++)noiseMap[i]=hash(i);
function noise(x,y){
  let j=floor(x),k=floor(y),u=x-j,v=y-k;
  u=u*u*(3-2*u);v=v*v*(3-2*v);
  let a=j&255,b=(j+1)&255,c=(k&255)<<8,d=((k+1)&255)<<8;
  return mix(mix(noiseMap[a+c],noiseMap[b+c],u),mix(noiseMap[a+d],noiseMap[b+d],u),v);
}
function fract(x){return x-floor(x)}
function joint(x){return abs(fract(x+.5)-.5)}
function put(i,r,g,b) {
  pixels[i]=clamp(r+.5,0,255);pixels[i+1]=clamp(g+.5,0,255);pixels[i+2]=clamp(b+.5,0,255);
}
function blend(i,r,g,b,a) {
  pixels[i]+=a*(r-pixels[i]);pixels[i+1]+=a*(g-pixels[i+1]);pixels[i+2]+=a*(b-pixels[i+2]);
}
const sunX=-.246,sunY=.051;
const distanceU=new Float64Array(W),forward=new Float64Array(W),cloudLine=new Float64Array(W),cape=new Float64Array(W),fog=new Float64Array(W),cliff=new Float64Array(W);
function harbour(){
  let {s,c,f,horizon,eye,x,z,d}=cam,along=x+anim.dist;
  for(let i=0;i<W;i++) {
    let u=(i+.5-W*.5)/f,U=(c*u-s)/(c+s*u);
    distanceU[i]=U;forward[i]=c+s*u;
    let q=along+U*(z+182);
    let r=along+U*(z+114);
    cloudLine[i]=.105+.017*sin(U*35+11)+.035*noise(U*23,3);
    cape[i]=(.019+.014*sin(U*19+3)+.019*noise(U*41,1)+.009*noise(U*134,4)+.0018*noise(U*252,4))*(.41+.6*smooth(-.204,.062,U));
    fog[i]=(.019+.022*noise(q*.27,13)+.005*noise(q*1.8,4)+.001*noise(q*2.3,23))*max(smooth(46,73,q),smooth(-41,-85,q));
    cliff[i]=(.027+.013*noise(r*.28,7)+.008*noise(r*1.12,24)+.0015*noise(r*2.3,3))*max(smooth(38,48,r),smooth(-49,-62,r));
  }
  for(let j=0;j<H;j++) {
    let v=(horizon-j-.5)/f;
    for(let i=0,I=j*W*3;i<W;i++,I+=3){
      let U=distanceU[i],fw=forward[i],V=v/fw,du=U-sunX,dv=V-sunY;
      let skyglow=1/(1+21*du*du+12*dv*dv);
      let wallD=(z+1.37)/fw,wallY=eye+v*wallD;
      if(wallY>.31 && eye+v*((z+1.77)/fw)>.31){
        if(V>-.0047) {
          let q=clamp(V/.19),haze=1/(1+84*V*V),rad=sqrt(du*du+dv*dv);
          let bloom=1/(1+449*rad*rad),aura=skyglow*skyglow;
          let r=46+141*haze+51*skyglow+48*aura+54*bloom;
          let g=152+60*haze+.8*skyglow+11*aura+22*bloom;
          let b=193+6*haze-43*skyglow-21*aura-11*bloom;
          let nx=U*.972+time*.0011,ny=V-.089;
          let mid=noise(nx*19,ny*38+12),small=noise(nx*50,ny*116+22);
          let drift=.033*(mid-.5)+.011*(small-.5)+.004*(noise(nx*152,ny*245)-.5);
          let level=cloudLine[i]-V-.085+drift;
          let wisps=clamp((noise(nx*9,ny*104)+.26*small-.833)*4)*smooth(.023,.087,V);
          let clouds=clamp(smooth(-.004,.002,level)*smooth(.004,.027,V)+wisps*.56);
          let edge=(1-smooth(-.002,.011,level))*clouds;
          r=mix(r,210+22*skyglow+14*mid,clouds*.72)+27*edge;
          g=mix(g,181+11*mid,clouds*.64)+28*edge;
          b=mix(b,179-29*skyglow+7*mid,clouds*.72)+12*edge;
          let sun=smooth(.0217,.0205,rad);
          r+=58*bloom+80*sun;g+=43*bloom+58*sun;b+=63*bloom+104*sun;
          let mist=clamp(.22-V*6.8);
          if(V<cape[i]&&V>-.00052){
            let alpha=smooth(cape[i]+.0025,cape[i]-.0025,V)*(.75-.34*skyglow);
            r=mix(r,130+109*skyglow,alpha);g=mix(g,145+44*skyglow,alpha);b=mix(b,161+12*skyglow,alpha);
          }
          if(V<fog[i]&&V>-.0013&&fog[i]>.001){
            let alpha=smooth(fog[i]+.0011,fog[i]-.0011,V)*.83;
            r=mix(r,87+124*skyglow,alpha);g=mix(g,117+48*skyglow,alpha);b=mix(b,139+24*skyglow,alpha);
          }
          if(V<cliff[i]&&V>-.0041&&cliff[i]>.0011){
            let alpha=smooth(cliff[i]+.00062,cliff[i]-.00062,V)*.814;
            let crag=noise((along+U*(z+114))*.94+V*29,87+V*29);
            r=mix(r,50+111*skyglow+33*crag,alpha);g=mix(g,87+42*skyglow+16*crag,alpha);b=mix(b,106+21*skyglow+12*crag,alpha);
          }
          if(V>0||((V>-.0013&&fog[i]>.001)||(V>-.0041&&cliff[i]>.0011))){
            put(I,r,g,b);continue;
          }
        }
        // Swell, broken wind ripples and a narrowing lane of glints.
        let dep=(eye+.51)/(-v),sx=along+dep*U*fw,sz=dep*fw-z,depth=clamp(18/(sz+1));
        let tc=sz+time*1.15,ww=U*18,dist=smooth(0,-.062,V);
        let aa=smooth(34,11,sz),k=noise(sx*.82,tc*1.78),q=noise(sx*1.9,tc*3.69+2*k);
        let m=noise(sx*5.1-2*time,sz*12.4+2.4*time+4.4*k);
        let chop=sin(tc*7.63+5.9*k+q*.74)*.5+.5;
        let field=(k-.5)*.63+(q-.5)*.47+(m-.5)*(.14+.29*aa)+(chop-.5)*.33;
        let shimmer=(.078+.93*dist)*field;
        let column=1/(1+du*du*235);
        let spark=smooth(.53-.291*column,.605-.309*column,field+.143*chop)*(.25+.75*depth);
        let front=smooth(.362,.65,field)*depth;
        let gloss=column*(.64+.36*sin(7.2*tc))*(.78+.24*m);
        let r=93-76*dist+97*shimmer+121*column+132*spark+31*front+28*gloss;
        let g=158-51*dist+113*shimmer+43*column+128*spark+22*front+26*gloss;
        let b=172-34*dist+89*shimmer-29*column+80*spark+12*front+21*gloss;
        put(I,r,g,b);
      } else if(wallY>0) {
        let top=wallY>.31,dp=top?(eye-.31)/(-v):wallD,wx=along+dp*U*fw,wz=z-dp*fw;
        let stone=wx*.91+(top?0:wallY<.208?.49:0),grit=noise(wx*6.2,wallY*107+wz*9)-.5;
        let seam=1-smooth(.003,.032,joint(stone)+.003*grit);
        let chip=(noise(wx*13.1,(wallY+wz)*73.9)-.5),edge=wallY+.0024*chip;
        let value=8*grit+8*chip-35*seam+17*(hash(floor(stone)+431)-.5)+8*(noise(wx,2)-.5);
        let r=153,g=112,b=103;
        if(top){r=255;g=225;b=174;value+=wz<-1.741?12:0}
        else if(edge>.298){r=245;g=188;b=133}
        else if(edge>.212){r=206;g=157;b=126;value+=14*smooth(.21,.29,edge)}
        else if(edge>.174){r=97;g=77;b=81;value+=10*smooth(.213,.175,edge)}
        else value+=-28*smooth(.033,0,edge)-9*smooth(.137,.178,edge);
        put(I,r+value,g+value,b+value);
      } else {
        let dp=eye/(-v),wx=x+dp*U*fw,wz=z-dp*fw,roadX=wx+anim.dist;
        let u=roadX*.78+.036*wz,vv=(wz+1.37)*1.412;
        let grit=noise(roadX*5.8,wz*77.4)-.5,pit=noise(roadX*18.6,wz*168)-.5;
        let edge=joint(vv+.009*grit),block=u+.45*floor(vv);
        let s0=smooth(.021,0,edge),s1=smooth(.047,0,joint(block));
        let soft=9*(noise(roadX*.86,wz*4.45)-.5)+16*grit+9*pit+9*(hash(floor(block)+701*floor(vv))-.5);
        soft-=s0*26+s1*11;
        soft+=9*smooth(.017,.021,edge)*(1-smooth(.024,.054,edge));
        let gold=(.24+.76*skyglow)*(.52+.48*noise(roadX*.58,wz*2));
        let light=litShadow(wx,0,wz,.004);
        let damp=1-.34*smooth(-1.14,-1.37,wz);
        let contact=exp(-((abs(wx)-.785)**2*25+wz*wz*83));
        let tone=damp*(1-.29*(1-light))*(1-.62*contact);
        let red=216+37*gold+soft,green=163+28*gold+soft,blue=122+14*gold+soft;
        put(I,red*tone-18*(1-light),green*tone-6*(1-light),blue*tone+19*(1-light));
      }
    }
  }
}
// Air and water. The wave is formed from long-lived, deterministic stream
// filaments. Each one releases progressively slower water as the breaker dies.
function splat(x,y,rx,ry,r,g,b,a,soft=.28,tilt=0) {
  let rw=rx+abs(tilt)*ry;
  let x0=max(0,floor(x-rw)),x1=min(W-1,floor(x+rw)),y0=max(0,floor(y-ry)),y1=min(H-1,floor(y+ry));
  let irx=1/rx,iry=1/ry,k=1/soft;
  for(let j=y0;j<=y1;j++){
    let v=(j+.5-y)*iry,f=1-v*v,xx=x+tilt*(j+.5-y);
    for(let i=x0,I=(j*W+x0)*3;i<=x1;i++,I+=3){
      let u=(i+.5-xx)*irx,d=f-u*u;
      if(d<=0)continue;
      let alpha=min(1,d*k)*a;
      blend(I,r,g,b,alpha);
    }
  }
}
function wave(foreground) {
  let t=time-3,origin=WR*ratio*cycle(3)-anim.dist;
  if(t<-.33||t>1.57)return;
  let speed=WR*ratio*TAU*1.024;
  if(!foreground){
    // Rolling green wall under the aerated lip.
    for(let layer=0;layer<4;layer++)for(let i=0;i<170;i++){
      let q=i/169*2-1,seed=layer*170+i;
      let off=1.14+2.36*q+.44*t+.14*layer;
      let h=.091+.32*bell(t,.021+.022*layer,.229)*sqrt(1-q*q);
      h+=.073*noise(12*q,t*5+7)+.041*noise(37*q,9+t*.5);
      let [x,y,s]=project([origin+off,h,-2.61+.174*layer]);
      let size=s*(.061+.051*hash(seed+771));
      if(h<.304)continue;
      let bottom=project([origin+off,.313,-1.76])[1];
      let dy=max(0,bottom-y);
      if(dy<=0)continue;
      splat(x,y+dy*.57,size,dy*.57,36+29*layer,118+20*layer,144+14*layer,.85,.47);
      splat(x,y+size*.26,size,size*.43,226,251,234,.55,.83);
    }
    // Fan of mist, then overlapping darker rears, green cores and white caps.
    for(let pass=0;pass<4;pass++){
      let n=pass===0?71:234,hN=pass===0?3:30;
      for(let i=0;i<n;i++){
        let q=i/(n-1)*2-1;
        let off=1.10+1.97*q+.009*(hash(i)-.5);
        let energy=.319+.483*bell(q,.277,.276)+.474*bell(q,-.566,.243)+.243*bell(q,.73,.133);
        energy*=pow(max(0,1-q*q),.19);
        let rough=noise(20.31*q,7.013)-.5;
        let v=6.82*energy+1.86*rough+.112*(hash(i+3701)-.5);
        let drift=1.25+3.55*q+.83*rough+.132*(hash(i+631)-.5);
        let launch=-.021+.033*sin(5*q+.69)+.037*rough+.021*q*q;
        for(let j=hN-1;j>=0;j--){
          let k=74337+i*997+17281*pass+j;
          let f=(j+.354*hash(k))/hN,T=t-launch-.309*f;
          if(T<0)continue;
          let vy=v*(1-.606*f)+.171*(hash(k+155)-.49);
          let py=.307+T*(vy-4.91*T);
          if(py<.309)continue;
          let dx=off+T*drift+.079*(hash(k+11)-.5);
          let pz=-2.149+T*(.69+.52*hash(k-9460))-.161*f+.043*pass;
          let [x,y,s]=project([origin+dx,py,pz]);
          let rad=(.015+.031*hash(k+491))*(.61+.39*f)*s;
          let alpha=smooth(0,.059,T)*smooth(1.15,.42,T)*(.86+.14*hash(k-273));
          if(pass===0){
            splat(x,y,rad*9.1,rad*8.8,255,235,178,alpha*.187,1);
          } else if(pass===1) {
            splat(x,y,rad*1.6,rad*2.1,93,188,192,alpha*.52,.96,-.125*drift);
          } else if(pass===2) {
            let h=hash(k+9)*.58+.42*(1-f);
            splat(x,y,rad*.87,rad*1.66,139+107*h,207+37*h,205+23*h,alpha*.67,.96,-.11*drift);
          } else {
            let h=hash(k-9733);
            if(h<f*.64)continue;
            splat(x,y,rad*.53,rad*1.2,239+16*h,245+10*h,221+31*h,alpha*.86,.72,-.121*drift);
          }
        }
      }
    }
  }
  // Fine spray: illuminated droplets follow free trajectories through the
  // plane of the wall. A few cross the bicycle and land on the paving.
  for(let i=0;i<7322;i++){
    let k=12951+i*13,q=hash(k)*2-1;
    let off=1.095+2.17*q,lead=hash(k+1),T=t+.018-.235*lead-.033*sin(5*q+.69);
    if(T<=0)continue;
    let energy=.47+.42*bell(q,.23,.392)+.39*bell(q,-.59,.343)+.258*bell(q,.754,.173);
    let speedY=(3.55+4.16*hash(k+2))*energy*(1-.39*lead);
    let speedX=1.53+4.39*q+3.12*(hash(k+3)-.5);
    let speedZ=.25+3.10*hash(k+4)**5,pz=-1.828+T*speedZ;
    if(foreground!==(pz>.416))continue;
    let py=.318+T*(speedY-5.18*T);
    if(py<(pz<-1.38?.312:0))continue;
    let px=origin+off+T*speedX;
    let [x,y,s]=project([px,py,pz]);
    if(x<0||x>W||y<0||y>H)continue;
    let brightness=hash(k+8),sz=s*(.0022+.0101*hash(k+5)**4)*(1.04-T*.194);
    let alpha=smooth(0,.039,T)*smooth(1.38,.61,T)*clamp(sz*1.6);
    let vx=s*(speedX-speed)*.0054,vy=s*(10.36*T-speedY)*.0054;
    let width=max(.685,sz),height=max(.768,sz+abs(vy)*.68);
    let tilt=clamp(vx*vy/(height*height),-.96,.96);
    let glow=hash(k+6);
    if(glow>.913){
      splat(x,y,5.2*width,5.2*width,255,209,92,alpha*.316,1);
      splat(x,y,2.3*width,2.3*width,255,232,174,alpha*.352,.93);
    }
    splat(x,y,width,height,192+63*brightness,231+24*brightness,239-38*brightness,alpha*.942,.53,tilt);
    if(sz>.86)splat(x-width*.26,y-height*.35,width*.51,height*.56,255,255,251,alpha,.52,tilt);
  }
}
// Small, distant architectural elements use projected profiles. Each horizontal
// strip receives coverage from both ends, so subpixel railings stay quiet.
function strip(x0,x1,y0,y1,shade,alpha=1) {
  let a=max(0,floor(y0)),b=min(H,Math.ceil(y1));
  for(let y=a;y<b;y++){
    let ay=min(y+1,y1)-max(y,y0),v=clamp((y+.5-y0)/(y1-y0));
    let lo=typeof x0==='number'?x0:x0(v),hi=typeof x1==='number'?x1:x1(v);
    let i=max(0,floor(lo)),end=min(W,Math.ceil(hi));
    for(;i<end;i++){
      let col=typeof shade==='function'?shade(clamp((i+.5-lo)/(hi-lo)),v):shade;
      let opacity=(min(i+1,hi)-max(i,lo))*ay*alpha;
      if(opacity>0)blend((y*W+i)*3,col[0],col[1],col[2],opacity);
    }
  }
}
function harbourDetails(){
  let xw=42.35,zw=-114;
  let h=(.027+.013*noise(xw*.28,7)+.008*noise(xw*1.12,24)+.0015*noise(xw*2.3,3))*smooth(38,48,xw);
  let [x,y,s]=project([xw-anim.dist,cam.eye+h*(cam.z-zw)-.11,zw]);
  if(x+7*s>0&&x-7*s<W){
    let slate=[88,95,108],red=[183,94,69],bone=[255,226,179],ink=[83,88,102];
    const block=(x0,y0,x1,y1,c,a)=>strip(x+x0*s,x+x1*s,y-y1*s,y-y0*s,c,a);
    const tapered=(c,lo,hi,h0,h1,col,opacity)=>strip(v=>x+(c-mix(hi,lo,v))*s,v=>x+(c+mix(hi,lo,v))*s,y-h1*s,y-h0*s,col,opacity);
    for(let i=0;i<25;i++){
      let dx=-2.47+6.2*hash(10333+i),dy=.002+dx*.335+.31*hash(i+77),r=.39+.39*hash(i+32);
      splat(x+s*dx,y-dy*s,r*s,r*.52*s,95+15*hash(i),109,119,.85,.22);
      splat(x+s*(dx-r*.15),y-(dy+r*.29)*s,r*s*.71,r*.23*s,152,137,128,.58,.41);
    }
    for(let i=0;i<9;i++){
      let dx=2.28+3.45*hash(i+53),dy=.3*dx,r=.141+.256*hash(i+158),height=.68+1.13*hash(i+73);
      splat(x+s*dx,y-(dy+height*.5)*s,r*s,height*s*.72,71+20*hash(i),108,108,.94,.23);
    }
    // Keeper's cottage.
    block(.58,.19,2.76,1.32,[204,177,149]);
    block(.55,.14,1.29,1.36,bone);
    block(.71,.26,1.12,1.04,ink);
    block(1.58,.83,1.86,1.08,ink);
    strip(v=>x+mix(.98,.33,v)*s,v=>x+mix(2.64,3.02,v)*s,y-1.85*s,y-1.27*s,red);
    block(2.18,1.69,2.39,2.16,ink);
    // A light on a stone drum. The shaft's two-tone band follows its curvature.
    tapered(0,.92,.55,0,4.09,(u,v)=>{
      let band=v>.31&&v<.56;
      let f=.12+.66*smooth(.23,.64,u)+.15*u+.035*cos(v*70);
      return band?lerp([245,142,92],[145,82,78],f):lerp([255,241,202],[137,143,152],f);
    });
    for(let k=0;k<4;k++)block(-.11,.51+.857*k,.061,.804+.857*k,slate);
    block(-.866,4.07,.866,4.26,ink);
    block(-.76,4.26,.76,4.342,red);
    block(-.504,4.26,.504,5.15,slate);
    block(-.387,4.46,.264,4.997,bone);
    for(let i=-3;i<=3;i++)block(i*.269-.024,4.258,i*.269+.024,4.694,ink);
    block(-.857,4.65,.857,4.71,ink);
    tapered(0,.712,.041,5.07,5.75,(u,v)=>lerp(red,slate,u*.64));
    block(-.03,5.7,.03,6.18,ink);
    splat(x-s*.1,y-4.78*s,s*.79,s*.79,255,209,110,.46,1);
    splat(x-s*.1,y-4.78*s,s*.13,s*.13,255,248,194,.87,.4);
  }
  let origin=anim.dist;
  function sailboat(wx,wz,size,side,seed) {
    let [x,y,s]=project([wx-origin+.51*time*side,-.51+.04*sin(time*3+seed),wz]);
    s*=size;
    if(x+2*s<0||x-2*s>W)return;
    for(let i=0;i<8;i++){
      let r=hash(i+7913),j=hash(i+11);
      splat(x+.55*s*(r-.51),y+s*(i*.132+.19),s*j*.58,s*.048,254,218,158,.62,.63);
    }
    strip(v=>x+s*mix(-1.23,-.91,v),v=>x+s*mix(1.13,.74,v),y-.284*s,y,[111,85,84]);
    strip(x-.035*s,x+.035*s,y-3.46*s,y-.28*s,[103,98,103]);
    strip(v=>x+s*(-1.32*v-.063-.068*sin(v*PI)),x-.064*s,y-3.21*s,y-.449*s,(u,v)=>lerp([255,244,207],[245,203,146],.41+.39*sin(u*PI)+.1*v));
    strip(x+.078*s,v=>x+s*(.083+.85*v+.132*sin(v*PI)),y-2.63*s,y-.422*s,(u,v)=>lerp([209,188,166],[255,247,209],u*.86));
    strip(x+.067*s,v=>x+s*(.089+.37*v),y-3.455*s,y-3.26*s,[209,98,67]);
  }
  sailboat(-39,-53,1.13,1,21);sailboat(-2,-68,1.24,-1,51);sailboat(24,-47,.69,1,71);
}
// Glow is computed from the finished image; both rider and droplets can
// occult the sun. Film grain stays locked to the image plane.
const cell=max(2,round(H/146)),BW=Math.ceil(W/cell),BH=Math.ceil(H/cell);
const bright=new Float32Array(BW*BH),temp=new Float32Array(BW*BH);
function finish() {
  bright.fill(0);
  for(let j=0;j<H;j++){
    let offset=floor(j/cell)*BW;
    for(let i=0,k=j*W*3;i<W;i++,k+=3){
      let v=clamp((.414*pixels[k]+.416*pixels[k+1]+.17*pixels[k+2]-203)/49);
      bright[offset+floor(i/cell)]+=v*v;
    }
  }
  for(let n of [2,4]){
    for(let j=0;j<BH;j++)for(let i=0;i<BW;i++){
      let f=0;
      for(let a=-n;a<=n;a++)f+=bright[j*BW+clamp(i+a,0,BW-1)];
      temp[j*BW+i]=f/(n*2+1);
    }
    for(let j=0;j<BH;j++)for(let i=0;i<BW;i++){
      let f=0;
      for(let a=-n;a<=n;a++)f+=temp[clamp(j+a,0,BH-1)*BW+i];
      bright[j*BW+i]=f/(n*2+1);
    }
  }
  let inv=1/(cell*cell);
  for(let y=0;y<H;y++){
    let v=clamp((y+.5)/cell-.5,0,BH-1.01),j=floor(v)*BW,q=fract(v),a=y/H-.474;
    for(let x=0,I=y*W*3;x<W;x++,I+=3){
      let u=clamp((x+.5)/cell-.5,0,BW-1.01),idx=floor(u)+j,p=fract(u);
      let glow=mix(mix(bright[idx],bright[idx+1],p),mix(bright[idx+BW],bright[idx+BW+1],p),q)*inv;
      let b=x/W-.5,r2=a*a+b*b,amount=.61*r2*r2;
      let r=pixels[I],g=pixels[I+1],blue=pixels[I+2];
      let grain=(noiseMap[(x+1987*y)&65535]-.5)*2.2;
      r=r+(255-r)*glow*.253+5*glow+grain;
      g=g+(255-g)*glow*.173+2*glow+grain;
      blue=blue+(255-blue)*glow*.082-2*glow+grain;
      put(I,r*(1-amount),g*(1-.785*amount),blue*(1-.48*amount));
    }
  }
}
function background(){harbour();harbourDetails();wave(false)}



function frame(t) {
  time=t;pose(t);nv=nf=0;
  let stamp=performance.now();
  bicycle();pelican();
  let mesh=performance.now(),bounds=projectHero(),projected=performance.now();
  background();
  let painted=performance.now();shade(bounds);wave(true);finish();
  if(process.env.STATS)console.error({nv,faces:nf/3,bounds,mesh:mesh-stamp,projected:projected-mesh,bg:painted-projected,shaded:performance.now()-painted});
}
for(let k=first;k<first+count;k++){
  frame(6*k/total);
  let sent=0;while(sent<pixels.length)sent+=fs.writeSync(1,pixels,sent,pixels.length-sent);
}
