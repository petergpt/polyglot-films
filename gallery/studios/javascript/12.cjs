// Cathedral of light, a fictional Catalan nave. Multiple layers of tracery
// let the sun enter the haze in individual shafts.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 let stained=['#ce2525','#f56620','#ffad22','#ffd566','#94df85','#4fd6be','#10a0df','#1e5ab7','#6a419a','#ec4250']
 let ink='#221b2a',stone='#835744',gold='#e6aa4e',pale='#efcf99'
 function rosette(x,y,r,seed,glowColor){
   let rand=rng(seed)
   move(x,y,r/150)
   dot(0,0,164,ink,stone,9)
   dot(0,0,156,'#170f21',pale,4)
   for(let i=0;i<18;i++){
    let a=i*PI/9
    move(0,0,1,a)
    let c=stained[(i+9)%10],b=stained[(i+3)%10]
    poly([[-8,-47],[-19,-82,-18,-128,0,-144],[21,-125,18,-81,8,-47]],vgrad(-137,-43,c,mix(c,pale,.39),b),ink,3)
    lines([[0,-47],[0,-143]],ink,1.7)
    for(let j=0;j<6;j++){
     let v=-65-j*12
     lines([[-12,v],[0,v-6,12,v]],ink,1.5)
     dot(6,v-5,3.7,tint(i%2?'#ffed9a':'#fff5d9',rand(.21,.7)))
    }
    dot(0,-116,10.4,b,ink,2)
    for(let k=0;k<5;k++)dot(5*cos(k*tau/5),-116+5*sin(k*tau/5),3,choose(rand,stained),ink,1.12)
    move(0,0,1,PI/18)
    dot(0,-134,11.3,c,ink,2.4);dot(0,-134,6.3,'#ffcb4d',ink,1.87)
    poly([0,-116,6,-99,0,-85,-6,-99],b,ink,1.3)
    restore()
    restore()
   }
   dot(0,0,56,'#94273b',ink,6)
   for(let i=0;i<12;i++){
    let a=i*PI/6
    dot(35*cos(a),35*sin(a),15,stained[(i+1)%10],ink,3)
    dot(35*cos(a),35*sin(a),9,'#ffe296',ink,1.8)
   }
   dot(0,0,26,'#e55323',ink,3)
   for(let i=0;i<7;i++)dot(14*cos(i*tau/7),14*sin(i*tau/7),7,'#ffed9b',ink,1.27)
   dot(0,0,9,'#fff6cf',ink,2)
   glow(0,0,235,glowColor,.34,1,'lighter')
   restore()
 }
 function lancet(x,y,w,h,index,seed){
   let r=rng(seed),c=stained[index],b=stained[(index+2)%10]
   move(x,y)
   let shape=[[-w*.5,0],[-w*.5,-h+w*1.12],[-w*.57,-h+w*.46,0,-h],[w*.57,-h+w*.46,w*.5,-h+w*1.12],[w*.5,0]]
   poly(shape,ink,stone,8)
   clip(shape)
   rect(-w*.5,-h,w,h,vgrad(-h,0,c,b,c))
   for(let v=-11;v>-h;v-=20){
    let colors=[c,b,stained[(index+9)%10],pale,mix(c,b,.63)]
    for(let i=-2;i<=2;i++){
     let x=i*w*.2+r(-2,2),y=v+r(-6,4)
     let q=choose(r,colors)
     poly([x-w*.15,y,x,y-13,x+w*.15,y,x,y+11],q,ink,1.34)
    }
   }
   for(let i=-1;i<=1;i++)line(i*w*.32,0,i*w*.32,-h,ink,2)
   for(let y=-38;y>-h+24;y-=57){
    rect(-w*.5,y,w,3,ink)
    dot(0,y,w*.32,choose(r,[c,b,pale]),ink,3)
    for(let i=0;i<5;i++)dot(w*.16*cos(i*tau/5),y+w*.16*sin(i*tau/5),w*.085,choose(r,stained),ink,1.3)
   }
   restore()
   glow(0,-h*.48,w*1.66,c,.48,h/(w*2.2),'lighter')
   restore()
 }
 const walls=paint(()=>{
   rect(0,0,W,H,vgrad(0,737,'#161121','#38202b','#361a20','#6a4229'))
   let r=rng(52)
   for(let j=0;j<71;j++){
     let y=j*11
     for(let i=0;i<38;i++)rect((i-.5*(j%2))*46,y,44,10,tint(choose(r,['#a77359','#261b26','#df945e']),r(.04,.16)))
   }
   for(let d of [-1,1]){
    for(let j=0;j<12;j++){
     let x=800+d*(272+45*j)
     let h=368+j*21
     lancet(x,565+j*6,33+j*1.36,h,d<0?(j%4+5):(j%4),76+j)
     lines([[x-d*41,562+j*6],[x-d*42,583-h],[x,518-h]],'#39232d',5)
    }
   }
   for(let i=-4;i<=4;i++)lancet(800+i*47,580,34,181-abs(i)*6,(i+5)%10,164+i)
   for(let j=0;j<6;j++){
    let w=216+j*7
    lines([[800-w,560],[800-w,237],[800-w,117,678,9,800,-39],[924,9,800+w,117,800+w,237],[800+w,560]],j%2?ink:'#97664a',5)
   }
   rosette(800,224,157,611,'#ff9f52')
   for(let d of [-1,1])for(let j=0;j<7;j++){
    let x=800+d*(515-j*43)
    let y=122-j*19
    poly([x-19,y,x-22,-10,x+17,-10,x+21,y],vgrad(y,-21,'#624330','#100e1b'),ink,3)
    dot(x,y,18,ink,stone,4)
    dot(x,y,9,'#512b22',gold,2)
   }
   for(let i=0;i<7;i++)rect(456-i*16,583+i*9,688+32*i,9,vgrad(583+i*9,592+i*9,'#c3834b','#4b2930','#2a1a26'))
   rect(678,545,244,41,hgrad(678,922,'#72513e','#edbd7c','#71442e'))
   for(let i=0;i<14;i++){
    let x=688+i*17
    rect(x-3,548,8,33,stone,ink,.99)
    dot(x,567,4.8,gold,ink,.83)
   }
   rect(667,537,266,11,gold)
   rect(664,534,272,5,pale)
   for(let j=0;j<82;j++){
     let x=r(630,970),h=r(8,41),y=(x>667&&x<933?535:591)
     rect(x,y-h,2.6,h,'#fff2ad');lamp(x+1.3,y-h-2,1.8,'#ff8a21',.93)
   }
   glow(800,524,229,'#fd7b1f',.36,.52,'lighter')
 })
 const floorArt=paint(()=>{
   rect(0,634,W,288,vgrad(630,910,'#462624','#452821','#68412f','#26151b'))
   let r=rng(612)
   let vp=614
   function pt(x,p){return [800+x*p, vp+288*p]}
   for(let i=0;i<12;i++){
    let a=.072+.93*pow(i/12,2),b=.072+.93*pow((i+1)/12,2)
    for(let j=-floor(6/a)-1;j<=ceil(6/a)+1;j++){
     let p=[pt(j*155,a),pt((j+1)*155,a),pt((j+1)*155,b),pt(j*155,b)]
     poly(p,tint((i+j)%2?'#9b6144':'#342129',r(.18,.58)),'#160d1b',.51+b)
     lines([p[0],p[1]],'#a06d51',.5+b)
    }
   }
   clip([0,638,1600,638,1600,913,0,913]);get().globalCompositeOperation='screen';get().globalAlpha=.272
   get().translate(0,958);get().scale(1,-.5);img(walls);restore()
   for(let j=0;j<1426;j++){
    let x=r(0,1600),y=r(640,910)
    rect(x,y,r(2,97),r(.24,1.21),tint(choose(r,['#fab264','#1e0f11','#6d4026']),r(.04,.28)))
   }
 })
 function column(x,y,s,d,sh){
   move(x,y,s)
   get().scale(d,1)
   let c=d>0?'#442e30':'#322235',a=d>0?'#e0ac71':'#e5b390'
   glow(4,8,142,'#100817',.88,.32,'source-over')
   poly([-76,0,-55,204,86,222,77,0],vgrad(0,167,'#130f17a9','#3d172000'))
   for(let i=0;i<7;i++){
    let q=(i-3)/3,px=q*38,pw=24+jitter(i)
    let f=hgrad(px-pw*.56,px+pw*.5,mix(c,'#0a0b16',sh*.73),mix(a,c,sh+.19),c,'#180f19')
    rect(px-pw*.55,-642,pw,643,f)
   }
   function jitter(i){return 4*sin(i)}
   for(let i=0;i<5;i++){
    let v=-581-i*9
    rect(-60-i*2,v,120+i*4,10,hgrad(-58,60,c,stone,a,c,ink))
    rect(-61-i*2,v+7,122+i*4,3,'#201321')
   }
   for(let j=0;j<4;j++){
    let u=60+j*7
    rect(-u,-51+j*13,u*2,15,hgrad(-u,u,'#22151c',mix(a,c,.3),c,'#130e16'))
    rect(-u,-40+j*13,u*2,4,'#301b1d')
   }
   for(let j=0;j<3;j++){
    let v=-599-j*9
    for(let dir of [-1,1]){
     let p=[[dir*(30+j*10),v],[dir*(67+j*7),v-88,dir*(208+j*7),-816,dir*381,-886-j*22]]
     lines(p,'#0b0a15',24)
     lines(p,j===1?a:c,14)
     lines(p,'#654335',6)
    }
   }
   for(let i=0;i<11;i++){
    let x=-54+i*11
    poly([x-5,-593,x,-570,x+5,-593],i%2?c:gold)
   }
   restore()
 }
 function censer(x,y,angle,t){
   move(x,y,.96,angle)
   let metal=hgrad(-66,67,'#382423','#c78637','#fff1ad','#ac6a26','#341f20','#95502b')
   let rim=hgrad(-92,94,'#2b1a17','#ad5720','#e99f34','#ffe192','#854015','#351912','#c37636')
   for(let s of [-1,1]){
    line(0,-248,s*76,0,'#422726',4)
    line(0,-248,s*76,0,'#d4ad66',1.65)
    for(let i=0;i<38;i++){
     let u=i/38
     ell(76*s*u,-248*(1-u),2.41,4.47,null,i%2?'#673a17':'#f4c978',1.18,-s*.28)
    }
   }
   for(let j=0;j<86;j++){
    let v=-248-j*7
    ell(0,v,j%2?3:1.4,5.3,null,'#41241a',3.5);ell(-.88,v,j%2?3:1.4,5.3,null,'#e4a952',1.72)
   }
   dot(0,-243,10,null,'#733e21',6)
   dot(0,-243,9,null,'#f2bf62',2.2)
   line(0,-239,0,-121,'#562f14',4);line(-1,-239,-1,-121,'#eab447',1.6)
   poly([[0,-142],[-15,-116,-21,-85,-43,-65],[-66,-42,-70,-29,-69,-8],[69,-8],[70,-29,66,-42,43,-65],[21,-85,15,-116,0,-142]],metal,'#58301a',3)
   for(let i=1;i<7;i++){
    let v=-128+i*16,u=5+i*8.7
    rr(-u,v,u*2,5,2,metal,'#3c2514',1.4)
    for(let k=-i;k<=i;k++){
     let x=u*k/(i+1)
     ell(x,v+9,3.2,3.8,'#452619','#da8630',1.2)
     if((k+i)%2===0)dot(x,v+9,1.6,'#ff9928')
    }
   }
   for(let d of [-1,1]){
    dot(d*75,-8,10,null,'#422417',7)
    dot(d*75,-8,10,null,'#eeb762',3)
   }
   poly([[-78,-5],[-79,47,-41,72,-18,81],[-9,97,-21,101,-23,106],[23,106],[21,101,9,97,18,81],[41,72,79,47,78,-5]],rim,'#3c1c18',4)
   for(let i=-6;i<=6;i++){
    let u=i/6
    lines([[u*71,6],[u*67,43,u*36,61,u*17,78]],'#793014',3.5)
    lines([[u*71-2,6],[u*67-2,43,u*36-2,61,u*17-2,78]],'#f7b33d',1.9)
   }
   for(let i=-5;i<=5;i++)dot(i*12,19,3.7,'#682a19','#f4b64b',1.7)
   for(let [v,w] of [[-22,73],[-13,84],[-5,87],[4,80],[73,28],[79,22],[106,27]]){
    rr(-w,v,w*2,7,3,rim,'#47251c',1.2)
    line(-w*.82,v+1,w*.43,v+1,'#fdd378',1.34)
   }
   glow(-11,-33,69,'#f97616',.4,1,'lighter')
   glint(-39,-7,121,'#ffbb52',.51+.41*sin(t*20))
   restore()
 }
 function motion(t){
   let a=-.47*cos(10.21*t+.06)
   return [800+1199*sin(a),-605+1199*cos(a),-a]
 }
 const vapour=surface()
 function draw(t){
   let power=.12+.92*sstep(.07,.54,t)-.44*sstep(.79,1,t)
   let z=1+.07*t
   move(-56*t,-43*t,z)
   img(walls);img(floorArt)
   for(let d of [-1,1])column(800+d*278,649,.819,d,.24)
   glow(800,235,537,'#ffb130',.28*power,.89,'lighter')
   for(let i=0;i<41;i++){
    let u=i-20,x0=800+u*7+11*sin(i*34),y0=239+94*sin(i*29)
    let a=(t-.5)*455
    let x=x0+u*22+a,y=769+66*cos(i*41)
    let c=stained[(i+3)%10]
    let width=86+35*cos(i*36)
    save();get().globalCompositeOperation='lighter'
    poly([x0-18,y0,x0+17,y0,x+width,y,x-width,y],lin(x0,y0,x,y,tint(c,.108*power),tint(c,.048*power),tint(c,.003*power)))
    restore()
    glow(x,y,width*1.42,c,.23*power,.26,'lighter')
   }
   for(let d of [-1,1])column(800+d*471,748,1.16,d,.41)
   for(let d of [-1,1])column(800+d*746,862,1.64,d,.63)
   let [x,y,angle]=motion(t)
   use(vapour,()=>{
     get().clearRect(0,0,W,H)
     let r=rng(815)
     for(let j=0;j<164;j++){
      let a=mod(t*r(.72,1.46)+r(),1),[u,v]=motion(t-a*.26)
      let du=a*(91*sin(7*a+13*t)+r(-93,113)),h=a*r(240,448)
      glow(u+du+r(-46,46),v-h-36,24+95*a,'#eddaba',.148*(1-a),1.18,'screen')
     }
   })
   img(vapour)
   glow(x,812,181,'#1b0b0b',.73,.24,'source-over')
   save();get().globalAlpha=.24;get().filter='blur('+max(1,5*sx)+'px)'
   get().translate(0,1558);get().scale(1,-1)
   censer(x,y,angle,t)
   restore()
   censer(x,y,angle,t)
   let r=rng(407)
   for(let j=0;j<648;j++){
    let x=mod(r()*1760+t*r(12,179)+24*sin(t*8+j),1760),y=mod(r()*967-t*r(26,156),967)
    let a=power*(.18+.76*(.5+.5*sin(t*19+j*68))**2)
    dot(x,y,r(.41,2.7),tint('#ffe5a4',a))
   }
   restore()
 }
 return {draw,core:139,glow:.45,grain:3.63,vignette:.36}
}
