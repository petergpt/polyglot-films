// A tiny depth-buffered triangle painter. Geometry and shading are evaluated
// on a parameter grid; subpixel coverage is resolved when the figure is drawn.
import {type Ctx,layer,max,min,abs,ceil,floor,sqrt,sin,cos,tau,sat,mix} from "./draw.ts"
export type P=[number,number,number]
export const add=(a:P,b:P):P=>[a[0]+b[0],a[1]+b[1],a[2]+b[2]]
export const scale=(a:P,f:number):P=>[a[0]*f,a[1]*f,a[2]*f]
export const at=(a:P,b:P,f:number):P=>[mix(a[0],b[0],f),mix(a[1],b[1],f),mix(a[2],b[2],f)]
const normal=(a:P):P=>scale(a,1/(sqrt(a[0]**2+a[1]**2+a[2]**2)||1))
const cross=(a:P,b:P):P=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
type Material=[number,number,number,number,number]
export const skin:Material=[211,123,81,.23,.16],palm:Material=[229,145,95,.24,.15]
export const scarlet:Material=[183,7,27,.54,.44],red:Material=[154,4,23,.46,.39],wine:Material=[121,3,24,.43,.28]
export const satin:Material=[109,5,26,.45,.22],shade:Material=[66,1,13,.27,.17]
export const gold:Material=[234,146,48,.83,1.14],light:Material=[255,207,109,.83,.95]
export const hair:Material=[35,13,17,.216,.145],brown:Material=[50,14,11,.15,.11]
export const ink:Material=[15,4,9,.09,.11],shadow:Material=[149,52,36,.28,.17],ivory:Material=[244,206,165,.16,.11]
export class Atelier{
  w:number;h:number;z:Float32Array;s:number;canvas:Ctx;image:any;data:Uint8ClampedArray
  constructor(targetWidth:number){
    const scale=max(.47,min(2,targetWidth/960))
    this.w=ceil(1152*scale);this.h=ceil(934*scale);this.s=this.w/1152
    this.z=new Float32Array(this.w*this.h)
    this.canvas=layer(this.w,this.h)
    this.image=this.canvas.createImageData(this.w,this.h)
    this.data=this.image.data
  }
  clear(){this.z.fill(-10000);this.data.fill(0)}
  resolve(c:Ctx){
    this.canvas.save();this.canvas.resetTransform()
    this.canvas.putImageData(this.image,0,0);this.canvas.restore()
    c.drawImage(this.canvas.canvas,384,0,1152,934)
  }
  fill(d:Float32Array,a:number,b:number,c:number){
    const x=d[a],y=d[a+1],ux=d[b]-x,uy=d[b+1]-y,vx=d[c]-x,vy=d[c+1]-y
    const first=max(0,ceil(x+min(0,ux,vx))),last=min(this.w-1,floor(x+max(0,ux,vx)))
    const top=max(0,ceil(y+min(0,uy,vy))),bottom=min(this.h-1,floor(y+max(0,uy,vy)))
    const det=ux*vy-uy*vx
    if(abs(det)<.000001||last<first||bottom<top)return
    const du=vy/det,dv=-uy/det
    for(let j=top;j<=bottom;j++){
      let u=((first-x)*vy-(j-y)*vx)/det,v=((j-y)*ux-(first-x)*uy)/det
      for(let i=first,l=j*this.w+first;i<=last;i++,u+=du,v+=dv,l++){
        if(u<-.00001||v<-.00001||u+v>1.00001)continue
        const q=1-u-v,height=d[a+2]*q+d[b+2]*u+d[c+2]*v
        if(height<=this.z[l])continue
        this.z[l]=height
        const n=l*4
        this.data[n]=d[a+3]*q+d[b+3]*u+d[c+3]*v
        this.data[n+1]=d[a+4]*q+d[b+4]*u+d[c+4]*v
        this.data[n+2]=d[a+5]*q+d[b+5]*u+d[c+5]*v
        this.data[n+3]=255
      }
    }
  }
  mesh(nx:number,ny:number,material:Material,point:(u:number,v:number,i:number,j:number)=>P,
       tint?:(u:number,v:number,i:number,j:number)=>number,loop=true){
    const d=new Float32Array((nx+1)*(ny+1)*9)
    const stride=9*(nx+1)
    for(let j=0,l=0;j<=ny;j++)for(let i=0;i<=nx;i++,l+=9){
      const [x,y,z]=point(i/nx,j/ny,i,j)
      d[l]=(576+x)*this.s-.5;d[l+1]=(y+.207*z)*this.s-.5;d[l+2]=z-.207*y
      d[l+6]=x;d[l+7]=y;d[l+8]=z
    }
    const [cr,cg,cb,rimStrength,specStrength]=material
    for(let j=0,l=0;j<=ny;j++)for(let i=0;i<=nx;i++,l+=9){
      const p=l+6
      const a=i===0?(loop?p+(nx-1)*9:p):p-9,b=i===nx?(loop?p-(nx-1)*9:p):p+9
      const c=j===0?p:p-stride,e=j===ny?p:p+stride
      const ax=d[b]-d[a],ay=d[b+1]-d[a+1],az=d[b+2]-d[a+2]
      const bx=d[e]-d[c],by=d[e+1]-d[c+1],bz=d[e+2]-d[c+2]
      let x=ay*bz-az*by,y=az*bx-ax*bz,z=ax*by-ay*bx
      const m=(z-y*.207<0?-1:1)/(sqrt(x*x+y*y+z*z)||1)
      x*=m;y*=m;z*=m
      const dot=-.65*x-.688*y+.32*z
      const key=max(0,dot),wrap=sat((dot+.55)/1.55),rim=max(0,1-(z-.207*y)*.98)**3
      const spec=max(0,-.38*x-.527*y+.760*z)**(specStrength>.8?35:19)
      const gold=specStrength>.8
      const luma=(.22+.68*wrap+.32*key+.073*x+.065*z)* (tint?tint(i/nx,j/ny,i,j):1)
      const sheen=spec*specStrength*171+rim*rimStrength*112*(.88-.65*x)
      d[l+3]=cr*luma+sheen*.95+3
      d[l+4]=cg*luma+sheen*(gold?.95:.71)+3
      d[l+5]=cb*luma+sheen*(gold?.72:.57)+7+8*max(0,x)
    }
    for(let j=0;j<ny;j++)for(let i=0;i<nx;i++){
      const a=j*stride+i*9,b=a+9,c=a+stride,e=c+9
      this.fill(d,a,b,c);this.fill(d,b,c,e)
    }
  }
  ell(center:P,rx:number,ry:number,rz:number,mat:Material,n=18){
    this.mesh(n,max(6,floor(n*.62)),mat,(u,v)=>{
      const theta=u*tau,beta=(v-.5)*3.1414
      return [center[0]+rx*sin(theta)*cos(beta),center[1]+ry*sin(beta),center[2]+rz*cos(theta)*cos(beta)]
    })
  }
  tube(points:P[],radii:number[],mat:Material,n=16,flat=1){
    const tangent=points.map((_,i)=>normal(add(points[min(points.length-1,i+1)],scale(points[max(0,i-1)],-1))))
    const axis=abs(tangent[0][2])>.91?[1,0,0]:[0,0,1]
    const u:P[]=[],v:P[]=[]
    for(let i=0;i<points.length;i++){
      u.push(normal(cross(tangent[i],i===0?axis as P:v[i-1])))
      v.push(normal(cross(u[i],tangent[i])))
    }
    this.mesh(n,points.length-1,mat,(q,vv,i,j)=>{
      const a=q*tau
      return add(points[j],add(scale(u[j],radii[j]*cos(a)),scale(v[j],flat*radii[j]*sin(a))))
    })
  }
  cord(points:P[],radius:number,mat:Material,n=7){
    this.tube(points,points.map(()=>radius),mat,n)
  }
}
