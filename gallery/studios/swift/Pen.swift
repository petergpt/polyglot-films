import Darwin
import simd

func flourish(_ g:Scene) {
    let t=g.time, press=ease(0.0,0.135,t), ending=ease(0.862,1,t)
    let s=ease(0.099,0.862,t)
    func curve(_ f:Float)->V {
        let a=V(-2.72,-0.344,0), b=V(-0.73,0.172,0)
        let c=V(0.65,-0.219,0), d=V(-0.092,0.246,0), k=V(2.48,0.364,0)
        if f<0.24 {return bez(a,V(-1.63,0.56,0),V(-0.39,0.89,0),b,f/0.24)}
        if f<0.48 {return bez(b,V(-1.15,-0.735,0),V(-0.12,-0.88,0),c,(f-0.24)/0.24)}
        if f<0.70 {return bez(c,V(1.72,0.70,0),V(0.70,0.98,0),d,(f-0.48)/0.22)}
        return bez(d,V(-0.97,-0.59,0),V(0.77,-0.99,0),k,(f-0.70)/0.30)
    }
    let tip=curve(s)
    let aim=mix(tip,O,0.104+0.79*ease(0.44,1,t))
    let center=aim+V(0.03,0.343-0.17*ending,0.22)
    let pos=V(-1.53+1.41*t,-5.18+1.01*t,4.66+2.7*t)
    let pull=ease(0.47,1,t)
    g.lens.look(center+pos,center,2.36+1.24*pull,-0.12+0.19*t,4.8-3.26*pull,0.04)
    g.light.key=unit(V(-0.55,0.45,1.35))
    g.light.hue=V(1.04,0.97,0.85)
    g.light.sky=V(0.58,0.62,0.73)
    g.light.yaw=1.04-1.63*t
    g.light.pitch=0.212*cosf(t*tau)
    g.light.wash=V(1.07,1,0.91)
    g.light.bloom=0.048
    g.light.exposure=0.88
    g.light.shadow=0.0
    g.light.ao=0.65
    let champagne=g.mat(paleGold,0.88,0.23,.brushed,coat:0.28,emit:0.06,s:0.98)
    let trim=g.mat(richGold,0.96,0.118)
    let steel=g.mat(V(0.71,0.755,0.81),0.98,0.165,.brushed,s:0.62)
    let blueSteel=g.mat(V(0.018,0.027,0.05),0.77,0.17)
    let dark=g.mat(V(0.002,0.005,0.011),0.27,0.22,coat:0.63)
    let violet=g.mat(V(0.036,0.013,0.127),0.58,0.16,.enamel,coat:1.38,b:V(0.001,0.016,0.058),s:2.6)
    let paper=g.mat(V(0.747,0.626,0.459),0,0.87,.paper)
    let wet=g.mat(V(0.002,0.013,0.087),0.036,0.177,.ink,coat:0.77)
    let dry=g.mat(V(0.006,0.017,0.066),0.04,0.81,.ink)
    g.patch(24,18,paper){ u,v in V(u*16-8,v*8-4,0) }
    // A double rule gives scale at the edges of the moving macro view.
    for d:Float in [-1,1] {
        for k in 0..<2 {
            let y=d*(1.3+0.079*Float(k))
            g.wire(64,k==0 ? 0.006:0.012,champagne,6){u in V(u*12-6,y,0)}
        }
    }
    func width(_ f:Float)->Float {
        let w=0.014+0.063*sq(sinf(f*4.43*pi+1.02))
        let n=1-ease(0.87,1,f)*0.88
        return w*n*(0.28+0.72*ease(0,0.067,f))
    }
    func stroke(_ f:Float,_ across:Float)->V {
        let p=curve(f), tangent=unit(curve(f+0.0001)-curve(f-0.0001))
        let left=unit(cross(Z,tangent))
        let height=0.002+0.023*sqrtf(max(0,1-sq(across)))*ease(0.26,0,s-f)
        return p+left*(across*width(f))+Z*(height+0.002*f)
    }
    if s>0.00001 {
        g.patch(14,max(8,Int(240*s)),wet) { u,v in stroke(s*v,2*u-1) }
        let pool=max(0.022,width(s))
        let shrink=1-ease(0.865,0.954,t)
        let poolR=max(0.024,pool*shrink)
        g.oval(Frame(tip+Z*0.002),V(poolR,poolR,0.027),wet,24,12)
        let count=Int(710*s)
        for j in 0..<count {
            let f=Float(j)*0.001408
            let sign:Float=hash(j)>0.5 ? 1:-1
            let spread=0.24*hash(j+887)*ease(0,0.13,s-f)*sign
            let a=stroke(f,sign), b=stroke(f+0.0012,sign+spread)
            g.rect(a,b,b+Y*0.002,a+Y*0.002,dry)
        }
    }
    let height=0.052+(1-press)*0.26+0.29*ending
    let point=tip+Z*height
    let bounce=sinf(t*13)
    g.parameter=point
    let pen=Frame(point) * .rz(-0.46+0.11*bounce+0.1*ending) * .rx(0.741+0.141*t+0.08*bounce) * .ry(0.12*cosf(t*11))
    func edge(_ v:Float)->Float {
        let wide=0.044+0.37*ease(-0.09,0.74,v)
        return wide*(1-0.44*ease(0.61,0.91,v))
    }
    func nib(_ u:Float,_ v:Float,_ z:Float=0)->V {
        let r=edge(v)
        return pen.point(V(r*u,1.56*v,r*(0.44-0.54*u*u)+z))
    }
    g.local=pen
    g.patch(44,64,champagne){u,v in nib(2*u-1,v)}
    for side:Float in [-1,1] {
        g.patch(11,54,steel) {u,v in nib((0.77+0.23*u)*side,v,0.003)}
        g.wire(65,0.015,trim,10){ nib(side,$0,0.001) }
        g.wire(55,0.006,blueSteel,8){ nib(0.69*side,$0,0.008) }
        for j in 0..<12 {
            let q=Float(j)/11
            g.wire(24,0.003,trim,6){ u in
                let x=0.11+0.51*powf(u,0.7)
                let v=0.28+q*0.28+0.156*u
                return nib(x*side,v,0.007)
            }
        }
        for j in 0..<3 {
            let q=Float(j)*0.039
            g.wire(54,0.0046,blueSteel,6){u in
                let a=u*tau
                return nib(side*(0.351+(0.14+q)*sinf(a)),0.72+(0.077+q*0.25)*cosf(a),0.008)
            }
        }
    }
    let hole=nib(0,0.409)
    let mount=Frame(hole,pen.x,pen.y,pen.z) * .rx(0.21)
    g.disk(mount.offset(Z*0.006),0.063,dark,36)
    g.torus(mount.offset(Z*0.006),0.063,0.011,steel,40,9)
    g.wire(38,0.009,blueSteel,8){ u in nib(0,u*0.38,0.004)}
    g.oval(pen.offset(V(0,0.005,0)),V(0.057,0.071,0.038),steel,32,16)
    let collar=pen.offset(V(0,1.286,-0.077)) * .rx(-pi/2)
    g.cyl(collar,0.313,1.76,dark,72,bevel:0.041)
    for j in 0..<4 {
        let h=0.014+0.27*Float(j)
        g.torus(collar.offset(Z*h),0.304,0.031,j==2 ? steel:trim,72,9)
    }
    g.cyl(collar.offset(Z*0.38),0.348,3.01,violet,88,bevel:0.054)
    g.torus(collar.offset(Z*0.52),0.347,0.013,trim,84,8)
    g.torus(collar.offset(Z*0.58),0.347,0.008,trim,84,8)
    let beadSize=0.053+0.024*(1-press)+0.003*bounce
    g.oval(Frame(point-Z*0.026),V(1.0,0.94,0.71)*beadSize,wet,32,18)
    if ending>0 && ending<0.62 {
        g.tapered(18,wet,16){ u in
            let radius=mix(0.043,0.001,ease(0,0.62,ending))+0.036*sq(1-u)
            return (tip+Z*(u*height),radius)
        }
    }
    if ending>0 {
        let q=0.018+0.045*ending
        g.oval(Frame(tip),V(q,q,0.025),wet,24,12)
    }
}
