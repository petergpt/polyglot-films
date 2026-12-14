// Receding horseshoe arcades. The individual voussoirs, mouldings and shafts
// use the same pair of projected springing points for each opening.
import {type V,type Ctx,layer,linear,radial,rect,oval,glow,poly,path,line,spline,keys,seed,noise,hash,sat,fract,ease,mix,rgba,tau,sin,cos,sqrt,hypot,atan2,abs,max,min,exp,floor,ceil,PI} from "./draw.ts"
export function pavement(x:number){return 612+max(0,abs(x-960)-318)*.355}
function star(c:Ctx,x:number,y:number,r:number,ry:number,n:number,color:string){
  const p:V[]=[]
  for(let i=0;i<2*n;i++){
    const a=i*PI/n,k=i%2?.49:1
    p.push([x+cos(a)*r*k,y+sin(a)*ry*k])
  }
  poly(c,p,color)
}
function arch(c:Ctx,x0:number,x1:number,y0:number,y1:number,r0:number,r1:number,width:number,count:number,dark=false){
  const d=(x1-x0)*.5,m=(x0+x1)*.5
  const point=(t:number,q:number):V=>{
    const a=t*PI,u=.5-.5*cos(a),r=mix(r0,r1,u),s=r/((r0+r1)*.5)
    return [m-cos(a)*(d+width*q*s),mix(y0,y1,u)-sin(a)*(r+width*q*s)]
  }
  const curve=(q:number,lo=0,hi=1,n=64):V[]=>Array.from({length:n+1},(_,i)=>point(mix(lo,hi,i/n),q))
  const wall=linear(c,x0,y0-291,x1,y1-206,...(dark?["#c2845c","#bc916d","#cc9362"]:["#b57142","#f4c881","#fff0bd","#d29460"]))
  poly(c,[[x0-12,-88],[x1+12,-88],[x1+12,y1],...curve(0).reverse(),[x0-12,y0]],wall)
  const inset=curve(-.18)
  poly(c,[...curve(.05),...inset.reverse()],linear(c,x0,0,x1,0,"#774831","#553332","#b58054"))
  for(let k=0;k<count;k++){
    const lo=k/count,hi=(k+1)/count
    const shade=k%2?"#fff0c1":"#a3482c"
    poly(c,[...curve(.995,lo,hi,5),...curve(.071,lo,hi,5).reverse()],shade,"#9f6245",1.05)
    if(k%2===0){
      poly(c,[...curve(.88,lo+.004,hi-.004,4),...curve(.19,lo+.004,hi-.004,4).reverse()],"#b65c37")
    }
  }
  for(const [q,w,col] of [[1.09,.12,"#c6955c"],[1.03,.059,"#fff0c7"],[.005,.107,"#f8d79a"],[-.059,.045,"#915733"],[1.25,.055,"#875430"]] as [number,number,string][]){
    poly(c,curve(q),null,col,w*width,false)
  }
  for(let i=0;i<count*2;i++){
    const [x,y]=point((i+.5)/(count*2),1.17)
    oval(c,x,y,width*.045,width*.045,"#ffe6af")
  }
  for(let side=0;side<2;side++){
    const h=side?y1:y0,px=side?x1:x0,s=side?-1:1
    const r=(side?r1:r0)*.093,cy=h-(side?r1:r0)-width*.21,cx=px+s*(d*.171)
    if(cy+2*r<0||count!==29)continue
    oval(c,cx,cy,r,r,"#9d593b",0,"#ffd79a",4.6)
    oval(c,cx,cy,r*.84,r*.84,"#246461",0,"#ffc673",2.2)
    star(c,cx,cy,r*.79,r*.79,8,"#ffc672")
    star(c,cx,cy,r*.43,r*.43,8,"#8e402e")
  }
}
function pillar(c:Ctx,x:number,y:number,end:number,size:number){
  c.save();c.translate(x,y);c.scale(size,size)
  const length=(end-y)/size
  const stone=linear(c,-61,0,64,0,"#83513a","#cb9266","#edc288","#fff0bd","#d49d66","#88533e")
  rect(c,-46,0,92,length,stone)
  for(let k=0;k<8;k++){
    const u=-42+12*k
    rect(c,u,66,1.8,length-121,"#7e4f3124")
    rect(c,u+4,67,1,length-123,"#fffac75e")
  }
  rect(c,-69,-13,138,22,stone)
  rect(c,-71,-8,142,5,"#fff2b9")
  rect(c,-66,9,132,8,"#754231")
  poly(c,[[-65,17],[65,17],[47,54],[-47,54]],stone)
  for(let k=-3;k<=3;k++){
    const x=k*14.3
    path(c,`M${x} 48 q-14 -14 -11 -26 q10 2 11 13 q3 -12 11 -13 q4 13 -11 26 Z`,"#d6985b","#8b5c41",1.2)
  }
  for(const [y,w] of [[54,54],[65,50],[length-74,48],[length-65,52],[length-45,57],[length-19,65]]){
    rect(c,-w,y,w*2,10,stone)
    rect(c,-w,y,w*2,2.1,"#ffefbd")
    rect(c,-w,y+8.5,w*2,2.1,"#83553b")
  }
  rect(c,-59,length-35,118,14,stone)
  rect(c,-69,length-10,138,11,stone)
  rect(c,-69,length-2,138,4,"#70432a")
  c.restore()
}
function leaves(c:Ctx,x:number,y:number,rx:number,ry:number,n:number,rnd:()=>number,rose:boolean,scale=1){
  const foliage=["#123932","#1a4941","#2b614c","#577a46","#91a452","#c4be69"]
  for(let i=0;i<n;i++){
    const a=rnd()*tau,r=sqrt(rnd()),u=rx*r*cos(a),v=ry*r*sin(a)
    const px=x+u,py=y+v,light=sat(.64*rnd()-.25*u/rx-.27*v/ry+.1)
    const len=(3.2+10*rnd())*scale
    oval(c,px,py,len,len*.38,foliage[floor(light*5.99)],a+3*rnd())
    if(rose&&rnd()<.083){
      const R=(5+7*rnd())*scale
      oval(c,px,py,R,R*.81,"#7e1425",a)
      for(let k=0;k<6;k++){
        const p=k*tau/6
        oval(c,px+.53*R*cos(p),py+.53*R*sin(p),R*.57,R*.37,k%3?"#c93437":"#ec654a",p+1.56)
      }
      oval(c,px,py,R*.36,R*.33,"#f79b66")
    }
  }
}
function planter(c:Ctx,x:number,y:number,s:number,rnd:()=>number){
  c.save();c.translate(x,y);c.scale(s,s)
  oval(c,0,-2,108,21,"#3829248a")
  path(c,"M-49 0 Q-48 -19 -69 -58 Q-89 -97 -65 -128 L63 -128 Q87 -105 71 -63 Q45 -18 49 0 Z",
    linear(c,-82,-59,91,-82,"#162f37","#2f666a","#47958e","#1e4d54","#0f2931"))
  rect(c,-73,-130,146,14,"#ad733c")
  for(let k=0;k<2;k++){
    const y=-88+k*39,w=k===0?76:61
    line(c,-w,y,w,y,"#f6c564",4)
    line(c,-w+3,y+6,w-3,y+6,"#b2864c",2.2)
  }
  for(let k=-2;k<=2;k++)star(c,k*26,-67,10,11,8,"#ecb557")
  for(let i=0;i<6;i++){
    const x=rnd()*147-74,y=-139-rnd()*69
    line(c,(rnd()-.5)*75,-114,x,y,"#3b5133",5)
    leaves(c,x,y,69,47,132,rnd,true)
  }
  c.restore()
}
export function arcade(w:number,h:number){
  const c=layer(w,h),rnd=seed(3151)
  rect(c,0,0,1920,1080,linear(c,0,0,0,610,"#43989e","#91c9c2","#fae4b5"))
  glow(c,641,176,647,"#fff0b3",.74)
  for(let i=0;i<19;i++){
    const x=87+101*i+12*rnd(),y=308+106*rnd(),h=572-y
    oval(c,x,y+52,32,97,i%2?"#6e9d80":"#5b8f7b")
    leaves(c,x,y+80,38,h*.68,119,rnd,false,.69)
  }
  rect(c,0,417,1920,166,"#dfb574")
  for(let k=-6;k<=6;k++){
    const x=960+174*k
    rect(c,x-67,446,134,110,"#7fa592")
    oval(c,x,447,67,72,"#7fa592")
    for(let q=0;q<3;q++)leaves(c,x-36+45*q,491+22*rnd(),54,49,81,rnd,false,.5)
    rect(c,x+65,444,38,137,"#c2854e")
    rect(c,x+68,444,14,137,"#ffe3a1")
    for(let i=0;i<3;i++)rect(c,x-89,397+i*7,179,5,i%2?"#edc876":"#be8957")
  }
  for(let i=0;i<24;i++)leaves(c,86*i,538,79,34,127,rnd,i%7===0,.67)
  rect(c,0,550,1920,200,linear(c,0,545,0,716,"#a68b62","#d5b788","#f7d496"))
  for(let i=0;i<3;i++)rect(c,0,549+7*i,1920,3.6,i%2?"#92755e":"#eac795")
  // Distant corridors fall into turquoise shade.
  for(const side of [-1,1]){
    c.save();c.translate(960,0);c.scale(side,1);c.translate(-960,0)
    c.beginPath();c.rect(1286,-20,735,741);c.clip()
    rect(c,1220,173,731,483,"#285f58")
    rect(c,1220,145,731,89,linear(c,0,145,0,234,"#e7aa68","#c38445","#a4643c"))
    for(const y of [149,157,215,224])rect(c,1220,y,731,6,"#ffe2a5")
    for(let i=0;i<42;i++){
      const x=1230+18*i
      rect(c,x,173,15,36,"#683b2b")
      star(c,x+7,190,7,15,6,"#dda368")
      line(c,x+1,177,x+14,177,"#f6cd89",2)
    }
    for(let i=0;i<4;i++){
      const x=1240+i*195
      rect(c,x,342,170,218,"#29484a")
      oval(c,x+85,345,85,105,"#29484a")
      rect(c,x+11,345,92,194,"#64866c")
      leaves(c,x+34,424,62,113,269,rnd,false,1)
      rect(c,x+166,328,29,261,"#d7b679")
      rect(c,x+172,326,8,271,"#fae0ae")
      for(let j=0;j<12;j++){
        const px=x+j*15
        rect(c,px,542,9,74,"#39716c")
        for(let k=0;k<4;k++)star(c,px+4.4,551+k*16,6,6,4,"#d9b568")
      }
    }
    rect(c,1258,609,811,132,linear(c,0,608,0,713,"#9c784e","#704e38","#bc9866"))
    c.restore()
  }
  rect(c,0,0,1920,581,linear(c,0,156,0,578,"#ffffcf24","#fff5c165","#ffb86e2b"))
  arch(c,636,1284,356,356,312,312,54,29)
  arch(c,301,636,222,356,382,258,57,23)
  arch(c,1284,1619,356,222,258,382,57,23)
  arch(c,-219,301,45,222,517,391,87,25,true)
  arch(c,1619,2139,222,45,391,517,87,25,true)
  for(const x of [636,1284])pillar(c,x,356,619,.63)
  for(const x of [301,1619])pillar(c,x,222,735,1.06)
  rect(c,0,0,1920,782,linear(c,0,0,1920,0,"#632f2a38","#fff3a100","#fdd19500","#682d253c"))
  for(const side of [-1,1]){
    c.save();c.translate(960,0);c.scale(side,1);c.translate(-960,0)
    for(let k=0;k<6;k++){
      const x=1434+84*k,y=-67+71*rnd()+18*k
      const height=64+k*21,dx=18+13*k
      const arc:V[]=[[x,-7],[x-dx*.7,height*.45],[x-dx*.52,height*.71],[x-dx,height]]
      spline(c,arc,"#27452c",2.77)
      for(let j=0;j<=9;j++){
        const q=j/9,p=keys(q,arc.map(([x,y],i)=>[i/3,x,y]))
        oval(c,p[0]+7*(j%2?1:-1),p[1],10.2,5.1,j%2?"#185241":"#839b4c",j%2?.85:2.13)
      }
      leaves(c,x,y,95,69+13*k,298,rnd,true,1.3)
    }
    leaves(c,1770,554,175,119,1783,rnd,true,1.14)
    planter(c,1758,756,1.15,rnd)
    planter(c,1362,635,.48,rnd)
    c.restore()
  }
  // Filtered left sunlight, reflected by the wet pale stone.
  c.save();c.globalCompositeOperation="lighter"
  glow(c,431,51,549,"#ffdc8b",.28)
  poly(c,[[376,0],[481,0],[1114,691],[777,691]],linear(c,0,0,0,704,"#ffd76a2b","#ffe8a406"))
  c.restore()
  return c
}
export function tiles(w:number,h:number){
  const c=layer(w,h),rnd=seed(7312)
  rect(c,0,0,1920,1080,linear(c,260,579,1412,1005,"#b69475","#f9ddac","#dab685","#c79c69"))
  const project=(i:number,j:number):V=>{
    const y=357/(1+j*.235)
    return [960+(i-.5)*y*.567,484+y]
  }
  for(let j=18;j>=-2;j--)for(let i=-23;i<=23;i++){
    const a=project(i,j),b=project(i+1,j),e=project(i+1,j+1),f=project(i,j+1)
    if(b[0]<-30||a[0]>1950)continue
    const z=20*rnd()
    poly(c,[a,b,e,f],rgba(215+z,178+z,138+z),"#705945",2.34)
    poly(c,[a,b,e],null,"#ffe2ab",1.14,false)
    const r=(a[1]-484)*.087
    if((i+j)%2===0){
      poly(c,[[a[0]-r,a[1]],[a[0],a[1]-r*.36],[a[0]+r,a[1]],[a[0],a[1]+r*.36]],"#205359")
      star(c,...a,r*.67,r*.24,8,"#f0c773")
    }
  }
  for(const s of [-1,1]){
    poly(c,[[960+s*262,571],[960+s*1285,1080],[960+s*1920,1080],[960+s*588,571]],"#52352f49")
    for(let j=0;j<6;j++){
      const y=642+88*j
      poly(c,[[960+s*131,y-73],[960+s*1124,y+54],[960+s*1130,y+84],[960+s*408,y-4]],"#5f34271d")
    }
  }
  for(const [r,col,z] of [[547,"#24575f",13],[530,"#be884b",5],[490,"#2a595e",3.1],[232,"#2a5556",4.5],[217,"#b9833f",3]] as [number,string,number][]){
    oval(c,960,841,r,r*.251,null,0,col,z*.79)
  }
  for(let i=0;i<44;i++){
    const a=i*tau/44,x=960+512*cos(a),y=841+128*sin(a)
    star(c,x,y,18,5.3,8,"#24605f")
    star(c,x,y,7,2,8,"#f8ce81")
  }
  return c
}
