import {type V,type Ctx,layer,linear,radial,rect,oval,glow,poly,path,line,spline,keys,seed,noise,hash,sat,fract,ease,mix,rgba,tau,sin,cos,sqrt,hypot,atan2,abs,max,min,exp,floor,ceil} from "./draw.ts"

const horizon=549
const amber="#ffae53",milk="#ffe3a2"
function ground(x:number){return 574+max(0,753-x)*.185+max(0,x-984)*.14}
function night(c:Ctx){
  const rnd=seed(5134)
  rect(c,0,0,1920,1080,linear(c,0,0,0,640,"#122f5e","#275585","#619aba","#b4c4c6"))
  for(let i=0;i<35;i++){
    const x=650+510*rnd(),w=(31+86*rnd()),y=155+340*rnd()
    rect(c,x,y,w,600-y,rgba(60,96,131,.56))
    for(let j=0;j<9;j++)for(let k=0;k<w/15-1;k++){
      rect(c,x+k*15+8,y+10+24*j,6,11,rnd()>.91?"#fff5c062":"#2446663f")
    }
    rect(c,x+8,y-14,17+rnd()*28,24,"#3d6182")
    line(c,x+18,y-49,x+18,y,"#406581",1)
  }
  for(let i=0;i<9;i++){
    const x=568+i*61,h=149+220*rnd()
    path(c,`M ${x} 593 Q ${x-12} ${603-h*.52} ${x+47} ${600-h}`,null,"#214364",5.5)
    c.save();c.translate(x+47,600-h)
    for(let k=0;k<24;k++){
      const side=k%2?1:-1,f=rnd()
      const end=side*(40+102*f)
      const y=-47+143*rnd()
      spline(c,[[0,0],[end*.36,-34-14*f],[end*.76,y*.45-31],[end,y]],"#244c69",3.5+rnd()*5)
      for(let z=1;z<12;z++){
        const h=z/12,bx=end*h,by=y*h*h-42*sin(h*Math.PI)
        line(c,bx,by,bx+side*4,by+9+rnd()*15,"#244b6e",1.5)
      }
    }
    c.restore()
  }
  rect(c,500,0,780,600,linear(c,0,0,0,554,"#83b7d000","#8cb9d9bd"))
  glow(c,860,457,417,"#95d0ec",.71)
  // A pale domed silhouette seen across the rain-filled avenue.
  c.save();c.translate(883,519)
  rect(c,-34,-114,68,140,"#6491ae8a")
  path(c,"M-36 -114 Q-42 -148 0 -173 Q42 -148 36 -114 Z","#628eac8a")
  for(let k=-1;k<=1;k++){
    path(c,`M ${19*k-6} -56 l0 -36 q6 -19 12 0 l0 36Z`,"#49789955")
  }
  rect(c,-40,-119,80,6,"#93b9c9cd")
  line(c,0,-178,0,-197,"#517da0a8",2)
  oval(c,0,-175,4.3,5.6,"#819dab")
  c.restore()
  for(let i=0;i<14;i++){
    const x=668+rnd()*430,y=533+58*rnd()
    oval(c,x,y,3.4,4,rnd()>.4?"#ffe8b6":"#c63d28")
    glow(c,x,y,22,"#ffb05e",.7)
  }
  for(let i=0;i<17;i++){
    const y=-70+rnd()*361,x0=187+rnd()*500,x1=1093+rnd()*653
    path(c,`M ${x0} ${y-80} Q ${(x0+x1)/2} ${y+184+rnd()*240} ${x1} ${y-81}`,null,"#122a46a3",1.3+rnd()*2)
  }
  // Old stucco market, projected balconies and cast-iron balustrades.
  for(let district=3;district>=0;district--){
    const x0=[-17,308,546,697][district],w=[350,268,182,95][district]
    const far=[.76,.67,.65,.56][district],f=[1,.76,.54,.36][district]
    const y=506+district*8
    const wall=["#142840","#203b57","#2e5872","#467893"][district]
    const X=(q:number)=>x0+w*q
    const Y=(q:number,v:number)=>y+v*f*mix(1,far,q)
    const tile=(q:number,b:number,u:number,v:number,col:any)=>poly(c,[[X(q),Y(q,u)],[X(b),Y(b,u)],[X(b),Y(b,v)],[X(q),Y(q,v)]],col)
    tile(0,1,-702,183,wall)
    for(let i=0;i<4;i++){
      const h=-620+161*i
      tile(0,1,h-14,h-5,"#112535")
      tile(0,1,h-5,h+3,"#5e6b78")
      for(let k=0;k<4;k++){
        const a=.04+k*.25,b=.215+k*.25
        tile(a,b,h+19,h+128,"#0e1930")
        for(let g=0;g<2;g++){
          const q=a+.017+g*.079
          tile(q,q+.059,h+24,h+95,rnd()>.78?"#f2a35a":"#19415b")
          tile(q,q+.068,h+62,h+67,"#122134")
        }
      }
      tile(-.05,1,h+120,h+148,"#081b33")
      tile(-.05,1,h+116,h+121,"#77828c")
      for(let j=0;j<=27;j++){
        const q=j/27
        line(c,X(q),Y(q,h+64),X(q),Y(q,h+116),"#0b2037",2*f)
      }
      for(let j=0;j<3;j++){
        const u=h+64+18*j
        line(c,X(0),Y(0,u),X(1),Y(1,u),"#0b2037",2*f)
      }
    }
  }
  for(let j=0;j<8;j++){
    const f=1-j*.113,x=780-866*f
    rect(c,x,258+218*j/8,5+5*f,380,"#0a2035")
    rect(c,x-26*f,262+218*j/8,70*f,6*f,"#0b243b")
  }
  // Successively closer market canopies, scalloped wet valances, rope and fruit.
  for(let j=5;j>=0;j--){
    const x=[-83,236,422,562,671,739][j]
    const width=[361,230,178,125,83,61][j],a=width/320
    const y=ground(x),h=309*a+48
    const col=["#b23921","#0d7c85","#c85e2f","#31438f","#b45333","#1f5960"][j]
    rect(c,x,y-h,width,h,linear(c,x,y-h,x,y,"#102139","#49302d","#0a1320"))
    c.save();c.translate(x,y);c.scale(a,a)
    rect(c,0,-256,326,121,linear(c,0,-256,0,-140,"#24141c","#3a231a","#1c1e28"))
    for(let q=0;q<16;q++){
      rect(c,14+18*q,-232+31*rnd(),8+rnd()*8,94+rnd()*33,rnd()>.5?"#664029":"#956047")
    }
    for(let k=0;k<3;k++){
      const u=40+112*k
      line(c,u,-354,u,-235,"#26191a",4)
      oval(c,u,-231,18,8,"#743e1d");oval(c,u,-226,9,9,"#ffefbf")
      glow(c,u,-226,89,"#ff9639",.85)
    }
    rect(c,7,-104,304,83,"#101725")
    for(let i=0;i<4;i++){
      rect(c,10+i*76,-103,69,67,"#332127")
      for(const j of [0,1,2])rect(c,11+i*76,-97+j*18,66,6,"#7b452b")
    }
    for(let i=0;i<188;i++){
      const u=10+rnd()*315
      oval(c,u,-96-rnd()*31-13*sin(u*.064),4+rnd()*4,5+rnd()*3,["#bd6b14","#c64e10","#ddae36","#769047","#2a6443","#993133"][floor(u/55)%6])
    }
    for(let i=0;i<100;i++){
      const u=10+rnd()*293
      oval(c,u,-104-rnd()*23-15*sin(u*.064),2.23,1.5,"#ffd88b88")
    }
    for(const v of [7,156,303])rect(c,v,-326,7,326,"#122031")
    for(let k=0;k<11;k++){
      const x=-11+k*32,q=55*k/11
      poly(c,[[x,-296+q],[x+32,-291+q],[x+5,-383+q],[x-27,-388+q]],
        linear(c,x,-380+q,x,-295+q,"#132c3c",k%2?col:"#66434b","#a8b3be"))
      path(c,`M ${x} ${-296+q} l32 5 l0 24 q-11 18 -32 -4Z`,k%2?col:"#a27160","#1b1f2a",1)
      line(c,x,-296+q,x+27,-292+q,"#bee4f298",2)
    }
    c.restore()
  }
  for(const [x,y,f,col] of [[575,612,.62,"#24192e"],[431,640,.78,"#d25339"],[157,684,1.16,"#0c2036"],[733,587,.45,"#235678"]] as [number,number,number,string][]){
    c.save();c.translate(x,y);c.scale(f,f)
    oval(c,0,-154,15,20,"#1a1823")
    path(c,"M-12 -137 Q-29 -136 -33 -104 L-22 -58 L-16 1 L-3 1 L0 -58 L10 -5 L24 0 L24 -54 L31 -105 Q25 -139 12 -138 Z","#0b1829")
    line(c,10,-167,14,-82,"#32202a",4)
    path(c,"M-86 -151 Q-70 -201 1 -210 Q76 -202 94 -154 Q54 -165 31 -149 Q7 -163 -24 -150 Q-49 -164 -86 -151 Z",col,"#b3c6d08a",1.8)
    path(c,"M-23 -154 Q-23 -185 2 -210 M31 -154 Q32 -187 3 -210",null,"#88aac37a",1.3)
    c.restore()
  }
}
function cinema(c:Ctx){
  const rnd=seed(90403)
  // A rounded corner, tall chevron tower and brass-framed street-level foyer.
  poly(c,[[956,573],[990,291],[1218,90],[1520,-55],[1921,-30],[1921,723]],linear(c,1047,155,1893,440,"#385678","#394d67","#ad7861","#172534"))
  for(let i=0;i<7;i++){
    const x=985+97*i,y=285-67*i
    poly(c,[[x,y],[x+93,y-64],[x+93,501],[x,521]],i%2?"#26354c":"#4e5460")
    poly(c,[[x+10,y+21],[x+80,y-28],[x+80,y+94],[x+10,y+137]],"#13283d")
    for(let g=0;g<5;g++)line(c,x+16+14*g,y+20-9*g,x+16+14*g,y+132-9*g,"#8e7770",3)
    line(c,x,y,x+92,y-65,"#adc1bd",3)
    line(c,x+1,y+9,x+96,y-57,"#ffb06c",2.4)
  }
  rect(c,1441,-10,490,400,linear(c,1430,0,1899,0,"#46536a","#8b6e60","#2f4356","#11263a"))
  for(let k=0;k<16;k++){
    const x=1440+34*k
    rect(c,x,-4,24,248,linear(c,x,0,x+24,0,"#1f364e","#132439","#182536"))
    rect(c,x+24,-8,5,267,"#a47b69")
  }
  for(let k=0;k<7;k++){
    const x=1490+40*k,y=153-20*abs(k-3)
    rect(c,x,-4,40,y+51,linear(c,x,1,x+40,1,"#75564f","#fbb375","#8b614c"))
    rect(c,x+10,-4,18,y+55,"#3c2c30")
    rect(c,x+17,-4,5,y+61,"#ffda8e")
  }
  poly(c,[[977,435],[1920,269],[1920,704],[972,574]],linear(c,0,364,0,680,"#69341b","#ae5f2f","#311e23"))
  for(let i=0;i<7;i++){
    const x=995+70*i+11.55*i*i,w=70+11.55*(2*i+1),y=ground(x),h=(y-534)*2.14+76
    c.save();c.translate(x,y)
    c.transform(w/160,w*.14/160,0,h/358,0,0)
    rect(c,0,-358,161,358,linear(c,10,-305,10,-12,"#44231e","#b27640","#392427","#1e1d23"))
    rect(c,10,-277,129,262,"#122337")
    for(let k=0;k<2;k++){
      const x=15+k*61
      rect(c,x,-272,58,231,linear(c,0,-252,0,-33,"#ffda82","#b75b27","#572d27","#242029"))
      poly(c,[[x,-204],[x+48,-272],[x+57,-272],[x+57,-212],[x,-116]],"#ffeeac24")
      rect(c,x+5,-270,4,242,"#3f271e")
      rect(c,x+10,-146,46,7,"#cc9952")
      rect(c,x+9,-149,44,3,"#ffe6a2")
      rect(c,x+48,-163,5,46,"#e5b36f")
    }
    for(let k=0;k<4;k++){
      const q=9+35*k
      rect(c,q,-316,26,26,"#e69b57")
      poly(c,[[q+2,-302],[q+13,-315],[q+24,-302],[q+13,-292]],"#542819")
    }
    rect(c,137,-374,28,380,linear(c,137,0,165,0,"#352329","#f5b463","#855037","#2f1e26"))
    rect(c,135,-55,34,55,"#432c2c")
    rect(c,20,-36,119,34,"#211b22")
    rect(c,21,-34,119,4,"#ad6138")
    glow(c,68,-244,103,"#ffab49",.47)
    if(i%3===0){
      // Backlit illustrated posters without lettering.
      rect(c,16,-248,105,171,"#261d24")
      rect(c,20,-244,97,163,"#b88047")
      rect(c,25,-239,87,153,linear(c,30,-239,93,-96,"#0d4052","#90391b","#e6a335"))
      oval(c,69,-193,33,33,"#ebae62")
      path(c,"M34 -86 Q33 -143 60 -157 L57 -170 Q40 -174 49 -198 Q56 -223 79 -211 Q88 -207 87 -190 L94 -180 L86 -178 Q88 -165 75 -165 L76 -154 Q97 -142 111 -104 L111 -86 Z","#182537")
      path(c,"M25 -146 L112 -233 L112 -224 L25 -128 Z","#f4cf8a45")
    }
    c.restore()
  }
  for(let i=0;i<16;i++){
    const x=1002+rnd()*880,y=ground(x),f=(y-524)/148*(.8+.25*hash(i))
    c.save();c.translate(x,y);c.scale(f,f)
    const col=rnd()>.6?"#281e24":"#121c29"
    oval(c,0,-146,13,17,col)
    path(c,"M-11 -132 Q-32 -127 -28 -76 L-19 -37 L-16 0 L-3 0 L2 -54 L6 -8 L20 0 L19 -46 L25 -88 Q30 -130 10 -133 Z",col)
    if(i%3){
      path(c,"M-14 -126 Q-24 -103 -7 -92 Q17 -78 29 -104 L36 -79 L22 -61 L-19 -57 L-28 -112 Z",i%2?"#27303c":"#5a3730")
    }else{
      path(c,"M-15 -129 Q-32 -96 14 -83 L39 -6 L-30 -7 L-16 -89 Z",i%2?"#523035":"#74342e")
      path(c,"M-17 -123 Q-7 -103 21 -94 L30 -56",null,"#d87832",2.7)
      oval(c,-10,-156,10,8,col)
    }
    line(c,-13,-126,-23,-82,"#ffb2589f",2)
    c.restore()
  }
  poly(c,[[957,432],[1920,201],[1920,361],[1520,393],[952,463]],linear(c,968,460,1890,296,"#57321e","#f4933d","#aa5826","#422123"))
  for(let i=0;i<5;i++){
    for(let k=0;k<27;k++){
      const u=k/27,x=964+992*u,y=436-153*u+(.5+i)*(.4+u)*13
      oval(c,x,y,1.4+4.5*u,1.3+2.1*u,milk)
      glow(c,x,y,10+12*u,"#ffa737",.58)
    }
  }
  // Sloping marquee wraps around the rounded corner at screen right.
  path(c,"M930 376 L1488 112 Q1570 72 1719 105 L1934 157 L1934 353 L1702 327 Q1608 312 1471 337 L930 451 Z",
    linear(c,960,396,1840,199,"#172a34","#194553","#126367","#0a3847","#132837"),"#040f29",7)
  for(const q of [0,.056,.127,.235,.259,.741,.765,.873,.944,1]){
    const pts:V[]=[]
    for(let i=0;i<=70;i++)pts.push(marquee(i/70,q))
    spline(c,pts,q<.13||q>.87?"#e4934a":"#dea254",2.8+3*abs(q-.5))
    if(q===.056||q===.944)spline(c,pts,"#ffedb8",2.4)
  }
  for(let i=1;i<48;i++){
    const u=i/48
    const [x,a]=marquee(u,.295),[,b]=marquee(u,.705)
    if(abs(x-1598)<112)continue
    const g=(b-a)/2
    poly(c,[[x-8,a+g],[x,a],[x+8,b-g],[x,b]],i%2?"#6c6854":"#cc8c45")
    line(c,x-4,a+g,x,b,"#eed286",1.6)
  }
  c.save();c.translate(1595,215)
  for(let k=0;k<40;k++){
    const a=k*tau/40
    poly(c,[[33*cos(a),33*sin(a)],[(66+22*(k%2))*cos(a+.047),(64+13*(k%2))*sin(a+.047)],[33*cos(a+.11),33*sin(a+.11)]],"#ffd071")
  }
  oval(c,0,0,48,48,"#812f1e",0,"#ffbe62",5)
  oval(c,0,0,37,37,"#e17731",0,"#ffeb9e",3)
  for(let i=0;i<9;i++){
    c.rotate(tau/9)
    path(c,"M0 -35 Q17 -21 0 -3 Q-18 -20 0 -35","#ffe19b")
  }
  c.restore()
  for(const x of [943,1352,1840]){
    const y=ground(x),r=(y-horizon)/166
    c.save();c.translate(x,y);c.scale(r,r)
    rect(c,-13,-231,26,230,"#163045")
    rect(c,-5,-231,5,210,"#79513e")
    rect(c,-20,-57,39,60,"#172a3b")
    line(c,0,-221,24,-270,"#182836",8)
    line(c,0,-221,-24,-270,"#182836",8)
    for(const k of [-1,1]){
      oval(c,k*25,-275,18,22,"#ffda8a",0,"#463533",2.4)
      glow(c,k*25,-277,86,"#ffa734",.84)
      oval(c,k*25,-278,12,16,"#fff4cb")
    }
    c.restore()
  }
  for(let i=0;i<3;i++){
    const x=328+i*165,h=352-117*i,y=ground(x)
    line(c,x,y,x,y-h,"#0a1b2d",9-i*1.7)
    path(c,`M ${x} ${y-h+22} q8 -54 57 -51`,null,"#132538",6-i)
    glow(c,x+56,y-h-23,72,"#ff9c39",.8)
    oval(c,x+56,y-h-23,14,7,milk)
  }
}
function marquee(u:number,q:number):V{
  const x=930+1010*u
  const [a,b]=keys(u,[[0,376,451],[.49,142,349],[.578,103,333],[.661,93,322],[.757,102,326],[1,157,353]])
  return [x,mix(a,b,q)]
}
function lamps(c:Ctx,t:number){
  c.save();c.globalCompositeOperation="lighter"
  for(let j=0;j<3;j++)for(let i=0;i<76;i++){
    const u=(i+.3)/76,x=930+u*1010
    const [_,y]=marquee(u,[.176,.826,.513][j])
    if(j===2&&abs(x-1599)<98)continue
    const wave=.5+.5*cos(tau*(i/12-t*1.48-j*.24))
    const on=.18+.82*wave**3
    const r=(1.78+3.03*u)*(j===2?.8:1)
    glow(c,x,y,r*(5.5+1.38*wave),"#f77c23",on*.83)
    oval(c,x,y,r,r,rgba(255,186+52*wave,110+70*wave,.36+on*.64))
    if(on>.85)line(c,x-8,y,x+8,y,"#ffd690ad",1.1)
  }
  glow(c,1594,216,166,"#ffaa45",.23+.07*sin(t*5))
  c.restore()
}
type Motor={x:number,y:number,size:number,turn:number}
function journey(t:number):Motor{
  const [x,size,turn]=keys(t,[
    [0,869,.164,.09],[1.1,867,.219,.15],[2.1,846,.323,.21],
    [3,817,.507,.31],[3.6,766,.734,.44],[4,678,1,.66],
    [4.25,571,1.232,.78],[4.5,395,1.57,.94],[4.72,137,1.95,1.1],
    [4.95,-344,2.49,1.27],[5.16,-1084,3.08,1.39],[5.41,-2394,3.67,1.5],
    [5.5,-3193,4.18,1.6],[6,-8200,5.77,1.7]
  ])
  return {x,size,turn,y:horizon+164*size}
}
function driver(c:Ctx){
  // Backlit silhouette, one hand and a dark rolled shirt sleeve at the bars.
  path(c,"M-96 -218 Q-91 -322 -56 -346 L-17 -361 L38 -349 Q90 -339 102 -214 Z",linear(c,-90,-258,63,-335,"#19273a","#1c3544","#705848"))
  path(c,"M-27 -379 L-25 -349 L1 -333 L22 -348 L29 -392 Z","#582926")
  path(c,"M-29 -399 Q-40 -435 -3 -436 Q43 -439 30 -397 Q33 -375 9 -362 Q-16 -352 -29 -399 Z",linear(c,-31,-390,35,-380,"#271923","#74372a","#ce7840"))
  path(c,"M-32 -394 Q-51 -425 -26 -437 Q0 -455 23 -436 Q43 -426 35 -400 Q22 -407 17 -421 Q-7 -411 -25 -418 L-26 -390 Z","#151624")
  path(c,"M-16 -402 L-4 -400 M12 -401 L23 -398 M-11 -377 Q-4 -386 6 -382 Q14 -384 21 -375 Q8 -377 -11 -377 Z","#1a1216","#271922",3)
  for(const side of [-1,1]){
    oval(c,side*12+2,-395,5.7,2.2,"#ac7652",side*.12)
    oval(c,side*12+1,-395,2,2.2,"#10141b")
  }
  path(c,"M4 -397 L7 -386 L0 -387",null,"#bb7347",1.4)
  path(c,"M-8 -371 Q6 -368 13 -371",null,"#cd8255",1.1)
  path(c,"M34 -323 L4 -295 L-25 -331 L-11 -299 L6 -277 Z","#ab835c")
  path(c,"M-76 -312 L-54 -282 L-29 -257 L-67 -246 L-100 -275 Z","#995e39")
  path(c,"M64 -314 L48 -271 L70 -257 L96 -284 Z","#c1874c")
  path(c,"M-93 -261 L-74 -276 L-49 -247 M80 -272 L59 -251",null,"#a35b31",14)
  line(c,-83,-258,78,-258,"#162435",10)
  oval(c,66,-261,14,9,"#bb693c")
}
function auto(c:Ctx,t:number,car:Motor){
  if(t>5.59)return
  const {x,y,size:f,turn}=car
  const rnd=seed(614)
  const bounce=1.84*sin(39*t)+.7*sin(63*t)+9*exp(-((t-4.06)**2)*145)-5*exp(-((t-4.18)**2)*105)
  c.save();c.translate(x,y);c.scale(f,f)
  const side=.42+turn*.93,compress=1-.23*turn
  // Side and rear wheel sit on a second depth plane as the vehicle turns.
  c.save();c.scale(side,1)
  c.translate(160*compress/side,0)
  const rx=132,ry=-111
  function wheel(x:number,y:number,r:number){
    const q=.37+.25*turn
    oval(c,x,y,r*q,r,"#060c16",0,"#0b121b",8)
    for(let i=0;i<6;i++)oval(c,x+5,y,r*q*(.74+.05*i),r*(.74+.05*i),null,0,i%2?"#111e2b":"#1a2631",1.2)
    oval(c,x+7,y,r*q*.63,r*.63,"#192334",0,"#a6845d",3)
    for(let i=0;i<9;i++){
      const a=i*tau/9+t*13.5+7*t*t
      line(c,x+8,y,x+7+r*q*.48*cos(a),y+r*.49*sin(a),"#536072",4)
    }
    oval(c,x+7,y,5,10,"#626979")
  }
  oval(c,rx,-120,55,78,"#070e17")
  wheel(rx,ry,59)
  c.translate(0,bounce*.8)
  path(c,"M-52 -505 L24 -532 Q162 -509 177 -446 L194 -165 Q188 -105 174 -95 Q163 -184 123 -180 Q86 -185 82 -99 L-54 -85 Z",
    linear(c,50,-435,219,-434,"#0e161d","#1b2630","#070d13","#2c2c2b"),"#090e16",5)
  path(c,"M0 -407 L136 -399 L135 -215 L3 -171 Z","#171922","#735c44",3)
  path(c,"M1 -395 L125 -384 L122 -294 L-6 -269 Z",linear(c,5,-291,104,-354,"#44291e","#9b6133","#c98b3e"))
  path(c,"M61 -253 Q86 -311 123 -298 L125 -234 L59 -226 Z","#371f1f")
  for(let k=0;k<16;k++){
    line(c,67+3.5*k,-244-2*k,68+3.5*k,-223-1.54*k,"#7a4835",1.8)
  }
  path(c,"M20 -219 Q65 -244 121 -248 L126 -225 L7 -187 Z","#7e3f29")
  path(c,"M-1 -178 L118 -232 L113 -179 L17 -142 Z","#171721")
  path(c,"M-8 -153 L108 -196 L105 -171 L12 -135 Z","#f2a526")
  path(c,"M17 -123 L91 -153 L92 -137 L16 -107 Z","#536073")
  path(c,"M-69 -523 Q54 -572 170 -511 Q204 -488 192 -406 L-5 -424 Z",
      linear(c,32,-535,9,-414,"#348097","#1e303e","#101a27","#070f1b"),"#061322",5)
  line(c,34,-423,174,-403,"#eba134",7)
  line(c,130,-398,133,-220,"#cc9e65",6)
  line(c,163,-395,167,-210,"#654e3b",3)
  rect(c,175,-215,12,43,"#aa351b");rect(c,177,-205,6,13,"#ffd350")
  c.restore()
  // The tyre rolls under a suspended mudguard. The footprint stays on the road.
  c.save();c.scale(compress,1)
  oval(c,-3,-69,34,72,"#070b12",-.053,"#17283b",4)
  wheel(17,-67,65)
  for(let i=0;i<13;i++){
    const y=-47+44*fract(i/13+t*4.25)
    line(c,-30-(y+49)*.066,y,-12,y+3,"#353b42",1.4)
  }
  c.translate(0,bounce)
  path(c,"M-166 -460 Q-165 -531 -104 -542 L105 -541 Q164 -537 174 -465 L199 -249 L193 -117 Q175 -91 103 -83 L72 -104 Q64 -181 1 -172 Q-56 -169 -74 -88 L-178 -101 Q-197 -109 -193 -183 Z",
    linear(c,-187,-350,193,-322,"#162839","#111b27","#08111b","#273445","#131721"),"#070f1b",7)
  path(c,"M-179 -274 L-166 -452 Q-161 -493 -107 -505 L128 -501 Q166 -481 172 -442 L189 -279 Q38 -261 -179 -274 Z",
    linear(c,-172,-291,137,-468,"#e3890a","#f9b626","#ffc93a","#ed960c","#b36309"),"#b07319",3)
  path(c,"M-146 -421 Q-141 -462 -108 -465 L109 -466 Q144 -464 145 -417 L159 -314 Q157 -292 134 -292 L-128 -293 Q-159 -295 -155 -319 Z",
    linear(c,-145,-314,161,-435,"#263645","#091627","#4a4140","#0b1927"),"#081320",13)
  c.save()
  const clip=path(c,"M-146 -421 Q-141 -462 -108 -465 L109 -466 Q144 -464 145 -417 L159 -314 Q157 -292 134 -292 L-128 -293 Q-159 -295 -155 -319 Z")
  c.clip(clip)
  driver(c)
  poly(c,[[-159,-467],[-19,-464],[-156,-326]],"#8ecae452")
  poly(c,[[116,-461],[183,-466],[47,-288],[-5,-291]],"#fbd59a35")
  for(let i=0;i<150;i++){
    const x=(rnd()-.5)*327,y=-289-180*fract(rnd()-t*(.15+.19*rnd()))
    line(c,x,y,x-.2,y+rnd()*4,rgba(205,226,246,.33*rnd()),.56+1.1*rnd())
  }
  const a=.81*sin(7*t-.63)+.12
  line(c,42,-301,42+120*sin(a),-301-120*cos(a),"#101926",4)
  line(c,42+25*sin(a),-301-25*cos(a),42+161*sin(a),-301-161*cos(a),"#060d16",7)
  c.restore()
  path(c,"M-147 -418 Q-139 -460 -103 -462 L108 -464 Q140 -464 143 -418",null,"#a7bdd1",2.3)
  path(c,"M-185 -477 Q-176 -541 -110 -551 Q16 -571 126 -549 Q163 -540 183 -477 Q-43 -491 -185 -477 Z",linear(c,0,-557,0,-479,"#50687a","#152535","#101928","#070e18"),"#0b1523",5)
  path(c,"M-185 -479 Q4 -495 182 -479",null,"#f0a129",7)
  path(c,"M-149 -525 Q-80 -556 97 -550",null,"#c4cfd3a0",2.5)
  for(const k of [-1,1]){
    c.save();c.scale(k,1)
    line(c,147,-334,202,-383,"#273644",7)
    line(c,148,-332,201,-380,"#c8aa75",1.8)
    oval(c,207,-384,17,24,"#192631",-.32,"#020b14",4)
    oval(c,213,-390,6,16,"#5a6973",-.29)
    rect(c,158,-268,7,109,"#4f5654")
    rect(c,161,-253,3,89,"#b5a281")
    oval(c,131,-225,23,17,"#191726",-.03,"#a38659",3)
    oval(c,132,-225,16,10,"#ff831d")
    glow(c,131,-225,35,"#ff8d13",.62)
    line(c,103,-186,144,-189,"#3e5362",3)
    line(c,104,-176,144,-178,"#3e5362",3)
    line(c,105,-166,144,-168,"#3e5362",3)
    c.restore()
  }
  path(c,"M-190 -257 Q3 -242 189 -256",null,"#e59713",8)
  path(c,"M-176 -112 Q-137 -97 -82 -100 M81 -100 Q152 -109 170 -115",null,"#596776",7)
  rect(c,-149,-140,64,24,"#e8a520")
  path(c,"M-76 -78 Q-75 -165 -14 -173 Q45 -184 75 -107 L74 -81 Q47 -120 -7 -122 Q-60 -119 -76 -78 Z",
    linear(c,-67,-113,49,-137,"#142332","#20394b","#405064","#0d1a25"),"#080e17",5)
  path(c,"M-64 -103 Q-33 -151 51 -115",null,"#bd843b",3)
  for(let i=0;i<29;i++){
    const u=i/28
    oval(c,-118+236*u,-274+68*sin(Math.PI*u)+2.5*sin(11*u+7*t),4+rnd()*3,6,i%5?"#ef8b16":"#f4dfa8")
  }
  oval(c,0,-202,48,50,"#18202a",0,"#82919b",5)
  oval(c,0,-202,37,37,"#ffc96d",0,milk,4)
  oval(c,0,-202,29,30,"#fffde8")
  c.restore()
  c.globalCompositeOperation="lighter"
  glow(c,0,-202+bounce,263,"#ffc266",.56)
  glow(c,0,-202+bounce,130,"#ffe396",.9)
  glow(c,0,-202+bounce,248,"#ffd78c",.45,7)
  c.restore()
}
function rainfall(c:Ctx,t:number,front:boolean){
  const rnd=seed(front?6673:5630)
  c.save()
  for(let i=0;i<(front?1660:2430);i++){
    const d=rnd(),v=(front?1412:859)+858*d
    const x=fract(rnd()-.127*v*t/2060)*2060-69
    const y=fract(rnd()+v*t/1210)*1210-75
    const l=front?27+59*d:13+31*d
    const opacity=(front?.103:.07)+.169*rnd()**3
    const lit=ease((x-970)/220)*.98
    line(c,x,y,x-l*(.135+.012*sin(t*4+x*.004)),y+l,rgba(179+76*lit,208+17*lit,240-74*lit,opacity),(front?.96:.75)+.97*d*d)
  }
  c.restore()
}
function pavement(c:Ctx,t:number){
  const rnd=seed(16318)
  for(let i=0;i<1040;i++){
    const x=rnd()*1920,f=rnd()**1.23,y=ground(x)+(1100-ground(x))*f
    const a=fract(rnd()+t*(1.35+rnd())),r=(1+29*a)*(.19+.84*f)
    const yellow=x>1030&&x<1800
    const col=rgba(190+(yellow?65:0),214,246-(yellow?86:0),.428*(1-a))
    oval(c,x,y,r,r*(.116+.14*f),null,0,col,.5+.7*f)
    if(a<.22){
      const q=9*sqrt(a/.22)*(1-.67*a/.22)
      line(c,x-2,y,x,y-q*(.2+1.35*f),col,1.22+1.94*f)
    }
  }
  // Water runs in streams from individual seams in the marquee.
  for(let i=0;i<21;i++){
    const u=.05+.93*rnd(),[x,y]=marquee(u,1),v=1+rnd()
    const dist=(ground(x)-y)*.93
    for(let j=0;j<13;j++){
      const a=fract(rnd()+t*v)
      line(c,x-6*a,y+dist*a*a,x-6*a-.2,y+dist*a*a+6+13*a,rgba(255,194,126,rnd()*.25),.6+1.36*rnd())
    }
  }
}
function surge(c:Ctx,t:number,car:Motor){
  const age=t-4
  const {x,y,size}=car
  if(t<5.2){
    const r=seed(882)
    for(let i=0;i<105;i++){
      const side=i%2?1:-1,a=fract(r()+6*t),dx=side*(28+127*a*r())
      const yy=y-50*size*sin(Math.PI*a)*r()
      line(c,x+dx*size,yy,x+(dx+side*(1+r()*8))*size,yy+2,rgba(200,226,231,(1-a)*.53),.4+1.67*size*r())
    }
  }
  if(t<5.5){
    const rx=x+size*(160*(1-.23*car.turn)+132*(.42+.93*car.turn)),ry=y-53*size
    const rnd=seed(7564)
    for(let i=0;i<283;i++){
      const a=fract(rnd()+t*(2.8+rnd())),u=rnd()
      const X=rx+size*(186*a+58*(u-.5)),Y=ry-size*(7+44*u)*sin(Math.PI*a)+size*9*(rnd()-.5)
      line(c,X,Y,X+7*size,Y+size*4*(a-.6),rgba(170,201,217,.52*(1-a)),1.7*size)
    }
    for(let k=0;k<42;k++){
      const v=fract(rnd()+t*4),dx=-34+96*v+32*rnd()
      line(c,rx+dx*size,ry+size*(rnd()*4-1),rx+(dx+rnd()*33)*size,ry+3*size,rgba(161,214,228,.40*(1-v)),size*(.35+rnd()*.78))
    }
  }
  // A fan of spray persists along the rear tyre track after the pass.
  if(t>4.54){
    const dust=seed(2949)
    for(let i=0;i<1240;i++){
      const launch=4.54+.76*dust(),a=t-launch
      const b=journey(launch)
      const start=b.x+b.size*(160*(1-.23*b.turn)+132*(.42+.93*b.turn))
      const drop=28+389*dust(),dx=284*dust()
      const x=start+dx*a,y=b.y-51*b.size-a*(drop-978*a)
      if(a<0||drop<978*a)continue
      line(c,x,y,x+dx*.014,y+(1956*a-drop)*.017,rgba(176,225,250,.53*sat(1-a/.43)),.7+1.32*hash(i))
    }
  }
  if(age<0||age>1.3)return
  const rnd=seed(542)
  const x0=678,y0=horizon+164
  for(const side of [-1,1]){
    for(let j=0;j<12;j++){
      const points:V[]=[]
      const q=j/12,lag=.115*q
      const s=age-lag
      const alpha=ease(s/.05)*sat(1-s/.58)
      if(alpha<=0)continue
      for(let i=0;i<120;i++){
        const u=i/119
        const vx=side*(212+1109*u+97*sin(q*8+u*15))-219
        const vy=(623+1065*sin(u*Math.PI))*(.71+.29*q)+90*sin(41*u+q*7)+48*sin(83*u+q*22)
        const x=x0-61*q+s*vx,y=y0+53*q-min(338,max(0,(vy-1980*s)*s))
        points.push([x,y])
      }
      const fill=linear(c,x0,y0-256,x0,y0+20,rgba(186,218,233,.28*alpha),rgba(144,178,188,.191*alpha),rgba(43,77,103,.01))
      poly(c,[...points,[points[119][0],y0+26],[x0,y0+30]],fill)
      poly(c,points,null,rgba(208,236,243,.51*alpha),1.65,false)
    }
    for(let i=0;i<1820;i++){
      const delay=.168*rnd()**2,s=age-delay
      const launch=rnd(),velocity=side*(210+1482*launch+154*(rnd()-.5))-202
      const up=279+1690*rnd()*(.4+.64*sin(launch*Math.PI)),drag=1700+1010*rnd()
      const X=x0-518*delay+s*velocity,Y=y0+103*delay+119*rnd()*s-s*(up-drag*s)
      const radius=.39+2.75*rnd()**3
      if(s<0||Y>y0+69)continue
      const f=sat(1-s/.98),warm=sat(1-abs(X-x)/283)
      const color=rgba(181+74*warm,227,250-62*warm,(.52+.45*hash(i))*f)
      line(c,X,Y,X-velocity*.0025*radius,Y+(up-2*s*drag)*.0032*radius,color,radius)
    }
  }
}
function reservoir(w:number,h:number){
  const field=new Float32Array(512*512)
  for(let i=0;i<field.length;i++)field[i]=hash(i)*2-1
  function sea(x:number,y:number){
    let i=floor(x),j=floor(y),a=x-i,b=y-j
    const q=(j&511)*512,r=((j+1)&511)*512,l=i&511,m=(i+1)&511
    return mix(mix(field[q+l],field[q+m],a),mix(field[r+l],field[r+m],a),b)
  }
  return function water(c:Ctx,carPaint:Ctx,t:number,car:Motor){
    const out=c.getImageData(0,0,w,h)
    const scene=out.data,carPixels=carPaint.getImageData(0,0,w,h).data
    const {x,y,size}=car
    const sx=w/1920,sy=h/1080
    const age=t-4
    const rear=size*(160*(1-.23*car.turn)+132*(.42+.93*car.turn))
    // Reverse traversal keeps the source street above each reflecting pixel.
    for(let j=h-1;j>=floor(571*sy);j--){
      const Y=j/sy,f=sat((Y-562)/516),L=Y-y
      for(let i=0;i<w;i++){
        const X=i/sx,base=ground(X),d=Y-base
        if(d<0)continue
        const q=(j*w+i)*4
        const r=hypot(X-678,(Y-713)*3.61)-522*age
        const wake=age<.53?0:sin(.132*(Y-790+X*.117-123*(age-.83)))*exp(-(((Y-790+X*.117-123*(age-.83))/69)**2))*ease((age-.53)*2.1)*ease((1050-X)/480)
        const bore=age<0?0:.74*wake+sin(r*.083)*exp(-((r+91)**2)/46781)*exp(-age*.53)*ease(age/.13)
        const nx=sea(X*.014+1.7*t,Y*.093+2.8*t)
        const ny=sea(X*.059-2.46*t,Y*.41+5*t)
        const nz=sea(X*.0032+t*.54,Y*.039+t*1.03)
        const slope=.48*nz+.79*nx+.49*ny+.83*bore
        const wavy=ease(d/104)*(.21+f)*slope
        const yi=floor(min(base-2,max(1,base-d*1.11+wavy*126))*sy)
        const xi=floor(min(w-1,max(0,i+(ny*14+nz*17+36*bore)*sx*ease(d/90))))
        const src=4*(yi*w+xi)
        const gain=(.58+.31*nz+.19*ny+.22*bore)*(.95-.18*f)
        let rr=scene[src]*gain+5,gg=scene[src+1]*gain+19,bb=scene[src+2]*gain+34
        const Lcar=L+52*size*ease((X-x)/rear)
        const shadow=exp(-(((X-x-rear*.39)/max(14,size*314))**2)-((Lcar+17*size)/max(11,size*52))**2)
        if(shadow>.001){rr*=1-shadow*.87;gg*=1-shadow*.83;bb*=1-shadow*.79}
        if(Lcar>0){
          const jig=min(1,Lcar/80),index=floor(max(0,min(h-1,(Y-Lcar*2.03+slope*58*jig)*sy)))
          const carIndex=4*(index*w+xi)
          const alpha=.88*carPixels[carIndex+3]/255
          rr=mix(rr,carPixels[carIndex]*.71,alpha)
          gg=mix(gg,carPixels[carIndex+1]*.71,alpha)
          bb=mix(bb,carPixels[carIndex+2]*.66,alpha)
          const dx=(X-x+46*f*nx+27*bore)/(size*86+L*.147)
          if(L>0&&abs(dx)<5){
            const lamp=(.89+.43*sin(L*.015+.2))*exp(-dx*dx*1.52)
            const broken=sat(.34+.61*nx+.43*nz+.46*ny+.24*bore)
            const core=lamp*(broken**2*(258+131*sat(size))+18)+exp(-dx*dx*.19)*19
            rr+=core*1.32;gg+=core*.81;bb+=core*.34
          }
        }
        const rim=abs(bore)*29+max(0,wake)*28
        scene[q]=rr+rim;scene[q+1]=gg+rim;scene[q+2]=bb+rim
      }
    }
    c.save();c.resetTransform();c.putImageData(out,0,0);c.restore()
  }
}
export default function monsoon(w:number,h:number){
  const city=layer(w,h),c=layer(w,h),motor=layer(w,h)
  night(city);cinema(city)
  const water=reservoir(w,h)
  const a=layer(max(1,floor(w/5)),max(1,floor(h/5))),b=layer(a.canvas.width,a.canvas.height)
  return function paint(t:number,rgb:Uint8Array){
    const car=journey(t)
    c.drawImage(city.canvas,0,0,1920,1080)
    lamps(c,t)
    rainfall(c,t,false)
    motor.clearRect(0,0,1920,1080)
    auto(motor,t,car)
    water(c,motor,t,car)
    pavement(c,t)
    c.drawImage(motor.canvas,0,0,1920,1080)
    surge(c,t,car)
    rainfall(c,t,true)
    // A small bloom pass diffuses warm light through the rain.
    a.drawImage(c.canvas,0,0,1920,1080)
    b.filter="blur("+max(1,w/369)+"px)"
    b.clearRect(0,0,1920,1080);b.drawImage(a.canvas,0,0,1920,1080)
    c.save();c.globalCompositeOperation="lighter";c.globalAlpha=.235
    c.drawImage(b.canvas,0,0,1920,1080);c.restore()
    const image=c.getImageData(0,0,w,h).data
    for(let j=0,k=0,q=0;j<h;j++)for(let i=0;i<w;i++,q+=4){
      const v=1.07-.59*(i/w-.5)**2-.58*(j/h-.53)**2,grain=5*hash(i+14693*j)
      rgb[k++]=min(255,max(0,(image[q]-8)*v+grain))
      rgb[k++]=min(255,max(0,(image[q+1]-8)*v+grain))
      rgb[k++]=min(255,max(0,(image[q+2]-7)*v+grain))
    }
  }
}
