// Approximate a sky reflection in a rippled horizontal plane, sampling the
// current painting itself so the lights and their moving glints stay together.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 function water(t,level,opts={}){
   let {tintColor='#103b4a',tintNear='#0a1421',wave=1,speed=1,spread=1,lit=1,shore=.13,near=.63,refraction=1,foam=0,phase=0,splash=0,rain=0,scale=1,wind=1}=opts
   let c=get(),start=floor(level*sy),h=height-start
   let image=c.getImageData(0,0,width,start),pixels=image.data
   let reflected=c.createImageData(width,h),dst=reflected.data
   let cc=rgb(tintColor),cb=rgb(tintNear)
   let a=2.6*t*speed+phase
   for(let y=0,q=0;y<h;y++){
    let v=y/sy,n=v/(H-level),r=1-1/(1+v/96)
    let f=1/(.23+n),u=1+(.25+n)*.22,base=1+wave*(5+14*n)*sstep(0,15,v)
    let py=2.42*v*f+a*3,ry=1.67*v*f+a*1.79,cr=lerp(shore,near,n)
    let hue=[lerp(cc[0],cb[0],n),lerp(cc[1],cb[1],n),lerp(cc[2],cb[2],n)]
    for(let x=0;x<width;x++,q+=4){
     let z=(x/sx-800)*scale
     let fine=noise(z*.035*f+a,py*.41-a),high=noise(z*.106*f-a,ry+a)
     let m=noise(z*.012*f+a*.76+fine*.37,ry*.31+fine*.56+high*.2)
     let b=noise(z*.018*f-a*.71,py*.19+high*.5)
     let w=(m-.5)+.47*(fine-.5)+.27*(b-.5)+.18*(high-.5)
     let p=base*w
     let rx=round(x+sx*spread*(p*.89+(b-.5)*base*.72))
     let rY=start-1-(v*refraction+5.2*p+base*(fine-.51)*2.2)*sy
     let y0=clamp(floor(rY),0,start-1)
     let j=(y0*width+clamp(rx,0,width-1))*4
     let k=clamp(y0+1,0,start-1)*width*4+clamp(rx,0,width-1)*4
     let flicker=lit*(1-cr)*(.71+.65*m+high*.18)
     let shine=(w>.39?((w-.39)*77):0)*(1+foam)
     for(let ch=0;ch<3;ch++){
      let raw=lerp(pixels[j+ch],pixels[k+ch],rY-floor(rY))
      dst[q+ch]=raw*flicker+(cr+abs(w)*.53)*hue[ch]+shine
     }
     dst[q+3]=255
    }
   }
   c.putImageData(reflected,0,start)
 }
 function wake(x,y,w,h,rseed,t,c='#d9ffff',a=.62){
   let r=rng(rseed)
   for(let i=0;i<313;i++){
    let q=mod(r()+t*r(.95,2.1),1),m=r(-1,1)
    let xx=x+q*w,yy=y+m*h*(.12+.88*q)+r(-.75,.75)
    let length=r(1,9)*(q+.18)
    line(xx,yy,xx+length,yy+sin(q*52)*.77,tint(c,a*(1-q)*(.23+.56*m*m)),r(.36,1.57))
   }
 }
 return {water,wake}
}
