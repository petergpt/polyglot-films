// Air Mail · Straight RGBA for the outward camera
'use strict'
const {createCanvas, Path2D}=require('@napi-rs/canvas'), fs=require('node:fs')
const [width,height,first,count]=process.argv.slice(2).map(Number)
if (![width,height,first,count].every(Number.isInteger)||width<1||height<1||first<0||count<1||first+count>144) throw Error('render WIDTH HEIGHT FIRST COUNT')
const W=1600,H=900, sx=width/W,sy=height/H
const {sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,exp}=Math, tau=PI*2
const mod=(a,b)=>a-b*floor(a/b),clamp=(v,a=0,b=1)=>v<a?a:v>b?b:v, lerp=(a,b,t)=>a+(b-a)*t
const smooth=(v)=>v*v*(3-2*v), sstep=(a,b,v)=>smooth(clamp((v-a)/(b-a)))
function rng(k){ return function(a=0,b=1){k|=0; k=k+0x6D2B79F5|0;let t=Math.imul(k^k>>>15,1|k);t=t+Math.imul(t^t>>>7,61|t)^t;return a+(b-a)*((t^t>>>14)>>>0)/4294967296} }
function choose(r,s){return s[floor(r(0,s.length))]}
const rnd=rng(1296)
const hex=c=>parseInt(c.replace('#',''),16)
function rgb(c){let v=hex(c);return [v>>16,v>>8&255,v&255]}
const byte=x=>clamp(round(x),0,255)
const col=(r,g,b,a=1)=>'rgba('+byte(r)+','+byte(g)+','+byte(b)+','+clamp(a)+')'
function tint(c,a=1){if(c[0]==='#'&&c.length===7)return c+byte(255*a).toString(16).padStart(2,'0');return c}
function mix(a,b,k=.5){
 let v=hex(a),w=hex(b)
 return '#'+(0x1000000+(byte(lerp(v>>16,w>>16,k))<<16)+(byte(lerp(v>>8&255,w>>8&255,k))<<8)+byte(lerp(v&255,w&255,k))).toString(16).slice(1)
}
const noiseTable=Float32Array.from({length:65536},()=>rnd())
function noise(x,y){
 let i=floor(x),j=floor(y),u=smooth(x-i),v=smooth(y-j)
 let p=i&255,q=(i+1)&255,l=(j&255)<<8,k=((j+1)&255)<<8
 return lerp(lerp(noiseTable[l|p],noiseTable[l|q],u),lerp(noiseTable[k|p],noiseTable[k|q],u),v)
}
function fbm(x,y,n=5,h=.5){
 let a=0,s=1,total=0
 for(let i=0;i<n;i++){a+=noise(x,y)*s;total+=s;s*=h;let nx=1.76*x-1.04*y+7.1;y=1.04*x+1.76*y+14.2;x=nx}
 return a/total
}
// A frame uses virtual 1600 x 900 painting coordinates. All layers have native pixel density.
let ctx
function surface(ww=W,hh=H){return createCanvas(Math.round(ww*sx),Math.round(hh*sy))}
function set(c){let old=ctx;ctx=c.getContext('2d');ctx.setTransform(sx,0,0,sy,0,0);ctx.lineCap='round';ctx.lineJoin='round';return old}
function paint(fn,ww=W,hh=H){let c=surface(ww,hh),old=set(c);fn(c);ctx=old;return c}
function use(c,fn){let old=set(c);fn(c);ctx=old}
function save(){ctx.save()}
function restore(){ctx.restore()}
function move(x,y,scale=1,rot=0){save();ctx.translate(x,y);if(rot)ctx.rotate(rot);ctx.scale(scale,scale)}
function img(c,x=0,y=0,zoom=1,alpha=1){let old=ctx.globalAlpha;if(alpha!==1)ctx.globalAlpha*=alpha;ctx.drawImage(c,x,y,c.width/sx*zoom,c.height/sy*zoom);ctx.globalAlpha=old}
function grad(g,cc){if(Array.isArray(cc)){for(let i=0;i<cc.length;i++){let v=cc[i];if(Array.isArray(v))g.addColorStop(v[0],v[1]);else g.addColorStop(i/(cc.length-1),v)}}return g}
const lin=(x,y,x2,y2,...s)=>grad(ctx.createLinearGradient(x,y,x2,y2),s)
const vgrad=(y,y2,...s)=>lin(0,y,0,y2,...s)
const hgrad=(x,x2,...s)=>lin(x,0,x2,0,...s)
const rad=(x,y,r,...s)=>grad(ctx.createRadialGradient(x,y,0,x,y,r),s)
function shape(f,s,w=1){if(f){ctx.fillStyle=f;ctx.fill()}if(s&&w>0){ctx.strokeStyle=s;ctx.lineWidth=w;ctx.stroke()}}
function rect(x,y,w,h,f,s,z=1){if(f){ctx.fillStyle=f;ctx.fillRect(x,y,w,h)}if(s&&z>0){ctx.strokeStyle=s;ctx.lineWidth=z;ctx.strokeRect(x,y,w,h)}}
function rr(x,y,w,h,r,f,s,z=1){ctx.beginPath();ctx.roundRect(x,y,w,h,r);shape(f,s,z)}
function ell(x,y,rx,ry,f,s,w=1,rot=0){if(rx<=0||ry<=0)return;ctx.beginPath();ctx.ellipse(x,y,rx,ry,rot,0,tau);shape(f,s,w)}
function dot(x,y,r,f,s,w=1){ell(x,y,r,r,f,s,w)}
function line(x,y,u,v,c,w=1){if(!c||w<=0)return;ctx.beginPath();ctx.moveTo(x,y);ctx.lineTo(u,v);ctx.strokeStyle=c;ctx.lineWidth=w;ctx.stroke()}
function path(pts,closed=true){
 ctx.beginPath()
 if(typeof pts[0]==='number'){ctx.moveTo(pts[0],pts[1]);for(let i=2;i<pts.length;i+=2)ctx.lineTo(pts[i],pts[i+1])}
 else if(pts.length>0){ctx.moveTo(...pts[0]);for(let i=1;i<pts.length;i++){let v=pts[i];if(v.length===2)ctx.lineTo(...v);else if(v.length===4)ctx.quadraticCurveTo(...v);else ctx.bezierCurveTo(...v)}}
 if(closed)ctx.closePath()
}
function poly(pts,f,s,w=1){path(pts);shape(f,s,w)}
function lines(pts,s,w=1){path(pts,false);shape(null,s,w)}
function clip(pts){save();path(pts);ctx.clip()}
function vec(d,f,s,w=1){let p=new Path2D(d);if(f){ctx.fillStyle=f;ctx.fill(p)}if(s){ctx.strokeStyle=s;ctx.lineWidth=w;ctx.stroke(p)}}
function glow(x,y,r,color,alpha=.5,stretch=1,mode='screen'){
 if(alpha<=0||r<.1)return
 save();ctx.translate(x,y);ctx.scale(1,stretch);ctx.globalCompositeOperation=mode
 let f=rad(0,0,r,[0,tint(color,alpha)],[.14,tint(color,alpha*.65)],[.48,tint(color,alpha*.18)],[1,tint(color,0)])
 rect(-r,-r,r*2,r*2,f);restore()
}
function lamp(x,y,r,color='#ffa24b',a=.6){
 glow(x,y,r*9,color,.34*a);glow(x,y,r*3.3,color,.7*a,1,'lighter');dot(x,y,r,tint('#fff8d4',min(a*1.5,1)))
}
function glint(x,y,r,c='#ffd8a0',a=.8,rot=0){move(x,y,1,rot);glow(0,0,r,c,a,.027,'lighter');glow(0,0,r*.38,c,a,.09,'lighter');glow(0,0,r*.16,c,a,1,'lighter');restore()}
// A projected local 2D coordinate system on an arbitrary ruled plane. Shape data is
// evaluated before projection. Use this for receding train panels, walls and glazing.
function plane(project){
 let pt=(x,y)=>project(x,y)
 let points=p=>{let q=[];for(let i=0;i<p.length;i+=2){let a=pt(p[i],p[i+1]);q.push(a[0],a[1])}return q}
 function oblong(x,y,w,h,r=0){
   let t=x+w,b=y+h
   if(!r)return points([x,y,t,y,t,b,x,b])
   r=min(r,abs(w)/2,abs(h)/2);let z=.3*r
   return points([x+r,y,t-r,y,t-z,y+z,t,y+r,t,b-r,t-z,b-z,t-r,b,x+r,b,x+z,b-z,x,b-r,x,y+r,x+z,y+z])
 }
 return {pt,points,
 rect:(x,y,w,h,f,s,z,r)=>poly(oblong(x,y,w,h,r),f,s,z),
 line:(x,y,x1,y1,s,z)=>line(...pt(x,y),...pt(x1,y1),s,z),
 lines:(p,s,z)=>lines(points(p),s,z),
 poly:(p,f,s,z)=>poly(points(p),f,s,z),
 grad:(x,y,x2,y2,...s)=>lin(...pt(x,y),...pt(x2,y2),...s),
 clip:(x,y,w,h,r)=>clip(oblong(x,y,w,h,r))}
}
function wire(x,y,x2,y2,sag,c,w=1){lines([[x,y],[(x+x2)*.5,(y+y2)*.5+sag*2,x2,y2]],c,w)}
function dots(seed,n,x,y,ww,hh,size,colors,alpha=1){let r=rng(seed);save();ctx.globalAlpha*=alpha;for(let i=0;i<n;i++)rect(x+r()*ww,y+r()*hh,.4+r()*size,.3+r()*size,choose(r,colors));restore()}
// Photochemical finish. A single bloom pass is reconstructed from highlights
// downsampled at 4, 12 and 36 pixels at 1080p. Noise is stable in film coordinates.
const frame=surface(), out=Buffer.alloc(width*height*4)
const pool=new Map()
function bloom(pixels,core=142){
 const d=max(2,round(width/480)),bw=ceil(width/d),bh=ceil(height/d),n=bw*bh*3
 if(!pool.has(n))pool.set(n,[new Float32Array(n),new Float32Array(n),new Float32Array(n)])
 const [F,G,L]=pool.get(n)
 F.fill(0);L.fill(0)
 const k=1/(d*d*100)
 for(let y=0,j=0;y<height;y++){
  const a=floor(y/d)*bw*3
  for(let x=0;x<width;x++,j+=4){
   let r=pixels[j],g=pixels[j+1],b=pixels[j+2]
   let l=(r*.3+g*.6+b*.1)*.49+max(r,g,b)*.51-core
   if(l>0){let i=a+floor(x/d)*3,m=l*k;F[i]+=r*m;F[i+1]+=g*m;F[i+2]+=b*m}
  }
 }
 function smoothBox(r,weight){
  let f=1/(2*r+1)
  for(let y=0;y<bh;y++)for(let c=0;c<3;c++){
   const i=y*bw*3+c
   let z=F[i]*(r+1)
   for(let x=1;x<=r;x++)z+=F[i+min(x,bw-1)*3]
   for(let x=0;x<bw;x++){G[i+x*3]=z*f;z+=F[i+min(x+r+1,bw-1)*3]-F[i+max(x-r,0)*3]}
  }
  let stride=bw*3
  for(let x=0;x<stride;x++){
   let z=G[x]*(r+1)
   for(let y=1;y<=r;y++)z+=G[x+min(y,bh-1)*stride]
   for(let y=0,i=x;y<bh;y++,i+=stride){F[i]=z*f;L[i]+=z*f*weight;z+=G[x+min(y+r+1,bh-1)*stride]-G[x+max(y-r,0)*stride]}
  }
 }
 smoothBox(1,.28);smoothBox(2,.34);smoothBox(6,.23);smoothBox(13,.15)
 return [L,bw,bh,d]
}
const fine=Float32Array.from({length:65536},()=>rnd(-1,1)+rnd(-1,1))
function finish(i,s){
 const p=frame.data(),[F,bw,bh,d]=bloom(p,s.core||158),gl=s.glow??.29,vg=s.vignette??.27,grain=s.grain??3.35
 for(let y=0,k=0,q=0;y<height;y++){
  let v=max(0,(y+.5)/d-.5),j=floor(v),y0=j*bw*3,y1=min(j+1,bh-1)*bw*3
  let yy=(y/height-.49)**2*2.05
  v-=j
  let seed=(19271*y+7949*i)&65535
  for(let x=0;x<width;x++,k+=4,q+=4){
   let u=max(0,(x+.5)/d-.5),ci=floor(u),x0=ci*3,x1=min(ci+1,bw-1)*3
   u-=ci
   let alpha=i>=47?255:p[k+3]
   out[q+3]=alpha
   if(!alpha){out[q]=0;out[q+1]=0;out[q+2]=0;continue}
   let rr=yy+(x/width-.5)**2*2.45
   let a=1-vg*rr*rr
   let r=fine[(seed+x)&65535]*grain
   for(let c=0;c<3;c++){
    let k0=y0+c,k1=y1+c
    let b=lerp(lerp(F[k0+x0],F[k0+x1],u),lerp(F[k1+x0],F[k1+x1],u),v)*gl
    let l=p[k+c]*255/alpha
    let w=a*(l+b*(1-l/270))+r
    out[q+c]=w>254.5?255:w<.5?0:(w+.5)|0
   }
  }
 }
 let written=0;while(written<out.length)written+=fs.writeSync(1,out,written,out.length-written)
}
let kit={W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get:()=>ctx}
set(frame)
let scene=require('./lisbon.cjs')(kit)
for(let i=first;i<first+count;i++){
 if(!i){
   let n=0
   while(n<out.length)n+=fs.writeSync(1,out,n,out.length-n)
   continue
 }
 set(frame);save();scene.draw(i);restore();finish(i,scene)
}
