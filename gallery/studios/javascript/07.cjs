// The crosstown call. Down through a slot between lit towers.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const axis=1200, street=paint(()=>{
   move(axis,axis)
   let r=rng(77),asphalt='#151f2b'
   rect(-axis,-axis,axis*2,axis*2,asphalt)
   for(let u of [-1,1])for(let v of [-1,1]){
    save();get().scale(u,v)
    rr(251,200,1130,1130,55,'#4a5b66','#b38555',6)
    rr(257,206,1130,1130,48,'#2f3945','#141e2b',3)
    for(let i=310;i<1358;i+=32){
     line(251,i,i===310?1220:1360,i,'#142331',1.4)
     line(i,200,i,1230,'#1e2330',1.8)
    }
    rect(306,255,867,1000,'#0c1322')
    for(let i=0;i<20;i++){
     let q=i*14
     rect(q-12,202,8.7,47,'#899394')
     rect(178,q*.78-8,58,6.9,'#879394')
    }
    rect(153,192,60,5,'#7d8589')
    rect(201,169,5,19,'#7d8589')
    for(let i=0;i<3;i++){
     line(251+i*.83,245,251+i*.83,1180,'#d18631',1.5)
     line(322,200+i*.71,1180,200+i*.71,'#bc792e',1.5)
    }
    line(296,0,1220,0,'#b89051',2.43)
    line(0,238,0,1220,'#b89259',2.3)
    rect(291,1,10,193,'#b3b4a0')
    rect(0,262,243,9,'#b4ada1')
    for(let x=333;x<1250;x+=55){
     for(let y of [66,132])rect(x,y,27,2.57,'#8e8c82')
     for(let y of [61,123,184])rect(y,x,2.57,27,'#8f9188')
    }
    for(let i=0;i<24;i++){
      let u=r(310,1120),v=r(5,187)
      ell(u,v,r(34,174),r(2,6),tint('#94b3c1',r(.016,.076)))
      ell(v,u,r(2,6),r(28,151),tint('#748695',r(.01,.071)))
    }
    for(let p=348;p<1220;p+=149){
      let c=choose(r,['#ffc02e','#89eed2','#ef482e','#ff852c'])
      for(let i=0;i<2;i++){
       let x=i?251:p,y=i?p:200
       glow(x,y,r(97,232),c,.43,1,'lighter')
       dot(x,y,8,'#4b5058','#182330',2)
       lamp(x,y,3,c,.86)
      }
    }
    for(let i=0;i<220;i++){
      let x=r(314,1173),y=r(201,242)
      rect(x,y,r(.7,7),r(1.2,4),tint(choose(r,['#a8a39d','#d6cdba','#111722']),r(.1,.64)))
    }
    for(let [x,y] of [[271,251],[317,214],[245,296]]){rect(x-4,y-4,8,8,'#0d1519');lamp(x,y,3.4,'#ff4535')}
    for(let j=0;j<4;j++){
      let x=r(363,947)
      rect(x-19,209,39,22,'#14202c')
      for(let i=0;i<9;i++)rect(x-18+i*4,210,1.35,20,'#516069')
    }
    restore()
   }
   // Speckled damp tarmac. Avoid an aerial of clean toy roads.
   for(let j=0;j<38019;j++){
    let x=r(-1200,1200),y=r(-1200,1200)
    if(abs(x)>281&&abs(y)>246)continue
    rect(x,y,r(.4,3),r(.4,2),tint(choose(r,['#bdcdcd','#030610','#9c8967','#142533']),r(.03,.32)))
   }
   for(let i=0;i<142;i++){
    let x=r(-269,251),y=r(-202,209)
    glow(x,y,r(2,34),choose(r,['#4c686f','#cd634f','#71a4bc']),r(.01,.07),.61)
   }
   restore()
 },2400,2400)
 function skyscraper(x,y,w,h,s,seed){
   let r=rng(seed),f=choose(r,['#122232','#20344b','#203940','#1f2c3e','#1a2330']),top='#121b29'
   function pane(x0,y0,x1,y1,n,steps,neon){
     function point(u,v){let a=1+v*s;return [lerp(x0,x1,u)*a,lerp(y0,y1,u)*a]}
     poly([point(0,0),point(1,0),point(1,1),point(0,1)],f,'#101825',2.2)
     for(let j=0;j<steps;j++){
       let v0=(j+.11)/steps,v1=(j+.83)/steps,light=r(.05,.71)
       for(let i=0;i<n;i++){
         let u0=(i+.11)/n,u1=(i+.86)/n
         let c=r()<light?choose(r,['#f0b976','#f6dea3','#c3ebda','#75b9be','#dd8d4b']):choose(r,['#0c1822','#192e3e','#1c3b4a','#0f2639'])
         poly([point(u0,v0),point(u1,v0),point(u1,v1),point(u0,v1)],tint(c,r(.36,1)))
       }
       if(j%4===0)line(...point(0,v0),...point(1,v0),'#06101e',1.66)
     }
     for(let j=0;j<=8;j++)line(...point(j/8,0),...point(j/8,1),'#09131f',1.5)
     let c=neon
     if(c){
       line(...point(.06,.02),...point(.94,.02),c,5.1)
       for(let j=1;j<11;j++)glow(...point(j/11,.02),61,c,.32,1,'lighter')
     }
   }
   let c=choose(r,['#ff4737','#ff783c','#18d4dc','#b94379','#f8b43f'])
   pane(x,y,x+w,y,round(w/16),round(s*24),c)
   pane(x,y,x,y+h,round(h/17),round(s*25),null)
   move(0,0,1+s)
   rect(x,y,w,h,top,'#4b5c6d',5)
   rect(x+5,y+5,w-10,h-10,'#1a2734','#090f18',3)
   for(let i=0;i<18;i++){
    let u=x+r(22,w-22),v=y+r(20,h-31),a=r(6,17)
    rect(u-13,v-13,27,29,'#0d1624')
    rect(u-10,v-11,a*1.4,a*1.36,'#334351','#516270',.98)
    dot(u-10+a*.69,v-11+a*.67,a*.47,'#0d1d2b')
    for(let j=-2;j<=2;j++)line(u-8,v-11+a*.67+j*2,u-12+a*1.33,v-11+a*.67+j*2,'#435361',.47)
   }
   for(let v of [y+11,y+h-9])for(let u=x+7;u<x+w;u+=29)rect(u,v,13,1.33,'#527176')
   for(let [u,v] of [[x,y],[x+w,y],[x,y+h]])lamp(u,v,1.89,'#ff3828')
   restore()
 }
 const towers=paint(()=>{
   move(axis,axis)
   for(let u of [-1,1])for(let v of [-1,1]){
    save();get().scale(u,v)
    let k=u+v*2+4
    skyscraper(801,253,401,525,.36+.061*k,920+k)
    skyscraper(307,681,455,448,.29+.05*k,144+k)
    skyscraper(308,253,389,392,.33+.053*k,457+k)
    restore()
   }
   restore()
 },2400,2400)
 const paints=['#eb9d19','#ffc02c','#eda619','#ccd5d2','#ba2b32','#1c3a4a','#d78a14','#e0e0d9','#19354a']
 function car(x,y,a,seed,t,type='car'){
   move(x,y,1,a)
   let bus=type==='engine',r=rng(seed),paint=bus?'#df2920':choose(r,paints),dark='#0a1421',metal='#80a5a7',length=bus?156:r(81,95),w=bus?44:r(34,41),side=length*.5
   let taxi=['#eb9d19','#ffc02c','#eda619','#d78a14'].includes(paint)
   rr(-side-4,-w*.5-2,length+8,w+9,9,'#040913a8')
   // Passes the pools beneath the same street lamps as the pavement.
   let f=pow(.5+.5*sin((x+y)/24),3)
   rr(-side,-w*.5,length,w,8,vgrad(-w*.5,w*.5,mix(paint,dark,.4),paint,mix(paint,'#fffea4',.24),paint,mix(paint,dark,.3)),dark,1.4)
   if(bus){
    rect(-side+6,-w*.36,length-49,w*.72,'#2a3442','#d2cfbd',2)
    for(let i=0;i<14;i++)line(-side+9+i*7,-11,-side+9+i*7,11,'#9cafaa',2)
    for(let i of [-13,-3,3,13])line(-side+5,i,side-38,i,'#a5bab6',3.1)
    rect(side-35,-19,21,38,paint)
    rect(side-13,-19,9,38,'#132837')
    rect(side-29,-20,4,40,'#dae9e1')
    for(let sign of [-1,1]){
     let c=sign===-1?'#ff241c':'#197bff'
     let flash=.46+.42*sin(t*146+sign*1.74)
     for(let u of [-side+5,side-27]){
      rect(u,sign*14-4,8,8,c)
      glow(u,sign*14,159,c,flash*.76,1.35,'lighter')
      lamp(u,sign*14,4.8,c,flash)
     }
    }
   }else{
    rr(-side*.64,-w*.484,length*.68,w*.968,8,vgrad(-w*.5,w*.5,'#17364b','#061423','#23465b'),dark,1.68)
    rr(-side*.38,-w*.394,length*.328,w*.788,4,paint,dark,1)
    for(let i of [-1,1])line(-1,14*i,-1,w*.5*i,paint,2.2)
    if(taxi){
      rr(-7,-9,10,18,2,'#fff2be','#352e26',1.2)
      rect(-6,-4,8,6,'#f3a014')
      glow(-3,0,26,'#ffad27',.36,1,'lighter')
    }
    for(let s of [-1,1]){
     rect(18,s*w*.45,4,s*6,paint)
     line(side-10,s*w*.34,side-4,s*w*.34,mix(paint,dark,.23),1.2)
    }
   }
   for(let sideY of [-1,1]){
    let u=sideY*w*.34
    rr(side-6,u-3,5,7,1.2,'#fff4c3')
    glow(side+14,u,65,'#e4e9cc',.43,.41,'lighter')
    glow(side+92,u,107,'#a4d5dc',.16,.32,'lighter')
    lamp(side-2,u,2.56,'#fffbc6',.93)
    rect(-side+1,u-3,5,8,'#f43123')
    glow(-side,u,34,'#f33218',.58,.67,'lighter')
   }
   glow(3,0,61,'#ffecc5',.25*f,.57,'lighter')
   restore()
 }
 function draw(t){
   rect(0,0,W,H,'#071420')
   move(770+99*t,404+81*t,.919+t*.163,-.386+t*.463)
   img(street,-axis,-axis)
   for(let side of [-1,1]){
    for(let y=0;y<3;y++){
     if(side===-1&&y===0)continue
     let v=side*(32+66*y),speed=1579-y*284+side*133
     for(let i=0;i<17;i++){
      let z=mod(i*143+t*speed+267*y+side*51+21*cos(i*47+side*11+y*3),17*143)-1215
      car(z*side,v,side===1?0:PI,i+142+77*y+104*side,t)
     }
    }
    for(let j=0;j<10;j++){
      let y=side*(267+(j%3)*129+floor(j/3)*187+t*961),x=-(39+61*(j%3))*side
      car(x,y,side===1?PI*.5:-PI*.5,624+j+side*23,t)
    }
    for(let i=0;i<4;i++)for(let j=0;j<8;j++){
      let x=(32+i*61)*side,y=side*(325+j*132-3*t+8*sin(i*22+j))
      car(x,y,side===1?-PI*.5:PI*.5,i*145+179+j*17+side,t)
    }
   }
   // The empty third lane carries the emergency truck and its lamp reflections.
   let x=984-1980*t
   car(x,-32,PI,8,t,'engine')
   glow(x-19,57,218,'#ee1e23',.19+.16*sin(t*118),.86,'lighter')
   glow(x-29,-143,221,'#285aff',.23-.16*sin(t*118),.82,'lighter')
   for(let i=0;i<4;i++){
    let y=i<2?225:-225,dir=i%2?1:-1
    let r=rng(841+i)
    for(let n=0;n<29;n++){
      let xx=mod((n+r(-.05,.15))*24.21+211*t,703)-351,yy=y+dir*12+r(-6,6)+sin(t*25+n)*1.6
      let s=r(5,9.6),color=choose(r,['#213346','#d6d1aa','#cc4c4c','#157683','#335c83','#d47d30','#132234'])
      dot(dir*xx+4,yy+4,s+1,'#06131d8c')
      let q=dir*xx
      dot(q,yy,s,rad(q-s*.36,yy-s*.39,s*1.3,mix(color,'#f9c887',.39),color,mix(color,'#0c1423',.64)))
      for(let j=0;j<6;j++)line(q,yy,q+s*cos(j*PI/3),yy+s*sin(j*PI/3),'#ecdfc657',.48)
    }
   }
   for(let d of [-1,1])for(let k of [-1,1]){
    let x=254*d,y=211*k
    line(x,y,x,y-k*91,'#101828',4)
    line(x,y,x-d*121,y,'#121e2a',4)
    lamp(x,y-k*87,3.2,'#43ffac');lamp(x-d*111,y,3.5,'#ff251a')
   }
   img(towers,-axis,-axis)
   // Steam rises from grates, backlit by red and blue strobes.
   for(let [u,v,seed] of [[-512,-201,2],[248,452,5],[723,211,86]]){
    let r=rng(seed)
    for(let i=0;i<24;i++){
     let age=mod(r()+t*.85,1),x0=u+r(-17,17)+age*94,y=v+age*81+r(-6,11)
     glow(x0,y,23+age*81,'#b4d5d2',.095*(1-age),1.3,'screen')
    }
   }
   restore()
 }
 return {draw,grain:3.22,glow:.36,core:123,vignette:.41}
}
