import Darwin
import simd

func wharf(_ g:Scene) {
    let s=g.s
    let d=s.pier
    if d.p.z < -12 {return}
    let lamp=g.mat(V(0.797,0.361,0.092),.brass)
    let seam=g.mat(V(0.041,0.014,0.009),.tar)
    let tar=g.mat(V(0.161,0.061,0.032),.tar)
    let twine=g.mat(V(0.781,0.462,0.223),.cord)
    let cleat=g.mat(V(0.171,0.199,0.184),.brass)
    let board=g.mat(V(0.306,0.081,0.023),.edge)
    g.rect(d.point(V(-8,-0.018,-4.38)),d.point(V(-8,-0.018,0)),d.point(V(8,-0.018,0)),d.point(V(8,-0.018,-4.38)),seam)
    for j in 0..<9 {
        let z = -0.489*Float(j)-0.009
        let pose=d.offset(V(0,0,z))
        let grain=hash(j+279)
        let mat=g.mat(mix(V(0.219,0.055,0.026),V(0.549,0.232,0.059),grain),.teak,Float(j))
        let left=V(-8,0,0),right=V(8,0,0)
        let far=V(0,0,-0.465)
        g.rect(pose.point(left),pose.point(right),pose.point(right+far),pose.point(left+far),mat)
        let end=V(0,-0.017,0.012)
        g.rect(pose.point(left),pose.point(left+end),pose.point(right+end),pose.point(right),mat)
        if j==0 {
            g.rect(pose.point(left+end),pose.point(right+end),pose.point(right-0.228*Y),pose.point(left-0.228*Y),board)
            g.bar(pose.point(left+V(0,-0.032,0.013)),pose.point(right+V(0,-0.032,0.013)),0.011,lamp,9)
            g.bar(pose.point(left+V(0,-0.205,0.013)),pose.point(right+V(0,-0.205,0.013)),0.012,seam,9)
        }
        for x:Float in [-3.68,-1.847,1.82,3.78] {
            for h:Float in [0.079,0.37] {
                let pin=pose.offset(V(x,-0.002,-h)) * .rx(-pi/2)
                g.disk(pin.offset(Z*0.003),0.042,seam,16)
                g.cyl(pin,0.031,0.011,lamp,20,bevel:0.004)
                g.bar(pin.point(V(-0.02,-0.013,0.012)),pin.point(V(0.02,0.013,0.012)),0.0018,seam,5)
            }
        }
    }
    let anchor=d.offset(V(2.232,0,-1.161)) * .rx(-pi/2)
    g.cyl(anchor,0.304,0.104,cleat,50,bevel:0.029)
    g.cyl(anchor.offset(0.067*Z),0.168,0.489,tar,52)
    g.cyl(anchor.offset(0.507*Z),0.242,0.107,lamp,52,bevel:0.027)
    g.torus(anchor.offset(0.515*Z),0.194,0.022,cleat,44,9)
    g.bar(anchor.point(V(-0.342,0,0.435)),anchor.point(V(0.342,0,0.435)),0.054,lamp,16)
    func strand(_ steps:Int,_ fn:@escaping (Float)->V) {
        for k in 0..<3 {
            let theta=Float(k)*tau/3
            g.wire(steps,0.027,k==0 ? board:twine,7){u in
                let n=unit(fn(u+0.00041)-fn(u-0.00041))
                let b=unit(cross(n,Y))
                let c=cross(n,b)
                let a=Float(steps)*0.567*u+theta
                return d.point(fn(u)+0.023*(cosf(a)*b+sinf(a)*c))
            }
        }
    }
    strand(290){u in
        let a=u*14.7+0.49
        return V(2.232+0.206*cosf(a),0.129+0.242*u,-1.161+0.206*sinf(a))
    }
    strand(147){u in
        V(2.416+2.517*u,0.056+0.11*sq(1-u),-1.035-1.123*sinf(2.12*u)-0.212*sinf(8.17*u))
    }
    for k in 0..<3 {
        let h=Float(k)
        strand(227){u in
            let a=tau*u+0.19*h
            return V(-2.63+(0.53+0.097*h)*cosf(a),0.052+0.019*sq(sinf(a+1.3*h)),-1.44+(0.396+0.101*h)*sinf(a))
        }
    }
    strand(195){u in V(-2.17-1.517*u,0.066+0.089*hump((u-0.23)*5),-1.198+0.86*sinf(2.51*u))}
}

func ocean(_ g:Scene,_ w:Int,_ spindrift:Scene) {
    let s=g.s,f=s.f
    let water=g.mat(V(0.014,0.279,0.241),.water)
    let nx=min(446,max(174,w/5))
    let ny=nx*5/8
    let near=s.lens.frame.p.z-0.39
    let age=max(0,s.hit)
    let at=s.heel
    g.patch(nx,ny,water){ u,v in
        let range=v*(9.4+2.2*v)+86*powf(v,8)
        let z=near-range
        let x=(u-0.5)*(13.7+1.224*range)-range*s.lens.frame.z.x
        var h=swell(x,z,f)
        if s.hit>0 && abs(z-at.z)<6 {
            let a=simd_length(U(x-at.x,z-at.z))
            let ring=a-age*0.082
            h+=0.118*hump(3.19*ring)*ease(0,3,age)*ease(56,8,age)
            h-=0.039*hump(3.73*(ring+0.32))*ease(2,6,age)*ease(64,9,age)
            let q=s.ship.local(V(x,h,z))
            let r=sqrtf(sq(max(0,abs(q.x+0.47)-0.803))+sq(q.z))
            h+=0.089*hump((r-0.533)*5.4)*ease(1,9,age)
        }
        return V(x,h,z)
    }
    if s.hit <= 0 {return}
    let froth=g.mat(V(0.933,1.112,1.009),.foam)
    spindrift.mats=g.mats
    // The point of impact expands into an elongated footprint. Sections
    // of the rim near the shoulder rise late and break at different times.
    if age<22.3 {
        let reach=0.977*ease(-0.61,8.21,age)
        let r=age*(0.091-0.00128*age)
        let g=spindrift
        let sheet=g.mat(V(0.071,0.504,0.461),.sheet,ease(0,3,age)*ease(22,12,age))
        func lift(_ u:Float)->Float {
            let a=u*tau
            let delay=(1+cosf(a-0.192))*2.24
            let span=13.2+1.69*sinf(4*a)+1.18*cosf(9*a-0.113)+1.152*sinf(7*a)
            let v=saturate((age-delay)/span)
            return 4*v*(1-v)
        }
        func edge(_ u:Float,_ v:Float)->V {
            let a=u*tau
            let tip=0.473+0.238*sinf(9*a)+0.174*cosf(16*a)+0.091*sinf(35*a+0.29)
            let fan=0.234+0.671*sq(sinf(a+0.271))+0.225*sq(sinf(5*a+0.13))
            let delta=0.061*sinf(a*8)+0.057*cosf(16*a)+0.021*sinf(29*a+v*6)
            let size=r*(0.744+0.346*v*v+delta)
            let x=at.x+reach+(reach+0.827*size)*cosf(a)
            let z=at.z+0.271*reach*(1+cosf(a))+size*sinf(a)
            let h=lift(u)*fan*(0.169+0.691*tip)
            let lobe=sq(sinf(7*a+0.982))
            let lip=h*v*(0.879+0.121*sinf(19*a+6*v+0.07*age))
            let y=swell(x,z,f)-0.098*(1-v)-0.033-0.137*lobe+lip+0.029*v*sinf(48*a+1.13*age)
            return V(x,y,z)
        }
        g.patch(306,19,sheet,wrap:true,edge)
        for j in 0..<49 {
            let u=(Float(j)+0.13)/49
            let length=0.0114+0.0081*hash(j+71)
            let h=lift(u)
            if h<0.117 {continue}
            g.tapered(8,froth,6){k in
                let key=u+k*length
                let w=0.0102*h*sin(k*pi)
                return (edge(key,0.997),max(0.0001,w))
            }
        }
        for k in 0..<187 {
            let u=hash(k+1891)
            let v=hash(k+135)
            let h=lift(u)
            if h<0.193 {continue}
            let p=edge(u,0.72+0.289*v)
            g.ball(p,0.004+0.014*hash(k+793)*h,froth,6)
        }
    }
    for j in 0..<817 {
        let a=hash(j+221)*tau
        let x=hash(j+313)*1.94
        let time=age-x*2.87-2.19*hash(j+319)
        let span=11.1+16.3*hash(j+197)
        if time<=0 || time>=span {continue}
        let r=time*(0.039+0.098*hash(j+317))
        let offset=V(x+r*cosf(a),0,0.296*x+r*sinf(a))
        let pos=at+offset
        let h=swell(pos.x,pos.z,f)+0.00643*time*(span-time)
        let rad=0.0046+0.022*fourth(hash(j+668))
        let aspect=1+0.035*abs(span-2*time)
        g.spray.append(Drop(pos:V(pos.x,h,pos.z),size:rad,stretch:aspect,side:cosf(a)))
    }
    // Short broken foam filaments follow the vessel after the first splash.
    if age>3 {
        for j in 0..<258 {
            let s0=hash(j+307)
            let life=frac(s0+0.039*age)
            let side:Float=j%2==0 ? 1:-1
            let x=s.ship.p.x-1.647+1.875*hash(j+507)
            let z=s.ship.p.z+side*(0.429+0.205*hash(j+771))+life*(side*0.352-0.26)
            let h=swell(x,z,f)+0.062
            let r=0.024*sq(hash(j+17))*hump(2*life-1)*ease(3,11,age)
            if r>0.004 {g.ball(V(x,h,z),r,froth,6)}
        }
    }
}
