import Darwin
import simd

func jadeFan(_ g:Scene) {
    let t=g.time
    let open=ease(0.041,0.705,t)+0.036*hump((t-0.672)/0.114)
    let settle=ease(0.68,1,t)
    let spread=0.186+1.083*open-0.061*settle
    let roll=0.69*(1-open)-0.094*sinf(4.53*t)
    let f=Frame(V(0,0.041,-0.041)) * .rz(roll) * .ry(0.198*cosf(5.16*t))
    g.parameter=V(ease(0.38,1,t),0,0)
    g.local=f
    let target=V(-0.93*(1-open)-0.116*settle,1.32-0.076*settle,0)
    let from=V(-1.69+2.88*t,-3.21+2.48*t,7.24)
    g.lens.look(from+target,target,3.84+0.67*open-0.116*settle,-0.147*(1-open)+0.053*t,0.94)
    g.light.key=unit(V(-0.62,0.58,1.35))
    g.light.hue=V(1.19,1.031,0.814)
    g.light.sky=V(0.486,0.602,0.64)
    g.light.fade=V(0.031,0.077,0.068)
    g.light.halo=V(0.251,0.42,0.39)
    g.light.yaw = -0.697+1.68*t
    g.light.pitch = -0.118+0.16*open
    g.light.ao=0.71;g.light.shadow=0.49;g.light.bloom=0.054;g.light.exposure=0.771
    let lightJade=g.mat(V(0.013,0.108,0.074),0.29,0.144,.jade,coat:0.71,b:V(0.18,0.66,0.364))
    let darkJade=g.mat(V(0.003,0.04,0.028),0.49,0.169,.jade,coat:0.66,b:V(0.056,0.311,0.205))
    let trim=g.mat(V(0.939,0.587,0.21),0.918,0.173,.brushed,coat:0.434)
    let gold=g.mat(V(1.01,0.74,0.336),0.989,0.126)
    let paper=g.mat(I,0.042,0.412,.etched,coat:0.143)
    let turquoise=g.mat(V(0.027,0.527,0.337),0.153,0.134,.jewel,coat:0.76,emit:0.136)
    let weave=g.mat(V(0.016,0.074,0.065),0.043,0.912,.velvet,s:0.65)
    let coral=g.mat(V(0.764,0.054,0.039),0.062,0.237,.silk,s:1.19)
    let ivory=g.mat(V(0.936,0.823,0.616),0.16,0.247,.nacre,coat:0.68)
    let count=22, gap=2*spread/Float(count)
    // Creased, woven cloth under the fan.
    g.patch(116,60,weave){u,v in
        let x=u*13-6.5,y=v*8-3
        let drape=0.169*sinf(2.41*x+0.72*y+0.198*sinf(4*y+t))+0.041*cosf(5.2*x-0.26*y+0.7*t)
        return V(x,y,-1.129+drape)
    }
    func rib(_ u:Float,_ r:Float,_ z:Float=0)->V {
        let angle=pi*0.5+spread*(1-2*u)
        let stagger=0.128*(u-0.5)*(1-0.47*open)
        return f.point(pol(angle,r,z+stagger))
    }
    for j in 0...count {
        let u=Float(j)/Float(count)
        let angle=pi*0.5+spread*(1-2*u)
        let pivot=Frame(rib(u,0),f.x,f.y,f.z) * .rz(angle)
        let end=j==0 || j==count
        let r:Float=end ? 3.19:1.448
        let outer:Float=end ? 0.082:0.042
        let blade=[U(0.038,-0.032),U(r-0.088,-outer),U(r,-0.78*outer),U(r,0.78*outer),U(r-0.088,outer),U(0.038,0.032)]
        let bladePose=pivot.offset(Z*(end ? 0.024:-0.036))
        g.plate(bladePose,blade,end ? 0.059:0.038,j%2==0 ? darkJade:lightJade)
        for side:Float in [-1,1] {
            let a=bladePose.point(V(0.144,0.021*side,end ? 0.062:0.039))
            let b=bladePose.point(V(r-0.097,(outer-0.012)*side,end ? 0.062:0.039))
            g.bar(a,b,end ? 0.0081:0.0054,trim,7)
        }
        for k in 0..<(end ? 9:3) {
            let d=0.573+0.278*Float(k)
            let c=bladePose.offset(V(d,0,end ? 0.063:0.039))
            if end {g.setting(c,0.036,turquoise,gold,6,0.72)}
            else {g.ball(c.p,0.014,gold,8)}
        }
        if j==count {continue}
        let next=Float(j+1)/Float(count)
        let middle=(next+u)/2
        let slope=sqrtf(max(0.00009,sq(sinf(1.365/Float(count)))-sq(sinf(gap*0.5))))
        func panel(_ x:Float,_ v:Float)->V {
            let r=1.374+1.798*v
            let a=rib(u,r), b=rib(next,r)
            let valley=(a+b)*0.5-f.z*(r*slope)
            return x<0.5 ? mix(a,valley,2*x):mix(valley,b,2*x-1)
        }
        // Each half-pleat has a separate normal, but both carry the same painting.
        for i in 0..<2 {
            let start=g.vs.count
            let side=Float(i)
            g.patch(3,12,paper) {x,v in panel((x+side)*0.5,v)}
            for k in start..<g.vs.count {
                let uv=g.vs[k].uv
                let a=pi*0.5+1.262*(1-2*mix(u,next,(uv.x+side)*0.5))
                let r=1.374+1.798*uv.y
                g.vs[k].uv=U(r*cosf(a),r*sinf(a))
            }
        }
        g.wire(10,0.0071,gold,7){v in panel(0,v)+f.z*0.004}
        for v:Float in [0,0.087,0.927,1] {
            g.wire(10,0.0104,trim,7){x in panel(x,v)+f.z*0.008}
        }
        let p=rib(middle,1.413)
        g.ball(p-f.z*(slope*1.413),0.022,ivory,10)
    }
    let hub=f.offset(Z*0.124)
    g.cyl(hub,0.218,0.078,darkJade,70,bevel:0.03)
    g.torus(hub.offset(Z*0.078),0.201,0.025,gold,72,9)
    g.jewelCore(hub.offset(Z*0.084),0.148,lightJade,gold,20)
    let pendant=f.offset(V(0,-0.202,0.131))
    g.torus(pendant,0.104,0.022,trim,40,8)
    let sway=0.112*sinf(8.68*t)
    let end=V(1.21+0.41*open,-0.242+sway,-0.169)
    func strand(_ u:Float)->V {
        bez(pendant.p-Y*0.085,V(0.079,-0.71,-0.067),V(1.39,-0.181-sway,-0.283),end,u)
    }
    g.wire(38,0.027,coral,9){u in strand(u)}
    g.ball(end,0.092,trim,20)
    g.ball(end+X*0.112,0.109,lightJade,28)
    for j in 0..<47 {
        let q=hash(j+461)-0.5
        let theta=Float(j)*2.39996
        let len=0.62+0.234*hash(j+53)
        g.tapered(14,j%7==0 ? gold:coral,6){u in
            let radius=0.049+0.127*u
            let d=V(0.147+len*u,cosf(theta)*radius+0.161*sinf(2.81*u+4.6*t)*u,sinf(theta)*radius+q*0.032)
            return (end+d,0.012-0.006*u)
        }
    }
    // A breeze carries curled gilt leaves away from the pleats.
    for j in 0..<27 {
        let s=hash(j+461)>0.5 ? Float(1):Float(-1)
        let y=hash(j+90)*4.19-0.61
        let q=Float(j)*2.4
        let x=s*(1.09+hash(338+j)*2.44)+s*open*(1.35+0.33*sinf(q))
        let at=V(x,y+0.21*sinf(q+4*t)-0.47*t,-0.162+0.41*hash(j+27))
        let pose=Frame(at) * .rz(q+3.8*t) * .ry(1.83*t+q)
        let r=0.047+0.169*hash(j+613)
        g.patch(10,10,trim,pose){u,v in
            let x=2*u-1
            return V(x*0.34*sinf(pi*v),v-0.5,0.13*x*x+0.05*sinf(5*v))*r
        }
    }
}
