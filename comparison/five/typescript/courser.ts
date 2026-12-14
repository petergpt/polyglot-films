import {type V,type Ctx,layer,linear,radial,rect,oval,glow,poly,path,line,spline,keys,seed,noise,hash,sat,fract,ease,mix,rgba,tau,sin,cos,sqrt,hypot,atan2,abs,max,min,exp,floor} from "./draw.ts"

// Contact events, measured in cycles. The same world distance drives the
// scenery, the support phase of each foot and the spray it leaves behind.
const ground=829
const soft=(x:number,k:number)=>Math.log1p(exp(k*x))/k
const phase=(t:number)=>.292+t*1.596+.184*soft(t-3,5)
const distance=(p:number)=>1720*p+310*soft(p-5.08,3)
const lag=[0,.139,.354,.509]
const at=[828,962,1345,1493]
function hoofstart(n:number,p:number){return at[n]+[0,20,23,50][n]*ease((p-4.4)*.83)}
function horse(p:number){
  const h=p*tau
  return {hip:21*cos(h-1.03)-6*sin(2*h),breast:27*cos(h-3.39)+6*cos(h*2),
    neck:27*cos(h-3.9)+12*sin(h-1),nod:.103*sin(h-1.74)-.042*ease((p-4.4)*.8),
    reach:ease((p-4.4)*.83)}
}
type Leg={fore:boolean,near:boolean,hoof:V,ankle:V,knee:V,pivot:V,root:V,angle:number,q:number}
function leg(p:number,n:number):Leg{
  const {hip,breast,reach}=horse(p)
  const fore=n>=2,near=n%2===1,offset=near?1:0
  const q=fract(p-lag[n]),start=p-q
  const plant=hoofstart(n,start),end=hoofstart(n,start+1)
  const stance=fore?.213:.201
  const toe=plant-(distance(start+stance)-distance(start))
  const lead=offset*109
  const shape=fore?[
    [stance-.044,toe+77,ground,0],[stance,toe,ground,.36],
    [.315,858+lead-36*reach,732,.9],[.44,928+lead*.74,639,1.48],
    [.545,1030+lead*.5,601,1.76],[.68,1197+lead*.64,638,1.22],
    [.788,1393+lead+56*reach,647,.39],[.888,1473+lead+66*reach,710,-.35],
    [.945,end+69+11*reach,772,-.22],[1,end,ground,0],[1.04,end-75,ground,0]
  ]:[
    [stance-.04,toe+70,ground,0],[stance,toe,ground,.38],
    [.297,355+lead-42*reach,743,.74],[.393,302+lead-52*reach,668,1.05],
    [.51,370+lead-42*reach,656,1.36],[.635,533+lead-31*reach,703,1.32],
    [.765,744+lead,737,.54],[.88,898+lead+31*reach,754,-.25],
    [.94,end+74+19*reach,764,-.24],[1,end,ground,0],[1.044,end-79,ground,0]
  ]
  let [x,y,angle]=keys(q,shape)
  if(q<stance){
    x=plant+distance(start)-distance(p);y=ground
    angle=.36*ease((q-stance+.046)/.046)
  }
  let toeY=y-5*(near?0:1)
  const ax=x-28*cos(angle)+53*sin(angle),ay=toeY-28*sin(angle)-53*cos(angle)
  const root:V=fore?[1204+16*sin(p*tau-1.3),428+breast]:[676,388+hip]
  let bx:number,by:number
  if(fore){
    bx=1124+.275*(x-1110)+33*sin(q*tau+2.6)
    by=491+breast+16*cos(q*tau+.35)-max(0,665-y)*.51
  }else{
    bx=782+.25*(x-706)+20*sin(q*tau-.9)
    by=499+hip-max(0,735-y)*.15
  }
  // Inverse kinematics at the carpus or the hock. The sliding shoulder and
  // rotating thigh take up the last portion of the forward reach.
  const L=fore?157:163,M=fore?143:134
  const dist=hypot(ax-bx,ay-by),ux=(ax-bx)/dist,uy=(ay-by)/dist
  const d=min(L+M-2.2,dist)
  bx=ax-ux*d;by=ay-uy*d
  const span=(L*L-M*M+d*d)/(2*d),rise=sqrt(max(0,L*L-span*span))*(fore?1:-1)
  const knee:V=[bx+ux*span+uy*rise,by+uy*span-ux*rise]
  return {fore,near,root,pivot:[bx,by],knee,ankle:[ax,ay],hoof:[x,toeY],angle,q}
}
function hills(c:Ctx,t:number,z:number){
  rect(c,0,0,1920,1080,linear(c,0,0,0,802,"#020713","#07152a","#173654","#75647a","#101729"))
  glow(c,1280-z*.004,509,720,"#568bb6",.46,380)
  const rnd=seed(633)
  for(let i=0;i<375;i++){
    const x=fract(rnd()-z*.000001)*1920,y=rnd()**.9*520,a=rnd()**3
    oval(c,x,y,.75+a,.7+a,rgba(170,210,255,a*.57))
  }
  for(let j=0;j<4;j++){
    const speed=[.011,.026,.053,.102][j]
    const pts:V[]=[[-8,844]]
    for(let x=-8;x<=1930;x+=5){
      const d=4400+j*808+x+z*speed
      const y=506+72*j-135*noise(d/410)-59*noise(d/188)-15*noise(d/60)-7*noise(d/21)-3*noise(d/6)
      pts.push([x,y])
    }
    pts.push([1930,844])
    const col=["#263852","#192c47","#10233a","#091526"][j]
    poly(c,pts,linear(c,0,390+64*j,0,676+j*60,col,"#061019"))
    for(let i=0;i<7;i++){
      const x=fract(rnd()-(z*(speed+.002)/3300))*3300-740
      glow(c,x,531+60*j+37*rnd(),400+540*rnd(),j%2?"#839abc":"#7490ab",.2,43+65*rnd())
    }
  }
  for(let i=0;i<78;i++){
    const x=fract(rnd()-z*.000037)*1920,y=612+78*rnd()
    oval(c,x,y,.7+rnd()*1.5,1,rgba(236,158,108,rnd()*.49))
  }
  rect(c,0,706,1920,380,linear(c,0,706,0,1080,"#172636","#080f1c","#091324","#040913"))
  for(let i=0;i<1240;i++){
    const a=rnd(),y=705+375*a,v=1+(y-829)/180
    const x=fract(rnd()-z*v/2320)*2320-270
    const l=8+175*rnd()**3*(v+.4)
    rect(c,x,y,l,.3+1.95*rnd(),rgba(115,158,188,rnd()**2*.21))
  }
}
// The bundles follow two rails drawn by hand on each muscle. Individual
// filaments choose their own curvature, brightness, colour and phase.
function copper(c:Ctx,t:number,p:number){
  const {hip:H,breast:B,neck:N,nod,reach}=horse(p)
  const rnd=seed(8870)
  const roll=tau*p
  const flare=(where:number,w=.19)=>exp(-(((t-3.02-where)/w)**2))
  function strand(points:V[],power:number,width=1.1,hot=0){
    const a=rnd(),core=min(1,a*a+hot*.78)
    spline(c,points,rgba(255,69+core*119,14+core*93,power*(.4+.6*a)),width)
  }
  function silk(top:V[],bottom:V[],n:number,power:number,dark:string,twist=.04,hot=0){
    c.globalCompositeOperation="source-over"
    if(dark)spline(c,[...top,...[...bottom].reverse()],null,0,dark,true,.74)
    c.globalCompositeOperation="lighter"
    for(let i=0;i<n;i++){
      const f=.5-.5*cos(Math.PI*(i+rnd())/n)
      const spin=tau*rnd(),amp=twist*rnd()
      const pts:V[]=top.map(([x,y],j)=>{
        const b=bottom[j]
        const q=f+amp*sin(spin+j*1.44)*sin(Math.PI*f)
        return [mix(x,b[0],q)+3*rnd()-1.5,mix(y,b[1],q)+3*rnd()-1.5]
      })
      const w=.52+1.44*rnd()**2
      strand(pts,power*(.38+.8*rnd())*(1+hot),w,hot)
    }
    strand(top,power*1.29,2.15,hot+.39);strand(bottom,power,1.54,hot+.28)
  }
  function spindle(a:V,b:V,widths:number[],power:number,hot=0){
    const dx=b[0]-a[0],dy=b[1]-a[1],d=hypot(dx,dy)||1
    const rail=(sign:number):V[]=>widths.map((r,i)=>{
      const f=i/(widths.length-1)
      return [a[0]+dx*f+dy/d*r*sign,a[1]+dy*f-dx/d*r*sign]
    })
    silk(rail(1),rail(-1),13,power,"#210c0a",.1,hot)
  }
  function joint([x,y]:V,r:number,power:number,angle:number){
    c.globalCompositeOperation="lighter"
    for(let i=0;i<5;i++){
      oval(c,x,y,r*(.64+.12*i),r*(.4+.10*i),null,angle,rgba(255,127+28*rnd(),49,power*.56),1.18)
    }
  }
  function drawLeg(L:Leg){
    const {root,pivot,knee,ankle,hoof,fore,near,angle}=L
    const bright=near?.63:.365
    const hot=flare(.13)*.52
    spindle(ankle,hoof,[13,10,15,16],bright*.85,hot)
    c.save();c.translate(...hoof);c.rotate(angle)
    c.globalCompositeOperation="source-over"
    path(c,"M-36 -35 Q-18 -36 -6 -26 L25 -3 Q12 3 -21 -1 L-39 -9 Z",linear(c,-20,-16,21,-20,"#27100a","#582010","#2a0b08"),rgba(255,150,67,bright*1.67),2.5)
    c.globalCompositeOperation="lighter"
    for(let i=-3;i<5;i++){
      const x=i*4-22
      line(c,x,-29,x+14+1.86*i,-5,rgba(255,112,33,bright*.55),1.12)
    }
    line(c,-20,-3,23,-3,rgba(255,202,130,bright*1.8),3)
    c.restore()
    spindle(knee,ankle,[14,10,8.3,9,13],bright,hot)
    spindle(pivot,knee,[fore?31:38,fore?28:34,20,12,15],bright,hot)
    joint(knee,16,bright,angle);joint(ankle,13,bright,.7)
    const [X,Y]=root,[U,V]=pivot
    const top:V[]=fore?[[X-14,Y-104],[X+44,Y-17],[mix(X,U,.55)+50,mix(Y,V,.6)],[U+26,V+13]]:[[X+146,Y-42],[X+116,Y+4],[U+46,V-49],[U+33,V+7]]
    const low:V[]=fore?[[X-139,Y-97],[X-133,Y-22],[mix(U,X,.33)-60,mix(Y,V,.84)+10],[U-27,V+24]]:[[X-42,Y-75],[X-69,Y+16],[mix(U,X,.56)-51,V-33],[U-34,V+18]]
    silk(top,low,47,bright*.57,near?"#1d0908":"#0f0709",.16,hot)
    // Carry the contour and bundled tendons beyond the joint so the strands
    // meet across the flexion, including the hind leg's most extreme reach.
    const ux=knee[0]-U,uy=knee[1]-V,dist=hypot(ux,uy)
    for(let i=0;i<32;i++){
      const f=rnd(),a=f*2-1,nx=a*uy/dist,ny=-a*ux/dist
      const shoulder:V=fore?[X+43-170*f,Y-38-66*f]:[X+121-186*f,Y-37]
      strand([shoulder,[mix(U,X,.62)+50*a,mix(V,Y,.62)],[U+27*nx,V+26*ny],
        [U+.34*ux+24*nx,V+.34*uy+24*ny],[U+.82*ux+14*nx,V+.82*uy+14*ny]],bright*.46,1.32,hot)
    }
    for(let i=0;i<12;i++){
      const z=rnd()
      strand([[X-51+72*z,Y-20],[U-33+46*z,V],[mix(U,knee[0],.56)-26+44*z,mix(V,knee[1],.57)],[knee[0]+3*z,knee[1]]],bright*.66,.85+rnd(),hot)
    }
  }
  // Free hair keeps the motion of the attachment with a travelling delay.
  function hair(tail:boolean){
    const count=tail?346:272
    c.globalCompositeOperation="lighter"
    for(let i=0;i<count;i++){
      const m=rnd(),a=rnd()-.5,loose=rnd()**3
      const l=tail?268+205*m+75*loose:136+160*m+97*loose
      const head=tail?0:rnd()
      const z=tail?.21+.41*m:.08+.22*m
      const pulse=flare(z,.165)
      const startX=tail?657+a*54:1362-227*head
      const startY=tail?323+H+30*a:173+97*head-18*sin(Math.PI*head)+mix(N,B,head)
      const points:V[]=[]
      for(let j=0;j<=10;j++){
        const v=j/10,stretch=sin(v*1.576),q=roll-5.34*v-2.25*m-2*a
        const bend=(tail?57:27)*sin(q)*stretch+(tail?26:14)*sin(1.55*q+2*head)*stretch
        const unruly=loose*(tail?63:55)*sin(v*7+5*a)*stretch
        const x=startX-v*l+(tail?12:5)*sin(q)*stretch
        const y=startY+(tail?139+88*a-59*reach:38+44*a)*v-(tail?40:34)*sin(v*Math.PI)+bend+unruly
        points.push([x,y])
      }
      strand(points,(tail?.11:.15)+(tail?.32:.47)*rnd()**3+(tail?.3:.43)*pulse,.49+1.22*rnd()**3,pulse)
    }
  }
  hair(true)
  drawLeg(leg(p,0));drawLeg(leg(p,2))
  const torsoHot=flare(0)*.75
  silk([[608,354+H],[660,302+H],[745,282+H],[865,309+H*.57],[971,312+B*.3],[1108,274+B],[1205,313+B],[1240,406+B]],
       [[624,454+H],[730,468+H],[815,472+H],[893,509+B*.26],[997,529+B*.72],[1111,516+B],[1214,491+B],[1252,440+B]],135,.267,"#210806",.13,torsoHot)
  // The long ribs and secondary lines sweep under the moving shoulder.
  for(let i=0;i<66;i++){
    const z=rnd()
    strand([[703+136*z,293+H+28*z],[761+182*z,339+H*.84],[807+200*z,401+H*.54],[863+190*z,457+B*.26],[953+158*z,512+B*.72]],.182,.8+.7*rnd(),torsoHot)
  }
  hair(false)
  function headPoint(x:number,y:number):V{
    const X=x-1338,Y=y-193
    return [1338+reach*22+16*cos(roll-2.34)+X*cos(nod)-Y*sin(nod),193+N+X*sin(nod)+Y*cos(nod)]
  }
  const neckHot=flare(.088)
  silk([[1050,293+B],[1117,267+B],[1188,212+mix(B,N,.39)],[1269,167+N],headPoint(1332,156),headPoint(1381,183)],
       [[1145,477+B],[1237,465+B],[1269,392+B*.8],[1285,327+N],headPoint(1308,275),headPoint(1380,248)],82,.298,"#240c0a",.10,neckHot)
  drawLeg(leg(p,1));drawLeg(leg(p,3))
  for(let i=0;i<53;i++){
    const f=rnd(),{pivot:[x,y]}=leg(p,3)
    strand([[935+132*f,318+B-24*f],[1085+68*f,284+B+45*f],[1168+75*f,328+B+94*f],
       [mix(1189,x,.47)-58+104*f,mix(406+B,y,.47)],[x-24+44*f,y]],.21,1.07+rnd()*.48,neckHot)
  }
  for(let i=0;i<29;i++){
    const z=rnd()
    strand([[1063+105*z,285+B-43*z],[1143+80*z,345+B-58*z],[1197+60*z,375+B-61*z],headPoint(1315+15*z,256-60*z)],.32,1.24,neckHot)
  }
  for(let i=0;i<52;i++){
    const f=rnd(),{pivot:[x,y]}=leg(p,1)
    strand([[889-f*83,317+H*.63],[743+62*f,286+H+23*f],[647+36*f,325+H+7*f],[607+121*f,404+H],[x-42+f*64,y+7]],.27,1.25,torsoHot)
  }
  // Skull, cheek, poll, the concavity of the face and a soft lower lip.
  c.save();c.translate(...headPoint(1338,193));c.rotate(nod);c.translate(-1338,-193)
  const ears=6*sin(roll)+9*reach
  silk([[1379,176],[1379,119],[1381-ears*.3,91]],[[1410,183],[1404,124],[1385-ears*.3,91]],10,.39,"#2d1009")
  silk([[1305,164],[1376,139],[1413,162],[1452,213],[1501,250],[1559,290],[1565,323]],
       [[1308,230],[1326,274],[1371,293],[1421,299],[1473,335],[1531,355],[1564,336]],48,.256,"#29100d",.045,neckHot*.38)
  silk([[1321,170],[1298-ears,118],[1290-ears,84]],[[1354,161],[1347-ears,123],[1294-ears,84]],13,.48,"#320e08")
  for(let i=0;i<18;i++){
    const f=rnd()
    strand([[1418,192+21*f],[1364+28*f,176+24*f],[1321+22*f,222],[1347+13*f,275],[1397,282-23*f],[1416+24*f,244+23*f]],.21,1.04)
  }
  c.globalCompositeOperation="source-over"
  path(c,"M1435 209 Q1425 190 1398 202 Q1409 223 1434 214 Z","#090711","#ffac65",2.2)
  oval(c,1416,207,8,6,"#ff943f",.23)
  oval(c,1418,207,5,3,"#2d0d04")
  oval(c,1414,203,2.8,2.4,"#fff8d9")
  path(c,"M1515 293 C1520 276 1551 285 1545 307 Q1539 315 1522 304 Z","#10080b","#e37134",2.4)
  path(c,"M1510 316 Q1542 328 1566 325",null,"#10080a",7)
  path(c,"M1512 320 Q1541 332 1565 329",null,"#ff9852",2)
  c.globalCompositeOperation="lighter"
  for(let i=0;i<34;i++){
    let f=rnd()
    strand([[1341,160+13*f],[1387,135+23*f],[1437,156+18*f],[1441+43*f,191+15*sin(roll+f*5)]],.26,.72+f*.9,neckHot)
  }
  c.restore()
  for(const n of [0,1,2,3]){
    const q=fract(p-lag[n]),hit=p-q
    const d=distance(p)-distance(hit)
    const x0=hoofstart(n,hit)-d
    const y=ground-5*(n%2===0?1:0)
    const active=sat(1-q/.65)
    if(active>0)glow(c,x0+21,y-4,183,"#ff7427",.91*exp(-q*9),49)
    for(let i=0;i<185;i++){
      const up=149+1215*rnd()**2,dx=(rnd()-.16)*1280
      const age=q-.16*rnd()**3
      const size=.9+2.75*rnd()**3
      if(age<0||active<=0)continue
      const x=x0+dx*age,y0=y-up*age+1890*age*age
      if(y0>y+5)continue
      const col=rgba(255,142+106*hash(n*132+i),31+133*hash(i),.85*active)
      line(c,x,y0,x-(dx-1670)*.009*size*.47,y0+(up-3880*age)*.011*size*.6,col,size)
    }
  }
}
export default function courser(w:number,h:number){
  const world=layer(w,h),horseInk=layer(w,h)
  const blur=layer(max(1,floor(w/4)),max(1,floor(h/4)))
  const hazy=layer(blur.canvas.width,blur.canvas.height)
  const row=new Float32Array(w)
  return function paint(t:number,rgb:Uint8Array){
    const p=phase(t),z=distance(p)
    hills(world,t,z)
    horseInk.globalCompositeOperation="source-over"
    rect(horseInk,0,0,1920,1080,"#000000")
    copper(horseInk,t,p)
    blur.drawImage(horseInk.canvas,0,0,1920,1080)
    world.globalCompositeOperation="lighter"
    for(let i=0;i<2;i++){
      hazy.clearRect(0,0,1920,1080)
      hazy.filter="blur("+max(.65,(i===0?5:25)*w/7680)+"px)"
      hazy.drawImage(blur.canvas,0,0,1920,1080)
      world.globalAlpha=i===0?.88:.63
      world.drawImage(hazy.canvas,0,0,1920,1080)
    }
    world.globalAlpha=1;world.drawImage(horseInk.canvas,0,0,1920,1080)
    world.globalCompositeOperation="source-over"
    const a=world.getImageData(0,0,w,h).data
    const sx=w/1920,sy=h/1080
    for(let i=0;i<w;i++)row[i]=sin((i/sx+z*.53)*.042+.2*cos(i/sx*.02))
    let k=0
    for(let j=0;j<h;j++){
      const dy=j/sy-ground,ripple=noise((j/sy+t*3)*.28),grain=hash(floor(j/sy))
      const g=sat(dy/237)
      const mult=(.22+.86*ripple*ripple)*(.74+.5*grain)*(1-.47*g)
      for(let i=0;i<w;i++){
        let idx=(j*w+i)*4
        let rr=a[idx],gg=a[idx+1],bb=a[idx+2]
        const heat=sat((rr-gg)*.018)*(1-.58*ease((gg-156)*.011))
        bb*=1-.66*heat;gg*=1-.17*heat
        if(dy>=0){
          const x=i/sx
          const wave=sin(x*.023-j*.3+t*4)+.7*row[i]+.73*sin(x*.082+j*.19+t)
          const yy=floor(sy*(ground-dy*(1.82+.34*ripple)+min(1,dy*.17)*(6+22*g)*(wave+grain*2-1)))
          const xx=floor(i+(ripple-.5+wave*.46)*(5+85*g)*sx)
          if(yy>=0&&xx>=0&&xx<w){
            const q=4*(yy*w+xx),m=mult*(.81+.24*wave)
            rr+=a[q]*m;gg+=a[q+1]*m*.83;bb+=a[q+2]*m*.69
          }
        }
        rgb[k++]=min(255,rr);rgb[k++]=min(255,gg);rgb[k++]=min(255,bb)
      }
    }
  }
}
