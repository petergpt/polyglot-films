'use strict'
const {camera}=require('./clock.cjs')
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K
 const mail=require('./mail.cjs')(K)
 const {tram,reflected}=require('./tram.cjs')(K,mail)
 const {harbour}=require('./harbour.cjs')(K)
 const bloom=require('./bloom.cjs')(K)
 const rain=require('./rain.cjs')(K)
 const {street}=require('./street.cjs')(K)
 function draw(f){
   let cam=camera(f)
   rect(0,0,W,H,'#152535')
   if(f>=8){harbour(cam);street(cam,rain,reflected);bloom.roadside(cam)}
   tram(cam)
   rain.drizzle(cam)
   bloom.petals(cam)
   if(f>59){
    mail.droplets(cam)
    mail.letter(cam)
   }
 }
 return {draw,glow:.38,core:144,vignette:.31,grain:3.42}
}
