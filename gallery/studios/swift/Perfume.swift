import Darwin
import simd

func sillage(_ g:Scene) {
    let t=g.time, lift=ease(0.086,0.493,t)
    let press=ease(0.50,0.59,t)-ease(0.674,0.827,t)
    let breath=sinf(t*3.1)
    let f=Frame(V(0.42+0.47*lift,0.0,0)) * .ry(-0.71+0.35*t)
    g.local=f
    let start=V(-0.88+2.12*t,1.24+0.31*t,7.51)
    let target=V(0.32+0.11*lift,0.023+0.117*lift,0)
    g.lens.look(start+target,target,3.79+0.44*lift-0.082*ease(0.65,1,t),-0.036+0.069*lift,1.5,-0.114)
    g.light.yaw = -0.69+1.26*t
    g.light.pitch=0.32*breath
    g.light.shadow=0;g.light.ao=0.54;g.light.bloom=0.113
    g.light.exposure=0.84
    g.light.wash=V(1.16,0.897,0.774)
    g.light.hue=V(1.15,0.758,0.54)
    g.light.key=unit(V(-0.41,0.59,0.8))
    let backdrop=g.mat(V(0.8,0.5,0.23),0,0.86,.ground)
    let amber=g.mat(V(0.98,0.4,0.19),0.03,0.079,.amber)
    let rose=g.mat(V(0.92,0.41,0.214),0.84,0.173,.brushed,coat:0.33,s:3)
    let golden=g.mat(paleGold,0.97,0.095)
    let obsidian=g.mat(V(0.012,0.008,0.016),0.48,0.24)
    let blush=g.mat(V(0.843,0.353,0.283),0.16,0.189,.pearl,coat:1.16)
    let plum=g.mat(V(0.682,0.049,0.041),0.49,0.155,.crystal,coat:0.6)
    let clear=g.mat(V(0.67,0.32,0.159),0.72,0.099,.jewel,coat:0.91,emit:0.078)
    let satin=g.mat(V(0.81,0.098,0.113),0.148,0.211,.silk,coat:0.19,s:2.1)
    let cream=g.mat(V(0.719,0.335,0.254),0.093,0.27,.nacre,coat:0.18)
    // Continuous rose cyclorama.
    g.patch(24,48,backdrop){u,v in
        let q=max(0,v-0.47)
        return V((u-0.5)*16,-1.325+q*q*25.5,4.47-13*v)
    }
    // A fluted lens with a gently squared cross section and turned shoulder.
    let profile:[U]=[U(0.32,-1.322),U(0.82,-1.319),U(0.937,-1.274),U(1.00,-1.187),
                     U(1.006,-1.08),U(1.014,-0.72),U(1.019,-0.34),U(1.01,0.069),
                     U(0.97,0.216),U(0.895,0.331),U(0.764,0.441),U(0.569,0.517),
                     U(0.323,0.55),U(0.275,0.597),U(0.271,0.66)]
    func shape(_ u:Float,_ v:Float,_ growing:Float=0)->V {
        let a=u*tau
        let y=v*Float(profile.count-1), i=min(profile.count-2,max(0,Int(y)))
        let point=mix(profile[i],profile[i+1],y-Float(i))
        let smooth=0.5+0.5*cosf(24*a)
        let extra=0.018*sq(smooth)*ease(0.22,0.97,abs(cosf(a)))
        let r=point.x*(1+extra)+growing
        let x=copysignf(powf(abs(cosf(a)),0.79),cosf(a))
        let z=copysignf(powf(abs(sinf(a)),0.86),sinf(a))
        return V(r*x,point.y,r*0.727*z)
    }
    g.patch(216,56,amber,f,wrap:true){u,v in shape(u,v)}
    for v:Float in [0.185,0.205,0.855] {
        g.wire(124,0.009,clear,7){u in f.point(shape(u,v,0.002))}
    }
    let neck=f.offset(Y*0.526) * .rx(-pi/2)
    g.cyl(neck,0.376,0.328,rose,96,bevel:0.054)
    for j in 0..<4 {
        let h=0.046+Float(j)*0.071
        g.torus(neck.offset(Z*h),0.375,0.0095,j==0 ? obsidian:golden,96,8)
    }
    g.cyl(neck,0.13,0.597,golden,64,bevel:0.024)
    let stem=neck.offset(Z*(0.398-0.079*press))
    g.cyl(stem,0.217,0.223,rose,72,bevel:0.019)
    g.torus(stem.offset(Z*0.201),0.218,0.006,golden,72,6)
    let port=Frame(stem.point(pol(4.28,0.217,0.114)),normal:stem.vec(pol(4.28)))
    g.cyl(port,0.063,0.014,golden,32,bevel:0.004)
    g.disk(port.offset(Z*0.016),0.045,obsidian,24)
    let nozzle=port.point(Z*0.017)
    // The crystal stopper rises clear before the atomizer depresses.
    let swing=ease(0.243,0.574,t)
    let cap0=f.point(Y*0.773)
    let cap=Frame(cap0+V(swing*1.47,lift*0.797-0.47*swing,0.11*swing)) * .rz(-1.19*swing) * .ry(t*2.53) * .rx(-pi/2)
    g.cyl(cap,0.363,0.115,golden,80,bevel:0.023)
    let gem=cap.offset(Z*0.372)
    g.brilliant(gem,0.526,clear,10,1.0)
    g.torus(gem,0.524,0.011,golden)
    g.torus(gem.offset(Z*0.214),0.302,0.017,rose,60,7)
    g.cyl(gem.offset(Z*0.239),0.249,0.023,plum,48,bevel:0.006)
    g.torus(cap.offset(Z*0.099),0.368,0.014,rose)
    // Intaglio emblem attached to the glass rather than a decal.
    let seal=f.offset(V(0,-0.273,0.743))
    g.torus(seal,0.318,0.015,rose,96,9)
    g.torus(seal,0.286,0.008,golden,96,7)
    for k in 0..<7 {
        let q=seal * .rz(Float(k)*tau/7)
        g.wire(46,0.008,golden,7) { u in
            let theta=tau*u
            let p=V(0.12+0.107*cosf(theta),0.053*sinf(theta),0.006+0.025*sinf(theta*2))
            return q.point(p)
        }
    }
    g.setting(seal.offset(Z*0.052),0.061,plum,golden,8)
    // Separate microdroplets with a finite launch interval and quadratic drag.
    if t>0.505 {
        for j in 0..<6900 {
            let born=0.524+0.21*hash(j*5)
            let u=t-born
            if u<0 {continue}
            let speed=0.73+0.72*hash(j*5+1)
            let stride=3.81*(1-expf(-3.95*speed*u))
            let a=tau*hash(j*5+2)
            let radial=sqrtf(hash(j*5+3))*stride
            let bend=0.16*stride+0.052*sinf(4*stride)
            let drift=V(-stride,bend+0.251*radial*cosf(a)-2.9*u*u,0.322*stride+0.36*radial*sinf(a))
            let p=nozzle+drift
            let r=mix(0.0021,0.0096,hash(j*5+4))+0.012*u
            let gain=ease(0.589,0.18,u)*(0.123+1.57*fourth(hash(j+4261)))
            g.sparkle(p,r,V(1.02,0.902,0.766)*gain)
        }
    }
    // Rose petals swept into the jet. Each petal cups around its midrib.
    for j in 0..<31 {
        let k=Float(j)
        let x=hash(711+j)*7.59-3.17
        let y=hash(522+j)*4.79-1.63
        let z=hash(117+j)*2.76-1.91
        if abs(x-0.61)<1.42 && abs(y)<1.56 {continue}
        let wind=ease(0.55,1,t)
        let p=V(x-1.36*wind+0.12*sinf(k+t*4),y-0.47*t+0.61*wind*cosf(k*1.25),z)
        let motion=Frame(p) * .rx(1.62*k+1.1*t+2.6*wind) * .ry(k-0.49*t) * .rz(k*0.46+1.9*wind)
        let r=0.14+0.35*hash(135+j)
        g.patch(15,16,j%4==0 ? cream:(j%2==0 ? blush:satin),motion){u,v in
            let x=u*2-1, w=sqrtf(max(0,sinf(pi*v)))*(0.16+0.69*v)
            let z=0.216*x*x+0.27*v*v+0.071*sinf(7*u+5*v)
            return V(w*x,v-0.5,z)*r
        }
    }
    let flare=hump((t-0.39)/0.096)
    g.sparkle(cap.point(V(-0.256,-0.22,0.133)),0.044,V(3.5,2.78,2.1)*flare,1.2)
}
