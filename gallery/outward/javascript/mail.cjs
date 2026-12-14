// Airborne post · a damp sheet twists about a bent long edge.
'use strict'
const {curve,camera}=require('./clock.cjs')
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K
 function blade(f){
   let x=271-542*sstep(9,44,f)+542*sstep(44,75,f)
   return {x,y:13*(x*x/73441-.32)}
 }
 function attached(cam) {
   let {x,y,s,f}=cam,w=blade(f)
   // The letter stays in the centre of the pane until the blade picks it up.
   let dx=w.x+26
   if(f<35)dx=min(13,dx)-max(0,19-abs(13-dx))**2/76
   return {x:x+dx*s,y:y+(w.y+64)*s,size:104*s,roll:-.163+.079*sin(f*.2)}
 }
 const start=attached(camera(59))
 function flight(cam) {
   let {f}=cam
   if(f<=59)return attached(cam)
   return {
    x:curve(f,[[59,start.x,13],[69,851,25],[79,1053,7],[83,1064,-3],[96,878,-9],[105,845,3],[122,1003,8],[143,1011,-5]]),
    y:curve(f,[[59,start.y,0],[67,430,-18],[75,291,-5],[84,352,5],[95,258,-16],[104,165,-2],[119,219,3],[143,162,-1]]),
    size:curve(f,[[59,start.size,-.5],[67,103,10],[76,267,25],[84,402,0],[96,266,-16],[114,118,-4.2],[143,62,-1.4]]),
    roll:curve(f,[[59,start.roll,.012],[68,-.51,-.04],[75,-.36,.08],[83,.203,-.012],[99,-.25,.012],[115,.29,.017],[131,-.17,-.037],[143,-.09,.025]])
   }
 }
 function letter(cam) {
   let {f}=cam,{x,y,size,roll}=flight(cam)
   move(x,y,size/300,roll)
   let air=sstep(55,71,f)
   let pitch=tau*sstep(62,80,f)+.54*air*sin((f-80)*.21)
   let yaw=air*(.34*sin(f*.16)+.18*cos(f*.45))
   let phase=f*.35,cr=cos(pitch),sr=sin(pitch),ca=cos(yaw),sa=sin(yaw)
   function pt(u,v,h=0){
     let k=(u+150)/300,q=v/85
     let warp=(.06+.94*air)*((k-.5)**2*44*sin(phase-.5*k)+18*k*sin(3.7*k-phase)+8*k*q*cos(phase+k*5))
     let p=(warp-h)*cr+v*sr
     let z=p*ca-u*sa
     let gain=913/(913+z)
     return [(u*ca+p*sa)*gain,(v*cr-(warp-h)*sr)*gain]
   }
   function boundary(p,h=0){
    let a=[]
    for(let j=0;j<p.length;j+=2){
      let k=(j+2)%p.length,n=ceil(hypot(p[j]-p[k],p[j+1]-p[k+1])/23)
      for(let i=0;i<n;i++)a.push(pt(lerp(p[j],p[k],i/n),lerp(p[j+1],p[k+1],i/n),h))
    }
    return a
   }
   let base=[-148,-85,148,-85,150,-83,150,83,148,85,-148,85,-150,83,-150,-83]
   let tone=clamp(.1+.67*(1-abs(cr))+.11*sin(f*.12))
   let wax='#df2420',dark='#69282a',cream=mix('#fff3cc','#a78466',tone)
   let paper=lin(-148,64,132,-55,mix(cream,'#b75c34',.3),cream,mix(cream,'#fffade',.78),cream)
   poly(boundary(base,-3),'#582b2a','#442331',2.7)
   poly(boundary(base),paper,'#e59255',1.38)
   const dyes=['#dc392b','#1c5078']
   for(let d of [-1,1]){
     for(let j=0;j<16;j++){
       let u=-143+17.69*j
       poly(boundary([u,d*81,u+9.8,d*81,u+15,d*70,u+5.2,d*70]),dyes[j%2])
     }
     for(let j=0;j<8;j++){
       let v=-67+j*17.26
       poly(boundary([d*146,v,d*146,v+9.6,d*134,v+14.9,d*134,v+5.3]),dyes[1-j%2])
     }
   }
   if(cr>0){
     let lower=boundary([-147,81,0,-12,147,81]).slice(0,-13)
     lines(lower,'#ac6744ae',2)
     poly(boundary([-148,-78,148,-78,7,19,-4,20]),'#73332665')
     poly(boundary([-148,-82,148,-82,7,11,-5,11],.81),lin(-98,-71,35,27,'#fff6d8',cream,'#eec098'),'#d89e64',1.44)
     for(let j=0;j<16;j++){
       let u=-143+17.69*j
       poly(boundary([u,-81,u+9.8,-81,u+15,-70,u+5.2,-70],1.03),dyes[j%2])
     }
     let m=pt(0,5,3)
     function ring(r,hue,edge,angle=0){
       let p=[]
       for(let j=0;j<39;j++){
         let a=tau*j/39,v=r*(1+.034*sin(9*a)+.038*cos(a*5))
         p.push(pt(v*cos(a),5+v*sin(a),angle))
       }
       poly(p,hue,edge,1.54)
     }
     ell(m[0]+.82,m[1]+2,32,29,'#67231f44')
     ring(29,'#ac251d',dark,0)
     ring(26,rad(m[0]-6,m[1]-10,32,'#ff7450','#ee3421','#ac1121'),'#ff7b42',3)
     ring(20,lin(...pt(-6,-15),...pt(7,24),'#b01419',wax,'#fa422a'),'#951923',4)
     let sheen=[]
     for(let i=0;i<12;i++){
       let a=3.6+i*.128
       sheen.push(pt(24*cos(a),5+24*sin(a),4))
     }
     lines(sheen,'#ffce83',2.9)
     if(f>=75&&f<=104)glint(...pt(-14,-14,4),24,'#ffdda2',sstep(6,0,abs(f-86))*.96,-.128)
     dot(...pt(11,-8,5),2.4,'#ffbe67')
   }
   if(f>60){
     let r=rng(87)
     for(let i=0;i<713;i++){
      let u=r(-132,131),v=r(-65,63)
      if(u*u+v*v<981)continue
      lines([pt(u,v),pt(u+r(-1,6),v+r(-2,2))],tint(i%3?'#9f6c41':'#ffe6ac',r(.02,.153)),.48)
     }
     for(let j=0;j<12;j++){
       let u=r(-111,125),v=r(-60,61),z=r(.83,2.97)
       if(u*u+v*v<1222||abs(cr)<.45)continue
       let [x,y]=pt(u,v,1.2)
       ell(x,y,z,z*.84,'#a444172a')
       ell(x+.4,y-1,z*.79,z*.44,'#fffaf4a4')
     }
   }
   restore()
   if(f>60&&f<93)glint(x+size*.291,y-size*.229,126,'#fff0aa',sstep(5,.1,abs(f-80))*.69,.115)
 }
 function droplets(cam){
   let r=rng(199)
   for(let i=0;i<78;i++){
     let a=r(59.4,79),p=cam.f-a
     let {x,y,size}=flight(camera(a)),u=r(-.44,.46),v=r(-.27,.27)
     let dx=r(-1.2,10.5),dy=r(-8,8),z=r(.64,4.9)
     if(p<0||p>21)continue
     let k=p/21
     x+=size*u+dx*p;y+=size*v+dy*p+1.25*p*p
     line(x,y,x-dx*.41,y-(dy+2.5*p)*.41,tint('#fff0b8',.63*(1-k)),z*(1-k))
     if(z>3.9)glow(x,y,13,'#ffd48c',.62*(1-k),1,'lighter')
   }
 }
 return {blade,letter,droplets,flight}
}
