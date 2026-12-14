// Jacaranda trees on either pavement. Stems branch into clouds of lilac bells.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K
 function tree(seed){
   let r=rng(seed)
   return paint(()=>{
    move(172,104)
    const dark='#22182a',branch='#493039'
    let bunches=[]
    function limb(x,y,a,len,w,depth){
      let u=x+cos(a)*len,v=y+sin(a)*len
      let m=(x+u)*.5+r(-.114,.114)*len,q=(y+v)*.5
      let nx=-w*sin(a),ny=w*cos(a)
      poly([x-nx,y-ny,m-.83*nx,q-.83*ny,u-.49*nx,v-.49*ny,u+.54*nx,v+.54*ny,m+.89*nx,q+.89*ny,x+nx,y+ny],hgrad(x-w*1.4,x+w,dark,branch,dark))
      lines([x+nx,y+ny,m+.89*nx,q+.89*ny,u+.54*nx,v+.54*ny],'#ec9c506c',w*.15)
      if(depth<=0){bunches.push([u,v,r(28,64)]);return}
      for(let sign of [-1,1]){
       let tilt=a+sign*r(.23,.66)
       limb(u,v,tilt,len*r(.57,.76),w*r(.56,.73),depth-1)
      }
      if(depth===2&&r()>.45)limb(m,q,a+r(-.87,.91),len*.71,w*.35,1)
    }
    poly([[358,875],[385,713,365,641,376,500],[404,501],[384,640,421,734,413,875]],hgrad(357,420,dark,'#49313a','#271f2d'))
    lines([[404,518],[391,654,419,772,413,872]],'#d99658',3.8)
    for(let j=0;j<5;j++){
     limb(391,544+j*31,-2.37+j*.407,r(106,157),r(9,21),4)
    }
    for(let [x,y,w] of bunches){
      let k=clamp(.44+.621*(1-y/604)+r(-.18,.04))
      for(let j=0;j<7;j++){
       let a=r(-PI,PI)
       let u=x+cos(a)*w*.61,v=y+sin(a)*w*.44
       let leaf=choose(r,['#1b3436','#262241','#1b2c3d','#283b33','#2c2742'])
       ell(u,v,w*r(.21,.56),w*r(.16,.41),leaf,null,0,a*.3)
      }
      for(let j=0;j<92;j++){
       let a=r(-PI,PI),l=w*sqrt(r()),u=x+cos(a)*l,v=y+sin(a)*l*.74
       let m=clamp(.8*k+r(-.4,.18)+.39*cos(a+1.01))
       let color=r()<.19?mix('#1a2b38','#a3a86b',m):mix('#362345',choose(r,['#e28bd8','#e391b7','#a783e2','#c3a9ff']),m)
       let grain=r(1.3,7)
       ell(u,v,grain*1.6,grain,color,null,0,a)
       if(m>.5&&r()>.34)dot(u+2.73,v-2.39,grain*.56,choose(r,['#edcfa5','#f6b4a4','#d9abff','#dda8da']))
      }
    }
    restore()
   },1154,984)
 }
 const trees=[tree(166),tree(319)]
 function roadside(cam){
  const {pt,size,retreat}=cam
  for(let [z,x,s,b,d] of [[2584,1280,.91,0,1],[-1360,1416,1.41,1,-1],[-2520,-1068,1.46,0,1],[-3690,1776,1.04,0,-1]]){
   if(z+retreat<307)continue
   let [u,y]=pt(z,x,46),k=size(z)*s
   if(u+k*592<0||u-k*590>1611)continue
   glow(u,y,161*k,'#101726',.64,.27,'source-over')
   move(u,y,k)
   get().scale(d,1)
   get().transform(1,0,.009*sin(cam.f*.046+b*3.57),1,0,0)
   img(trees[b],-563,-977)
   restore()
   ell(u,y,72*k,14*k,'#251f2a76')
   rr(u-64*k,y-64*k,128*k,57*k,6*k,hgrad(u-63*k,u+64*k,'#14202c','#38545a','#182337'),ink,2*k)
   rect(u-71*k,y-64*k,142*k,7*k,'#c68450')
   rect(u-68*k,y-52*k,136*k,5*k,'#0e1f28')
   for(let j=-3;j<=3;j++)line(u+j*16*k,y-49*k,u+j*16*k,y-14*k,'#15212c',4.16*k)
  }
 }
 const ink='#281b26'
 function petals(cam){
   let f=cam.f
   if(f<45)return
   let r=rng(780)
   for(let j=0;j<137;j++){
    let birth=r(31,143),z=r(.27,1.34)
    let x=r(1301,1667),y=r(137,586)
    let a=r(0,tau),speed=r(8,19),k=r(1.21,5.6)
    let t=(f-birth)*z
    if(t<0||t>87)continue
    let u=x-t*speed+51*cos(a+t*.14),v=y+t*6.17+46*sin(t*.14+a)
    let c=j%3?'#e5a1c4':'#b373cf'
    let alpha=sstep(0,6,t)*sstep(87,58,t)*.93*sstep(45,58,f)
    move(u,v,z,a+t*.134)
    ell(0,0,k*1.55,k*(.23+abs(cos(t*.19+a))),tint(c,alpha))
    line(0,0,k*1.45,.36*k,tint('#ffe1b1',.77*alpha),k*.24)
    restore()
   }
 }
 return {roadside,petals}
}
