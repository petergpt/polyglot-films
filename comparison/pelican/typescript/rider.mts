// Pelican Express • a six-second moving miniature
// Run with Node's built-in TypeScript support. Coordinates in metres, Y up, Z near.
import { spawn } from 'node:child_process'
import { once } from 'node:events'
const [shot,W,H,FIRST,COUNT,TOTAL] = process.argv.slice(2).map(Number)
if(shot!==6 || ![W,H,FIRST,COUNT,TOTAL].every(Number.isSafeInteger)||Math.min(W,H,TOTAL)<1||Math.min(FIRST,COUNT)<0||FIRST+COUNT>TOTAL)process.exit(64)
const engine=spawn('./.work/raster',[],{stdio:['pipe','inherit','inherit','pipe']})
const out=engine.stdin!, finished=once(engine,'exit')
const ack=engine.stdio[3]!
const waitRaster=()=>once(ack,'data')
const {cos,sin,tan,sqrt,abs,min,max,pow,exp,floor,ceil,atan2,PI,round}=Math
const TAU=2*PI
const clamp=(t:number,lo=0,hi=1)=>min(hi,max(lo,t))
const mix=(a:number,b:number,t:number)=>a+(b-a)*t
const ease=(u:number)=>clamp(u)*clamp(u)*(3-2*clamp(u))
const smooth=(a:number,b:number,x:number)=>ease((x-a)/(b-a))
const pulse=(x:number,c:number,w:number)=>exp(-((x-c)**2)/(w*w))
const frac=(v:number)=>v-floor(v)
const rand=(n:number)=>frac(sin(n*27.221+16.44)*5649.4623)
type V={x:number,y:number,z:number}
const v=(x:number,y:number,z:number):V=>({x,y,z}),X=v(1,0,0),Y=v(0,1,0),Z=v(0,0,1),O=v(0,0,0)
const add=(a:V,b:V)=>v(a.x+b.x,a.y+b.y,a.z+b.z)
const sub=(a:V,b:V)=>v(a.x-b.x,a.y-b.y,a.z-b.z)
const mul=(a:V,b:number)=>v(a.x*b,a.y*b,a.z*b)
const prod=(a:V,b:V)=>v(a.x*b.x,a.y*b.y,a.z*b.z)
const mv=(a:V,b:V,s:number)=>v(a.x+b.x*s,a.y+b.y*s,a.z+b.z*s)
const cross=(a:V,b:V)=>v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x)
const dot=(a:V,b:V)=>a.x*b.x+a.y*b.y+a.z*b.z
const len=(a:V)=>sqrt(dot(a,a))
const norm=(a:V)=>mul(a,1/(len(a)||1))
const lerp=(a:V,b:V,t:number)=>v(mix(a.x,b.x,t),mix(a.y,b.y,t),mix(a.z,b.z,t))
const C=(n:number)=>v((n>>16)&255,(n>>8)&255,n&255)
const bez=(a:V,b:V,c:V,d:V,t:number)=>lerp(lerp(lerp(a,b,t),lerp(b,c,t),t),lerp(lerp(b,c,t),lerp(c,d,t),t),t)
const roll=(a:V,t:number)=>v(a.x*cos(t)-a.y*sin(t),a.y*cos(t)+a.x*sin(t),a.z)
const pitch=(a:V,t:number)=>v(a.x,a.y*cos(t)-a.z*sin(t),a.y*sin(t)+a.z*cos(t))
const yaw=(a:V,t:number)=>v(a.x*cos(t)+a.z*sin(t),a.y,a.z*cos(t)-a.x*sin(t))
const curve=(p:V[])=> (u:number)=>{
 const k=clamp(u)*(p.length-1),i=min(floor(k),p.length-2),t=k-i
 const a=p[max(0,i-1)],b=p[i],c=p[i+1],d=p[min(p.length-1,i+2)]
 return bez(b,mv(b,sub(c,a),1/6),mv(c,sub(b,d),1/6),c,t)
}
const path=(p:V[],n:number)=>{const f=curve(p);return Array.from({length:n+1},(_,i)=>f(i/n))}
type Material={shine:number,gloss:number,rim:number,bounce:number,metal:number}
const mat=(shine:number,gloss:number,rim:number,bounce=0,metal=0):Material=>({shine,gloss,rim,bounce,metal})
const matte=mat(9,22,17),down=mat(4,12,42,.25),quill=mat(11,35,36,.19),horn=mat(41,38,39,.56),silk=mat(28,20,34,.12),rubber=mat(14,37,14),lacquer=mat(157,62,25,.03,.2),steel=mat(179,29,8,.08,.93),leather=mat(40,32,19),glass=mat(212,86,10,.07,.26),foam=mat(47,22,33,.3)
const light=norm(v(-.785,.518,-.72)),lightX=norm(cross(Y,light)),lightY=cross(light,lightX),fill=norm(v(.50,.86,.58))
const shadowSize=H>1080?2048:1280
let t=0,travel=0,crank=0,wrot=0,gust=0,lift=0,pride=0,shock=0,sway=0
let leanC=1,leanS=0,riding=false
let right=X,up=Y,toward=Z,cam=Z,focal=1,centre=O,azi=0
const speed=2.69,wr=.447,wheelbase=.869,chainCentre=v(-.117,.471,0),radius=.209,chainR=.128,cogR=.0576
const saddle=v(-.369,1.143,0)
function animate(frame:number){
 t=frame*6/TOTAL
 travel=speed*t+.046*sin(3.5*t)-.158*smooth(3.1,4.5,t)
 wrot=-travel/wr-.18
 crank=wrot*cogR/chainR+.33
 gust=smooth(2.94,3.23,t)*(1-smooth(3.75,4.84,t))
 shock=pulse(t,3.295,.234)
 lift=smooth(3.115,3.647,t)*(1-smooth(4.15,4.977,t))
 pride=smooth(4.18,5.28,t)
 sway=.019*sin(crank+.33)+.056*gust*sin(7.32*t-.1)
 const lean=.013*sin(crank-.67)+.042*pulse(t,3.311,.246)-.048*pulse(t,3.802,.332)+.031*pulse(t,4.237,.262)-.018*pulse(t,4.701,.216)
 leanC=cos(lean);leanS=sin(lean)
 const wide=smooth(2.87,3.585,t)*(1-smooth(4.36,5.43,t))
 azi=.246*(1-smooth(-.16,3.92,t))+.24*(1-smooth(4.17,5.937,t))+.023
 const elev=.076+.017*cos(.86*t)+.018*wide
 toward=v(sin(azi)*cos(elev),sin(elev),cos(azi)*cos(elev))
 right=v(cos(azi),0,-sin(azi));up=cross(toward,right)
 centre=v(.087-.13*wide,1.162+.049*pride+.253*wide+.009*sin(3.12*t),0)
 const d=5.31+.60*smooth(0,3,t)+.615*wide
 cam=mv(centre,toward,d)
 focal=H*d/(2.801+.533*wide+.055*pride)
}
let vertices=new Float32Array(13*350000), faces=new Uint32Array(3*580000),nv=0,ni=0
function vert(x:number,y:number,z:number,u:number,l:number,w:number,hi:V,lo:V,a=1){
 const id=nv++,k=id*13
 if(k>=vertices.length){const tmp=new Float32Array(vertices.length*2);tmp.set(vertices);vertices=tmp}
 vertices[k]=x;vertices[k+1]=y;vertices[k+2]=z;vertices[k+3]=u;vertices[k+4]=l;vertices[k+5]=w
 vertices[k+6]=hi.x;vertices[k+7]=hi.y;vertices[k+8]=hi.z
 vertices[k+9]=lo.x;vertices[k+10]=lo.y;vertices[k+11]=lo.z;vertices[k+12]=a
 return id
}
function tri(a:number,b:number,c:number){
 if(ni>=faces.length){const tmp=new Uint32Array(faces.length*2);tmp.set(faces);faces=tmp}
 faces[ni++]=a;faces[ni++]=b;faces[ni++]=c
}
function quad(a:number,b:number,c:number,d:number){tri(a,b,c);tri(a,c,d)}
function world(p:V,hi:V,lo:V=hi,a=1){
 if(riding)p=v(p.x,leanC*p.y-leanS*p.z,leanS*p.y+leanC*p.z)
 const q=sub(p,cam),z=-1/dot(q,toward),r=sub(p,v(0,1.08,0))
 return vert(W*.5+focal*dot(q,right)*z,H*.5-focal*dot(q,up)*z,z,(.5+dot(r,lightX)/4.92)*shadowSize,(.5+dot(r,lightY)/4.92)*shadowSize,dot(light,r),hi,lo,a)
}
function lit(p:V,n:V,c:V,m:Material=matte,a=1){
 if(riding)n=v(n.x,leanC*n.y-leanS*n.z,leanS*n.y+leanC*n.z)
 // Soft skylight, cool stone bounce, copper sunset and a curved chrome reflection.
 const eye=norm(sub(cam,p)),rim=pow(1-clamp(dot(eye,n)),3),sky=n.y*.5+.5
 const key=clamp(dot(n,light)),k=pow(key,.75),f=clamp(dot(n,fill))
 const lv=norm(add(eye,light)),fv=norm(add(eye,fill))
 const warm=clamp(-.773*n.x+.421*n.y+.473*n.z)
 const reflected=2*dot(n,eye)*n.y-eye.y
 const spec=m.shine*(pow(clamp(dot(n,lv)),m.gloss)+.35*pow(clamp(dot(n,fv)),m.gloss*1.5))
 const glint=m.rim*rim*(.42+.53*sky)+23*pow(warm,4)
 let base=.407+.253*sky+.223*f+.064*m.bounce
 const cool=1-sky
 let dark=v(c.x*(base-.063+.083*cool+.198*warm)+glint*.85,c.y*(base+.012+.12*warm)+glint*.65,c.z*(base+.127+.041*cool+.021*warm)+glint*.64)
 if(m===down||m===quill){
  const soft=.072*clamp(n.y+.23)
  dark=add(dark,prod(c,v(soft,soft*.87,soft*.44)))
 }
 if(m===silk||m===lacquer||m===leather){
  const sheen=(m===lacquer?52:m===silk?22:15)*(pulse(reflected,.224,.135)+.48*pulse(reflected,.86,.167))
  dark=add(dark,v(sheen,sheen*.75,sheen*.62))
 }
 if(m.metal){
  const refl=reflected
  const band=.19+.46*smooth(-.09,.24,refl)+.91*pulse(refl,.281,.109)+.52*pulse(refl,-.57,.3)+.42*pulse(refl,.81,.117)
  dark=lerp(dark,add(mul(c,band),v(14*cool,9*sky,19*sky)),m.metal)
 }
 if(m.bounce>.38){
  const lightness=.126+m.bounce*.126
  dark=add(dark,prod(c,v(lightness*1.15,lightness,.125)))
 }
 const s1=k*.562+.098*rim,edge=glint*(.29+1.06*k)
 const bright=v(dark.x+c.x*s1+spec+edge,dark.y+c.y*(s1*.688)+spec*.79+edge*.76,dark.z+c.z*(s1*.3)+spec*.5+edge*.41)
 return world(p,bright,dark,a)
}
function gridFace(start:number,cols:number,rows:number){
 for(let j=0;j<rows;j++)for(let i=0;i<cols;i++){const a=start+j*(cols+1)+i;quad(a,a+1,a+cols+2,a+cols+1)}
}
type Sample=(s:number,q:number)=>V
function surface(cols:number,rows:number,pos:Sample,col:V|Sample,m:Material,outward:V|Sample,closed=false){
 const pts:V[]=[]
 const k=cols+1,start=nv
 for(let j=0;j<=rows;j++)for(let i=0;i<=cols;i++)pts.push(pos(i/cols,j/rows))
 for(let j=0;j<=rows;j++)for(let i=0;i<=cols;i++){
  const u=i/cols,q=j/rows
  const s=j*k+i
  const a=sub(pts[i<cols?s+1:closed?s-cols+1:s],pts[i>0?s-1:closed?s+cols-1:s])
  const b=sub(pts[j<rows?s+k:s],pts[j>0?s-k:s])
  let n=norm(cross(a,b)),d=typeof outward==='function'?outward(u,q):outward
  if(dot(n,d)<0)n=mul(n,-1)
  if(dot(n,n)<.1)n=norm(d)
  lit(pts[s],n,typeof col==='function'?col(u,q):col,m)
 }
 gridFace(start,cols,rows)
}
function oval(p:V,r:V,c:V,m:Material=matte,k=24,j=14,xx=X,yy=Y,zz=Z){
 const start=nv
 for(let a=0;a<=j;a++){
  const angle=PI*(a/j-.5),y=sin(angle),d=cos(angle)
  for(let b=0;b<=k;b++){
   const th=TAU*b/k,x=cos(th)*d,z=sin(th)*d
   const pt=mv(mv(mv(p,xx,x*r.x),yy,y*r.y),zz,z*r.z)
   const n=norm(mv(mv(mul(xx,x/r.x),yy,y/r.y),zz,z/r.z))
   lit(pt,n,c,m)
  }
 }
 gridFace(start,k,j)
}
function ball(p:V,r:number,c:V,m:Material=matte,k=12){oval(p,v(r,r,r),c,m,k,max(5,ceil(k*.625)))}
function tube(pts:V[],r:number|((s:number)=>number),c:V|((s:number,q:number)=>V),m:Material=matte,n=10,cap=false,guide=Z){
 const start=nv,rows=pts.length-1
 let axis=guide
 for(let i=0;i<=rows;i++){
  const u=i/rows,p=pts[i],tangent=norm(sub(pts[min(i+1,rows)],pts[max(0,i-1)]))
  if(abs(dot(axis,tangent))>.995)axis=abs(tangent.y)>.92?X:Y
  const b=norm(cross(tangent,axis));axis=norm(cross(b,tangent))
  const rad=typeof r==='function'?r(u):r
  for(let j=0;j<=n;j++){
   const angle=TAU*j/n,d=add(mul(axis,cos(angle)),mul(b,sin(angle)))
   lit(mv(p,d,rad),d,typeof c==='function'?c(u,j/n):c,m)
  }
 }
 gridFace(start,n,rows)
 if(cap)for(let k=1;k<n-1;k++)for(const offset of [start,start+rows*(n+1)])tri(offset,offset+k,offset+k+1)
}
const bar=(a:V,b:V,r:number,c:V,m:Material=matte,k=12)=>tube([a,lerp(a,b,.5),b],r,c,m,k,true)
const along=(f:(s:number)=>V,n:number)=>Array.from({length:n+1},(_,i)=>f(i/n))
function ring(p:V,r:number,w:number,c:V,m:Material=matte,N=64,n=10,x=X,y=Y,start=0,end=TAU){
 tube(along(u=>mv(mv(p,x,r*cos(mix(start,end,u))),y,r*sin(mix(start,end,u))),N),w,c,m,n,false,norm(cross(x,y)))
}
function box(p:V,r:V,c:V,m:Material=matte,x=X,y=Y,z=Z){
 const axes=[x,y,z],half=[r.x,r.y,r.z]
 for(let k=0;k<3;k++)for(const sign of [-1,1]){
  const a=mul(axes[k],sign),b=mul(axes[(k+1)%3],half[(k+1)%3]),d=mul(axes[(k+2)%3],half[(k+2)%3])
  const mid=mv(p,a,half[k]),id=nv
  for(const i of [-1,1])for(const j of [-1,1])lit(mv(mv(mid,b,i),d,j),a,c,m)
  quad(id,id+1,id+3,id+2)
 }
}
function put(...data:number[]){out.write(Buffer.from(Int32Array.from(data).buffer))}
function floats(...data:number[]){out.write(Buffer.from(Float32Array.from(data).buffer))}
async function layer(aa=2,sm=0,ao=0,blur=0){
 put(2,aa,sm,nv,ni/3);floats(185,ao,345,12*H/1080);put(blur)
 if(!out.write(Buffer.from(vertices.buffer,0,nv*52)))await once(out,'drain')
 if(!out.write(Buffer.from(faces.buffer,0,ni*4)))await once(out,'drain')
 nv=0;ni=0
 await waitRaster()
}

// The coast is a distant miniature. A field of low ribbons builds the wind
// across the water. Their positions are stable in a moving panorama.
let sunX=.148,sunY=.28,horizon=.41,pan=0
function screen(x:number,y:number,z:number,c:V,a=1){return vert(x*W,y*H,z,0,0,0,c,c,a)}
function stroke2(x:number,y:number,q:number,w:number,z:number,r:number,c:V,a=1){
 const dx=(q-x)*W/H,dy=w-y,s=r/(sqrt(dx*dx+dy*dy)||1),xx=-dy*s*H/W,yy=dx*s
 quad(screen(x-xx,y-yy,z,c,a),screen(x+xx,y+yy,z,c,a),screen(q+xx,w+yy,z,c,a),screen(q-xx,w-yy,z,c,a))
}
function disc(x:number,y:number,rx:number,ry:number,z:number,c:V,a=1,f=1,n=24){
 const k=screen(x,y,z,c,a)
 for(let i=0;i<=n;i++){
  screen(x+rx*cos(TAU*i/n),y+ry*sin(TAU*i/n),z,c,a*f)
  if(i>0)tri(k,k+i,k+i+1)
 }
}
function coast(){
 pan=-.008*travel+.075*(azi-.25);sunX=.158+.092*(azi-.18)-.0026*travel
 horizon=.411-.022*sin(1.18+t*.78);sunY=horizon-.108-.009*t/6
 const sky0=C(0x5eb3cb),sky1=C(0xffc289),sky2=C(0xffecbb)
 let start=nv
 for(let j=0;j<=38;j++)for(let i=0;i<=112;i++){
  const x=i/112,y=(horizon+.02)*j/38
  const r=sqrt(((x-sunX)*W/H)**2+((y-sunY)*1.13)**2)
  const col=lerp(lerp(sky0,sky1,smooth(-.098,.319,y)),sky2,smooth(.26,horizon,y))
  const glow=exp(-2.25*r)
  const mist=lerp(col,C(0xffc580),clamp(glow*.73))
  screen(x,y,-20,add(mist,mul(v(62,70,51),exp(-7.8*r))))
 }
 gridFace(start,112,38)
 // Soft chisel-shaped cumulus bands, staggered by altitude.
 for(let i=0;i<33;i++){
  const x=rand(13*i+.3)*1.34-.16+.63*pan+t*.00061
  const y=.042+.343*rand(i+.789),sz=.009+rand(i+12.6)*.052
  const z=-19+i*.041
  for(let j=0;j<8;j++){
   const a=PI*(j+1)/9,f=sin(a)**2
   const xx=x+sz*(j-3.5)*.54,h=sz*(.23+.79*f*rand(31*i+j))
   disc(xx,y-h*.48,sz*(.3+.53*rand(11.5*i+j)),h,z+.001*j,C(0xffb792),.43,.013,18)
   disc(xx,y-h*.52,sz*.43,h*.71,z+.001*j+.0002,C(0xfff2cb),.29,.013,16)
  }
  disc(x,y,sz*3.04,sz*.219,z+.021,C(0xffebcb),.59,0)
 }
 disc(sunX,sunY,.117,.208,-17,C(0xffd384),.55,0,72)
 disc(sunX,sunY,.058,.103,-16,C(0xffecad),1,0,72)
 disc(sunX,sunY,.036,.064,-15,v(277,270,223),1,1,96)
 for(let j=0;j<5;j++){
  const zz=-14+j
  let k=nv
  for(let i=0;i<=430;i++){
   const x=i/430,xx=x-pan*(.55+j*.21)
   const a=sin(xx*17+j*1.5)+.45*sin(xx*41+j)+.15*sin(xx*112+.9*j)+.08*sin(xx*368+j)
   const peak= .051*pulse(xx,.895+.081*j,.092)+.036*pulse(xx,1.12-.123*j,.091)+.162*pulse(xx,1.116,.14)+.101*pulse(xx,-.041-.026*j,.096)
   const high=min(horizon+.003,horizon-(peak*(1.23-.119*j)+(.021-.002*j)*(a+.88)-.019*j))
   const haze=lerp(C(0x87a6bc),C(0xfed0a5),.49*pulse(xx,sunX,.46))
   const base=lerp(haze,C(0x386c7b),.176*j)
   screen(x,high,zz,base);screen(x,horizon+.011,zz,lerp(base,C(0xf7debd),.32))
   if(i)quad(k-2,k-1,k+1,k);k+=2
  }
 }
 // A headland peels away into the haze. Tiny ochre roof planes are
 // grouped in terraces; a slender tower marks the edge of the inlet.
 const terrace=(x:number)=>{
  const a=smooth(.717,.957,x)
  return horizon+.004-a*(.046+.009*sin(56*x)+.009*sin(19*x)+.003*sin(x*112))-.051*smooth(.963,1.12,x)
 }
 let k=nv
 for(let i=0;i<=290;i++){
  const a=.681+i*.48/290,x=a+pan*1.029,y=terrace(a)
  const c=lerp(C(0x526f79),C(0x95958b),.31+.29*sin(64*a)+.104*sin(419*a))
  screen(x,y,-8.43,c);screen(x,horizon+.014,-8.43,C(0x87a9a5))
  if(i)quad(k-2,k-1,k+1,k)
  k+=2
 }
 for(let i=0;i<102;i++){
  const xx=.809+.304*rand(i*17+.312),x=xx+pan*1.029,z=-8.4+i*.0091
  const y=terrace(xx)+.002+.022*rand(i*.837),sz=.0031+.0053*rand(i*8.1)
  if(y>=horizon-.002)continue
  const w=sz*(.46+.54*rand(i+72)),h=sz*.824
  const main=lerp(C(0xd6b78e),C(0xe9d3aa),rand(i*3.918))
  quad(screen(x-w,y,z,main),screen(x,y,z,main),screen(x,y-h,z,main),screen(x-w,y-h,z,main))
  quad(screen(x,y,z,C(0x898779)),screen(x+w*.67,y,z,C(0x919994)),screen(x+w*.67,y-h,z,C(0x938679)),screen(x,y-h,z,C(0xb3a188)))
  tri(screen(x-w*1.35,y-h,z+.001,C(0xdb9672)),screen(x-.31*w,y-h*1.71,z+.001,C(0xffb177)),screen(x+w*.87,y-h,z+.001,C(0xbe755b)))
  if(i%3===1)disc(x+w*1.2,y-h*.67,w*.25,h*1.46,z+.002,C(0x4b7178),.82,.86,10)
 }
 start=nv
 for(let j=0;j<=90;j++)for(let i=0;i<=96;i++){
  const q=j/90,x=i/96,y=horizon+.66*q
  const x1=x-pan*(.8+q*9),y1=q*1.7+5
  const r=sin(x1*26+q*182-t*1.95)+.51*sin(x1*53-q*79+t*2.2)+.27*sin(x1*127+q*272)
  const sun=exp(-((x-sunX)**2)/(.0021+.031*q))
  const a=lerp(C(0x79bbcb),C(0x047b85),smooth(0,.4,q))
  const base=lerp(a,C(0x114c68),smooth(.32,.88,q))
  const col=lerp(base,C(0xffd389),(.69-.73*q)*sun+.155*pulse(x,sunX,.43))
  screen(x,y,-7,add(col,mul(v(9,11,10),r)))
 }
 gridFace(start,96,90)
 for(let i=0;i<5160;i++){
  const q=rand(i+.54)**1.55*.856,x=frac(rand(i+.93)+pan*(.87+q*2.7)) *1.16-.08
  const y=horizon+.59*q+.0024*sin(i+3.6*t),s=.001+.012*q
  const u=(x-sunX)/(.048+.17*q),reflect=exp(-u*u)
  const k=.5+.5*sin(5.1*t+i*6.11+q*9)
  const bright=reflect*(.039+.98*k*k)
  const c=lerp(i%3?C(0xb9ede4):C(0x17637e),v(302,275,194),clamp(bright*1.95))
  const w=(.21+1.31*rand(i*7.1))*s
  disc(x,y,w,(.00069+.0021*q)*(.51+bright*1.7),-6.9+i*.00046,c,.18+.69*bright,.24,6)
  if(bright>.588){
   const r=.00136+.0025*rand(i*4.12)+.01*q
   disc(x,y,r*.564,r,-4.47+i*.00022,v(360,324,236),.73*bright,.44,16)
   disc(x,y,r*1.53,r*2.681,-4.462+i*.00022,C(0xffe9a7),.41*bright,0,20)
  }
 }
 for(const [x0,y0,h] of [[.92,.099,.094],[.841,.04,.043],[.097,.062,.059],[.133,.077,.039]]){
  const x=x0+pan*1.062,y=horizon+y0+.0015*sin(t*3+x0*15),z=-2.9+x0
  const s=h*H/W
  disc(x,y+.005,s*.51,.0024,z,C(0xffd389),.58,0)
  for(let i=1;i<13;i++){
   const f=i/13
   const rx=x+s*(.11*sin(32*f+4*t)-.16*f),ry=y+h*.59*f
   disc(rx,ry,s*(.28+.13*sin(i*25+t)),.0012+.001*rand(i),z+.0006*i,i%3?C(0xffda9c):C(0x724855),.38*(1-f),.093,6)
  }
  stroke2(x,y,x+s*.07,y-h,z+.011,.00077,C(0x7d7370))
  tri(screen(x-s*.376,y-h*.108,z+.016,C(0xf0b683)),screen(x+s*.057,y-h*.912,z+.016,C(0xfff5d9)),screen(x-s*.007,y-h*.102,z+.016,C(0xffe8b5)))
  tri(screen(x+s*.09,y-h*.145,z+.017,C(0xe8af74)),screen(x+s*.094,y-h*.775,z+.017,C(0xffe9ba)),screen(x+s*.32,y-h*.18,z+.017,C(0xfce2c1)))
  stroke2(x-s*.354,y-h*.038,x+s*.35,y-h*.048,z+.022,h*.034,C(0x734950))
 }
 // A handful of very distant swifts.
 for(let i=0;i<8;i++){
  const x=.753+.028*i+.044*rand(i)+pan*.33-.008*t,y=.133-.055*rand(2*i)+.023*sin(i+1.6*t)
  const f=.0031+.0021*rand(i+.83),yy=y+f*1.14*sin(7.26*t+i)
  for(const a of [-1,1]){
   stroke2(x,y,x+a*f*.55,yy-.002,-1.25,.00091,C(0x635d62),.75)
   stroke2(x+a*f*.55,yy-.002,x+a*f,yy,-1.24,.00053,C(0x635d62),.7)
  }
 }
}
// Shoreline coping and promenade. The ground is constructed in world space,
// so contact follows the same distance integral as the crank and rims.
function paving(){
 const x0=-5.31-travel%1.14
 for(let i=0;i<11;i++){
  const x=x0+i*1.14
  const c=lerp(C(0xd09873),C(0xeab58a),rand(i+floor(travel/1.14)))
  box(v(x,.106,-1.275),v(.5693,.232,.155),c)
  box(v(x,.278,-1.255),v(.5696,.034,.184),C(0xa36355))
  box(v(x,.327,-1.234),v(.5696,.019,.205),C(0xfadaad))
  box(v(x,.389,-1.236),v(.5686,.048,.215),C(0xd8a684))
  box(v(x,.440,-1.236),v(.5686,.007,.201),C(0xffdab4))
 }
 const seam=C(0xad7966)
 const start=nv
 for(let j=0;j<=22;j++)for(let i=0;i<=53;i++)lit(v(-7+i*.22,-.003,-1.96+j*.183),Y,seam)
 gridFace(start,53,22)
 const l=.803,width=.314
 for(let j=0;j<11;j++)for(let i=-8;i<=6;i++){
  const k=i+floor(travel/l),x=i*l-(travel%l)+.391*(j%2),z=-1.297+j*width
  const c=lerp(C(0xd59772),C(0xf8d2a3),rand(k*5.43-j*15.7)*.82)
  const start=nv
  for(let a=0;a<=3;a++)for(let b=0;b<=6;b++){
   const p=v(x+b*(l-.0021)/6,.0001,z+a*(width-.002)/3)
   lit(p,Y,mul(c,.972+.04*rand(k*2.161+j*56.2+a*11+b*.839)))
  }
  gridFace(start,6,3)
 }
 for(let i=0;i<1586;i++){
  const x=frac(rand(i*6.47)-travel/8)*8-4,z=-1.044+rand(i*.128+17)*3.37
  const sx=.001+.007*rand(i+.017),sz=.001+.003*rand(i+12.83)
  const c=i%2?C(0xbc8266):C(0xf5cea1)
  tri(lit(v(x-sx,.00047,z-sz),Y,c),lit(v(x+sx,.00047,z),Y,c),lit(v(x,.00047,z+sz),Y,c))
 }
 for(const [x,z,w,d,a] of [[0,0,1.62,.465,.25],[-wheelbase,0,.254,.095,.69],[wheelbase,0,.254,.095,.69]]){
  const start=nv
  for(let j=0;j<=8;j++)for(let i=0;i<=60;i++){
   const r=j/8,u=TAU*i/60
   world(v(x+r*cos(u)*w,.001+(x===0?0:.0007),z+r*sin(u)*d),C(0x704046),C(0x422f36),a*(1-r*r)**2)
  }
  gridFace(start,60,8)
 }
}

const ink=C(0x181b2a),chrome=C(0xc6d4d8),brass=C(0xf4b557),red=C(0xe03123),claret=C(0x8e1a1a)
const tire=C(0x212130),saddleBrown=C(0x803d22),cream=C(0xffe5ad)
const rear=v(-wheelbase,wr,0),front=v(wheelbase,wr,0)
function wheel(p:V,back:boolean){
 const rz=(a:number,r:number,z=0)=>v(p.x+r*cos(a),p.y+r*sin(a),z)
 ring(p,wr-.038,.038,tire,rubber,148,16)
 for(const s of [-1,1]){
  const q=mv(p,Z,.031*s)
  ring(q,wr-.045,.0097,C(0xd79960),rubber,138,8)
  ring(mv(q,Z,.005*s),wr-.041,.005,cream,matte,121,6)
  ring(mv(p,Z,.022*s),wr-.068,.0062,chrome,steel,124,7)
 }
 ring(p,wr-.074,.015,C(0x919eaa),steel,126,10)
 ring(mv(p,Z,.013),wr-.073,.0033,C(0xf3d99d),steel,126,6)
 for(let i=0;i<32;i++){
  const sign=i%2?1:-1,angle=wrot+i*TAU/32+(back?.164:0),a=angle+(i%4>1?1:-1)*1.083
  const spoke=rz(angle,wr-.085,sign*.006)
  bar(spoke,rz(a,.037,sign*.049),.00218,i%2?C(0x5b6772):C(0xa9bbc1),steel,5)
  bar(spoke,rz(angle,wr-.106,sign*.008),.00367,chrome,steel,5)
 }
 bar(rz(.7+wrot,.357),rz(.7+wrot,.322),.005,brass,steel,8)
 bar(mv(p,Z,-.071),mv(p,Z,.071),.025,chrome,steel,18)
 for(const sign of [-1,1]){
  bar(mv(p,Z,.038*sign),mv(p,Z,.052*sign),.042,chrome,steel,20)
  bar(mv(p,Z,.072*sign),mv(p,Z,.086*sign),.0204,brass,steel,6)
  bar(mv(p,Z,.084*sign),mv(p,Z,.091*sign),.0097,ink,steel,8)
 }
 const a0=back?.85:.65,a1=back?3.61:2.45
 const arc=(z:number,r:number)=>along(u=>rz(mix(a0,a1,u),r,z),68)
 tube(arc(0,.479),.016,red,lacquer,12)
 for(const sign of [-1,1]){
  tube(arc(sign*.020,.476),.012,red,lacquer,10)
  tube(arc(sign*.031,.47),.0047,brass,steel,8)
  const start=rz(0,.01,sign*.06),end=rz(back?3.286:.878,.473,sign*.025)
  bar(start,end,.0045,chrome,steel,6)
 }
 if(back){
  oval(rz(3.425,.488),v(.029,.036,.032),brass,steel)
  oval(rz(3.425,.502),v(.024,.03,.031),C(0xf25419),glass)
 }
}
const pedal=(sign:number)=>v(chainCentre.x+sign*radius*cos(crank),chainCentre.y+sign*radius*sin(crank),sign*.214)
function drivetrain(){
 const cc=mv(chainCentre,Z,.124),rr=mv(rear,Z,.124)
 const crankArm=(sign:number)=>{
  const ext=mv(chainCentre,Z,sign*.154),p=pedal(sign)
  const q=mv(p,Z,-.060*sign)
  bar(ext,q,.0145,chrome,steel,12)
  ball(ext,.026,chrome,steel);ball(q,.021,chrome,steel)
  bar(p,q,.013,ink,steel,10)
  box(p,v(.073,.014,.079),ink,rubber)
  for(const r of [-1,1]){
   box(mv(p,X,r*.065),v(.009,.017,.084),chrome,steel)
   for(let k=-2;k<3;k++)box(add(p,v(.026*k,.014,.047*r)),v(.006,.004,.026),ink,rubber)
   box(mv(p,Z,r*.081),v(.049,.009,.004),C(0xffad24),horn)
  }
 }
 for(const [q,r,n,angle] of [[cc,chainR,40,crank],[rr,cogR,18,wrot]] as [V,number,number,number][]){
  ring(q,r-.012,.009,C(0x55616b),steel,66,8)
  ring(mv(q,Z,.005),r-.016,.0048,chrome,steel,58,8)
  for(let i=0;i<n;i++){
   const a=TAU*i/n+angle,e=v(cos(a),sin(a),0)
   box(mv(q,e,r-.005),v(.0086,.006,.005),chrome,steel,e,cross(Z,e),Z)
  }
  for(let i=0;i<5;i++){
   const a=TAU*i/5+angle,b=a+.38
   const pt=add(q,v(.83*r*cos(a),.83*r*sin(a),0))
   tube(path([q,add(q,v(.52*r*cos(b),.52*r*sin(b),0)),pt],8),u=>mix(.018,.008,u),chrome,steel,8)
   ball(mv(pt,Z,.006),.0058,brass,steel,8)
  }
 }
 bar(mv(rear,Z,.049),mv(rear,Z,.137),.024,chrome,steel,10)
 const d=len(sub(cc,rr)),beta=Math.acos((cogR-chainR)/d),phi=atan2(cc.y-rr.y,cc.x-rr.x)
 const run=d*sin(beta),arc=2*beta*chainR,l=run*2+arc+(TAU-2*beta)*cogR
 function point(s:number){
  s=frac(s/l)*l
  const edge=(a:number)=>v(cos(a+phi),sin(a+phi),0)
  if(s<run)return lerp(mv(rr,edge(beta),cogR),mv(cc,edge(beta),chainR),s/run)
  s-=run
  if(s<arc)return mv(cc,edge(beta-s/chainR),chainR)
  s-=arc
  if(s<run)return lerp(mv(cc,edge(-beta),chainR),mv(rr,edge(-beta),cogR),s/run)
  return mv(rr,edge(-beta-(s-run)/cogR),cogR)
 }
 const n=96
 for(let i=0;i<n;i++){
  const s=l*i/n-crank*chainR,p=point(s),b=point(s+l/n)
  bar(p,b,.0077,i%2?ink:C(0x515156),steel,6)
  ball(mv(p,Z,.0056),.0057,i%2?brass:chrome,steel,6)
 }
 crankArm(-1);crankArm(1)
}
function bicycle(){
 wheel(rear,true);wheel(front,false)
 const top=v(-.345,1.011,0),head=v(.62,1.035,0),low=v(.656,.854,0),bb=chainCentre
 for(const [a,b,r] of [[top,head,.0266],[bb,head,.036],[bb,saddle,.03],[low,mv(head,Y,.046),.042]] as [V,V,number][]){
  const d=norm(sub(b,a))
  tube(along(u=>lerp(a,b,u),12),r,red,lacquer,17,true)
  for(const s of [.108,.121,.867]){
   const p=lerp(a,b,s)
   bar(mv(p,d,-.0032),mv(p,d,.0032),r+.0019,brass,steel,14)
  }
 }
 bar(mv(bb,Z,-.138),mv(bb,Z,.138),.047,claret,lacquer,20)
 for(const sign of [-1,1]){
  const q=mv(rear,Z,.066*sign)
  bar(q,mv(top,Z,.017*sign),.0166,red,lacquer,12)
  bar(q,mv(bb,Z,.062*sign),.0185,red,lacquer,12)
  const fork=[add(low,v(-.014,.072,.024*sign)),v(.672,.783,.061*sign),v(.76,.543,.07*sign),mv(front,Z,.066*sign)]
  tube(path(fork,22),s=>mix(.026,.014,s),s=>s<.134?chrome:red,lacquer,13)
 }
 bar(v(.62,.944,-.076),v(.62,.944,.076),.016,chrome,steel,10)
 bar(v(.613,1.018,0),v(.589,1.191,0),.019,chrome,steel,16)
 bar(v(.617,1.031,0),v(.609,1.081,0),.037,brass,steel,16)
 const stem=v(.647,1.238,0)
 tube(path([v(.59,1.152,0),v(.591,1.208,0),stem],15),.024,chrome,steel,16)
 for(const sign of [-1,1]){
  const start=v(.527,1.322,.286*sign),end=v(.383,1.32,.31*sign)
  tube(path([stem,v(.643,1.239,.108*sign),v(.661,1.297,.207*sign),v(.604,1.32,.267*sign),start,end],31),.0167,chrome,steel,13)
  bar(start,end,.029,saddleBrown,leather,16)
  for(let i=0;i<=11;i++){
   const p=lerp(start,end,i/11),d=norm(sub(start,end))
   bar(mv(p,d,-.0019),mv(p,d,.0019),.03,i===0||i===11?brass:C(0xa05d3e),i===0||i===11?steel:leather,12)
  }
  tube(path([start,add(start,v(-.005,-.033,.02*sign)),add(end,v(.014,-.074,.018*sign))],10),.0079,chrome,steel,7)
  tube(path([start,v(.679,1.317,.302*sign),v(.795,1.166,.19*sign),v(.764,1.033,.086*sign),v(.66,.945,.041*sign)],32),.0048,ink,rubber,6)
 }
 const bell=v(.607,1.352,.231)
 bar(mv(bell,Y,-.038),bell,.008,chrome,steel)
 oval(bell,v(.047,.029,.047),brass,steel)
 ball(mv(bell,Y,.03),.0069,chrome,steel)
 // Chrome bullet lamp with a fluted cream lens.
 bar(v(.664,.946,0),v(.788,1.026,0),.011,chrome,steel)
 oval(v(.797,1.038,0),v(.087,.061,.062),claret,lacquer)
 ring(v(.849,1.038,0),.055,.008,brass,steel,32,8,Y,Z)
 oval(v(.849,1.038,0),v(.039,.053,.053),cream,glass)
 // Saddle rails and riveted leather.
 bar(top,saddle,.024,chrome,steel,14)
 bar(mv(top,Y,.004),mv(top,Y,.039),.033,brass,steel,14)
 for(const sign of [-1,1]){
  const wire=along(s=>v(-.471+.034*cos(s*6*TAU),1.049+.073*s,sign*.062+.031*sin(s*6*TAU)),50)
  tube(wire,.0054,chrome,steel,6)
  tube(path([v(-.5,1.116,.076*sign),v(-.362,1.063,.053*sign),v(-.224,1.121,.027*sign)],11),.008,chrome,steel,8)
 }
 oval(saddle,v(.222,.055,.118),saddleBrown,leather,33)
 ring(saddle,.094,.005,brass,steel,36,6,mul(X,2.16),Z)
 drivetrain()
}
function legs(){
 for(const s of [-1,1]){
  const p=pedal(s),a=crank+(s<0?PI:0)
  const ankle=add(p,v(-.074,.076,.023*s)),hip=v(-.242,1.311,.23*s+sway*.35)
  const delta=sub(ankle,hip),l=len(delta)
  const d=norm(v(-delta.y,delta.x,0)),normal=norm(cross(d,delta))
  const thigh=.54,calf=.553,x=(thigh**2-calf**2+l*l)/(2*l)
  const knee=mv(mv(hip,delta,x/l),d,sqrt(max(.001,thigh*thigh-x*x)))
  knee.z=.326*s+.018*sin(a)
  const skin=C(0xf88b29),joint=C(0xfa9c30)
  tube(path([hip,lerp(hip,knee,.67),knee],12),u=>.072-.028*u,joint,horn,15,true)
  tube(path([knee,add(lerp(knee,ankle,.43),v(-.021,.012,0)),ankle],23),u=>.034+.014*exp(-5*u)+.008*exp(-14*(1-u)),skin,horn,15)
  ball(knee,.049,joint,horn,14);ball(ankle,.048,skin,horn,14)
  const fluff=lerp(hip,knee,.298)
  const u=norm(sub(knee,hip)),q=norm(cross(u,Z))
  oval(fluff,v(.128,.264,.113),C(0xfff4e4),down,22,14,q,u,cross(q,u))
  for(let i=0;i<12;i++){
   const f=(i+2)/16,pt=add(lerp(knee,ankle,f),v(-.021*sin(PI*f),.012*sin(PI*f),0))
   const ux=norm(sub(knee,ankle)),uy=norm(cross(ux,Z))
   ring(pt,.034+.014*exp(-5*f)+.008*exp(-14*(1-f)),.0015,C(0xe6781c),horn,12,4,uy,cross(ux,uy))
  }
  // Toes diverge from a broad ankle pad. Skin bows between adjacent toes.
  const tilt=.073*sin(a-.294),toe=(x:number,y:number,z:number)=>add(p,roll(v(x,y,z),tilt))
  oval(toe(.009,.048,.007*s),v(.121,.034,.068),skin,horn,20)
  for(let i=0;i<9;i++){
   const d=mv(mul(q,cos(TAU*i/9)),cross(q,u),sin(TAU*i/9))
   vane(mv(lerp(hip,knee,.238),d,.084),mv(lerp(hip,knee,.477),d,.122),mv(lerp(hip,knee,.693+.08*rand(i)),d,.061),.044,.012,d,C(0xe8e7e8),pearl,27+i)
  }
  const fan=[-.119,-.051,.042,.116]
  const digit=(i:number,u:number)=>{
   const w=fan[i],lng=.202-abs(i-1.5)*.022
   return toe(mix(-.073,lng,u),.034+.024*(1-u)+.013*sin(PI*u)-.008*u**5,mix(.02*s,w,u**1.2))
  }
  for(let i=0;i<4;i++){
   tube(along(a=>digit(i,a),12),a=>mix(.023,.01,a),C(0xff9927),horn,8,true)
   tube([digit(i,1),add(digit(i,1),v(.013,-.005,0)),add(digit(i,1),v(.021,-.017,0))],a=>.009*(1-a)+.0002,C(0x76352a),horn,7)
   if(i<3)surface(5,10,(x,y)=>{
    const m=y*(1-.059*sin(PI*x))
    return mv(lerp(digit(i,m),digit(i+1,m),x),Y,.009*sin(PI*x)*m)
   },C(0xfa8022),horn,Y)
  }
 }
}

// All plumage is solid. A cambered vane has a raised shaft, curled sides and
// a tapered tip. The tangent and the preferred surface normal define its frame.
const pearl=C(0xfff9ea),snow=C(0xfffdf2),peach=C(0xffe4c1),dove=C(0xd9ddea),slate=C(0x21273b),midnight=C(0x16192c)
function vane(start:V,mid:V,end:V,w:number,h:number,normal:V,c0:V,c1:V,seed:number,detail=0){
 const a=nv,steps=detail?26:14,sides=detail?14:10
 const curve=(u:number)=>lerp(lerp(start,mid,u),lerp(mid,end,u),u)
 const shaft:V[]=[]
 const skew=rand(seed+9)*.24-.12
 const rows:{p:V,side:V,up:V,w:number,h:number}[]=[]
 const ridgeLine:V[]=[]
 const shadeBase=detail===2?.924:.95
 for(let j=0;j<=steps;j++){
  const s=j/steps,tan=norm(lerp(sub(mid,start),sub(end,mid),s)),side=norm(cross(tan,normal)),up=cross(side,tan)
  const p=curve(s)
  const shape=.004+.997*pow(max(0,sin(PI*pow(s,1.117+skew))),detail===2?.67:.492)
  const notch=detail===2?.091*pulse(s,.54+.18*rand(seed*.71),.026)+.116*pulse(s,.806+.072*rand(seed*.68),.016):0
  const wid=w*shape
  const depth=h*shape*(1.26-.46*s)
  shaft.push(mv(p,up,depth*1.245))
  if(detail)rows.push({p,side,up,w:wid,h:depth})
  ridgeLine.push(mv(mv(p,up,depth*.81),side,wid*.636))
  for(let i=0;i<=sides;i++){
   const angle=TAU*i/sides,x=sin(angle),y=cos(angle)
   const ridge=.045*exp(-x*x*17)
   const pos=mv(mv(p,side,x*wid*(1+skew*x-notch*max(x,0))),up,depth*(y+.19-x*x*.39+ridge))
   const n=norm(mv(mv(mul(up,y),side,x*(.481+.251*abs(x))),tan,.51*(s-.443)))
   const tone=lerp(c0,c1,smooth(.04,.95,s))
   const barb=sin((detail?64:37)*(s-.12*abs(x))+.74*seed)
   const fibre=shadeBase+.042*(1-abs(x))+.054*abs(y)+.013*barb+.026*sin(13*s+1.3*x+seed)
   lit(pos,n,mul(tone,fibre),quill)
  }
 }
 gridFace(a,sides,steps)
 if(detail){
  const light=detail===2?1.46:.934
  tube(shaft.slice(1,-2),s=>mix(.00221,.00026,s),u=>lerp(mul(c0,1.051),mul(c1,light),u),quill,5)
  // Slender grooves run along each visible primary vane.
  if(detail===2)tube(ridgeLine.slice(3,-3),s=>.0013*sin(PI*s)+.0001,mul(c1,1.12),quill,4)
  // Fine barbs leave the shaft at a shallow angle. They follow the camber
  // of the vane and fade into it before reaching the outermost edge.
  for(let i=0;i<12;i++)for(const dir of [-1,1]){
   const idx=nv,start=.082+.054*i+.017*rand(seed*16.91+i)
   for(let j=0;j<5;j++)for(let k=0;k<2;k++){
    const f=j/4,x=dir*(f*.789+.051)
    const s=start+f*.127+k*.0032*max(.106,sin(PI*f))
    const h=s*steps,b=floor(h),t=h-b
    const loc=(r:typeof rows[number])=>mv(mv(r.p,r.side,x*r.w*(1+skew*x)),r.up,r.h*(sqrt(1-x*x)+.206-x*x*.39+.045*exp(-x*x*17)))
    const pt=lerp(loc(rows[b]),loc(rows[b+1]),t)
    const n=norm(mv(rows[b].up,rows[b].side,x*.67))
    const col=mul(lerp(c0,c1,smooth(.04,.95,s)),detail===2?1.24:.899)
    lit(pt,n,col,quill,.39*sin(PI*f))
   }
   gridFace(idx,1,4)
  }
 }

}
let body=O,head=O,tilt=0,heading=0,bob=0,flutter=0,surprise=0
function pose(){
 bob=.017*sin(2*crank+.5)+.007*sin(crank)
 flutter=gust*(.6*sin(28*t)+.4*sin(19*t))
 body=v(-.025*shock+.017*cos(crank),bob-.035*shock-.006*gust,sway+.015*sin(crank))
 head=add(v(.191+.026*sin(crank+.85)-.134*shock+.085*pride,2.072+.019*cos(crank-.6)-.117*shock+.068*pride,-.027*gust),body)
 tilt=-.034+.026*sin(crank*1.94+.316)+.017*sin(4.02*t)+.163*pride-.099*shock+.059*pulse(t,3.68,.291)
 heading=-.038-.06*sin(t*2.61)-.139*pulse(t,2.965,.361)+.069*pride
 surprise=pulse(t,3.509,.396)
}
const Hdir=(p:V)=>yaw(roll(p,tilt),heading)
const hp=(x:number,y:number,z:number)=>add(head,Hdir(v(x,y,z)))
const cp=(x:number,y:number,z:number)=>add(body,v(x,y,z))
function headOval(x:number,y:number,z:number,r:V,col:V,m:Material=down,k=36,j=22){
 oval(hp(x,y,z),r,col,m,k,j,Hdir(X),Hdir(Y),Hdir(Z))
}
function neck(){
 const centreline=curve([cp(.019,1.404,0),cp(.04,1.598,0),cp(-.004,1.783,0),hp(-.067,-.141,0),hp(-.013,.055,0)])
 const ring=(u:number,s:number)=>{
  const p=centreline(s),a=u*TAU
  const z=(.217+.051*cos(s*5.87)+.031*pulse(s,.745,.137))*(.25+.75*smooth(.0,.38,s))*(1-.641*smooth(.77,.983,s))
  return add(p,v(cos(a)*(z*1.11+.053*(1-s)),0,sin(a)*z))
 }
 surface(46,34,ring,(u,s)=>lerp(dove,snow,.38+.53*s+.068*cos(TAU*u)),down,(u,s)=>sub(ring(u,s),centreline(s)),true)
 // A white ruff around the throat.
 for(let j=0;j<3;j++)for(let i=0;i<17;i++){
  const a=TAU*(i+j*.41)/17,r=v(cos(a),0,sin(a)),e=.60+.13*j
  const p=ring(a/TAU,e),q=ring(a/TAU,e-.16)
  const f=rand(i+j*19.8)
  const end=mv(add(q,v(-.033-.015*gust,-.047-.029*f,0)),r,-.003+f*.011+gust*.014*sin(31*t+i))
  vane(mv(p,r,-.027),mv(lerp(p,q,.608),r,.026),end,.037+.019*f,.014,r,C(0xfcf2df),pearl,i+j*21)
 }
}
function breast(){
 const core=(s:number)=>cp(mix(-1.178,.358,s),1.503+.196*(1-s)**3+.027*s,0)
 const shape=(u:number,s:number)=>{
  const a=u*TAU,f=sin(s*PI)**.546*(.749+.433*s),z=.411*f,y=.406*f
  return add(core(s),v(0,cos(a)*y,sin(a)*z))
 }
 surface(54,43,shape,(u,s)=>lerp(C(0xfffaed),C(0xd1d8e4),(.23-.22*cos(TAU*u))*(1.125-s*.622)),down,(u,s)=>sub(shape(u,s),core(s)),true)
 // Overlapping contour feathers. Slightly different lengths break the silhouette.
 for(let j=0;j<7;j++)for(let i=0;i<22;i++){
  const s=.27+.093*j+rand(i+j*51)*.02,a=(i+.42*(j%2))/22
  const b=TAU*a,d=v(0,cos(b),sin(b)),r=rand(93.2*i+j)
  const p=shape(a,s),q=shape(a,s-.08)
  let tip=shape(a-.002,s-.165-.023*r)
  const ruffle=.009*gust*(1+sin(t*26+i*.78+j*1.85))
  tip=mv(tip,d,-.017+r*.026+ruffle)
  vane(mv(p,d,-.025),mv(q,d,.008+ruffle),tip,.049+r*.03,.017,d,C(0xe1e5ea),snow,i+j*5)
 }
 for(let i=-5;i<=5;i++){
  const r=1-abs(i)*.126
  const tip=cp(-1.274-r*.222,1.738+r*.084+.041*sin(5*t+i*.291)+gust*.11,i*.043)
  vane(cp(-.781,1.595,i*.019),cp(-1.114,1.624,i*.044),tip,.064,.024,Y,pearl,C(0xe9edf2),i,1)
 }
}
function crown(){
 headOval(0,0,0,v(.312,.257,.254),snow,down,78,55)
 // The crest sweeps up in individually timed locks, from warm nape to ivory crown.
 for(let j=0;j<3;j++)for(let i=-4;i<=4;i++){
  const s=i/4,r=rand(i+j*33+.42),h=.22-.047*j-.08*s*s
  const n=norm(Hdir(v(-.43,.76-.088*j,s*.68)))
  const tip=hp(-.282-.142*r-.052*j+.045*s*s,h-.019-.058*j+.057*r+.016*sin(7*t+s+1.5*j)+gust*(.123+.037*sin(t*20+i*.49-j)),s*(.192+.017*r))
  vane(hp(.025,h-.051,s*.145),hp(-.134,h+.061+.022*r,s*.162),tip,.052,.021,n,j?peach:pearl,j===2?C(0xffdfab):snow,i+j*41)
 }
}
function eye(sign:number){
 const blink=max(pulse(t,.84,.057),pulse(t,2.24,.063)*.91,pulse(t,3.204,.097)*1.47,pulse(t,4.474,.062),pulse(t,5.688,.045))
 const lid=clamp(blink),wide=1+.14*surprise+.027*pride
 const n=norm(Hdir(v(.35,.156,sign*.936))),x=norm(cross(Hdir(Y),mul(n,sign))),y=norm(cross(mul(n,sign),x))
 const p=hp(.104,.044,.226*sign)
 const at=(a:number,b:number,d:number)=>mv(mv(mv(p,x,a),y,b),n,d)
 const lens=(a:number,b:number,d:number,r:V,c:V,m:Material=glass,k=24)=>oval(at(a,b,d),r,c,m,k,ceil(k*.72),x,y,n)
 const turquoise=C(0x298492)
 lens(.008,-.011,-.022,v(.123,.103,.042),C(0xf1a23b),horn,36)
 lens(.003,-.003,-.007,v(.103,.091,.033),turquoise,horn,36)
 lens(0,0,.001,v(.084,.084*wide,.031),C(0x1e2539),rubber,32)
 const r=.077*wide
 const ballR=.064
 lens(0,0,.009,v(.077,r*.98,ballR*.81),C(0xfff6d7),horn,42)
 // Curved eyelids run across a real globe. Eye details are evaluated only
 // on the uncovered sector, keeping the pupil attached through a blink.
 const irisX=.017+.005*sin(t*2.3)-.036*pulse(t,3.059,.346)-.011*pulse(t,1.69,.29)
 const irisY=-.003+.006*pride-.013*pulse(t,1.633,.346)+.004*surprise
 const edgeTop=1.081-1.25*lid-.266*pride*(1-lid),edgeLow=-1.049+.87*lid
 const eyePos=(u:number,f:number,d=0)=>{
  const a=(u-.5)*2,h=sqrt(max(.0001,1-a*a)),b=h*f
  return at(.078*a,r*b,.013+(ballR+d)*sqrt(max(0,1-a*a-b*b))+.0007)
 }
 const eyeNorm=(u:number,f:number)=>norm(sub(eyePos(u,f),at(0,0,.013)))
 const globe=(u:number,h:number)=>eyePos(u,mix(max(-1,edgeLow),min(1,edgeTop),h),.002)
 const col=(u:number,q:number)=>{
  const pos=sub(globe(u,q),p),a=dot(x,pos)-irisX,b=dot(y,pos)-irisY,d=sqrt(a*a+b*b)
  const ang=atan2(b,a)
  const ray=.49+.19*sin(31*ang)+.16*sin(59*ang+b*131)+.094*sin(91*ang)
  const c=lerp(C(0x207c85),C(0x0d2034),ray)
  const iris=lerp(c,C(0x93e8db),clamp(-b/.043)*.8)
  let tone=lerp(lerp(C(0x080813),C(0x1f243b),clamp(-b/.04)),iris,smooth(.035,.0369,d))
  tone=lerp(tone,C(0x101522),smooth(.048,.051,d))
  tone=lerp(tone,C(0xfff2ce),smooth(.052,.054,d))
  const l1=sqrt((a+.016)**2+(b-.021)**2),l2=sqrt((a+.026)**2+(b-.004)**2)
  const gl=max(smooth(.012,.010,l1),smooth(.005,.003,l2),.38*pulse(l1,.014,.008),.46*pulse(sqrt((a-.019)**2+(b+.031)**2),.012,.005))
  return lerp(tone,v(357,339,311),gl)
 }
 if(lid<.994)surface(sign>0?128:48,sign>0?112:40,globe,col,mat(16,81,5,.09),(u,q)=>eyeNorm(u,mix(edgeLow,edgeTop,q)))
 for(const upper of [false,true]){
  const f=clamp(upper?edgeTop:edgeLow,-1,1)
  if(abs(f)>.995)continue
  const edge=upper?1:-1
  surface(24,11,(u,q)=>eyePos(u,mix(f,edge,q),.004),upper?C(0xf7cc83):C(0xed9c40),horn,(u,q)=>eyeNorm(u,mix(f,edge,q)))
  tube(along(u=>eyePos(u,f,.005),36),.0047,ink,rubber,6)
 }
 const brow=-.007*pride+.026*surprise-.016*lid+.002*sin(6*t)
 const points=along(u=>at(-.093+.181*u,.065+.024*sin(PI*u)+brow-.01*u+.021*pride*u,.033-.038*(u-.45)**2),21)
 tube(points,u=>.002+.018*sin(PI*u)**.63,C(0xfacd89),down,13)
}
function beak(){
 const gape=.004+.013*pulse(t,1.135,.182)+.091*pulse(t,3.482,.272)+.011*pulse(t,5.17,.197)
 const elastic=.054*shock+.046*sin(12.87*t+.739)*gust+.009*sin(2*crank)
 const x0=.071,l=1.366
 const jaw=(u:number)=>-.057-.161*u+.042*sin(PI*u)+.016*pulse(u,.057,.11)
 const width=(u:number)=>.061+.122*pow(1-u,.74)+.013*sin(PI*u)
 const gap=(u:number)=>gape*(.075+.925*u)+.004
 const top=(u:number,q:number)=>{
  const a=(q-.5)*PI,z=sin(a),d=(.061+.019*sin(PI*u)-.028*u+.039*pulse(u,.128,.136))
  return hp(x0+l*u,jaw(u)+d*(cos(a)**.8+.1*exp(-z*z*77))+.003,z*width(u))
 }
 const pouch=(u:number,q:number)=>{
  const angle=PI*(q-.5),c=cos(angle),s=sin(angle),lip=.233*pow(1-u,1.28)+.167*sin(PI*u)**1.23+.017
  const furrows=.00169*sin(34*angle+.95*sin(PI*u))+.0011*sin(63*angle)
  const depth=(lip+furrows+elastic*sin(PI*u))*(.89+.11*sin(PI*u))
  return hp(x0+l*u,jaw(u)-gap(u)-depth*c**.72,s*(width(u)+(.069+.009*sin(8*t))*c*sin(PI*sqrt(u))-furrows))
 }
 const rind=(u:number,q:number)=>{
  const honey=lerp(C(0xee711d),C(0xffcb44),.49+.31*sin(PI*q)+.196*sin(PI*u)-.22*u)
  const fleck=.993+.013*cos(119*u+3*sin(14*q))+.011*sin(52*q)
  return mul(lerp(honey,C(0xffe7a1),.323*pulse(q,.54,.076)),fleck)
 }
 surface(105,37,(q,u)=>top(u,q),(q,u)=>rind(u,q),horn,(q,u)=>Hdir(v(0,1,(q-.5)*4)))
 const flesh=(q:number,u:number)=>{
  const belly=sin(PI*q),root=1-u
  const warm=lerp(C(0xef522a),C(0xffbd3b),.314+.73*belly*root+.13*root-.165*exp(-24*u))
  const s=sin(34*PI*(q-.5)+.95*sin(PI*u))
  return mul(warm,.992+.022*s+.009*sin(134*u+q*31))
 }
 surface(137,74,(q,u)=>pouch(u,q),flesh,mat(22,29,57,.71),(q,u)=>Hdir(v(0,-1,(q-.5)*4)))
 // Dark oral slit and the pale outer margin of the mandible.
 for(const s of [-1,1]){
  const inside=(u:number,q:number)=>hp(x0+l*u,jaw(u)+.004-q*(gap(u)+.01),s*width(u)*(.931+.047*(1-q)))
  surface(6,34,(q,u)=>inside(u,q),C(0x702222),matte,Hdir(mul(Z,s)))
  const lip=(u:number,offset:number)=>hp(x0+l*u,jaw(u)+offset,width(u)*s)
  tube(along(u=>lip(u,0),43),u=>.0087-.004*u,C(0xaa3b1b),horn,8)
  tube(along(u=>lip(u,.01),43),u=>.0054-.0018*u,C(0xffd666),horn,7)
  tube(along(u=>lip(u,-gap(u)),43),u=>.011-.006*u,C(0xff9f27),horn,8)
  // Radial pleats in the elastic pouch.
  for(let i=0;i<7;i++){
   const s0=.5+s*(.152+i*.044)
   const line=along(a=>{
    const u=.061+a*(.728+i*.027),q=s0+.011*sin(PI*u)*s
    return mv(pouch(u,q),Hdir(v(0,-.76,s)),.0011)
   },23)
   tube(line,u=>.0001+.00133*sin(PI*u),C(0xf99336),horn,5)
  }
  // Small crescent where the mouth curls towards the eye.
  const cheek=path([hp(.052,-.054,.224*s),hp(.08,-.08,.225*s),hp(.165,-.087,.217*s),lip(.118,-.004)],21)
  tube(cheek,u=>.012*sin(PI*u)+.0011,C(0xf69333),horn,9)
  tube(cheek.map(p=>mv(p,Hdir(Y),.0045)),u=>.0048*sin(PI*u)+.0006,C(0xa54425),horn,6)
  const nostril=top(.209,.5+s*.334)
  oval(nostril,v(.038,.006,.007),C(0xaa591d),rubber,14,7,Hdir(X),Hdir(Y),Hdir(Z))
 }
 // Rounded base and bright hooked nail.
 const endX=x0+l-.004,topY=jaw(1)
 const hook=curve([hp(endX-.045,topY+.016,0),hp(endX+.008,topY+.014,0),hp(endX+.043,topY-.015,0),hp(endX+.046,topY-.06,0),hp(endX+.012,topY-.085-gap(1)*.24,0)])
 const shell=(q:number,u:number)=>{
  const a=q*TAU,p=hook(u),tg=norm(sub(hook(u+.003),hook(u-.003))),d=norm(cross(Hdir(Z),tg))
  return mv(mv(p,d,cos(a)*(.027-.024*u)),Hdir(Z),sin(a)*(.064-.059*u))
 }
 surface(25,21,shell,C(0xe95520),horn,(q,u)=>sub(shell(q,u),hook(u)),true)
 headOval(endX,topY-.012-gap(1),0,v(.024,.019,.06),C(0xf68729),horn,22,11)
}
// A bent three-segment wing. Each side has its own response time and
// trajectory. The primaries roll out successively after the wrist rises.
function wing(sign:number){
 const near=sign>0,lag=near?.052:-.016
 const opening=(late:number)=>{
  const k=t-lag-late*.115
  return smooth(3.064,3.644,k)*(1-smooth(4.09+late*.098,4.866+late*.114,k))
 }
 const f=opening(0),spread=opening(.5),fan=opening(1)
 const stroke=(sin((t-3.38)*10+sign*.45)*.119+sin((t-3.08)*17)*.043)*gust
 const wave=(q:number)=>sin(28*t+4*q+sign*.89)*.027*gust
 const anchor=(x:number,y:number,z:number)=>cp(x,y,z*sign)
 const bone=(x:number,y:number,z:number,a:number,b:number,c:number,u:number)=>lerp(anchor(x,y,z),anchor(a,b+stroke*u,c),opening(u*.72))
 const root=anchor(.072,1.589,.243)
 const elbow=bone(-.286,1.581,.373,near?-.199:.264,near?1.914:2.11,.715,.38)
 const wrist=bone(-.764,1.618,.339,near?-.686:.661,near?2.062:2.423,1.296,.74)
 const hand=bone(-1.032,1.664,.257,near?-1.05:1.071,near?2.002:2.619,1.51,.9)
 const spine=curve([root,elbow,wrist,hand])
 const chord=(u:number)=>norm(lerp(Y,near?v(.53*cos(PI*u*.79+.43),.81,-.21):v(-.43,.87,-.085),f))
 const face=(u:number)=>{
  // Turn the wing at the shoulder as the leading edge lifts.
  return norm(lerp(v(.13-.37*u,.034,sign),near?v(.68-.87*u,-.13,.76):v(-.61,.04,-.847),f))
 }
 const visibleFace=(s:number)=>near?face(s):mul(face(s),-1)
 const width=(s:number)=>(.241-.035*spread)*sin(PI*s**.683)**.49+.013
 const cap=(a:number,s:number)=>{
  const p=spine(s),theta=a*TAU,w=width(s)
  return mv(mv(p,chord(s),w*cos(theta)),face(s),w*(.45-.21*f)*sin(theta))
 }
 surface(28,29,cap,(a,q)=>lerp(dove,pearl,.41+.31*cos(TAU*a)+.23*sin(PI*q)),down,(a,s)=>sub(cap(a,s),spine(s)),true)
 // Long primary feathers carried on the hand. The two sides fan at different
 // angles in depth: the far wing catches the sunlight above the bill.
 for(let i=0;i<11;i++){
  const u=i/10,late=.44+.79*(1-u),amount=opening(late)
  const p0=anchor(-.558-u*.179,1.429+.319*u,.278+.031*sin(PI*u))
  const p1=anchor(-1.074+.113*u,1.31+.424*u,.361-.025*u)
  const p2=anchor(-1.137-.413*sin(u*2.09)-.119*u,1.282+.412*u+.024*sin(3*t+i*.4),.162+.111*sin(u*PI))
  const r0=mv(lerp(wrist,hand,.314),chord(.67),mix(-.184,.187,u))
  const theta=mix(-.68,1.241,u)
  const outer=near?anchor(-.907-.806*cos(theta),1.429+1.019*u+.109*sin(u*PI)+stroke+wave(u),1.521+.269*u+.123*sin(PI*u))
                    :anchor(1.282+.839*cos(.16+u*2.13),2.177+.915*u+.086*sin(2.58*u)+.94*stroke+wave(u),1.803+.448*u)
  const guide=near?anchor(-1.24+.304*u,1.64+.798*u+stroke*.85,1.568+.138*u):anchor(1.503-.747*u,2.129+.88*u+stroke*.92,1.729+.25*u)
  const r=lerp(p0,r0,opening(.7)),b=lerp(p1,guide,opening(late*.83)),q=lerp(p2,outer,amount)
  const normal=norm(lerp(v(-.23,.05,1),v(near?-.258:.54,.068,1),amount))
  const col=lerp(slate,midnight,.43+.33*sin(i*3.93))
  vane(r,b,q,.052+.011*amount,.0204,normal,C(0x414b65),col,61+i,2)
 }
 // Secondary flight feathers, with dark undersides below white coverts.
 for(let i=0;i<12;i++){
  const u=(i+.34)/12,j=.119+.601*u
  const root=mv(spine(j),visibleFace(j),.018)
  const handle=anchor(-.39-.532*u,1.292+.254*u,.385-.033*u)
  const end=anchor(-.72-.449*u,1.286+.178*u-.033*sin(PI*u),.264-.033*u)
  const open=near?anchor(-.341-.964*u,1.307+.213*u+.038*sin(PI*u)+stroke*u,.713+u*.859):anchor(.326+1.509*u,1.725+.446*u+stroke*u,.821+.977*u)
  const guide=near?anchor(-.306-.749*u,1.611+.167*u+stroke*u,.846+.712*u):anchor(.249+1.018*u,1.914+.404*u+stroke*u,.788+.761*u)
  const phase=opening(.36+.531*u)
  vane(root,lerp(handle,guide,phase),lerp(end,open,phase),.074+.019*phase,.022,visibleFace(j),dove,i<2?C(0x7f8799):C(0x30384c),31+i,1)
 }
 // White inner primaries cover the bases of the dark hand.
 for(let i=0;i<10;i++){
  const u=i/9,a=opening(.35+.53*u),dir=visibleFace(.667)
  const p=mv(mv(spine(.445),chord(.433),mix(-.126,.196,u)),dir,.037)
  const c=anchor(-.747,1.297+.529*u,.453-.05*u)
  const e=anchor(-.902-.254*u-.048*sin(PI*u),1.334+.394*u,.345-.033*u)
  const target=near?anchor(-1.074+.212*u-.188*sin(PI*u),1.51+.856*u+stroke,.991+.542*u+.089*sin(u*PI)):anchor(1.396-.732*u,2.094+.714*u+stroke,1.516+.286*u)
  const mid=mv(mv(lerp(wrist,target,.453),chord(.634),.14*(u-.5)),dir,.066)
  vane(p,lerp(c,mid,a),lerp(e,target,a),.073+.024*a,.026,dir,C(0xc6cfde),i%3?pearl:snow,78+i,1)
 }
 // Three long alula feathers form the small leading edge of the hand.
 for(let i=0;i<4;i++){
  const a=i/3,f=opening(.334+.314*a)
  const d=visibleFace(.621)
  const base=mv(mv(spine(.344+.04*a),chord(.416),.129-.034*a),d,.072)
  const mid=mv(mv(spine(.623),chord(.612),.208-.088*a),d,.103+.036*f)
  const closed=anchor(-.978+.063*a,1.77-.089*a,.36)
  const open=near?anchor(-.993-.168*a,2.324-.197*a+stroke*.944,1.518+.078*a):anchor(.814+.294*a,2.747-.273*a+stroke*.96,1.299+.135*a)
  vane(base,mid,lerp(closed,open,f),.054+.008*a,.02,d,C(0xd7deeb),snow,337+i,1)
 }
 // Down and scalloped coverts, aligned along the lines of tension in flight.
 for(let row=0;row<4;row++)for(let i=0;i<10;i++){
  const u=(i+.36*(row%2))/9.36,a=.029+.121*row+.045*u,b=a+.264+.159*u+.045*sin(PI*u)
  const dir=visibleFace(a),arc=chord(a),noise=rand(row*8.666+i*.83)
  const off=mix(-.74,.88,u)
  const pt=(s:number,g:number,d:number)=>mv(mv(spine(s),chord(s),g*width(s)),visibleFace(s),(.491-.16*f)*width(s)*sqrt(clamp(1-g*g))+d)
  const p=pt(a,off*.86,-.006)
  const mid=pt((a+b)/2,off,.052+.019*noise)
  let end=pt(b,off-.091,.011+.024*noise)
  end=mv(end,arc,-.061*(1-u)+f*(-.173*(1-u)+.025*u))
  end=mv(end,dir,flutter*.015+gust*.011*sin(i+t*23))
  vane(p,mid,end,.043+.009*noise+.013*f,.014+.01*noise,dir,C(0xd1dce8),lerp(pearl,snow,noise),i*23+row,row===3?1:0)
 }
}
// Red silk with a pair of narrow ivory stripes at the hems.
function scarf(){
 const collar=(a:number,k:number)=>cp(.02+.249*cos(a),1.809+.046*k-.033*cos(a)+.011*sin(2*a+k),(.232+.018*k)*sin(a))
 for(let k=0;k<2;k++){
  tube(along(u=>collar(u*TAU,k),82),u=>.041+.004*sin(u*TAU*5),k?red:C(0xb9201c),silk,12,false,Y)
 }
 for(const k of [0,1]){
  const p=(q:number,u:number)=>{
   const wave=sin(8.14*u-6.1*t+k*1.91)
   const h=1.858+(.218-.094*k)*sin(PI*.677*u)+(.009+.044*u)*wave+.013*sin(4*u-5*t)+gust*.151*u
   const z=.294+.061*k+.069*sin(u*4+t*4)*u+.019*wave+.043*(q-.5)*sin(8*u-4*t)
   return cp(-.151-(k?.872:.744)*u,h+(q-.5)*(.068+.031*sin(PI*u)),z)
  }
  surface(9,56,p,(q,u)=>u>.902&&u<.93||u>.955&&u<.977?cream:lerp(claret,red,.53+.42*sin(q*PI)),silk,Z)
  for(const q of [0,1]) tube(along(u=>p(q,u),52),.0027,C(0xee4127),silk,5)
 }
 oval(cp(-.143,1.842,.28),v(.087,.062,.077),red,silk)
}
function bird(){
 pose();breast();neck();crown();beak();eye(-1);eye(1);wing(-1);wing(1);scarf()
}

// Impact at the sea wall. The thin windward edge rolls over and separates
// into a train of ballistic pearls. The spray is a separate focal plane.
function breaker(){
 if(t<2.52||t>4.58)return
 const dt=t-3,origin=-1.107-(travel-(speed*3+.046*sin(10.5)))
 const swell=smooth(2.632,2.993,t)*(1-smooth(3.226,3.819,t))
 const burst=smooth(2.892,3.161,t)*(1-smooth(3.306,3.8,t))
 const glimmer=(p:V,r:number,a:number)=>{
  const q=mv(p,toward,.01),k=world(q,v(303,273,211),v(303,273,211),a)
  for(let j=0;j<=12;j++){
   const xy=mv(mv(q,right,r*cos(j*TAU/12)),up,r*sin(j*TAU/12))
   world(xy,v(268,240,182),v(268,240,182),0)
   if(j)tri(k,k+j,k+j+1)
  }
 }
 // A refracted strip of water and a sunlit rim on each moving droplet.
 const pearl=(p:V,r:number,axis:V,stretch:number,seed:number,opacity:number)=>{
  if(p.y<.397||r<.00026)return
  const u=norm(cross(axis,toward)),v1=norm(cross(u,axis))
  const base=nv
  const pale=lerp(C(0x7cc9d3),C(0xf5ffed),.23+.68*seed)
  const n=r>.02?10:6,m=r>.02?6:4
  for(let j=0;j<=m;j++)for(let i=0;i<=n;i++){
   const a=TAU*i/n,b=PI*(j/m-.5)
   const d=mv(mul(u,cos(a)),v1,sin(a)),dir=mv(mul(axis,sin(b)),d,cos(b))
   const q=mv(mv(p,axis,sin(b)*stretch*r),d,cos(b)*r)
   const cap=clamp(.92*dir.y-.33*dir.x+.26*dir.z)
   const rim=pow(1-abs(dot(dir,toward)),1.96)
   const col=lerp(pale,v(327,308,226),clamp(.82*cap**3+.374*rim+.114))
   world(q,col,col,opacity*(.818+.181*rim))
  }
  gridFace(base,n,m)
 }
 const ribbon=(k:number)=>{
  const base=origin+.269*k
  const wave=(u:number,q:number)=>{
   const h=sin(PI*u)**.888,main=pulse(u,.493+.05*k,.224)
   const texture=.19*sin(24*u+2*k+4*t)+.073*sin(69*u-k)+.042*sin(136*u+t*3)
   const height=h*(.631*swell+(.632+.069*k)*burst*main)*(1+texture)
   const x=base+(u-.5)*(2.612+.207*burst)+.17*sin(PI*q+.73*k)+.066*sin(23*u)*q+.211*q*(u-.5)
   const y=.243+height*(q+.22*sin(PI*q))+.025*swell*sin(54*u-11*t)*q
   const z=-1.578+.3*k-(1-q)**2*.79+.143*q*q+.058*sin(27*u)*q*q+.052*burst*sin(27*u+8*q)
   return v(x,y,z)
  }
  const start=nv
  for(let j=0;j<=33;j++)for(let i=0;i<=185;i++){
   const u=i/185,q=j/33,pt=wave(u,q)
   const channel=sin(102*u-6*q+.59*sin(8*q-46*u))
   const ripple=.042*sin(73*u+7*q)+.066*sin(157*u+3*q+3.6*t)+.046*sin(39*u+7*q)+.024*sin(77*q+21*u)
   const froth=smooth(.676,.966,q+ripple)+.33*channel**10*smooth(.23,.94,q)
   const haze=lerp(C(0x10778b),C(0x65c8c6),smooth(.16,.81,q+.472*ripple))
   const col=lerp(haze,v(242,253,222),clamp(froth+.14*channel))
   world(pt,col,col,.941*smooth(.11,.316,q)*swell)
  }
  gridFace(start,185,33)
  for(let i=0;i<311;i++){
   const u=rand(i*1.397+k*48.6),q=.886+.14*rand(i*1.123+k)
   const p=wave(u,q),r=(.009+.043*rand(i*16.1+k))*swell
   const point=add(p,v(0,r*(rand(i+.3)-.38),.011))
   pearl(point,r,Y,.789,rand(93*i+k*.158),.84)
  }
 }
 if(swell>.003){ribbon(-1);ribbon(0)}
 // The lip fragments into curled sheets, with a different launch time,
 // stretch, height and direction for each jet.
 if(dt>-.107&&dt<.862)for(let j=0;j<13;j++){
  const seed=(i:number)=>rand(j*28.7+i*91.3),d=(j+.23)/13
  const age=dt+.093-.119*seed(4)
  const open=smooth(0,.216,age)*(1-smooth(.388,.787,age))
  if(open<.001)continue
  const h=(.663+.923*seed(1)+.118*seed(7))*sin(PI*d)**.537*open
  const bend=(d-.56)*1.59+.239*(seed(3)-.5)
  const jet=(u:number,x:number)=>{
   const splinter=.47*sin(22*u+j+2*x)+.29*sin(49*u+5*x+12*t)
   const wid=(.122-.109*u)*(.69+seed(9))*(1+.244*splinter)
   const a=(u-.5)*1.37,rt=.81+.22*u
   const px=origin+1.167*(d-.52)+h*(bend*u*rt-.198*u*u)+x*wid+.039*splinter*u
   const py=.421+h*(u+.128*sin(PI*u)+.026*x*sin(24*u+4*j))
   const pz=-1.393+.214*seed(0)+.34*u*u+wid*(1-x*x)+.022*sin(17*u+4*d)
   return v(px,py,pz)
  }
  let start=nv
  for(let i=0;i<=24;i++)for(let k=0;k<=9;k++){
   const u=i/24,x=k/4.5-1
   const stripe=.137*sin(8*x+11*u+j)+.103*sin(27*x-8*u-j)
   const pearly=clamp(.069+.66*u+.43*x*x+stripe)
   const col=lerp(C(0x58bebf),v(245,255,220),pearly)
   world(jet(u,x),col,col,.92*smooth(.02,.254,u)*(1-smooth(.73,1,u))*(1-.46*abs(x)))
  }
  gridFace(start,9,24)
  for(let i=0;i<31;i++){
   const a=.187+.883*seed(i*42.113),x=seed(i*6.34)*2-1
   const p=jet(a,x)
   const tip=mv(p,Z,.036)
   const r=(.005+.016*seed(i*19.25))*open
   pearl(tip,r,norm(v(bend,1,.164)),1.03+seed(.61+i)*1.218,.54+.36*seed(i+.34),.67)
   if(i%4===1)glimmer(tip,r*3.9,.19)
  }
 }
 for(let i=0;i<911;i++){
  const seed=(k:number)=>rand(i*7.7981+k*1.761)
  const delay=-.121+.297*seed(0),age=dt-delay
  if(age<0)continue
  const vy=2.416+4.816*seed(1),vx=-.921+4.963*(seed(2)-.5)
  const y=.48+age*(vy-7.28*age)+.197*seed(3)
  if(y<.439)continue
  const x=origin-1.031+1.861*seed(4)+vx*age,z=-1.66+.569*seed(5)+age*1.477*seed(6)
  const p=v(x,y,z),size=(.0024+.015*seed(7)**2)*smooth(0,.044,age)
  const vel=v(vx,vy-age*14.56,.67),dir=norm(vel)
  pearl(p,size,dir,1+.107*len(vel),.341+.628*seed(8),.91)
  if(i%6===0)glimmer(mv(p,toward,size),.023+.047*seed(8),.51)
 }
}
async function draw(frame:number){
 animate(frame)
 put(1,W,H)
 coast()
 await layer(1,0,0,round(H*.00136))
 if(t>2.57&&t<4.57){breaker();await layer(2)}
 paving();riding=true;bicycle();legs();bird();riding=false
 await layer(2,shadowSize,.26)
 put(3);floats(1.012,204,.164,round(H*.018),.367,2.8)
 await waitRaster()
}
for(let k=0;k<COUNT;k++)await draw(FIRST+k)
out.end()
const [code]=await finished
if(code!==0)process.exit(1)
