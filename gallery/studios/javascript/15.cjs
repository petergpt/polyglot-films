// The air before a sandstorm. Joints in the limestone and masonry are individually laid.
// The dust bank uses its own density and occlusion maps and is advected in screen space.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,sun,ridge,flock}=require('./air.cjs')(K)
 function pyramid(r,x,y,h,join,edge){
   move(x,y,h/300)
   // The visible ridge separates the two stepped faces.
   for(let j=0;j<142;j++){
     let p=j/141,q=(j+1)/141
     let v=300*p,dh=300/141+.2
     let mx=join*p+r(-1.23,1.23),u=-437*p-r(.27,2.91),z=450*p+r(.19,2.9)
     let a=clamp(.28+fbm(2,v*.04)*.4+r(-.09,.11)),b=clamp(.13+fbm(3,v*.05)*.5+r(-.17,.19))
     rect(u,v,mx-u+2,dh,mix('#77423a','#b7764a',a))
     rect(mx,v,z-mx,dh,mix('#d6853f','#ffd586',b))
     // Narrow pebble courses and sunlit lips
     rect(mx,v,z-mx,.51,'#fff3a766')
     line(u,v,mx,v,'#f9ba7859',.38)
     for(let i=u,w=0;i<z;i+=w){
       w=r(2.44,7.9)
       rect(i,v,min(z-i,w-.2),dh-.5,tint(r()<.64?'#331c30':'#ffedb0',r(.03,.22)))
       if(r()<.41)line(i,v,i-.64,v+dh,tint('#6d3425',r(.04,.26)),.55)
     }
     if(j<edge){
       line(mx,v,z,v,'#ffdfa9',2.15)
       line(u,v,mx,v,'#bd8257',2.15)
       for(let k=u;k<z;k+=3)rect(k,v,3,r(.8,3.4),tint(r()>.5?'#572420':'#fff9bf',r(.04,.14)))
     }
   }
   let hull=[-435,300,0,0,451,300]
   clip(hull)
   for(let i=0;i<420;i++){
    let u=r(-450,431),v=r(4,302)
    line(u,v,u+u/max(56,v)*9,v+r(4,18),tint('#542f30',r(.014,.047)),r(.1,5))
   }
   rect(-455,0,920,307,vgrad(0,300,'#ffe0922c','#ffce8739','#fed09289'))
   restore()
   restore()
 }
 const sunset=paint(()=>{
   let r=rng(1731)
   sky({seed:767,sky:['#093d5a','#338793','#8eb79c','#fdd08b'],horizon:528,cloud:.471,cloudTop:'#4f7885',cloudBase:'#f0baa0',rim:'#ffe8b8',sun:[1144,245,593,'#ffd182',1],scale:.95,stretch:.7,roll:.025,slope:-.056,turbulence:.49,thick:.24})
   sun(1144,245,47,'#fff9d5','#ff9c41')
   ridge(723,459,39,720,'#d29a6a')
   pyramid(r,1385,352,143,24,0)
   pyramid(r,897,263,232,73,29)
   pyramid(r,581,185,314,74,0)
   ridge(823,481,11,123,'#bc7c48')
   ridge(731,498,17,201,'#deb577')
   for(let j=0;j<4237;j++){
    let x=r(0,W),y=r(476,536)
    rect(x,y,r(1,9),r(.44,2.7),choose(r,['#ffe2a474','#6f393d64','#cb753a69']))
   }
   glow(1009,487,972,'#ffc36b',.52,.096)
 })
 const mirrors=[]
 function block(r,x,y,w,z){
   let walls=['#713831','#8c4832','#8a5440','#b07b53','#8b5543','#733631','#c9905c']
   let c=choose(r,walls),side=mix(c,'#20132b',r(.23,.69)),lit=mix(c,'#ffe88f',r(.23,.71))
   let u=x+w*r(.15,.85),step=13*z,ymax=y+186*z
   rect(x,y,w,201*z,vgrad(y,ymax,side,'#331e2c'))
   rect(u,y,x+w-u,201*z,vgrad(y,ymax,lit,'#663634'))
   if(r()<.56)rect(x+3*z,y-7*z,w*.35,7*z,side)
   rect(x,y,w,z,lit)
   rect(x,y+z,w,z,'#35192ca8')
   for(let v=y+5*z;v<ymax;v+=step){
     for(let k=x+3*z;k<x+w-6*z;k+=10*z){
       if(z>1.2&&z<2.2&&v>675&&v<861&&noise(k*.29,v*.3)>.93)mirrors.push([k+4.4*z,v+2.8*z])
       let win=choose(r,['#673a32','#49242a','#361d27','#211a26','#8b6750','#47222b'])
       rect(k,v,5.1*z,7.3*z,win)
       if(r()<.41)rect(k+3.9*z,v,z,6*z,tint(lit,.65))
       if(r()<.53)rect(k-1*z,v+7*z,7*z,1.2*z,lit)
       if(r()<.19)rect(k-1*z,v+4.1*z,7*z,3.7*z,choose(r,['#6b2b2a','#654137','#2a4841','#873634']))
     }
     if(r()<.51)rect(x,v+7.3*z,w,1.32*z,tint('#381c27',.46))
   }
   if(r()<.56){
     let v=x+w*r(.2,.87),b=y-r(4,12)*z
     line(v,y,v,b-4*z,side,z)
     if(r()<.52){
       line(v-5*z,b,v+5*z,b-1.54*z,side,.9*z)
       for(let j=0;j<5;j++)line(v+(j-2)*2*z,b-3*z-j*.39*z,v+(j-2)*2*z,b+3*z-j*.39*z,side,.49*z)
     }else{
       ell(v,b,5*z,2.8*z,lit,side,.82*z,r(-1.2,-.45))
       line(v,b,v-4*z,b-4*z,side,.8*z)
     }
   }
   if(r()<.37){
     let u=x+w*.26
     rr(u-5*z,y-13*z,10*z,13*z,1.76*z,hgrad(u-5*z,u+5*z,side,lit))
     for(let i=1;i<4;i++)rect(u-5*z,y-i*3*z,z*10,z*.66,side)
   }
 }
 function city(r,y,z,haze){
   for(let x=-120*z;x<1608;){
    let w=z*r(21,77)
    block(r,x,y+r(-26,37)*z,w,z)
    x+=w*r(.78,1)
   }
   rect(0,y-112*z,W,307*z,vgrad(y-112*z,y+195*z,'#feae5e00',haze,haze,'#f8af5a00'))
 }
 function finial(y){
   line(0,y,0,y-46,'#6d3929',2.69)
   for(let i=0;i<3;i++)dot(0,y-6-i*10,6-i*1.26,hgrad(-6,5,'#5f291f','#ca7134','#ffdf80'))
   poly([[6,y-51],[1,y-43,-7,y-48,-8,y-53],[-11,y-45,-3,y-38,4,y-45]],'#7f4131')
 }
 function minaret(x,base,z){
   move(x,base,z)
   let c=hgrad(-28,28,'#69372e','#a65d37','#68352e','#c47e43','#f8c567')
   function stage(y,h,r,n){
     rect(-r,y-h,r*2,h,c)
     for(let j=-n;j<=n;j++){
       let a=r*sin(j*PI/(2*n+2))
       let w=r/(n*2)*sqrt(1-a*a/r/r)
       let arc=[[a-w,y-h+16],[a-w,y-h+10,a,y-h+7],[a+w,y-h+10,a+w,y-h+16],[a+w,y-8],[a-w,y-8]]
       poly(arc,'#51262b','#d79958',1.3)
       if(h>51)rect(a-w*.69,y-h+24,1.24*w,h-34,c)
     }
     for(let j=0;j<6;j++){
       let v=y-h-j*3
       rect(-r-2*j,v,2*r+j*4,3.4,j%2?'#70402e':c)
     }
     let w=r+11
     rect(-w,y-h-33,w*2,14,c)
     for(let j=0;j<2*w-4;j+=4.78)rect(-w+2+j,y-h-30,2.67,8.1,'#4c2b29')
     rect(-w-1,y-h-35,2*w+2,3.25,c)
     rect(-w-1,y-h-18,2*w+2,2.4,'#e4a95c')
   }
   rect(-35,-220,70,271,c)
   for(let k=0;k<17;k++){
    for(let i=-2;i<=2;i++)poly([i*13,-k*11-3,i*13+6,-k*11-7,i*13,-k*11-11,i*13-6,-k*11-7],i%2?'#37132a54':'#ffef9342')
   }
   stage(-201,138,28,3);stage(-375,99,19,2);stage(-507,55,13,2)
   for(let i=-2;i<=2;i++)rect(i*6-2,-633,4,39,c)
   poly([[-17,-633],[-18,-650,-9,-657,0,-672],[14,-653,18,-646,17,-633]],c)
   for(let i=0;i<3;i++)rect(-18,-636+i*4,36,2,i%2?'#f7ad62':'#55332c')
   finial(-667)
   restore()
 }
 function dome(x,y,z){
   move(x,y,z)
   let drum=hgrad(-117,117,'#331b29','#703a2f','#bf6841','#ffa04b')
   rect(-125,0,250,181,drum)
   for(let j=-8;j<=8;j++){
     let u=125*sin(j*.168),w=6*cos(j*.168)
     poly([[u-w,78],[u-w,26],[u-w,19,u,15],[u+w,19,u+w,26],[u+w,78]],'#30182a','#c88145',2)
   }
   for(let i=0;i<4;i++)rect(-132,-4+i*3,264,3,i%2?'#6d362c':drum)
   let p=[[-117,-4],[-128,-101,-63,-121,0,-180],[64,-121,126,-101,117,-4]]
   poly(p,hgrad(-122,120,'#1a2730','#264648','#15736c','#65a183','#ffd471'))
   clip(p)
   for(let j=-15;j<=15;j++){
     let u=118*sin(j*PI/30)
     lines([[u,-2],[u*1.02,-95,u*.49,-117,0,-180]],'#47252a74',2.5)
     lines([[u+2,-3],[u*1.04,-94,u*.51,-116,0,-180]],'#ffd2725d',1.5)
   }
   for(let i=0;i<2300;i++){
    let x=(i*253.915)%240-120,y=(i*19.13)%188-183
    rect(x,y,2,4,i%3?'#9febaa29':'#0b341c5e')
   }
   for(let j=0;j<4;j++)rect(-124,-14-j*5,249,3.5,j%2?'#925330':'#fca755')
   restore()
   finial(-178)
   restore()
 }
 const far=paint(()=>{
   let r=rng(294)
   for(let i=0;i<5;i++){
    if(i===3){minaret(394,592,.33);minaret(147,603,.28);minaret(1534,641,.39);dome(151,539,.33)}
    city(r,517+i*23,.36+i*.177,'#ffc37753')
   }
 })
 const neighbourhood=paint(()=>{
   let r=rng(1234)
   for(let i=0;i<3;i++)city(r,652+i*55,1.52+i*.43,i===0?'#e3925335':'#ef813817')
   minaret(1294,811,.964);dome(1141,658,1)
   city(r,825,2.34,'#ab4a2e19')
 })
 // Cross-section of the advancing outflow. Secondary lobes grow off the main
 // updraught. A displaced isosurface supplies the depth and the normals for light.
 function relief(){
   let w=round(2300*sx),h=round(1320*sy)
   let lobes=[[-1310,-603,601],[-842,-526,435],[-614,-516,310],[-283,-379,316],[-387,-587,214],[-181,-491,195],[-49,-377,153],[78,-334,105],[94,-223,147],[122,-79,214],[262,-37,133],[326,-141,84],[393,3,127],[434,84,107],[502,93,88],[-725,91,504],[-128,-87,451]]
   let shade=new Float32Array(w*h),curl=new Float32Array(w*h),shape=new Float32Array(w*h)
   let rnd=rng(165)
   for(let i=0;i<13;i++){
    let [x,y,r]=lobes[i]
    for(let k=0;k<12;k++){
     let a=rnd(-2.2,1.12),t=rnd(.74,.99)
     lobes.push([x+r*t*cos(a),y+r*t*sin(a),r*rnd(.09,.29)])
    }
   }
   shape.fill(-333)
   // Draw smooth unions in bounded rectangles.
   for(let [x,y,r] of lobes){
    let x0=max(0,floor((x+1430-r-111)*sx)),x1=min(w,ceil((x+1430+r+111)*sx))
    let y0=max(0,floor((y+892-r-111)*sy)),y1=min(h,ceil((y+892+r+111)*sy))
    for(let j=y0;j<y1;j++){
     let dy=j/sy-892-y,dy2=dy*dy
     for(let i=x0,k=j*w+x0;i<x1;i++,k++){
      let dx=i/sx-1430-x,d=r-sqrt(dx*dx+dy2),z=shape[k]
      let a=max(0,29-abs(d-z))
      shape[k]=max(d,z)+a*a/116
     }
    }
   }
   for(let j=0,k=0;j<h;j++){
    for(let i=0;i<w;i++,k++){
     let u=i/sx/177,v=j/sy/151
     let m=noise(u*.77+117,v*.79+54)-.5,b=noise(u*1.21,v*1.1)-.5
     let a=fbm(u+m*.96,v+b*.83,8,.615)-.5
     curl[k]=(a*133+m*51+b*28)
    }
   }
   for(let j=0,k=0;j<h;j++){
    for(let i=0;i<w;i++,k++){
      let a=curl[k],b=curl[max(0,k-round(36*sx))]
      let l=clamp(round(i+a*sx*1.53),0,w-1),m=clamp(round(j+b*sy*1.36),0,h-1)
      let d=shape[m*w+l]
      shade[k]=d*.76+shape[k]*.24-a*1.39-b*.32
    }
   }
   let rgba=new Uint8ClampedArray(w*h*4)
   for(let j=0,k=0;j<h;j++){
    for(let i=0;i<w;i++,k++){
     let d=shade[k]
     if(d<-104)continue
     let gradient=0
     for(let f=3;f<152;f*=3){
       let v=shade[max(0,j-round(f*sy))*w+min(i+round(f*sx),w-1)]
       gradient+=clamp((d-v)/(6*f),-.36,.36)
     }
     let light=clamp(.17+.38*gradient+.31*sstep(312,49,d)+.18*sstep(135,0,d)-curl[k]*.004)
     let rim=sstep(64,-14,d)
     let glow=clamp((light-.48)*.81+rim*.33)
     let n=light*light
     rgba[k*4]=lerp(86,234,light)+glow*90
     rgba[k*4+1]=lerp(38,153,light)+glow*77
     rgba[k*4+2]=lerp(33,65,n)+glow*118
     rgba[k*4+3]=clamp(sstep(-94,34,d)*.6+sstep(-21,16,d)*.4)*255
    }
   }
   return {w,h,curl,rgba}
 }
 const air=relief(),haboob=surface()
 let screen=haboob.getContext('2d').createImageData(width,height)
 function churn(t){
   let {w,h,curl,rgba}=air,data=screen.data
   let zoom=.81+.89*t*t,step=1/zoom
   let cx=4+1260*t+324*t*t,cy=616-43*t
   for(let j=0,k=0;j<height;j++){
    let y=(j-cy*sy)*step+892*sy
    let advection=((y+202*sy*t)|0)%h
    for(let i=0;i<width;i++,k+=4){
      let x=(i-cx*sx)*step+1430*sx
      if(x>=w-12){data[k+3]=0;continue}
      let u=clamp((x-142*t*sx)|0,0,w-1)
      let q=curl[advection*w+u],r=curl[min(h-1,advection+round(28*sy))*w+min(w-1,u+round(64*sx))]
      let xx=clamp(x+.43*q*sx,0,w-2),yy=clamp(y+.33*r*sy,0,h-2)
      let ix=xx|0,iy=yy|0,dx=xx-ix,dy=yy-iy
      let p=4*(iy*w+ix),v=p+4*w
      for(let c=0;c<4;c++,p++,v++){
        let a=lerp(rgba[p],rgba[p+4],dx),b=lerp(rgba[v],rgba[v+4],dx)
        data[k+c]=lerp(a,b,dy)
      }
    }
   }
   use(haboob,()=>{save();get().resetTransform();get().putImageData(screen,0,0);restore()})
 }
 const shadow=paint(()=>{
   img(neighbourhood)
   get().globalCompositeOperation='source-atop'
   rect(0,0,W,H,vgrad(0,900,'#64212066','#421224a5','#261529aa'))
 })
 const trunk=paint(()=>{
   let r=rng(673)
   let outline=[[94,0],[116,442,164,756,201,922],[56,922],[45,658,37,361,51,0]]
   poly(outline,hgrad(26,132,'#231422','#44252a','#361922','#6e342b'))
   clip(outline)
   for(let i=0;i<35;i++){
     let y=i*27
     for(let k=-1;k<7;k++){
       let x=k*34+(i%2)*17
       let c=choose(r,['#471c1e','#60322b','#2c1821','#533328'])
       let z=r(0,12)
       poly([x,y-14,x+24,y-21,x+30,y+z,x+16,y+z+13,x-12,y-4],c,'#211322',2.45)
       line(x+16,y+z+10,x+28,y+z,tint('#ffb954',r(.12,.32)),3.93)
     }
   }
   for(let i=0;i<1601;i++){
     let x=r(0,201),y=r(-50,920)
     line(x,y,x+r(-2,3),y+r(2,11),tint('#ffac52',r(.033,.19)),r(.4,1.63))
   }
   restore()
   lines([[97,0],[116,442,164,756,201,922]],'#e2883b97',3)
 },230,930)
 function palm(t,gust){
   let r=rng(1643),sweep=.26*gust+.033*sin(t*14)
   img(trunk,-73,-3)
   for(let j=0;j<16;j++){
    let flip=j%4===1?-1:1,theta=r(-1.7,.7),length=r(290,487),curve=r(.72,1.67),phase=r(0,6)
    let start=theta-.56*sweep,arc=curve*(.97-.31*gust)
    let x=0,y=0,stem=[],sh=choose(r,['#172222','#202020','#132525','#20261d','#331f1e'])
    let n=47
    for(let i=0;i<=n;i++){
      let u=i/n,ang=start+arc*u+.125*sin(phase+t*18-5*u)*u*(.22+.91*gust)
      let dx=length/n*cos(ang)*flip,dy=length/n*sin(ang)
      x+=dx;y+=dy
      stem.push([x,y])
      if(i<5)continue
      for(let d of [-1,1]){
        let l=r(48,94)*pow(sin(u*PI),.63)
        let k=.3+.13*sin(phase+u*4+t*9)+.13*gust
        let a=ang+d*k*1.82+.07*sin(t*8+phase+u*13)
        let x1=x+l*cos(a)*flip+gust*18*u,y1=y+l*sin(a)+14*sin(u*PI)
        let w=d*4*flip
        let m=(x+x1)/2+7*flip,q=(y+y1)/2-11
        let leaf=choose(r,[sh,'#182127','#1b2622','#2c2b1c','#2b1d20'])
        poly([[x,y],[m+w,q-6,x1,y1],[m-w,q+7,x,y]],leaf)
        if(r()<.39)lines([[x,y],[m+w,q-5,x1,y1]],tint('#ffa947',r(.12,.62)*(1-gust*.71)),r(.46,1.58))
      }
    }
    lines(stem,sh,4.37)
    lines(stem,'#ad77383f',1.46)
   }
   for(let i=0;i<69;i++){
     let a=r(-2.9,.42)+sweep*.25,dx=r(37,97)*cos(a),dy=r(40,138)*sin(a)
     poly([[0,18],[-6+dx*.57,dy*.54,dx,dy],[10+dx*.61,dy*.39,1,25]],choose(r,['#1b1b1d','#372123','#1a241c','#1c1e20']))
   }
   for(let i=0;i<8;i++){
     let a=r(-.91,.82),u=sin(a)*27,v=cos(a)*85
     line(0,3,u,v,'#281d1d',11)
     for(let j=0;j<26;j++){
       let x=u+r(-12,13),y=v+r(-38,23)
       ell(x,y,r(3,6),r(6,11),choose(r,['#6c321f','#52291e','#351d1c','#1c151f']))
     }
   }
 }
 function pennants(t,gust){
   let r=rng(392)
   let a=67,b=536,c=1012,d=948
   const point=u=>[a+(c-a)*u,b+(d-b)*u+4*u*(1-u)*(47-19*gust+3*sin(13*t-3*u))]
   for(let i=0;i<13;i++){
     let u=i/13,[x,y]=point(u),[xx,yy]=point(u+.071)
     let phase=r(-2,3),len=r(96,177)
     let c=choose(r,['#c73019','#15474b','#cf5631','#913620','#df8a34'])
     let phi=1.43-1.56*gust+.36*sin(phase+t*26+1.4*gust)
     let prev=[[x,y],[xx,yy]],v=(x+xx)*.5,w=(y+yy)*.5
     for(let j=1;j<=18;j++){
       let p=j/18
       let angle=phi+.32*sin(phase+23*t-7*p)+.17*p*sin(phase+41*t-12*p)
       v+=cos(angle)*len/18
       w+=sin(angle)*len/18
       let q=(1-p)*.5,m=(1-p)*(.5+.68*p*sin(phase+32*t-p*8.61))
       let next=[[v-(xx-x)*q,w-(yy-y)*m],[v+(xx-x)*q,w+(yy-y)*m]]
       let fabric=j===3||j===14?'#d7ad5a':c
       let shade=mix(fabric,'#261524',.13+.32*(.5+.5*cos(phase+23*t-p*7))+.13*gust)
       poly([prev[0],prev[1],next[1],next[0]],shade,shade,.87)
       prev=next
     }
   }
   lines(Array.from({length:51},(_,i)=>point(i/50)),'#29161b',4.46)
   for(let i=0;i<3;i++){
    let v=b+i*4
    lines([[-54,v-9],[34,v+8,67,v]],'#221520',5.94)
    lines([[-54,v-9],[34,v+8,67,v]],'#e3864354',2.1)
   }
 }
 function grit(t,gust){
   let r=rng(713)
   for(let i=0;i<1483;i++){
     let s=r(.21,1),z=r(.88,2.52),height=r(-126,1084)
     let x=mod(r(0,1850)+961*s*t+2381*z*t*t,1850)-131
     let y=height+49*sin(i+t*8*s)+92*sin(t*3.5*z+i*3.6)
     let k=r(-.35,.54)
     let u=s*(7+17*gust)*z
     let color=choose(r,['#ffac46','#fcda91','#ff9c3b','#ffecbb','#643023'])
     let alpha=r(.061,.398)*sstep(k,k+.53,gust)
     line(x,y,x-u,y+u*(.16*sin(x*.003+t*9)+.09*cos(i+t*5)),tint(color,alpha),s*s*z+.17)
   }
 }
 function draw(t){
   let gust=clamp(.08+.08*sin(17*t)+.92*sstep(.19,.94,t))
   let shakeX=gust*(.91*sin(t*58)+1.45*cos(92*t)),shakeY=gust*(1.81*sin(t*76.3)+1.22*cos(39*t))
   let dim=sstep(.487,.78,t)
   let backX=-4-20*t,backY=-3-11*t,backZ=1.021
   img(sunset,backX,backY,backZ)
   img(far,backX,backY,backZ)
   churn(t)
   img(haboob,backX,backY,backZ)
   let q=1-dim
   glow(backX+1144*backZ,backY+245*backZ,364,'#ff973f',.25*q,1,'lighter')
   let v=1.1*t-.41
   flock(27,26,577+801*t,509-425*t,202,71,6.8,t,'#311d29',1,169)
   flock(34,34,414+1510*v,392-641*v+17*sin(t*8),189,84,9.2,t,'#382529',1,263)
   let x=-13-57*t+shakeX,y=-4-27*t+shakeY
   img(neighbourhood,x,y,1.051)
   img(shadow,x,y,1.051,dim)
   for(let [u,w] of mirrors){
     let l=1-sstep(.001,.041,abs(t-.045-.69*noise(u,w)))
     if(l>.01&&dim<1)glint(x+1.051*u,y+1.051*w,30,'#ffab51',l*(1-dim)*.86,.012)
   }
   if(t>.27){
     let u=-852+3153*(t-.27)
     rect(0,0,W,H,hgrad(u-610,u+242,tint('#ee8c3c',.26),tint('#f8b258',.19),'#e28c4900'))
   }
   let ax=57-87*t+shakeX*1.33,ay=86-61*t+shakeY*1.54
   move(ax,ay)
   palm(t,gust)
   pennants(t,gust)
   restore()
   if(t>.56){
     let u=-700+(t-.56)*5721
     let r=rng(551)
     for(let i=0;i<66;i++){
      let x=u+r(-1630,113)+sin(t*4+i)*63,y=r(30,964)+sin(t*6+i*5.36)*111
      glow(x,y,r(102,394),i%3?'#f7b262':'#803621',r(.03,.24),r(.31,.79),'source-over')
     }
   }
   grit(t,gust)
 }
 return {draw,grain:3.5,glow:.265,core:157,vignette:.33}
}
