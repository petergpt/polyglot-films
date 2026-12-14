// Bowed timber, brass trim and a broad windshield. The reflected light sits
// underneath the beads of rain and is physically swept aside by the blade.
'use strict'
module.exports=(K,mail)=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K
 const shell='#ab0c12',scarlet='#ed2419',umber='#4c1524',iron='#13212b',rim='#feca70',ivory='#ffe4a8'
 function traveller(f,i,x,y,size,flip,coat,scarf,skin,hat){
   let bob=f*.101+18.1*i
   move(x+2.1*sin(bob),y+cos(bob*.69)*1.44,size,cos(bob)*.021)
   get().scale(flip,1)
   poly([[-47,121],[-49,71,-41,45,-18,37],[0,25,24,37],[50,42,53,91,53,121]],coat)
   rect(-10,16,29,27,skin)
   move(0,1,1,.044*sin(bob*.6)+.071)
   poly([[-22,-7],[-23,-45,19,-39,26,-24],[29,-15,26,-3],[34,6],[26,7],[26,22,21,27,11,27],[-13,24,-25,0,-22,-7]],skin)
   lines([[27,-19],[26,-4,33,5],[27,7]],'#d8995f',1.26)
   poly([[-24,9],[-42,-17,-22,-38,-7,-40],[23,-46,33,-29,26,-17],[18,-12,14,-18,5,-21],[-11,-18,-7,-3,-13,11],[-19,21,-24,30,-28,29]],'#241d29')
   if(i%2===0)ell(-19,12,17,31,'#211a2a',null,0,.19)
   if(i%3===0)dot(-26,-19,16,'#291a26')
   ell(-8,6,6,9,skin);dot(-7,13,2.4,rim)
   line(15,-3,21,-3,'#241628',2.6)
   if(hat){
    poly([[-29,-28],[-19,-51,-5,-52,18,-46],[28,-36],[27,-24],[-28,-24]],scarf)
    lines([[-29,-25],[1,-20,39,-28]],coat,6.1)
   }
   restore()
   poly([[-26,30],[-12,39,7,43,29,32],[35,45],[3,65,-27,45]],scarf)
   poly([[16,48],[26,41],[40,92],[31,89]],scarf)
   line(-28,55,-22,113,'#92614b',3.31)
   restore()
 }
 function face(f){
   // Passing passengers are separated by the overhead leather straps.
   rect(-289,-152,578,306,vgrad(-149,144,'#12182a','#715337','#dca056','#1a1a21'))
   for(let i=0;i<6;i++){
    let x=-300+99*i
    rr(x,-93,80,184,9,vgrad(-93,87,'#68463a','#ffd981','#db7b42'),iron,8)
    rect(x+8,-78,64,45,'#ffffc44e')
    if(i%2===0)lamp(x+40,-54,5.1,'#ffd04f')
   }
   traveller(f,0,-238,14,1.27,1,'#272032','#9d3d37','#63392c',false)
   traveller(f,1,-166,4,1.23,1,'#18343b','#8e633e','#5d372e',true)
   traveller(f,2,59,22,1.07,-1,'#372734','#256466','#7e4433',false)
   traveller(f,3,137,9,1.23,1,'#403636','#af5132','#77452f',false)
   traveller(f,4,236,14,1.26,-1,'#1e2638','#993135','#78432e',true)
   for(let i=0;i<4;i++){
    let x=-244+i*147
    move(x,-130,1,.11*sin(.19*f+i*.45))
    rect(-4,0,8,49,'#3d2823','#ad7341',1.1)
    ell(0,53,14,19,null,'#594033',6.1)
    ell(0,53,14,19,null,'#f6b25e',2.2)
    restore()
   }
   move(-40+5.16*sin(f*.079),-2+1.76*sin(.21*f))
   poly([[-151,161],[-145,68,-98,51,-33,48],[43,39,109,48,117,159]],vgrad(46,147,'#283349','#101722'))
   poly([-79,65,-36,44,28,57,19,94,-7,117],'#dfb982')
   poly([-39,20,-36,65,-7,87,21,65,18,21],'#6d382a')
   line(-60,54,-1,148,'#664a36',8)
   line(50,54,12,148,'#664a36',8)
   move(-8,-19,1,.051-.153*sstep(50,70,f)+.11*sstep(76,91,f))
   let look=11*sstep(51,71,f)-7*sstep(80,101,f)
   poly([[-50,-15],[-47,-64,51,-54,51,-3],[57,21,38,55,14,65],[1,73,-24,63,-42,33]],hgrad(-48,54,'#41232a','#834129','#c7743e'))
   ell(-44,14,11,18,'#753928')
   poly([[-41,13],[-65,-44,-40,-57,-1,-62],[59,-67,56,-28,48,-17],[18,-31,-22,-36,-31,12]],'#211820')
   poly([[-29,5],[7,-11,49,-7,49,3],[50,20,34,20,22,15],[-2,18,-17,13,-29,5]],'#4d2827')
   for(let i of [-1,1]){
    let x=7+20*i+look*.63,y=-4-look*.44
    lines([[x-11,y-3],[x-4,y-7,x+10,y-3]],'#2c1920',3.91)
    line(x-5,y+3,x+5,y+3,'#211820',3.2)
    let open=1-sstep(2.45,.45,abs(f-51))
    if(open>.31){
      ell(x+2,y+2,6.34,2.21*open,'#e7a968')
      dot(x+4,y+2,2.61,'#201824')
      dot(x+5,y+.64,1.12,'#ffe19c')
    }
   }
   poly([8+look,1,16+look,22,6+look,23],'#d18a4f')
   poly([[-15,34],[-2,22,28,25,31,35],[5,27,2,41,-15,34]],'#322129')
   poly([[-59,-34],[-95,-80,-52,-88,2,-86],[66,-83,81,-63,49,-34]],vgrad(-84,-31,'#384558','#14202c'),iron,4)
   lines([[-55,-48],[0,-57,50,-43]],'#f0b553',4)
   poly([[-46,-43],[4,-47,67,-41,72,-26],[53,-14,-10,-28,-46,-43]],'#121b26')
   dot(4,-59,8,'#ce8337','#ffe490',1.7)
   restore()
   restore()
   lines([[-231,141],[-175,82,-29,73,78,141]],'#17131a',11)
   lines([[-231,139],[-175,80,-29,70,78,139]],'#81573a',2)
   for(let d of [-1,1]){
     let x=-74+d*92,y=101+8*d+sin(f*.15)
     move(x,y,d===1?1:1,.056+d*.13)
     rr(-21,-4,48,29,12,'#532d2c')
     for(let i=0;i<4;i++)rr(-14+i*9,-5+abs(i-2)*1.9,8,23,4,'#91604a','#60352b',1.36)
     restore()
   }
   rect(-283,129,566,44,'#161d24')
   rect(-286,125,572,7,'#805132')
   rect(-286,-149,572,299,lin(-170,-133,83,133,'#184961a8','#1c47569a','#43697780','#34434b52'))
   poly([-277,-145,-160,-145,-260,138,-289,139],'#7ee7f320')
   poly([130,-148,226,-148,118,132,25,134],'#fffac528')
   poly([245,-148,278,-148,159,132,133,134],'#fff5ce15')
   glow(208,-114,360,'#ff9a38',.44,1.06,'lighter')
   glow(-260,-131,285,'#5ce1fc',.27,.85)
 }
 function glazing(cam) {
   let f=cam.f
   save()
   get().beginPath();get().roundRect(-280,-147,560,294,31);get().clip()
   face(f)
   const blade=mail.blade(f)
   let clear=blade.x+42*sstep(19,9,f)-36*sstep(35,43,f)
   // At the passing edge the reflected mail becomes a piece of paper.
   if(f>19&&f<35){
     save();get().globalAlpha=sstep(19,25,f)
     mail.letter({f,x:0,y:0,s:1})
     restore()
   }
   let show=sstep(.5,9,f)
   if(f<44){
     save()
     get().resetTransform()
     let px=u=>sx*(cam.x+u*cam.s),py=v=>sy*(cam.y+v*cam.s)
     get().globalCompositeOperation='destination-out' 
     let c=vgrad(py(-149),py(150),tint('#000000',1-.24*show),tint('#000000',1-.08*show),tint('#000000',1-.14*show))
     let path=[[-350,-150]]
     for(let y=-150;y<=154;y+=4){
       let x=clear+3.4*sin(.152*y+f*.68)+2.4*sin(y*.72+f*2.32)
       path.push([x,y])
     }
     path.push([-350,154])
     poly(path.map(([u,v])=>[px(u),py(v)]),c)
     restore()
     if(f>12){
       glow(clear-3,0,19,'#ffcf89',.4,14,'lighter')
       for(let i=0;i<37;i++){
        let y=-150+i*8.36,x=clear-1+4.9*sin(.82*i+f*.74)
        line(x,y,x-2,y+7,'#fff5d38a',1.49)
       }
     }
   }
   // The larger drops advance in narrow runs. A dark base, reflected horizon,
   // caustic and specular dot give each bead a curved surface at close range.
   let r=rng(723)
   let ctx=get()
   ctx.globalAlpha=show
   for(let j=0;j<845;j++){
     let x=r(-286,284),y0=r(-194,196),z=r(),pace=r(1.84,6.34)
     let y=mod(y0+196+z**5*f*pace,392)-196
     let size=(.31+z**3*r(.81,4.17))*(1+.52*sin(.06*y+151*j))
     if(y<-160||y>160)continue
     let clean=sstep(-14,9,x-clear)
     let shiny=1-.88*clean
     size*=1-.57*clean
     let q=clamp((44-f)/9)
     if(f>37&&z<.68)continue
     let k=shiny*(.29+.71*q)
     x+=z*z*1.92*cos(y*.076+j*24)
     if(size<1.07){dot(x,y,size,tint('#eafffa',.54*k));continue}
     let speed=pace*z**6,stretch=1+speed*.103
     if(speed>2.3){
       let x0=x+1.44*cos(y*.21+f*.13)
       lines([[x,y],[x+1,y-13,x0,y-35]],tint('#d5f8ff',.18*k),size*.79)
       lines([[x-1,y],[x+1,y-9,x0-2,y-34]],tint('#254256',.24*k),.76)
     }
     ell(x,y,size,size*stretch,tint('#26354b',.38*k),tint('#162a41',.44*k),.53)
     ell(x,y+size*.36,size*.83,size*.69,tint('#ffdf9b',.39*k))
     ell(x,y+size*.56,size*.58,size*.31,tint('#fff4c1',.68*k))
     ell(x+size*.33,y-size*.57,size*.33,size*.183,tint('#fffdf5',.93*k),null,0,.36)
   }
   restore()
   rr(-284,-151,568,302,35,null,'#17222e',8.26)
   rr(-289,-156,578,312,39,null,'#bc7b32',4.3)
   rr(-292,-159,584,318,41,null,'#ffe794',1.84)
 }
 function nose(f) {
   let edge=hgrad(-348,344,'#572131','#b80d1a','#fb3020','#ef160d','#a30416','#6f0f12')
   let top=hgrad(-351,342,'#875e4d','#eeb874','#ffe6ae','#ffc375','#af6e4d')
   let gold=hgrad(-350,347,'#af783a','#f2b954','#ffe79d','#ed9045','#fff394','#bb662a')
   // Iron fender and buffer beam.
   rect(-291,379,582,87,iron)
   for(let x=-262;x<=268;x+=53)rect(x,413,17,46,'#322831')
   for(let d of [-1,1]){
     rr(d*176-39,409,78,76,9,'#0a1323')
     rect(d*176-34,433,68,29,'#273445')
     rect(d*176-44,470,88,12,'#132131')
   }
   rr(-331,-193,662,618,77,edge,'#631b21',8)
   rr(-326,-176,652,355,49,top,umber,5)
   rr(-314,-171,628,340,39,vgrad(-165,173,'#bd3420','#9f1718','#e4381d','#7f0e18'),gold,4)
   // Rolled roof vent with a sunburst centre in place of a route sign.
   rr(-240,-276,472,86,38,hgrad(-250,249,'#48202a','#7c2c29','#cd4323','#6c1e21'),iron,7)
   rr(-205,-265,406,67,23,iron,gold,4)
   let r=rng(671)
   for(let j=-18;j<=18;j++){
     let u=j*10.2
     rect(u-1.5,-253,3,40,'#3d3c36')
     rect(u-1.5,-253,.95,40,'#a39d74')
   }
   rr(-352,-229,704,49,24,hgrad(-352,352,'#18242e','#35404b','#523632','#1d2231'),'#171726',6)
   rr(-356,-208,712,12,6,gold,'#64341f',1.7)
   rect(-249,-182,498,6,'#fc9f4f')
   for(let d of [-1,1]){
     dot(d*271,-240,17,'#6a4836',iron,5)
     lamp(d*271,-240,10,'#fac666',1)
     line(d*317,-124,d*380,-161,iron,11)
     line(d*317,-122,d*380,-161,'#ffcf82',3)
     line(d*379,-161,d*379,-96,iron,7)
     rr(d*379-22,-117,44,74,17,hgrad(d*379-17,d*379+19,'#293944','#7b584a','#232836'),iron,4)
     line(d*379+14,-105,d*379+14,-61,'#dac694',2)
   }
   // Lacquered waist with polished brass lining and a riveted sill.
   rr(-340,163,680,24,10,gold,'#65111b',3)
   rect(-330,181,660,7,umber)
   rr(-316,198,632,181,33,null,'#ffbb56',3)
   rr(-309,205,618,167,28,null,'#c07742',1.81)
   for(let j=-7;j<=7;j++){
    let x=39*j
    line(x,211,x,367,'#681b253c',1.73)
    dot(x,210,1.69,'#fff0ae')
    dot(x,367,2.37,'#5c1f23')
   }
   for(let d of [-1,1]){
     let x=271*d
     dot(x,284,32,iron,gold,5)
     dot(x,284,25,rad(x-6,277,29,'#ffc281','#ef4315','#921c19'))
     for(let i=-2;i<=2;i++)line(x-16+i*7,266,x-16+i*7,299,'#ffffff35',2)
     lamp(x,284,7.1,'#ff5e19',.88)
     for(let j=0;j<3;j++){
       let v=265+j*16
       let p=[[65*d,v],[119*d,v-4,176*d,v+5,(212-j*21)*d,v-j*4]]
       lines(p,'#581b23',7)
       lines(p,gold,3)
     }
   }
   dot(0,282,78,'#6e1e27','#a40e17',2.3)
   dot(0,278,72,gold,iron,4)
   dot(0,278,60,'#101e2d','#f3d07a',2.7)
   dot(0,278,50,rad(-12,258,62,'#ffffe5','#ffd56e','#f1891c'))
   for(let i=-5;i<=5;i++){
     let u=i*8,v=sqrt(2396-u*u)
     line(u,278-v,u,278+v,'#fff9cc8c',2.9)
   }
   lamp(0,278,34,'#ffb33c',1)
   glint(0,277,260,'#ffbf5a',.69,-.033)
   rr(-342,384,684,43,17,vgrad(384,430,'#4d4950',iron,'#171422'),iron,3)
   rect(-330,387,660,4,'#98764f')
   rr(-91,382,182,60,14,hgrad(-90,90,iron,'#54494b',iron),iron,4)
   for(let sign of [-1,1]){
     dot(61*sign,404,8,iron,'#c9ac76',2)
     wire(301*sign,417,97*sign,415,28,'#131e28',5)
   }
   rr(-41,390,82,44,12,'#181c26','#78655e',4)
   rr(-25,402,50,22,8,'#050f1b')
   for(let i=0;i<121;i++){
     let x=r(-339,337),y=r(193,368)
     if(abs(x)<99)continue
     line(x,y,x-.61,y+r(2,19),'#ffc4902b',r(.42,1.33))
   }
 }
 function wipe(cam){
   let {x,y}=mail.blade(cam.f)
   let f=cam.f
   // A pantograph arm on a sliding lower runner keeps the blade upright.
   for(let d of [-1,1]){
    let px=148*d+31,b=x+9*d
    line(px,173,b,y+93,'#45202088',10)
    line(px,170,b,y+90,iron,8)
    line(px,168,b,y+87,'#9e8a68',2.49)
    dot(px,169,8,iron,rim,2)
   }
   rr(x-8,y-127,16,259,5,'#08111b')
   rr(x-4,y-114,8,229,3,vgrad(y-91,y+90,'#9d8060','#846862',iron))
   line(x-3,y-108,x-3,y+109,'#fbefc4',1.74)
   for(let z of [-115,-2,94,119]){
    rr(x-10,y+z-5,20,10,3,iron)
    dot(x,y+z,2.7,'#99896c')
   }
 }
 function side(cam){
   let {front,pt}=cam
   for(let d of [-1,1]){
    const wall=plane((u,v)=>pt(front+u,d*318,488-v))
    let a=wall.pt(0,25),b=wall.pt(1758,25)
    if((b[0]-a[0])*d<2)continue
    wall.rect(0,-205,1758,623,wall.grad(0,-100,1758,355,'#861222','#b8221e','#460d21'),iron,2)
    wall.rect(0,-182,1758,351,wall.grad(0,-178,1483,127,ivory,'#eab264','#9a4926'))
    wall.rect(0,-232,1758,38,iron)
    wall.rect(0,-190,1758,8,rim)
    wall.rect(0,163,1758,21,rim)
    wall.rect(0,386,1758,54,iron)
    for(let j=0;j<8;j++){
      let u=29+j*211
      wall.rect(u,-156,188,281,iron,umber,1.7,9)
      wall.rect(u+12,-138,164,240,wall.grad(u,-139,u,113,'#1e3544','#26687b','#e9a459','#432e33'))
      wall.rect(u+12,-54,164,10,iron)
      wall.poly([u+123,-139,u+159,-139,u+58,97,u+20,97],'#96ece950')
      wall.clip(u+12,-138,164,240)
      for(let k=0;k<3;k++){
        let t=u+35+43*k
        wall.line(t,-138,t,101,'#ffc9813d',1.32)
      }
      if(j!==5&&j!==2){
       let offset=9*sin(cam.f*.128+4.18*j),x=u+87+offset,y=-6+25*sin(7*j)
       let coat=['#213041','#721d27','#312331','#563843','#102f39'][j%5]
       let hair=j%2?'#312431':'#282134',skin=j%3?'#693828':'#99633e'
       wall.poly([x-72,101,x-69,y+57,x-28,y+34,x+32,y+27,x+52,y+57,x+73,101],coat)
       wall.poly([x-34,y+38,x+24,y+20,x+39,y+41,x+4,y+60],j%2?'#9a5440':'#1f4751')
       wall.poly([x-31,y+1,x-43,y+14,x-33,y+19,x-30,y+31,x+8,y+35,x+28,y-1,x+4,y-37,x-25,y-27],skin)
       wall.poly([x-37,y-8,x-22,y-43,x+17,y-49,x+36,y-28,x+30,y+15,x+12,y+26,x-8,y-11],hair)
       if(j%2===0)wall.rect(x-41,y-34,78,21,'#30232c',null,0,7)
       if(j===1||j===3)wall.rect(x+16,y-4,32,47,hair,null,0,12)
      }
      if(j===2||j===5){
       wall.rect(u+13,-139,163,59,'#e5ab65aa')
       wall.rect(u+39,-141,5,242,iron)
       wall.rect(u+112,-141,6,242,iron)
      }
      let smoke=wall.grad(u+14,-124,u+161,106,'#77e3fb2e','#b0e6d135','#feac5339','#15203455')
      wall.rect(u+13,-138,162,243,smoke)
      if(j===4||j===1||j===6)wall.poly([u+153,-143,u+182,-131,u+71,109,u+43,107],'#ffe4b82b')
      restore()
      wall.rect(u,204,188,142,null,'#ffb755',1,4)
      wall.rect(u,399,205,51,iron)
      if(j===1||j===5||j===6)wall.rect(u-17,399,236,85,iron,null,0,61)
      if(j<2)wall.rect(u+14,225,151,2,'#bd5c44')
    }
   }
 }
 function tram(cam){
   side(cam)
   move(cam.x,cam.y,cam.s)
   nose(cam.f)
   glazing(cam)
   restore()
   save();get().globalAlpha=sstep(2,9,cam.f)
   if(cam.f>=27&&cam.f<=59){
     save();get().globalAlpha=sstep(27,34,cam.f)
     mail.letter(cam)
     restore()
   }
   move(cam.x,cam.y,cam.s)
   wipe(cam)
   restore();restore()
 }
 function reflected(cam){
   side({...cam,pt:(z,u,h)=>cam.pt(z,u,-h)})
   move(cam.x,cam.y+976*cam.s,cam.s)
   get().scale(1,-1)
   nose(cam.f)
   restore()
 }
 return {tram,reflected}
}
