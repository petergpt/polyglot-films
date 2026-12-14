// Small 2-D drawing vocabulary. Coordinates are in a 1920 × 1080 film gate.
import {createRequire} from "node:module"
const {createCanvas,Path2D}=createRequire(import.meta.url)("@napi-rs/canvas")
export type Ctx=any
export type V=[number,number]
export const {sin,cos,abs,pow,sqrt,floor,ceil,min,max,PI,exp,atan2,hypot}=Math
export const tau=PI*2, sat=(x:number)=>min(1,max(0,x))
export function ease(x:number){x=sat(x);return x*x*(3-2*x)}
export function mix(x:number,y:number,f:number){return x+(y-x)*f}
export function fract(x:number){return x-floor(x)}
export function seed(x:number){
  return ()=>((x=(Math.imul(x,1664525)+1013904223)>>>0)/4294967296)
}
export function hash(n:number){
  let a=Math.imul(n^(n>>>16),0x7feb352d)
  a=Math.imul(a^(a>>>15),0x846ca68b)
  return ((a^(a>>>16))>>>0)/4294967296
}
export function noise(x:number){
  const n=floor(x)
  return mix(hash(n),hash(n+1),ease(x-n))
}
export function layer(w:number,h:number){
  const c=createCanvas(w,h).getContext("2d")
  c.scale(w/1920,h/1080)
  c.lineCap=c.lineJoin="round"
  return c
}
export function finish(c:Ctx,rgb:Uint8Array){
  const p=c.getImageData(0,0,c.canvas.width,c.canvas.height).data
  for(let i=0,j=0;i<p.length;i+=4){
    rgb[j++]=p[i];rgb[j++]=p[i+1];rgb[j++]=p[i+2]
  }
}
export function rgba(r:number,g:number,b:number,a:number=1){
  return "rgba("+Math.round(r)+","+Math.round(g)+","+Math.round(b)+","+sat(a).toFixed(4)+")"
}
export function rect(c:Ctx,x:number,y:number,w:number,h:number,col:any){
  c.fillStyle=col;c.fillRect(x,y,w,h)
}
export function stops(grad:any,cols:any[]){
  cols.forEach((c,i)=>typeof c==="string"?grad.addColorStop(i/(cols.length-1),c):grad.addColorStop(c[0],c[1]))
  return grad
}
export function linear(c:Ctx,x:number,y:number,X:number,Y:number,...cols:any[]){
  return stops(c.createLinearGradient(x,y,X,Y),cols)
}
export function radial(c:Ctx,x:number,y:number,r:number,...cols:any[]){
  return stops(c.createRadialGradient(x,y,0,x,y,r),cols)
}
export function oval(c:Ctx,x:number,y:number,rx:number,ry:number,col:any,a=0,stroke?:any,width=1){
  c.beginPath();c.ellipse(x,y,rx,ry,a,0,tau)
  if(col){c.fillStyle=col;c.fill()}
  if(stroke){c.strokeStyle=stroke;c.lineWidth=width;c.stroke()}
}
export function poly(c:Ctx,points:V[],fill?:any,stroke?:any,width=1,close=true){
  c.beginPath();c.moveTo(...points[0]);for(let i=1;i<points.length;i++)c.lineTo(...points[i])
  if(close)c.closePath()
  if(fill){c.fillStyle=fill;c.fill()}
  if(stroke){c.lineWidth=width;c.strokeStyle=stroke;c.stroke()}
}
export function path(c:Ctx,d:string,fill?:any,stroke?:any,width=1){
  const p=new Path2D(d)
  if(fill){c.fillStyle=fill;c.fill(p)}
  if(stroke){c.lineWidth=width;c.strokeStyle=stroke;c.stroke(p)}
  return p
}
export function line(c:Ctx,a:number,b:number,x:number,y:number,col:any,w=1){
  c.beginPath();c.moveTo(a,b);c.lineTo(x,y);c.strokeStyle=col;c.lineWidth=w;c.stroke()
}
export function glow(c:Ctx,x:number,y:number,r:number,col:string,alpha=1,ry=r){
  c.save();c.translate(x,y);c.scale(1,ry/r);c.globalAlpha*=sat(alpha)
  const grad=radial(c,0,0,r,col,[.23,col+"6a"],[.58,col+"19"],col+"00")
  rect(c,-r,-r,2*r,2*r,grad);c.restore()
}
export function spline(c:Ctx,points:V[],stroke?:any,width=1,fill?:any,closed=false,tension=1){
  c.beginPath();c.moveTo(...points[0])
  const last=points.length-1,k=tension/6
  for(let i=0;i<(closed?last+1:last);i++){
    const a=points[i-1]||points[closed?last:0],b=points[i],d=points[i+1]||points[0],e=points[i+2]||points[closed?(i===last?1:0):last]
    c.bezierCurveTo(b[0]+(d[0]-a[0])*k,b[1]+(d[1]-a[1])*k,d[0]-(e[0]-b[0])*k,d[1]-(e[1]-b[1])*k,...d)
  }
  if(closed)c.closePath()
  if(fill){c.fillStyle=fill;c.fill()}
  if(stroke){c.strokeStyle=stroke;c.lineWidth=width;c.stroke()}
}
// Interpolate a family of non-uniformly timed motion keys. Endpoint tangents
// default to one-sided differences. Values can be vectors of any dimension.
export function keys(t:number,keys:number[][]){
  let i=0
  while(i<keys.length-2&&keys[i+1][0]<t)i++
  const b=keys[i],c=keys[i+1],a=keys[i-1]||b,d=keys[i+2]||c
  const T=c[0]-b[0],f=sat((t-b[0])/T),g=1-f
  const p:number[]=[]
  for(let k=1;k<b.length;k++){
    p.push(mix(b[k],c[k],ease(f))+T*f*g*((c[k]-a[k])/(c[0]-a[0])*g-(d[k]-b[k])/(d[0]-b[0])*f))
  }
  return p
}
