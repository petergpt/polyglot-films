'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K
 const {sky,ridge,sun,city,flock}=require('./air.cjs')(K)
 const bright=976
 function town(r,x0,x1,y0,height,z){
   for(let x=x0;x<x1;){
    let w=r(15,54)*z
    let y=y0-height(x)+r(-26,29)*z
    let shade=choose(r,['#924638','#ac664c','#ba804b','#6e5250','#5f5d68'])
    let clay=choose(r,['#ba4224','#dc6732','#ae4527','#77352c'])
    let face=x<870?shade:mix(shade,'#ffe2a2',r(.23,.83))
    rect(x,y,w,98*z,face)
    rect(x+w*.68,y,w*.32,96*z,x<870?'#f1b868':'#674149')
    poly([x-3*z,y,x+w*.27,y-11*z,x+w*.79,y-11*z,x+w+3*z,y],clay)
    line(x,y,x+w,y,'#ffb16e',1.07*z)
    if(r()<.56)rect(x+5*z,y-16*z,3*z,11*z,shade)
    for(let v=0;v<5;v++){
      for(let u=x+4*z;u<x+w-4*z;u+=9*z){
       let h=y+4*z+v*13*z
       rect(u,h,4*z,6*z,r()<.26?'#f7d891':'#51363e')
       line(u-z,h+7*z,u+4*z,h+7*z,'#e5ad77',z)
      }
    }
    x+=w*.983
   }
 }
 function bridge(){
   const y=272,red='#a8553e'
   for(let x=431;x<1660;x+=32){
     line(x,y,x+16,y+5,red,1.32);line(x+16,y+5,x+32,y,red,1.26)
   }
   rect(437,y,1310,1.72,red)
   rect(437,y+5,1310,2.11,red)
   for(let x of [750,1194]){
    for(let d of [-1,1]){
      poly([x+9*d,174,x+13*d,174,x+18*d,294,x+10*d,294],red)
      rect(x+11*d,176,1.43,112,'#fdba72')
    }
    for(let j=0;j<6;j++){
     let h=177+15*j
     line(x-9,h,x+9,h,red,2)
     line(x-9,h,x+9,h+14,red,1.52)
     line(x+9,h,x-9,h+14,red,1.52)
    }
    rect(x-19,291,38,5,red)
   }
   for(let x of [306,750,1194]){
     lines([[x,178],[x+222,342,x+444,178]],red,1.98)
     for(let i=1;i<43;i++){
       let t=i/43
       line(x+444*t,178+328*t*(1-t),x+444*t,272,red,.72)
     }
   }
 }
 const shore=paint(()=>{
   sky({seed:789,sky:['#145975','#659fa2','#eaba80','#ffd193'],sun:[bright,137,327,'#ffac48',.81],horizon:293,cloud:.458,cloudTop:'#435272',cloudBase:'#e48960',rim:'#ffe88a',slope:.037,stretch:.82,scale:1.32,roll:.116,exposure:.89,thick:.167,spec:1.26,glaze:.041})
   sun(bright,139,49,'#fffde3','#ff9831')
   ridge(144,243,39,422,'#a06b62')
   ridge(290,258,21,260,'#705763')
   city({seed:563,base:277,bottom:301,h:22,w:12,step:2.9,dark:'#73505a',light:'#b9714a',lit:.077,glass:.12})
   rect(0,281,W,270,vgrad(281,523,'#de9e69','#62939b','#246077','#124361'))
   let r=rng(611)
   for(let i=0;i<3754;i++){
    let x=r(-12,1620),y=r(283,535)
    let c=choose(r,['#fff0af','#f6a249','#557799','#193745'])
    rect(x,y,r(1,26),r(.18,1.66),tint(c,r(.03,.42)))
   }
   glow(bright,285,392,'#ffac45',.29,.61,'lighter')
   bridge()
   glow(bright,158,536,'#ff982b',.31,.87,'lighter')
   glow(bright,138,316,'#ffbf42',.32,.74)
   for(let j=0;j<6;j++){
     town(r,-63,551+42*j,362+j*32,x=>max(0,(468-x)*.351),.513+j*.16)
     town(r,1321-j*38,1658,373+j*32,x=>max(0,(x-1291)*.266),.5+j*.18)
   }
   glow(990,399,563,'#ffb454',.21,.48)
 })
 const quays=paint(()=>{
   let r=rng(446)
   // Low mooring wall and a rising bank of terracotta roofs at the river.
   rect(490,411,963,97,'#bc7146')
   for(let i=0;i<4;i++){
    town(r,312,1513,429+26*i,x=>12+46*exp(-(((x-1194)/151)**2))
      +20*exp(-(((x-770)/116)**2)),.57+.21*i)
   }
   // Two bell towers on the quay.
   function bell(x,y,s){
    move(x,y,s)
    rect(-21,-3,42,98,'#e8b675')
    rect(-21,-3,12,98,'#894933')
    rect(-25,-7,50,9,'#a05134')
    for(let u of [-18,17])rect(u-2,-31,5,31,'#e3ba7c')
    rect(-12,-31,24,26,'#814536')
    ell(0,-26,9,12,'#5c3832')
    poly([-8,-9,-5,-20,5,-20,8,-9],'#cd874a')
    rect(-25,-39,50,9,'#a45533')
    poly([[-18,-39],[-21,-55,-3,-59,0,-78],[6,-55,20,-56,18,-39]],'#376068')
    rect(-17,-43,36,4,'#d9994e')
    line(0,-87,0,-66,'#86553b',1.4)
    line(-6,-82,6,-82,'#86553b',1.42)
    for(let k=0;k<3;k++)rect(-4,12+k*16,12,9,'#995431')
    restore()
   }
   rect(1108,371,76,64,'#e7ad67')
   poly([1103,373,1146,346,1189,373],'#af4527')
   dot(1146,383,5,'#7c4435')
   bell(1107,369,.727)
   bell(1186,369,.727)
   glow(1051,424,341,'#ff983d',.39,.26)
 })
 function harbour(cam){
  let {f,horizon}=cam
  let drift=-cam.xx*.041-36
  move(drift,horizon-300,1.064)
  img(shore)
  let r=rng(5174)
  for(let i=0;i<938;i++){
    let y=r(285,449),x=bright+r(-1,1)*r(1,243),k=.45+.44*sin(i*.77+f*.106)
    rect(x,y,k*r(1,24)+.31,.43+k*1.39,tint('#ffe397',k))
    if(i%43===0)glint(x,y,24,'#ffe8a6',k)
  }
  for(let i=0;i<15;i++){
    let z=r(.34,1.51),x=r(615,1188)+f*z*.32,y=r(308,381)+.51*cos(i+f*.076)
    move(x,y,z)
    line(-4,2,-43,3,'#ffc568',1.14)
    poly([-13,-1,14,-1,9,3,-8,3],i%2?'#693f43':'#eac98b')
    line(0,-2,0,-29,'#714348',1.06)
    poly([-1,-28,-1,-4,-11,-5],'#fae5b4')
    poly([1,-24,9,-5,1,-4],i%3?'#fff4cd':'#b84a2d')
    restore()
  }
  flock(411,16,637,109,199,61,9.9,f/144,'#513a40',1,529)
  restore()
  img(quays,-cam.xx*.079-21,horizon-288,1.034)
 }
 return {harbour}
}
