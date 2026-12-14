// Ground-space ripples bend the reflected tram and the shop lights extending
// across the road. Stone joints stay fixed to the track as the camera retreats.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K
 let top=floor(377*sy), depth=height-top
 const mirror=surface(W,depth/sy)
 const field=mirror.getContext('2d').createImageData(width,depth)
 const shine=field.data
 function reflection(cam,tram,shops){
   let {f,eye,van,vp,F,retreat,x,y,s}=cam
   use(mirror,()=>{
     save();get().translate(0,-top/sy)
     rect(0,371,W,H,vgrad(379,898,'#efb379','#9cd8d5','#517893','#2a5e81'))
     rect(0,374,W,660,hgrad(0,1600,'#1b293b','#904b3e','#ea995c','#fffadd','#f7a72f','#37455f'))
     glow(978,686,139,'#ffe69d',.98,3.16,'lighter')
     shops({...cam,mirror:true,pt:(z,u,h)=>cam.pt(z,u,-h)})
     tram(cam)
     restore()
   })
   const g=get(),src=mirror.data(),patch=g.getImageData(0,top,width,depth),buf=patch.data
   const yr=cam.y+488*s
   for(let v=0,k=0;v<depth;v++){
     let h=(v+top)/sy
     if(h<van+16){k+=width*4;continue}
     let scale=(h-van)/eye,z=F/scale-retreat
     if(z>11900){k+=width*4;continue}
     let origin=cam.pt(z,0)[0]
     let slope=1/(sx*scale)
     let stratum=z/34,brick=abs(stratum-round(stratum))
     let level=floor(stratum),stagger=(level&1)*.5+noise(level*.69,40)*.28
     let grade=clamp((h-van)/509),dt=f*.0035
     for(let u=0;u<width;u++,k+=4){
       let p=u/sx,X=(p-origin)/scale
       if(abs(X)>2351)continue
       let pool=noise(X*.0041+8,z*.0047+1)
       let small=noise(X*.041,z*.087+dt)
       let x0=X*.0184+stagger,m=abs(x0-round(x0))
       let haze=noise(X*.0172,z*.0239)
       let rough=(small-.5)+.43*(noise(X*.063,z*.159+dt)-.5)
       let wet=clamp(.59+(pool-.5)*.58+(haze-.5)*.296)
       let bend=clamp(.25+.61*grade+.74*(1-wet))
       let dx=rough*(8+grade*38)*bend
       let dy=(rough*114+86*(haze-.5)+40*(small-.5))*bend
       let rx=clamp(round(u+dx*sx),0,width-1),ry=clamp(round(v+dy*sy),0,depth-1)
       let idx=(ry*width+rx)*4
       let bright=(src[idx]+src[idx+1]*1.9+src[idx+2]*.5)/870
       let rim=max(0,(small-.76))*210*bright
       let pave=abs(X)>935
       let gloss=(pave?.18:.27)*wet+(pave?.24:.64)*wet*bright
       gloss*=sstep(11900,9400,z)
       let gap=sstep(.05+grade*.01,0,min(m,brick))
       let rock=noise(floor(x0)*.61,level*.91)
       let l=1-.42*gap+(rock-.5)*.28+rough*.24
       let light=.98-abs(p-985)/851
       let gold=clamp(1-abs((p-973+rough*184)/153))
       let spec=max(0,small-.54)*gold*131
       for(let c=0;c<3;c++){
        let d=buf[k+c]
        let reflection=src[idx+c]
        let q=lerp(d,reflection,gloss)
        q+=(c===0?1:c===1?.74:.35)*spec+rim
        buf[k+c]=q*l+9*small
       }
     }
   }
   save();g.resetTransform();g.putImageData(patch,0,top);restore()
   glow(cam.x,yr,s*469,'#071324',.82,.179,'source-over')
   glow(cam.x,yr+37*s,s*223,'#f34423',.37,.421,'lighter')
   let r=rng(224)
   for(let j=0;j<72;j++){
     let depth=r(0,1),z=cam.front-84-depth*778
     if(z+cam.retreat<309)continue
     let a=r(-232,241),[u,v]=cam.pt(z,a),size=cam.size(z)
     let b=r(2.4,45)
     let c=j%3?'#ff6126':'#ffc149'
     if(v<926)glow(u,v,b*size,c,.26+.11*sin(5*j+f*.11),.119,'lighter')
   }
 }
 function drizzle(cam){
   let {f,x,y,s}=cam
   let r=rng(921),amount=1-.79*sstep(46,120,f)
   if(f<25)return
   for(let i=0;i<547;i++){
     let z=r(.32,1.63),u=mod(r(-30,1690)+f*2.9*z,1720)-44,v=mod(r(-30,1020)+f*16*z,1020)-60
     let wet=r(.08,.29)*amount*sstep(25,45,f),len=z*r(4,21)
     line(u,v,u+len*.205,v+len,tint(i%2?'#e5f9ff':'#ffd893',wet),z*.92)
   }
   // Water flicks from the two steel flanges.
   for(let i=0;i<242;i++){
      let q=mod(r()+f*r(.015,.062),1),d=i%2?-1:1
      let u=r(31,174)*q*d,v=r(-194,-56)*q+157*q*q
      if(v>6)continue
      let x0=x+(d*186+u)*s,y0=y+(488+v)*s
      line(x0,y0,x0+u*.08*s,y0+v*.124*s,tint('#fff2ca',(.21+.51*r())*(1-q)),r(.47,1.56)*s)
   }
 }
 return {reflection,drizzle}
}
