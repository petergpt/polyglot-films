import Darwin
import simd

// A moving watch cutaway. All mating wheels use the same module. Recoil in
// the balance is continuous, while the escape train advances in small ticks.
func moonWatch(_ g:Scene) {
    let t=g.time, pan=ease(0.06,0.93,t)
    let focus=V(-0.85+1.62*pan,-0.28+0.63*pan,0.29-0.15*pan)
    let dolly=V(-0.59+1.59*t,-4.6+3.25*t,5.5)
    g.lens.look(focus+dolly,focus,2.39+0.51*pan,0.208-0.38*t,4.4-2.5*t)
    g.light.key=unit(V(0.21-0.65*t,0.84,0.73))
    g.light.hue=V(1.27,0.964,0.72)
    g.light.sky=V(0.22,0.34,0.58)
    g.light.yaw=0.35-0.72*t;g.light.pitch=0.34*cosf(pi*t)
    g.light.bloom=0.083;g.light.exposure=0.74
    g.light.shadow=0.71;g.light.ao=1.48
    let steel=g.mat(V(0.67,0.674,0.72),0.93,0.294,.brushed,s:0.2)
    let chrome=g.mat(rhodium,0.98,0.156)
    let blue=g.mat(V(0.044,0.078,0.151),0.9,0.224,.brushed,s:1.3)
    let sky=g.mat(V(0.0082,0.019,0.089),0.57,0.18,.enamel,coat:0.21,b:V(0.015,0.033,0.075),s:2.9)
    let dark=g.mat(V(0.008,0.009,0.012),0.82,0.35,.hammered,s:2)
    let base=g.mat(V(0.083,0.055,0.044),0.77,0.29,.hammered,s:8.7)
    let gilt=g.mat(V(0.894,0.488,0.149),0.91,0.21,.brushed,s:0.73)
    let rose=g.mat(V(0.821,0.31,0.148),0.94,0.18,.brushed,s:0.34)
    let polished=g.mat(V(1,0.67,0.326),0.99,0.13)
    let garnet=g.mat(V(0.612,0.009,0.085),0.12,0.076,.crystal,coat:1.1,emit:0.082)
    let ivory=g.mat(V(0.72,0.616,0.442),0.22,0.31,.nacre,coat:0.9,emit:0.24)
    let glow=g.mat(V(1,0.56,0.196),0.69,0.27,.hammered,coat:0.44,emit:1.33,s:5)
    let night=g.mat(V(0.0031,0.0063,0.029),0.76,0.28,.brushed,s:0.8)
    let stars=g.mat(paleGold,0.78,0.17,emit:0.31)
    let dial=Frame(V(0.97,0.4,-0.144))
    g.patch(14,14,base){u,v in V(u*9-4.5,v*8-4,-0.504)}
    g.patch(18,18,dark){u,v in V(u*6.4-3.2,v*6.4-3.2,-0.28)}
    // Large recessed turning marks on the bedplate.
    for j in 0..<17 {
        let f=Frame(pol(Float(j)*2.39,0.94+1.02*hash(j+13),-0.243))
        g.ring(f,0.28,0.038,0.028,blue,40)
        g.screw(f,0.087,steel,dark,Float(j))
    }
    let tick=t*17
    let step=floorf(tick)+ease(0.2,0.63,frac(tick))
    let rate = -step*tau/45
    let balance=1.26*sinf(pi*tick+0.74)
    let hub=Frame(V(-0.99,-0.25,-0.052))
    let p:Float=0.035
    let wheels:[(V,Int,Float,Int,Int)]=[
        (O,49,rate,gilt,6),
        (pol(0.76,1.155),17,-rate*49/17+0.14,rose,4),
        (pol(1.72,1.3825),30,-rate*49/30+0.1,steel,5),
        (pol(2.79,1.26),23,-rate*49/23+0.04,rose,5),
        (pol(4.44,1.4875),36,-rate*49/36+0.075,gilt,6),
        (pol(-0.33,1.2075),20,-rate*49/20+0.15,chrome,4)
    ]
    for (k,wheel) in wheels.enumerated() {
        let (d,n,a,m,b)=wheel
        let f=hub.offset(d)
        let theta=atan2f(d.y,d.x)
        let phase=theta+pi-(pi-49*(theta-rate))/Float(n)
        g.cyl(f.offset(-Z*0.21),0.123,0.32,blue,20,bevel:0.022)
        g.cog(f * .rz(k==0 ? a:phase),n,p,min(0.105,Float(n)*0.00294),0.061,m,b)
        g.cyl(f.offset(Z*0.06),0.11,0.058,polished,32,bevel:0.013)
        if k%2==1 {g.screw(f.offset(Z*0.11),0.085,chrome,dark,a)}
        else {g.jewelCore(f.offset(Z*0.109),0.072,garnet,polished,14)}
    }
    for k in 0..<4 {
        let d=V(0.02+Float(k)*0.89,-1.21-0.08*cosf(Float(k)*2),-0.032)
        let f=Frame(d) * .rz(rate*(k%2==0 ? 0.81:-0.81))
        g.cog(f,k%2==0 ? 24:27,p,0.078,0.087,k%2==0 ? rose:gilt,5)
        g.screw(f.offset(Z*0.058),0.065,chrome,dark,0.21)
    }
    // Balance, inboard hairspring and pinned rim above the escape wheel.
    let top=hub.offset(Z*0.31)
    let q=top * .rz(balance)
    g.ring(q,0.649,0.089,0.104,gilt,104)
    g.torus(q.offset(Z*0.042),0.657,0.017,polished)
    g.cyl(top.offset(-Z*0.19),0.106,0.228,chrome,48,bevel:0.021)
    for j in 0..<16 {
        let f=q * .rz(Float(j)*tau/16)
        if j%4==0 {
            let spine=[U(0.061,-0.034),U(0.629,-0.041),U(0.63,0.045),U(0.059,0.071)]
            g.plate(f.offset(-Z*0.058),spine,0.059,rose)
        }
        let stud=f.offset(X*0.643+Z*0.059)
        g.screw(stud,0.025,chrome,dark,1.9*Float(j))
    }
    g.wire(430,0.008,blue,6){u in
        let a=tau*8.33*u+balance*(1-u)
        let radius=0.121+0.441*u+0.013*sinf(pi*u)*balance
        return top.point(pol(a,radius,0.058+0.006*u))
    }
    g.torus(top.offset(Z*0.103),0.128,0.032,chrome,48,9)
    g.jewelCore(top.offset(Z*0.118),0.106,garnet,polished,12)
    // Arched bridge, inset screw caps and engraved double hairlines.
    for k in 0...1 {
        let side:Float=k==0 ? 1:-1
        let origin=top.offset(V(0,0,0.164))
        func brace(_ u:Float,_ v:Float)->V {
            let x = -u*1.58
            let h=0.065+0.18*sq(u)+0.035*hump((u-0.18)*4)
            let y=side*(0.091+0.17*u+0.057*sinf(u*4.3)+h*v)
            return origin.point(V(x,y,-0.071*u+0.035*(1-v*v)))
        }
        g.patch(45,10,steel){u,v in brace(u,v*2-1)}
        for d:Float in [-0.82,0.82] {
            g.wire(42,0.008,polished,6){u in brace(u,d)+Z*0.008}
        }
        let fixed=Frame(brace(0.829,0))
        g.screw(fixed,0.094,blue,dark,side*0.87)
    }
    // Moon aperture. A dark disc glides through annularity and exposes
    // a second crescent on the opposite side of the miniature sun.
    g.cyl(dial,1.068,0.206,sky,120,bevel:0.053)
    g.ring(dial.offset(Z*0.158),0.964,0.170,0.14,steel,144)
    g.ring(dial.offset(Z*0.244),0.968,0.13,0.034,night,144)
    g.torus(dial.offset(Z*0.259),1.049,0.022,polished,132,8)
    g.torus(dial.offset(Z*0.263),0.884,0.017,polished,132,8)
    for i in 0..<60 {
        let f=dial * .rz(Float(i)*tau/60)
        let wide=i%5==0
        let o=f.offset(V(0.956,0,0.266))
        g.plane(o,wide ? 0.062:0.031,wide ? 0.011:0.005,wide ? ivory:polished)
        if wide {g.ball(o.point(V(-0.08,0,0)),0.016,ivory,8)}
    }
    let inner=dial.offset(Z*0.215)
    for i in 0..<76 {
        let a=tau*hash(444+i)-t*0.56, r=0.63+0.207*hash(78+i)
        let f=inner.offset(pol(a,r)) * .rz(t*0.78)
        let s=0.004+0.019*fourth(hash(159+i))
        g.ball(f.p,s,stars,8)
        if i%7==0 && s>0.009 {
            g.bar(f.point(-X*s*2),f.point(X*s*2),s*0.19,stars,6)
            g.bar(f.point(-Y*s*2),f.point(Y*s*2),s*0.19,stars,6)
        }
    }
    let sun=inner.offset(Z*0.024)
    g.oval(sun,V(0.482,0.482,0.029),glow,72,20)
    g.torus(sun,0.487,0.015,polished,108,8)
    for i in 0..<64 {
        let f=sun * .rz(Float(i)*tau/64+0.66*t)
        let width:Float=i%2==0 ? 0.021:0.009
        let len:Float=i%2==0 ? 0.639:0.562
        g.plate(f,[U(0.502,-width),U(len,0),U(0.502,width)],0.01,gilt)
    }
    let orbit=mix(-0.474,0.458,ease(0.16,0.98,t))
    let disc=sun.offset(V(orbit,0.017,0.056))
    g.cyl(disc,0.439,0.031,night,110,bevel:0.012)
    g.torus(disc.offset(Z*0.031),0.434,0.009,gilt,96,8)
    let pulse=hump((orbit+0.05)/0.15)
    g.sparkle(sun.point(V(0.443,0.08,0.113)),0.054,V(4,2.7,0.87)*pulse,1.31)
    // Perimeter of the watch and the ruby-headed central seconds hand.
    let rim=Frame(V(0,0,0.39))
    g.ring(rim,2.43,0.60,0.26,blue,192)
    g.ring(rim.offset(Z*0.119),2.43,0.421,0.047,ivory,184)
    g.torus(rim.offset(Z*0.16),2.196,0.028,polished,156,8)
    for i in 0..<120 {
        let f=rim * .rz(Float(i)*tau/120)
        let k=i%10==0
        g.plane(f.offset(V(2.32,0,0.151)),k ? 0.112:0.052,k ? 0.026:0.009,k ? dark:blue)
    }
    let center=Frame(V(0.008,-0.065,0.51))
    let hand=center * .rz(-0.79-2.98*t)
    g.plate(hand,[U(-0.52,-0.029),U(1.942,-0.013),U(2.099,0),U(1.943,0.013),U(-0.52,0.029)],0.035,polished)
    g.torus(hand.offset(V(-0.485,0,0.023)),0.102,0.022,rose,32,8)
    g.cyl(center.offset(-Z*0.43),0.098,0.52,gilt,48,bevel:0.018)
    g.jewelCore(center.offset(Z*0.11),0.069,garnet,polished,14)
}
