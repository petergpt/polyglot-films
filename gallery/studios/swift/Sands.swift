import Darwin
import simd

// Tangent double cone with a rounded throat and two blown spherical ends.
// Positive and negative Z use identical moulds. h is height from the neck.
private enum Bulb {
    static let m:Float=0.81
    static let join:Float=0.67
    static let throat:Float=0.078
    static let center=join*(1+m)
    static let r2=join*join*m*(1+m)+throat*throat
    static let foot:Float=1.867
    static func radius(_ h:Float)->Float {
        let x=abs(h)
        if x<join {return sqrtf(m*sq(x)+throat*throat)}
        return sqrtf(max(0,r2-sq(x-center)))
    }
    static func measure(_ h:Float)->Float {
        let x=min(join,h)
        var area=m*x*x*x/3+throat*throat*x
        if h>join {
            let a=join-center,b=h-center
            area+=r2*(h-join)-(b*b*b-a*a*a)/3
        }
        return area
    }
    static func height(_ amount:Float)->Float {
        var l:Float=0,h:Float=foot
        for _ in 0..<17 {
            let q=(l+h)*0.5
            if measure(q)>amount {h=q} else {l=q}
        }
        return (l+h)*0.5
    }
    // Return the frontmost surface point and normal, only if it precedes
    // the metal frame, visible grains and all other solid geometry.
    @inline(__always) static func hit(_ p:V,_ d:V,_ maxT:Float)->(Float,V) {
        let dd=dot(d,d)
        var t=maxT
        var n=O
        let a=dd-(1+m)*d.z*d.z
        let b=dot(p,d)-(1+m)*p.z*d.z
        let c=dot(p,p)-(1+m)*p.z*p.z-throat*throat
        let k=b*b-a*c
        if k>=0 && abs(a)>0.0000001 {
            let w=(-b-sqrtf(k))/a
            let q=p+d*w
            if w>0 && w<t && abs(q.z)<=join {
                t=w; n=q*V(1,1,-m)
            }
        }
        for s:Float in [-1,1] {
            let u=p-Z*(s*center)
            let v=dot(u,d)
            let k=v*v-dd*(dot(u,u)-r2)
            if k>=0 {
                let w=(-v-sqrtf(k))/dd
                let z=s*(p.z+d.z*w)
                if w>0 && w<t && z>=join && z<=foot {
                    t=w; n=u+d*w
                }
            }
        }
        return (t,unit(n))
    }
}
extension Studio {
    func hourGlassSkin(_ g:Scene) {
        let s=raster.screen
        let view=g.lens.frame
        let camera=view.p
        let rot=Frame.ry(g.light.yaw) * .rx(g.light.pitch)
        // Transmission blur samples a frozen half-bandwidth copy. Interior
        // rays at normal incidence retain the full-resolution grain detail.
        half.reduce(full)
        let pixels=full.data.p
        for y in 0..<h {
            let row=Float(y)+0.5
            for x in 0..<w {
                let col=Float(x)+0.5
                let d=s.ray(U(col,row))
                let i=x+w*y
                let hits=raster.samples.p[i]
                let limit=1/max(0.0001,max(hits.a.q,hits.b.q))
                let (t,n)=Bulb.hit(camera,d,limit)
                if t>=limit {continue}
                let ray=unit(d)
                let v=saturate(-dot(ray,n))
                let r=ray+2*v*n
                let spec=room.sample(rot.vec(r),0.091)
                let ghost=room.sample(rot.vec(unit(r-V(0.027,0.049,-0.026))),0.123)
                let ob=1-v, edge=sq(ob)
                let coeff=0.036+0.684*sq(edge)*ob
                let c=view.unvec(n)
                let dx:Float=0.036*Float(h)*ob
                let blurred=half.read((col-dx*c.x)*0.5-0.5,(row+dx*c.y)*0.5-0.5)
                let bulk=mix(pixels[i],blurred,0.077+0.69*edge)
                let trans=bulk*V(0.951,0.977,0.981)*(1-0.512*edge)
                let rim=0.433*hump(7.6*(v-0.17))+0.118*hump(10.2*(v-0.35))
                let shine=spec*(coeff*1.104)+ghost*(coeff*0.439)
                pixels[i]=trans+shine+V(0.553,0.851,1.216)*(rim+0.022*edge)
            }
        }
    }
}
func lastGrain(_ g:Scene) {
    let t=g.time
    let widen=ease(0.019,0.431,t)
    let close=ease(0.55,0.982,t)
    let aim=V(0.097-0.19*widen+0.014*close,0,0.041-0.031*widen-0.39*close)
    let yaw:Float = -1.89+0.63*t
    let back=pol(yaw,5.01+1.849*widen-1.628*close,0.919-1.58*widen+2.36*close)
    g.lens.look(aim+back,aim,1.842+3.917*widen-4.069*close,0,1.192,-0.18)
    g.lens.frame=Frame(aim+back,normal:back,up:Z) * .rz(-0.116+0.19*widen-0.172*close)
    g.light.key=unit(V(-0.351+0.643*t,-0.771,0.941))
    g.light.hue=V(1.15,0.892,0.643)
    g.light.sky=V(0.257,0.321,0.41)
    g.light.halo=V(0.066,0.173,0.141)
    g.light.fade=V(0.003,0.008,0.011)
    g.light.center=U(0.196+0.641*t,0.479)
    g.light.bgSize=0.511
    g.light.yaw=0.341-0.69*t
    g.light.pitch=0.01+0.34*sinf(4*t)
    g.light.exposure=0.777
    g.light.bloom=0.17
    g.light.shadow=0.72
    g.light.ao=0.91
    let gold=g.mat(V(0.994,0.537,0.152),0.963,0.137,.plain,coat:0.263)
    let brushed=g.mat(V(0.57,0.193,0.091),0.932,0.192,.brushed,s:2.97)
    let bronze=g.mat(V(0.231,0.082,0.022),0.93,0.219,.hammered,s:4.5)
    let glint=g.mat(paleGold,0.897,0.139,.plain,coat:0.612)
    let wood=g.mat(V(0.014,0.043,0.031),0.527,0.162,.brushed,coat:0.751,s:1.672)
    let gem=g.mat(V(0.011,0.413,0.166),0.334,0.147,.crystal,coat:0.896,emit:0.062)
    let sand=g.mat(V(0.993,0.523,0.128),0.436,0.363,.sunburst,emit:0.269)
    let quartz=g.mat(V(1.04,0.692,0.237),0.478,0.146,.crystal,coat:0.51,emit:0.898)
    let ruby=g.mat(V(1.23,0.049,0.012),0.37,0.139,.crystal,coat:0.982,emit:0.87)
    // Lathed lacquered bronze plates with inset cardinal stones and a
    // graduated armillary ring which advances as the upper bulb empties.
    for side:Float in [-1,1] {
        let f=Frame(Z*(1.813*side)) * .rx(side>0 ? 0:pi)
        g.cyl(f,0.583,0.189,bronze,96,bevel:0.044)
        g.torus(f,0.541,0.032,gold,96,10)
        g.cyl(f.offset(0.08*Z),1.257,0.22,wood,126,bevel:0.058)
        for k in 0..<2 {
            let h:Float=k==0 ? 0.113:0.272
            g.torus(f.offset(h*Z),1.233,0.034,brushed,126,12)
            g.torus(f.offset(h*Z),1.262,0.008,gold,126,8)
        }
        g.cyl(f.offset(0.27*Z),1.212,0.071,bronze,126,bevel:0.031)
        let dial=f.offset(0.077*Z)
        for v:Float in [0.689,0.711,0.97,0.988,1.157] {
            g.torus(dial,v,0.009,gold,96,6)
        }
        for j in 0..<32 {
            let theta=tau*Float(j)/32
            g.wire(18,0.007,bronze,5){u in
                let r=0.841+0.106*cosf(tau*u)
                return dial.point(pol(theta+0.069*sinf(tau*u),r,0))
            }
            g.ball(dial.point(pol(theta,0.841)),0.018,gold,6)
        }
        let a=f.offset(0.19*Z) * .rz((0.62+0.31*side)*t)
        for k in 0..<96 {
            let theta=Float(k)*tau/96
            let n=pol(theta)
            let h:Float=k%4==0 ? 0.059:0.024
            g.bar(a.point(n*1.258-Z*h),a.point(n*1.258+Z*h),0.0064,gold,5)
            if k%16==0 {
                let q=a.offset(1.258*n) * .rz(theta) * .ry(0.5*pi)
                g.setting(q,0.079,gem,gold,7,1.329)
            }
        }
        for j in 0..<36 {
            let a=Float(j)*tau/36
            g.ball(f.point(pol(a,0.58,0.058)),0.031,gold,7)
        }
    }
    for j in 0..<4 {
        let a:Float=[-0.251,0.54,pi-0.54,pi+0.251][j]
        let p=pol(a,1.074)
        let f=Frame(p) * .rz(a)
        g.cyl(f.offset(-1.879*Z),0.048,3.76,wood,19,bevel:0.017)
        for k in 0..<3 {
            let t0=Float(k)*tau/3
            g.wire(147,0.011,gold,6){u in
                f.point(pol(17*u+t0,0.05,-1.719+3.438*u))
            }
        }
        for side:Float in [-1,1] {
            let tip=f.offset(1.869*side*Z) * .rx(side<0 ? 0:pi)
            let shape=[U(0.114,0),U(0.107,0.063),U(0.081,0.109),U(0.07,0.224),U(0.093,0.262),U(0.083,0.326),U(0.068,0.421),U(0.061,0.578),U(0.052,0.616)]
            g.lathe(tip,shape,brushed,31)
            for i in [0,2,4,6,8] {
                let q=shape[i]
                g.torus(tip.offset(q.y*Z),q.x,0.013,gold,32,8)
            }
            let charm=tip.offset(0.348*Z)
            g.oval(charm,V(0.107,0.107,0.083),gem,24,15)
            g.torus(charm,0.108,0.016,glint,38,8)
        }
    }
    for j in 0..<3 {
        let h=Float(j-1)*0.041
        let r=Bulb.radius(h)
        g.torus(Frame(h*Z),r+0.006,0.009,j==1 ? brushed:glint,66,8)
    }
    // Invert the axial volume integral, then tilt the two free surfaces
    // toward their centers. Surface correction approximates a repose cone.
    let u=saturate(t/0.841)
    let remaining=0.537*(1-u)*(1-u*u*u)
    let amount=0.593-remaining
    let level=Bulb.height(remaining)
    let high=level+0.062*Bulb.radius(level)
    let low=Bulb.height(Bulb.measure(Bulb.foot)-amount)
    let depth=low+0.133*Bulb.radius(low)
    let r0=0.966*Bulb.radius(depth)
    let end=depth-0.43*r0
    let flow=ease(0.854,0.806,t)
    let beadRadius:Float=0.058
    let crest = -end*Z
    let release=max(0.035,high-0.144*Bulb.radius(high))
    func bead(_ time:Float)->V {
        let strike=ease(0.917,0.944,time)
        let fall=ease(0.813,0.938,time)
        let rise=0.064*hump((time-0.963)/0.025)
        let locus=mix(release,-end+0.039,sq(fall))
        return V(0.017*strike,0.014*strike,locus+rise)
    }
    let rubyCenter=bead(t)
    // The bulb has finished draining before the bead reaches the crest.
    // Find first contact on the descending arc, including the lateral drift.
    var before:Float=0.917, contact:Float=0.938
    if t>=before {
        for _ in 0..<17 {
            let mid=(before+contact)*0.5
            if simd_length_squared(bead(mid)-crest)>sq(beadRadius) {
                before=mid
            } else {contact=mid}
        }
    }
    let age=max(0,t-contact)*143
    let impact=ease(0,1.46,age)*ease(8.3,2.14,age)
    g.parameter=V(high,depth,impact)
    func pile(_ a:Float,_ u:Float)->V {
        let ripple=0.007*sinf(8*a+4.9*u-9*t)+0.006*sinf(17*a-11*t+8*u)
        let vibration=0.019*flow*sinf(31*u-113*t)
        let ring=0.019*impact*hump((u-0.046*age)*14.6)
        let dent=0.016*impact*hump(u*14.4)
        let z = -depth+r0*0.43*(1-u)+u*(ripple+vibration*(1-u))+ring-dent
        return pol(a,u*r0,z)
    }
    if level>0.002 {
        let r=0.966*Bulb.radius(high)
        g.patch(106,44,sand,wrap:true){u,v in
            let h=high*v
            return pol(tau*u,0.966*Bulb.radius(h),h)
        }
        g.patch(104,24,sand,wrap:true){u,v in
            let q=0.017*sin(tau*u*6+12*t+v*29)
            let h=high-0.24*r*sq(1-v)+q*v*(1-v)
            return pol(tau*u,r*v,h)
        }
    }
    g.patch(112,36,sand,wrap:true){u,v in
        let h=mix(depth,Bulb.foot,v)
        return pol(tau*u,Bulb.radius(h)*0.966,-h)
    }
    g.patch(123,59,sand,wrap:true){u,v in pile(tau*u,v)}
    for j in 0..<4310 {
        let f=Float(j)
        let phase=frac(hash(j+193)+t*(8.21+1.81*hash(j+327)))
        let toss=hash(j+99)
        let a=2.39996*f
        if j<913 {
            let h=phase*(0.307+0.763*phase)
            let z=0.007-(end+0.022)*h
            let keep=ease(0.826+0.068*h,0.794+0.068*h,t)
            if keep==0 {continue}
            let spread=(0.049-0.018*h+0.017*sq(h))*sqrtf(toss)
            let p=pol(a+0.067*h,spread,z)
            let scale=0.002+0.007*hash(j+761)
            let grain=V(2.29,0.913,0.118)
            g.sparkle(p,scale*keep,grain*(0.27+0.581*hash(j+83)))
            if j%4==0 {g.oval(Frame(p),V(0.006,0.006,0.013)*keep,quartz,5,4)}
        } else if j<1377 {
            if flow>0 {
                let flight=0.046+0.169*hash(j+503)
                let r=phase*(0.04+0.22*toss)
                let z = -end+4*phase*(1-phase)*flight-0.36*r
                let p=pol(a,r,z)
                g.sparkle(p,0.003+0.004*toss,V(2.68,1.071,0.154)*(flow*(1-phase)))
            }
            // A single burst, distinct from the continuous shower above.
            // Grains slip out from under the bead, then separate into arcs
            // with a common downward acceleration and land on the slope.
            let dt=age-1.67*sq(hash(j+227))
            let span=4.01+4.38*hash(j+503)
            if dt>0 && dt<span {
                let r=dt*(0.017+0.025*toss)+0.031*ease(0,1.21,dt)
                let arc=0.0099*dt*(span-dt)*ease(0.37,2.08,dt)
                let pt=pile(a,r/r0)+arc*Z
                let visible=ease(beadRadius-0.003,beadRadius+0.007,simd_distance(pt,rubyCenter))
                let gain=ease(0,0.79,dt)*ease(span,span-1.87,dt)*visible
                let size=0.0022+0.0041*hash(j+761)
                let light=0.42+0.83*hash(j+83)
                g.sparkle(pt,size,V(2.68,1.071,0.154)*(light*gain))
            }
        } else {
            let v=0.008+0.988*sqrtf(toss)
            let pt=pile(a,v)
            let pulse=0.21+0.61*sq(sinf(12.2*t+f))
            let color=V(1.973,0.803,0.143)
            let size=0.0027+0.007*hash(j+742)
            g.sparkle(pt+0.003*Z,size,color*(pulse*(0.62*flow+0.32)))
        }
    }
    g.ball(rubyCenter,beadRadius,ruby,23)
    g.sparkle(rubyCenter+0.052*unit(back),0.052,V(2.37,0.251,0.031)*(0.537+1.08*impact),0.47)
    for j in 0..<156 {
        let a=Float(j)*2.39996
        let v=hash(j+193)
        let p=V(9*hash(j+309)-4.5,2.17+v*2.31,5.03*hash(j+369)-2.491)
        let light=mix(V(0.024,0.283,0.153),V(0.632,0.172,0.043),hash(j+187))
        let gain=0.082+0.477*fourth(sinf(a+t*3.8))
        g.sparkle(p,0.007+0.121*fourth(hash(j+411)),light*gain)
    }
    g.dust(147,V(0.676,0.387,0.126),3.61,828,0.553)
}
