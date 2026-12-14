// Night rain outside the cinema. A black and yellow auto catches the edge of a puddle.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,city}=require('./air.cjs')(K),{water}=require('./water.cjs')(K)
 const ground=567
 function shop(x,y,s,d,seed,face){
   let r=rng(seed)
   move(x,y,s);get().scale(d,1)
   let dark='#081d2a',paintC=choose(r,['#32494a','#442d36','#384359','#311b29','#123440'])
   poly([0,0,353,-63,353,-602,0,-803],hgrad(0,357,paintC,dark))
   for(let j=1;j<10;j++){
     let v=-78*j
     line(0,v,353,-39+.81*v,'#0d212c',8)
     if(j<3)continue
     for(let k=0;k<5;k++){
       let u=10+k*68,h=v*(1-u*.00051)-u*.111
       poly([u,h+12,u+49,h+18,u+49,h+65,u,h+62],r()<.24?choose(r,['#cb8749','#7fa493','#a78361']):'#091723')
       line(u+17,h+14,u+17,h+60,paintC,3)
       line(u+36,h+16,u+36,h+61,paintC,3)
       line(u-4,h+56,u+58,h+62,'#0b1621',5)
     }
   }
   for(let j=0;j<5;j++){
     let u=j*82
     line(u,-25,u,-600,'#1b242a',7)
     line(u,-25,u,-600,'#a09b8152',2)
   }
   rect(5,-187,340,155,'#09121b')
   for(let j=0;j<17;j++){
     let xx=j*19
     rect(xx,-145,17,99,vgrad(-145,-36,choose(r,['#f4aa4f','#c8793b','#b2ddaf']), '#442636'))
     for(let k=0;k<7;k++){
       let u=xx+r(-1,11),yy=r(-116,-56)
       rect(u,yy,r(2,5),r(8,19),choose(r,['#254749','#446248','#be3733','#302539']))
     }
   }
   rect(3,-75,337,44,'#4c2633')
   for(let j=0;j<91;j++){
    let u=r(10,318),v=-77-r(0,9)
    dot(u,v,r(3,7),choose(r,['#ffcb44','#f0622f','#ee351c','#764d29','#f9ab36','#a9aa4d']))
   }
   for(let i=0;i<6;i++)rect(i*68,-188,5,161,'#131720')
   for(let j=0;j<10;j++){
     let u=j*34,v=-197+j*3.4
     poly([u,v,u+35,v+3,u+67,v+55,u+33,v+54],j%2?mix(face,'#1a1727',.16):'#caaa6c')
     poly([[u+33,v+52],[u+67,v+55],[u+65,v+74,u+33,v+68]],j%2?mix(face,'#2b1926',.32):'#e4b169')
     if(j%2===0)lamp(u+47,v+71,4.4,'#ffad52')
   }
   if(r()<.8&&seed!==255&&seed!==152){
     let x=301
     rect(x,-472,59,284,'#08191b','#171122',5)
     rr(x+5,-466,49,270,18,'#4d2934',face,4)
     for(let j=0;j<4;j++){
       let u=-423+j*60
       dot(x+29,u,18,null,face,2)
       poly([x+29,u-12,x+39,u,x+29,u+11,x+18,u],null,'#ffaf54',3)
       glow(x+29,u,69,face,.52,1,'lighter')
     }
   }
   for(let i=0;i<5;i++)rect(r(0,280),-r(69,296),2,r(60,140),'#121928')
   restore()
 }
 function shade(x,y,r,color){
   let dark='#0c1822'
   move(x,y)
   rect(-2,-r*.98,4,r, dark)
   poly([[-r,-r*.72],[0,-r*1.44,r,-r*.72]],color,dark,1.6)
   for(let j=-5;j<5;j++){
    let x=j*r/5,l=r/5
    poly([[0,-r*1.1],[x,-r*.7],[x+l*.55,-r*.82,x+l,-r*.7]],j%2?color:mix(color,'#fff8d5',.43))
   }
   dot(0,-r*1.09,2.2,dark)
   restore()
 }
 const street=paint(()=>{
   sky({horizon:ground,seed:164,sky:['#092337','#086482','#277781','#bbafa0'],sun:[765,329,381,'#74bdaf',.69],cloud:.43,cloudTop:'#092435',cloudBase:'#355f6c',rim:'#79b0ad',stretch:1.3})
   city({seed:938,base:550,h:289,w:93,step:11,dark:'#214456',light:'#4d868e',lit:.3,window:['#a7dacb','#c8cc9d','#d59f77'],floors:.65})
   rect(0,112,W,470,vgrad(109,566,'#4ca19400','#4ca59cb9'))
   city({seed:63,base:552,bottom:ground,h:214,w:69,step:8,dark:'#183743',light:'#5e847d',lit:.28,window:['#f3cc92','#d69167'],cluster:true,shape:x=>.41+abs(x-780)/512})
   rect(0,236,W,352,vgrad(222,570,'#abbfc000','#c0a884c9'))
   let r=rng(672)
   for(let i=0;i<6;i++){
     let s=[.137,.214,.329,.49,.75,1.14][i],x=776-s*777,y=520+s*88
     shop(x,y,s,1,250+i,choose(r,['#f84137','#fa492b','#ff8927','#098f72']))
     shop(1552-x,y,s,-1,150+i,choose(r,['#dc4a38','#ec436a','#147467']))
   }
   // Cinema corner. The fan and running bulbs mark the entrance.
   move(1289,276,1.08,-.044)
   poly([[-230,60],[-91,-181,185,-142,290,-65],[320,62]],'#14232c','#af5437',4)
   for(let j=0;j<27;j++){
     let a=j*PI/26
     line(0,11,189*cos(a),12-121*sin(a),j%2?'#be5741':'#fba546',2.7)
   }
   for(let i=0;i<4;i++){
    let rr=86-i*16
    ell(0,2,rr,rr*.84,i%2?'#721f2a':'#442331','#ffb73d',3)
   }
   dot(0,-19,18,'#f62d11','#ffed9f',4)
   glow(0,-14,135,'#fa3a14',.53,1,'lighter')
   rr(-256,0,597,91,24,'#291520','#fa5039',6)
   rr(-246,11,580,69,19,'#8a3329','#ffcd7b',3)
   for(let j=0;j<19;j++){
    let x=-226+j*29
    poly([x-9,46,x,24,x+9,46,x,67],null,'#ffb158',3)
    dot(x,46,3,'#fff79d')
   }
   for(let i=0;i<58;i++){
    let x=-231+i*10
    dot(x,3,2.5,'#ffc037');dot(x,91,2.5,'#ffb037')
   }
   poly([-256,94,339,94,290,123,-212,121],'#e77234')
   glow(66,68,532,'#ff5b2f',.36,.31,'lighter')
   restore()
   for(let i=0;i<12;i++){
     let x=r(-40,500),yy=r(-50,162)
     wire(x-457,yy,r(1180,1920),yy+r(-331,107),r(121,258),'#0b151f',r(.6,2.7))
   }
   for(let i=0;i<4;i++){
     let x=315+i*141,sc=1/(1+.61*i),yy=540-328*sc
     rect(x-3*sc,yy,7*sc,560-yy,'#112733')
     line(x,yy,x+81*sc,yy-27*sc,'#0e2431',4*sc)
     line(x,yy+32*sc,x+61*sc,yy-19*sc,'#0e2431',2*sc)
     ell(x+81*sc,yy-27*sc,17*sc,6*sc,'#061624')
     ell(x+81*sc,yy-23*sc,14*sc,3*sc,'#ffdb91')
     glow(x+81*sc,yy-20*sc,169*sc,'#ff963b',.53,1.4,'lighter')
     poly([x+67*sc,yy-21*sc,x+94*sc,yy-21*sc,x+203*sc,559,x-38*sc,560],vgrad(yy,555,'#ffa25425','#ed9f4a05'))
   }
   for(let i=0;i<14;i++){
     let x=740+(i%2?-1:1)*r(171,702)
     shade(x,ground+7,52+abs(x-773)*.082,choose(r,['#d97a2e','#166872','#9c2845','#17253d','#ea3340']))
   }
   for(let i=0;i<9;i++){
    let x=r(440,1089)
    rr(x,529,72,40,14,'#0b2027')
    rr(x+8,534,53,18,3,'#4c5654')
    for(let j of [12,59])lamp(x+j,556,3.6,i%2?'#ff341d':'#fff0ac')
   }
   glow(732,456,473,'#a0eed7',.24,.63)
   glow(429,448,293,'#ff5016',.17,1.13,'lighter')
   rect(0,ground,W,H-ground,'#011b23')
 })
 // Driver glimpsed through the headlamp reflections and pale blue glass.
 function auto(x,y,s,t,paintColor='#f1a521'){
   let dark='#061720',black='#07111a',light='#f7df9e',orange='#e66323',steel='#518187'
   move(x,y,s,.015*cos(t*97))
   glow(26,-1,237,'#010616',.99,.209,'source-over')
   function tyre(x,y,rx,ry){
     ell(x,y,rx,ry,black,'#183539',3)
     ell(x+3,y-2,rx*.69,ry*.69,'#1d2930',steel,2)
     ell(x+4,y-2,rx*.49,ry*.49,hgrad(x-9,x+17,'#262e31','#b9b494','#272631'))
     ell(x+4,y-2,rx*.29,ry*.29,'#14232b')
   }
   tyre(166,-44,28,38);tyre(65,-44,28,36)
   poly([[-144,-80],[-153,-189,-139,-278,-115,-314],[-88,-349,153,-341,182,-309],[214,-247,219,-137,212,-78],[143,-48],[20,-32]],hgrad(-153,212,'#101721','#1d2c2f','#121b26','#040e17'),black,5)
   poly([[-118,-316],[-81,-354,148,-352,184,-313],[204,-275],[99,-260],[-146,-275]],hgrad(-131,198,'#ab4918',paintColor,'#ed7b16','#77361b'),dark,2)
   lines([[-117,-316],[-79,-354,148,-352,184,-313]],'#fbc162',4)
   poly([[100,-261],[182,-280],[202,-158,192,-98],[95,-78]],'#040f16','#97451e',4)
   poly([[112,-248],[176,-267],[183,-179],[118,-159]],vgrad(-264,-171,'#557773','#27353c'))
   rect(112,-132,78,13,'#a45728')
   poly([91,-93,201,-123,211,-75,82,-45],'#915128')
   line(113,-89,198,-110,'#ee8f2a',4)
   line(114,-72,202,-97,dark,5)
   line(141,-273,153,-123,steel,4)
   vec('M-144 -268 Q-59 -286 78 -262 Q94 -247 108 -83 L82 -48 L-104 -37 L-149 -71 Z',hgrad(-138,105,'#865016',paintColor,'#fdc43f','#c7661b'),black,4)
   vec('M-136 -249 Q-54 -270 67 -250 L82 -146 Q-33 -134 -142 -143 Z',vgrad(-255,-127,'#133545','#497977','#0d272e'),dark,9)
   // A shaded figure behind the windscreen.
   vec('M-76 -145 Q-74 -175 -45 -176 C-56 -192 -58 -224 -38 -231 C-12 -241 0 -214 -6 -198 L-10 -191 L-7 -184 L-14 -180 L-12 -174 Q13 -166 21 -141 Z','#10222b')
   vec('M-51 -216 Q-46 -242 -20 -226 Q-4 -217 -8 -203 L-13 -217 Q-34 -214 -51 -216','#071720')
   line(-57,-171,-32,-154,'#3f4d4c',5)
   poly([-135,-247,-87,-251,-116,-144,-140,-143],'#67d6d442')
   poly([17,-251,47,-250,30,-145,-3,-144],'#a0d1c436')
   lines([[-142,-142],[-34,-133,86,-147]],'#9d732d',4)
   line(-32,-247,-37,-141,'#16272a',5)
   let ang=-.97+.75*sin(t*12)
   line(-113,-149,-113+98*cos(ang),-149+98*sin(ang),dark,3.7)
   line(-121+72*cos(ang),-149+72*sin(ang),-97+102*cos(ang),-149+102*sin(ang),black,2.9)
   rect(-64,-324,72,35,'#08191c','#eada97',2)
   rect(-59,-319,62,24,'#e4d17f')
   for(let i=0;i<6;i++)line(-55+i*9,-317,-51+i*9,-297,'#fdfff488',1.4)
   line(-142,-143,-174,-182,'#8a9784',5)
   ell(-177,-190,14,19,dark,steel,2,-.28)
   line(92,-164,119,-198,'#70928a',6)
   ell(121,-206,13,18,dark,steel,2,.32)
   vec('M-145 -126 Q-40 -119 87 -132 L92 -65 Q-10 -44 -130 -57 Z',vgrad(-116,-58,'#132630','#061621'),dark,4)
   for(let k=0;k<3;k++)line(-118,-98+k*8,69,-105+k*8,'#354043',2)
   line(-131,-65,73,-77,'#f3b55d',3)
   for(let z of [-108,50]){
    rr(z-16,-114,32,22,6,'#f37318',steel,3)
    rr(z-13,-113,26,13,4,'#ffba31')
    glow(z,-106,42,'#ff6522',.47,1,'lighter')
   }
   tyre(-35,-34,29,39)
   vec('M-76 -55 Q-36 -108 5 -54 L2 -32 Q-36 -52 -72 -31 Z',hgrad(-71,1,'#192524','#917137','#18202a'),steel,2)
   ell(-33,-102,29,31,steel,dark,4)
   dot(-33,-102,24,'#ffefb2','#e5b453',3)
   glint(-33,-102,228,'#ff9c31',.87,-.045)
   lamp(-33,-102,22,'#ffbb50',1)
   glow(-38,-101,208,'#ff9a2b',.29,1,'lighter')
   let r=rng(226)
   for(let j=0;j<93;j++){
    let u=r(-130,64),v=mod(r(0,91)+t*r(12,115),87)-238
    line(u,v,u-.6,v+r(.2,4.3),'#aadee652',.94)
   }
   restore()
 }
 function spray(x,y,s,t,age,intense){
   let r=rng(462)
   save();get().globalCompositeOperation='screen'
   for(let j=0;j<538;j++){
     let side=j%2?1:-1,a=mod(t*r(4,14)+r(),1),vx=r(70,480),vy=r(30,410),xx=x+s*((side===1?153:-60)+vx*side*a+168*a),yy=y+s*(-vy*a+398*a*a-24*a)
     let k=r(.3,1.1)*s*intense,th=r(.89,2.8)
     if(yy>y+14*s)continue
     line(xx,yy,xx-(side*vx+168)*.036*s,yy-(-vy+796*a)*.036*s,tint(j%3?'#b0efdd':'#fbb564',k*.74*(1-a)),k*th)
   }
   restore()
 }
 function rain(t,scale,n){
   let r=rng(291+scale*10)
   for(let i=0;i<n;i++){
    let x=mod(r()*1790-t*775*scale,1790)-36,y=mod(r()*1050+t*4900*scale,1050)-65
    let len=r(8,29)*scale
    line(x,y,x+len*.159,y-len,tint(i%3?'#a2e1e4':'#ffe0a1',r(.058,.29)*scale),r(.59,1.1)*scale)
   }
 }
 function draw(t){
   img(street)
   move(1289,276,1.08,-.044)
   for(let j=0;j<58;j++){
    let k=.5+.5*cos(j*.69-t*43)
    if(k>.58){lamp(-231+j*10,3,3.1,'#ffbc4a',(k-.54)*2.2);lamp(-231+j*10,91,3.1,'#ff951b',(k-.54)*2.2)}
   }
   restore()
   // Road reflection measured from the actual buildings.
   water(t,ground,{near:.72,tintColor:'#051f23',tintNear:'#061d25',lit:1.11,speed:1,wave:.36,refraction:1.23,scale:1.16})
   let r=rng(164)
   for(let j=0;j<417;j++){
     let y=ground+r(0,340),x=r(0,W),s=.12+(y-ground)/304
     let phase=mod(t*6+r(),1)
     ell(x,y,(.2+phase)*23*s,(.2+phase)*4*s,null,tint(j%3?'#82b6bd':'#dd965b',.35*(1-phase)),s*1.12)
     if(phase<.2)line(x,y,x+2*s,y-11*s*(1-phase*4),'#ffc98988',s*1.6)
   }
   rain(t,.71,968)
   let z=.255+.16*t*t
   let rx=953+106*t,ry=551+208*z
   auto(rx,ry,z,t,'#ffa436')
   spray(rx,ry,z,t,0,.87)
   glow(rx-33*z,ry+19,21,'#ff8b39',.83,3.7,'lighter')
   let sc=.226/max(.085,.95-1.01*t),x=790-163*sc-188*sc*sc,y=539+229*sc
   if(x>-1172){
    save();get().globalAlpha=.31;get().translate(0,y*2);get().scale(1,-1)
    auto(x,y,sc,t)
    restore()
    glow(x-sc*49,y+36*sc,147*sc,'#ffc34b',.52,1.86,'lighter')
    for(let i=0;i<127;i++){
     let w=r(-25,25)*sc,yy=y+i*sc*2,xx=x+sc*(-33+sin(t*17+i*51)*32)
     line(xx+w,yy,xx-w,yy,tint('#ffe99d',r(.21,.69)*(1-i/128)),2.6*sc)
    }
    auto(x,y,sc,t)
    spray(x,y,sc,t,0,.68+.68*sstep(.47,.7,t))
   }
   // The auto leaves the puddle. Free droplets keep falling after it goes by.
   if(t>.591){
    let v=(t-.644)/.41
    for(let i=0;i<1120;i++){
      let a=v-r(-.02,.414),u=r(62,519),vx=r(140,1222),vy=r(335,1600),w=r(.8,4.7),opacity=r(.2,.79)
      if(a<=0)continue
      let x=u+vx*a,y=772-vy*a+1851*a*a
      if(y>906)continue
      line(x,y,x-vx*.014,y+(vy-a*3702)*.014,tint(i%3?'#c0f4e4':'#ffbc6b',opacity*(1-a)),w)
    }
   }
   rain(t,1.44,801);rain(t,2.3,248)
   // A passing umbrella briefly sweeps the corner of the lens.
   const u=sin(t*PI*2.4)*16
   move(-76-160*t,61+u,1.1,-.28)
   poly([[-139,-235],[122,-210,379,32,453,155],[358,102,231,166],[165,111,3,180],[-61,131,-154,167]],vgrad(-160,193,'#050d14','#10171f','#200e1b'))
   lines([[-47,-178],[112,-174,150,-34,231,165]],'#371d27',4)
   lines([[3,179],[140,111,231,166],[352,102,453,155]],'#7e4340',2)
   for(let j=0;j<31;j++){
    let k=mod(t*3.6+r(),1),x=r(18,405),y=(x<230?168:159)-sin(mod(x,224)/224*PI)*31+k*k*324
    line(x,y,x+1,y-5-k*9,tint('#ffcb82',.39*(1-k)),1.87)
   }
   restore()
 }
 return {draw,glow:.44,grain:3.63,core:140,vignette:.36}
}
