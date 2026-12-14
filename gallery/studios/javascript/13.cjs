// Night bloom, a garden of engineered trees by a tropical bay.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,city}=require('./air.cjs')(K)
 const atmosphere=paint(()=>{
   sky({seed:557,horizon:719,sky:['#07062c','#192064','#512373','#f37a82'],cloudTop:'#1a1644',cloudBase:'#442264',rim:'#983f87',sun:[352,425,517,'#303f9d',.52],stretch:1.21,cloud:.54,thick:.14,stars:881})
   city({seed:151,base:757,bottom:910,h:218,w:54,step:6,dark:'#171b42',light:'#50427a',lit:.51,cluster:true,glass:.73,window:['#5bbaff','#d990eb','#fff5b0'],ext:.07})
   let r=rng(531)
   // Three lit towers and their overhanging roof garden
   move(422,708,.94)
   for(let j=-1;j<=1;j++){
    let x=j*111
    poly([[x-57,0],[x-34,-193,x-38,-323],[x+26,-327],[x+21,-134,x+53,0]],hgrad(x-49,x+38,'#2a2449','#352d61','#172245'))
    for(let k=0;k<66;k++){
     let v=-k*4.92,w=45-k*.24
     line(x-w,v,x+w,v-2,'#725d89',1.1)
     for(let n=-4;n<=4;n++)if(r()<.61)rect(x+n*6,v-3,4,2,choose(r,['#baa8fb','#ffc173','#e67fbb','#a5cae0']))
    }
    line(x-38,-319,x-57,0,'#ffb967',1.7)
   }
   poly([[-222,-347],[-171,-363,126,-354,181,-353],[238,-352,218,-333,147,-321],[-153,-310,-207,-317,-222,-347]],vgrad(-362,-312,'#ffd594','#b76cc1','#302655'),'#c9879e',1.66)
   for(let i=0;i<4;i++)line(-189,-344+i*4,176,-346+i*4,'#ffb574',1.3)
   for(let i=0;i<168;i++){
     let u=r(-158,172),h=r(4,18)
     rect(u,-356-h,1,h,'#301934');dot(u,-356-h,r(2,6),'#291832')
   }
   glow(2,-339,314,'#dc5f9b',.36,.37,'lighter')
   restore()
   rect(0,564,W,288,vgrad(564,827,'#18116300','#181649c5'))
 })
 function garden(seed,offset,depth){
   let r=rng(seed)
   for(let j=0;j<292;j++){
    let x=r(-56,1656),y=r(offset,917),s=depth*r(.69,1.31)
    move(x,y,s)
    for(let k=0;k<19;k++){
     let a=r(-1.65,1.65),len=r(27,116)
     let dx=sin(a)*len,dy=-cos(a)*len+r(-33,12)
     let c=choose(r,['#081838','#101637','#142a45','#052039','#082b4c','#070e25'])
     poly([[0,0],[dx*.28,dy*.67-8,dx,dy],[dx*.48,dy*.59,0,0]],c)
     if(k%4===0)lines([[0,0],[dx*.33,dy*.66,dx,dy]],'#276375',.97)
    }
    restore()
   }
 }
 const trees=[
  [75,704,.64,.89,1,'#20e6fd','#b957fe'],[608,703,.74,.74,15,'#57fce1','#fa48a8'],
  [1184,731,.79,.8,893,'#f37c48','#d451f0'],[1599,707,.72,.84,187,'#8bdcff','#2a90ff'],
  [1405,782,1.16,1.1,134,'#7149ff','#40e2ff'],[314,796,1.014,1.07,922,'#4a9dff','#e446a2'],
  [900,847,1.41,1.31,336,'#a146ff','#ff3c96']
 ]
 function branch(a,h,j,seed,p){
   let u=p**2.35,arm=48+170*u+24*sin(seed+j*3)*u
   let angle=a-.19*(1-p)+.08*sin(j*7+p*3)
   let x=cos(angle)*arm,y=-h-79*p-18*u+sin(angle)*(12+50*u)
   return [x,y]
 }
 function buildTree(T){
   let [x,y,s,w,seed,A,B]=T,r=rng(seed)
   let paths=[]
   move(x,y,s)
   let dark='#141137',steel='#4d3375'
   function trunk(u,j){
    let radius=31+16*u+26*(1-u)**7
    let a=j*.243+u*.78
    return [cos(a)*radius,-361*u+15*sin(a)]
   }
   for(let j=0;j<28;j++){
     let p=[]
     for(let i=0;i<=17;i++)p.push(trunk(i/17,j))
     lines(p,steel,3.2)
     if(j%2===0)paths.push(p)
   }
   poly([[-62,0],[-14,-96,-29,-282,-56,-361],[56,-361],[29,-282,14,-96,62,0]],hgrad(-48,49,'#15143c','#402c5d','#082739','#311342'))
   for(let i=0;i<2605;i++){
    let p=r(),u=r(-1,1),x=u*(29+18*p+18*(1-p)**7),y=-354*p
    ell(x,y,r(1.5,5.4),r(1,6),choose(r,['#18334a','#1d5c65','#344164','#59265d','#193354','#274462','#cd4490']),null,0,r(-1,1))
   }
   for(let j=12;j<27;j++){
    let p=[]
    for(let i=0;i<=17;i++)p.push(trunk(i/17,j))
    lines(p,dark,3.96);lines(p,j%2?steel:'#84407c',1.76)
    if(j%3===1)paths.push(p)
   }
   for(let i=0;i<11;i++){
    let h=-329-i*3.36
    ell(0,h,52+i*.27,12,dark,i%2?A:'#8d356b',1.76)
   }
   ell(0,-370,67,17,'#2e245c',B,3)
   ell(0,-372,58,13,'#673176','#f4ae95',2.94)
   glow(0,-364,139,B,.46,.52,'lighter')
   // Radial beams with smaller split arms and a ring of small leaves.
   let limbs=[]
   for(let j=0;j<49;j++){
    let a=j*tau/49
    limbs.push({a,j,depth:sin(a)})
   }
   limbs.sort((a,b)=>a.depth-b.depth)
   for(let {a,j,depth} of limbs){
     let p=[]
     for(let i=0;i<=23;i++)p.push(branch(a,361,j,seed,i/23))
     lines(p,dark,6.8)
     lines(p,mix(steel,B,.26+depth*.22),3.5)
     lines(p,tint(j%3?A:B,.59),1.13)
     paths.push(p)
     for(let v of [.59,.71,.81]){
      let u=v+.04*r(),m=branch(a,361,j,seed,u)
      let c=branch(a+.09,363,j,seed,u+.08),f=branch(a+.14,351,j,seed,1)
      lines([m,[...c,...f]],dark,3.3)
      lines([m,[...c,...f]],j%2?'#a85dc1':'#5c56bc',1.36)
      for(let i=0;i<6;i++){
       let q=r(.31,1)
       dot(lerp(m[0],f[0],q),lerp(m[1],f[1],q),r(.62,1.59),choose(r,[A,B,'#fcf8ff']))
      }
     }
     dot(...p.at(-1),2,'#ffe6f8')
   }
   for(let i=0;i<4;i++){
    let rr=115+25*i,a=[]
    for(let k=0;k<80;k++)a.push([rr*cos(k*tau/79),-422-i*11+rr*.25*sin(k*tau/79)])
    lines(a,tint(i%2?A:B,.47),i%2?1.71:1.12)
   }
   for(let j=0;j<351;j++){
    let angle=r(0,tau),rr=r(53,211),h=-387-rr*.37
    let x=cos(angle)*rr,y=h+sin(angle)*rr*.24+r(-8,11)
    dot(x,y,r(.56,1.89),tint(choose(r,[A,B,'#ffc3ef','#eedaff']),r(.47,1)))
   }
   restore()
   return {...T,paths}
 }
 let sets=[]
 const jungle=paint(()=>{
   garden(806,715,.79)
   for(let tree of trees)sets.push(buildTree(tree))
 })
 const walkway=paint(()=>{
   let point=(a,v)=>[258+1218*a,524+72*sin(a*PI*1.61)-a*30+v]
   let q=[]
   for(let i=0;i<=91;i++)q.push(point(i/91,0))
   for(let i=91;i>=0;i--)q.push(point(i/91,17))
   poly(q,'#6f2d47','#10132e',4)
   for(let i=0;i<4;i++){
    let p=[]
    for(let j=0;j<91;j++)p.push(point(j/90,-17+i*10.19))
    lines(p,i===0?'#fffabc':i===3?'#ffc864':'#983848',1.75)
   }
   for(let j=0;j<147;j++)line(...point(j/146,-17),...point(j/146,12),'#b35042',1.63)
   for(let j=0;j<36;j++)lamp(...point(j/35,8),1.31,'#fd8841')
   for(let [u,y,w] of [[317,555,93],[1406,407,99]]){
     ell(u,y,w,27,'#29112e','#ffb144',2.6)
     ell(u,y-11,w,23,'#502741','#fb9962',2)
     ell(u,y-28,w,23,null,'#ffd66d',1.4)
     for(let i=0;i<34;i++){
       let a=i*tau/34
       line(u+w*cos(a),y+23*sin(a)-28,u+w*cos(a),y+23*sin(a)-9,'#f7ab6e',1.35)
     }
     glow(u,y,w*1.67,'#eb4d2e',.24,.38,'lighter')
   }
   for(let d of [.054,.174,.28,.392,.505,.621,.751,.89,.954]){
    let p=point(d,-14)
    let x=d<.337?317:d<.73?904:1390,y=x===317?439:x===904?339:367
    for(let j=-1;j<2;j++)line(x,y,...point(d+j*.038,-16),'#8d688a',1.34)
   }
 })
 const near=paint(()=>{
   garden(454,826,1.17)
   let r=rng(224)
   for(let j=0;j<152;j++){
    let x=r(0,1600),y=r(785,938)
    if(abs(x-800)<360)y+=43
    move(x,y,r(.28,1.24))
    let color=choose(r,['#fa4097','#f7b8ef','#9341df','#6d6dff'])
    line(0,49,0,0,'#316255',2)
    for(let k=0;k<8;k++){
     let a=k*PI*.25
     ell(cos(a)*9,sin(a)*6,10,4.2,tint(color,.72),null,0,a)
    }
    dot(0,0,3,'#ffcf57')
    glow(0,0,36,color,.38,1,'lighter')
    restore()
   }
 })
 function illuminate(t){
   save();get().globalCompositeOperation='lighter'
   for(let T of sets){
    let {0:x,1:y,2:s,3:w,4:seed,5:A,6:B,paths}=T
    move(x,y,s)
    let phase=t*1.824-.20*x/1600+.138
    let start=phase%1
    if(start<0)start+=1
    let change=clamp((t-.48)*3.3)
    let amber=mix(B,'#ffbd48',change)
    let hot=mix(A,'#fc704d',change)
    let strength=exp(-((start-.59)**2)*29)
    for(let j=0;j<paths.length;j++){
     let p=paths[j],trunk=p.length<20
     let u=trunk?start*2.2:(start-.35)*2.19+.04*sin(j*6)
     if(u<0||u>1.26)continue
     let c=trunk?hot:amber
     for(let k=0;k<5;k++){
      let v=u-.061*k
      if(v<0||v>.999)continue
      let i=floor(v*(p.length-1)),a=p[i],b=p[i+1],f=v*(p.length-1)-i
      let xx=lerp(a[0],b[0],f),yy=lerp(a[1],b[1],f)
      let m=1-k*.16
      dot(xx,yy,2.1*m,tint(c,m))
      if(k===0){
       glow(xx,yy,trunk?24:26,c,.25,1,'lighter')
       dot(xx,yy,1.4,'#fffabf')
      }
     }
    }
    glow(0,-391,242,amber,.31*strength,.61,'lighter')
    glow(0,-341,114,hot,.58*exp(-((start-.413)**2)*74),1,'lighter')
    for(let j=0;j<68;j++){
     let u=mod(t*.37+sin(j*73+seed),1)
     let x=cos(171*j+seed)*156+u*38,y=-458-u*173-21*cos(j*9.24)
     dot(x,y,.21+1.96*(1-u),tint(j%2?hot:amber,(1-u)*.72))
    }
    restore()
   }
   restore()
 }
 function draw(t){
   img(atmosphere,-49*t,-14*t,1+.038*t)
   move(-123*t,-31*t,1+.077*t)
   img(jungle);illuminate(t);img(walkway)
   for(let j=0;j<83;j++){
     let u=j/82,x=258+1218*u,y=524+72*sin(u*PI*1.61)-u*30+6
     let a=.5+.5*cos(5*u-18*t)
     glow(x,y,54,'#ff7434',.22*a**4,.69,'lighter')
     dot(x,y,1.82,tint('#fff0b3',.27+.68*a))
   }
   restore()
   img(near,-212*t,-76*t,1+.145*t)
   let r=rng(1393)
   for(let j=0;j<82;j++){
    let x=r(12,1588)+55*sin(t*4+j),y=r(425,937)-46*cos(j*3+t*7),a=.5+.49*sin(j*31+t*26)
    lamp(x,y,r(.44,2.36),'#e8ff5c',a)
   }
 }
 return {draw,glow:.59,core:128,grain:3.19,vignette:.37}
}
