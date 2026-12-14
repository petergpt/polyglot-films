// The last train through a fictional neighbourhood south of Tokyo.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K
 const {sky,sun,ridge,city,flock}=require('./air.cjs')(K)
 const SX=776,SY=389
 function fuji(){
  let r=rng(339)
  const peak=x=>305+max(0,abs(x-450)-32)**.84*1.37+9*fbm(x*.036,16)
  let pts=[[-60,580]]
  for(let x=-60;x<972;x++)pts.push([x,peak(x)])
  pts.push([972,580]);clip(pts)
  rect(0,290,990,272,hgrad(80,810,'#82567b','#8c5579','#be6680','#ff9386'))
  for(let i=0;i<2800;i++){
    let x=r(-36,952),y=r(301,495),h=r(4,119),d=((x-450)/56)*r(.47,1)
    let color=choose(r,['#fbb4a8','#784f80','#593d77','#ad5784'])
    if(y<348+noise(x*.048,2)*29&&r()>.58)color='#ffe3c9'
    poly([x,y,x+r(1,17),y+r(-13,8),x+h*(d+r(-.3,.33)),y+h,x+d*h*.76,y+h*.74],tint(color,r(.03,.17)))
  }
  for(let i=0;i<96;i++){
    let x=r(370,540),y=peak(x)+r(-5,9),s=(x-421)*.015
    poly([x,y,x+r(2,21),y-8,x+r(8,29),y+9,x+r(10,36)+s*13,y+r(8,24),x+s*47,y+r(12,47),x+s*30-4,y+12],tint(x>421?'#ffe4c2':'#f3a8b5',r(.08,.39)))
  }
  rect(0,300,930,214,vgrad(300,511,'#f2868300','#ff996542','#ff936cea'))
  restore()
 }
 function tower(x,y,s){
  move(x,y,s)
  let dark='#47274a',red='#d74136',lit='#ff9f53'
  const levels=[[0,83],[38,65],[83,48],[140,34],[192,25],[242,19],[295,14],[332,11],[360,9],[384,7]]
  for(let j=1;j<levels.length;j++){
   let [by,bw]=levels[j-1],[ty,tw]=levels[j]
   let left=j%2?'#dd5a3a':'#aa393c',right=j%2?'#ffbf77':'#f45834'
   for(let d of [-1,1]){
    let a=bw*d,b=tw*d
    poly([a,-by,b,-ty,b*.72,-ty,a*.68,-by],d>0?'#753043':left)
    line(a,-by,b,-ty,d<0?'#ffd48e':lit,j<=3?3.4:2.1)
    line(a*.71,-by,b*.73,-ty,d>0?red:lit,1.7)
    if(j>1){
     line(a*.72,-by,-b*.71,-ty,d<0?red:lit,j<5?2.5:1.5)
     for(let k=0;k<3;k++){
      let t=k/3,tt=(k+1)/3
      line(lerp(a,b,t)*.74,-lerp(by,ty,t),lerp(a,b,tt),-lerp(by,ty,tt),d===-1?lit:right,1.25)
      line(lerp(a,b,t),-lerp(by,ty,t),lerp(a,b,tt)*.72,-lerp(by,ty,tt),d===-1?lit:red,1.25)
     }
    }
   }
   let yc=-ty
   if(j>1){
    rect(-tw,yc-2,tw*2,4,dark)
    rect(-tw,yc-2,tw*2,1.34,right)
    for(let k=-tw;k<tw;k+=5)rect(k,yc,.9,1,lit)
   }
   glow(0,yc,tw*2.7,'#ef4515',.29,1.24,'lighter')
  }
  for(let [c,w,h] of [[202,39,23],[330,21,13],[371,12,8]]){
    rect(-w,-c,w*2,h,dark)
    for(let i=0;i<h;i+=5){rect(-w,-c+i,w*2,2.8,lit);for(let j=-w;j<w;j+=4)rect(j,-c+i,1.4,3,'#8e4050')}
    rect(-w-2,-c-2,w*2+4,2.5,'#fff0af')
    rect(-w-1,-c+h-3,w*2+2,3,red)
    glow(-4,-c+h*.4,w*2.8,'#ff6427',.34,.36,'lighter')
  }
  for(let j=0;j<9;j++){
   let w=(10-j)*.53
   rect(-w,-397-j*10,w*2,12,j%2?'#fed3ad':red)
   line(-w-1,-390-j*10,w+1,-390-j*10,lit,1)
  }
  lamp(0,-477,1.3,'#ff4e2a');restore()
 }
 const distance=paint(()=>{
   sky({horizon:549,sky:[[0,'#142457'],[.21,'#4f4d8c'],[.51,'#d0658a'],[.75,'#ffac75'],[1,'#f7675c']],seed:33,cloudTop:'#25205a',cloudBase:'#d34d6b',rim:'#ff9e73',sun:[SX,SY,403,'#ffdc90',.94],stretch:.61,roll:-.062,cloud:.525,thick:.115,stars:102,scale:1.36,spec:1.06})
   fuji();sun(SX,SY,26)
   let r=rng(836)
   for(let i=0;i<249;i++){
    let x=r(-20,1620),y=r(238,504),w=r(10,243)
    let f=tint(choose(r,['#ffd993','#ffb27d','#ff95b3']),r(.03,.18))
    poly([x-w*.2,y+1,x+w*.5,y-r(.5,3),x+w,y-1,x+w*.25,y+r(.1,4)],f)
   }
   ridge(22,457,32,149,'#b46580')
   ridge(35,470,29,283,'#86577a')
   rect(0,405,W,121,vgrad(405,530,'#fd9b6d00','#fd9c8382'))
   glow(SX,SY,312,'#ffba61',.25,1,'lighter')
 })
 const buildings=paint(()=>{
   city({base:484,h:44,w:14,bottom:510,step:3.3,dark:'#835477',light:'#ce7e8a',seed:321,sunX:SX,ext:.03})
   city({base:512,h:78,w:23,bottom:541,step:4.9,dark:'#684675',light:'#a06783',seed:142,sunX:SX})
   tower(1260,531,.95)
   city({base:550,h:139,w:46,bottom:639,step:6.1,dark:'#423461',light:'#815478',seed:111,sunX:SX,shape:x=>x<210?1.58:x>1430?1.55:x>412&&x<900?.56:1,ext:.07,lit:.26})
   city({base:597,h:145,w:82,bottom:729,step:8.4,dark:'#28254b',light:'#604370',seed:636,sunX:SX,shape:x=>x<117?1.96:x>1410?1.9:x>610&&x<930?.48:.77,ext:.03,lit:.43,cluster:true})
   city({base:771,h:164,w:98,bottom:921,step:11,dark:'#18192d',light:'#4b3254',seed:65,sunX:SX,lit:.41,ext:.2,cluster:true})
   glow(SX,SY+22,307,'#ff8f47',.48,.62,'lighter')
   rect(0,676,W,265,vgrad(676,915,'#13183000','#15152dcc'))
 })
 // Track coordinates are in metres, seen from 2.2 metres above the rail.
 function P(d,l,h){
   let inv=1250/(.707106781*(l-d))
   return [800+inv*(l+d)*.707106781,520+inv*(2.2-h)]
 }
 const wall=l=>plane((d,h)=>P(d,l,h))
 const base=h=>plane((d,l)=>P(d,l,h))
 const road=paint(()=>{
   let a=wall(10.4)
   a.rect(-94,-2.28,95,2.23,vgrad(593,992,'#292445','#110f24'))
   a.rect(-94,-.48,95,.47,'#593c55')
   a.rect(-94,-.44,95,.07,'#d07369')
   a.rect(-94,-1.91,95,.22,'#403654')
   a.rect(-94,-2,95,.06,'#67506e')
   a.rect(-94,-.58,95,.09,'#151425')
   for(let i=-90;i<1;i+=2.5){
    let d=min(1,i+2.5)
    a.poly([i,-1.81,d,-.48,d,-.68,i,-2.02],'#473754')
    a.poly([i,-.5,d,-1.84,d,-1.99,i,-.64],'#3e3350')
    a.rect(i,-2.1,.099,1.8,'#15152b')
    a.rect(i,-2.1,.054,1.8,'#665372')
    if(i%10===0){
     a.rect(i,-9,1.1,7,'#201b32')
     a.rect(i-.45,-2.67,2,.47,'#2a283c')
    }
   }
   let b=base(-.046);b.rect(-92,10.37,93,5.45,'#533b54')
   for(let i=-90;i<.7;i+=.57)b.rect(i,10.5,.22,4.75,'#1e1a35')
   for(let l of [12.22,13.78]){
     wall(l).rect(-90,-.14,91,.18,'#0f0e26')
     base(.04).rect(-90,l,91,.119,'#ed9b82')
   }
   for(let d of [-72,-35,-4]){
    let v=wall(15.2)
    v.rect(d,0,.19,8.47,'#32223c')
    v.rect(d,0,.036,8.47,'#e29479')
    v.rect(d-.07,5,.327,1.24,'#49314b')
    let e=plane((l,h)=>P(d,l,h))
    e.rect(10.86,7.91,4.49,.14,'#32223c')
    e.line(15.2,6.49,13.4,7.99,'#30253e',2)
    e.line(12.4,7.9,13.05,5.54,'#362443',1.7)
    e.line(11.7,5.92,13.8,5.92,'#30253e',2.5)
    e.line(13,5.5,13,5.92,'#32223c',2.35)
    e.rect(13.5,7.96,.26,.34,'#34253e')
   }
   for(let i=0;i<3;i++){
    let d=[-72,-35,-4][i],dd=[-35,-4,2][i]
    let ca=(h,s,l,w,c='#26243d')=>{
      let [x,y]=P(d,l,h),[xx,yy]=P(dd,l,h)
      wire(x,y,xx,yy,s,c,w)
    }
    ca(5.54,0,13,1.18+i*.22)
    ca(6.38,4+i*7,13,1.3+i*.19)
    ca(7.96,10+i*9,14,1.5+i*.32)
    ca(8.28,12+i*9,13.5,.97+i*.48)
    for(let j=0;j<12;j++){
      let z=lerp(d,dd,j/12),[qx,qy]=P(z,13,6.38)
      let u=(qx-P(d,13,6.38)[0])/(P(dd,13,6.38)[0]-P(d,13,6.38)[0])
      line(...P(z,13,5.54),qx,qy+(4+i*7)*4*u*(1-u), '#28213b',.86)
    }
   }
   wire(-50,208,1900,-104,78,'#181628',3.1)
   wire(-70,222,1900,-118,92,'#191931',1.45)
 })
 const fencing=paint(()=>{
   let a=wall(10.24)
   for(let j=0;j<4;j++)a.rect(-90,.075+j*.305,91,.033,'#171526')
   for(let i=-89;i<1;i+=1.5){
     a.rect(i,-.21,.051,1.28,'#191729')
     a.rect(i,.9,.06,.12,'#473043')
   }
   // Trackside signal in the near plane
   move(1480,555,1.1,.008)
   let c='#121328'
   rect(-8,0,16,375,c);rect(-7,22,2,342,'#775267')
   for(let y=52;y<282;y+=34)rect(-22,y,38,4,'#211d32')
   rect(-25,47,5,253,c)
   rr(-35,-119,73,165,31,c,'#4e354c',2)
   for(let y of [-89,-37,15]){
    dot(0,y,22,'#080d17','#513448',2)
    dot(0,y,17,y===-89?'#183239':'#241932')
    vec('M-23 '+y+'a23 23 0 0 1 46 0q-8 -12 -25 -12q-15 0 -21 12',c)
   }
   restore()
   for(let j=0;j<3;j++)wire(-50,693+j*31,1654,975+j*36,39,'#0c1022',j===0?5:2)
 })
 function car(d,idx){
   if(d< -73||d>15.76)return
   let long=15.98,back=d-long,front=min(d,1)
   let side=wall(11.56)
   let x0=back+.12,x1=front
   if(x1<x0)return
   // Steel, bogies, roof and undersill.
   let panel=(u,v)=>side.pt(u,v)
   let sg=base(.06)
   sg.rect(x0,10.57,x1-x0,3.94,'#09061473')
   sg.rect(x0,11.05,x1-x0,3.64,'#10081b94')
   if(idx<2)side.rect(back,.51,.29,2.92,'#32263a')
   if(idx>0&&d<0)side.rect(d-.11,.51,.53,2.87,'#302139')
   let sc=clamp(21/(11.56-front),.14,1.67)
   side.clip(x0,-.06,x1-x0,5.5)
   let skin=side.grad(d-5,.36,d-5,3.92,'#493d56','#a598a2','#f1c5ae','#f6d3b3')
   side.rect(x0,.28,x1-x0,3.24,skin)
   side.rect(x0,3.42,x1-x0,.14,'#734555')
   side.rect(x0,3.24,x1-x0,.22,'#ead0ba')
   side.rect(x0,3.32,x1-x0,.039,'#fff2d1')
   side.rect(x0,.06,x1-x0,.52,'#191834')
   side.rect(x0,.43,x1-x0,.15,'#2c2238')
   let drawR=(u,v,w,h,c,s,z,r)=>{
     if(u>=x1||u+w<=x0)return
     side.rect(u,v,min(w,1.25-u),h,c,s,z,r)
   }
   for(let i=0;i<2;i++){
    let a=back+1.4+i*10.1
    drawR(a,.06,3,.37,'#16162a')
    for(let j=0;j<2;j++){
      let u=a+.4+2*j
      if(u<=1) {
       let [x,y]=panel(u,.32)
       let z=580/(11.56-u)
       ell(x,y,z*max(.17,19/(11.56-u)),z,'#1c1c31','#463547',1)
      }
    }
    drawR(a,3.5,3.6,.31,'#725264')
    drawR(a,3.76,3.6,.06,'#e49d91')
    drawR(a+.12,3.54,3.3,.18,'#59435a')
    for(let j=0;j<25;j++)drawR(a+.15+j*.139,3.53,.026,.215,'#9a716e')
   }
   drawR(back+4.2,.04,6.9,.53,'#2e2439')
   for(let i=0;i<10;i++)drawR(back+4.4+i*.41,.05,.04,.49,'#675263')
   side.rect(x0,.93,x1-x0,.43,'#b52e4e')
   side.rect(x0,1.045,x1-x0,.252,'#ed564c')
   side.rect(x0,.82,x1-x0,.079,'#ffb175')
   side.rect(x0,3.12,x1-x0,.111,'#bb3541')
   side.rect(x0,1.479,x1-x0,1.49,'#533449')
   let r=rng(266+idx*947)
   for(let k=0;k<3;k++){
     let u=back+.33+k*5.14
     drawR(u,.63,1.62,2.45,'#bc9b9b','#4d384c',1.6*sc,.052)
     drawR(u,.81,1.62,.05,'#f4ccac')
     drawR(u,1,1.62,.29,'#c94245')
     drawR(u+.78,.63,.048,2.45,'#4c3447')
     for(let j=0;j<4;j++){
       let uu=u+[.109,.908,1.77,3.41][j], ww=j<2?.59:1.55
       if(uu>1||uu+ww<x0)continue
       let h=j<2?1.03:1.28, lo=j<2?1.7:1.6
       let g=choose(r,['#c56f41','#efb263','#dd9459'])
       let glass=side.grad(uu,lo,uu,lo+h,'#74515d',g,'#ffda8a','#fae3b5')
       drawR(uu-.044,lo-.042,ww+.09,h+.08,'#272539','#c99687',.88*sc,.105)
       drawR(uu,lo,ww,h,glass,null,0,.097)
       drawR(uu+.06,lo+h-.127,ww-.12,.071,'#fff4d2')
       drawR(uu+.07,lo+h-.246,ww-.14,.043,'#99614f')
       if(j>=2)for(let k=0;k<4;k++){
         let ax=uu+.177+k*.34
         drawR(ax,lo+h-.416,.01,.26,'#77504a')
         drawR(ax-.034,lo+h-.486,.088,.08,'#ffe0a8','#77504a',.8,.03)
       }
       for(let j=0;j<3;j++)drawR(uu+.125+j*(ww-.21)/3,lo+.087,.027,h-.317,'#78353a80')
       for(let k=0;k<3;k++){
         let xx=uu+r(.13,ww-.136), hh=r(.14,.59)
         let [x,y]=panel(xx,lo+hh+.094)
         let radius=205/(11.56-xx)
         let coat=choose(r,['#5b3944','#302138','#493349'])
         if(xx<1.1){ell(x,y,radius*.72,radius,coat);drawR(xx-.102,lo,.208,hh,coat,undefined,0,.07)}
       }
       drawR(uu,lo,ww,h,tint('#e6a499',r(.1,.3)))
       drawR(uu,lo+h*.62,ww,.022,'#c88d78')
       drawR(uu+.033,lo,.036,h,'#674451')
       drawR(uu+ww-.06,lo,.038,h,'#ffe6ac')
       if(uu+.5<1){
         side.poly([uu+.112,lo,uu+.32,lo,uu+.46,lo+h,uu+.29,lo+h],'#fffbea30')
       }
     }
   }
   for(let i=0;i<4;i++)side.rect(x0,.6+i*.052,x1-x0,.014,'#644353')
   side.rect(x0,1.36,x1-x0,.04,'#ffd3aa')
   side.rect(x0,.66,.106,2.62,'#654050')
   if(!idx&&d<1){
    side.rect(d-.93,.53,.798,2.76,'#9c7381','#42354b',1)
    side.rect(d-.85,1.46,.61,1.55,'#29293b',null,0,.14)
    side.rect(d-.8,1.58,.5,1.32,'#c98667')
    side.rect(d-.87,.96,.71,.31,'#ee5b50')
   }
   if(idx!==0){
    let q=back+8.16
    if(q<.5){
      // The collector is on the centreline, not on the near body panel.
      // Use the same world plane as the wire so contact survives perspective.
      let collector=wall(13)
      let scale=clamp(18/(13-q),.18,1.57)
      collector.rect(q-1.99,3.62,2.32,.11,'#754451','#43223a',.89*scale)
      collector.line(q-1.95,3.75,q+.34,3.75,'#e2a18b',1.3*scale)
      collector.lines([q-1.6,3.71,q+.35,4.66,q-.73,5.49],'#271c35',2.9*scale)
      collector.lines([q-1.08,3.71,q+.61,4.66,q-.42,5.49],'#352339',1.78*scale)
      collector.line(q+.29,4.66,q+.65,4.66,'#312038',2.61*scale)
      collector.poly([q-.995,5.48,q-.94,5.53,q-.17,5.53,q-.14,5.48],'#372338')
      collector.line(q-1.01,5.48,q-.11,5.48,'#221a33',2.36*scale)
      collector.line(q-.97,5.53,q-.14,5.53,'#302039',1.87*scale)
      collector.line(q-.93,5.49,q-.93,5.535,'#372538',2.25*scale)
      collector.line(q-.18,5.49,q-.18,5.535,'#372538',2.25*scale)
    }
   }
   restore()
   if(idx===0&&d<1&&d<0){
    // Front cab, curved windscreen, headlight reflectors and a lowered pilot.
    let f=plane((l,h)=>P(d,l+11.56,h)),s=clamp(18/(12-d),.18,1.67)
    let cp=f.grad(0,.43,2.86,3.51,'#765266','#d3947b','#ffe2a9','#d99176')
    f.rect(0,.4,2.88,3.15,cp,'#45263a',s*1.45,.28)
    f.rect(.024,1.22,2.832,2.28,'#332035','#f2b693',s*1.27,.21)
    f.rect(.056,1.35,2.75,1.64,f.grad(.3,1.33,.8,3.05,'#291c32','#914656','#f1a36f'),null,1,.12)
    f.rect(.088,2.49,2.73,.087,'#ffc17c')
    f.rect(.124,1.49,2.58,.041,'#ce785d')
    f.rect(.342,3.048,.602,.284,'#be3d3e')
    for(let i=0;i<10;i++)for(let j=0;j<2;j++)f.rect(1.12+.099*i,3.075+j*.138,.076,.099,i%4?'#ffaa46':'#ffdd98')
    f.rect(.11,1.37,2.6,.43,'#3e2636')
    f.lines([.8,1.4,.57,2.18,.58,2.61],'#312036',s*2.25)
    f.lines([2.51,1.4,2.13,2.17,2.08,2.65],'#302036',s*2.25)
    f.rect(1.02,1.4,.067,1.58,'#321b2b')
    f.rect(1.89,1.4,.068,1.58,'#34212d')
    f.poly([.19,1.77,.52,1.77,.94,2.94,.45,2.94],'#fff9bb39')
    f.poly([1.37,1.77,1.52,1.77,1.99,2.92,1.67,2.92],'#ffdbad32')
    f.rect(.03,.832,2.82,.41,'#e64336')
    f.rect(.13,.56,2.6,.1,'#f7bc89')
    f.poly([.13,.57,2.74,.57,2.62,.05,.235,.05],'#644050')
    f.rect(1.1,.1,.68,.47,'#2c172c')
    f.rect(1.27,.148,.38,.245,'#482435')
    for(let u of [.17,2.131]){
     f.rect(u,.84,.58,.35,'#482535','#d9a18c',1.03,.098)
     f.rect(u+.06,.892,.459,.217,'#fff0b7')
     let [x,y]=f.pt(u+.286,1)
     glow(x,y,99*s,'#ff6721',.62,1,'lighter')
     glint(x,y,136*s,'#ffbf68',.81)
    }
    for(let u of [.168,2.56])f.rect(u,3.204,.174,.116,'#ffe8ac')
   }
 }
 const blit=surface()
 function train(t){
   let d=-55.5+t*108.5
   for(let i=2;i>=0;i--)car(d-i*16.17,i)
   let x=clamp(1760*(t-.18),0,1100)
   if(d>-20&&d<42){
     let p=P(d,11.56,2.72),q=P(d-48.5,11.56,2.72)
     let a=sstep(-20,-9,d)*(1-sstep(32,42,d))
     glow(SX,525,109,'#ffbf5d',a*.56,.6,'lighter')
     glint(SX,530,134,'#ffb646',a*.6,.026)
   }
 }
 function draw(t){
   let d=-55.5+t*108.5
   img(distance, -16*t,-7*t,1+.015*t)
   flock(619,18,117+1248*t,278-136*sin(PI*t),124,58,11,t,'#302038',1,65)
   img(buildings,-36*t,-13*t,1+.027*t)
   let x=1260*(1+.027*t)-36*t,y=78*(1+.027*t)-13*t
   lamp(x,y,1.8,'#ff211a',sstep(.51,.89,sin(t*20)))
   // Shutter integration only for the fast near cars. Uniform coverage across the train.
   let z=1+.051*t,l=-69*t,b=-29*t
   img(road,l,b,z)
   let c=get(),baseImage=paint(()=>img(frame))
   let samples=d< -25?1:d< -11?3:d<49?9:1
   for(let j=0;j<samples;j++){
     let a=t+((j+.5)/samples-.5)*.167/144
     use(blit,()=>{img(baseImage);move(l,b,z);train(a);restore()})
     img(blit,0,0,1,1/(j+1))
   }
   img(fencing,l,b,z)
   let is=sstep(45,47,d)
   if(is<1)lamp(l+1480*z,b+(555-89*1.1)*z,12*z,'#2ef7c8',.91*(1-is))
   if(is>0){lamp(l+1480*z,b+571.5*z,12*z,'#ff3222',is*.94)
    glow(l+1480*z,b+571.5*z,89,'#ff401b',.33,1,'lighter')}
   let a=1-.68*(sstep(-12,-8,d)*(1-sstep(36,42,d)))
   glow(SX,SY,350,'#fc8b32',.19*a,.86,'lighter')
   glow(SX,SY+3,369,'#ffaa40',.19*a,.038,'lighter')
   dot(676,728,54,'#ec575518');dot(641,817,21,'#ff9b641c')
 }
 return {draw,glow:.38,grain:3.7,core:159,vignette:.26}
}
