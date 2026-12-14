'use strict'
// Colour arises from the oblique light on overlapping lamellae. All units are
// in a 1920-wide object plane. The lens reads the live, flexing scale surface.
const {sin,cos,abs,hypot,max,min,sqrt,floor,exp,atan2,tau,clamp,smooth,mix,fract,hash,noise,gauss,byte}=require('./math')

const colour = [
    [25,11,49],[58,34,130],[35,65,202],[11,135,252],[5,191,222],
    [0,161,140],[25,195,119],[153,181,63],[235,173,49],[255,101,20],[125,40,23]
]
const spectrum = new Float32Array(4097*3)
for (let i=0;i<=4096;i++){
    const k=i/4096*9.999, j=floor(k)
    for(let c=0;c<3;c++)spectrum[i*3+c]=mix(colour[j][c],colour[j+1][c],k-j)
}
const plate=[]
for(let j=0;j<64;j++){
    let row=plate[j]=[]
    for(let k=0;k<64;k++){
        row[k]={h:(hash(j,k)-.5)*49,cr:hash(j+1,k+3)*2-1, dx:hash(j,k+2)*.18-.09,
            col:hash(j-5,k+3)-.5, bend:hash(j+7,k),n:5+floor(hash(j+9,k)*4), pitch:(15+hash(k,j+7)*5)*Math.PI}
    }
}
// Closely packed scales, with staggered cover and ground rows. Each scale
// spreads out from its root, terminates in several teeth and casts a shadow.
function wing(w,h,t){
    const image=new Uint8Array(w*h*3), sx=1920/w, sy=1080/h
    const X=[], Y=[]
    for(let j=0;j<h;j++){
        let y=(j+.5)*sy, a=sin(y*.004+t*2.1)
        Y.push([.869*y+9*a+15*sin(t*1.65),-.495*y+18*sin(y*.006+t*1.65),17*sin(y*.011),.26*sin(y*.006+t*2.1)])
    }
    for(let i=0;i<w;i++){
        let x=(i+.5)*sx, a=sin(x*.0047-t*2.1)
        X.push([.495*x+24*a-18*cos(t*1.35),.869*x+18*sin(x*.005+t*1.45),33*cos(x*.008),.59*a+.22*cos(x*.009+t*2.1)])
    }
    let idx=0
    for(let j=0;j<h;j++){
        const y=sy*(j+.5), [vy,uy,yruff,yshine]=Y[j]
        for(let i=0;i<w;i++){
            const x=sx*(i+.5),[vx,ux,xruff,xshine]=X[i]
            const v=vx+vy+xruff*.41+6*cos((ux+uy)*.012)+200, u=ux+uy+yruff+9*sin(v*.007)+1250
            let r=floor((v-69)/139)+1,z=v-r*139, f=0,k,sc,edge=0,shade=1
            for(let m=0;m<3;m++,r++,z-=139){
                const turn=u/142+.5*(r&1), c=floor(turn)
                sc=plate[r&63][c&63]
                k=(turn-c-.5)*2+sc.dx*(z+10)/140
                f=k/(1.04+z*.00085+sc.cr*.045)
                const a=abs(f),q=fract((f+1)*sc.n*.5+sc.cr*.15)
                const cut=12*abs(q*2-1)**1.7+1.9*sin(f*51+sc.cr)+2*sin(f*15)
                edge=min(75*(1-a),sc.h-z-27*a*a-27*a**8-cut)
                if(edge>=0||m==2)break
                shade=min(shade,.2+.8*smooth(3,43,-edge))
            }
            let lamella=f*sc.pitch+sc.cr+z*.004+sin(z*.053+sc.cr)*.04+.26*sin(f*19)
            const rib=cos(lamella)
            const cross= .5+.5*sin(z*1.89+f*7+1.5*sin(f*14)+sc.cr)
            const grain=hash(floor(u*1.1),floor(v*1.2))
            const tilt=xshine+yshine+sc.cr*.36+f*.28-.22*cos(z*.02+sc.bend)
            const band=sin(u*.0032+v*.0018+1.4)+.36*cos(.006*v-.004*u)
            const outer=smooth(2460,2720,u+v*.205+95*sin(v*.005)+sc.col*70)
            let hue=3.55+1.53*band+sc.col*1.5+tilt*1.16+.3*f
            hue=mix(hue,8.52+sc.col*1.25+tilt*.58,outer)
            const fringe=1-.67*gauss((outer-.30)*8)
            const offset=floor(clamp(hue*.1)*4096)*3
            const gloss=gauss((tilt-.13+sc.col*.81)*1.83)
            const bevel=gauss((edge-2)*.45)
            const tooth=clamp((rib-.28)*1.39)
            const ridges=.54+rib*.24+.40*tooth+.12*cross
            const value=(.55+gloss*.66+sc.col*.27)*shade*fringe
                    *(.84+.26*grain)*(.49+.51*smooth(-190,-45,z))*(.95-.19*f*f)
            const spec=shade*(gloss*(58*tooth**3+8*cross)+bevel*(39+42*sc.bend)+grain*6)
            const power=value*ridges
            image[idx++]=byte(4+power*spectrum[offset]+spec)
            image[idx++]=byte(6+power*spectrum[offset+1]+spec*1.12)
            image[idx++]=byte(18+power*spectrum[offset+2]+spec*1.17)
        }
    }
    return image
}

function path(t){
    return [288+222*t+15*sin(2.3*t),224+104*t+20*sin(t*1.4)]
}
const events=[[2,64,180,128],[3.5,55,210,66]]
// Keep the pinned beads at a fixed material point as the wing arches.
function uv(x,y,t){
    return [.495*x+.869*y+24*sin(x*.0047-t*2.1)-18*cos(t*1.35)+9*sin(y*.004+t*2.1)+15*sin(t*1.65),
      .869*x-.495*y+18*sin(x*.005+t*1.45)+18*sin(y*.006+t*1.65)]
}
function material(x,y,when,t){
    let [a,b]=uv(x,y,when)
    for(let i=0;i<4;i++){
        let [c,d]=uv(x,y,t)
        x+=.495*(a-c)+.869*(b-d)
        y+=.869*(a-c)-.495*(b-d)
    }
    return [x,y]
}
function liquid(t){
    const [cx,cy]=path(t)
    let x=cx,y=cy,r=154,wobble=.019*sin(t*9), minor=[]
    for(let [when,r0,dx,dy] of events){
        const [a,b]=path(when), u=t-when, tr=smooth(.015,.382,u)
        const ring=sin(22*u)*exp(-4.14*max(0,u))*smooth(0,.1,u)
        r+=tr*(r0*.164)
        wobble+=ring*.16
        x+=18*ring+tr*(1-tr)*81
        y+=10*ring+tr*(1-tr)*45
        if(tr<1){
            let [ux,uy]=material(a+dx,b+dy,when,t)
            minor.push({x:mix(ux,cx,tr*.76),y:mix(uy,cy,tr*.76),r:r0*(1-.54*tr),tr})
        }
    }
    return {x,y,r,wobble,minor}
}
// Smoothly connect two spherical caps. The normal is the derivative of the
// same continuous surface used by the refracted and reflected rays.
function lens(px,py,water,v){
    const dx=px-water.x,dy=py-water.y
    let a=.04+water.wobble, b=.024+.6*water.wobble
    let qx=(1-a)*dx-b*dy,qy=(1+a)*dy-b*dx
    let r=water.r
    let z=(r*r-dx*qx-dy*qy)/(2*r), x=qx/r,y=qy/r
    for(let d of water.minor){
        const ex=px-d.x,ey=py-d.y,R=d.r
        const h=(R*R-ex*ex-ey*ey)/(2*R)
        const w=3+23*d.tr+21*smooth(0,.12,d.tr)
        const f=clamp(.5+.5*(h-z)/w)
        x=mix(x,ex/R,f);y=mix(y,ey/R,f)
        r=mix(r,R,f)
        z=mix(z,h,f)+w*f*(1-f)
    }
    v[0]=z;v[1]=x;v[2]=y;v[3]=r
}

function halfsize(img,w,h){
    let W=w>>1,H=h>>1,d=new Uint8Array(W*H*3)
    for(let j=0;j<H;j++)for(let i=0;i<W;i++)for(let c=0;c<3;c++){
        let k=(j*2*w+i*2)*3+c
        d[(j*W+i)*3+c]=(img[k]+img[k+3]+img[k+3*w]+img[k+3*w+3]+2)>>2
    }
    return d
}
function sample(buff,w,h,x,y,out){
    x=clamp(x,0,w-1.001);y=clamp(y,0,h-1.001)
    let i=floor(x),j=floor(y),s=x-i,t=y-j, pos=3*(i+j*w),end=pos+w*3
    for(let c=0;c<3;c++) out[c]=mix(mix(buff[pos+c],buff[pos+c+3],s),mix(buff[end+c],buff[end+c+3],s),t)
}
function region(x,y,t){
    let cx=(x-960)/960, cy=(y-540)/540
    return cx*cx+.58*cy*cy+.14*sin(t*1.2+cx*2)+.48*cx*cy
}
module.exports=function butterfly(W,H,t,frame,total,result){
    const w=max(W,1280),h=max(H,720)
    const img=wing(w,h,t), blurred=halfsize(img,w,h), soft=halfsize(blurred,w>>1,h>>1)
    const water=liquid(t)
    const sx=1920/W,sy=1080/H, wx=w/1920,wy=h/1080
    const v=[0,0,0,0], rgb=[0,0,0],rgb2=[0,0,0]
    let p=0
    for(let j=0;j<H;j++)for(let i=0;i<W;i++){
        const x=(i+.5)*sx,y=(j+.5)*sy
        let tx=x,ty=y,rt=1,lr=0,lg=0,lb=0
        let z=-800
        if(abs(x-water.x)<275&&abs(y-water.y)<275 || water.minor.some(d=>abs(x-d.x)<110&&abs(y-d.y)<110)){
            lens(x,y,water,v)
            z=v[0]
            const R=v[3],nx=v[1],ny=v[2]
            if(z>0){
                const nz=sqrt(2*z/R),inv=1/sqrt(nx*nx+ny*ny+nz*nz)
                const vx=nx*inv,vy=ny*inv,vz=nz*inv
                // Refraction through a spherical cap onto the scale bed.
                const eta=.751, k=sqrt(1-eta*eta*(1-vz*vz))-eta*vz
                const scale=R*(nz+.37)*k/(eta+vz*k)
                tx-=scale*vx;ty-=scale*vy
                const U=2*vx*vz,V=2*vy*vz,D=2*vz*vz-1
                const fresnel=.021+.88*(1-vz)**4
                const sky=smooth(.55,.95,-V-.17*U+.17*D)
                const leaves=noise(U*18+D*7+t*.13,V*13+D*17+5)
                const sun=gauss((U+.38+.012*sin(t*2))*7)*gauss((V+.758)*16)*smooth(.15,.42,D)
                const window=gauss((U+.18)*2)*gauss((V+.746+D*.28)*11)*smooth(-.15,.41,D)
                const rim=gauss((vz-.26)*25)*clamp(vy-.24*vx)
                const spark=gauss((vz-.48)*13)*gauss((vx-.54)*5)*clamp(vy*4)
                const glint=1400*sun+175*window+252*rim+105*spark+sky*(57+165*fresnel)*(.34+.79*leaves)
                rt=(1.02+.39*vy)*(1-.82*gauss((vz-.32)*5))*(1-fresnel)
                lr=glint+7*fresnel
                lg=glint*1.08+43*fresnel
                lb=glint*1.19+78*fresnel+8
            } else if(z>-119){
                const under=clamp(.5+ny*.48+nx*.23)
                rt=1-.76*gauss((z+R*.052)/(.035*R+.22*R*under))
                const caustic=gauss((z+R*.205)/(.04*R))*clamp(ny*.79+nx*.49)**4
                lr=33*caustic;lg=91*caustic;lb=118*caustic
            }
        }
        let ob=region(x,y,t)
        const defocus=smooth(.51,1.61,ob)*(z<=0?1:.12)
        const light=1-.34*smooth(.42,1.9,ob)
        const ax=wx*tx-.5, ay=wy*ty-.5
        sample(img,w,h,ax,ay,rgb)
        if(defocus>0||W<w){
            sample(blurred,w>>1,h>>1,ax*.5-.25,ay*.5-.25,rgb2)
            const blend=clamp(max(defocus*1.45,(1-W/w)*1.28))
            for(let c=0;c<3;c++)rgb[c]=mix(rgb[c],rgb2[c],blend)
            if(defocus>.21){
                sample(soft,w>>2,h>>2,ax*.25-.375,ay*.25-.375,rgb2)
                for(let c=0;c<3;c++)rgb[c]=mix(rgb[c],rgb2[c],smooth(.21,.93,defocus))
            }
        }
        result[p++]=byte((rgb[0]*rt+lr)*light)
        result[p++]=byte((rgb[1]*rt+lg)*light)
        result[p++]=byte((rgb[2]*rt+lb)*light)
    }
}
