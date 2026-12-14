import {arcade,tiles,pavement} from "./garden.ts"
import {type P,Atelier,add,scale,at,skin,palm,scarlet,red,wine,satin,shade,gold,light,hair,brown,ink,shadow,ivory} from "./atelier.ts"
import {type Ctx,layer,linear,radial,rect,oval,glow,poly,path,line,spline,keys,seed,noise,hash,sat,fract,ease,mix,rgba,tau,sin,cos,sqrt,hypot,atan2,abs,max,min,exp,floor,ceil,PI} from "./draw.ts"

const foot=841,rad=PI/180
const rotate=(p:P,a:number):P=>[p[0]*cos(a)+p[2]*sin(a),p[1],p[2]*cos(a)-p[0]*sin(a)]
const timed=(t:number,from:number,to:number)=>ease((t-from)/(to-from))
function choreography(t:number){
  // Integrate a uniform central turn with equal acceleration and braking ramps.
  const a=sat((t-1.5)/3),edge=.122
  const turns=(a<edge?.5*a*a/edge:a>1-edge?1-edge-.5*(1-a)**2/edge:a-edge*.5)/(1-edge)
  const angle=tau*2*turns,spin=timed(t,1.43,1.87)*timed(t,4.62,4.11)
  const lifted=timed(t,1.03,1.71)*timed(t,5.06,4.18)
  const wind=timed(t,1.39,2.273)*timed(t,5.59,4.21)
  const flare=wind*(.977+.023*sin(6*t))+.044*sin(10*(t-4.53))*timed(t,4.47,4.73)*exp(-max(0,t-4.53)*1.04)
  const torso=angle+.1*sin(PI*min(1,t/1.5))-.113*sin(max(0,t-4.5)*PI/1.5)
  const rise=-13*lifted+2.6*sin(2*t)+2.2*spin*cos(2*angle)+6*exp(-((t-4.56)**2)*18)
  const shift=27*(1-lifted)+14*lifted+4*sin(t*2.7)
  const incl=.062*sin(t*2.24)*(.8+.2*spin)
  const pelvis:P=rotate([shift,464+rise,4],angle)
  const body=(x:number,y:number,z:number):P=>add(rotate([x+(y-465)*incl,y-464,z],torso),pelvis)
  return {angle,torso,spin,lifted,wind,flare,rise,shift,incl,pelvis,body}
}
type Dancer=ReturnType<typeof choreography>
function face(m:Atelier,t:number,d:Dancer){
  const centre=d.body(0,204,1)
  const turn=d.torso-.61*sin(d.angle)+.095*sin(2.7*t)
  const tilt=.097*sin(t*1.87)-.07
  const pitch=.066*sin(t*2.5)-.031
  const space=(x:number,y:number,z:number):P=>{
    const h=y*cos(pitch)-z*sin(pitch),depth=y*sin(pitch)+z*cos(pitch)
    return add(centre,rotate([x*cos(tilt)-h*sin(tilt),x*sin(tilt)+h*cos(tilt),depth],turn))
  }
  const skull=[[-45,.8,1,-4],[-38,21,24,-4],[-22,31,31,-2],[-6,32,33,-1],
    [10,30,32,0],[21,25,28,4],[33,17,21,10],[40,8,9,18],[41,1,2,17]]
  const head=(y:number,x:number)=>{
    const [w,r,z]=keys(y,skull)
    const bump=8.7*exp(-((x/4.54)**2)-(((y-13)/6.8)**2))+4.2*exp(-((x/4.88)**2)-(((y-2)/11.8)**2))
    const cheek=2.9*exp(-(((abs(x)-17)/8.5)**2)-(((y-10)/9.2)**2))
    return z+r*sqrt(max(0,1-(x/w)**2))+bump+cheek
  }
  m.mesh(72,40,skin,(q,v)=>{
    const a=q*tau,y=-45+86*v
    const [w,r,z]=keys(y,skull),x=w*sin(a)
    return space(x,y,cos(a)>0?head(y,x):z+r*cos(a))
  })
  // Feature lines follow the actual curvature of the face including the bridge.
  const mark=(x:number,y:number,z=1):P=>space(x,y,head(y,x)+z)
  const blink=1-.96*max(exp(-((t-1.15)**2)*430),exp(-((t-4.71)**2)*421))
  for(const s of [-1,1]){
    m.ell(space(s*30,8,1),5.7,9.8,6.1,skin)
    const upper:P[]=[],brow:P[]=[],lower:P[]=[]
    for(let i=0;i<12;i++){
      const a=i/11,x=s*(6+15*a),y=.7-2.1*a
      upper.push(mark(x,y-3*sin(a*PI)*blink,1.44))
      lower.push(mark(x,y+1.86*sin(a*PI)*blink,1.16))
      brow.push(mark(x,y-6.6-2.38*sin(a*PI),1.1))
    }
    m.mesh(16,4,ivory,(q,v)=>mark(s*(6+15*q),.7-2.1*q+(v*4.8-3)*sin(PI*q)*blink,1.14),undefined,false)
    if(blink>.24){
      m.ell(mark(s*13,-.62,1.15),2.74,2.4*blink,1.36,brown)
      m.ell(mark(s*13-.2,-.43,2.14),1.52,1.8*blink,.82,ink)
      m.ell(mark(s*13-.92,-1.06,2.78),.6,.6,.58,ivory,7)
    }
    m.tube(upper,upper.map((_,i)=>.57+.72*sin(i*.268)),ink,7)
    m.tube(brow,brow.map((_,i)=>1.05+.63*sin(i*.43)),brown,7)
    m.cord(lower,.4,shadow)
    m.cord([mark(2.7*s,15.8),mark(4.6*s,15),mark(5.2*s,14.51)],.69,shadow)
    // Fine gold earrings swing away from the turn.
    const top=space(s*32,16,2),drop=add(top,rotate([s*(3+4*d.spin),18,-2+3.54*sin(8*t)],turn))
    m.ell(top,3,3,3,light)
    m.cord([top,drop],.76,gold)
    m.ell(drop,3.4,5,3.5,gold)
    m.ell(add(drop,[0,.46,1.4]),2.36,3,2.28,red)
  }
  m.mesh(25,8,scarlet,(q,v)=>{
    const x=q*2-1,u=1-x*x,bow=1.24*exp(-((x/.23)**2))
    const y=22.7-1.9*x*x+(v<.5?(-3.7+bow)*(1-v*2):3.31*(v-.5)*2)*u
    return mark(x*10.8,y,.87+1.25*u*sin(v*PI))
  },undefined,false)
  const lips:P[]=[]
  for(let j=-8;j<=8;j++)lips.push(mark(j*1.3,22.7-1.9*(j/8)**2,2.3))
  m.cord(lips,.5,shade)
  const cap=(q:number,v:number):P=>{
    const a=q*tau,edge=-20.3+27*(1-cos(a))+4.7*cos(a*3-.81)+2.2*sin(a*5-.1)
    const b=mix(-1.568,Math.asin(max(-1,min(1,edge/48))),v)
    return space(37.3*cos(b)*sin(a),48*sin(b),-2+40.9*cos(b)*cos(a))
  }
  m.mesh(72,21,hair,cap,q=>.82+.14*sin(q*56*tau))
  for(let i=0;i<32;i++){
    const line:P[]=[]
    for(let j=0;j<15;j++)line.push(cap((i+.42)/32+.076*(1-j/14),j/14))
    m.cord(line,.61,brown,5)
  }
  m.ell(space(0,-18,-42),27,28,24,hair,28)
  for(let j=0;j<7;j++){
    const arc:P[]=[]
    for(let k=0;k<22;k++){
      const a=k*tau/21+j*.8,r=19.6+6*sin(j*1.4)
      arc.push(space(r*sin(a),-20+r*cos(a)*.8,-55+5*sin(a*2+j)))
    }
    m.cord(arc,2.13,j%2?brown:hair)
  }
  // Open rose pinned above her ear.
  const rose=space(-28,-24,-6)
  for(let i=0;i<12;i++){
    const a=tau*i/7,r=i<7?12.1:5.6
    const point=add(rose,rotate([-5-3.4*(i>6?1:0),r*sin(a),r*cos(a)],turn))
    m.ell(point,5.78,7.9,7.5,i%3?scarlet:red,12)
  }
  m.ell(add(rose,rotate([-13,0,0],turn)),4.14,4.14,4.14,gold)
}
function bodice(m:Atelier,d:Dancer){
  const {body}=d
  const bod=[[229,14,14,0],[244,15,15,0],[257,18,17,0],[270,42,22,1],[281,69,28,0],
    [293,74,34,0],[307,69,39,1],[327,64,45,4],[344,62,43,5],[361,55,38,3],[395,43,33,0],[411,44,33,0],[434,52,41,1],[459,65,44,0]]
  const surface=(a:number,y:number,extra=0):P=>{
    const [x,r,z]=keys(y,bod)
    return body((x+extra)*sin(a),y,(r+extra)*cos(a)+z)
  }
  m.mesh(56,18,skin,(q,v)=>surface(q*tau,mix(229,324,v)))
  const collar=(a:number)=>295+17*cos(a)**4+4*cos(2*a)
  m.mesh(80,32,red,(q,v)=>surface(q*tau,mix(collar(q*tau),458,v),2+.8*cos(q*tau*12)),
    (u,v)=>.89+.12*cos(u*tau*8)+.086*sin(v*29+5*sin(u*tau)))
  for(let k=0;k<2;k++)m.mesh(284,11,k?scarlet:wine,(q,v)=>{
    const a=q*tau
    const fold=sin(18*a+.91*k)
    return surface(a,collar(a)-7+v*17+k*13+4.7*v*fold,4+v*(8+fold*5))
  })
  for(let i=0;i<11;i++){
    const cord:P[]=[]
    for(let k=0;k<=216;k++){
      const a=k*tau/216
      if(i<2){
        const f=sin(18*a+.91*i)
        cord.push(surface(a,collar(a)+10+i*13+4.7*f,12.4+f*5))
      }else if(i===2)cord.push(surface(a,266+22*cos(a)**2,2.5))
      else if(i<6)cord.push(surface(a,393+(i-3)*7+6*cos(a),4))
      else{
        const y=337+(k/216)*58
        cord.push(surface((i-8)*.447+sin(k/216*PI)*.074*(i-8),y,3.1))
      }
    }
    m.cord(cord,i<6?1.6:.81,i===3?light:gold)
  }
  m.ell(surface(0,291,4),5.24,8,4.12,light)
  m.ell(surface(0,291,8),3.5,5.3,3.5,scarlet)
}
function arms(m:Atelier,t:number,d:Dancer){
  const {body,torso,spin}=d
  for(const side of [-1,1]){
    // Each upper arm and forearm swings on a sphere. Local azimuth wraps
    // the pose around the body, independent of the two whole-body turns.
    const [up,lo,hand,yaw,roll]=keys(t,side<0?[
      [0,-47,-22,-39,4,7],[.47,-10,22,6,12,8],[1.01,33,78,93,11,9],
      [1.5,49,126,141,2,-6],[2.17,37,105,132,3,21],[2.87,13,25,54,6,3],
      [3.49,16,40,61,-9,-2],[4.06,36,109,126,3,19],[4.5,32,69,92,7,-4],
      [5.15,5,-7,4,4,3],[6,-15,5,28,-5,5]
    ]:[
      [0,-54,-30,-49,0,9],[.49,-37,-12,9,3,4],[1.01,-3,35,27,0,8],
      [1.48,22,65,87,-8,-4],[2.11,4,12,34,1,17],[2.91,43,119,144,6,14],
      [3.52,44,125,139,-5,3],[4.02,6,17,52,7,17],[4.5,18,19,65,3,-4],
      [5.19,-4,-2,-9,9,11],[6,-15,5,28,-5,5]
    ])
    const dir=(angle:number,yaw:number):P=>rotate([side*cos(angle*rad)*cos(yaw*rad),-sin(angle*rad),cos(angle*rad)*sin(yaw*rad)],torso)
    const shoulder=body(side*63,287,1)
    const upper=dir(up,yaw),lower=dir(lo,yaw+roll),fingers=dir(hand,yaw+roll+6)
    const elbow=add(shoulder,scale(upper,121)),wrist=add(elbow,scale(lower,107))
    const band=dir(hand+90,yaw+roll+6)
    m.ell(shoulder,21.5,19,21,skin)
    m.tube([shoulder,at(shoulder,elbow,.2),at(shoulder,elbow,.53),at(shoulder,elbow,.78),at(shoulder,elbow,.935),elbow,at(elbow,wrist,.078),at(elbow,wrist,.2),at(elbow,wrist,.53),at(elbow,wrist,.83),wrist],
      [21.4,20.2,17.9,15.4,13.4,13.1,13.1,14.5,12.6,9.8,8],skin,24,.93)
    m.ell(elbow,13,13.4,12.9,skin)
    // Overlapping shoulder flounces and slim hammered cuffs.
    for(let j=0;j<2;j++){
      const start=at(shoulder,elbow,j*.112),end=at(shoulder,elbow,.185+j*.115)
      const across=dir(up+90,yaw),down=dir(0,yaw+90)
      const fringe=(q:number,v:number):P=>{
        const a=q*tau
        const curve=2.6*sin(a*8+j*2)*v
        const point=add(at(start,end,v),scale(upper,curve))
        const radius=22+v*(7+curve)
        return add(point,add(scale(across,sin(a)*radius),scale(down,cos(a)*radius)))
      }
      m.mesh(88,8,j?scarlet:wine,fringe)
      m.mesh(88,2,gold,(q,v)=>add(fringe(q,.961+v*.13),scale(upper,.6)))
    }
    for(const f of [.81,.867,.918]){
      m.tube([at(elbow,wrist,f),at(elbow,wrist,f+.026)],[11.1,11.2],gold)
    }
    const base=add(wrist,scale(fingers,25))
    m.tube([wrist,at(wrist,base,.45),at(wrist,base,.88),base],[8.3,10.7,11.6,10.6],palm,18,.65)
    const open=.43+.56*timed(t,4.76,5.91)+.22*sin(t*4.8)*(1-timed(t,4.5,5.2))
    for(let i=0;i<4;i++){
      const h=1.5-i,len=[23,26.6,22.7,18.6][i]
      const knuckle=add(base,scale(band,h*5.05))
      const a=hand+h*13*open+4.3*cos(7*t+i)
      const joint=add(knuckle,scale(dir(a,yaw+roll),len*.58))
      const tip=add(joint,scale(dir(a+18-11*open,yaw+roll+19*(1-open)),len*.42))
      m.tube([knuckle,joint,tip],[2.74,2.27,1.61],palm,9)
      m.ell(tip,1.89,1.97,1.87,skin,8)
    }
    const thumb=add(at(wrist,base,.43),scale(band,8))
    const joint=add(thumb,scale(dir(hand+59*open,yaw+roll+35),13.7))
    m.tube([thumb,joint,add(joint,scale(dir(hand+40*open,yaw+roll+21),12.6))],[4.7,4,2.57],skin,10)
  }
}
function footwork(m:Atelier,t:number,d:Dancer){
  for(const s of [-1,1]){
    const {lifted,angle,body}=d,axis=angle+s*(s===1?.61:.14)
    const move=s===1,raise=move?lifted*(79+16*sin(t*4.6)):0
    const toe=rotate([move?102+31*lifted:0,foot-raise,move?-18-47*lifted:0],angle)
    const shoe=(x:number,y:number,z:number):P=>add(toe,rotate([x,y+z*lifted*(move?.81:.31),z],axis))
    const ankle=shoe(0,-36,-34)
    const knee=add(rotate([move?91+22*lifted:1,637-raise*.37,18+raise*.33],angle),[0,0,0])
    const hip=body(s*35,468,2)
    m.tube([hip,at(hip,knee,.47),knee,at(knee,ankle,.29),at(knee,ankle,.55),at(knee,ankle,.8),ankle],[30,29,20,23,19,13.1,10.6],skin,22)
    m.tube([shoe(0,-6,14),shoe(0,-8,6),shoe(0,-9,-7),shoe(0,-17,-26),shoe(0,-22,-41),shoe(0,-20,-50)],
      [5,11,13,12,12.1,6.9],red,18,.76)
    m.tube([shoe(0,-19,-42),shoe(0,-2,-44)],[5.3,2.86],wine)
    m.tube([shoe(0,-30,-35),shoe(0,-34,-35)],[12,12],gold)
    m.tube([shoe(0,-17,-23),shoe(0,-21,-40),shoe(0,-29,-41)],[12.6,13,11.5],satin,18)
    m.cord([shoe(-9,-13,-8),shoe(0,-19,-13),shoe(9,-13,-8)],1.62,gold)
  }
}
function skirt(m:Atelier,t:number,d:Dancer){
  const {angle,flare,rise,pelvis,spin}=d
  const start=407+rise
  const settle=timed(t,4.18,4.94)*exp(-max(0,t-4.74)*2.95)
  const edge=(a:number,f:number,layer:number,frill:number):P=>{
    const u=a*tau
    const drag=spin*(.06+.481*f*f)+settle*.395*f
    const theta=u+angle-drag
    const wave=sin(9*u+f*3.47+1.41*sin(2*u+.74*t))+.42*sin(16*u-2.61*f+sin(1.86*t))+.33*sin(6*u+.89*f)
    const sway=sin(3*u+2.18*f-3.41*t)+.78*cos(5*u+3.6*t+2*f)
    const flutter=sin(17*u+2*layer+2.88*frill+.54*sin(3*u-2.18*t))+
      .72*sin(25*u-.61*layer-3.12*frill+.41*cos(4*u+2.19*t))+.37*sin(37*u+layer+frill*4)
    const exposed=layer>=0
    const amp=exposed?frill*frill*(.62+.51*f):0
    const flounce=exposed?3+(8+8*f)*frill+amp*(10.2*flutter+7.2):0
    const fold=wave*(5+16*f)+flounce+(.3+.7*f)*flare*sway*11
    const r0=46+161*(.62*f+.38*f*f)
    const r1=47+388*f
    const radius=mix(r0,r1,flare)+fold*(.86-.47*flare)+
      7.41*sin(4*u-1.71*t)*f*flare+4.1*amp*sin(35*u+f*6.1)
    const y=start+f*mix(351,176,flare)-fold*(.12+.683*flare)+f*(12*sway*flare+6.2*sin(12*u+3*f+2*t))+
      3.32*amp*flutter+settle*18*sin(5*u+13*t)*f
    const shift=settle*36*sin(7*t)*f+spin*10*sin(3*t)*f
    return [pelvis[0]+radius*sin(theta)+shift,y,pelvis[2]+radius*cos(theta)]
  }
  const n=422
  m.mesh(n,21,satin,(q,v)=>edge(q,.979*v,-1,0),(_,v)=>.66+.21*v)
  for(let k=0;k<5;k++){
    const first=k*.179+.014,last=first+.27+(k===4?0:.006)
    const band=(q:number,v:number)=>edge(q,mix(first,last,v),k,v)
    const lightAt=(q:number,v:number)=>.47+.59*ease(v*1.54)+.084*cos(q*tau*16)
    m.mesh(n,16,[wine,red,red,scarlet,red][k],band,lightAt)
    for(const [a,b] of [[.893,.912],[.965,1.009]]){
      m.mesh(n,2,a>.94?gold:light,(q,v)=>{
        const p=band(q,mix(a,b,v))
        const arm=q*tau+angle-.5*spin*last*last
        return [p[0]+sin(arm)*1.45,p[1]-1.4*flare,p[2]+cos(arm)*1.45]
      })
    }
  }
}
function woman(m:Atelier,c:Ctx,t:number){
  const d=choreography(t)
  m.clear();footwork(m,t,d);skirt(m,t,d);bodice(m,d);arms(m,t,d);face(m,t,d);m.resolve(c)
}
function rosePetal(c:Ctx,x:number,y:number,size:number,angle:number,tilt:number,id:number){
  c.save();c.translate(x,y);c.rotate(angle);c.scale(size,size*tilt)
  const red=id%3===0?["#a71929","#e33d39","#ff8b6b"]:id%3===1?["#720b27","#c31432","#ff694f"]:["#9b0f28","#d92834","#fa8062"]
  path(c,"M-8 -2 Q-7 -8 -3 -7 L1 -5 Q7 -8 10 -3 Q12 4 2 8 Q-6 7 -8 -2 Z",linear(c,5,6,-5,-7,...red))
  path(c,"M-7 -3 Q1 5 8 -3",null,"#68142680",1.04)
  c.restore()
}
function petals(c:Ctx,t:number,front:boolean){
  const rnd=seed(6129)
  for(let i=0;i<162;i++){
    const launch=1.31+2.33*rnd(),fall=min(5.95,launch+1.45+rnd()*2.84)
    const f=sat((t-launch)/(fall-launch)),q=ease(f)
    const progress=.64*f+.36*q
    const a=tau*(rnd()+(1.11+1.16*rnd())*(progress+.089*sin(f*PI)))
    const radius=223+188*rnd()+sin(PI*f)*162+f*(152+228*rnd())
    const h=(368+487*rnd())*(.86+.16*sin(PI*1.67*f))
    const z=cos(a)*radius
    const x=960+radius*sin(a)+43*f
    const y=foot+.215*z-sin(PI*f)*h+sin(a*3)*25*sin(PI*f)
    const size=(.48+rnd()*.94)*(1+z*.00058)
    const angle=i*.828+sin(f*PI)*sin(a)*5,tilt=.24+.83*abs(sin(i*3+f*26))
    if((z>=0)!==front)continue
    const lifted=ease(11*sin(f*PI))
    if(lifted<1){
      oval(c,x,y+3,12*size,2.8*size,rgba(74,20,18,.22*(1-lifted)))
    }
    c.globalAlpha=.93-.5*ease((149-abs(x-960))/75)*ease((207-abs(y-228))/89)*lifted
    rosePetal(c,x,y,size,mix(sin(i)*.16,angle,lifted),mix(.32,tilt,lifted),i)
  }
  c.globalAlpha=1
}
function courtyard(w:number,h:number){
  const background=arcade(w,h),stone=tiles(w,h)
  const city=background.getImageData(0,0,w,h).data
  const paving=stone.getImageData(0,0,w,h).data
  const sx=1920/w,sy=1080/h
  const xs=new Float32Array(w*4)
  for(let i=0;i<w;i++){
    const x=i*sx
    xs[4*i]=pavement(x)
    xs[4*i+1]=sin(x*.021)
    xs[4*i+2]=cos(x*.037)
    xs[4*i+3]=sin(x*.052)
  }
  return function compose(t:number,c:Ctx,dancer:Ctx){
    const film=c.createImageData(w,h)
    film.data.set(city)
    const a=film.data,r=dancer.getImageData(0,0,w,h).data
    const pose=choreography(t)
    const impact=[1.45,2.18,2.97,3.72,4.46,4.89]
    const ripples=new Float32Array(2081)
    for(const start of impact){
      const phase=t-start
      if(phase<0||phase>2.3)continue
      const radius=413*phase
      for(let j=max(0,floor(radius-172));j<min(2081,ceil(radius+89));j++){
        const dist=j-radius
        ripples[j]+=cos(dist*.151)*exp(-(((dist+12)/54)**2))*ease(phase*9)*ease((2.3-phase)*.64)
      }
    }
    const castRadius=235+185*pose.flare
    for(let j=floor(610/sy);j<h;j++){
      const y=j*sy
      const Q=sin(.162*y+2.1*t),T=sin(.322*y-3.42*t)
      const edge=cos(.672*y-4.8*t)
      for(let i=0;i<w;i++){
        const k=(j*w+i)*4,x=i*sx,dx=x-960,base=xs[4*i]
        if(y<base)continue
        const radius=sqrt(dx*dx+((y-foot)*4.63)**2)
        const ring=ripples[floor(radius)]||0
        const wave=Q*xs[4*i+1]+T*xs[4*i+2]+edge*xs[4*i+3]
        const dy=(y-base)*.0034
        const flow=wave*dy+sin(x*.028-y*.61+t*2.44)*.28
        const deflection=flow*4.7+ring*22
        const refY=floor(max(0,min(h-1,(base-(y-base)*.89+deflection)/sy)))
        const refX=floor(max(0,min(w-1,i+(flow*2+ring*6*dx/max(1,radius))/sx)))
        const source=(refY*w+refX)*4
        const shade=exp(-(((dx-82)/castRadius)**2)-(((y-foot+19)/(61+34*pose.flare))**2))
        const shadow=1-.57*shade-.21*exp(-(((dx-17)/104)**2)-(((y-foot)/27)**2))
        const caustic=14*max(0,flow-.48)+67*max(0,ring)-29*max(0,-ring)
        const transparency=.47+.072*flow+.148*sat((y-841)/320)
        for(let n=0;n<3;n++){
          a[k+n]=mix(paving[k+n],city[source+n],transparency)*shadow+caustic+3+n*3
        }
        if(y>=foot-19&&abs(dx)<541){
          const ey=floor(max(0,min(h-1,(foot-(y-foot)*1.47+deflection*1.37)/sy)))
          const ex=floor(max(0,min(w-1,i+(5*flow+ring*13*dx/max(1,radius))/sx)))
          const q=4*(ey*w+ex),alpha=.79*r[q+3]/255
          if(alpha>0)for(let n=0;n<3;n++)a[k+n]=mix(a[k+n],r[q+n]*.81+12+n*4,alpha)+.43*caustic
        }
      }
    }
    c.save();c.resetTransform();c.putImageData(film,0,0);c.restore()
  }
}
export default function court(w:number,h:number){
  const m=new Atelier(w),c=layer(w,h),dancer=layer(w,h)
  const compose=courtyard(w,h)
  return function paint(t:number,rgb:Uint8Array){
    dancer.clearRect(0,0,1920,1080)
    woman(m,dancer,t)
    compose(t,c,dancer)
    petals(c,t,false)
    c.drawImage(dancer.canvas,0,0,1920,1080)
    petals(c,t,true)
    const rnd=seed(5788)
    for(let i=0;i<204;i++){
      const x=1920*fract(rnd()+.009*t),y=727*fract(rnd()-.017*t)
      const a=sin(i+2*t)**2
      oval(c,x,y,.69+rnd()*1.38,.76+rnd()*1.64,rgba(255,246,205,.69*a))
    }
    const a=c.getImageData(0,0,w,h).data
    for(let j=0,k=0,q=0;j<h;j++)for(let i=0;i<w;i++,q+=4){
      const light=1.023-.57*(i/w-.49)**2-.31*(j/h-.51)**2
      const grain=4*hash(i+j*4368)
      rgb[k++]=min(255,a[q]*light+grain);rgb[k++]=min(255,a[q+1]*light+grain);rgb[k++]=min(255,a[q+2]*light+grain)
    }
  }
}
