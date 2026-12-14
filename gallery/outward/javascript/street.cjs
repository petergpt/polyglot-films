'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K
 const ink='#1c2434',wood='#352130',sunny='#ffd678'
 function roadbed(cam){
   let {f,van,pt,eye,F,retreat}=cam
   let a=11900,b=F*eye/(941-van)-retreat
   const base=van+F*eye/(a+retreat)
   rect(0,base,W,H-base,vgrad(base,894,'#9a7371','#3c475b','#193144','#101f2f'))
   glow(936,base,832,'#ffb462',.68,.48,'lighter')
   function edge(offset,h=0){
     let p=[]
     for(let i=0;i<=130;i++){
       let z=b+(a-b)*(i/130)**1.65
       p.push(pt(z,offset,h))
     }
     return p
   }
   let band=(x,y,h,c)=>poly(edge(x,h).concat(edge(y,h).reverse()),c)
   for(let d of [-1,1]){
     band(934*d,6760*d,0,vgrad(base,876,'#ad7770','#3b4050'))
     band(932*d,6730*d,43,vgrad(base,911,'#c68f65','#484457','#252338'))
     band(939*d,948*d,44,'#f7d586')
     band(938*d,956*d,14,ink)
   }
   let r=rng(641)
   for(let j=0;j<1579;j++){
     let z=r(-4700,7643)
     let x=r(-914,915),w=r(9,52),d=r(17,54)
     if(z<b)continue
     let col=tint(choose(r,['#f1c99b','#921f1d','#132631','#a3ced4']),r(.048,.211))
     poly([pt(z,x),pt(z,x+w),pt(z+d,x+w),pt(z+d,x)],col)
   }
   for(let d of [-1,1]){
     let u=d*176
     band(u-22,u+22,0,'#131e2b')
     band(u-14,u+14,0,hgrad(225,1024,'#426389','#fed985','#719eb4','#fcd57d'))
     band(u-7,u+5,1,'#25293b')
     band(u+11,u+14,1,'#ffe1a1')
   }
   for(let j=0;j<1361;j++){
     let z=r(-4610,6898),x=r(-894,923)
     let w=r(.44,2.64),d=r(4,41)
     if(z<b)continue
     let [u,v]=pt(z,x)
     let h=cam.size(z),power=1-sstep(31,248,abs(u-966))
     let c=choose(r,['#5bc8da','#f4b76b','#132633','#ffa75f'])
     rect(u,v,h*d,h*w,tint(c,.057+.27*power))
     if(j%17===0)glow(u,v,h*d*1.69,c,.29,.11)
   }
   for(let j=0;j<123;j++){
     let z=r(-4400,4882),x=r(-889,879),phase=mod(r()+.031*f,1)
     if(z<b)continue
     let [u,v]=pt(z,x),h=cam.size(z)
     ell(u,v,phase*42*h,phase*13*h*h,null,tint('#ffda9a',.45*(1-phase)),2*h)
   }

 }
 function block(cam,z0,z1,d,offset,n,paint,seed){
   let {f,pt,size,retreat}=cam
   if(z1+retreat<170)return
   const L=z1-z0,s0=cam.road(z0)+d*offset,s1=cam.road(z1)+d*offset
   const p=(u,h,inset=0)=>{
     let z=z0+u
     let x=lerp(s0,s1,u/L)-cam.road(z)-d*inset
     return pt(z,x,h)
   }
   let x0=p(max(0,170-z0-retreat),0)[0],x1=p(L,0)[0]
   if(d>0?min(x0,x1)>1750:max(x0,x1)<-150)return
   let r=rng(seed),h=504+(n-1)*518
   let cool=mix(ink,paint,.42),dark=mix(ink,paint,.15)
   let tile=choose(r,['#8a2d34','#203f51','#1a5960','#6e3b31'])
   let upper=plane((u,v)=>p(u,v))
   const A=upper
   // Paved pavement and the pools of reflected shop light.
   if(z0+retreat>150){
    let glowX=p(351,0),k=size(z0+351)
    glow(...glowX,k*390,'#ef6c25',.44,1.56,'lighter')
    glow(...glowX,k*239,'#ffaf5e',.66,.19,'lighter')
   }
   const facing=z0+retreat>127
   if(facing){
     let q=plane((u,v)=>pt(z0,d*(offset+u),v))
     q.rect(0,35,2900,h-35,q.grad(0,h,0,100,cool,dark,wood))
     q.poly([0,h,630,h+214,2388,h+215,2901,h],tile)
     q.rect(0,h-36,2390,45,cool)
     for(let j=0;j<5;j++){
      let u=j*350+147
      for(let k=0;k<n;k++){
       let y=174+k*518
       q.rect(u,y,167,226,ink)
       q.rect(u+16,y+8,141,204,k%3===0?'#de9053':'#233241')
       q.rect(u+62,y+2,14,218,cool)
       q.rect(u,y+142,168,16,dark)
       q.rect(u-12,y-16,192,26,paint)
       if(k===0&&j%2===0)glow(...q.pt(u+86,y+81),size(z0)*214,'#ed7124',.64,1,'lighter')
      }
     }
   }
   if((x0-x1)*d<5)return
   let face=A.grad(0,73,L,h,ink,cool,paint,mix(paint,'#ffcb70',.42))
   A.rect(0,48,L,h-48,face)
   A.rect(0,h-23,L,26,wood)
   A.rect(0,h+5,L,12,sunny)
   A.rect(0,h+21,L,24,'#7c322c')
   A.rect(0,45,L,475,tile)
   A.rect(0,503,L,22,sunny)
   A.rect(0,526,L,21,ink)
   let cols=max(2,round(L/351)),step=L/cols
   let trim=mix(paint,ivory,.43)
   function lampPost(u){
    let z=z0+u,k=size(z)
    if(z+retreat<191||k<.08)return
    let p0=p(u,561),p1=p(u,646,263),p2=p(u,563,263)
    if(p2[0]<-134||p2[0]>1734)return
    line(...p0,...p1,ink,8*k);line(...p(u,658),...p1,ink,13*k)
    line(...p1,...p2,ink,4*k)
    move(...p2,k)
    poly([-41,-27,0,-49,41,-27,30,-15,-32,-15],iron)
    poly([-30,-20,30,-20,23,48,-24,48],'#ffc85c',ink,6)
    line(-9,-17,-9,48,iron,4)
    rect(-27,47,55,9,iron)
    lamp(0,9,17,'#ff8c31')
    glow(0,12,181,'#ffad39',.58,.89,'lighter')
    restore()
   }
   if(!cam.mirror){
    // Glazed blue and white ceramic panels under the balcony rails.
    if(seed===6108||seed===3733||seed===3872){
      let base=seed===3733?'#5c857e':'#51779a'
      let m=seed===3733?'#1a555c':'#144568'
      A.rect(0,501,L,h-545,base)
      let unit=55
      for(let i=0;i<L/unit-1;i++){
       let u=(i+.5)*unit,z=z0+u
       let x=p(u,345)[0]
       if(x<-108||x>1690||z+retreat<224)continue
       for(let j=0;j<round((h-598)/unit);j++){
         let y=563+(j+.5)*unit
         if(p(u,y)[1]<-108)break
         let q=unit*.49
         A.rect(u-q,y-q,2*q,2*q,(i+j)%7===0?'#7497b3':base,null,0)
         A.poly([u,y-q,u+q,y,u,y+q,u-q,y],m)
         A.poly([u,y-q*.77,u+q*.36,y-q*.36,u+q*.8,y,u+q*.33,y+q*.35,u,y+q*.8,u-q*.33,y+q*.35,u-q*.8,y,u-q*.35,y-q*.34],(i+j)%2?'#bbbfa0':'#e6d294')
         A.rect(u-7.7,y-7.7,15.4,15.4,m)
       }
      }
    }else{
      let marks=rng(seed+515)
      for(let j=0;j<173;j++){
        let u=marks(8,L-39),y=marks(549,h-55)
        if(z0+u+retreat<151||h<631)continue
        A.rect(u,y,marks(4,72),marks(3,31),tint(j%3?ink:ivory,marks(.021,.121)))
      }
    }
    for(let k=1;k<n;k++){
      A.rect(0,k*518+26,L,21,dark)
      A.rect(0,k*518+39,L,11,trim)
      A.rect(0,k*518+5,L,13,tint(ink,.27))
    }
    for(let u of [16,L-17]){
     A.rect(u-10,42,21,h-56,dark)
     A.rect(u-2,42,7,h-56,trim)
     for(let k=1;k<=n;k++)A.rect(u-8,k*448,21,16,ink)
    }
   }
   for(let k=0;k<n;k++){
    let h=32+518*k
    for(let j=0;j<cols;j++){
      let u=(j+.5)*step,z=z0+u
      let heated=r()<.29||k===0
      let w=k===0?step*.852:step*.452
      if(z+retreat<128)continue
      let x=p(u,h)[0],s=size(z)
      if(x<-s*w||x>1603+s*w)continue
      let y=h+(k===0?21:98),height=k===0?332:278
      A.rect(u-w*.58,y-14,w*1.16,height+42,trim)
      A.rect(u-w*.5,y,w,height,ink)
      let c1=heated?'#ff9f40':'#30495a',c2=heated?'#8e3932':'#152236'
      A.rect(u-w*.466,y+8,w*.924,height-15,A.grad(u,y,u,y+height,c2,c1))
      A.rect(u-6,y,11,height,wood)
      A.rect(u-w*.53,y+height*.67,w*1.06,12,wood)
      if(heated)glow(...p(u,y+height*.59),w*s*.93,'#ef6519',.37,1.29,'lighter')
      if(k>0){
        for(let sign of [-1,1]){
          let a=u+sign*w*.759
          A.rect(a-w*.14,y,w*.28,height,dark)
          if(s>.153)for(let l=0;l<7;l++)A.rect(a-w*.12,y+l*37+8,w*.24,6,cool)
        }
        let B=plane((u,v)=>p(u,v,77))
        B.rect(u-w*.77,y-27,w*1.54,17,ink)
        B.rect(u-w*.77,y+56,w*1.54,8,ink)
        for(let g=0;g<10;g++)B.rect(u+w*(g*.16-.72),y-15,5,73,ink)
        if((k+j+seed)%3===0){
          B.rect(u-w*.52,y-1,w*.99,32,'#aa4932')
          for(let g=0;g<12;g++){
           let q=p(u+w*(g/12-.44),y+42+13*sin(g*15),79)
           dot(...q,s*18,'#214445')
           dot(q[0],q[1]-8*s,s*7.61,g%2?'#ff6c56':'#ef3742')
          }
        }
      }else{
        for(let g=0;g<3;g++)A.rect(u-w*.42,y+g*69+28,w*.86,11,wood)
        A.rect(u-w*.44,y+5,w*.85,64,cool)
      }
    }
   }
   // Independent folding shades, iron stays, scalloped fronts and brass lights.
   let col=seed%2?'#aa211a':'#115967'
   let nPanels=seed===3733?12:17
   let shade=seed!==6108&&seed!==6917&&seed!==6756
   if(shade){
    let a0=L*(seed%2?.059:.164),a1=L*(seed%3?.92:.834)
    let deep=seed%3===0?199:279
    for(let j=0;j<nPanels;j++){
     let a=lerp(a0,a1,j/nPanels),b=lerp(a0,a1,(j+1)/nPanels)
     if(z0+a+retreat<173)continue
     let prev=p(a,423),next=p(b,423),near=p(a,329,deep),far=p(b,329,deep)
     let light=j%2?col:ivory,shadow=j%2?mix(col,ink,.54):'#bf8258'
     poly([prev,next,far,near],lin(...prev,...near,mix(light,ink,.52),light,light,mix(light,'#ffe083',.39)))
     poly([near,far,p(b,293,deep),[...p((a+b)*.5,267,deep),...p(a,293,deep)]],shadow)
     line(...near,...far,tint('#ffe792',.75),1.1)
     if(j%4===0&&z0+a+retreat>208)lamp(...p(a,278,deep),6*size(z0+a),'#ff9f2b',.87)
     if((j===0||j===nPanels-1)&&!cam.mirror){
       let u=j===0?a:b
       line(...p(u,241),...p(u,311,deep),ink,3.1)
       line(...p(u,416),...p(u,330,deep),ink,2.1)
     }
    }
   }else if(!cam.mirror){
     // Boxes of citrus and the view through the shutters.
     let m=rng(seed*703)
     for(let j=0;j<cols;j++){
       let u=(j+.5)*step,z=z0+u
       if(z+retreat<273||p(u,314)[0]<-230||p(u,314)[0]>1830)continue
       let c=plane((a,b)=>p(a,b,77))
       c.rect(u-step*.44,42,step*.88,121,wood)
       c.rect(u-step*.41,67,step*.82,71,'#692519')
       c.rect(u-step*.41,141,step*.82,11,'#dc8144')
       for(let b=0;b<3;b++)c.rect(u-step*.4,68+b*21,step*.8,8,'#b96336')
       for(let k=0;k<32;k++){
         let a=u+m(-.37,.37)*step,b=157+m(0,35)
         let z=size(z0+a)
         dot(...p(a,b,80),m(8,17)*z,choose(m,['#d54018','#f18c25','#9f3014','#efac29','#457041']))
       }
       let rack=choose(m,['#9a3430','#2b594f','#194666'])
       for(let k=0;k<11;k++){
         let a=u-step*.4+step*k*.075
         A.rect(a,238,14,26+8*sin(k),rack)
         A.rect(a+3,263+8*sin(k),6,14,rack)
         A.rect(a+1,244,9,9,'#e2c277')
       }
       A.rect(u-.4*step,234,.8*step,8,ink)
       glow(...p(u,354),step*size(z),sunny,.45,.61,'lighter')
     }
   }
   if(seed%2===0||seed===3145)lampPost(L*.42)
 }
 const ivory='#ffe0a6',iron='#111b27'
 function buildings(cam){
   let r=rng(7362)
   for(let sign of [-1,1]){
    let z1=sign===-1?9210:5770
    let j=0
    while(z1>-5710){
     let z0=z1-r(1103,1590)
     let shade=choose(r,['#ca6241','#c09b63','#447a91','#ca8b39','#dfa053','#9b5444'])
     let n=clamp(floor(r(3,5.1)-max(0,z1/3001)),1,5)
     let off=sign<0?r(1190,1314):r(1559,1730)
     if(sign===-1||z1<-970||z1>2692)block(cam,z0,z1,sign,off,n,shade,floor(r(100,9122)))
     z1=z0;j++
    }
   }
 }
 function wires(cam){
   let {pt,size,retreat,front,road}=cam
   const span=2161
   function wirePoint(z){
     let a=floor(z/span)*span,t=(z-a)/span
     let u=lerp(road(a),road(a+span),t)-road(z)
     return pt(z,u,1471-65*t*(1-t))
   }
   let wireline=[]
   for(let i=-24;i<97;i++){
     let z=i*span/14
     if(z+retreat<166)continue
     wireline.push(wirePoint(z))
   }
   lines(wireline,'#342433cf',1.92)
   for(let i=-1;i<7;i++){
    let z=i*span,s=size(z)
    if(z+retreat<709)continue
    let center=wirePoint(z)
    let l=pt(z,-1260,1593),r=pt(z,1540,1591)
    let weight=clamp(4*s,.77,3.41)
    lines([l,pt(z,-411,1512)],'#44344191',weight)
    lines([[...pt(z,-411,1512)],[...pt(z,0,1508)],[...pt(z,331,1514)],r],'#44344191',weight)
    line(...pt(z,0,1508),...center,'#352439',weight*1.36)
    if(i>=0){
     for(let d of [-1,1]){
      let u=d===-1?-1260:1540
      let lower=pt(z,u,39),upper=pt(z,u,1637)
      line(...lower,...upper,'#30313a',8.72*s)
      line(...pt(z,u+2.47,49),...pt(z,u+2.47,1637),'#c9783b',1.67*s)
      line(...pt(z,u,1412),...pt(z,u-123*d,1521),'#252632',4.2*s)
      line(...pt(z,u-123*d,1521),...pt(z,u,1577),'#252632',4.2*s)
      dot(...pt(z,u,1604),11*s,ink)
      dot(...upper,s*11,'#5b4643')
     }
    }
    if(i>=1){
      wire(...l,...pt(z+span,-1260,1593),17*s,'#3629369e',max(.76,s*3.24))
      wire(...r,...pt(z+span,1540,1591),22*s,'#362936ab',max(.73,s*4))
    }
   }
   let top=wirePoint(front+913),foot=pt(front+231,0,702)
   line(...foot,...top,iron,cam.s*11)
   line(foot[0]-3,foot[1],top[0]-2,top[1],'#de8d46',cam.s*3.1)
   line(...wirePoint(front+861),...wirePoint(front+996),iron,cam.s*13)
 }
 function street(cam,rain,reflected){
   roadbed(cam)
   rain.reflection(cam,reflected,buildings)
   buildings(cam)
   wires(cam)
 }
 return {street}
}
