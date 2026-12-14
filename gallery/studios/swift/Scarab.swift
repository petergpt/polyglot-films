import Darwin
import simd

// The brooch is made in its own reference frame. The champlevé and
// individual beads share the same shell functions as the opening covers.
func scarab(_ g:Scene) {
    let t=g.time, lift=ease(0.12,0.73,t), flex=ease(0.33,0.89,t)
    let hover=ease(0.57,0.94,t)
    let kick=sinf(7.8*t-4.1)*0.065*flex
    let fly=flex*sinf(15.4*t)
    let open=lift-kick
    let spin=0.34-0.57*t+0.061*sinf(t*5.5)
    let pose=Frame(V(0,0.02,hover*0.38)) * .rz(spin) * .rx(-0.07+0.19*hover+0.038*fly) * .ry(0.208*cosf(5.3*t))
    let target=V(0,0.058-0.054*lift,0.245+hover*0.38)
    let view=V(-3.1+5.2*t,-2.54+3.3*t,8.3)
    g.lens.look(view+target,target,3.47+0.49*lift-0.15*hover,0.17-0.34*lift,1.28,0.02)
    g.light.key=unit(V(-0.67+0.48*t,0.58,1.21))
    g.light.yaw = -0.35+1.32*t
    g.light.pitch=0.42*cosf(t*3.6)
    g.light.sky=V(0.33,0.56,0.66)
    g.light.hue=V(1.16,0.98,0.77)
    g.light.fade=V(0.0008,0.0017,0.0039)
    g.light.halo=V(0.021,0.096,0.126)
    g.light.center=U(0.63,0.29)
    g.light.bgSize=0.74
    g.light.bloom=0.105
    g.light.exposure=0.88
    g.light.ao=1.23
    let gold=g.mat(richGold,0.96,0.14,.brushed,s:1.53)
    let edge=g.mat(paleGold,1,0.079)
    
    let blue=g.mat(V(0.008,0.39,0.248),0.42,0.126,.enamel,coat:1.33,b:V(0.009,0.045,0.41),s:25)
    let sea=g.mat(V(0.011,0.32,0.32),0.41,0.11,.enamel,coat:1.1,b:V(0.016,0.085,0.15),s:11)
    let body=g.mat(V(0.009,0.036,0.04),0.78,0.16,.enamel,coat:0.83,b:V(0.047,0.03,0.064),s:14)
    let wing=g.mat(V(1.0,0.29,0.048),0.49,0.28,.vein,coat:0.74,emit:0.088,b:V(0.63,0.48,0.17),s:23)
    let pearl=g.mat(V(0.76,0.63,0.43),0.07,0.21,.nacre,coat:1.7)
    let rubies=g.mat(V(0.58,0.008,0.017),0.26,0.05,.jewel,coat:0.76,emit:0.049)
    let cyan=g.mat(V(0.01,0.57,0.44),0.33,0.078,.jewel,coat:0.72,emit:0.056)
    let eyes=g.mat(V(0.003,0.006,0.009),0.67,0.16,.eye,coat:1.33,b:V(0.142,0.069,0.017),s:26)
    let hatch=g.mat(V(0.007,0.11,0.079),0.53,0.18,.enamel,coat:0.8,b:V(0.008,0.032,0.11),s:6)
    g.oval(pose.offset(V(0,-0.31,-0.055)),V(0.533,0.992,0.231),body,48,26)
    // Abdomen is a stack of convex enamel scutes with turned gold rims.
    for j in 0..<8 {
        let v=Float(j)/7
        let y = 0.31-1.53*v
        let r=0.543*sqrtf(1-sq((y+0.32)/1.022))
        let f=pose.offset(V(0,y,0.084))
        g.oval(f,V(r,0.161,0.38*r),hatch,32,14)
        g.wire(32,0.012,edge,7) { a in
            f.point(V(r*sinf((a-0.5)*pi),-0.065-0.033*sinf(pi*a),0.365*r*sinf(pi*a)+0.007))
        }
    }
    // A column of jewels becomes visible inside the moving hinges.
    for j in 0..<6 {
        let v=Float(j)/5
        let y = 0.11-1.12*v, z=0.303-0.062*sq(v)
        let f=pose.offset(V(0,y,z)) * .rz(0.37+0.55*t*(j%2==1 ? 1 : -1))
        g.setting(f,0.089-0.033*v,j==2 ? rubies:cyan,edge,6)
    }
    g.oval(pose.offset(V(0,0.695,0.125)),V(0.57,0.402,0.333),sea,56,26)
    g.oval(pose.offset(V(0,1.035,0.126)),V(0.401,0.326,0.271),body,48,24)
    for side:Float in [-1,1] {
        let fx=side
        func p(_ x:Float,_ y:Float,_ z:Float)->V { pose.point(V(x*fx,y,z)) }
        // Elbowed legs, wrapped joints, split feet and tapered antennae.
        for k in 0..<3 {
            let v=Float(k), q=1-v
            let pull=flex*(0.15+0.043*sinf(t*11+v*2.1))
            let knee=V(0.84+pull,0.68-0.61*v+q*0.17,-0.175+0.16*hover)
            let shin=V(k==0 ? 0.92:1.05,0.74-0.755*v+0.365*q,-0.114+0.29*hover)
            let foot=V(k==0 ? 1.18:1.26,shin.y+q*(0.152+0.6*pull),-0.26+0.4*hover)
            let root=V(0.29,0.62-0.54*v,-0.069)
            for (k1,pair) in [(root,knee),(knee,shin),(shin,foot)].enumerated() {
                let window=Float(k1)
                let a=pair.0, b=pair.1
                g.tapered(9,k1==1 ? body:gold,10){ u in
                    let v=mix(a,b,u)+V(0.016,-0.03,0.023)*sinf(pi*u)
                    let r=(0.044+0.015*sinf(3.5*u))*(1-0.22*window)
                    return (p(v.x,v.y,v.z),r)
                }
                g.ball(p(a.x,a.y,a.z),0.068-window*0.011,edge,14)
            }
            for s:Float in [-1,1] {
                g.tapered(8,edge,8){ u in
                    let a=foot+V(0.082*u,0.097*q*u+0.042*s*u,0.021*sinf(5*u))
                    return (p(a.x,a.y,a.z),mix(0.028,0.004,u))
                }
            }
        }
        let antennaAngle=0.32*sinf(8.4*t+side)+0.24*flex
        func antenna(_ u:Float)->V {
            p(0.17+0.64*u+0.055*sinf(pi*1.5*u),1.207+0.32*sinf(u*2.67)+0.13*antennaAngle*u,0.128+0.155*u+0.24*u*antennaAngle)
        }
        g.tapered(32,gold,9) { (antenna($0),mix(0.033,0.012,$0)) }
        for j in 0..<8 {g.ball(antenna(Float(j+1)/9),0.022,edge,8)}
        g.oval(Frame(antenna(1)) * .rz(side*(-0.66)),V(0.094,0.043,0.044),gold,20,10)
        let eye=Frame(p(0.299,1.122,0.273)) * .rz(-0.2*side) * .ry(side*0.53)
        g.oval(eye,V(0.137,0.157,0.117),eyes,32,20)
        g.wire(40,0.015,edge){ u in eye.point(V(cosf(tau*u)*0.136,sinf(tau*u)*0.157,0.015)) }
        for i in 0..<3 {
            let j=Float(i)
            g.wire(28,i==0 ? 0.014:0.009,gold){u in
                let q=mix(0.016,1.49,u)
                let az=0.07+j*0.42+0.53*u
                return p(0.572*sinf(q)*sinf(az),0.695+0.406*sinf(q)*cosf(az),0.125+0.341*cosf(q))
            }
        }
        // Fold-out foil with a central spar and a fan of vein relief.
        let unfold=flex+0.028*fly
        let root=pose.offset(V(side*0.215,0.39,0.195)) * .rz(side*(0.09+0.748*unfold)) * .ry(side*(0.12*fly)) * .rx(-0.095*hover)
        func vane(_ u:Float,_ v:Float)->V {
            let length=mix(1.42,2.47,unfold)
            let width=mix(0.105,0.328,unfold)*powf(max(0,sinf(pi*v)),0.51)*(0.54+0.82*v)
            let x=(2*u-1)*width+0.113*sinf(v*3.1)
            let z=0.026*sinf(v*6.4)+0.045*(1-sq(u*2-1))+0.105*fly*v*v
            return root.point(V(side*x,-v*length,z))
        }
        g.patch(16,48,wing) {u,v in vane(u,v)}
        for k in 0...2 {
            g.wire(40,k==1 ? 0.012:0.018,edge,8){u in vane(Float(k)*0.5,u)}
        }
        for j in 0..<13 {
            let a=0.09+0.055*Float(j)
            for sign:Float in [-1,1] {
                g.wire(11,0.0055,gold,6) { u in vane(0.5+0.5*sign*u,a+0.17*u+0.054*u*u)+pose.z*0.004 }
            }
        }
        // Covers rotate about two physical pivots, then pitch toward the key.
        let hinge=V(side*0.137,0.448,0.342)
        let f=pose.offset(hinge) * .rz(side*(1.34*open)) * .ry(side*(-0.39*open)) * .rx(-0.054*open)
        func shell(_ u:Float,_ v:Float,_ h:Float = 0)->V {
            let theta=1.53*u
            let y=0.449-1.835*v
            let rad=sqrtf(max(0.0001,1-sq((y+0.35)/1.045)))
            let r=0.741*rad
            let x=0.014+r*sinf(theta)
            let z=0.067+0.536*rad*cosf(theta)
            let n=unit(V(side*sinf(theta),-0.46*v,cosf(theta)))
            return f.point(V(side*x,y,z)-hinge+n*h)
        }
        g.patch(35,58,blue){u,v in shell(u,v)}
        for i in 0...1 {
            g.wire(68,0.021,gold,9){v in shell(Float(i),v)}
            g.wire(64,0.008,edge,6){v in shell(i==0 ? 0.045:0.946,v,0.005)}
            g.wire(32,0.019,gold,8){u in shell(u,Float(i))}
        }
        for j in 1..<20 {
            let a=Float(j)/21
            g.ball(shell(0.069,a,0.016),0.016,edge,8)
        }
        for k in 1...6 {
            let v=Float(k)/7
            g.wire(32,0.0077,gold,7){u in
                let x=mix(0.35,v*0.85+0.045,sqrtf(u))
                let y=0.078+u*0.673+0.08*(1-v)*sinf(pi*u)
                return shell(x,y,0.009)
            }
        }
        for k in 0..<2 {
            let r=Float(k)*0.045
            g.wire(60,k==0 ? 0.014:0.006,edge,8){u in
                let a=tau*u
                return shell(0.386+(0.216+r)*sinf(a),0.68+(0.155+r)*cosf(a),0.017)
            }
        }
        for j in 0..<15 {
            let a=Float(j)*tau/15
            g.ball(shell(0.386+0.184*sinf(a),0.68+0.136*cosf(a),0.022),0.021,pearl,9)
        }
        let c=shell(0.386,0.68,0.021)
        let axis=unit(shell(0.386,0.65)-shell(0.386,0.71))
        let east=unit(shell(0.421,0.68)-shell(0.351,0.68))*side
        let mount=Frame(c,normal:cross(east,axis),up:axis)
        g.setting(mount,0.115,rubies,edge,9,1.47)
        g.ball(p(0.193,0.425,0.443),0.093,gold,18)
        g.setting(Frame(p(0.193,0.425,0.523)),0.059,cyan,edge,6)
        let shimmer=hump((t-(0.57+side*0.22))/0.12)
        if shimmer>0 { g.sparkle(mount.point(V(-0.06,0.074,0.075)),0.036,V(3,2.4,1.73)*shimmer,1.02) }
    }
    g.jewelCore(pose.offset(V(0,0.683,0.458)),0.186,rubies,gold,22)
    g.setting(pose.offset(V(0,1.21,0.364)),0.074,cyan,edge,8)
    g.dust(270,V(0.54,0.39,0.16),3.73,180,0.54)
    for j in 0..<24 {
        let a=Float(j)*2.41+0.33*t
        let p=pol(a,2.13+1.13*hash(j+51),-1.6)
        let tint=mix(V(0.08,0.13,0.18),V(0.3,0.226,0.079),hash(229+j))
        g.sparkle(p,0.03+0.114*hash(j+71),tint*0.043)
    }
}
