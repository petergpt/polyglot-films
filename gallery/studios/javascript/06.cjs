// A remembered Rio. Sugarloaf is carved into the image at pixel scale,
// with erosion running down the exposed rock and foliage gripping its ledges.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,ridge,flock}=require('./air.cjs')(K)
 let rockFrame
 function rock(x0,y0,rx,ry,seed,tone=0){
   let c=get(),left=max(0,floor((x0-rx)*sx)),right=min(width,ceil((x0+rx)*sx)),top=max(0,floor((y0-ry-22)*sy)),bottom=floor(y0*sy)
   let w=right-left,h=bottom-top,p=rockFrame.data
   let r=rng(seed),ridge=[]
   for(let i=0;i<w;i++){
    let x=(left+i)/sx,u=clamp((x-x0)/rx,-1,1)
    let height=(1-sstep(.17,1,abs(u))*.21)*clamp(1-Math.pow(abs(u)*1.48,2))**.64+.49*(1-abs(u))**.84
    height=height/1.49+(fbm(x*.018,seed,6)-.45)*.092+.018
    ridge.push(y0-ry*height)
   }
   for(let j=0;j<h;j++)for(let i=0;i<w;i++){
    let m=((j+top)*width+i+left)*4
    let x=(left+i)/sx,y=(top+j)/sy,u=clamp((x-x0)/rx,-1,1),v=(y0-y)/ry
    if(abs(u)>.98||y<ridge[i]||y>y0-(3+4*noise(x*.027,seed)))continue
    let dir=.8-.7*clamp(u+.39)
    let a=fbm((x+v*u*94)*.015,y*.007+seed,6,.6),b=fbm((x+u*v*155)*.12,y*.0093,5,.62)
    let d=fbm(x*.069,y*.075+seed*.7,5,.63),n=fbm(x*.31,y*.28,4,.7)
    let sun=clamp(.47-u*1.25+(a-.48)*1.46+(b-.5)*1.61+(d-.5)*.91)
    let ledge=clamp((.64-v*.89+.26*(y-ridge[i]<23?1:0)+a*.35+d*.61+b*.12+n*.41-.82)*8)
    let grass=clamp(.39*sun+(n-.25)*1.1+(d-.4)*.85)
    let A=lerp(33+164*sun,8+82*grass,ledge)
    let B=lerp(69+139*sun,43+96*grass,ledge)
    let C=lerp(87+114*sun,48+31*grass,ledge)
    let mist=clamp(.04+tone+(1-v)*.13)
    p[m]=lerp(A,195,mist);p[m+1]=lerp(B,223,mist);p[m+2]=lerp(C,238,mist);p[m+3]=255
   }

 }
 function leaves(x,y,w,h,seed,palette){
   let r=rng(seed)
   for(let j=0;j<w*h*.049;j++){
    let a=r(0,tau),s=sqrt(r()),u=x+cos(a)*w*s*.5,v=y+sin(a)*h*s*.5
    ell(u,v,r(2,9),r(1.4,5),choose(r,palette),null,0,r(-1,1))
   }
 }
 const back=paint(()=>{
   sky({seed:230,horizon:421,sky:['#1f8ec2','#55bed8','#ade1e3','#c9edee'],cloud:.488,cloudTop:'#b2d8e4',cloudBase:'#ede6d3',rim:'#fffedc',sun:[228,226,460,'#d8f4e0',.54],thick:.121,scale:1.28,spec:2.1,glaze:.31,stretch:1.2})
   ridge(33,362,65,298,'#90b9c8')
   ridge(32,387,67,229,'#6794a7')
   ridge(66,396,31,116,'#538394')
   rect(0,395,W,526,vgrad(395,919,'#77c0cf','#158c9f','#38d3ca','#165868'))
   let r=rng(735)
   for(let i=0;i<9338;i++){
    let x=r(0,W),y=r(395,865),l=(y-304)/301*r(.64,29)
    line(x,y,x+l,y+r(-.9,1),tint(choose(r,['#157a96','#fffdd7','#afeece']),r(.06,.42)),r(.35,1.6))
   }
   rockFrame=get().getImageData(0,0,width,height)
   for(let j=0;j<7;j++){
    let x=r(310,1120),y=r(404,456)
    rock(x,y,r(42,109),r(18,37),j+63,.27)
   }
   rock(1381,537,320,202,167,.15)
   rock(1141,559,316,406,145,.018)
   rock(1436,592,352,154,43,.03)
   rock(147,530,348,185,226,.14)
   rock(224,543,183,156,743,.06)
   save();get().resetTransform();get().putImageData(rockFrame,0,0);restore()
   rockFrame=null
   for(let i=0;i<1478;i++){
    let x=r(944,1511),y=(x<1134?554:587)+sin(x*.032)*2+r(-2,3)
    line(x,y,x+r(2,8),y+r(-1,1),tint('#faecba',r(.07,.48)),r(.47,1.4))
   }
   for(let i=0;i<76;i++){
    let x=r(78,1347),y=r(529,770)
    if(x>842&&y<619)continue
    let s=(y-305)/414*r(.49,1.22)
    move(x,y,s)
    poly([-16,-3,15,-4,10,1,-9,1],'#fff0b5')
    ell(1,2,14,1.7,'#237890')
    line(0,-1,0,-26,'#7f7870',.68)
    if(i%4===0)poly([1,-26,13,-7,1,-7],'#f7f7dc')
    restore()
   }
   glow(182,259,618,'#fff4bb',.22,1,'lighter')
   // Cable station at the crown of the monolith
   rect(1097,141,76,19,'#4e6b69')
   rect(1093,137,81,5,'#e6dfb8')
   for(let x=1101;x<1172;x+=8)rect(x,145,5,9,'#d3dece')
   rect(1123,128,24,9,'#637976')
   for(let x of [1105,1120,1146])line(x,138,x,106,'#35536a',1.5)
   for(let j=0;j<3;j++)line(1097,144+j*4,1171,144+j*4,'#326170',1.27)
   line(1119,135,1146,110,'#2e4f5d',2.25);line(1146,136,1120,108,'#2e4f5d',1.9)
   rect(1104,106,45,4,'#395160')
 })
 function town(seed,base,cx,w,h,n,colors){
   let r=rng(seed)
   let boxes=[]
   for(let i=0;i<n;i++){
    let u=r(-1,1),x=cx+u*w,y=base-h*(1-abs(u)**1.7)*r(.22,.92)+r(-13,4)
    boxes.push([x,y])
   }
   boxes.sort((a,b)=>a[1]-b[1])
   for(let [x,y] of boxes){
     let ww=r(9,31),hh=r(12,83),c=choose(r,colors)
     poly([x,y,x+ww,y,x+ww+9,y-5,x+ww+9,y-hh-5,x+ww,y-hh,x,y-hh],mix(c,'#164663',.57))
     rect(x,y-hh,ww,hh,c)
     poly([x,y-hh,x+9,y-hh-5,x+ww+9,y-hh-5,x+ww,y-hh],mix(c,'#fff5c7',.56))
     let level=r(3.8,7.7),balconies=r()<.32
     for(let yy=y-hh+3;yy<y-5;yy+=level){
       for(let k=2;k<ww-2;k+=4)rect(x+k,yy,2.2,3.4,r()<.12?'#efcb89':'#477881')
       if(ww>18)rect(x,yy+4,ww,1,'#e3eee2');if(balconies)rect(x,yy-1,ww,1.4,'#59898d')
     }
   }
 }
 const hills=paint(()=>{
   poly([[0,535],[324,536,340,566,488,590],[642,637,477,708,718,699],[1148,654,1027,755,1379,655],[1650,557],[1650,917],[-1,917]],'#ffe6a4')
   poly([[0,534],[314,537,306,581,458,593],[597,637,439,724,740,722],[1150,685,1047,757,1380,671],[1650,579],[1650,917],[-1,917]],'#285641')
   town(82,634,83,392,109,256,['#eff6de','#c1e4d9','#bdbdb2','#c8dad6'])
   town(26,764,620,378,49,231,['#bfcfcd','#cfe1d9','#f0eed0','#cac8c6'])
   town(21,822,1340,401,94,211,['#e4ccaf','#ffe2bc','#e6e4c3','#cdcdb8'])
   let r=rng(132)
   for(let i=0;i<128;i++){
     let x=r(-28,400),y=625+x*.214+r(-17,36)
     leaves(x,y,59,44,128+i,['#205c3b','#537d3d','#488946','#39783f'])
   }
   for(let i=0;i<81;i++){
     let x=r(-10,1640),y=774+34*sin(x*.0031-.55)+r(-20,65)
     if(x>463&&x<1080)y+=21
     leaves(x,y,77,68,909+i,['#387747','#46844a','#608e43','#1f5e39'])
   }
   for(let i=0;i<170;i++){
     let x=r(-30,1641),y=811+45*cos(x*.006)+r(-39,114)
     leaves(x,y,108,82,1062+i,['#195141','#255238','#396c42','#6e8e43','#367944','#224e36'])
   }
 })
 const front=paint(()=>{
   let r=rng(46)
   for(let i=0;i<63;i++){
    let x=r(-95,1716),y=941-308*(abs(x-798)/829)**4+r(-41,38)
    leaves(x,y,122,142,337+i,['#103529','#1b4832','#356326','#3c732a','#6e9d37'])
   }
   function frond(x,y,s,angle){
    move(x,y,s,angle)
    lines([[0,0],[149,-119,301,-78,377,39]],'#173e26',5)
    let r=rng(85)
    for(let j=0;j<78;j++){
      let u=j/78,b=1-u,h=90*sqrt(b)*r(.62,1.37),x=447*b*b*u+903*b*u*u+377*u**3,y=-357*b*b*u-234*b*u*u+39*u**3
      for(let v of [-1,1]){
       let endX=x+v*h*.34+h*u*.27,endY=y+h*(v===1?.97:.68)
       poly([[x,y],[lerp(x,endX,.51)+15,y+14,endX,endY],[x+7,y+14,x-3,y+3]],choose(r,['#184528','#2a622d','#12412b','#416d2c']))
      }
    }
    restore()
   }
   frond(-46,715,1.34,-.06);save();get().translate(1600,0);get().scale(-1,1);frond(-81,840,1.1,-.39);restore()
 })
 function cable(x,offset=0){let q=(1146-x)/1146;return 109+q*(151+offset)+143*q*(1-q)}
 function cabin(x,s,t,offset,c){
   let y=cable(x,offset),a=atan2(cable(x+1,offset)-y,1)
   move(x,y,s,a)
   for(let j of [-1,1]){
    let u=j*52
    for(let k=0;k<3;k++)dot(u+10*k,1,5.5,'#11353a','#466c70',1)
    rect(u-9,5,41,7,'#193437')
    line(u+8,11,14,28,'#1b353a',5)
   }
   rect(-12,15,28,19,'#213f48')
   restore()
   move(x,y+22*s,s,sin(t*10.2)*.025)
   poly([-13,2,7,2,5,89,37,127,22,133,-18,101],hgrad(-16,12,'#164249','#818d77','#21343a'),'#163340',2)
   lines([39,124,69,76,91,76],'#193336',4)
   let hull=[[-154,147],[-133,115,-98,111],[117,111],[152,122,158,142],[167,256],[153,284,-138,284],[-165,263]]
   poly(hull,vgrad(113,286,'#f9ead2','#fff4db','#bfd3d0','#5e8c92'),'#20343c',4)
   poly([[-161,232],[164,229],[165,257],[147,281,-141,282],[-163,263]],hgrad(-161,163,mix(c,'#340516',.41),c,mix(c,'#d64b20',.45),mix(c,'#183b55',.56)))
   for(let j=0;j<7;j++){
    let u=-150+j*44
    rr(u,142,39,79,8,vgrad(139,226,'#123e50','#387882','#90b4a1'),'#0a3239',3)
    for(let n=0;n<2;n++){
     let x=u+11+n*17,y=192+8*sin(3*j+4*n)
     dot(x,y,7.4,'#153c43')
     poly([[x-10,216],[x-9,y+4,x+8,y+4,x+9,216]],'#153c43')
    }
    poly([u+7,146,u+23,146,u+16,216,u+2,216],'#a2ebe85c')
    rect(u+1,171,38,2,'#9cd1d1')
   }
   rect(-108,101,214,12,'#204047')
   rect(-111,102,216,4,'#a8a89a')
   rect(-59,88,39,16,'#26383e')
   for(let j of [-1,1]){line(j*44,117,j*44,275,'#262f36',2.4);rect(j*44-3,227,6,15,'#eee3b8')}
   lines([[-164,251],[-4,264,166,245]],'#fed2a7',2.9)
   lines([[-128,283],[-11,294,137,278]],'#102c35',6)
   for(let i=-126;i<148;i+=23)dot(i,237,1.6,'#472525')
   glint(-112+206*t,147,98,'#fff6bb',.89)
   restore()
 }
 function draw(t){
   let z=1+t*.086
   img(back,-76*t,-29*t,z)
   move(-76*t,-29*t,z)
   flock(772,15,87+480*t,270-47*sin(t*4),107,39,7,t,'#255061',1,381)
   let r=rng(656)
   for(let i=0;i<91;i++){
    let x=r(349,963),y=r(408,569)
    glint(x,y,r(3,26),'#fffee6',(.5+.5*sin(t*r(35,58)+i))**4,.01)
   }
   let bx=516+237*t,by=533-29*t
   poly([bx-69,by+16,bx-140,by+7,bx+9,by,bx-35,by+3], '#e4faf66e')
   for(let i=0;i<108;i++){let u=mod(t*.9+r(),1);dot(bx-u*127,by+u*12+r(-1,1)*u*8,r(.3,1.4),tint('#eef9f2',.86*(1-u)))}
   poly([bx-11,by-1,bx+12,by-3,bx+7,by+2,bx-9,by+3],'#eaf3ef');rect(bx-8,by-5,12,4,'#eb6641')
   restore()
   img(hills,-135*t,-61*t,1+.128*t)
   let x0=-76*t,y0=-29*t
   move(x0,y0,z)
   for(let offset of [0,122]){
    for(let y of [-4,0,9]){
     let pts=[]
     for(let x=-313;x<=1146;x+=3)pts.push([x,cable(x,offset)+y])
     lines(pts,'#213a49',y===0?2.16:1.1)
    }
   }
   let distant=99+953*t
   cabin(distant,1.04-.86*t,t,122,'#258e94')
   let u=1/(1-.874*t),x=1156-207*u
   cabin(x,.222*u,t,0,'#e42d22')
   restore()
   img(front,-359*t,-145*t,1+.236*t)
 }
 return {draw,core:185,glow:.23,grain:3.12,vignette:.24}
}
