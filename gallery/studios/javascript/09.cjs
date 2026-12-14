// A rug is shaken out over a blue lane in the Rif mountains.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,ridge}=require('./air.cjs')(K)
 const palette=['#123990','#0d507f','#0b7adc','#65bbfd','#bde6ec','#2c60a8','#8dc7ec','#f8f1df']
 function rosette(x,y,r,colors,seed=0){
   let [a,b,c,d]=colors
   move(x,y,r/30,seed)
   let star=[]
   for(let j=0;j<16;j++)star.push([cos(j*PI/8)*(j%2?14:29),sin(j*PI/8)*(j%2?14:29)])
   poly(star,a,b,1.8)
   for(let j=0;j<8;j++){
    move(0,0,1,j*PI/4)
    poly([7,0,14,-4,24,0,14,4],j%2?c:d)
    restore()
   }
   dot(0,0,6,b);dot(0,0,3,c)
   restore()
 }
 function bougainvillea(x,y,w,h,seed){
   let r=rng(seed)
   for(let i=0;i<17;i++){
    let q=r(-1,1),u=x+q*w,v=y+r(.36,1)*h*(1-.54*abs(q))
    lines([[x,y],[u+r(-66,66),y+r(-62,35),u,v]],'#295634',r(1,4))
    for(let j=0;j<111;j++){
     let a=r(),xx=lerp(x,u,a)+r(-34,34),yy=lerp(y,v,a)+r(-27,17)
     ell(xx,yy,r(3,11),r(2,6),choose(r,['#205244','#112f41','#155942','#337148','#8da945']),null,0,r(-2,2))
    }
    for(let j=0;j<124;j++){
     let a=r(),xx=lerp(x,u,a)+r(-39,39),yy=lerp(y,v,a)-r(-13,56)
     let c=choose(r,['#9c215f','#bc2567','#e42668','#ff4372','#fe726f'])
     ell(xx,yy,r(3,10),r(2,5),c,null,0,r(-2,2))
     if(j%3===0)dot(xx-2,yy,1.41,'#ffcc88')
    }
   }
 }
 function door(x,y,s){
   move(x,y,s)
   let dark='#072561',ivory='#eadaba',cyan='#53d8ed',blue='#0478bb'
   let path=[[-139,0],[-139,-344],[-221,-503,-123,-586,0,-666],[123,-586,221,-503,139,-344],[139,0]]
   poly(path,dark,ivory,62);poly(path,dark,blue,39);poly(path,dark,cyan,9)
   clip(path)
   for(let i=-145;i<=145;i+=16){
    rect(i,-690,13,690,hgrad(i,i+13,'#063d7f','#1260a4','#0d4391'))
    for(let k=0;k<12;k++)line(i+6,-677+k*55,i+7,-622+k*55,'#0e4892',1.3)
   }
   for(let i=0;i<4;i++){
    let v=-122*i-57
    rect(-136,v-9,272,16,dark)
    for(let j=-125;j<=135;j+=17)dot(j,v,2.7,'#bd8b54')
   }
   rect(-4,-646,7,654,'#011f49')
   for(let d of [-1,1]){
    let u=d*51
    rosette(u,-392,38,['#0a408e','#dda55b','#77c7b6','#f6d68f'])
    dot(u,-282,14,'#b78b59',dark,3)
    dot(u,-247,23,null,'#cd8b49',7)
    dot(u,-275,5,'#efb964')
   }
   restore()
   for(let v=-321;v<=0;v+=40)for(let u of [-165,165])rosette(u,v,18,[blue,ivory,'#235e8f',cyan])
   for(let i=-9;i<=9;i++){
    let a=i*.137
    rosette(186*sin(a),-397-291*cos(a),17.6,[blue,ivory,'#235e8f',cyan],a)
   }
   restore()
 }
 const base=paint(()=>{
   sky({seed:914,sky:['#5eaeed','#99d6f5','#fff4cd'],cloud:.55,cloudTop:'#e7f4ff',cloudBase:'#f9eace',rim:'#fff8e3',horizon:495,stretch:1.3,sun:[751,153,524,'#fbe9be',.72]})
   ridge(84,311,123,389,'#6fa6b5')
   ridge(94,363,96,329,'#488aa4')
   let r=rng(2)
   for(let j=0;j<196;j++){
    let x=r(294,1194),w=r(19,71),y=303+j*.89-51*cos(x*.012)
    rect(x,y,w,143,choose(r,palette.slice(3)))
    rect(x+w*.63,y,w*.37,143,choose(r,palette.slice(0,4)))
    rect(x-2,y-4,w+4,7,'#fff3d9')
    for(let u=4;u<w*.61;u+=9)rect(x+u,y+8,4.4,8.7,'#11407e')
   }
   rect(608,238,61,182,hgrad(608,669,'#e6ba81','#f1c985','#b46441'))
   rect(613,229,51,13,'#166b81')
   rect(626,194,23,37,'#d3a574')
   rect(631,203,13,23,'#885045')
   for(let a=0;a<14;a+=4)rect(632+a,205,2,20,'#f8ce85')
   poly([613,204,638,176,664,204],'#147270')
   line(638,178,638,153,'#b8844b',2.7);dot(638,156,4.8,'#e5c483')
   for(let i=0;i<4;i++)for(let j=0;j<3;j++){
    let x=621+j*14,y=260+i*32
    rect(x-4,y,8,17,'#a5624b');dot(x,y,4,'#93533f')
   }
   for(let j=0;j<7;j++){
     let w=115+j*68,x=j%2?756:574,y=487+j*31
     let a=x+(j%2?1:-1)*(j+1)*34
     let f=choose(r,palette.slice(2,7))
     rect(a-w*.5,229-j*59,w,y-229+j*59,f)
     rect(a-w*.5,229-j*59,w*.31,y-229+j*59,mix(f,'#07357b',.54))
     rect(a-w*.5-8,224-j*59,w+16,16,'#dbf2e8')
     for(let i=0;i<2;i++){
      let u=a+w*(i-.37)*.44
      rect(u,263-j*46,41,98,'#064387')
      for(let m=0;m<6;m++)rect(u+3+m*7,263-j*46,2,98,'#659bc4')
      rect(u-9,357-j*46,59,7,'#d3e1e3')
     }
   }
   // Stone steps descending into the medina
   rect(0,459,W,479,'#2f72ae')
   for(let i=0;i<16;i++){
    let p=i/16,y=450+454*p*p,u=452-422*p*p,v=792+554*p*p
    let d=5+54*p
    rect(u,y,v-u,d+2,hgrad(u,v,'#3f92cf','#e1e7cc','#facf85','#4285cb'))
    rect(u,y+d*.42,v-u,d*.49,hgrad(u,v,'#2b64a4','#7fb8d5','#4494ce'))
    for(let j=0;j<22;j++)rect(r(u,v),y+r(.3,d*.8),r(3,27),r(.7,1.84),tint('#0a5597',r(.07,.39)))
   }
   // Bluewashed walls in shadow
   poly([[0,0],[461,-20],[453,545],[-6,908]],hgrad(0,466,'#2b4799','#4076d6','#80c0ef'))
   poly([[813,-20],[1604,0],[1604,922],[831,512]],hgrad(829,1530,'#d8eff2','#539bcf','#164490'))
   for(let j=0;j<11073;j++){
    let x=r(0,W),y=r(0,901)
    if(x<457&&y<891-.78*x||x>828&&y<526+.56*(x-829)){
     rect(x,y,r(.3,8),r(.6,4.6),tint(j%2?'#054e95':'#fff8dd',r(.03,.17)))
    }
   }
   poly([0,0,442,0,460,139,0,367],'#14377552')
   poly([891,477,1599,428,1599,916,1212,822],'#19377674')
   door(201,815,.99)
   door(1554,814,1.17)
   for(let d of [-1,1]){
    let x0=d<0?391:838,xx=d<0?430:1271,base=d<0?531:506
    for(let x=x0;x<xx;x+=22){
     let y=base+(d<0?457-x:x-800)*.52
     for(let j=0;j<3;j++){
       rect(x,y-88+j*22,23,22,'#1074ac','#d9e3d2',1.1)
       rosette(x+11,y-77+j*22,10.6,['#11367c','#b9dfe5','#eb9e3c','#fff5dd'])
     }
    }
   }
   // The sill and its wet earthenware flower bowl.
   line(366,260,523,260,'#253447',4)
   line(411,261,415,297,'#273749',2);line(507,261,506,297,'#273749',2)
   poly([409,289,526,287,507,337,432,339],'#85442a')
   rect(398,286,131,13,'#f19a49')
   lines([424,303,434,337,506,337,520,302],'#762c23',3)
   for(let j=0;j<5;j++)rosette(440+j*14,317,7,['#f7e0ab','#732d31','#172c65','#126f92'])
   poly([459,339,513,336,443,392,361,397],'#0f347283')
   for(let [x,y,s] of [[463,568,.55],[411,612,.69],[772,549,.42],[849,630,.64],[1253,805,.95],[116,915,1.21]]){
    move(x,y,s)
    ell(0,-4,92,17,'#09347380')
    for(let i=0;i<28;i++){
     let u=r(-98,94),v=r(-294,-115)
     poly([[0,-63],[u*.47,-184,u,v],[u*.74,-139,9,-61]],choose(r,['#226841','#327c3b','#67873d','#849638']))
    }
    poly([[-61,-105],[52,-105],[71,-54,33,-3],[-35,-3],[-73,-54,-61,-105]],hgrad(-62,64,'#8f3429','#db6f39','#f3b456','#833224'))
    rr(-69,-113,134,18,7,'#da7139','#81332d',2)
    for(let j of [-93,-77,-33,-25])line(-47,j,43,j,'#983629',2)
    restore()
   }
   poly([778,60,1490,-13,1598,81,865,191],'#0828548c')
   for(let x=828;x<1450;x+=65)poly([x,262,x+33,262,x+27,138,x+5,104],'#342742')
   rect(795,52,656,196,'#342336')
   for(let x=807;x<1448;x+=22)for(let y=61;y<239;y+=22){
    poly([x,y+10,x+10,y,x+21,y+10,x+10,y+21],'#593331','#9f6551',2)
    dot(x+10,y+10,3,'#231934')
   }
   for(let i=0;i<3;i++){
    let y=44+i*94
    rect(791,y,691,19,'#492935')
    rect(791,y,691,5,'#d28a47')
    rect(792,y+7,691,3,'#884431')
   }
   bougainvillea(171,11,298,189,31);bougainvillea(1410,62,221,327,72)
   bougainvillea(471,231,75,94,74)
   glow(651,144,358,'#fff4bc',.24,1,'lighter')
 })
 function weave(){
   let r=rng(76),w=376,h=604
   let cols=['#922539','#f4c277','#173853','#ed6534']
   rect(0,0,w,h,'#76142a')
   for(let j=0;j<19;j++){
    let i=3*j
    rect(i,i,w-2*i,h-2*i,null,choose(r,cols),r(1,5))
   }
   rect(30,30,316,544,null,'#082d4c',29)
   for(let x=31;x<353;x+=27)for(let y of [30,h-30])rosette(x,y,12,cols,PI*.25)
   for(let y=58;y<568;y+=27)for(let x of [30,w-30])rosette(x,y,12,cols)
   for(let y=82;y<542;y+=29){
    for(let x=71;x<321;x+=24){
      poly([x-7,y,x,y-10,x+7,y,x,y+10],null,'#db8740',1.22)
      dot(x,y,2,'#eeab59')
    }
   }
   for(let i=0;i<3;i++){
    let y=139+158*i
    poly([62,y,188,y-73,314,y,188,y+73],'#112f49','#df9a59',5)
    poly([78,y,188,y-63,298,y,188,y+63],null,'#cc5233',5)
    rosette(188,y,57,['#ef6942','#eeb358','#142545','#b41929'],.3927)
    rosette(106,y,12,cols);rosette(270,y,12,cols)
   }
   for(let j=0;j<9138;j++)rect(r(0,w),r(0,h),r(1,7),r(.28,1.61),tint(choose(r,cols),r(.03,.37)))
   for(let j=0;j<376;j+=2)rect(j,0,.64,h,'#ffe7921c')
 }
 const textile=paint(weave,376,604)
 function rug(t){
   let fall=sstep(.08,.65,t),drop=80+462*fall+sin(22*(t-.65))*31*sstep(.48,.72,t)*exp(-max(0,t-.65)*5)
   let k=122+cos(t*6)*3,w=403
   let x=921
   function xy(u){
     let v=u/drop,f=(1-.83*fall),tw=sin(v*6-15*t)*18*v+sin(v*2+11*t)*11*v
     let slide=38*sin(6*t)*v*(.31+.69*fall)
     let width=w*(1-.047*v+.04*sin(v*4-t*7)*v)
     return [x+slide+tw,112+u,width]
   }
   let hull=[]
   for(let j=0;j<=50;j++){let [u,v]=xy(drop*j/50);hull.push([u+66,v+26])}
   for(let j=50;j>=0;j--){let [u,v,w]=xy(drop*j/50);hull.push([u+w+66,v+26])}
   poly(hull,'#03183872')
   let bands=ceil(drop*sy*.72)
   for(let j=0;j<bands;j++){
    let a=j/bands,[u,v,ww]=xy(a*drop),dh=drop/bands+.9/sy
    let phase=a*(4+fall*3)-t*17
    let c=get(),vv=a*(80+522*fall)
    c.drawImage(textile,0,vv*sy,textile.width,dh*sy*(80+522*fall)/drop,u,v,ww,dh)
    rect(u,v,ww,dh,tint('#09051e',.062+.27*pow(.5+.5*sin(phase),2)*a))
    rect(u,v,ww,dh,tint('#ffbc67',a*.23*pow(.5+.5*sin(phase-2.62),3)))
   }
   let [u,v,ww]=xy(drop)
   let r=rng(31)
   for(let j=0;j<108&&fall>.887;j++){
    let x0=u+ww*j/107,a=j*.067+t*17
    line(x0,v,x0+12*sin(a),v+(r(16,29)+7*cos(a))*sstep(.887,.999,fall),j%3?'#f8d79e':'#b45229',2.4)
   }
   rr(x-2,101,w+3,22,9,vgrad(101,122,'#d8552c','#efab51','#702639'))
   for(let i=0;i<21;i++)rect(x+4+i*19,101,3,22,'#61213a')
   if(fall<.999){
    let R=35*(1-fall)
    rr(u,v-R,ww,R*2,R*.76,vgrad(v-R,v+R,'#511930','#d98b44','#b52925','#52112d'))
    for(let i=0;i<14;i++)rect(u+9+i*(ww-18)/14,v-R,9,2*R,'#58142991')
    ell(u+5,v,R*.45,R,'#8e4231','#ebaa56',2)
    ell(u+4,v,R*.21,R*.55,'#332235','#f7cb7e',2)
    lines([[u,v-R*.85],[u+ww*.57,v-R*.76,u+ww,v-R*.85]],'#ffe6a78c',2.1)
   }
 }
 function draw(t){
   let z=1+.11*t
   move(-94*t,-62*t,z)
   img(base);rug(t)
   glow(613,223,481,'#ffd26f',.12+.07*sin(t*5),1.52,'lighter')
   let r=rng(32)
   for(let j=0;j<103;j++){
    let a=mod(r()+t*r(.61,1.23),1),x=r(99,1567)-a*311+52*sin(14*a+j),y=-38+1018*a,s=r(1,8.3)
    ell(x,y,s,max(.51,abs(cos(28*a))*s*.56),choose(r,['#ff2869','#ce1c56','#f48e88','#fa80b5']),null,0,a*15+j)
   }
   restore()
 }
 return {draw,glow:.26,core:181,grain:3.8,vignette:.28}
}
