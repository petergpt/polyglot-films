// Fictional final approach over Kowloon. World coordinates are in metres.
// A pinhole camera pitches up, tracking a bank and the passing undercarriage.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,ridge,city}=require('./air.cjs')(K)
 const bg=paint(()=>{
   sky({seed:375,sky:['#2a648a','#6aa8c9','#fae5bd','#efae75'],horizon:819,cloud:.5,cloudTop:'#456185',cloudBase:'#c87f75',rim:'#ffdf9a',sun:[1116,378,540,'#fff1bb',.82],stretch:.96,roll:.065,scale:1.7,turbulence:.8,thick:.161,glaze:.1,spec:1.9})
 })
 let pitch,ct,st
 function project(x,y,z){
   let dist=z*ct+y*st
   return [800+931*x/max(1,dist),498-931*(y*ct-z*st)/max(1,dist),dist]
 }
 function face(p,c,s,w=1){
   let off=0
   let pts=[]
   for(let v of p){
    if(v[2]<0)return
    pts.push(v[0],v[1])
   }
   poly(pts,c,s,w)
 }
 let staticBlocks=[]
 function block(side,d,h,depth,se,seed){
   let r=rng(seed),sign=side,off=sign*r(24,39)
   let color=choose(r,['#4b5460','#6e6060','#af8c77','#6b5e5d','#777371','#738287','#ae9178'])
   let dark=mix(color,'#1a2232',.65),pale=mix(color,'#ffca8c',.6)
   let wall=sign<0?mix(color,'#f2bf86',.23):mix(color,'#222b3a',.34)
   let features=[]
   function quad(a,b,c,d,f){features.push([a,b,c,d,f])}
   function panel(x,z0,z1,y0,y1,col){
    quad([x,y0,z0],[x,y1,z0],[x,y1,z1],[x,y0,z1],col)
   }
   function front(z,x0,x1,y0,y1,col){
    quad([x0,y0,z],[x0,y1,z],[x1,y1,z],[x1,y0,z],col)
   }
   function roof(y,x0,x1,z0,z1,col){
    quad([x0,y,z0],[x1,y,z0],[x1,y,z1],[x0,y,z1],col)
   }
   let width=r(12,26)*sign,wt=off-sign*.18
   panel(off,d,d+depth,-66,h,wall)
   front(d,off,off+width,-66,h,dark)
   roof(h,off,off+width,d,d+depth,pale)
   let rows=round((h+39)/3.3)
   for(let i=0;i<rows;i++){
    let y=h-2.8-i*3.3
    let office=r()<.47
    panel(wt,d,d+depth,y-.18,y+.078,dark)
    for(let z=d+.73;z<d+depth-1;z+=2.9){
     let a=r(),f=a<.23?choose(r,['#e4a461','#efc78b','#9ecfc4']):choose(r,['#263349','#1a2637','#396071','#42616c'])
     panel(wt,z-.115,z+2.2,y+.31,y+2.5,dark)
     panel(wt,z,z+2.1,y+.43,y+2.31,f)
     panel(wt,z+.1,z+1.95,y+1.36,y+1.44,wall)
     panel(wt,z+1,z+1.097,y+.36,y+2.36,wall)
     if(office||r()<.41){
       panel(off-sign*.597,z-.283,z+2.48,y-.023,y+.36,pale)
       roof(y-.03,off-sign*.6,off,z-.29,z+2.48,dark)
       for(let j=1;j<6;j++)panel(off-sign*.623,z+j*.39,z+.08+j*.39,y+.26,y+.9,dark)
       panel(off-sign*.623,z-.21,z+2.37,y+.91,y+1,dark)
     }
     if(r()<.38){
       let x0=off-sign*.92
       panel(x0,z+.19,z+1.12,y-.73,y-.04,r()<.6?'#b8b3a5':'#766556')
       for(let j=0;j<3;j++)panel(x0,z+.29,z+1.03,y-.61+j*.16,y-.535+j*.16,dark)
       front(z+.19,x0,off,y-.73,y-.04,'#3b3a44')
       roof(y-.73,x0,off,z+.19,z+1.12,'#34363c')
     }
    }
    for(let x=1;x<abs(width)-1.5;x+=2.7){
     let u=off+x*sign
     front(d,u,u+1.84*sign,y+.25,y+2.39,r()<.23?'#d49a62':'#142636')
     front(d,u,u+1.84*sign,y+1.32,y+1.39,wall)
    }
   }
   for(let z=d+.44;z<d+depth;z+=6.1){
    panel(wt,z,z+.28,-41,h,r()<.4?pale:dark)
   }
   panel(wt,d,d+depth,h-.2,h+.26,pale)
   front(d,off,off+width,h-.19,h+.31,wall)
   for(let i=0;i<6;i++){
    let z=r(d,d+depth),xt=off+sign*r(.8,9),height=r(1,5)
    panel(xt,z,z+.124,h,h+height,dark)
    panel(xt,z-.617,z+.69,h+height-.29,h+height-.18,dark)
   }
   if(r()<.61){
    let y=r(3,h-2),x=off-sign*.67,z=d+4,size=sign*r(1.6,4)
    let c=choose(r,['#ff5d4c','#66efe5','#fcaf3e','#ff6939'])
    front(z,x,x-size,y-12,y,'#2c2532')
    for(let u of [0,1])front(z,x-u*size,x-u*size-sign*.13,y-12,y,c)
    for(let j=0;j<4;j++){
      let a=x-size*.5,b=y-1.52-j*2.98
      quad([a-size*.35,b,z],[a,b+1.25,z],[a+size*.35,b,z],[a,b-1.25,z],c)
      quad([a-size*.18,b,z],[a,b+.8,z],[a+size*.18,b,z],[a,b-.8,z],'#4c222b')
    }
   }
   staticBlocks.push({features,d,sign,off,h,depth})
 }
 let r=rng(376)
 for(let sign of [-1,1]){
   for(let z=4;z<272;){
    let d=r(14,24),h=min(42,r(16,34)*(1+z*.0022))
    block(sign,z,h,d,sign,floor(r(123,5758)))
    z+=d+r(.8,3.6)
   }
 }
 staticBlocks.sort((a,b)=>b.d-a.d)
 function buildings(){
   for(let {features,d,sign,off,h,depth} of staticBlocks){
    let a=project(off,h,d),b=project(off,h,d+depth)
    if(a[1]>984&&b[1]>984||b[0]<-390||b[0]>1990)continue
    for(let [a,b,c,d,color] of features){
      let p=project(...a),q=project(...b),u=project(...c),v=project(...d)
      if(min(p[1],q[1],u[1],v[1])>932||max(p[1],q[1],u[1],v[1])< -12)continue
      if(min(p[0],q[0],u[0],v[0])>1632||max(p[0],q[0],u[0],v[0])< -32)continue
      if(min(p[2],q[2],u[2],v[2])<3){
       let pts=[]
       for(let [e,f] of [[a,b],[b,c],[c,d],[d,a]]){
         let g=e[2]*ct+e[1]*st,h=f[2]*ct+f[1]*st
         if(g>=3)pts.push(project(...e))
         if((g>=3)!==(h>=3)){
          let k=(3-g)/(h-g)
          pts.push(project(lerp(e[0],f[0],k),lerp(e[1],f[1],k),lerp(e[2],f[2],k)))
         }
       }
       if(pts.length>2)face(pts,color)
      }else face([p,q,u,v],color)
    }
   }
 }
 function jet(t){
   let z=440-491*t,y=68-12*t,x=-7+11*t
   let ca=cos(.34*cos(t*6.7)),sa=sin(.34*cos(t*6.7))
   let heading=.06*cos(t*5)
   function P(a,b,c){
    let X=ca*a-sa*b+c*heading,Y=sa*a+ca*b-c*.046
    let p=project(x+X,y+Y,z+c)
    p[3]=X*X+Y*Y+c*c
    return p
   }
   let faces=[],lights=[]
   function pane(pts,c,w=.58){
    let p=pts.map(v=>P(...v)),depth=0
    for(let v of p)depth+=v[2]
    faces.push([depth/p.length,p,c,w])
   }
   function rings(yc,xc,data,n,palette,focus=0){
    for(let i=1;i<data.length;i++){
     let [z0,w0,h0,up0]=data[i-1],[z1,w1,h1,up1]=data[i]
     let point=(f,a,b,z,up)=>[xc+a*cos(f),yc+b*sin(f)+up,z]
     for(let j=0;j<n;j++){
       let u=tau*j/n,v=tau*(j+1)/n,mid=(u+v)*.5
       let lit=clamp(.48+.38*cos(mid-1.02)+.14*cos(mid-2.1)+.083*cos(i*.49))
       let f=mix(palette[0],palette[1],lit)
       if(focus&&sin(mid)<-.63)f=mix(f,'#393e51',.37)
       if(focus&&sin(mid)<-.43&&sin(mid)>-.64)f=mix(f,'#a82d2b',.78)
       if(focus&&i===3&&sin(mid)<-.75)f=mix(f,'#33364a',.27)
       pane([point(u,w0,h0,z0,up0),point(u,w1,h1,z1,up1),point(v,w1,h1,z1,up1),point(v,w0,h0,z0,up0)],f)
     }
    }
   }
   let fuselage=[[-32.4,.08,.12,-.53],[-32.1,.91,.91,-.45],[-31.4,1.83,1.64,-.41],[-29.83,2.51,2.42,-.21],[-27,3.03,3.04,-.02],[-22,3.31,3.29,0],[-16,3.33,3.31,0],[-9,3.33,3.31,0],[-3,3.33,3.32,0],[3,3.33,3.31,0],[10,3.33,3.31,0],[16,3.26,3.24,.04],[20,3.09,2.89,.24],[25,2.35,2.18,.74],[30,1.24,1.26,1.53],[34,.11,.15,2.37]]
   rings(0,0,fuselage,36,['#4e5464','#fff5d8'],1)
   for(let s of [-1,1]){
    let high='#e3d3b1',shade='#78839a',low='#303854',red='#d34433'
    // The wing comprises swept panels and a lowered flap edge.
    let sections=[[2,-10,8,-.5],[8,-6,10,-.12],[18,1,12,.79],[30,10,14,2.61],[33,12.6,14.8,3.12]]
    for(let i=1;i<sections.length;i++){
     let [a,b,c,h]=sections[i-1],[d,e,f,g]=sections[i]
     let q=(u,v)=>[s*lerp(a,d,u),lerp(h,g,u)-.63*sin(PI*v),lerp(lerp(b,e,u),lerp(c,f,u),v)]
     for(let k=0;k<9;k++){
      let u=k/9,v=(k+1)/9
      pane([q(0,u),q(1,u),q(1,v),q(0,v)],[high,'#a1b3ba','#858b99','#737d91','#707b87','#797b82','#7d8795','#4e5461','#9399a1'][k])
     }
     for(let k=0;k<5;k++){
      let z=k*.2
      let u=q(z,.74),v=q(z,1)
      pane([u,[u[0]+s*.13,u[1]-.19,u[2]],v],low)
     }
     if(i<=3)pane([q(0,.89),q(1,.89),[d*s,g-.54,f+1.1],[a*s,h-.54,c+1.1]],'#546378')
    }
    pane([[s*33,3.12,12.6],[s*33,3.12,14.8],[s*34,5.73,15.1],[s*33.26,5.32,14.3]],red)
    pane([[s*1.8,1,22],[s*13.1,2.1,31],[s*13,2.17,33],[s*1.6,1,30]],shade)
    pane([[s*1.7,1.1,29],[s*13,2.17,33],[s*1.8,1.17,31]],red)
    let xx=s*10.47
    pane([[xx,-.33,-5],[xx,-2.54,-8.41],[xx,-2.52,-1],[xx,.23,1.23]],low)
    let motor=[[-10.4,1.5,1.49,0],[-10.1,1.88,1.83,0],[-8,1.95,1.91,0],[-5.43,1.74,1.69,.15],[-4.6,1.41,1.38,.22],[-3.3,.91,.89,.21],[-2.42,.37,.37,.27]]
    rings(-2.93,xx,motor,28,['#202b44','#d1dce6'])
    function disc(d,r,c){
     let pts=[]
     for(let j=0;j<32;j++)pts.push([xx+r*cos(j*PI/16),-2.93+r*sin(j*PI/16),d])
     pane(pts,c)
    }
    disc(-10.4,1.57,'#e1dbcb');disc(-10.45,1.36,'#0b1424')
    for(let i=0;i<18;i++){
      let u=i*PI/9+13*t
      pane([[xx,-2.93,-10.48],[xx+1.24*cos(u),-2.93+1.24*sin(u),-10.49],[xx+1.14*cos(u+.15),-2.93+1.14*sin(u+.15),-10.49]],'#314052',.14)
    }
    disc(-10.53,.26,'#c7beb1')
    // Main landing gear
    for(let g of [1,6]){
     let u=s*(g===1?5.5:2.38)
     pane([[u-.17,-1.33,g],[u+.17,-1.31,g],[u+.16,-6.93,g],[u-.16,-6.92,g]],low)
     pane([[u-.22,-5.23,g],[u+.22,-5.38,g],[u+1.7*s,-1.6,g],[u+1.45*s,-1.6,g]],'#495167')
     for(let d of [-1,1])for(let l of [-1,1]){
       let block=u+.32*d,k=g+.63*l
       pane([[block-.23,-6.2,k-.54],[block+.23,-6.2,k-.54],[block+.23,-7.34,k-.54],[block-.23,-7.34,k-.54]],'#111723')
       pane([[block-.23,-7.34,k-.54],[block+.23,-7.34,k-.54],[block+.23,-7.34,k+.49],[block-.23,-7.34,k+.49]],'#192231')
     }
    }
    // Flight deck glazing and wing roots carry the brightest landing lights.
    pane([[.16*s,.37,-31.88],[1.44*s,.19,-31.53],[2.14*s,.69,-30.12],[.27*s,1.16,-31.27]],'#162336')
    lights.push([P(4.2*s,-.87,-8.9),'#ffd483'])
    lights.push([P(33.1*s,3.2,13.61),s<0?'#ff2624':'#60fdab'])
   }
   // Cargo hatches, pitot fairings, drains and belly markers.
   for(let m=0;m<9;m++){
    let g=m*4-18
    pane([[-1.22,-3.15,g],[1.22,-3.15,g],[1.22,-3.15,g+.042],[-1.22,-3.15,g+.042]],'#202e3c',.29)
    for(let s of [-1,1]){
     pane([[s*.94,-3.28,g+.7],[s*1.25,-3.19,g+.7],[s*1.25,-3.19,g+1.11],[s*.94,-3.28,g+1.11]],'#677382',.27)
    }
   }
   pane([[-1,-3.11,3.21],[1,-3.11,3.21],[1,-3.11,11.12],[-1,-3.11,11.12]],'#3c465a')
   pane([[0,2,15],[0,12.5,29],[0,12.1,33],[0,2,31]],'#a02d32')
   pane([[-.22,-1.6,-25],[.22,-1.6,-25],[.21,-6.52,-24],[-.21,-6.52,-24]],'#28303d')
   for(let s of [-1,1]){
    let v=s*.28
    pane([[v-.21,-5.8,-25],[v+.21,-5.8,-25],[v+.21,-6.94,-25],[v-.21,-6.94,-25]],'#141421')
   }
   faces.sort((a,b)=>b[0]-a[0])
   for(let [d,p,color,w] of faces)if(d>6)face(p,color,color,w)
   for(let [p,c] of lights)if(p[2]>9&&p[1]>-50){
     let size=clamp(277/p[2],1,7)
     lamp(p[0],p[1],size,c,.91);glint(p[0],p[1],size*16,c,.66)
   }
 }
 function draw(t){
   pitch=.063+1.01*sstep(.476,1,t)
   ct=cos(pitch);st=sin(pitch)
   img(bg,0,-301+pitch*273,1.36)
   let horizon=498+931*st/ct
   if(horizon<1071){
    ridge(112,horizon-21,119,386,'#857880',1458)
    ridge(20,horizon+27,79,236,'#78626b',1458)
    // Painted approach marker high on the hill.
    ridge(23,horizon-42,38,215,'#806052',1450,.48)
    poly([738,horizon+7,766,horizon-62,789,horizon-86,834,horizon-101,894,horizon-52,897,horizon+3],'#776152')
    for(let i=0;i<6;i++)for(let j=0;j<3;j++)rect(797+7*i,horizon-69+j*8,7.1,8.1,(i+j)%2?'#a94a42':'#dbc1a7')
    rect(0,horizon,W,1038,'#7b6971')
    city({seed:174,base:horizon+21,bottom:horizon+232,h:69,w:22,step:4,lit:.19,dark:'#745a55',light:'#a49684',x0:581,x1:1021})
    let r=rng(465)
    for(let j=0;j<97;j++){
     let u=770+r(0,66),v=horizon+r(49,386)
     rect(u,v,r(2,6),r(2,5),choose(r,['#e5b46c','#552632','#867561']))
    }
    let road=plane((x,z)=>project(x,-34,z).slice(0,2))
    road.rect(-29,25,58,467,'#494451')
    for(let k=-3;k<=3;k++){
     for(let j=0;j<29;j++){
      let z=66+j*13,x=4*k
      road.rect(x,z,.1,5,'#bba882')
      if(r()<.74){
       let v=63+mod(z-63+t*(k<0?44:-62),377)
       road.rect(x+.84,v,2.3,5,choose(r,['#e8b375','#aac6c9','#703234','#282738']))
       let p=project(x+1.44,-33.9,v)
       lamp(p[0],p[1],.84,k<0?'#ef361a':'#fcffde')
      }
     }
    }
   }
   jet(t)
   buildings()
   // High cables in the gap between the closest upper floors.
   let l=staticBlocks.find(b=>b.sign<0&&b.d<70),r=staticBlocks.find(b=>b.sign>0&&b.d<70)
   for(let i=0;i<4;i++){
    let p=project(l.off,l.h-2-i*.24,l.d+4+i*.89),q=project(r.off,r.h-3-i*.26,r.d+4+i*.89)
    wire(p[0],p[1],q[0],q[1],84+i*6,'#25283b',1.24+i*.27)
   }
   glow(827,549+pitch*369,482,'#ffc98b',.52,.93)
   glow(1231,225+337*pitch,653,'#ffc46d',.18,1,'lighter')
 }
 return {draw,core:166,glow:.28,grain:3.3,vignette:.28}
}
