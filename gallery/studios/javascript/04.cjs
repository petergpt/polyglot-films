// Birds over the zinc roofs. Each dove has six bent wing stations and
// separate flight feathers whose paths lag the shoulder.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,sun,ridge,city}=require('./air.cjs')(K)
 function tower(x,y,s){
   move(x,y,s)
   const steel='#765558',shade='#5e4650',light='#efaf76'
   const levels=[[0,152,107],[31,129,83],[69,108,63],[109,90,42],[136,76,35],[174,61,29],[207,52,23],[229,46,19],[259,39,15],[290,32,12],[335,26,10],[379,22,9],[421,19,8],[461,17,7],[497,15,7],[524,11,8]]
   for(let k=1;k<levels.length;k++){
    let [b,bw,bi]=levels[k-1],[a,aw,ai]=levels[k]
    for(let d of [-1,1]){
     let inner1=bi*d,inner2=ai*d,o1=bw*d,o2=aw*d
     if(k>7){inner1=0;inner2=0}
     line(o1,-b,o2,-a,steel,k<5?9:3.8)
     line(o1-3,-b,o2-3,-a,light,k<5?2.2:.75)
     line(inner1,-b,inner2,-a,shade,k<5?6:2.6)
     line(o2,-a,inner2,-a,steel,k<4?6:3.4)
     line(inner1,-b,o2,-a,steel,k<6?4:1.9)
     line(o1,-b,inner2,-a,steel,k<6?4:1.9)
     for(let j=1;j<5;j++){
       let t=j*.2
       line(lerp(inner1,o1,t),-b,lerp(inner2,o2,t),-a,shade,.86)
       line(lerp(o1,o2,t),-lerp(b,a,t),lerp(inner1,inner2,t),-lerp(b,a,t),steel,1.01)
     }
    }
    if(k>4&&k<10)line(-bi,-b,ai,-a,shade,2.5)
   }
   lines([[-108,0],[-69,-111,64,-111,108,0]],shade,9)
   for(let i=-4;i<=4;i++)line(i*17,-108,i*17,-80+pow(abs(i),1.66)*3.3,steel,3)
   for(let [v,w,h] of [[117,104,19],[220,57,17],[514,21,21]]){
    rect(-w,-v,w*2,h,shade)
    rect(-w-2,-v,w*2+4,2.4,light)
    for(let i=-w+3;i<w;i+=6)rect(i,-v+4,3.6,h-8,i%5?steel:light)
    line(-w,-v+h-1,w,-v+h-1,steel,4)
    line(-w,-v-4,w,-v-4,shade,1)
   }
   poly([-11,-522,-3,-541,3,-541,11,-522],steel)
   line(0,-534,0,-571,shade,4);line(0,-571,0,-591,shade,1.9)
   for(let i=0;i<6;i++)line(-4,-541-i*6,4,-541-i*6,light,.83)
   restore()
 }
 const bg=paint(()=>{
   sky({seed:198,cloud:.532,stretch:.83,horizon:613,sky:['#688eb3','#95c2ce','#ffdeb5','#f7c492'],cloudTop:'#9fa4ba',cloudBase:'#d5927a',rim:'#fff8d0',sun:[442,306,489,'#ffe2b4',.81],turbulence:.79,thick:.23,scale:1.69,glaze:.19,spec:1.2})
   sun(459,286,40,'#fffae2','#ffb969',.89)
   ridge(84,544,21,279,'#c89983')
   ridge(117,568,26,159,'#b0807d')
   city({seed:993,base:592,bottom:681,w:32,h:46,dark:'#b58679',light:'#dcab8c',lit:.1,step:4})
   tower(1082,627,.96)
   glow(661,557,846,'#ecc99c',.43,.38)
 })
 function rooftop(x,y,w,h,s,seed,body,slate,near){
   let r=rng(seed)
   move(x,y,s)
   let light=mix(body,'#ffce91',.42),shadow=mix(slate,'#2d2736',.58),rose='#b15c3d'
   // Dressed stucco and zinc roofing. Width is in facade coordinates.
   rect(0,0,w,490,hgrad(0,w,body,mix(body,shadow,.5),body))
   let gutter=h*.36
   poly([0,-3,gutter,-h,w-gutter,-h,w,0],vgrad(-h,1,mix(slate,'#edbca2',.29),slate,shadow))
   for(let z=9;z<w-5;z+=16){
    let xt=gutter+z*(1-2*gutter/w)
    line(z,-2,xt,-h,shadow,1.47);line(z-.8,-2,xt-.8,-h,tint(light,.6),.77)
   }
   rect(gutter,-h-4,w-gutter*2,6,shadow);rect(gutter,-h-6,w-gutter*2,2,light)
   rect(-6,-5,w+12,7,shadow);rect(-6,1,w+12,4,light);rect(-6,6,w+12,5,shadow)
   for(let j=0;j<4;j++)for(let z=29;z<w-17;z+=56){
    let yy=j*94+18
    rect(z-17,yy,35,64,shadow,light,3)
    rect(z-13,yy+2,12,59,r()<.16?'#fdd498':slate)
    rect(z+1,yy+2,12,59,mix(slate,shadow,.53))
    line(z-17,yy+24,z+17,yy+24,shadow,3)
    rect(z-19,yy+65,38,3,shadow)
    if(near){
      for(let a=-18;a<21;a+=4)rect(z+a,yy+50,1.5,18,shadow)
      rect(z-21,yy+46,42,3,shadow)
    }
   }
   for(let u=gutter+28;u<w-gutter;u+=67){
    if(r()<.13)continue
    let a=h*.65
    rect(u-19,-a,38,a,slate,shadow,1.6)
    rect(u-14,-a+5,27,a-8,shadow,body,3)
    for(let j=0;j<2;j++)rect(u-11+j*12,-a+9,10,a-18,r()<.33?'#f1bb7d':'#4f585f')
    line(u-12,-a*.46,u+13,-a*.46,body,1.6)
    poly([u-28,-a,u,-a-18,u+29,-a],shadow,light,2.1)
    poly([u-17,-a-3,u,-a-13,u+17,-a-3],slate)
   }
   let count=floor(r(1,4))
   for(let j=0;j<count;j++){
    let u=r(gutter+15,w-gutter-17),a=r(23,64),n=floor(r(1,5)),ww=n*12+12
    rect(u,-h-a,ww,a+4,mix(body,rose,.38))
    rect(u+ww*.7,-h-a,ww*.3,a+4,shadow)
    for(let i=4;i<a;i+=7)rect(u,-h-a+i,ww,1,tint(shadow,.42))
    rect(u-4,-h-a-2,ww+9,6,shadow);rect(u-4,-h-a-3,ww+9,2,light)
    for(let k=0;k<n;k++){
     let p=u+4+k*12,b=r(11,30)
     rect(p,-h-a-b,8,b,hgrad(p,p+8,'#f5a45e','#98422d','#663932'))
     rect(p-1,-h-a-b-3,10,4,'#69352d')
    }
    if(r()<.44){let tx=u+ww-3;line(tx,-h,tx,-h-96,shadow,1.4);for(let a=0;a<2;a++)line(tx-17,-h-92+a*7,tx+13,-h-92+a*7,shadow,1)}
   }
   restore()
 }
 function row(seed,s,y,body,slate,bump=0){
   let r=rng(seed)
   for(let x=-128;x<W+240;){
     let w=r(194,426)
     rooftop(x,y+r(-38,43)*s+sin(x*.005)*bump,w,r(50,117),s,floor(r(1,999)),choose(r,body),choose(r,slate),s>.73)
     x+=w*s*r(.86,1.05)
   }
 }
 const town=paint(()=>{
   row(351,.34,566,['#c48e77','#cc957e','#cf9e73'],['#a7716d','#92676c','#b88881'])
   row(569,.46,602,['#d5a478','#c28a65','#dbb587'],['#876169','#957179','#656071'])
   row(651,.63,666,['#d8a782','#d19977','#d7b98f'],['#746374','#72687a','#585368'],17)
   rect(0,425,W,252,vgrad(425,667,'#f7d5ba00','#ffc68866'))
 })
 const front=paint(()=>{
   row(52,1.04,785,['#c3815b','#e8bf97','#cca070'],['#664952','#505364','#3b4359'],54)
   rooftop(-176,837,470,113,1.68,945,'#ab745d','#3b4154',true)
   rooftop(1199,834,411,111,1.68,582,'#be815e','#403546',true)
   rooftop(519,1016,376,62,1.36,104,'#c58a74','#424252',true)
   glow(312,566,506,'#ffa24c',.19,1,'lighter')
 })
 function dove(x,y,s,a,phase,bias,blue,shade){
   move(x,y,s,a)
   let light=blue?'#e2e3e5':'#fff7e3',mid=blue?'#9aa6b7':'#e9c7b7',ink=blue?'#4a5269':'#a86655'
   // A foreshortened wing projected with banking. Adjacent stations lag the
   // shoulder, curling the outer feathers on downstrokes.
   function wing(sign){
    let front=sign===1,k=front?1:.83
    let h=sin(phase),span=cos(phase)
    function pt(t,back){
      let f=phase-t*.86,th=sin(f),reach=t*(.24+.67*abs(cos(f)))
      let x=3+(front?17:-34)*reach-t*t*16+sin(t*PI)*4
      let y=-2.8+sign*bias*reach*29-38*t*th
      return [x*k-back*(9+14*sin(t*PI)),y*k+back*(5+t*5)*cos(f)]
    }
    let p=[],edge=[]
    for(let j=0;j<=16;j++){p.push(pt(j/16,0));edge.push(pt(j/16,.83))}
    poly(p.concat(edge.reverse()),front?mid:ink)
    for(let j=15;j>=0;j--){
     let u=j/16,v=(j+1)/16,b=.8+.21*sin(u*PI)-u**6*.57
     let top=pt(u,.41),a=pt(v,.38),ep=pt(u-.025,b+.058),end=pt(v,b),q=pt((u+v)/2,b+.069)
     let color=mix(front?light:mid,ink,clamp((.37-.31*h)+(j%3)*.08+(front?0:.18)))
     poly([top,a,end,[...q,...ep]],color,tint(ink,.41),.21)
    }
    let inner=[]
    for(let j=16;j>=0;j--)inner.push(pt(j/16,.53))
    poly(p.concat(inner),front?light:mid)
    lines(p,tint('#fffde7',.83),.62)
   }
   wing(-1)
   poly([-6,0,-27,11,-30,3,-5,-3],mid)
   for(let i=-3;i<=3;i++)poly([[-4,1],[-27,7+i*1.33],[-31,9+i*1.34,-30,5+i*1.34],[-6,-1]],i%2?mid:light,ink,.15)
   poly([[-19,2],[-9,-7,4,-6,9,-11],[17,-19,22,-8,16,-3],[13,3,4,7,-11,3]],vgrad(-12,6,light,light,mid,ink))
   poly([16,-10,23,-8,16,-6],'#be6334')
   if(blue)lines([[5,-6],[12,-1,14,-2]],'#627e80',1.8)
   line(18,-8.6,21,-8.2,ink,.34)
   dot(13,-10,1.26,'#2b2024');dot(13.4,-10.4,.43,'#fff1d2')
   wing(1)
   restore()
 }
 function draw(t){
   let z=1+.063*t
   img(bg,-58*t,-37*t,z)
   img(town,-115*t,-52*t,1+.093*t)
   let r=rng(589)
   glow(563,506,680,'#ffd190',.09+.04*cos(t*9),.42,'lighter')
   for(let i=0;i<156;i++){
     let depth=r(.08,.44),u=t*r(.75,1.15)+r(-.11,.16),x=r(34,901)+u*(530+depth*1650),y=560-r(21,294)-340*u+34*sin(8*u+i)
     dove(x,y,depth*(.46+.58*u),-.43+.21*sin(u*9+i),t*r(97,152)+i,i%2?1:-1,r()<.72)
   }
   img(front,-187*t,-73*t,1+.142*t)
   r=rng(58)
   for(let i=0;i<25;i++){
     let u=t+r(-.32,.34),x=r(-404,232)+u*r(1139,2025),y=r(589,778)-u*r(399,972)+45*sin(u*6+i)
     let s=r(.46,1.34)*(1+u)
     let leadY=648-519*t+44*sin(t*5),leadX=-219+2161*t
     let d=exp(-((x-leadX)**2/(227**2)+(y-leadY)**2/(132**2)))
     y-=(164+i%6)*d
     dove(x,y,s,-.23+sin(u*9+i)*.26,t*r(92,132)+i,r(.68,1.42),r()<.54)
   }
   let u=t
   dove(-219+2161*u,648-519*u+44*sin(u*5),2.34+2.86*u,-.14+.18*sin(u*9),u*106+1.5,1.12,false)
   glow(459-32*t,286-18*t,568,'#ff9d44',.23,1,'lighter')
   glow(454,282,303,'#ffdb68',.22,.024,'lighter')
 }
 return {draw,core:179,glow:.24,grain:3.6,vignette:.26}
}
