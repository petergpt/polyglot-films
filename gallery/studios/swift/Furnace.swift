import Darwin
import simd

// The gathering iron spins as the glass inflates. The final mouth and
// indentation are shaped by two jacks that track the changing neck radius.
func furnace(_ g:Scene) {
    let t=g.time
    let growth=ease(0.034,0.695,t)
    let pinch=ease(0.272,0.61,t)
    let cool=ease(0.31,0.983,t)
    let heat=1-cool
    let turn=7.6*t+1.12*sinf(t*3.11)
    let l=1.43+1.516*growth
    let snd=ease(0.774,1,t)
    let focus=V(0.105+0.112*growth,0.02,0)
    let eye=V(-1.729+2.84*t,1.414-1.781*t,6.17)
    g.lens.look(eye+focus,focus,1.856+1.064*growth-0.36*snd,-0.21+0.33*t,1.26,-0.41)
    g.light.key=unit(V(0.58,0.471,0.875))
    g.light.hue=V(1.391,0.814,0.569)
    g.light.sky=V(0.223,0.291,0.408)
    g.light.fade=V(0.004,0.001,0.002)
    g.light.halo=mix(V(0.376,0.042,0.005),V(0.087,0.009,0.047),cool)
    g.light.center=U(0.73,0.48)
    g.light.bgSize=0.61
    g.light.yaw = -0.451+0.59*t;g.light.pitch=0.62*cosf(t*3.95)
    g.light.shadow=0.43;g.light.ao=0.761
    g.light.wash=V(1.14,0.886,0.719)
    g.light.exposure=0.768;g.light.bloom=0.089+0.115*heat
    g.parameter=V(heat,0.68*growth,0)
    let ref=Frame(V(-0.64-0.74*growth,-0.028+0.051*sinf(5.3*t),0)) * .rz(0.073-0.148*growth)
    let f=ref * .rx(turn)
    let rod=g.mat(V(0.27,0.19,0.134),0.931,0.36,.brushed,s:1.43)
    let charcoal=g.mat(V(0.064,0.042,0.033),0.862,0.273,.hammered,s:2.87)
    let rim=g.mat(V(0.871,0.479,0.189),0.994,0.14,.brushed,s:1.73)
    let hot=g.mat(V(0.947,0.092,0.001),0.132,0.187,coat:0.77,emit:0.92+1.84*heat)
    let body=g.mat(I,0.32,0.143,.body,coat:1.18,emit:0.046)
    let cane=g.mat(V(0.978,0.481,0.157),0.22,0.162,.jewel,coat:1.24,emit:0.057+0.764*heat)
    let back=g.mat(V(0.082,0.033,0.012),0.31,0.73,.hammered,s:7.156)
    let band=g.mat(V(0.164,0.022,0.007),0.81,0.318,.hammered,s:3.11)
    let pipe=f * .ry(pi*0.5)
    g.cyl(pipe.offset(Z*(-5.17)),0.114,5.284,rod,47,bevel:0.039)
    for k in 0..<11 {
        let z = -0.08-Float(k)*0.096
        g.torus(pipe.offset(Z*z),0.117,0.014,k%3==0 ? charcoal:rod,42,8)
    }
    g.cyl(pipe.offset(-Z*0.161),0.177,0.219,charcoal,52,bevel:0.026)
    g.torus(pipe,0.178,0.018,hot,70,9)
    func rad(_ v:Float)->Float {
        let start=0.126*(1-v)+0.446*powf(max(0,sinf(pi*v)),0.59)
        let belly=0.87*powf(max(0,1-sq((v-0.66)/0.34)),0.46)
        let collar=0.194+0.039*sinf(v*3)
        let shape=mix(collar,belly,ease(0.31,0.53,v))
        let curve=mix(0.839*powf(max(0,sinf(pi*v)),0.53)+0.074*(1-v),shape,pinch)
        return mix(start,curve,growth)
    }
    func surface(_ u:Float,_ v:Float,_ expand:Float=0)->V {
        let a=u*tau
        let h=rad(v)
        let twist=2.83*v*growth
        let rib=cosf(a*12+twist*12)
        let scallop=0.024*growth*h*sq(rib)
        let r=h+scallop+expand
        let z=sinf(a)*r
        let x=v*l
        let y=cosf(a)*r
        let sag=0.059*sinf(pi*v)*(1-growth)
        return f.point(V(x,y,z))-Y*sag
    }
    g.patch(286,111,body,wrap:true){u,v in surface(u,v)}
    for k in 0..<12 {
        let d=Float(k)/12
        g.tapered(86,cane,7){u in
            let v=0.013+0.978*u
            let x=d-(1.388+0.68*growth)*v/tau
            return (surface(x,v),0.0069+0.0061*growth*sinf(pi*u))
        }
    }
    for k in 1...4 {
        let v=Float(k)*0.041
        g.wire(68,k==1 ? 0.016:0.007,cane,7){u in surface(u,v,0.001)}
    }
    // Darkened steel jacks close around the neck and retreat as the canes cool.
    let apply=ease(0.083,0.26,t)*(1-ease(0.58,0.81,t))
    let r=rad(0.24)+0.049+1.91*(1-apply)
    for side:Float in [-1,1] {
        let contact=ref.point(V(0.24*l,side*r,0))-Y*(0.059*sinf(pi*0.24)*(1-growth))
        let pivot=ref.point(V(-0.74,side*(r+0.36),-0.081))
        let heel=ref.point(V(-2.76,side*(r+0.62),-0.12))
        g.tapered(25,rod,10){u in
            let p=bez(heel,mix(heel,pivot,0.71),pivot,contact,u)
            return (p,0.051+0.052*(1-u))
        }
        g.bar(contact-ref.z*0.291,contact+ref.z*0.291,0.053,charcoal,18)
        if apply>0.96 {
            g.sparkle(contact,0.049,V(2.47,0.456,0.074)*apply,0.51)
        }
    }
    // Firebox, ribs and concentric terracotta refractory lining.
    let kiln=Frame(V(3.79,1.44,-3.97)) * .ry(-0.51)
    let hearth=g.mat(V(0.64,0.038,0.003),0.39,0.33,.hammered,emit:0.47*heat+0.127,s:1.873)
    for k in 0..<4 {
        let a=Float(k)
        let q=kiln.offset(Z*(-0.46*a))
        let r=1.638-0.168*a
        let n=22-k*2
        for j in 0..<n {
            let theta=Float(j)*tau/Float(n)+a*0.29
            let angle=0.49*tau/Float(n)
            let height=0.39+0.067*hash(315+k*37+j)
            let width=0.31+0.11*hash(651+j)
            let v=r*tanf(angle),w=(r+width)*tanf(angle)
            let brick=[U(r,-v),U(r+width,-w),U(r+width,w),U(r,v)]
            let m=k==0 ? (j%3==0 ? back:band):hearth
            g.plate(q * .rz(theta),brick,height,m)
        }
    }
    g.disk(kiln.offset(-Z*1.941),1.478,hot,64)
    for j in 0..<71 {
        let a=Float(j)*2.97
        let r=1.21*sqrtf(hash(87+j))
        let c=kiln.point(pol(a,r,-1.52+0.21*sinf(7*t+a)))
        let radius=0.08+0.15*hash(341+j)
        g.sparkle(c,radius,V(1.7,0.323,0.029)*(0.83+0.167*sinf(a+23*t)))
    }
    let worktop=Frame(V(0,-1.92,-2.6)) * .rx(-pi/2)
    g.plane(worktop,7,3,back)
    for j in 0..<93 {
        let x=hash(720+j)*8-4, z=hash(817+j)*1.74
        let c=V(x,-1.847,z-2.62)
        g.oval(Frame(c),V(0.106,0.067,0.15)*hash(j+177),j%3==0 ? hearth:charcoal,8,6)
    }
    let post=Frame(V(-3.28,0,-2.119))
    for j in 0..<3 {
        let x=Float(j)*0.49
        g.bar(post.point(V(x,-3,0)),post.point(V(x,3,0)),0.104,charcoal,20)
        for i in 0..<6 {
            let y=Float(i)*0.78-2.0
            g.torus(post.offset(V(x,y,0)) * .rx(pi*0.5),0.119,0.019,rim,20,7)
        }
    }
    for j in 0..<207 {
        let age=frac(hash(j+331)+t*(0.71+0.34*hash(762+j)))
        let x=(hash(j+157)-0.47)*6.48+0.163*sinf(5*age+Float(j))
        let y=age*4.83-2.415
        let z = -1.47+2.18*hash(j+783)
        let p=V(x,y,z)
        let strength=hump((age-0.5)*2)*(0.22+heat*0.81)
        let d=0.004+0.019*sq(hash(j+992))
        g.sparkle(p,d,V(3.41,0.93,0.148)*strength,0.23)
    }
}
