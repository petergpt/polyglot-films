// Atmosphere, distance and scale. No bitmaps are read by this module.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K
 function stops(arr,y){
   if(!Array.isArray(arr[0]))arr=arr.map((v,i)=>[i/(arr.length-1),v])
   for(let i=1;i<arr.length;i++)if(y<=arr[i][0])return mix(arr[i-1][1],arr[i][1],clamp((y-arr[i-1][0])/(arr[i][0]-arr[i-1][0])))
   return arr.at(-1)[1]
 }
 // Painted sky from a highlight direction, height profiles, and eroded cloud banks
 // with two octaves of domain warp. Density gradient models the lit edge.
 function sky(opts={}){
   let {seed=7,sky=['#121f50','#63448a','#faa37e'],horizon=560,cloudTop='#634673',cloudBase='#f99474',rim='#ffc191',sun=[965,365,480,'#ffbd74',.95],cloud=.57,stretch=1,roll=0,slope=0,scale=1,exposure=.88,thick=.12,spec=1,turbulence=.4,stars=0,flat=0,glaze=0,fog=0}=opts
   let c=get(),w=c.canvas.width,h=c.canvas.height,im=c.createImageData(w,h),data=im.data
   let [sunX,sunY,sunR,sunC,sunP]=sun,sc=rgb(sunC),rc=rgb(rim)
   let field=new Float32Array(w*h)
   for(let j=0,m=0;j<h;j++){
    let y=j/sy
    if(y>horizon+40||!cloud){m+=w;continue}
    for(let i=0;i<w;i++,m++){
      let x=i/sx,ry=y-horizon+slope*(x-sunX),k=1+1.7*clamp(y/horizon)
      let u=(x-800)/(308*scale)*k+seed*.712, v=(ry+roll*abs(x-sunX))/(145*stretch*scale)*(1.85+.85*clamp(y/horizon))+seed
      let a=noise(u*.9,v*.8+23),b=noise(u*2.85+1.6,v*3.1)
      u+=(a-.5)*turbulence
      v+=turbulence*(b-.45)+.2*(a-.5)
      let cum=fbm(u,v,7,.57)
      field[m]=cum*.77+(a*.6+b*.4)*.23+flat*(.5-abs(y-horizon*.7)/horizon)
    }
   }
   let step=max(1,round(3*sy))*w
   for(let j=0,m=0;j<h;j++){
    let y=j/sy,alt=clamp(y/horizon)
    let skyc=rgb(stops(sky,alt))
    let base=rgb(mix(cloudTop,cloudBase,alt))
    for(let i=0;i<w;i++,m++){
     let x=i/sx,dx=(x-sunX)/sunR,dy=(y-sunY)/sunR
     let d=dx*dx+dy*dy
     let power=clamp(sunP*exp(-d*1.08))
     let rho=field[m],opacity=cloud?exposure*(1-sstep(horizon-32+fog,horizon+10+fog,y))*sstep(cloud-thick*.4,cloud+thick*.6,rho):0
     let dr=field[min(m+step,w*h-1)]-rho
     let edge=clamp((1-sstep(cloud-.013,cloud+.145,rho))*.53-dr*3.2)*spec
     let illumination=clamp(edge*(.32+.45*power+alt*.24)+power*.27+glaze)
     for(let a=0;a<3;a++){
       let bg=lerp(skyc[a],sc[a],power)
       let fg=lerp(base[a],rc[a],illumination)
       data[4*m+a]=lerp(bg,fg,opacity)
     }
     data[4*m+3]=255
    }
   }
   c.putImageData(im,0,0)
   let r=rng(seed*171)
   for(let i=0;i<stars;i++){
    let x=r(0,W),y=r(0,horizon*.79),q=pow(r(),3)
    dot(x,y,.32+q*1.2,tint('#fff7df',r(.38,1)*(1-y/horizon)**1.4))
    if(q>.94)glow(x,y,8,'#c6e7ff',.37,1,'lighter')
   }
 }
 function sun(x,y,r,c='#fffadc',cc='#ff8b4b',a=1){
  glow(x,y,r*8,cc,a*.3,1,'lighter');glow(x,y,r*2.1,cc,a*.48)
  dot(x,y,r,tint(c,a))
  glow(x,y,r*1.47,c,a*.39,1,'lighter')
 }
 function ridge(seed,y,amp,freq,fill,bot=H,rough=.57,offset=0){
  let pts=[[-5,bot]]
  const ht=x=> y-amp*(fbm(x/freq+offset,seed,7,rough)-.45)*2.7
  for(let x=-5;x<=W+6;x+=1)pts.push([x,ht(x)])
  pts.push([W+6,bot]);poly(pts,fill)
  return ht
 }
 // Distant life. Skylines are built from variable floor plans, roof equipment,
 // a vertical lighting gradient, warm rooms and reflected strips of sunlight.
 function city(opts){
  let {seed=322,x0=-5,x1=1605,base=620,bottom=H,h=120,w=50,step=7,dark='#302a50',light='#91648c',window=['#ffeea2','#e49a59','#adefea'],lit=.22,sunX=970,rim='#ffb488',glass=.35,mast=.2,shape=()=>1,rise=()=>0,ext=.01,alpha=1,floors=.2,cluster=false}=opts
  let r=rng(seed),yend=bottom
  save();get().globalAlpha*=alpha
  for(let x=x0;x<x1;){
   let ww=w*r(.4,1.45),hh=h*r(.2,1.03)*shape(x),y=base-rise(x)-hh
   if(r()<ext)y-=r()*h
   let m=clamp(r()*.75+max(0,(1-abs(x-sunX)/500))*.31)
   let face=mix(dark,light,m*.79),side=mix(dark,light,r()*.34)
   let cx=x+ww*r(.1,.54)
   let sx0=x<sunX?cx:x,sx1=x<sunX?x+ww:cx
   rect(x,y,ww,yend-y,side)
   rect(sx0,y,sx1-sx0,yend-y,vgrad(y,yend,face,side))
   let fstep=step*r(.78,1.14)
   if(r()<.63)rect(x+ww*.16,y-fstep*.52,ww*r(.12,.65),fstep*.7,face)
   if(r()<.58)rect(x+ww*.12,y-fstep*1.45,ww*.36,fstep*1.5,side)
   if(r()<mast){
     let tx=x+ww*r(.2,.8),ty=y-r(.05,.38)*hh
     line(tx,y,tx,ty,side,max(.55,w*.025));line(tx-5,ty+4,tx+5,ty+4,side,.7)
     if(r()<.5)dot(tx,ty,.9,'#fb907a')
   }
   if(r()<.66)rect(x,y,ww,.89,tint(rim,r(.22,.75)))
   if(r()<glass)rect(x<sunX?x+ww-1:x,y,ww*.03,(yend-y)*r(.22,1),tint(rim,r(.24,.86)))
   let dx=fstep*r(.67,1.56),win=dx*r(.44,.88),height=fstep*r(.18,.69),glaze=r()<glass
   for(let yy=y+fstep*.67;yy<yend;yy+=fstep){
     let lum=lit*(cluster?r(.01,2.4):1)
     if(r()<floors)rect(x,yy-.22,ww,height+.36,tint(r()<.5?dark:light,r(.14,.79)))
     for(let xx=x+dx*.34;xx+win<x+ww;xx+=dx){
       if(r()<lum)rect(xx,yy,win,height,tint(choose(r,window),r(.39,.99)))
       else if(glaze||r()<.45)rect(xx,yy,win,height,tint(r()<.7?dark:light,r(.24,.8)))
     }
   }
   x+=ww*r(.86,1.17)
  }
  restore()
 }
 function bird(x,y,size,angle,phase,c='#292341',tilt=1){
  let h1=sin(phase),h2=sin(phase-.7),len=.65+.35*abs(cos(phase)),ht=.18+.21*h1
  move(x,y,size,angle)
  let p=(d,k)=>[d*.5*len,-h1*.57*k,d*(.76*len+.24),-h2*.68*k+.075]
  let wing=(d,k)=>poly([[0,0],p(d,k),[d*.67*len,-h1*.41*k+.03,d*.48*len,-h1*.48*k+.076],[d*.25*len,-h1*.19*k+.12,0,.09]],c)
  wing(-1,tilt);wing(1,1);ell(.014,.05,.115,.088,c);restore()
 }
 function flock(seed,n,x,y,w,h,size,t,c='#27263f',direction=1,delta=1){
  let r=rng(seed)
  for(let i=0;i<n;i++){
    let dx=r(-w,w),dy=r(-h,h),s=r(.5,1.3),p=r(0,tau),d=r(.78,1.14)
    bird(x+dx+direction*t*d*delta,y+dy+sin(p+t*5)*h*.12,size*s,sin(p+t*2)*.28,p+t*(35+r(-7,9)),c,d)
  }
 }
 return {sky,sun,ridge,city,bird,flock,stops}
}
