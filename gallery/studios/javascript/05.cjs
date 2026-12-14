// Reykjavík in midwinter. The light curtains use sheared lookup fields pointing
// toward an off-screen magnetic zenith.
'use strict'
module.exports=K=>{
 const {W,H,width,height,sx,sy,sin,cos,sqrt,pow,floor,ceil,min,max,abs,round,hypot,atan2,PI,tau,exp,mod,clamp,lerp,smooth,sstep,rng,choose,rgb,col,tint,mix,noise,fbm,surface,paint,use,save,restore,move,img,lin,vgrad,hgrad,rad,rect,rr,ell,dot,line,path,poly,lines,clip,vec,glow,lamp,glint,plane,wire,dots,frame,get}=K

 const {sky,ridge}=require('./air.cjs')(K)
 const backdrop=paint(()=>{
   sky({seed:211,horizon:565,sky:['#050c25','#121b40','#193456','#825e84'],sun:[521,400,579,'#146680',.49],cloud:0,stars:1846})
 })
 const backData=backdrop.getContext('2d').getImageData(0,0,width,height)
 const skyData=get().createImageData(width,height)
 const strips=[new Float32Array(2480*3),new Float32Array(2480*3),new Float32Array(2480*3)]
 function aurora(t){
   let dest=skyData.data,source=backData.data
   dest.set(source)
   for(let i=0;i<3;i++)for(let p=0;p<2480;p++){
     let x=p-440,a=t*3.18+i*6,b=x/323+a*.99
     let curve=sin(b+1.91*sin(x/346-t*2.68+i*2.04))*.31+.26*sin(1.75*b+t*2.6+sin(b))
     let xx=x+97*sin(t*3.3+x*.006+i*2.1)+i*260
     let rough=noise(xx*.015,i+t)*.28+noise(xx*.057,i*7+t*.83)*.18+noise(xx*.24,i*5+t*.31)*.089
     let ripple=sin(xx*.02+sin(x*.01)*1.48+a)*5.4+sin(xx*.045+a)*2.2
     strips[i][p*3]=326+92*(i-1)+curve*(i===0?280:161)+.067*(x-770)*cos(t*2.13)+ripple
     strips[i][p*3+1]=(.68+.42*sin(x*.003+t*3.45+i*1.9)+.24*cos(x*.009-a))*(rough+.18)
     strips[i][p*3+2]=131+89*noise(xx*.0026,i*33+t*.87)+21*sin(xx*.033+t)
   }
   for(let j=0,m=0;j<floor(545*sy);j++){
    let y=j/sy,stretch=1.41-y*.00089
    for(let i=0;i<width;i++,m+=4){
     let x=i/sx,p=(x-713)*stretch+713+440
     let r=0,g=0,b=0
     for(let k=0;k<3;k++){
       let xx=p+(k-1)*(y-281)*.12,ix=xx|0,u0=xx-ix
       if(ix<0||ix>=2478)continue
       let band=strips[k],u=ix*3
       let h=lerp(band[u],band[u+3],u0)-y
       if(h< -61)continue
       let depth=lerp(band[u+2],band[u+5],u0),q=h/(depth*1.26)
       let l=sstep(-.18,.045,q)*exp(-max(0,q)*2.3)*max(0,lerp(band[u+1],band[u+4],u0))
       let high=l*sstep(.17,.94,q)
       let edge=l*exp(-abs(q)*7)
       if(k===1){r+=l*38+high*216+edge*27;g+=l*277-high*97+edge*62;b+=l*152+high*93+edge*22}
       else if(k===2){r+=l*56+high*157;g+=l*127+edge*98;b+=l*143+high*93}
       else{r+=l*111+high*157;g+=l*61+edge*122;b+=l*192+high*153}
     }
     dest[m]+=r;dest[m+1]+=g;dest[m+2]+=b
    }
   }
   get().putImageData(skyData,0,0)
 }
 function church(x,y,s){
   move(x,y,s)
   let ice='#c2e0fa',glint='#efffef',slate='#36456b',steel='#293957',lit='#ffd18e'
   rect(-86,-78,172,78,slate)
   for(let d of [-1,1]){
    for(let i=15;i>=1;i--){
     let x=i*9*d,h=45+181*exp(-i*.174)
     rect(x-5,-h,10,h,hgrad(x-5,x+5,ice,'#839dc4',slate))
     rect(x-2,-h+5,3,h-7,steel)
     rect(x-5,-h,10,2,glint)
     if(i%2===0)rect(x-2,-h+17,2,h-31,tint(lit,.77))
    }
   }
   rect(-32,-241,64,241,hgrad(-32,32,slate,ice,ice,slate))
   rect(-23,-241,46,240,vgrad(-241,0,ice,'#889dc1','#576b93'))
   for(let j=0;j<6;j++){
    let x=-19+j*7
    rect(x,-174,4,121,steel)
    rect(x,-173,1.69,102,lit)
    rect(x,-229,4,17,steel)
   }
   poly([-32,-238,-6,-303,6,-303,32,-238],hgrad(-31,30,'#657ca6','#b7e1e2','#405679'))
   for(let i=-2;i<=2;i++)line(i*10,-238,i*2,-301,slate,1)
   dot(0,-304,5,lit);line(0,-328,0,-299,glint,1.82);line(-7,-322,7,-322,glint,1.61)
   dot(0,-194,11.6,steel,glint,1)
   for(let j=0;j<12;j++)dot(8*sin(j*PI/6),-194+8*cos(j*PI/6),.77,lit)
   lines([0,-201,0,-194,5,-191],glint,1.6)
   rect(-39,-36,78,36,ice)
   for(let i=-1;i<=1;i++){
    rect(18*i-6,-30,13,30,steel)
    rect(18*i-5,-29,10,26,lit)
   }
   glow(0,-14,127,'#ffc366',.74,1,'lighter')
   for(let i=-12;i<=12;i++)lamp(i*11,-4,1.64,'#ffad54')
   restore()
 }
 // Lots are grouped along rising streets. Short gable ends, long snowy roofs,
 // flat stair halls and shops all share the same cold sky and warm interiors.
 const winter=['#aa4349','#417d84','#375c82','#815463','#b78143','#6a83a1','#28576a','#848080','#7e3743']
 const ink='#102340',white='#def3ff',blue='#89aed5'
 const chimneys=[]
 function cottage(x,y,w,h,kind,paint,seed,direction=1,tiers=2,detail=1,smoking=false){
   const r=rng(seed),side=w*r(.15,.29),f=w-side,e=-h,v=side*.28
   const s=clamp(w/119,.12,1.54),a=s*3.3
   const rim=mix(white,paint,.11), wall=mix(paint,ink,.49), blush=mix(paint,white,.21)
   const fill=r(.36,.82), fire=choose(r,['#ffbb69','#ffda90','#ffa457','#ffe9ac'])
   move(direction===1?x:x+w,y)
   get().scale(direction,1)
   ell(w*.51,2,w*.68,s*6.4,tint('#304b77',.54))
   poly([f,0,w,-v,w,e-v,f,e],hgrad(f,w,wall,mix(paint,ink,.74)))
   rect(0,e,f,h,vgrad(e,0,mix(paint,ink,.26),mix(paint,white,.077),paint))
   if(detail){
    let step=kind==='h'?5.44:6.69
    if(kind==='g'||kind==='d'){
     for(let u=step*.46*s;u<f;u+=step*s)rect(u,e,s*1.19,h,tint(ink,.24))
    }else{
     for(let j=e+step*s;j<0;j+=step*s)rect(0,j,f,s*.83,tint(ink,.23))
    }
    rect(f-2*s,e,2*s,h,tint(rim,.79))
    rect(0,e,1.68*s,h,tint(rim,.74))
   }
   rect(0,-3.9*s,f,4*s,ink)
   line(f,-2*s,w,-v-2*s,ink,3.69*s)
   // Window ornament is tied to the size of each room. Some kitchens have
   // shades half drawn, some have thin curtains and some are already dark.
   function pane(cx,cy,ww,hh,light,style=0){
    let x=cx-ww*.5,y=cy-hh*.5
    let b=min(ww,hh)*.067
    let glass=light?(r()>.76?'#fff0b8':fire):choose(r,['#112541','#1c3859','#0c1c36'])
    if(light&&detail)glow(cx,cy,ww*1.85,'#ff9c45',.29,1.17,'lighter')
    if(!detail){
     rect(x,y,ww,hh,glass)
     if(ww>4.7)rect(cx-.42,y,.84,hh,ink)
     return
    }
    rect(x-b*2,y-b*2,ww+b*4,hh+b*4,ink)
    rect(x,y,ww,hh,light?vgrad(y,y+hh,mix(glass,'#ff9b54',.52),glass,'#ffe8ac'):glass,rim,b*1.32)
    if(ww>5.9&&light){
     if(style===1)rect(x,y,ww,hh*r(.13,.4),tint('#a44f39',.72))
     if(style===2){
      for(let d of [-1,1]){
       let u=cx+.49*ww*d
       poly([u,y,u-d*ww*.28,y,u-d*ww*.1,cy,u-d*ww*.23,y+hh,u,y+hh],'#9b4e3bb3')
      }
     }
     if(style===3){
      let z=hh*.12
      line(cx,y,cx,y+z,ink,b)
      poly([cx-z,cy-.19*hh,cx-.38*z,y+z,cx+.38*z,y+z,cx+z,cy-.19*hh],'#754135')
      dot(cx,cy-.164*hh,z*.46,white)
     }
     if(style===4){
      let u=cx+.14*ww
      poly([u-.23*ww,y+hh,u,cy-.33*hh,u+.21*ww,y+hh],'#284342')
      dot(u,cy-.36*hh,b*1.12,'#fffcac')
      for(let k=0;k<5;k++)dot(u+sin(k*4)*.079*ww,cy+hh*(k*.118-.15),b*.6,'#ffc24f')
     }
    }
    if(ww>9*s||!light)line(cx,y,cx,y+hh,ink,b*.93)
    if(style!==3)line(x,cy-hh*.065,x+ww,cy-hh*.065,ink,b)
    rect(x-b*2,y+hh+b,ww+b*4,b*1.7,blue)
    rect(x-b*2,y+hh+b,ww+b*3,b*.75,white)
   }
   let grid=kind==='h'||kind==='f'?r(17,24):r(22,33)
   let cols=clamp(round(f/(grid*s)),2,6)
   if(!detail)cols=clamp(round(f/6.7),2,8)
   let cw=f/cols,dy=(h-s*7)/tiers,door=floor(r(0,cols)),style=floor(r(0,5))
   let decorated=false
   let transverse=kind==='f'||(kind==='h'&&r()>.55)
   let openShop=kind==='s'
   for(let j=0;j<tiers;j++){
     let cy=e+3*s+dy*(j+.5)
     let seats=r(.69,1.32)*fill
     let hh=min(dy*.59,cw*1.16)
     for(let k=0;k<cols;k++){
      let cx=(k+.5)*cw
      if(detail&&j===tiers-1&&k===door){
        let ww=min(.58*cw,dy*.42)
        rect(cx-ww*.5,-dy*.81,ww,dy*.79,wall,rim,max(.62,s*1.52))
        rect(cx-ww*.31,-dy*.74,ww*.62,dy*.27,r()<.78?fire:ink)
        dot(cx-ww*.28,-dy*.31,s*.86,'#efb85d')
        rect(cx-ww*.84,-5*s,ww*1.68,s*4,blue)
        rect(cx-ww*.91,-3*s,ww*1.82,s*2,white)
        if(r()>.32){
         lamp(cx,-dy*.87,1.63*s,'#ffac4f')
         glow(cx,.7,ww*1.73,'#ffb54a',.54,.329,'lighter')
        }
      }else{
       let shop=openShop&&j===tiers-1
       let lit=shop||r()<seats
       let decor=shop?(k%2?3:4):r()<.54?style:0
       if(decor===4&&lit){
        if(decorated||detail&&seed%2&&k===0)decor=(seed+j+k)%4
        else decorated=true
       }
       if(lit&&!decor&&!shop)decor=(seed+j*3+k*17)%4
       pane(cx,cy,cw*(shop?.81:transverse?.72:.535),shop?dy*.66:hh*(transverse?.79:1),lit,decor)
       if(shop&&cw>16*s){
         let ax=cx-cw*.459,ay=cy-.36*dy
         for(let u=0;u<7;u++)rect(ax+u*cw*.131,ay-5*s,cw*.131,8*s,u%2?'#a94738':'#e8bf79')
         rect(ax,ay-6*s,.918*cw,2*s,white)
       }
      }
     }
     for(let k=0;k<2;k++){
      let u=.28+.44*k
      let x=f+side*u,yy=cy-v*u,ww=side*.242
      let light=r()<fill*.65
      poly([x-ww*.5,yy-hh*.45,x+ww*.5,yy-hh*.45-ww*.27,x+ww*.5,yy+hh*.45,x-ww*.5,yy+hh*.45+ww*.27],light?fire:'#132242',wall,.58)
      if(detail)line(x-ww*.52,yy+1,x+ww*.52,yy-1,wall,s*1.27)
     }
   }
   const peak=kind==='f'?0:kind==='g'?min(f*r(.33,.58),h*.67):min(f*r(.154,.269),h*.49)
   let px=f*r(.46,.54),rise=e-peak
   let hip=kind==='h'?f*.183:0
   if(kind==='g'){
    // A glancing side plane keeps the snowy ridge visible behind the gable.
    poly([px,rise,px+side,rise-v,w+3*s,e-v,f+3*s,e],lin(px,rise,w,e,white,blue,'#5679a5'),ink,s*1.3)
    line(px,rise,px+side,rise-v,white,3*s)
    line(f+3*s,e,w+3*s,e-v,ink,3*s)
    poly([0,e,px,rise,f,e],paint)
    if(peak>12*s){
     if(seed%4===1)dot(px,e-peak*.36,min(f*.079,peak*.19),ink,rim,2*s)
     else pane(px,e-peak*.34,min(peak*.39,f*.16),peak*.356,r()<.63,0)
    }
    lines([-3*s,e+1,px,rise,f+3*s,e],ink,a*2.18)
    lines([-3*s,e-s,px,rise-1,f+3*s,e-s],white,a*1.22)
    line(px,rise-1,f+3*s,e-s,blue,a)
   }else if(kind==='f'){
    poly([-a,e,f,e,w,e-v,side,e-v],white,blue,1.33*s)
    rect(-a,e-s,f+a*1.71,s*3.77,ink)
    line(-a,e-s,f+a*.62,e-s,white,a)
    let u=seed%2?f*.175:f*.58
    rect(u,e-v-5*s,f*.26,6*s,wall)
    line(u-s,e-v-5*s,u+.26*f+s,e-v-5*s,white,s*2.21)
   }else{
    poly([f+2*s,e,f+side+2*s,e-v,f+side*.64-hip,rise-v],mix(paint,blue,.33))
    poly([-a,e,side*.64+hip,rise-v,f+side*.64-hip,rise-v,f+a,e],vgrad(rise-v,e,white,blue),ink,s*1.33)
    line(side*.64+hip,rise-v,f+side*.64-hip,rise-v,white,2.49*s)
    rect(-a,e-s,f+a*2,s*4,ink)
    rect(-a,e-2*s,f+a*2,s*2.71,white)
    if(detail&&peak>12*s&&kind!=='h'){
     let n=kind==='d'?1:2
     let ww=kind==='d'?.31*f:.166*f
     for(let j=0;j<n;j++){
       let u=f*((j+.51)/n)+(seed%2?+.096:-.067)*f
       let v=e-.077*peak,k=peak*1.16
       poly([u-ww*.5,v,u-ww*.5,v-k*.59,u,v-k,u+ww*.5,v-k*.59,u+ww*.5,v],paint,wall,s*2.1)
       lines([u-ww*.55,v-k*.54,u,v-k,u+ww*.55,v-k*.54],ink,s*4.51)
       lines([u-ww*.55,v-k*.55-s,u,v-k-s,u+ww*.55,v-k*.55-s],white,s*2.81)
       pane(u,v-k*.36,ww*.48,k*.394,r()<.62)
     }
    }
   }
   if(smoking||r()<.61){
    let u=kind==='g'?f*.85:f*.77+side*.19,b=kind==='g'?e-peak*.31:e-peak*.59-v*.68
    let top=b-r(9.7,21)*s
    rect(u-3.5*s,top,7*s,b-top,wall)
    rect(u-3.5*s,top,3.2*s,b-top,mix(blue,paint,.47))
    rect(u-4.62*s,top-.8*s,9.24*s,2.81*s,ink)
    rect(u-4.62*s,top-2.4*s,9.24*s,2.26*s,white)
    if(smoking)chimneys.push([direction===1?x+u:x+w-u,y+top-2*s,s,seed])
   }
   if(detail&&seed%5===0){
    let u=kind==='g'?f*.58:f*.47
    let top=rise-v-14*s
    line(u,top,u,rise-v*.68,ink,s*.84)
    line(u-7*s,top+4*s,u+8*s,top+2*s,ink,.86*s)
    for(let j=-1;j<=1;j++)line(u+j*s*5,top+s,u+j*s*5,top+6*s,ink,.61*s)
   }
   ell(f*.2,-1,f*.34,s*2.26,white)
   ell(f*.82,-1,f*.21,s*1.54,blue)
   restore()
 }
 function pine(x,y,s,seed){
   let r=rng(seed)
   move(x,y,s);rect(-1,-64,3,65,'#081733')
   for(let i=25;i>=0;i--){
    let w=19*(1-i/27),v=-i*2.84
    poly([0,v-17,-w*r(.8,1.34),v,0,v-r(0,6),w*r(.85,1.43),v],'#0a1e3c')
    if(i%3===0){
      poly([0,v-13,-w*.98,v,0,v-6,w*.86,v-2],choose(r,['#486e98','#6084af','#8eafd2']))
      for(let k=0;k<8;k++){
       let x=r(-w,w),yy=v-10+abs(x)*9/w
       ell(x,yy,r(.7,3.4),r(.26,1.4),choose(r,['#576f91','#3d638b','#95b4d4']))
      }
    }
   }
   restore()
 }
 function point(p){
   let q=p<0?[926,536,944,534.4,970,531,988,541]:p<.38?[926,536,780,549,913,586,854,653]:[854,653,792,724,534,746,696,956]
   let a=p<0?-p*8:p<.38?p/.38:(p-.38)/.62,b=1-a
   return [0,1].map(j=>q[j]*b*b*b+3*q[j+2]*b*b*a+3*q[j+4]*b*a*a+q[j+6]*a*a*a)
 }
 function hillside(){
   const r=rng(4796)
   const bell=(x,c,w)=>exp(-(((x-c)/w)**2))
   const district=[-42,114,218,335,497,566,949,1028,1221,1366,1480,1614]
   const terrain=(x,k)=>488+27*k-42*bell(x,158,189)-25*bell(x,479,89)
     -39*bell(x,1388,215)-11*bell(x,1042,91)+12*sin(.014*x+.372*k)+10*cos(.024*x-.56*k)
   const street=(k,offset)=>{
     let line=[]
     for(let x=-11;x<=1614;x+=5)line.push([x,terrain(x,k)+offset])
     return line
   }
   let ground=street(0,-14)
   poly([[-11,928],...ground,[1614,928]],'#3f557b')
   for(let k=0;k<5;k++){
    let top=street(k,-14)
    poly([[top[0][0],932],...top,[top.at(-1)[0],932]],vgrad(423+k*36,673+k*36,'#4c6491','#243b66','#5578a1'))
    let lane=street(k,.41)
    lines(lane,'#85a2c8',2.5+k*.8)
    for(let j=0;j<176;j++){
      let x=r(0,W),y=terrain(x,k)+r(-4,3)
      let range=choose(r,['#ffcb7d','#ffde98','#fef9d3','#8bbeda'])
      if(j%8===0)glow(x,y,11,range,.61,.61,'lighter')
      dot(x,y,r(.34,1.71),range)
    }
    // A winding road through the terraces is occluded by the buildings
    // nearer the camera. Its path changes grade as it crests each ridge.
    for(let j=0;j<28;j++){
      let u=(k+j/28)/5
      let x=132+243*u+43*sin(u*PI*2),y=terrain(x,k)+.33+j*.85
      let size=.74+.423*sin(j*52)+.095*k
      if(j%3===0)lamp(x,y,size,'#ffc57c',.91)
      else dot(x,y,size,'#ffebae')
    }
    let life=rng(667+k)
    for(let j=0;j<621;j++){
      let x=life(-10,1609),y=terrain(x,k)+life(-9,21)
      let warm=choose(life,['#f6a76b','#b3ebee','#fcca87','#98c6e9'])
      if(noise(x*.017,y*.042)>.31){
        rect(x,y,life(.61,2.1),life(.29,1.3),tint(warm,life(.26,.86)))
        if(j%11===0)glow(x,y,8.16,warm,.375,.689,'lighter')
      }
    }
    for(let x=-45;x<1622;){
      let z=.277+.096*k
      let near=min(...district.map(u=>abs(x-u)))
      let kind=choose(r,k<2?['f','f','f','h','g']:['f','g','s','h','h','d'])
      let width=z*r(48,123)
      let tiers=kind==='f'?floor(r(2.54,4.32)):floor(r(1.33,2.77))
      let h=(tiers*22+4)*z*r(.73,1.02)
      let jitter=r(-3.7,4.1)
      let u=k/5,track=132+243*u+43*sin(u*PI*2)
      if(x<track&&x+width>track) x=track+5
      let y=terrain(x+.49*width,k)-5+jitter
      if(x+width<604||x>868||k<2){
       if(r()>.14+(near>57?.2:0)){
        let c=choose(r,winter)
        cottage(x,y,width,h,kind,mix(c,'#243b65',r(.42,.72)),floor(r(10,4444)),x<731?1:-1,tiers,0)
       }else if(k>1&&r()<.74){
         let n=floor(r(2,5))
         for(let j=0;j<n;j++)pine(x+width*j/n,y,r(.27,.64)*z,floor(r(1,5729)))
       }
      }
      x+=width*r(.957,1.34)
    }
    if(k<4)rect(0,346,W,282,vgrad(346,626,'#4a6d9f00','#4d70a22b','#4d6d9b15'))
   }
 }
 function fence(x,y,w,h,n){
   let rail=(u,v)=>[x+u*w,y-u*h+v]
   for(let v of [6,14]){
    line(...rail(0,v),...rail(1,v),'#49658c',3.5)
    line(...rail(0,v-2.11),...rail(1,v-2.11),white,2)
   }
   for(let k=0;k<=n;k++){
     let [u,v]=rail(k/n,0)
     ell(u-6,v+19,13,2.61,'#41638e49')
     rect(u-1.76,v-1,3.52,20,'#243b59')
     rect(u-2.48,v-2.45,4.96,3,white)
   }
 }
 function festive(x,y,s,seed){
   let r=rng(seed)
   for(let j=0;j<4;j++){
     let radius=s*(3.41+3*j)
     let count=6+3*j
     for(let i=0;i<count;i++){
       let u=2*i/count-1
       let xx=x+u*radius
       let yy=y-s*(57-j*14)+(1-u*u)*s*4.2+s*u*3
       let light=choose(r,['#ff8551','#ffca65','#ffcf86','#e7fffa'])
       lamp(xx,yy,s*r(.47,.9),light,r(.46,.97))
     }
   }
 }
 function nearTown(){
   const r=rng(2194)
   // Offsets leave irregular courtyards, gardens and a climb towards the square.
   const terraces=[
    [[-32,610,97,43,'h',0],[84,597,58,51,'g',5],[141,602,71,34,'s',8],
     [234,605,68,37,'h',7],[309,594,83,52,'d',2],[402,586,51,33,'g',3],
     [468,585,73,41,'h',1],[551,579,77,48,'s',0],
     [966,579,61,46,'d',7],[1042,593,99,63,'f',2,3],[1164,601,52,41,'g',0],
     [1227,598,75,29,'s',1],[1306,614,84,52,'h',3],[1410,602,52,55,'g',4],
     [1497,593,106,56,'f',5,3]],
    [[-71,720,161,91,'f',7,3],[110,683,103,56,'h',1],[219,687,78,68,'g',8],
     [329,684,126,72,'s',4],[458,655,88,64,'g',0],[1391,683,105,81,'d',5],
     [964,675,112,75,'s',0],[1114,687,88,65,'g',1],[1202,705,145,86,'h',5],[1508,660,89,68,'g',8]],
    [[-47,799,166,116,'d',5],[146,796,112,81,'g',4],[286,805,147,105,'s',1],
     [434,779,121,82,'h',2],[1011,786,166,99,'h',6],[1191,811,116,114,'g',4],
     [1362,803,176,115,'s',0],[1512,801,154,87,'d',6]],
    [[-84,906,202,118,'h',4],[91,921,192,139,'s',0],[309,916,194,155,'g',1],[1069,896,184,128,'s',4],
     [1294,951,167,184,'g',0],[1491,934,171,189,'f',1,3]]
   ]
   for(let k=0;k<terraces.length;k++){
     for(let [x,y,w,h,kind,paint,tiers] of terraces[k]){
       let seed=floor(r(130,4734))
       let dir=x<798?1:-1
       let smoke=x===551||x===219||x===1202||x===1410
       cottage(x,y,w,h,kind,winter[paint],seed,dir,tiers||2,1,smoke)
       for(let i=0;i<5;i++)ell(x+r(0,w),y+r(1,5),w*r(.035,.196),w*.012,choose(r,['#79a1ca','#accbea','#c8e0e9']))
     }
     for(let [x,y,z] of [
       [[87,603,.72],[211,609,.43],[268,619,.51],[398,591,.44],[551,591,.31],[624,588,.27],[1034,594,.49],[1233,605,.71],[1506,606,.71]],
       [[97,697,.76],[318,688,.69],[544,677,1.06],[1081,694,.71],[1099,693,.63],[1334,722,1.27],[1513,697,1.34]],
       [[146,825,1.48],[285,802,2.12],[541,766,1.31],[1006,812,1.51],[1193,819,1.72],[1327,802,1.88],[1521,816,1.39]],
       [[-3,931,3.52],[79,914,2.16],[186,922,2.54],[259,951,1.93],[484,940,1.95],[1038,915,2.17],[1284,939,3.39],[1419,962,2.63],[1531,922,2.16],[1587,941,3.07]]
     ][k])pine(x,y,z,floor(r(9,6677)))
     if(k===1)fence(957,698,119,6,9)
     if(k===2)fence(952,836,142,12,11)
     if(k===3){
      festive(484,940,1.95,17621)
      festive(1284,939,3.39,872)
     }
   }
 }
 // A thin plume above the kitchen stacks drifts with the snow.
 function chimneySteam(t){
   for(let [x,y,s,seed] of chimneys){
    for(let i=0;i<29;i++){
      let p=mod(i/29+t*.858,1),q=p*PI
      let u=x+s*(60*p*p+sin(3*PI*p-t*5+seed)*9*p)
      let v=y-s*p*93
      let rr=(2.8+p*9)*s
      ell(u,v,rr*1.3,rr,tint('#c8e8fa',.079*(1-p)*sin(q)**.56),null,0,-.41)
    }
   }
 }
 const town=paint(()=>{
   let r=rng(218660005)
   ridge(716,476,61,318,'#314773')
   ridge(722,491,32,220,'#182748')
   hillside()
   church(741,534,.942)
   // A line of snow-covered lamps along a hillside road.
   poly([0,722,734,529,785,529,1600,771,1600,900,0,900],vgrad(532,900,'#acceea','#b0d7ef','#628fc0'))
   // Beyond the cars' first sample, the bend carries on into a side street.
   // Snow banks separate the crest of the road from the next terraces down.
   poly([[775,536],[901,521,931,531,1007,519],[1058,613],[788,556]],
         vgrad(524,591,'#7f9dc1','#b5d9ef','#a1c6e3'))
   for(let [x,y,z] of [[884,533,.21],[898,529,.28],[903,528,.204],[941,526,.32],[950,529,.232]]){
     ell(x,y,11*z,2*z,'#627ca6')
     pine(x,y,z,x*159)
   }
   function lane(k){
     let points=[]
     for(let i=-20;i<=160;i++){
       let p=i/160,[x,y]=point(p),[a,b]=point(p+.002),d=hypot(x-a,y-b)||1,v=k*(.17+.86*p)
       points.push([x+v*(b-y)/d,y-v*(a-x)/d])
     }
     return points
   }
   let street=(w,c)=>poly(lane(-w).concat(lane(w).reverse()),c)
   street(52,'#89afcf');street(49,'#c6d8e3');street(42,'#304965');street(37,'#426385')
   for(let i=0;i<56;i++)lines(lane(r(-37,37)),tint('#a9d1e7',r(.03,.21)),1.25)
   for(let i=-1;i<12;i++){
     let p=i/12
     lines(lane(2).slice(20+13*i,26+13*i),'#b4b7ad',.5+2*p)
   }
   for(let i=0;i<121;i++){
     let x=r(492,1154),y=r(567,933)
     if(x<523||x>1006||x>790&&y>800||x<718&&y<637){
       ell(x,y,r(15,56),r(2,9),tint('#5377a3',r(.07,.31)))
       if(i%6===0)pine(x,y,r(.31,.63),i*89)
     }
   }
   for(let i=0;i<16;i++){
     let x=r(492,650),y=r(631,703);pine(x,y,r(.42,.79),i*79)
   }
   for(let i=0;i<9;i++){
     let x=648+i*17,y=550+sin(i*2)*2
     ell(x,y,10,2,'#6685af');pine(x,y,.22,i+91)
   }
   nearTown()
   for(let [x,y,s] of [[709,563,.54],[783,583,.6],[914,623,.76],[796,658,.89],[847,743,1.13],[552,829,1.53],[801,925,2.61]]){
     rect(x-1.63*s,y-83*s,3.26*s,83*s,'#111c37')
     ell(x,y-83*s,4*s,9*s,'#ffd986','#141e31',1.7*s)
     poly([x-7*s,y-91*s,x,y-98*s,x+7*s,y-91*s],'#0f223a')
     lamp(x,y-83*s,4*s,'#ff9d3a')
     glow(x,y,67*s,'#ffb352',.64,.44,'lighter')
   }
 })
 function draw(t){
   aurora(t)
   let r=rng(217)
   for(let i=0;i<111;i++){
     let x=r(0,1600),y=r(0,449)
     glint(x,y,r(4,12),'#c6f6ff',.36+.31*sin(i*10+t*20))
   }
   if(t>.25&&t<.52){
     let a=(t-.25)/.27,x=1451-a*689,y=56+250*a
     let k=sin(a*PI)
     glow(x,y,21,'#faebcc',k,1,'lighter')
     line(x,y,x+267,y-97,lin(x,y,x+267,y-97,tint('#fff9c9',k),'#e7eeff00'),1.37)
   }
   img(town)
   chimneySteam(t)
   // Trace the same pair of cubic curves in the road centre.
   for(let i=0;i<3;i++){
    let p=mod(t*.58+i*.33,1),[x,y]=point(p),[nx,ny]=point(p+.01),s=.26+p*1.02
    move(x,y,s,atan2(ny-y,nx-x)-PI*.5)
    rr(-8,-14,16,29,5,i%2?'#76283b':'#142b44')
    rect(-6,2,12,6,'#1d3343')
    rect(-6,-9,12,10,'#7691aa')
    glow(0,28,22,'#ffcc81',.7,1.89,'lighter')
    for(let u of [-5,5]){lamp(u,12,2.6);lamp(u,-11,1.8,'#ff381a')}
    restore()
   }
   for(let j=0;j<465;j++){
    let z=r(.29,1.56),x=mod(r()*1710+t*166*z+sin(t*9+j*2)*19,1710)-55,y=mod(r()*970+t*341*z,970)-35
    dot(x,y,z*.85,tint('#d5ecff',r(.14,.63)))
   }
 }
 return {draw,glow:.36,grain:2.58,core:153,vignette:.28}
}
