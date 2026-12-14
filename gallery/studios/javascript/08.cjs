// Crossing the Bosphorus. A change in focus from the tea glass to the ferry.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,ridge,sun,flock}=require('./air.cjs')(K),{water,wake}=require('./water.cjs')(K)
 const level=488
 function mosque(x,y,s){
   let dark='#453343',dim='#65404a',catchLight='#f4ae69'
   move(x,y,s)
   function spire(x,y,h){
     let pale='#966559'
     poly([x-8,y,x-4,y-h,x+4,y-h,x+9,y],hgrad(x-4,x+7,dark,dim,pale,catchLight))
     for(let i=0;i<3;i++){
      let v=y-h+i*39
      poly([x-5,v+13,x-11,v,x+11,v,x+5,v+13],dim,dark,1.6)
      rect(x-11,v-5,22,6,dark)
      for(let k=-8;k<11;k+=4)rect(x+k,v-4,1.5,3,pale)
     }
     poly([x-6,y-h,x,y-h-52,x+6,y-h],dark)
     dot(x,y-h-53,2.6,catchLight)
   }
   function dome(x,y,w){
     move(x,y,w)
     poly([[-96,0],[-94,-102,84,-119,96,0]],hgrad(-97,96,dark,dim,'#884f4b','#e19b62'))
     for(let i=-4;i<=4;i++)lines([[i*20,0],[i*18,-38,i*9,-81,-2,-82]],'#4e3944',1.6)
     rect(-98,0,196,42,hgrad(-95,96,dark,dim,'#b5674d'))
     for(let k=-7;k<8;k++){
       let a=k*12
       rect(a-4,11,8,18,k>3?'#fb9a56':'#392d39')
       dot(a,11,4,k>3?'#fb9a56':'#392d39')
     }
     rect(-100,0,200,4,dark);rect(-100,34,200,4,dark)
     line(-1,-84,-1,-104,dark,1.8);dot(-1,-93,3.6,catchLight)
     restore()
   }
   spire(-154,-3,211);spire(-119,-12,251);spire(162,0,224);spire(114,-5,269)
   rect(-177,-62,351,101,dim)
   rect(-94,-134,187,142,dark)
   dome(-7,-137,.89)
   dome(-77,-87,.58);dome(77,-84,.57)
   dome(0,-79,.72)
   for(let i=-4;i<=4;i++)dome(36*i,-41,.24)
   spire(-219,4,177);spire(227,6,176)
   restore()
 }
 const skyline=paint(()=>{
   sky({sky:['#647e9a','#edaf8b','#ffa863','#f8b65b'],horizon:level,cloudTop:'#927686',cloudBase:'#dc7552',rim:'#ffe3a3',sun:[868,306,433,'#ffd47e',.92],seed:135,cloud:.537,stretch:.41,thick:.18,scale:1.27})
   sun(851,309,49,'#fffbd9','#ffb94b')
   ridge(902,376,53,418,'#ca775e')
   ridge(739,416,39,355,'#9f5851')
   let r=rng(21)
   for(let j=0;j<638;j++){
     let x=r(0,1600),y=444-r(0,55)+sin(x*.007)*16,w=r(9,41)
     let color=choose(r,['#8a4e50','#a8564b','#cc7052','#b0614f'])
     rect(x,y,w,47,color)
     poly([x-3,y,x+w*.5,y-r(6,12),x+w+3,y],mix(color,'#6a3c48',.43))
     for(let z=0;z<3;z++)for(let a=3;a<w-3;a+=5)rect(x+a,y+4+z*7,2.6,3.4,r()<.29?'#ffc674':'#783f44')
   }
   mosque(451,414,1.04)
   move(1422,422)
   rect(-32,-99,64,106,hgrad(-32,32,'#70404a','#cc7d54','#82444c'))
   for(let i=-2;i<=2;i++)for(let j=0;j<3;j++){
     rect(i*12-3,-88+j*23,6,12,'#603d49')
     dot(i*12,-89+j*23,3,'#693541')
   }
   rect(-37,-105,74,9,'#603547')
   rect(-31,-136,62,31,'#925149')
   for(let i=-3;i<=3;i++)rect(i*8-2,-132,4,18,'#ffc872')
   poly([-38,-136,0,-205,38,-136],'#572e3e')
   dot(0,-205,3,'#efb351')
   restore()
   for(let j=0;j<129;j++){
    let x=r(-20,1596),y=r(417,458),w=r(27,58),color=choose(r,['#765055','#603e4b','#8c4a46','#54353f'])
    rect(x,y,w,86,color)
    poly([x-2,y,x+7,y-10,x+w-8,y-10,x+w+2,y],mix('#332236',color,.42))
    for(let u=4;u<w-4;u+=7)for(let v=5;v<60;v+=9)rect(x+u,y+v,3.5,5,r()<.38?'#f09b57':'#412333')
   }
   glow(827,355,476,'#ffb54b',.42,.79,'lighter')
   rect(0,level-4,W,8,'#583740')
 })
 function ferry(x,y,s,t){
   move(x,y,s,.016*sin(t*17))
   let dark='#28243a',warm='#efb66f',bright='#ffdf95'
   poly([[-277,-37],[-99,-43,88,-24,252,-61],[231,-27,198,-6,177,1],[-201,2],[-263,-7,-277,-37]],vgrad(-54,4,dark,'#471f29','#8e312a'))
   lines([[-277,-37],[-99,-43,88,-24,252,-61]],bright,4)
   for(let j=0;j<2;j++){
    let y=-93+j*27,w=183+j*36
    rect(-w,y,w*2,24,hgrad(-w,w,'#9f5c4c','#c9784c',warm))
    for(let i=-w+6;i<w-5;i+=13)rr(i,y+4,9,14,4,dark)
    rect(-w-5,y-1,w*2+9,3,'#602c32')
    rect(-w-6,y-3,w*2+11,2.8,bright)
    for(let i=-w;i<w-1;i+=17)rect(i,y-13,1.6,12,dark)
    line(-w,y-12,w,y-12,dark,1.5)
   }
   rect(64,-128,80,30,warm)
   for(let j=0;j<7;j++)rect(69+j*10,-124,7,13,dark)
   rect(60,-134,91,6,dark)
   rect(-83,-113,131,16,'#b36649')
   poly([-68,-114,-78,-164,-47,-164,-33,-114],'#974135',dark,2.1)
   poly([-75,-151,-78,-164,-46,-164,-42,-151],dark)
   for(let j of [-157,12,184]){
     line(j,-44,j,-159,dark,3.4);line(j-9,-137,j+9,-137,dark,2)
     lamp(j,-157,1.7,'#ffd479')
   }
   for(let j=0;j<3;j++)wire(-157,-149+j*7,182,-154+j*7,30,dark,.97)
   poly([[-160,-151],[-185,-143+7*sin(t*37),-191,-159+9*cos(t*21),-213,-151],[-213,-130+5*sin(t*41)],[-190,-141,-187,-122,-160,-133]],'#ad2925')
   for(let i=-212;i<201;i+=21)dot(i,-23,3.7,'#e4a35b')
   for(let i=-162;i<166;i+=13)lamp(i,-106,1.47,'#ffd976')
   let r=rng(76)
   for(let j=0;j<78;j++){
    let a=mod(r()+t*r(1.6,3.24),1),u=-64-a*134+r(-7,6),v=-169-61*a-16*sin(a*2.67)+r(-8,8)
    glow(u,v,18+a*33,'#53374d',.136*(1-a),.86,'source-over')
   }
   restore()
 }
 // A hand-decorated saucer and a tulip-shaped glass.
 const foreground=paint(()=>{
   let r=rng(29)
   poly([[0,752],[1600,649],[1600,913],[0,914]],vgrad(685,910,'#4b201b','#b85825','#61301c','#371d20'))
   for(let j=0;j<728;j++){
    let x=r(0,1483),y=750-x*.0642+r(1,264),w=r(21,481)
    lines([[x,y],[x+w*.49,y-w*.035+r(-7,8),x+w,y-w*.064]],tint(choose(r,['#f1a452','#461a19','#490f0d']),r(.08,.27)),r(.41,2.61))
   }
   for(let j=0;j<3;j++)line(0,759+77*j,1600,657+77*j,'#1b1114',4)
   glow(891,741,451,'#ff8437',.42,.27,'lighter')
   move(1178,726)
   ell(-14,27,350,83,'#1c1217b0')
   ell(-5,13,322,105,hgrad(-321,321,'#c8b3a0','#f8d5aa','#eba36c','#9e6d4c','#612d27'))
   ell(0,0,327,103,vgrad(-97,108,'#fff9cc','#f5bb80','#ffeeac','#ffce90'),'#fff5bd',4.8)
   for(let i=0;i<5;i++)ell(0,0,315-i*8,97-i*2.48,null,i%2?'#e9562e':'#751724',i===3?5:2.6)
   for(let j=0;j<44;j++){
    let a=j/44*tau
    move(0,0);get().scale(1,.315);get().rotate(a)
    poly([[208,0],[225,-16,247,-9,272,0],[240,14,221,14,208,0]],j%2?'#a6181c':'#a03528')
    dot(244,0,5,'#f7a34b')
    restore()
   }
   ell(0,0,192,59,rad(-41,-9,175,'#8f3022','#d25b21','#e8b574'), '#d8714a',3)
   ell(2,11,137,36,'#5b2215')
   // A spoon, laid on the rim.
   move(-182,31,1,-.073)
   poly([[-11,3],[-168,12,-266,34,-245,21],[-219,4,-85,-2,-11,-5]],vgrad(-3,22,'#382331','#ffe8b8','#9d6042','#fae193'),'#39303a',2)
   ell(0,0,53,17,vgrad(-18,15,'#fff9d6','#471f20','#cca778','#fff9d7'),'#fff1b4',2)
   restore()
   // Two sugar cubes.
   for(let [x,y] of [[165,29],[199,14]]){
    poly([x-18,y-29,x+15,y-32,x+15,y+5,x-18,y+11],'#fdd397')
    poly([x-18,y-29,x+15,y-32,x+26,y-38,x-4,y-37],'#fffbdc')
    poly([x+15,y-32,x+26,y-38,x+26,y-2,x+15,y+5],'#ce8357')
    for(let j=0;j<124;j++)dot(x+r(-14,15),y+r(-31,6),r(.4,1.72),tint('#ffefc5',r(.2,.79)))
   }
   let outline=[[-129,-357],[-125,-267,-73,-241,-83,-166],[-88,-125,-138,-62,-110,-14],[-94,16,88,16,110,-14],[138,-62,88,-125,83,-166],[73,-241,125,-267,129,-357]]
   poly(outline,hgrad(-130,130,'#fff8cfca','#f6d79b58','#8d452c36','#f5b66440','#fffae596'),'#fff4cfcc',4)
   clip(outline)
   let tea=hgrad(-118,117,'#ff9b2e','#bf3615','#7a1706','#5a0e08','#751307','#c43404','#ffc050')
   rect(-129,-290,258,302,tea)
   glow(-82,-211,79,'#ff5010',.36,1.66,'lighter')
   glow(-35,-28,142,'#ff6c00',.62,.44,'lighter')
   ell(0,-288,113,27,vgrad(-311,-264,'#e24816','#791505','#3b0b09'),'#ff6b1b',1.93)
   ell(0,-287,99,22,null,'#f4ac3c',1.21)
   ell(0,-278,86,17,null,'#882309',1.19)
   for(let i=0;i<180;i++){
     let a=r(0,tau),x=98*cos(a),y=-287+20*sin(a)
     dot(x,y,r(.38,2.3),tint('#fed56a',r(.2,.84)))
   }
   for(let d of [-1,1]){
    save();get().scale(d,1)
    poly([[113,-355],[123,-305,63,-228,68,-174],[68,-133,126,-73,104,-40],[92,-96,49,-144,55,-199],[57,-251,91,-301,94,-354]],hgrad(54,119,'#ffeb8e11','#ffeec072','#ffa63e1a'))
    lines([[118,-352],[122,-297,78,-246,77,-191],[69,-122,132,-83,105,-24]],'#fff3bdaa',3.7)
    lines([[106,-351],[109,-314,62,-245,61,-183]],'#fff9ea83',2)
    lines([[62,-120],[85,-85,99,-69,89,-30]],'#fff09775',4.5)
    ell(101,-55,6,22,'#ffcc84a8',null,1,-.3)
    restore()
   }
   for(let i=0;i<153;i++){
    let u=r(-103,107),v=r(-280,-36)
    dot(u,v,r(.4,1.92),tint('#ffb143',r(.05,.26)))
   }
   ell(0,-14,116,29,vgrad(-45,11,'#ff790233','#f38610aa','#ffe594bb','#ce6434ad'))
   ell(0,-27,96,19,null,'#ffb72c',2.5)
   restore()
   ell(0,-356,129,28,'#fdd39d27','#fff5d0',3.7)
   ell(0,-354,124,26,null,'#b76340',1.4)
   ell(0,0,108,18,null,'#ffdb90',3.8)
   glow(-96,-55,61,'#ff831f',.56,1,'lighter')
   glint(-112,-345,92,'#ffebb9',.66)
   restore()
 })
 const page=surface(),near=surface(),steam=surface(432,446)
 function draw(t){
   let shift=sin(t*9)*4
   use(page,()=>{
    img(skyline)
    flock(956,33,247+805*t,193-51*sin(PI*t),266,74,14,t,'#482c37',1,171)
    save();get().resetTransform();water(t,level,{tintNear:'#1a3948',tintColor:'#6f4651',wave:1.51,lit:1.16,refraction:.93,speed:1.76});restore()
    let r=rng(1131)
    for(let i=0;i<395;i++){
      let y=r(494,737),x=856+r(-1,1)*(.54*y-199)
      let a=(.5+.5*sin(i*43+t*r(29,56)))**2
      line(x,y,x+r(2,17),y,tint('#ffe09b',a*.81),r(.44,1.97))
    }
    let x=-117+1278*t,y=568+sin(t*12)*4
    for(let i=0;i<32;i++){
      let u=x-202+sin(t*8+i*9)*35,v=y+i*1.85
      line(u,v,u+362,v,tint(i%2?'#321c25':'#482530',.56*(1-i/32)),2.41)
    }
    ferry(x,y,.912,t)
    wake(x-156,y,-321,24,961,t,'#ffdd88',.87)
    wake(x+167,y-6,-171,16,113,t,'#fff1ba',.87)
    glow(839,335,414,'#ffb54e',.18,.94,'lighter')
   })
   use(near,()=>{
    get().clearRect(0,0,W,H)
    img(foreground)
    use(steam,()=>{
    get().clearRect(0,0,432,446)
    save();get().translate(-917,0)
    for(let k=0;k<37;k++){
      let pts=[]
      for(let j=0;j<55;j++){
       let a=j/54,b=a*9-t*10+k*.044,x=1167+sin(b)*(.4+a)*42+sin(k*314)*59-a*73+13*sin(a*14-t*14+k*.121)
       pts.push([x,427-319*a])
      }
      lines(pts,vgrad(435,131,'#ffedd747','#ffedcf24','#fff2dc00'),4+2*sin(k*313))
    }
    restore()
    })
    save();get().filter='blur('+max(1,7*sx)+'px)'
    img(steam,917,0)
    restore()
   })
   let f=sstep(.11,.54,t)*(1-sstep(.83,1,t))
   rect(0,0,W,H,'#6a3223')
   save();get().filter='blur('+(sx*7.8*(1-f))+'px)';img(page,-27-46*t,-28+shift,1.068);restore()
   save();get().filter='blur('+(sx*6*f)+'px)';img(near,-20-121*t,-24+shift*1.7,1.105);restore()
   glint(1154-121*t,355+shift*1.7,108,'#ffd388',.52*(1-f),-.12)
   glow(847-29*t,302,638,'#ff9b31',.15,.82,'lighter')
 }
 return {draw,glow:.31,grain:3.36,core:154,vignette:.32}
}
