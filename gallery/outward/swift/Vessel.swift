import Darwin
import simd

func glassShell(_ g:Scene) {
    let sea=g.mat(I,.glass)
    let b=g.s.ship * .ry(pi/2)
    var profile=[
        U(0,-1.47),U(0.218,-1.498),U(0.311,-1.534),U(0.417,-1.556),
        U(0.454,-1.551),U(0.483,-1.542),U(0.499,-1.525),
        U(0.508,-1.492),U(0.512,-1.452),U(0.512,-1.418),U(0.506,-1.402),
        U(0.504,-1.386),U(0.504,-1.358),U(0.51,-1.349),
        U(0.51,-1.338),U(0.505,-1.327),U(0.504,-1.302),
        U(0.504,0.211),U(0.502,0.279)
    ]
    for i in 1...36 {
        let v=Float(i)/36
        let a=v*pi*0.5
        let r=0.502-0.324*sq(sinf(a))
        profile.append(U(r,0.279+0.579*v))
    }
    profile += [
        U(0.176,0.904),U(0.178,1.161),U(0.181,1.178),U(0.196,1.184),
        U(0.201,1.196),U(0.202,1.221),U(0.199,1.235),U(0.186,1.247),
        U(0.18,1.257),U(0.184,1.279),U(0.212,1.287),U(0.226,1.298),
        U(0.229,1.321),U(0.229,1.387),U(0.223,1.403),
        U(0.205,1.416),U(0.153,1.416),U(0.14,1.405),U(0.138,1.325)
    ]
    g.lathe(b,profile,sea,180)
    g.torus(b.offset(-1.431*Z),0.509,0.008,sea,150,10)
    g.torus(b.offset(0.264*Z),0.502,0.004,sea,168,9)
    for j in 0..<53 {
        let x = -1.304+1.518*hash(331+j)
        let a=tau*hash(717+j)
        let r=0.002+0.0125*sq(hash(196+j))
        let p=V(x,0.5033*sinf(a),0.5033*cosf(a))
        g.oval(g.s.ship.offset(p),V(r*1.02,r*1.26,r*0.6),sea,7,5)
        if j<6 {
            let v=V(x+0.017,0.5041*sinf(a),0.5041*cosf(a))
            g.oval(g.s.ship.offset(v),V(r*0.44,r*0.62,r*0.36),sea,6,5)
        }
    }
}

// Three notched paper strips crimped into the curved bottom of the
// bottle. The white edges stay below the red seal as the keel rocks.
func paperSea(_ g:Scene) {
    let s=g.s
    let pale=g.mat(V(0.661,1.041,0.946),.paper)
    let colors=[V(0.009,0.359,0.494),V(0.013,0.586,0.531),V(0.009,0.194,0.337)]
    let sink=ease(29,61,s.f)
    for k in 0..<3 {
        let id=Float(k)
        let color=g.mat(colors[k],.blue)
        let n=11-k
        let y0:Float = -0.244-0.054*id-0.048*sink
        let z:Float = -0.113+0.112*id
        let y1 = -sqrtf(0.473*0.473-z*z)
        func crest(_ u:Float,_ v:Float)->V {
            let edge=ease(0,0.06,u)*ease(1,0.933,u)
            let phi=Float(n)*u+0.19*id
            let a=cosf(tau*phi)
            let b=0.012*sinf(tau*phi)+0.006*sinf(2*tau*phi)
            let peak=y0+0.023*a+0.011*sinf(19*u+3*id)+b
            let y=mix(y1,peak,v*edge)
            let pz=z+0.026*(1-abs(2*frac(phi)-1))+0.017*v
            let x=mix(-1.353+0.046*id,0.182-0.018*id,u)+0.027*v*a
            return s.ship.point(V(x,y,pz))
        }
        g.patch(n*12,3,color,wrap:false,crest)
        for j in 0..<n {
            let u=(Float(j)+0.001-0.19*id)/Float(n)
            let l=max(0.032,u-0.027),h=min(0.963,u+0.049)
            if h-l<0.013 {continue}
            g.tapered(11,pale,5){v in
                let m=mix(l,h,v)
                return (crest(m,1),max(0.0001,0.0049*sinf(pi*v)))
            }
        }
    }
}

func bottle(_ g:Scene,_ vessel:Scene) {
    let s=g.s
    let b=s.ship * .ry(pi/2)
    let tan=g.mat(V(0.572,0.241,0.081),.cork)
    let seal=g.mat(V(0.818,0.018,0.009),.wax)
    let tie=g.mat(V(0.93,0.561,0.205),.cord)
    let rope=g.mat(V(0.57,0.269,0.082),.cord)
    let gold=g.mat(V(0.873,0.433,0.114),.brass)
    let ivory=g.mat(V(1.14,0.971,0.691),.paper)
    let paper=g.mat(V(0.949,0.738,0.462),.paper)
    let fold=g.mat(V(0.703,0.454,0.243),.paper)
    let ink=g.mat(V(0.944,0.04,0.013),.red)
    let marine=g.mat(V(0.011,0.117,0.396),.blue)
    let black=g.mat(V(0.164,0.055,0.021),.tar)
    let cork=b.offset(1.206*Z)
    g.lathe(cork,[U(0.001,0),U(0.118,0),U(0.127,0.01),U(0.145,0.165),
                  U(0.148,0.211),U(0.159,0.225),U(0.174,0.414),U(0.17,0.427),U(0.151,0.433),U(0.001,0.433)],tan,90)
    g.disk(cork.offset(0.434*Z),0.151,tan,72)
    g.torus(cork.offset(0.393*Z),0.169,0.004,black,64,6)
    for j in 0..<3 {
        let h=0.958+0.066*Float(j)
        for k in 0..<3 {
            let off=Float(k)*tau/3
            g.wire(170,0.0144,k==0 ? rope:tie,6){u in
                let a=96*u+off
                return b.point(pol(u*tau,0.205+0.013*cosf(a),h+0.013*sinf(a)+0.012*cosf(u*tau*2)))
            }
        }
    }
    let loop=s.ship.offset(V(1.014,-0.026,0.192)) * .rz(-0.37)
    let flop=0.6*sin(s.f*0.183)+0.15*sin(s.f*0.42)
    for side:Float in [-1,1] {
        g.wire(33,0.0167,tie,7){u in
            let shape=V(0.087*sinf(pi*u),-0.147*side*sinf(tau*u),0.035+0.014*cosf(tau*u))
            return loop.point(shape)
        }
        g.wire(31,0.012,rope,6){u in
            let q=V(-0.112*u+0.061*side*sin(pi*u)+0.028*u*flop,-u*(0.267+0.089*side),0.032+0.086*u*flop)
            return loop.point(q)
        }
    }
    g.ball(loop.point(V(0,0,0.047)),0.049,tie,10)
    vessel.mats=g.mats
    do {
    let g=vessel
    paperSea(g)
    let center=V(-0.552+0.086*ease(51,85,s.f),-0.117-0.071*ease(32,62,s.f),0)
    let rock = -0.16*ease(43,68,s.f)+0.245*hump((s.f-86)/12)+0.057*sinf(0.165*s.f)
    let follow = -0.439*ease(50,76,s.f)+0.251*ease(89,114,s.f)-0.059*sinf(0.125*s.f)
    let boat=s.ship.offset(center) * .rz(rock) * .rx(follow)
    func p(_ x:Float,_ y:Float,_ z:Float=0)->V {boat.point(V(x,y,z))}
    // Two folded triangular planes per sail, a sharp centre crease, and
    // slanted airmail edges along both gunwales.
    for side:Float in [-1,1] {
        let stern=p(-0.733,-0.004)
        let bow=p(0.754,0.041)
        let keel=p(0,-0.236)
        let railA=p(-0.428,-0.009,0.174*side)
        let railB=p(0.457,-0.002,0.174*side)
        let cornerA=p(-0.472,-0.191,0.078*side)
        let cornerB=p(0.464,-0.177,0.072*side)
        g.facet(stern,railA,cornerA,paper)
        g.facet(stern,cornerA,keel,fold)
        g.facet(railA,keel,cornerA,ivory)
        g.facet(railB,keel,cornerB,paper)
        g.facet(railA,railB,keel,ivory)
        g.facet(bow,cornerB,keel,fold)
        g.facet(railB,cornerB,bow,ivory)
        g.facet(stern,railA,p(0,-0.115),fold)
        g.facet(railA,railB,p(0,-0.115),paper)
        g.facet(railB,bow,p(0,-0.115),paper)
        for (start,end,count) in [(stern,railA,4),(railA,railB,12),(railB,bow,4)] {
            let dn=boat.vec(V(-0.016,-0.043,-0.017*side))
            let off=boat.vec(V(0,0,0.008*side))
            let a=start+off,b=end+off
            g.rect(a,b,b+dn,a+dn,paper)
            for i in 0..<count {
                let x=(Float(i)+0.21)/Float(count),y=x+0.47/Float(count)
                let p0=mix(a,b,x)+off*0.15,p1=mix(a,b,y)+off*0.15
                g.rect(p0,p1,p1+dn,p0+dn,i%2==0 ? ink:marine)
            }
        }
    }
    g.bar(p(-0.087,-0.137),p(-0.087,0.586),0.012,rope,9)
    let sailTop=p(-0.105,0.548)
    let sailLeft=p(-0.625,0.022,0.006)
    let sailMid=p(-0.272,0.043,0.126)
    let sailRight=p(-0.093,0.05,0.064)
    g.facet(sailTop,sailLeft,sailMid,ivory)
    g.bar(sailTop,sailLeft,0.009,ink,7)
    g.facet(sailTop,sailMid,sailRight,paper)
    g.facet(sailLeft,sailMid,p(-0.239,0.029,0.1),fold)
    let jib=p(-0.051,0.463,0.006)
    let star=p(0.547,0.064,0.001)
    let tack=p(0.033,0.038,0.09)
    let centerfold=p(0.142,0.044,0.093)
    g.facet(jib,star,centerfold,ivory)
    g.bar(jib,star,0.009,marine,7)
    g.facet(jib,tack,centerfold,fold)
    let foldOffset=boat.z*0.003
    g.rect(jib,mix(jib,star,0.981),mix(jib,star,0.981)+foldOffset+boat.y*0.012,jib+foldOffset+boat.y*0.012,paper)
    g.wire(12,0.003,tie,5){v in
        mix(p(-0.086,0.537),p(0.717,0.033),v)-Y*(0.012*sinf(v*pi))
    }
    g.patch(19,3,ink){ u,v in
        p(-0.088-0.233*u,0.578-v*0.081*(1-u)+0.02*u*sin(6*u+0.099*s.f),0.027*u*sin(7*u+0.13*s.f))
    }
    let wax=boat.offset(V(-0.018,-0.102,0.135)) * .rx(-0.53)
    g.cyl(wax,0.082,0.026,seal,44,bevel:0.007)
    g.torus(wax.offset(Z*0.023),0.064,0.008,seal,44,7)
    g.disk(wax.offset(Z*0.028),0.048,seal,36)
    g.torus(wax.offset(Z*0.029),0.044,0.002,gold,36,6)
    }
}
