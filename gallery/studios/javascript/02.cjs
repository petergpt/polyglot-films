// The last boat left at the jetty.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky}=require('./air.cjs')(K),{water,wake}=require('./water.cjs')(K)
 const sea=561
 const bg=paint(()=>{
   sky({seed:69,horizon:sea,sky:['#030a28','#182059','#50335c','#943f50'],cloudTop:'#090c26',cloudBase:'#3b2e56',rim:'#83446a',sun:[994,426,363,'#595ea3',.66],cloud:.518,thick:.14,stars:526,stretch:.83,roll:.103})
   glow(481,526,399,'#c97a63',.38,.52)
 })
 const lights=['#e28746','#fff6d1','#eec382','#ffb55a']
 function arch(x,y,w,h,f,stroke,a=1){
   let r=w*.5
   poly([[x-r,y],[x-r,y-h+r],[x-r,y-h-r*.33,x+r,y-h-r*.33,x+r,y-h+r],[x+r,y]],f,stroke,a)
 }
 function balcony(x,y,w,edge='#704456'){
   rect(x-3,y+1,w+5,2.6,edge)
   rect(x-2,y+4,w+4,1.8,'#241c32')
   for(let j=0;j<2;j++)rect(x+w*j-.8,y-12,1.6,14,edge)
   rect(x-1,y-10,w+2,1.9,edge)
   for(let i=x+2;i<x+w-1;i+=4){
     rect(i,y-9,1.3,10,edge);ell(i+.5,y-4,1.2,3,edge)
   }
 }
 function palazzo(seed,x,base,w,h,c,cols,levels,first=.66){
   let r=rng(seed),y=base-h,shade=mix(c,'#0d1029',.72),hi=mix(c,'#ffd494',.69),ww=w/cols,hh=h/levels
   rect(x,y,w,h,vgrad(y,base,shade,c,mix(c,'#de7952',.26),shade))
   for(let j=0;j<310;j++)rect(r(x,x+w),r(y,base),r(.4,4),r(1,12),tint(r()<.4?hi:shade,r(.05,.19)))
   for(let j=0;j<levels;j++){
     let yy=base-j*hh
     for(let k=0;k<cols;k++){
       let xx=x+(k+.5)*ww,b=yy-hh*.18,span=ww*r(.47,.57),ht=hh*r(.6,.76)
       arch(xx,b,span+ww*.14,ht+ww*.08,shade,tint(hi,.58),.91)
       let light=r()<first
       let f=light?vgrad(b-ht,b,choose(r,lights),'#ffb452','#ad4a21'):'#10102a'
       arch(xx,b,span,ht,f,'#291527',1.1)
       if(light)glow(xx,b-ht*.5,span*1.6,'#ef742e',r(.19,.4),1.5,'lighter')
       if(j>0){
         rect(xx-.8,b-ht,1.6,ht,shade);rect(xx-span/2,b-ht+span*.54,span,1.6,shade)
         if(w>142){
           for(let d of [-1,1])rect(xx+d*span*.63-ww*.044,b-ht*.82,ww*.092,ht*.81,tint('#160f25',.76))
         }
       }
       rect(xx-span*.69,b,span*1.38,ww*.07,hi)
       if(j>0&&(k+j)%3===0&&ww>28)balcony(xx-ww*.42,b+2,ww*.84,hi)
     }
     rect(x,yy-1,w,3.8,shade);rect(x,yy-2,w,1.3,hi)
   }
   for(let j=0;j<2;j++){
     let t=x+j*(w-ww*.072);rect(t,y,ww*.072,h,shade)
     for(let i=y+4;i<base;i+=5)rect(t,i,ww*.073,1,tint(hi,.38))
   }
   poly([x-2,y-3,x+w*.12,y-r(8,17),x+w*.87,y-r(8,17),x+w+2,y-3],shade)
   for(let i=0;i<4;i++)rect(x-2,y-i*1.5,w+4,1,i%2?shade:hi)
   if(r()<.89){let xx=x+r(.2,.8)*w;rect(xx,y-23,8,21,shade);rect(xx-2,y-24,12,4,c)}
   rect(x,base-3,w,6,'#20132b')
 }
 function basilica(x,y,m){
   move(x,y,m)
   let stone='#b77d65',cold='#584055',bright='#ffcf8e',ink='#291f31',blue='#29314d'
   function column(x,y,w,h){
     rect(x,y-h,w,h,hgrad(x,x+w,bright,stone,cold))
     for(let j of [0,1]){rect(x-2,y-j*h-2,w+4,4,stone);rect(x-2,y-j*h-3,w+5,1.7,bright)}
   }
   function dome(x,y,s,roundness=1){
     move(x,y,s);get().scale(1,roundness)
     let cap=[[ -99,0],[-99,-63,-61,-120,0,-124],[64,-119,99,-61,99,0]]
     poly(cap,rad(-54,-86,146,'#736881','#414869','#222941','#10162a'),'#1b1c32',1.5)
     for(let j=-9;j<=9;j++){
       let d=sin(j*PI/18)
       lines([[d*99,0],[d*99,-47,d*72,-104,0,-124]],'#121a2e',2.2)
       lines([[d*99-1,-1],[d*99-1,-47,d*72-1,-104,-1,-124]],tint('#ffccb1',.42-.25*d),1.22)
     }
     for(let j=0;j<3;j++){
       let v=-6-11*j
       lines([[-98+j*2,v],[0,v+7,98-j*2,v]],tint('#9e7b84',.5),1)
     }
     rect(-13,-150,26,29,hgrad(-13,13,stone,bright,cold))
     for(let j=-1;j<=1;j++)arch(j*8,-128,5,17,'#ffcc81',cold,1.5)
     for(let v of [-123,-148]){rect(-16,v-2,32,4,cold);rect(-17,v-3,34,1.57,bright)}
     poly([[-15,-151],[-12,-165,-5,-162,0,-179],[6,-162,13,-163,15,-151]],blue,stone,1)
     dot(0,-180,3,bright);line(0,-193,0,-180,bright,1);line(-5,-189,5,-189,bright,1)
     glow(0,-139,31,'#ff904e',.45,1.22,'lighter')
     for(let i=-4;i<=4;i++){
       let u=sin(i*PI/9)*94
       rect(u-6,-13,12,16,stone);arch(u,-11,10,9,stone)
       dot(u,-15,3.8,ink,bright,1)
     }
     rect(-103,-3,206,5,cold);rect(-104,-4,208,2,bright)
     rect(-97,1,194,68,hgrad(-97,97,stone,'#e6aa79',cold))
     for(let i=-4;i<=4;i++){
       let v=i*20
       arch(v,54,13,44,cold,bright,1.4)
       arch(v,51,9.2,38,'#ffa349','#24172c',1.2)
       line(v,17,v,50,cold,1);line(v-4,28,v+4,28,cold,1)
       if(i%2===0)glow(v,34,26,'#ee7b3a',.36,1.26,'lighter')
       column(v+8.4,60,4.8,55)
     }
     rect(-102,59,204,10,cold);rect(-105,58,210,4,bright)
     restore()
   }
   palazzo(95,-178,0,348,141,stone,13,4,.31)
   dome(126,-143,.57,1.02)
   for(let q of [-1,1]){
     move(q*147,-125,.78)
     rect(-16,-123,32,125,hgrad(-16,16,cold,stone,cold))
     for(let v of [-112,-75,-34]){
       rect(-19,v,38,5,cold);rect(-20,v-2,40,2,bright)
       for(let x of [-7,7])arch(x,v+33,9,23,ink,stone,.98)
     }
     poly([-18,-125,0,-177,18,-125],blue,stone,1);dot(0,-177,2.6,bright)
     restore()
   }
   dome(0,-227,1.08)
   for(let sign of [-1,1]){
     for(let j=0;j<3;j++){
       let x=sign*(79+j*36),y=-152+j*24
       move(x,y,.9);get().scale(sign,1)
       poly([[-12,20],[-14,-53],[11,-89,30,-50,39,-30],[51,-4,65,8,79,9],[76,20]],stone,cold,3)
       for(let i=0;i<3;i++)dot(10,-36,17-i*4,i%2?stone:cold,bright,1.1)
       column(27,17,10,38)
       restore()
     }
   }
   for(let j=-2;j<=2;j++){
     let u=j*62,v=-141+abs(j)*18
     rect(u-34,v,68,-v,hgrad(u-34,u+34,stone,'#e09962',cold))
     poly([u-39,v+1,u,v-34,u+39,v+1],cold,bright,3.4)
     poly([u-24,v-4,u,v-23,u+24,v-4],stone,ink,1.2)
     arch(u,-9,40,-v-29,ink,bright,2.3)
     arch(u,-10,31,-v-36,j?'#62333a':'#482439',stone,3.2)
     dot(u,v+19,8,ink,bright,2)
     for(let q=-3;q<=3;q++)line(u+q*4,-12,u+q*4,v+48,'#2f20296b',1.25)
     for(let z=-17;z>v+52;z-=15)rect(u-14,z,28,2,'#2f1b274d')
     for(let q=0;q<8;q++)line(u,v+19,u+7*cos(.785*q),v+19+7*sin(.785*q),stone,.86)
     for(let q of [-8,8])dot(u+q,-34,1.1,bright)
     for(let k of [-1,1])column(u+k*25-4,-6,8,-v-14)
     rect(u-35,v+1,70,7,cold);rect(u-36,v,72,2,bright)
     dot(u,v-53,3.2,bright)
     poly([u-5,v-33,u-1,v-55,u+6,v-34],bright)
     glow(u,-12,92,'#ff7e2b',.36,1.5,'lighter')
   }
   for(let j=0;j<5;j++)rect(-195-j*4,-14+j*3,390+j*8,3,j%2?cold:bright)
   restore()
 }
 const stone=paint(()=>{
   let r=rng(72)
   for(let x=-20;x<1630;){
    let w=r(40,92)
    palazzo(floor(x+759),x,sea,w,r(42,98),'#52405b',4,3,.7)
    x+=w
   }
   basilica(1081,sea,.99)
   palazzo(390,1262,sea,137,132,'#73505c',6,3)
   palazzo(165,1379,sea,129,178,'#8e4c44',4,3)
   palazzo(842,1499,sea,130,263,'#765460',4,4)
   palazzo(476,225,sea,129,149,'#854d4c',5,4)
   palazzo(65,78,sea,173,208,'#8e5950',4,4)
   palazzo(632,-69,sea,182,317,'#855252',4,5)
   for(let j=0;j<38;j++){let x=r(0,1600);rect(x,sea-15,2,16,'#100c1e');dot(x+1,sea-15,1.1,'#b78159')}
   for(let j=0;j<52;j++){
    let x=j*31.7,y=sea-r(11,18)
    line(x,sea,x,y,'#1c1a30',1)
    lamp(x,y,r(1.2,2.9),'#ff9341',r(.5,.99))
   }
   rect(0,sea-1,W,1.3,'#362038')
 })
 function shell(t,seed,cx,cy,radius,color,alt,flourish=1){
   let r=rng(seed)
   if(t<-.154||t>.44)return
   if(t<0){
    let v=t/.154+1,px=cx-57*(1-v),py=cy+(sea-cy)*((1-v)*.56+.44*(1-v)*(1-v))
    for(let i=0;i<99;i++){
      let a=r()**2,l=82*a
      dot(px+r(-.09,.09)*l-.14*l,py+l,r(.42,1.8),tint('#ffb655',1-a))
    }
    lamp(px,py,3.1);glow(px,py,42,color,.66,1,'lighter')
    return
   }
   let a=t*4.03,k=1-exp(-4.1*a),life=clamp(1-a*.74)
   glow(cx,cy+23*k,radius*1.51,color,.45*life*life,1,'lighter')
   glow(cx,cy,96,'#ffdda1',.8*exp(-29*a),1,'lighter')
   save();get().globalCompositeOperation='lighter'
   for(let i=0;i<282;i++){
     let theta=r(0,tau),z=r(-1,1),dist=sqrt(1-z*z)*radius*(i%4?r(.64,1):r(.14,.64)),vx=cos(theta)*dist,vy=sin(theta)*dist
     let col=i%4?color:alt,end=r(.6,1.42),size=r(.57,1.79)*(1+z*.19),w=clamp((end-a)*2.8)
     let twinkle=.74+.26*sin(a*38+r(0,15))
     if(w<=0)continue
     function point(f){let d=1-exp(-f*4.1);return [cx+vx*d+f*10,cy+vy*d+f*f*radius*.4]}
     let q=point(a)
     let tail=min(a,.194+flourish*a*.241)
     for(let l=0;l<4;l++){
       let q0=point(a-tail*l*.25),q1=point(a-tail*(l+1)*.25)
       line(...q0,...q1,tint(col,w*(4-l)*.15*twinkle),size*(1-.185*l))
     }
     dot(...q,size*1.32,tint(i%2?'#fff5d1':col,w*twinkle))
   }
   restore()
 }
 function gondola(t){
   let x=763+117*sin(t*2.2-.68),y=764+8*sin(10.6*t)
   move(x,y,1.08,sin(t*8)*.017-.039)
   let dark='#080918',teak='#47232a',brass='#d9994d'
   glow(-24,4,329,'#08091a',.94,.16,'source-over')
   let waveRand=rng(328)
   for(let j=1;j<=74;j++){
    let r=waveRand(),xx=sin(j*3+t*8)*9+r*5
    let w=(277-j*1.45)*(.82+r*.24)
    let h=j*.97-6
    line(xx-w,h,xx+w,h,tint('#080c1c',.76*(1-j/75)),1.84)
   }
   for(let j=0;j<31;j++){
    let w=231+55*sin(j*51)+j*2
    line(-w+33*sin(j*775+t*7),5+j*3,w,5+j*3,tint('#080c20',.55*(1-j/31)),2.6)
   }
   poly([[-382,-134],[-344,-68,-224,-70,-79,-61],[110,-62,253,-45,367,-153],[347,-91,285,-38,211,-13],[62,29,-218,1,-295,-40],[-357,-68,-375,-99,-382,-134]],vgrad(-141,9,'#513046','#131123','#060c17'),dark,5)
   lines([[-376,-117],[-311,-64,-152,-60,-24,-57],[176,-55,291,-71,361,-139]],brass,2.4)
   poly([[-315,-75],[-124,-95,122,-80,290,-86],[213,-53,61,-45,-29,-55],[-183,-52,-295,-60,-315,-75]],teak,dark,4)
   for(let k=-3;k<4;k++)line(k*72-9,-79,k*72+18,-58,'#754434',3)
   for(let q of [-149,-82,-14]){
     rr(q,-112,52,47,13,'#571931','#1c0d1c',4)
     rr(q+5,-107,42,31,13,'#942232','#d28f4e',1.1)
     dot(q+25,-92,3,brass);rect(q-4,-76,62,8,teak)
   }
   for(let k=-4;k<5;k++){
    let u=k*54,v=-35-k*k*.8
    poly([u-11,v,u,v-4,u+11,v,u,v+5],k===0?brass:'#a75d38')
   }
   vec('M350 -113 Q373 -166 362 -174 Q394 -172 400 -163 Q381 -165 377 -143 L362 -91 L347 -73 L331 -75 L354 -104 Z',hgrad(338,393,'#764945','#ffe190','#97543c'),dark,1.3)
   for(let j=0;j<6;j++)line(361+j*2,-107-j*7,381+j*2,-105-j*7,'#eac381',4.7)
   line(-330,-59,-374,-157,dark,6)
   line(-339,-85,-349,-114,'#cb905b',2)
   line(-340,-113,-317,-127,teak,5)
   line(-300,-66,53,-96,'#3c1f23',7);line(-299,-68,53,-98,'#96633f',2)
   line(-216,-75,-212,-177,brass,3)
   lines([[-212,-177],[-211,-203,-178,-195,-180,-177]],brass,3)
   move(-180,-177,1,.061*sin(9*t))
   line(0,0,0,14,dark,1.7)
   rr(-12,14,24,35,5,'#ee8b38',dark,2)
   rect(-9,17,18,28,'#ffcf65')
   for(let i=-10;i<12;i+=10)line(i,15,i,49,teak,2)
   poly([-17,15,-6,6,6,6,17,15],dark)
   rect(-15,48,30,5,dark)
   glow(0,32,118,'#f9671c',.6,1.11,'lighter')
   lamp(0,33,7,'#ffa946',.82)
   restore()
   glow(-162,-85,98,'#f27325',.42,.42,'lighter')
   restore()
   for(let j=0;j<27;j++){
    let yy=y+11+j*6+sin(j*21+t*8)*2,xx=x-191+32*sin(j*971+t*5)+17*sin(j*19+t*9)
    line(xx-j*.5,yy,xx+31*sin(j*91+1)+17,yy,tint('#ffb450',.51*(1-j/27)),2.6)
   }
   wake(x-254,y-28,-146,14,492,t,'#c99389',.34)
   return [x+337,y-108]
 }
 function post(x,y,h,s,t){
   let seed=rng(295)
   for(let j=0;j<54;j++){
    let vy=y+j*2-2,xx=x+sin(j*1.2+t*9)*(1+j*.64)+seed(-3,3),w=s*seed(11,19)
    line(xx-w,vy,xx+w,vy,tint(j>23?'#79606d':'#190e1b',.91*(1-j/61)),2.31)
   }
   for(let i=0;i<4;i++)ell(x,y+1,19*s+i*7,3+i*2,null,tint('#d8bbd7',.36-.091*i),.96)
   ell(x,y,16*s,3.8,'#0e0b1a')
   move(x,y,s)
   rect(-15,-h,30,h,hgrad(-15,15,'#141325','#804040','#381c28','#090b1b'))
   for(let i=0;i<h/65;i++){
    let yy=-h+i*65
    poly([[-15,yy+17],[0,yy+7,15,yy+2],[15,yy+26],[2,yy+31,-15,yy+42]],hgrad(-15,15,'#564353','#a28274','#1d1827'))
   }
   ell(0,-h,15,4,'#ba8051')
   poly([-18,-h,0,-h-51,18,-h],hgrad(-17,16,'#332237','#c88f49','#342133'))
   dot(0,-h-53,5.9,'#db9351')
   for(let i=0;i<5;i++)rr(-16,-h*.49+i*5,32,4,2,i%2?'#160d1a':'#73402f')
   restore()
 }
 function draw(t){
   img(bg)
   shell(t+.068,41,386,282,159,'#ff724b','#bde9ff')
   shell(t-.178,92,677,201,176,'#8eeaff','#e48cff')
   shell(t-.395,285,1308,201,138,'#f78ecc','#ffb16c')
   shell(t-.527,17,432,215,181,'#ff526c','#b07dff')
   shell(t-.708,614,778,276,213,'#ffbc54','#fb548e',1.5)
   shell(t-.79,37,1224,162,149,'#92e9ff','#ff5c8f')
   shell(t-.884,45,264,318,120,'#ff9b44','#fff29a')
   img(stone)
   let tx=1416-928*t,ty=582+sin(13*t)*2
   water(t,sea,{tintColor:'#171942',tintNear:'#09273b',near:.52,wave:1.31,lit:1.13,refraction:1.44,speed:1.13})
   let r=rng(391)
   for(let i=0;i<33;i++){
    let xx=tx+sin(i*9+t*6)*2,yy=ty+i*1.6
    line(xx-69,yy,xx+79,yy,tint(i<8?'#1f1728':'#ffbd61',(.64-i*.019)*r(.38,1)),1.95)
   }
   move(tx,ty)
   poly([-82,-15,94,-15,74,1,-62,1],'#241b29')
   rect(-64,-29,116,15,'#955841')
   for(let i=-60;i<50;i+=8)rect(i,-26,5.6,9,'#ffba60')
   rect(-66,-32,122,4,'#28182b');rect(23,-42,26,12,'#463241')
   lamp(-63,-24,2.7,'#ff5d37');lamp(48,-25,2.5,'#ffe781')
   restore()
   
   wake(tx+62,ty,286,18,935,t,'#d4937b',.5)
   let [xx,yy]=gondola(t)
   wire(xx,yy,1396,631+8*sin(t*3),41,'#0c0b17',4.5)
   post(1392,825,368,1.18,t)
   post(1530,930,515,1.46,t)
   post(51,881,384,1.31,t)
   wire(1389,617,1542,594,44,'#190d18',7.7)
 }
 return {draw,glow:.42,core:130,vignette:.31,grain:3.37}
}
