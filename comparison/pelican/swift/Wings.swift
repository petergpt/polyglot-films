import Darwin
import simd

private struct Wing {
    let s:Scene, k:Ride, side:Float
    let opened:Float, bank:Float
    let lead:[V], trail:[V], compact:[V], tucked:[V]
    init(_ s:Scene,_ k:Ride,_ side:Float) {
        self.s=s;self.k=k;self.side=side
        let t=k.t+(side>0 ? -0.042:0.044)
        opened=step(2.978,3.61,t)*step(5.024,4.156,t)
        bank=0.067*sinf(7.05*t+side)*opened-0.064*k.jolt
        compact=[V(0.217,1.892,0.304),V(-0.072,2.058,0.323),
                 V(-0.409,2.109,0.349),V(-0.732,2.041,0.332),
                 V(-1.021,1.953,0.246),V(-1.19,1.882,0.175)]
        tucked=[V(-0.205,1.417,0.333),V(-0.58,1.337,0.322),
                V(-1.004,1.388,0.294),V(-1.389,1.463,0.217),
                V(-1.668,1.569,0.142),V(-1.856,1.741,0.095)]
        if side>0 {
            lead=[V(0.139,1.911,0.31),V(-0.018,2.247,0.642),
                  V(-0.152,2.422,1.017),V(-0.402,2.546,1.342),
                  V(-0.662,2.692,1.586),V(-0.856,2.902,1.899)]
            trail=[V(-0.625,1.468,0.676),V(-1.516,1.412,0.997),
                   V(-2.107,1.673,1.374),V(-2.448,2.143,1.877),
                   V(-2.068,2.754,2.095),V(-1.23,3.051,2.216)]
        } else {
            lead=[V(0.141,1.911,0.29),V(0.033,2.222,0.637),
                  V(0.072,2.532,0.881),V(0.15,2.894,1.202),
                  V(0.206,3.153,1.55),V(0.274,3.347,1.833)]
            trail=[V(-0.63,1.766,0.78),V(-1.483,2.029,1.163),
                   V(-1.722,2.745,1.638),V(-1.507,3.536,1.987),
                   V(-0.741,3.988,2.12),V(0.58,4.101,2.33)]
        }
    }
    func corner(_ u:Float,_ v:Float)->V {
        let t=k.t+(side>0 ? -0.042:0.044)
        let delay=0.071*u+0.102*v+0.018*sinf(7*u)
        let a=step(2.962,3.548,t-delay)*step(4.942,4.012,t-delay)
        let closed=mix(spline(compact,u),spline(tucked,u),v)
        let spread=mix(spline(lead,u),spline(trail,u),v)
        let high=sin(v*pi)
        let gust=0.098*high*step(0.027,0.67,a)*(1-0.81*step(0.67,0.921,u))
        let crosswind=(0.11*k.air+bank)*v
        var p=mix(closed,spread,a)
        p.z += high*mix(0.198-0.076*u,0.097,a)
        p.z += 0.227*sinf(a*pi)*u+bank*(1.1*u+0.3*v)
        p.z *= side
        p.y += gust+crosswind*(0.2+u)
        p.y += (min(0,k.roll*side)*1.44-0.043)*u*a
        p.y += 0.078*sinf(2.07*k.crank+side)*u*(1-a)
        p.y += a*(u+0.4*v)*bank*side
        p.y -= 0.094*sinf(pi*a)*v
        p.x += 0.139*sin(v*pi)*(1-a)
        p.x -= a*0.085*side*u*bank
        return k.rider(p)
    }
    func normal(_ u:Float,_ v:Float)->V {
        let d=corner(min(1,u+0.016),v)-corner(max(0,u-0.016),v)
        let e=corner(u,min(1,v+0.016))-corner(u,max(0,v-0.016))
        let n=unit(cross(d,e))
        let bias=mix(0.36,0.868,step(0.48,0.953,u))
        return unit(V(n.x*0.761,n.y*0.714,max(0,n.z)+bias))
    }
    func structure() {
        // A crown of muscle runs through the radius and the wrist. Its round
        // leading edge carries two shingled courses of white coverts.
        s.surface(49,28,.ivory,true) { u,v in
            let a=v*tau
            let end=0.717-0.328*u
            let f=(0.5-0.496*cosf(a))*end
            let thick=(0.114-0.071*u)*sinf(a)
            let n=normal(u,f)
            let p=corner(u,f)+n*(thick-0.042)
            return (p,mix(chalk,snow,f))
        }
        s.hose(40,13,.ivory) { u in
            let p=corner(u,0.057)+normal(u,0.044)*0.039
            return (p,0.047-0.031*u,snow)
        }
        for i in 0..<18 {
            let u=Float(i)/19
            let out=normal(u,0.123)
            let a=corner(u,0.042)+out*0.06
            let b=corner(u+0.074,0.257-0.075*u)+out*0.107
            let arch=out*(0.032-0.015*u)
            s.plume(a,b,out,arch,0.066,snow,2378+i,1)
        }
        let shoulder=k.rider(V(0.061,1.879,side*0.267))
        let angle:Float=opened*0.611-0.137
        s.oval(shoulder,V(0.232,0.191,0.166),oyster,.ivory,25,angle)
    }
    func course(_ row:Int,_ count:Int) {
        for i in 0..<count {
            let u=Float(i)/Float(count-1)
            let id=1947+i+row*93
            let a:Float,b:Float,height:Float
            let width:Float, shade:V, kind:Int
            switch row {
            case 0:
                a=0.244-0.066*u
                b=1+random(id)*0.047
                height=0.002
                width=mix(0.085,0.157,opened)*(1.025-0.317*u)
                shade=mix(chalk,mix(rgb(0x36455d),storm,step(0.19,0.716,u)),step(0.128,0.226,u))
                kind=2
            case 1:
                a=0.105
                b=0.866-0.344*step(0.18,0.86,u)+0.052*signed(id)
                height=0.087
                width=mix(0.104,0.151,opened)*(1-0.26*u)
                shade=mix(chalk,snow,random(id+7))
                kind=2
            case 2:
                a=0.041
                b=0.565-0.211*u+0.044*signed(id)
                height=0.113
                width=mix(0.09,0.116,opened)*(1-0.28*u)
                shade=mix(oyster,snow,random(id+7))
                kind=1
            default:
                a=0.009
                b=0.31-0.088*u+0.025*signed(id)
                height=0.128
                width=mix(0.082,0.104,opened)*(1-0.21*u)
                shade=snow
                kind=1
            }
            let cuff=step(0.233,0.786,u)*opened*(side>0 ? 1:0)
            let start=min(1,u+0.043*Float(row)*(1-1.978*cuff))
            let f=min(1,b)
            let n=normal(u,(a+f)*0.5)
            let wind=0.039*k.air*sinf(k.t*15+Float(i)*0.43+Float(row)*1.141)
            let flex=0.023*signed(id)+wind
            let flight=(row==0) ? 1:0
            let root=corner(start,a)+n*(height*0.723-0.026)
            let q=corner(u,f)
            let tipLean=unit(q-root)*(b-f+flex*Float(flight))
            let finger=Float(flight)*opened*step(0.41,0.98,u)
            let gap=n*(height*0.66+flex*0.51+finger*0.054)
            let variation=0.043*sinf(10.4*k.t+Float(i)*0.865)+0.019*signed(id)
            let tip=q+gap+tipLean+yAxis*(variation*finger)
            let middle=corner(mix(u,start,0.5),(a+f)*0.5)
            let lift=middle-mix(root,tip,0.5)+n*(height+0.012)
            let scoop=V(-0.071*finger,-0.038*finger,0)
            let twist=0.117*signed(id)+0.289*finger*side
            let reach=0.074*step(0.817,1,u)-0.025*peak((u-0.672)/0.179)
            let outer=V(0.068,reach,0.012)*finger
            s.plume(root,tip+outer,n,lift+scoop,width,shade,id,kind,twist,row==0)
        }
    }
}
func wing(_ s:Scene,_ k:Ride,_ side:Float) {
    let w=Wing(s,k,side)
    w.structure()
    w.course(0,18); w.course(1,18); w.course(2,19); w.course(3,17)
}
