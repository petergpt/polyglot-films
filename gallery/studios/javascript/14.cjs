// A hillside rail town, a moon, and several hundred paper lanterns.
// The moving flames shine through a sheet painted with plum blossom.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,ridge}=require('./air.cjs')(K)
 const skyArt=paint(()=>{
   sky({seed:806,horizon:571,sky:['#060f2c','#0d2847','#19556b','#b27472'],sun:[544,176,340,'#6d9dc2',.47],cloudTop:'#08102e',cloudBase:'#334059',rim:'#a8a7cb',cloud:.491,scale:1.23,stretch:.83,thick:.16,turbulence:.65,stars:1145})
   let r=rng(621)
   glow(496,142,279,'#ccf0ff',.38,1,'lighter')
   dot(496,142,47,rad(486,112,86,'#fffce8','#ffeccc','#c6cacd'))
   for(let j=0;j<123;j++){
    let a=r(0,tau),d=r(0,41)
    dot(496+cos(a)*d,142+sin(a)*d,r(1,7),tint('#868f99',r(.02,.14)))
   }
   for(let i=0;i<77;i++){
    let x=r(394,568),y=r(161,192)
    ell(x,y,r(9,85),r(.6,2.94),tint('#26526b',r(.014,.08)))
   }
   for(let k=0;k<4;k++){
    let h=ridge(194+k*67,394+k*66,117-k*11,372-k*24,['#26506c','#20435c','#1b3658','#0e2241'][k])
    for(let j=0;j<369;j++){
     let x=r(0,W),y=h(x)+r(0,51)
     poly([x-3,y+4,x,y-r(7,21),x+3,y+4],tint('#163552',.59))
    }
    for(let j=0;j<292;j++){
      let x=r(0,W),b=h(x)
      let y=b+r(29,94)
      let s=1+.43*k
      rect(x,y-3*s,s*6,4*s,'#112035')
      if(r()<.84){rect(x,y-s,2*s,1.76*s,'#ef9c6f');glow(x+2,y,9*s,'#ed6025',.41,1,'lighter')}
    }
    glow(836,449+k*42,702,'#d28a96',.17,.19)
   }
 })
 function temple(x,y,s,n,seed){
   let r=rng(seed)
   move(x,y,s)
   let red='#8a2921',brass='#d49540',wood='#42202a',ink='#0e1322'
   for(let j=0;j<n;j++){
    let z=-j*115,w=214-j*19
    rect(-w*.78,z-99,w*1.56,110,hgrad(-w*.78,w*.78,'#2a1420','#773124','#37152a'))
    for(let i=-4;i<=4;i++){
     let u=i*w*.157
     rect(u-8,z-104,16,108,hgrad(u-8,u+8,wood,red,brass,wood))
     rect(u-11,z-9,22,8,brass)
     if(i<4){
      let ww=w*.157-19
      rect(u+11,z-77,ww,53,'#f17a2f')
      for(let k=0;k<6;k++)rect(u+10,z-76+k*9,ww,2,wood)
      for(let k=0;k<3;k++)rect(u+10+k*ww*.33,z-76,2,53,wood)
      glow(u+16,z-55,41,'#f2611d',.35,1.2,'lighter')
     }
    }
    let front=[[-w-31,z-143],[-w*.86,z-79,-w*.43,z-135,0,z-122],[w*.45,z-134,w*.86,z-81,w+31,z-143],[w+18,z-82,91,z-80,0,z-81],[-91,z-80,-w-18,z-82,-w-31,z-143]]
    poly(front,wood,ink,3)
    lines([[-w-29,z-130],[-w*.85,z-68,-w*.39,z-100,0,z-97],[w*.43,z-98,w*.86,z-68,w+29,z-130]],brass,4)
    poly([[-w-36,z-152],[-w*.64,z-102,-w*.26,z-182,0,z-179],[w*.24,z-183,w*.72,z-102,w+36,z-152],[w*.86,z-59,w*.45,z-129,0,z-119],[-w*.43,z-130,-w*.86,z-61,-w-36,z-152]],vgrad(z-184,z-92,'#0f1c26','#224157','#111a2b'),ink,2.3)
    for(let u=-26;u<=26;u++){
     let a=u/26,v=z-119+14*abs(sin(a*PI))-24*abs(a)**9
     let b=z-177+34*abs(a)
     line(a*w*.71,b,a*(w+27),v,u%2?'#172d39':'#3f5b66',2.76)
     dot(a*(w+27),v,3.63,u%2?'#682821':'#ab5241',ink,.77)
     if(u%3===0)lamp(a*(w+27),v+3,1.6,'#ff8128')
    }
    for(let d of [-1,1]){
     let u=(w+26)*d
     lines([[u-d*46,z-117],[u+d*27,z-128,u+d*16,z-195]],ink,7.33)
     lines([[u-d*46,z-117],[u+d*27,z-128,u+d*16,z-195]],brass,2.93)
     for(let k=0;k<6;k++)dot(u+k*d*3,z-131-k*8,3.5,k%2?brass:red)
     line(u,z-118,u,z-79,ink,1.82)
     ovalLamp(u,z-63,.72,r)
    }
   }
   let top=-115*(n-1)-177
   for(let i=0;i<7;i++){
    let v=top-10*i
    ell(0,v,24-2.4*i,4.7,brass,ink,1.4)
    rect(-3,v-11,6,10,wood)
   }
   dot(0,top-76,5,brass)
   restore()
 }
 function ovalLamp(x,y,s,r){
   move(x,y,s)
   ell(0,0,24,31,rad(-3,8,33,'#ffd577','#ff5916','#a20f17'),'#601818',1.5)
   for(let j=-3;j<=3;j++){
    let v=j*7,u=23*sqrt(1-v*v/930)
    lines([[-u,v],[0,v+5,u,v]],'#ae261983',1.5)
   }
   for(let d of [-1,1])rect(-12,d*29-3,24,6,'#4a1a1a')
   for(let j=-1;j<=1;j++)line(j*4,31,j*6,58+r(-4,3),'#f46522',3.31)
   glow(0,0,79,'#f74a17',.46,1,'lighter')
   restore()
 }
 const town=paint(()=>{
   let r=rng(71)
   for(let i=0;i<4;i++){
    for(let x=-69;x<1690;){
     let w=r(65,159),y=691+i*94-abs(x-724)*.2+r(-64,47)
     rect(x,y,w,540,choose(r,['#231729','#381526','#21192e','#512027']))
     for(let j=0;j<3;j++){
      for(let k=3;k<w-12;k+=19){
       let v=y+j*68
       rect(x+k,v,14,46,r()<.76?'#bd511d':'#2b1f32')
       for(let u=0;u<5;u++)rect(x+k,v+u*8,14,2,'#351829')
       if(r()<.29)ovalLamp(x+k,v+19,.4,r)
      }
     }
     poly([x-24,y+4,x+4,y-36,x+w-12,y-36,x+w+17,y+4],'#172533','#10212d',3)
     for(let i=-17;i<w+9;i+=8)line(x+i,y,x+i+14,y-34,'#324352',2)
     line(x-22,y+4,x+w+15,y+4,'#701922',6)
     for(let j=0;j<w;j+=11)lamp(x+j,y+1,1.65,'#ff8324')
     x+=w*.94
    }
   }
   temple(321,828,.96,4,413);temple(1530,724,1.07,3,814)
   temple(1105,783,.56,3,744)
   for(let i=0;i<4;i++){
    let y=681+i*95
    wire(0,y,1600,y-99,99,'#36112a',3)
    for(let j=0;j<21;j++){
     let u=j/20,x=1600*u,v=y-u*99+396*u*(1-u)
     line(x,v,x,v+28,'#542324',1.7)
     ovalLamp(x,v+36,.56,r)
    }
   }
 })
 function paper(seed,colors,flower){
   let [base,red,mid]=colors
   return paint(()=>{
    move(200,251)
    let hull=[[-141,-149],[-139,-212,-82,-224,-9,-224],[81,-223,136,-212,144,-155],[155,-18,126,121,86,169],[48,187,-46,187,-88,165],[-129,98,-155,-15,-141,-149]]
    poly(hull,rad(-31,138,396,'#fff999',mid,red,base),red,3)
    clip(hull)
    let r=rng(seed)
    for(let i=0;i<7610;i++){
     let x=r(-137,143),y=r(-238,166)
     line(x,y,x+r(-7,7),y+r(1,11),tint(r()<.6?'#fff9c0':'#721622',r(.034,.16)),r(.35,1.47))
    }
    for(let j=-2;j<=2;j++){
     let u=j*54
     lines([[u,-218],[u*1.48,-76,u*1.17,73,u*.68,171]],tint('#6a1e22',.26),3)
     lines([[u+3,-218],[u*1.48+3,-76,u*1.17+3,73,u*.68+3,171]],tint('#fff8a7',.19),2)
    }
    let branches=[[[-145,66],[-68,37,-56,-89,46,-61]], [[-85,16],[-19,11,31,18,78,-13]], [[-53,-34],[-66,-86,-36,-125,13,-131]], [[-126,41],[-112,-39,-87,-90,-111,-131]]]
    if(flower)for(let b of branches){
     lines(b,'#571121a1',5.3)
     let [[x,y],[x1,y1,x2,y2,x3,y3]]=b
     for(let j=0;j<8;j++){
      let t=r(.18,1),u=1-t
      let cx=x*u**3+3*x1*u*u*t+3*x2*t*t*u+x3*t**3,cy=y*u**3+3*y1*u*u*t+3*y2*t*t*u+y3*t**3
      move(cx+r(-15,12),cy+r(-12,11),r(.49,1.64),r(0,tau))
      for(let i=0;i<5;i++){
       let a=i*tau/5
       ell(cos(a)*7,sin(a)*7,7,5,tint(r()<.28?'#fff8b3':'#ae1022',.59),null,0,a)
      }
      dot(0,0,3,'#ffc246');restore()
     }
    }
    for(let j=0;j<7;j++){
     let v=-196+j*52
     lines([[-171,v],[0,v+32,171,v]],'#8c191d4c',1.5)
    }
    glow(-37,93,218,'#ffd73b',.61,1.16,'lighter')
    glow(-48,124,83,'#ffe866',.76,1.33,'lighter')
    restore()
    ell(0,164,91,24,'#9b1a13','#ffac36',4)
    ell(0,163,83,19,'#ff8a13','#803419',3)
    line(-81,162,83,166,'#511f20',2.62);line(0,145,0,184,'#602321',2.41)
    restore()
   },400,490)
 }
 const designs=[
   paper(16,['#b31313','#ef3c18','#ffa623'],true),
   paper(61,['#d95825','#fc772b','#ffd252'],false),
   paper(133,['#951947','#e6244e','#fc683e'],true),
   paper(42,['#bf5021','#fa8226','#ffcb48'],true)
 ]
 function lantern(x,y,s,angle,t,k){
   move(x,y,s,angle)
   glow(0,0,521,k===2?'#f53852':'#ff6717',.48,1.12,'lighter')
   img(designs[k],-200,-251)
   let f=sin(t*54+x*.044)*5.7
   let fuel=.5+.5*cos(t*31+x*.007)
   glow(0,52,191,'#ffab26',.09+.14*fuel,1,'lighter')
   poly([[-9,176],[-18,143,-6,146,f,115-22*fuel],[f+12,143,20,176,6,176]],'#ffb026')
   poly([[-6,174],[-14,144,1,142,f,128-17*fuel],[f+11,152,20,174,6,174]],'#fff6aa')
   ell(0,169,14,8,'#fffac3')
   glow(0,153,126,'#ff871a',.51+.21*fuel,1.23,'lighter')
   for(let j=0;j<11;j++){
     let p=mod(t*(1.51+.15*j)+j*.319,1)
     dot(12*sin(j*149+t*13)+24*p*sin(j*735+t*5),167-184*p,1.8*(1-p)+.25,tint('#fffbb8',.9*(1-p)))
   }
   restore()
 }
 function draw(t){
   let lift=74*t
   img(skyArt,-42*t,lift-91,1.139)
   let r=rng(478)
   for(let i=0;i<282;i++){
    let z=r(.27,1),x=mod(r(0,1690)+t*z*111,1690)-40,y=mod(r(0,867)-t*z*336,867)-51
    let s=z**2*r(.63,1.97)
    let q=clamp(.66+.23*sin(i+t*21))
    if(s>1.02){
     glow(x,y,24*s,'#ff6216',.51,1.14,'lighter')
     rr(x-3.3*s,y-4*s,6.6*s,8*s,3*s,i%2?'#fa8731':'#fb481e')
     dot(x,y+1.6*s,2.2*s,'#fff0a6')
    }else lamp(x,y,1.66*s,'#ff8132',q)
   }
   img(town,-127*t,-139+lift*2,1.172)
   for(let i=0;i<41;i++){
    let z=r(.043,.235),v=r(-.36,.58),speed=r(632,1102)
    let x=r(0,1575)+t*r(66,351)+33*sin(i+t*5),y=901-(t-v)*speed
    let a=.23*sin(i+t*7)
    if(y<1120&&y>-184)lantern(x,y,z,a,t,i%4)
   }
   lantern(462-93*t+36*cos(t*5),678-916*t,.42-.16*t,-.21+.17*cos(t*8),t,3)
   lantern(1462-123*t,829-803*t,.33+.11*t,.21*sin(t*6),t,1)
   lantern(218+198*t,1221-697*t,.63-.08*t,.21*sin(t*4),t,2)
   lantern(847+295*t-28*sin(6*t),884-961*t,.993-.32*t,-.19+.18*sin(8*t),t,0)
 }
 return {draw,core:144,glow:.48,grain:3.31,vignette:.32}
}
