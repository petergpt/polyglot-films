'use strict'
// The dancer is a lit triangular surface, including hands, face, layered
// ruffles and the articulated shoes. Architecture and water use Canvas and
// a pixel compositor. Positive Z comes out of the image towards the camera.
const {sin,cos,PI,abs,hypot,max,min,sqrt,floor,exp,atan2,tau,clamp,smooth,mix,fract,wrap,rng,hash,noise,gauss,byte}=require('./math')
const {start,rgb,grad,radial,rect,oval,ink,draw,line,spline,curve,halo,createCanvas}=require('./art')

const plus=(p,q)=>[p[0]+q[0],p[1]+q[1],p[2]+q[2]]
const sub=(p,q)=>[p[0]-q[0],p[1]-q[1],p[2]-q[2]]
const move=(p,r)=>[p[0]*r,p[1]*r,p[2]*r]
const delta=(p,q,u)=>[mix(p[0],q[0],u),mix(p[1],q[1],u),mix(p[2],q[2],u)]
function cross(p,q){return [p[1]*q[2]-p[2]*q[1],p[2]*q[0]-p[0]*q[2],p[0]*q[1]-p[1]*q[0]]}
function unit(p){
    let r=1/(sqrt(p[0]*p[0]+p[1]*p[1]+p[2]*p[2])||1)
    return [p[0]*r,p[1]*r,p[2]*r]
}
function spin(p,a){return [p[0]*cos(a)+p[2]*sin(a),p[1],p[2]*cos(a)-p[0]*sin(a)]}
function cant(p,a){return [p[0]*cos(a)-p[1]*sin(a),p[1]*cos(a)+p[0]*sin(a),p[2]]}
function around(p,origin,a){return plus(origin,spin(sub(p,origin),a))}
const scarlet=[188,11,28,1], crimson=[142,4,20,1], deep=[96,5,22,1], silk=[223,19,33,1]
const hair=[35,17,21,2],skin=[223,143,98,3], cream=[255,223,156,3],gold=[252,178,52,4],lip=[166,39,43,3],ruby=[164,4,30,4]
const steel=[30,16,26,2],sole=[66,14,23,2]
function lights(mat,N,P){
    const [x,y,z]=P
    let [nx,ny,nz]=N
    if(nz<-.056){nx=-nx;ny=-ny;nz=-nz}
    let diffuse=clamp(-nx*.704-ny*.55+nz*.455)
    const soft=clamp(.58+diffuse*.41-.06*ny-.15*nx)
    const rim=clamp(-nx*.88-ny*.35-nz*.13)
    const h=clamp(-.448*nx-.338*ny+.829*nz)
    let power=1,glaze=0
    switch(mat[3]){
        case 1: power=.56+diffuse*.54-.158*nx;glaze=41*h**14+39*rim**3;break
        case 2: power=.49+diffuse*.71;glaze=39*h**11+63*rim**4;break
        case 3: power=soft+.085;glaze=13*h**9+32*rim**3;break
        case 4: power=.58+diffuse*.72;glaze=204*h**18+101*rim**5+73*abs(nz)**16;break
    }
    return [mat[0]*power+glaze,mat[1]*(power-.06)+glaze*.81,mat[2]*(power-.02)+glaze*.76+5]
}
class Stage{
    constructor(w,h){
        this.sx=w/1920;this.sy=h/1080;this.w=w;this.h=h
        this.depth=new Float32Array(w*h).fill(-1e5)
        this.img=createCanvas(w,h)
        this.ctx=this.img.getContext('2d');this.pic=this.ctx.createImageData(w,h);this.out=this.pic.data
    }
    triangle(a,b,c){
        const x0=a[0],y0=a[1],ux=b[0]-x0,uy=b[1]-y0,vx=c[0]-x0,vy=c[1]-y0
        const D=ux*vy-uy*vx
        if(abs(D)<1e-5)return
        const left=max(0,Math.ceil(min(x0,b[0],c[0]))),right=min(this.w-1,floor(max(x0,b[0],c[0])))
        const top=max(0,Math.ceil(min(y0,b[1],c[1]))),bot=min(this.h-1,floor(max(y0,b[1],c[1])))
        const du=vy/D,dv=-uy/D
        let z=this.depth,img=this.out
        for(let y=top;y<=bot;y++){
            let u=((left-x0)*vy-(y-y0)*vx)/D,v=((y-y0)*ux-(left-x0)*uy)/D, k=y*this.w+left
            for(let x=left;x<=right;x++,u+=du,v+=dv,k++){
                let w=1-u-v
                if(w<-.00001||u<-.00001||v<-.00001)continue
                let d=a[2]*w+b[2]*u+c[2]*v
                if(d<=z[k])continue
                z[k]=d
                let p=4*k
                img[p]=w*a[3]+u*b[3]+v*c[3]
                img[p+1]=w*a[4]+u*b[4]+v*c[4]
                img[p+2]=w*a[5]+u*b[5]+v*c[5]
                img[p+3]=255
            }
        }
    }
    mesh(n,m,map,material,closed=true){
        const rows=[]
        let prev
        for(let j=0;j<=m;j++){
            let row=[]
            for(let i=0;i<=n;i++)row.push(map(i/n,j/m))
            rows.push(row)
        }
        for(let j=0;j<=m;j++){
            let row=[],cur=rows[j],next=rows[min(j+1,m)],last=rows[max(j-1,0)]
            for(let i=0;i<=n;i++){
                const p=cur[i],du=sub(cur[i<n?i+1:closed?1:n],cur[i?i-1:closed?n-1:0]),dv=sub(next[i],last[i])
                const norm=unit(cross(du,dv))
                const mat=typeof material==='function'?material(i/n,j/m,p):material
                const rgb=lights(mat,norm,p),f=2090/(2090-p[2])
                const q=[(960+f*p[0])*this.sx,(426+(p[1]-426)*f)*this.sy,p[2],...rgb]
                row.push(q)
                if(i&&j){
                    this.triangle(prev[i-1],prev[i],q)
                    this.triangle(prev[i-1],q,row[i-1])
                }
            }
            prev=row
        }
    }
    orb(center,w,h,d,mat,ang=0,n=20){
        this.mesh(n,max(6,n>>1),(u,v)=>{
            let phi=.00001+(PI-.00002)*v,s=sin(phi)
            return plus(center,spin([w*sin(tau*u)*s,-h*cos(phi),d*cos(tau*u)*s],ang))
        },mat)
    }
    tube(path,radius,mat,n=13,m=10){
        let rings=[]
        for(let j=0;j<=m;j++){
            let f=j/m,pt=path(f),axis=unit(sub(path(clamp(f+.006)),path(clamp(f-.006))))
            let v=unit(cross(axis,abs(axis[2])<.87?[0,0,1]:[0,1,0]))
            if(j>0)v=unit(cross(rings[j-1][2],axis))
            let w=unit(cross(axis,v))
            rings.push([pt,v,w,typeof radius==='function'?radius(f):radius])
        }
        this.mesh(n,m,(a,f)=>{
            let [p,v,w,r]=rings[Math.round(f*m)]
            const dy=Array.isArray(r)?r[1]:r,dx=Array.isArray(r)?r[0]:r
            return plus(plus(p,move(v,dx*cos(a*tau))),move(w,dy*sin(a*tau)))
        },mat)
    }
    finish(){this.ctx.putImageData(this.pic,0,0);return this.img}
}
function ramp(t,a=.225){
    const z=clamp(t,0,3)
    if(z<a)return .5*z*z/a/(3-a)
    if(z>3-a)return 1-.5*(3-z)**2/a/(3-a)
    return (z-.5*a)/(3-a)
}
function pose(t){
    const q=ramp(t-1.5),theta=q*2*tau,sp=smooth(1.42,1.92,t)*smooth(4.65,4.11,t)
    const flare=smooth(1.50,2.43,t)*(1-smooth(4.28,5.74,t))
    const drift=smooth(1,1.76,t)*smooth(5.25,4.21,t)
    const fall=max(0,t-4.48)
    const high=13*smooth(1.18,1.66,t)*smooth(4.87,4.4,t)
    const rise=-high-3.4*sin(theta*2)*sp+2.5*sin(t*3)
    const hip=[(1-drift)*(-14+4*sin(t*2.23)),463+rise,0]
    const tilt=.041*sin(t*2.26)-.049*cos(theta)*sp-.091*smooth(4.62,5.83,t)
    const chest=theta+.08*sin(3*t)*drift
    const spot=theta+.42*sin(theta)*sp
    return {theta,sp,flare,drift,fall,rise,hip,tilt,chest,spot}
}
function skirt(S,t,p){
    const {theta,drift,sp,fall,flare,hip}=p
    const settle=sin(fall*9)*exp(-fall*2.66)
    const phi=theta-.71*sp-.37*settle
    // A circular warp transports the folds around the body. Farther from
    // the waist the hem falls behind the turn and oscillates after braking.
    function cloth(a,s,tier,ruff){
        const v=a*tau
        const local=v-phi+.43*s*sp+.071*sin(t*3.71-s*4)
        const swing=sin(local*5+s*3.28)+.35*cos(local*9-4.54*s)
        const fold=.67*sin(local*14+1.56*s)+.33*cos(local*27-2*s)+.33*sin(local*8)
        const crimp=sin(local*33+.9*tier+3*s)+.52*cos(local*24+.6*tier)
        const flareAngle=flare+.18*settle
        const base=54+34*s+135*s**1.78+225*s**1.18*flareAngle
        const r=base+(5+22*s)*fold+9*flare*swing*s+ruff*(31+12*crimp+10*fold)
        const drop=318-166*flareAngle
        const y=hip[1]-9+s*drop+13*sin(PI*s)*(1-flare)
              +s*((6+26*flare)*swing+(3+11*flare)*fold)+s*flare*37*sin(v+.92*theta+.7)
              -ruff*(7+22*flare+7*crimp)+17*settle*s
        return [hip[0]+r*sin(v),y,r*cos(v)]
    }
    S.mesh(236,25,(u,v)=>cloth(u,v,-1,0),deep)
    for(let k=0;k<5;k++){
        const start=.008+k*.186
        const pos=(u,v)=>cloth(u,start+.244*v,k,(.14+.86*v**1.3)*(.74+.26*sin(PI*v)))
        S.mesh(284,11,pos,(u,v)=>{
            const edge=smooth(.0,.24,v)
            const f=.61+.24*edge+.12*v+.084*cos((u*tau-phi)*15)
            return [201*f,9+6*f,25+5*f,1]
        })
        for(let [a,b] of [[.965,1.001],[.901,.912]]){
            S.mesh(284,2,(u,v)=>{
                let p=pos(u,mix(a,b,v))
                p[0]+=1.54*sin(tau*u);p[2]+=1.54*cos(tau*u);p[1]-=1.04
                return p
            },gold)
        }
    }
}
function feet(S,t,p){
    const {theta,drift,hip,sp}=p
    for(let side of [-1,1]){
        const pivot=side>0
        const turn=theta+.17*side
        const anchor=pivot?[0,850,0]:spin([-76+35*drift,850-57*drift,-17-19*drift],theta)
        const ankle=plus(anchor,spin([0,-46-8*drift,-31+22*drift],turn))
        const knee=plus([hip[0],671-25*drift,0],spin([side*(29+10*drift),0,pivot?9:46],theta))
        const start=plus(hip,spin([side*34,17,0],theta))
        S.tube(v=>spline([start,delta(start,knee,.51),knee,delta(knee,ankle,.39),ankle],v),
            v=>mix(12,32,1-v)+5*gauss((v-.68)*10)-3*gauss((v-.51)*13),skin,18,28)
        const base=plus(anchor,spin([0,-6,-12],turn))
        S.orb(base,15,7,26,sole,turn,19)
        const top=plus(anchor,spin([0,-15,-5],turn))
        S.tube(v=>delta(top,ankle,v),v=>15-1.6*v,crimson,19,8)
        S.orb(top,15,10,27,scarlet,turn)
        S.orb(ankle,14,11,14,crimson,turn)
        const heel=plus(anchor,spin([0,0,-42],turn))
        S.tube(v=>delta(heel,ankle,v),v=>4+6*v,deep,12,6)
        S.orb(ankle,14,4,16,gold)
    }
}
function bodice(S,t,p){
    let {hip,chest,rise,tilt}=p
    const P=([x,y,z])=>plus(hip,spin(cant([x,y-463,z],tilt),chest))
    const profile=[[14,265,15],[16,286,17],[22,295,23],[63,305,32],[72,320,36],[67,341,43],
        [63,357,48],[58,374,42],[52,400,37],[47,421,35],[48,440,36],[57,459,39],[66,489,46]]
    const at=(u,v,r=0)=>{
        let [w,y,d]=spline(profile,v),a=u*tau
        return P([(w+r)*sin(a),y,(d+r)*cos(a)+5*gauss((v-.49)*11)])
    }
    S.mesh(73,47,(a,b)=>at(a,b),skin)
    function neckline(u){
        return .405+.021*cos(2*tau*u)+.027*cos(4*tau*u)
    }
    S.mesh(111,37,(a,b)=>at(a,mix(neckline(a),1,b),2),(a,b)=>{
        let z=3.4*cos(tau*a*13)
        return [157+30*(1-b)+z,8+3*(1-b),23+z,1]
    })
    for(let n of [0,.36,.72]){
        S.mesh(137,5,(u,v)=>{
            const pt=at(u,neckline(u)-.053+.061*n+.068*v,3+6*v+3*cos(19*u*tau)*v)
            pt[1]+=1.85*sin(19*tau*u)
            return pt
        },n===0?silk:scarlet)
    }
    S.mesh(149,2,(u,v)=>{
        const pt=at(u,neckline(u)-.053+.061*.72+.068-.008*v,10.5+3*cos(19*u*tau))
        pt[1]+=1.85*sin(19*tau*u)
        return pt
    },gold)
    for(let j=0;j<10;j++){
        S.mesh(2,21,(u,v)=>at((j+(u-.5)*.052)/10,.526+.339*v,2.88),j%2?crimson:gold,false)
    }
    S.mesh(106,7,(u,v)=>at(u,.815+.055*v,6),gold)
    for(let j=0;j<25;j++){
        let z=at(j/25,.854,7.6)
        S.orb(z,3.1,4,3.1,j%2?ruby:gold,0,10)
    }
    S.tube(v=>at(v,.137+.15*max(0,cos(v*tau)),2.5),1.7,gold,9,52)
    const pendent=at(0,.286,5)
    S.orb(pendent,5,7,3,gold)
    S.orb(plus(pendent,spin([0,0,3],chest)),2,4,2,ruby)
    return P
}
function head(S,t,p,P){
    const {spot,sp,tilt}=p
    const center=P([0,226,0])
    const chin=.073*cos(t*1.5)+.04*sp
    const face=([x,y,z])=>plus(center,spin(cant([x,y*cos(chin)-z*sin(chin),z*cos(chin)+y*sin(chin)],tilt+.046*sin(2.2*t)),spot))
    const brow=[[.01,-49,1],[24,-40,22],[34,-23,33],[35,-4,36],[34,8,35],
       [31,18,33],[24,29,29],[14,40,24],[.2,45,19]]
    const coord=(u,v)=>{
        const [w,y,d]=spline(brow,v)
        const x=w*sin(u*tau)
        const front=max(0,cos(u*tau))
        let z=d*cos(tau*u)+10.8*gauss(x/5.5)*gauss((y-14)/11)*front+9*smooth(12,45,y)
        return [x,y,z]
    }
    S.mesh(126,94,(u,v)=>face(coord(u,v)),(u,v)=>{
        const [x,y,z]=coord(u,v),a=abs(x)
        if(z<2)return skin
        let f=1-.19*gauss((a-12)/11)*gauss((y-2)/6)-.09*gauss(x/4)*gauss((y-21)/2)
        let blush=gauss((a-18)/8)*gauss((y-16)/6)
        return [221*f+19*blush,142*f-13*blush,94*f-5*blush,3]
    })
    const lin=(pts,r,mat,n=12)=>S.tube(v=>face(spline(pts,v)),r,mat,9,n)
    // Sleeved eyelids, arched brows and the turning silhouette of the jaw.
    for(let sign of [-1,1]){
        const blink=gauss((t-.88)/.045)+gauss((t-4.78)/.049)
        const X=sign*13.6
        S.orb(face([X,5,32.8]),6.65,2.3*(1-.91*blink),2.35,[250,210,145,3],spot+sign*.31,18)
        S.orb(face([X,5.2,34.62]),2.1,2.4*(1-.92*blink),1.18,hair,spot,15)
        lin([[6.7*sign,5.3,35.6],[12*sign,3.1+blink*2.2,35],[18*sign,3.3+blink*2.3,31.6],[24*sign,2.6+blink*2.2,27]],
            a=>.5+.8*sin(a*PI),hair)
        lin([[6*sign,-2,35.9],[15*sign,-5,33.4],[22*sign,-4,29.2],[26*sign,-1.8,25]],v=>.25+1.52*sin(PI*(v*.84+.14)),hair)
        S.orb(face([4*sign,18,39.1]),2.2,.88,1.8,[143,72,46,3],spot,10)
        S.orb(face([34*sign,8,0]),5.7,9,5,skin,spot)
        S.orb(face([39*sign,13,1]),3.7,4.2,3.7,gold,spot)
        const ring=v=>face([sign*40+2*sin(t*5+sign)+5*cos(v*tau),22+9*sin(v*tau),2+4*p.sp*cos(t*6.8)])
        S.tube(ring,1.45,gold,9,26)
        S.orb(ring(.25),3.5,5,3.5,ruby,spot)
    }
    lin([[-10,24,34.8],[-4,24.4,37.6],[0,25,38.4],[5,24.4,37.6],[10,24,34.8]],v=>.22+1.75*sin(v*PI),lip)
    lin([[-9,24,34.8],[0,27.3,37.25],[9,24,34.8]],v=>.1+1.68*sin(v*PI),[192,44,53,3])
    lin([[-8,24,35.8],[0,25.8,38.6],[8,24,35.8]],.47,[83,22,23,3])
    // Dark swept hair wraps the back of the skull and carries a low bun.
    S.mesh(96,33,(u,v)=>{
        const a=tau*u
        const phi=.001+v*(1.73-.73*cos(a)+.047*cos(6*a))
        const f=sin(phi),r=1+.025*cos(17*a+5*v)
        return face([39*r*f*sin(a),-53*cos(phi)-2,44*r*f*cos(a)-3])
    },(u,v)=>[27+5*sin(35*u*tau+5*v),13,17,2])
    S.orb(face([0,-13,-13]),36,37,35,hair,spot,40)
    S.orb(face([0,4,-42]),28,28,29,hair,spot,33)
    for(let k=0;k<8;k++){
        let a=k*PI/4
        S.orb(face([18*sin(a),18*cos(a)+5,-57]),9,11,13,hair,spot,16)
    }
    // A comb of paired roses on one side breaks the symmetry during turns.
    for(let j=0;j<2;j++)for(let k=0;k<12;k++){
        let u=k/11,a=k*2.4
        const x=-34-4*j,y=-14+16*j,z=-20+12*j
        S.orb(face([x-7*u,y+10*cos(a)*u,z+9*sin(a)*u]),4,4.8,5,[151+73*u,6,21,1],spot,11)
    }
}
function arms(S,t,p,P){
    const up=smooth(.06,1.51,t), gather=smooth(1.57,2.28,t)*smooth(4.4,3.42,t)
    const end=smooth(4.08,5.71,t)
    const elbowSwing=sin((t-1.5)*tau/2)*p.sp
    for(let dir of [-1,1]){
        const high=dir>0
        let a=mix(high?.65:.42,high?2.56:1.81,up)
        let b=mix(high?-.22:.25,high?3.23:2.22,up)
        a=mix(a,2.59+dir*.18*elbowSwing,gather)
        b=mix(b,3.61+dir*.20*elbowSwing,gather)
        a=mix(a,high?1.53:.89,end)
        b=mix(b,high?1.96:1.34,end)
        const ca=.16+.13*dir*sin(t*2.4)+.09*p.sp
        const cb=.31+.27*dir*cos(t*1.6)
        const axis=(angle,phi)=>spin([dir*sin(angle)*cos(phi),cos(angle)*cos(phi),sin(phi)],p.chest)
        const shoulder=P([dir*68,318,0])
        const elbow=plus(shoulder,move(axis(a,ca),123))
        const wrist=plus(elbow,move(axis(b,cb),107))
        const hand=b+.21+.31*sin(t*3+dir)+.37*end
        const down=axis(hand,cb-.14),across=axis(hand+PI*.5,0)
        const palm=plus(wrist,move(down,23))
        const fingers=smooth(4.36,5.86,t)
        S.orb(shoulder,19,19,20,skin)
        const path=[shoulder,delta(shoulder,elbow,.36),delta(shoulder,elbow,.81),elbow,delta(elbow,wrist,.21),delta(elbow,wrist,.62),wrist]
        S.tube(f=>spline(path,f),f=>mix(17.2,7.85,f)+2.6*gauss((f-.18)*6)+1.16*gauss((f-.65)*9),skin,24,31)
        S.orb(wrist,8.2,8.2,8.2,skin)
        S.tube(f=>delta(wrist,palm,f),f=>[8+3.6*sin(PI*f*.81),6.8+1.4*sin(PI*f)],skin,17,9)
        S.orb(palm,9.7,9.6,7.4,skin)
        for(let j=0;j<4;j++){
            let s=j-1.55
            const base=plus(palm,move(across,4.5*s))
            const d=axis(hand+s*(.09+.227*fingers)+.076*cos(4.7*t+j*.6),cb-.19)
            const tip=plus(base,move(d,[20,24,25,23][j]))
            const mid=plus(delta(base,tip,.54),move(across,1.47))
            S.tube(v=>spline([base,mid,tip],v),v=>2.78-1.47*v,skin,9,9)
            S.orb(tip,1.47,1.47,1.47,skin,0,8)
        }
        const thumb=plus(palm,move(across,13+5*fingers))
        S.tube(v=>delta(delta(wrist,palm,.53),thumb,v),f=>4.1-1.9*f,skin,10,8)
        for(let j of [.80,.855,.922])S.tube(v=>delta(elbow,wrist,j+v*.039),10.9,j===.855?ruby:gold,18,2)
        // The shoulder ruffle follows the humerus.
        const ax=unit(sub(elbow,shoulder)), one=unit(cross(ax,[0,0,1])),two=cross(ax,one)
        function sleeve(u,v){
            const center=delta(shoulder,elbow,.01+.244*v)
            const r=20+7*v+3.7*cos(11*tau*u)*v
            return plus(plus(center,move(one,r*sin(tau*u))),move(two,r*cos(tau*u)))
        }
        S.mesh(86,10,sleeve,(u,v)=>v>.91?gold:scarlet)
    }
}
function person(w,h,t){
    const s=max(1.37,1790/w)
    const S=new Stage(Math.round(w*s),Math.round(h*s)),p=pose(t)
    feet(S,t,p)
    skirt(S,t,p)
    const P=bodice(S,t,p)
    arms(S,t,p,P)
    head(S,t,p,P)
    return S.finish()
}

// The loggias are drawn from the garden forward. Each successive plane of
// stone has a different ground line shared with its image in the water.
function arch(g,x,y,r,opacity=1){
    g.save();g.globalAlpha*=opacity
    g.translate(x,y);g.scale(r/300,r/300)
    const span=365
    // Spandrel surrounding the opening.
    draw(g,[[-span,15],[-span,-658],[span,-658],[span,15],[300,15],
      [300,-164,166,-300,0,-300],[-166,-300,-300,-164,-300,15]],
      grad(g,0,-390,0,11,'#c07546','#ffd694','#ecc180'))
    const at=(a,w)=>[w*cos(a),w*sin(a)]
    const band=(a,b,w,z,c)=>{
        let pts=[]
        for(let i=0;i<=7;i++)pts.push(at(mix(a,b,i/7),w))
        for(let i=7;i>=0;i--)pts.push(at(mix(a,b,i/7),z))
        draw(g,pts,c,c,.68,true)
    }
    for(let i=0;i<31;i++){
        const a=PI+PI*i/31,b=PI+PI*(i+1)/31
        const l=.28+.62*(.5-.5*cos((a-PI)*1.3))
        const tile=i%2?rgb(161-41*l,62-25*l,44-15*l):rgb(252-13*l,227-43*l,181-45*l)
        band(a,b,297,355,tile)
        band(a,b,355,362,'#844331')
        band(a,b,362,366,'#f7cc86')
        band(a,b,288,297,'#844333')
        band(a,b,280,288,'#5a342c')
        band(a,b,278,281,'#df9758')
        band(a,b,270,278,'#bb764c')
        band(a,b,264,270,'#703a2d')
        if(i%2===0)oval(g,...at((a+b)*.5,324),3.1,3.1,'#ffe8ac')
    }
    // Recessed mosaic panels and small ceramic stars.
    for(let dir of [-1,1]){
        const cx=dir*282,cy=-290
        oval(g,cx,cy,35,35,'#703c2a')
        oval(g,cx,cy,32,32,'#ebaa5f')
        oval(g,cx,cy,26,26,'#27585d')
        for(let i=0;i<12;i++){
            const a=PI*i/6
            draw(g,[[cx,cy],[cx+7*cos(a-.38),cy+7*sin(a-.38)],[cx+23*cos(a),cy+23*sin(a)],[cx+7*cos(a+.38),cy+7*sin(a+.38)]],
                '#f5b468')
        }
        for(let i=0;i<4;i++)line(g,dir*206,-358-5*i,dir*364,-358-5*i,i%2?'#6a4c3e':'#f8d08e',2)
    }
    g.restore()
}
function column(g,x,y,w,base){
    g.save();g.translate(x,0)
    const cap=w*1.16
    rect(g,-w*.68,y,w*1.36,base-y,grad(g,-w*.68,0,w*.68,0,'#b67451','#f9d396','#fff0c1','#eab775','#a76740','#66322b'))
    for(let i=0;i<9;i++){
        let x=-w*.58+i*w*.145
        rect(g,x,y+21,1.5,base-y-54,'rgba(127,67,46,.19)')
    }
    for(let z of [y,base-.83*w]){
        rect(g,-cap,z,2*cap,w*.82,grad(g,-cap,z,cap,z,'#743d30','#ecac63','#ce935c','#693831'))
        for(let i=0;i<5;i++){
            let k=i%2===0?1:.95
            rect(g,-cap*k,z+i*.183*w,cap*2*k,w*.07,i%2===0?'#743b2b':'#ffe0a3')
        }
        for(let j=0;j<9;j++){
            oval(g,-cap*.89+j*cap*.22,z+w*.31,w*.065,w*.083,'#f9d08e')
        }
    }
    rect(g,-w*1.32,y-.25*w,w*2.64,w*.27,'#62312c')
    rect(g,-w*1.34,base-w*.18,w*2.68,w*.18,'#7a452e')
    rect(g,-w*1.34,base-w*.24,w*2.68,w*.067,'#e4aa64')
    g.restore()
}
function garden(g){
    rect(g,0,0,1920,1080,grad(g,0,0,0,662,'#68b9ca','#c1e5d4','#fff2c6','#ffe39c'))
    const r=rng(4292)
    for(let j=0;j<3;j++){
        let pts=[[0,655]]
        for(let x=0;x<1959;x+=28)pts.push([x,455+j*38-67*noise(x*.006,j+33)-17*noise(x*.04,j+65)])
        pts.push([1950,653]);draw(g,pts,['#c7c293','#95a586','#6d926c'][j])
    }
    for(let j=0;j<34;j++){
        let x=r()*1900,h=53+r()*166,y=576
        if(abs(x-960)<139)continue
        draw(g,[[x-19,y],[x-22,y-h*.71,x,y-h],[x+20,y-h*.66,x+14,y]],
            grad(g,x-22,y,x+12,y,'#699464','#255e4b'))
    }
    rect(g,0,517,1920,116,grad(g,0,517,0,632,'#f6d692','#f4bf74','#923d2c'))
    for(let j=0;j<58;j++){
        let x=j*34
        draw(g,[[x,599],[x,552],[x+16,517,x+32,552],[x+32,599]],'#ad7454','#ffe19d',3)
        oval(g,x+16,563,6,6,'#458581')
    }
    for(let j=0;j<6;j++)rect(g,0,599+j*6,1920,6,j%2?'#5c443a':'#fad39b')
    // Alternating masonry recedes in three scales.
    for(let n=-2;n<=2;n++)arch(g,960+n*624,350,258)
    for(let n=-2;n<=1;n++)column(g,960+(n+.5)*624,350,55,635)
    for(let dir of [-1,1]){
        arch(g,960+dir*916,282,381)
        column(g,960+dir*495,277,86,677)
    }
    arch(g,960,205,846)
    for(let dir of [-1,1]){
        rect(g,dir<0?0:1810,0,111,205,grad(g,0,0,0,205,'#aa5b3a','#d98956'))
        column(g,960+dir*861,209,116,748)
        for(let k=0;k<2;k++){
            const x=960+dir*(603+97*k),y=692+21*k
            g.save();g.translate(x,y);g.scale(1+k*.39,1+k*.39)
            // Glazed planters, sprigs and wall roses.
            oval(g,7,1,44,6,'rgba(98,48,37,.48)')
            draw(g,[[-36,-55],[-29,-9,-20,1,0,0],[20,1,29,-9,36,-55]],grad(g,-37,0,36,0,'#155563','#74aba2','#28576b','#12344a'))
            rect(g,-38,-56,76,9,'#409891')
            line(g,-36,-42,34,-42,'#ecd184',4)
            for(let j=0;j<84;j++){
                const x=102*(r()-.5),y=-53-r()*97+abs(x)*.42
                oval(g,x,y,5+11*r(),3+r()*5,['#638445','#5f914b','#264c37','#487145'][j%4],r()*PI)
                if(j%6===0){
                    oval(g,x,y,7,6,'#a82b35')
                    oval(g,x-2,y-1,4,4,'#e3524c')
                }
            }
            g.restore()
        }
    }
    // Late light from the left falls diagonally across the stonework.
    for(let d of [-1,1]){
        const x=d<0?0:1530
        draw(g,[[x,0],[x+376,0],[x+375,301],[x+4,477]],'rgba(69,35,45,.16)')
    }
    draw(g,[[0,0],[677,0],[1582,657],[768,657]],grad(g,397,0,1463,600,'rgba(255,248,181,.18)','rgba(255,202,119,.015)'))
    rect(g,0,0,1920,747,grad(g,0,0,1920,100,'rgba(137,64,38,.18)','rgba(255,226,136,.08)','rgba(72,33,38,.21)'))
    halo(g,911,292,631,'rgba(255,243,179,.48)')
}
function floorY(x){return 636+113*clamp((abs(x-960)-295)/541)}
function pool(g,img,figure,t){
    let w=img.width,h=img.height
    const sx=1920/w,sy=1080/h
    const arch=img.data(),dress=figure.data(),data=g.getImageData(0,0,w,h)
    const out=data.data,theta=pose(t).theta
    for(let j=floor(630/sy);j<h;j++){
        let y=(j+.5)*sy
        const depth=(y-426)/424
        for(let i=0;i<w;i++){
            let x=(i+.5)*sx,ym=floorY(x)
            if(y<ym)continue
            const p=4*(i+w*j)
            const length=hypot(x-960,(y-850)*3.27)
            let rings=0
            for(let birth of [.14,1.49,2.96,4.56]){
                let dt=t-birth,r=length-383*dt
                if(dt>0&&dt<2.7)rings+=gauss(r/64)*sin(r*.095)*exp(-dt*.63)
            }
            let n=noise(x*.017+t*.67,y*.222+t*.95)-.5
            let a=noise(x*.007-t*.26,y*.071+t*.89)-.5
            const ix=clamp(floor((x+(n*17+a*13+rings*26)*depth)/sx),0,w-1)
            const iy=clamp(floor((2*ym-y+(n*43+a*55+rings*51)*depth)/sy),0,h-1)
            const b=4*(iy*w+ix)
            let X=(x-960)/depth+21,Y=1180/depth
            const u=fract(X/188),v=fract(Y/188)
            let c=((floor(X/188)+floor(Y/188))&1)
            const border=min(u,1-u,v,1-v)
            const star=max(abs(u-.5),abs(v-.5))<.105||abs(u-.5)+abs(v-.5)<.157
            const shade=clamp((X+Y*.66+89)/729)
            const band=smooth(1699,1761,X+1.14*Y)*smooth(2228,2121,X+1.14*Y)
            const stripe=smooth(-7,29,X+.89*Y)*smooth(399,327,X+.89*Y)
            let l=1-.27*shade-.21*band-.16*stripe
            let tr=c?[221,192,148]:[175,178,144]
            if(star)tr=[60,124,116]
            if(border<.014)tr=[100,116,106]
            if(border<.005)tr=[237,220,176]
            const reflection=clamp(.46+a*.08+n*.12)
            const bounce=gauss((x-842)/554)*28+16*n+9*a+38*rings
            let r=mix(tr[0]*l,arch[b],reflection)+bounce
            let green=mix(tr[1]*l,arch[b+1],reflection)+bounce
            let blue=mix(tr[2]*l,arch[b+2],reflection)+bounce+18
            if(y>846){
                const rain=(n*35+a*43+46*rings)*smooth(845,923,y)
                let k=4*(ix+w*clamp(floor((850-(y-850)*1.36+rain)/sy),0,h-1))
                let opacity=dress[k+3]/255*.63
                r=mix(r,dress[k],opacity);green=mix(green,dress[k+1],opacity);blue=mix(blue,dress[k+2],opacity)
            }
            let shadow=1-.32*gauss((x-1035)/226)*gauss((y-845)/31)-.18*gauss((x-1191)/268)*gauss((y-867)/53)
            out[p]=byte(r*shadow);out[p+1]=byte(green*shadow);out[p+2]=byte(blue*shadow)
        }
    }
    g.save();g.resetTransform();g.putImageData(data,0,0);g.restore()
}
function petals(g,t,front){
    const r=rng(882),turn=pose(t).theta
    let flowers=[]
    for(let n=0;n<186;n++){
        let launch=1.47+r()*1.71,fall=4.71+r()*1.27
        let u=clamp((t-launch)/(fall-launch))
        let a=r()*tau+(1.6+.47*r())*PI*smooth(0,1,u)+1.12*PI*u
        let roll=sin(u*PI),rad=131+r()*428
        let z=rad*cos(a),x=rad*sin(a)
        const h=roll*(195+524*r())
        const f=2090/(2090-z)
        const X=960+x*f,Y=426+(425-h)*f
        const size=f*(4+10*r())
        const spin=a+u*9+r()*5,pink=r()
        if((z>0)===front)flowers.push({X,Y,z,size,spin,pink,roll,u})
    }
    flowers.sort((a,b)=>a.z-b.z)
    for(let {X,Y,z,size,spin,pink,roll,u} of flowers){
        g.save()
        g.translate(X,Y)
        g.scale(size,size*mix(.38,1,roll))
        g.rotate(spin)
        const f=.33+.73*abs(cos(spin*1.73))
        g.scale(f,1)
        const colour=grad(g,0,-1,0,1,rgb(235+18*pink,33+94*pink,43+73*pink),rgb(172,5+17*pink,41),'#761329')
        draw(g,[[0,1],[-1,-.08,-1.4,-1.12,-.06,-.78],[1.08,-1.16,1.12,-.09,0,1]],colour)
        draw(g,[[0,.76],[.31,-.23,.60,-.55]],null,'rgba(255,196,135,.52)',.09)
        g.restore()
    }
}
module.exports=function rose(w,h,t){
    const [pic,g]=start(w,h),[dancer,ctx]=start(w,h)
    const model=person(w,h,t)
    ctx.imageSmoothingQuality='high'
    ctx.drawImage(model,0,0,1920,1080)
    garden(g)
    pool(g,pic,dancer,t)
    for(let begin of [.14,1.49,2.96,4.56]){
        const dt=t-begin
        if(dt<0||dt>2.52)continue
        for(let i=0;i<3;i++){
            const age=dt-.084*i
            if(age<0)continue
            const radius=383*age,alpha=clamp(1-dt/2.52)
            const c=rgb(246,250,210,.46*alpha)
            oval(g,960,850,radius,radius*.296,null,0,c,2.1*alpha)
            oval(g,960,851,radius+4,radius*.296,null,0,rgb(77,82,75,.34*alpha),1.84)
        }
    }
    petals(g,t,false)
    g.drawImage(dancer,0,0,1920,1080)
    petals(g,t,true)
    // Vignette and a fine, steady paper texture in the sun.
    rect(g,0,0,1920,1080,radial(g,943,480,1230,'rgba(84,23,24,0)','rgba(92,48,36,.016)','rgba(63,21,27,.35)'))
    const grain=g.getImageData(0,0,w,h)
    for(let j=0;j<h;j++)for(let i=0;i<w;i++){
        let k=(j*w+i)*4,noise=(hash(i,j)-.5)*7
        for(let a=0;a<3;a++)grain.data[k+a]+=noise
    }
    g.save();g.resetTransform();g.putImageData(grain,0,0);g.restore()
    return pic
}
