// Westminster, as if a camera were flying backwards past the clock.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,city}=require('./air.cjs')(K),{water}=require('./water.cjs')(K)
 const base=paint(()=>{
   sky({seed:616,horizon:559,sky:['#07091a','#192442','#314469','#514160'],cloudTop:'#0c1322',cloudBase:'#2c3155',rim:'#526295',sun:[459,287,532,'#35518d',.58],cloud:.451,stretch:1.25,thick:.17,turbulence:.97})
 })
 const skyline=paint(()=>{
   city({seed:450,base:514,bottom:580,h:128,w:54,step:8,shape:x=>.54+.74*sin(x*.007)**2,dark:'#1d2542',light:'#325875',window:['#f7bb86','#92ecfa','#ce8350'],lit:.49})
   move(796,523)
   poly([-42,-22,14,-213,49,-29],'#294366','#6789a4',1.22)
   poly([-42,-21,14,-213,-6,-31],'#142440')
   for(let j=1;j<30;j++){
    let v=-217+j*6
    line(13-j*1.64,v,13+j*1.04,v,j%2?'#649da9':'#446270',1.23)
   }
   lamp(14,-213,1.56,'#ff3333')
   restore()
   city({seed:181,base:542,bottom:569,h:65,w:39,step:7,dark:'#121b31',light:'#314663',lit:.49})
   rect(0,541,W,27,'#09142b')
   for(let j=0;j<84;j++)lamp(19*j,541,1.37,j%2?'#ff9c4a':'#ecaf46',.76)
 })
 function wheel(t){
   move(311,419)
   get().scale(.88,1)
   for(let v of [-1,1])line(v*81,129,0,0,'#728a97',4.7)
   for(let j=0;j<4;j++)dot(0,0,121+j*2.65,null,j%2?'#7ab5db':'#284572',1.7)
   for(let j=0;j<64;j++){
    let a=j*PI/32+t*.18
    line(0,0,126*cos(a),126*sin(a),'#899fd479',.77)
    if(j%2===0){dot(127*cos(a),127*sin(a),4,'#88a7c4','#222538',1.3);lamp(128*cos(a),128*sin(a),1.7,'#5ac7fb')}
   }
   dot(0,0,8,'#97b4e0');restore()
 }
 function bridge(t){
   let iron='#112c36'
   for(let i=-1;i<7;i++){
    let u=239*i
    poly([[u,633],[u,753],[u+31,638,u+198,639,u+239,753],[u+239,633]],iron)
    lines([[u,728],[u+56,638,u+176,638,u+239,728]],'#6b9294',4.7)
    rect(u-13,638,28,123,'#112939')
    for(let j=-2;j<3;j++)line(u+j*5,644,u+j*5,763,'#294951',1.27)
    for(let j=1;j<10;j++){
     let x=23.9*j,y=658+((j-5)/5)**2*65
     line(u+x,645,u+x,y,'#406068',2)
    }
    lamp(u,644,4,'#e0853f')
    glow(u,753,42,'#ff7433',.46,1.78,'lighter')
   }
   rect(0,624,W,23,'#183b3d')
   for(let i=0;i<5;i++)line(0,625+i*4,W,625+i*4,i%2?'#45615c':'#192535',1.6)
   let r=rng(916)
   for(let j=0;j<14;j++){
    let x=mod(179*j+t*680,2430)-300
    rr(x,612,35,13,4,choose(r,['#1b202a','#662330','#316c79']))
    lamp(x+33,619,2.4,'#ffc765');lamp(x+2,619,1.89,'#ff4231')
   }
   for(let j=0;j<2;j++){
    let x=1009-964*t+j*1026
    rr(x,572,124,55,9,'#aa2630','#651c24',2)
    for(let i=0;i<2;i++){
      let y=577+i*24
      for(let k=0;k<7;k++){
       let u=x+7+k*16
       rr(u,y,13,14,1.5,'#ffe29e')
       if((i+k)%3){dot(u+6,y+8,2.4,'#623e34');rect(u+4,y+10,6,4,'#653d3b')}
       rect(u,y+3,13,1.3,'#652a22')
      }
      rect(x+106,y,12,17,'#401f29')
      rect(x+109,y+1,6,13,'#d2b66a')
      glow(x+62,y+6,99,'#f78034',.34,.24,'lighter')
    }
    rect(x+2,591,119,4,'#951a21')
    rect(x+2,620,118,3,'#491b29')
    for(let i of [21,99]){dot(x+i,625,7.8,'#0d1722');dot(x+i,625,3.8,'#80443a')}
    lamp(x+119,615,1.9,'#ff482a')
    lamp(x+4,616,3,'#ffcb7a')
    glow(x+54,781,87,'#e43e2a',.27,1.3,'lighter')
   }
   for(let j=0;j<12;j++){
    let x=j*141+16
    line(x,625,x,572,'#091320',3)
    for(let i=-1;i<=1;i++)lamp(x+i*7,563+abs(i)*8,3.4,'#ffab5e',.89)
   }
 }
 function bolt(t){
   let phase=t-.682,light=phase<0?0:exp(-phase*12)
   if(light>.01){
    glow(606,169,694,'#7693ff',light*.88,1,'lighter')
    let r=rng(448)
    function thread(x,y,steps,dx,w){
      let pts=[[x,y]]
      for(let j=0;j<steps;j++){
       x+=r(-13,13)+dx;y+=r(3,9)
       pts.push([x,y])
       if(w>1&&r()<.18)thread(x,y,floor(r(8,29)),r(-5,6),.77)
      }
      lines(pts,tint('#668aff',light*.18),w*8)
      lines(pts,tint('#8eb7fa',light*.69),w*2.4)
      lines(pts,tint('#fafbff',light),w)
    }
    thread(648,-8,94,-1.3,2.36)
   }
   return light
 }
 const towerSkin=paint(()=>{
   move(447,1418)
   let dark='#122134',gold='#bd874c',bright='#ebca75',rust='#74442e'
   rect(-369,-425,738,2117,hgrad(-374,379,'#201e29','#653b2c','#443039','#231f2d'))
   // Lead-clad pyramidal roof
   poly([-377,-623,-126,-967,126,-967,377,-623],hgrad(-375,375,'#0c1c2d','#335365','#142532','#0b1826'))
   for(let j=-10;j<=10;j++)line(36*j,-627,12*j,-961,j%2?'#405769':'#1d3643',2.4)
   for(let i=0;i<18;i++){
    let v=-631-18*i,w=360-12*i
    line(-w,v,w,v,i%3?'#1f2c3b':'#567383',1.4)
   }
   for(let j of [-1,1])for(let i=0;i<4;i++){
    let x=j*(211+i*41)
    poly([x-19,-614,x,-722-i*11,x+19,-614],dark,gold,3)
    dot(x,-722-i*11,5,bright)
   }
   rect(-124,-1065,248,100,rust)
   for(let j=-4;j<=4;j++)rect(j*25-6,-1057,12,84,dark,gold,3)
   poly([-152,-1065,-29,-1258,29,-1258,152,-1065],dark,bright,4)
   for(let j=-3;j<=3;j++)line(46*j,-1066,9*j,-1255,gold,4.6)
   rect(-164,-1073,328,14,gold);rect(-139,-973,278,11,bright)
   poly([-31,-1256,0,-1389,31,-1256],gold,bright,2)
   dot(0,-1388,8,bright)
   rect(-372,-625,744,222,hgrad(-391,364,'#382835','#9a603b','#4e3032'))
   for(let j=-8;j<=8;j++){
    let x=j*41
    rect(x-14,-579,28,156,dark,gold,3)
    poly([x-15,-580,x,-610,x+15,-580],dark,gold,3)
    rect(x-5,-571,10,145,'#542d25')
    for(let i=0;i<4;i++)rect(x-10,-563+i*33,20,5,'#c47a40')
   }
   for(let side of [-1,1]){
    let x=side*362
    for(let i=-432;i<1660;i+=41){
     rect(x-43,i,86,37,rust,dark,2)
     poly([x-29,i+19,x,i,x+29,i+19,x,i+37],dark,gold,2.7)
     dot(x,i+19,5,bright)
    }
    for(let j=-2;j<=2;j++)rect(x+j*19-3,-431,6,2094,j%2?gold:'#412934')
    poly([x-44,-422,x,-591,x+44,-422],rust,gold,4)
    dot(x,-594,5,bright)
   }
   for(let v of [-645,-416,-371,359,393,554,972,1238,1438]){
    for(let j=0;j<4;j++)rect(-410,v+j*8,820,7,[gold,dark,rust,bright][j])
   }
   for(let j=-7;j<=7;j++){
    let x=j*43
    rect(x-19,590,38,1088,dark,gold,3)
    for(let i=0;i<39;i++)rect(x-11,610+i*26,22,18,i%3===0?'#fbad5a':'#413244')
    poly([x-19,563,x,496,x+19,563],dark,gold,2)
    dot(x,548,6,bright)
    for(let i=0;i<3;i++)dot(x,443+i*14,4.8,gold)
   }
   // Gothic corner devices and radial dial tracery
   for(let d of [-1,1])for(let e of [-1,1]){
    let x=sideX(d),y=e*279
    function sideX(a){return a*257}
    dot(x,y,56,dark,gold,8)
    for(let i=0;i<8;i++)dot(x+32*cos(i*PI/4),y+32*sin(i*PI/4),12,rust,bright,3.4)
    dot(x,y,15,bright)
   }
   for(let i=0;i<7;i++)dot(0,0,335-i*7,i%2?gold:dark,i%2?bright:rust,2)
   dot(0,0,287,rad(-54,-78,329,'#ffe9a1','#fff4be','#ffb74f'))
   for(let i=0;i<60;i++){
    move(0,0,1,i*PI/30)
    line(0,-282,0,-270,dark,4)
    line(0,-179,0,-147,'#824e38',2)
    line(0,-277,0,-288,rust,1.4)
    if(i%5===0){
     poly([-10,-254,0,-271,10,-254,10,-209,0,-188,-10,-209],dark,rust,2)
     dot(0,-244,3,bright)
     polygonOrnament()
    }else{
     dot(0,-263,2.5,dark)
     line(0,-216,0,-232,'#734535',2)
    }
    if(i%2===0){
     lines([[0,-35],[-9,-94,-15,-141,0,-161],[15,-141,9,-94,0,-35]],'#58402f',2.4)
     dot(0,-183,4,bright,dark,1.86)
    }
    restore()
   }
   function polygonOrnament(){
    for(let d of [-1,1]){
     lines([[d*5,-210],[d*26,-214,d*9,-249,d*26,-251],[d*31,-229,d*31,-207,d*5,-210]],dark,3.38)
    }
   }
   for(let r of [37,49,101,168,178,190,199,268,281,292])dot(0,0,r,null,dark,r>151?4.76:2.26)
   for(let i=0;i<144;i++){
    let a=i*PI/72
    dot(309*cos(a),309*sin(a),3.6,i%2?dark:bright)
   }
   restore()
 },894,3110)
 function hand(a,length,w){
   move(0,0,1,a)
   let dark='#0f1b2c'
   poly([0,-length,-w*.65,-length+57,-w*.31,-length+73,-w*.58,-87,-w,12,-w*.56,41,0,83,w*.61,41,w,12,w*.59,-87,w*.32,-length+73,w*.65,-length+57],dark,'#57342b',2)
   dot(0,-length+66,w*.74,dark);dot(0,-length+66,w*.31,'#ffc466')
   restore()
 }
 function draw(t){
   let a=sstep(0,1,t),flight=1.12-.116*a
   img(base)
   let flash=bolt(t)
   move(-59*(1-a),-34*(1-a),flight)
   img(skyline);wheel(t)
   save();get().resetTransform();water(t,level(flight,a),{tintColor:'#1d2c45',tintNear:'#040d1c',near:.72,wave:1.61,speed:2.12});restore()
   bridge(t)
   restore()
   if(flash>.01)rect(0,0,W,H,tint('#accaff',flash*.16))
   let s=.95-.635*a,x=1017+148*a,y=435+45*a
   move(x,y,s,-.06*(1-a))
   let minute=-17*(1-sstep(0,.692,t))
   // Narrow return wall, darker than the face looking into the storm.
   clip([345,-628,548,-671,563,1604,345,1604])
   get().transform(.197,-.058,0,1,452,-18)
   img(towerSkin,-447,-1418)
   hand(minute*PI/360,195,18);hand(minute*PI/30,267,10)
   rect(-476,-687,982,2410,'#080f27a6')
   restore()
   poly([327,-619,529,-667,123,-949,45,-981],'#102034')
   for(let i=0;i<7;i++)line(362+23*i,-649-3*i,94+5*i,-942,'#23394c',2)
   img(towerSkin,-447,-1418)
   hand(minute*PI/360,195,18)
   hand(minute*PI/30,267,10)
   dot(0,0,31,'#131b26','#624127',4)
   dot(0,0,17,'#ae7f40','#f2c16b',3)
   glow(0,0,458,'#ff9b3a',.16+.18*flash,1,'screen')
   glint(0,-178,213,'#ffd461',flash*.76)
   restore()
   let r=rng(752)
   for(let i=0;i<1117;i++){
    let z=r(.29,1.61),x=mod(r(0,1750)-t*z*873,1750)-47,y=mod(r(0,1060)+t*z*4115,1060)-76
    line(x,y,x-5*z,y+24*z,tint('#d0e9ff',(r(.026,.151)+flash*.15)*z),.69*z)
   }
   function level(s,a){return 560*s-34*(1-a)}
 }
 return {draw,core:145,glow:.37,grain:3.27,vignette:.32}
}
