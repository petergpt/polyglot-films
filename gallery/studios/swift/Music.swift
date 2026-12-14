import Darwin
import simd

// Porcelain on a musical spindle. The silhouette is a continuous variably
// tapered sweep along the hip, knee, ankle, shoulder, wrist and palm paths.
func musicBox(_ g:Scene) {
    let t=g.time, reach=ease(0.04,0.69,t), relax=ease(0.67,1,t)
    let travel=reach-0.32*relax
    let tilt=0.108+0.51*travel
    let turn=0.017+8.40*t+0.68*sinf(t*3.81)
    let stage=Frame(V(0,-1.419,0)) * .rx(-pi*0.5)
    let figure=Frame.ry(turn)
    let waist=figure * .rx(tilt) * .rz(0.07+0.068*sinf(3.12*t))
    let center=V(-0.118*cosf(turn),0.38-0.51*ease(0,0.33,t)+0.12*relax,0)
    let eye=V(-0.32+0.52*t,-0.22+1.24*t,6.83)
    g.lens.look(center+eye,center,2.34+0.97*ease(0,0.32,t)+0.15*relax,0.069*cosf(t*4.31),2.18,0.01)
    g.light.key=unit(V(-0.74+0.71*t,0.81,0.91))
    g.light.hue=V(1.29,1.1,0.91)
    g.light.sky=V(0.52,0.62,0.92)
    g.light.fade=V(0.0056,0.0038,0.016)
    g.light.halo=V(0.045,0.081,0.163)
    g.light.center=U(0.44+0.09*sinf(t*5.52),0.38)
    g.light.bgSize=0.92
    g.light.exposure=0.748;g.light.bloom=0.101
    g.light.yaw=0.64*t;g.light.pitch = -0.61+0.43*t
    g.light.shadow=0.65;g.light.ao=0.78
    let porcelain=g.mat(V(0.797,0.553,0.373),0.064,0.309,.nacre,coat:0.31,emit:0.039)
    let hair=g.mat(V(0.094,0.041,0.017),0.56,0.255,.brushed,s:0.73)
    let pink=g.mat(V(0.721,0.211,0.31),0.16,0.19,.silk,coat:0.33,s:0.613)
    let pale=g.mat(V(0.965,0.593,0.604),0.14,0.27,.silk,coat:0.19,s:0.65)
    let pearl=g.mat(V(0.962,0.801,0.74),0.096,0.19,.nacre,coat:0.48)
    let gold=g.mat(V(0.932,0.55,0.196),0.963,0.148)
    let plum=g.mat(V(0.121,0.009,0.035),0.31,0.42,.velvet,s:2.53)
    let ruby=g.mat(V(0.47,0.019,0.071),0.289,0.157,.crystal,coat:0.39,emit:0.141)
    let bronze=g.mat(V(0.27,0.102,0.035),0.875,0.216,.brushed,s:0.891)
    // Elliptical section of the casket, with its winding spindle and pearls.
    g.cyl(stage.offset(-Z*0.226),1.869,0.18,plum,98,bevel:0.053)
    g.ring(stage.offset(-Z*0.102),1.818,0.219,0.232,bronze,168)
    g.torus(stage.offset(-Z*0.011),1.719,0.021,gold,192,8)
    g.torus(stage.offset(-Z*0.052),1.926,0.019,gold,182,8)
    g.cyl(stage.offset(-Z*0.067),0.596,0.078,bronze,88,bevel:0.016)
    g.torus(stage,0.538,0.023,gold,96,9)
    for j in 0..<62 {
        let a=Float(j)*tau/62
        let p=stage.point(pol(a,1.817,0.015))
        g.ball(p,0.065,j%5==0 ? ruby:pearl,16)
    }
    let key=Frame(V(1.93,-1.49,0)) * .ry(pi/2)
    g.cyl(key,0.058,0.363,gold,24)
    let wind=key.offset(Z*0.38) * .rz(2.03*t)
    for side:Float in [-1,1] {
        g.torus(wind.offset(X*0.124*side) * .rx(1.55),0.129,0.023,gold,32,7)
    }
    // Round the joint centerline while retaining its endpoint positions.
    func limb(_ p:[V],_ r:[Float],_ m:Int,_ sec:Int=12) {
        let num=(p.count-1)*3
        g.tapered(num,m,sec){ u in
            let a=u*Float(p.count-1)
            let i=min(Int(a),p.count-2)
            let f=a-Float(i)
            let p0=p[max(0,i-1)], p1=p[i],p2=p[i+1],p3=p[min(p.count-1,i+2)]
            let pos=bez(p1,p1+(p2-p0)/6,p2-(p3-p1)/6,p2,f)
            return (pos,mix(r[i],r[i+1],ease(0,1,f)))
        }
    }
    func leg(_ a:V,_ knee:V,_ ankle:V,_ toe:V) {
        let axis=unit(toe-ankle)
        let top=mix(a,knee,0.28)
        let mid=mix(a,knee,0.68)
        let calf=mix(knee,ankle,0.31)
        let foot=mix(ankle,toe,0.38)
        limb([a,top,mid,knee,calf,mix(knee,ankle,0.69),ankle,foot],
             [0.107,0.094,0.074,0.058,0.075,0.049,0.036,0.03],porcelain,16)
        let arch=figure.z*0.022
        limb([ankle-axis*0.044,ankle,foot+arch,mix(ankle,toe,0.73)+arch,toe,toe+axis*0.008],
             [0.019,0.047,0.046,0.055,0.031,0.009],pink,14)
        let st=unit(knee-ankle), ex=unit(cross(st,figure.x)),ey=unit(cross(st,ex))
        for side:Float in [-1,1] {
            g.wire(40,0.0074,pale,6){ q in
                let a=side*(0.32+q*7.61)
                let b=0.038+0.0084*q
                return ankle+st*(0.184*q)+ex*(b*cosf(a))+ey*(b*sinf(a))
            }
        }
    }
    let hip=figure.point(V(-0.078,-0.02,0))
    let knee=figure.point(V(-0.046,-0.63,0.02))
    let ankle=figure.point(V(0.004,-1.162,-0.011))
    leg(hip,knee,ankle,V(0,-1.401,0.001))
    let upper=figure.point(V(0.078,-0.02,0))
    let angle=0.485+1.147*travel
    let tibiaAngle=angle+0.79*(1-travel)+0.078
    let tibia=upper+figure.vec(unit(V(0.206,-cosf(angle),-sinf(angle))))*0.603
    let heel=tibia+figure.vec(unit(V(0.061,-cosf(tibiaAngle),-sinf(tibiaAngle))))*0.549
    let tip=heel+figure.vec(unit(V(0.073,-cosf(tibiaAngle-0.124),-sinf(tibiaAngle-0.124))))*0.229
    leg(upper,tibia,heel,tip)
    // Fluted porcelain bodice, sweetheart collar and gold lattice.
    let course:[V]=[V(-0.106,0.137,0.109),V(-0.056,0.19,0.135),V(0.015,0.177,0.116),V(0.136,0.112,0.089),V(0.23,0.126,0.104),V(0.317,0.157,0.129),V(0.412,0.174,0.142),V(0.493,0.178,0.101),V(0.528,0.19,0.078),V(0.565,0.124,0.068),V(0.59,0.072,0.063)]
    func corset(_ u:Float,_ v:Float)->V {
        let a=v*Float(course.count-1)
        let i=min(course.count-2,Int(a))
        let c=mix(course[i],course[i+1],a-Float(i)), theta=u*tau
        return waist.point(V(c.y*cosf(theta),c.x,c.z*sinf(theta)))
    }
    g.patch(52,40,pink,wrap:true){u,v in corset(u,v*0.73)}
    g.patch(52,12,porcelain,wrap:true){u,v in corset(u,0.73+v*0.27)}
    for j in 0..<9 {
        let u=Float(j)/9
        g.wire(22,0.0049,gold,6){v in corset(u+0.071*v*v,0.183+0.54*v)}
    }
    for j in 0..<27 {
        let p=corset(Float(j)/27,0.732)
        g.ball(p,0.0156,pearl,8)
    }
    for side:Float in [-1,1] {
        g.wire(16,0.011,pale){u in waist.point(V(0.135*side,0.434+0.106*sinf(pi*u),0.081-0.159*u))}
    }
    // Three separately modelled, pleated organza tiers.
    for j in 0..<3 {
        let q=Float(j)
        func fold(_ u:Float,_ v:Float)->V {
            let a=tau*u, scallop=cosf(a*13+0.87*q)
            let wave=sinf(24*a+2.41*v+q*1.69+0.31*cosf(t*8))
            let r=mix(0.105,0.478+0.041*q,v)+0.017*v*scallop+0.018*wave
            let y=0.104-v*(0.287-0.075*q)+v*wave*0.024+0.039*v*scallop
            let flare=0.218*travel*sinf(a)*v
            return figure.point(V(r*cosf(a),y-flare,r*sinf(a)))
        }
        g.patch(164,9,j==1 ? pink:pale,wrap:true){u,v in fold(u,v)}
        g.wire(206,0.0057,j==2 ? gold:pearl,6){u in fold(u,1)}
        for k in 0..<52 where j==2 {
            g.ball(fold(Float(k)/52,0.94),0.0085,pearl,8)
        }
    }
    // The shoulders are fixed to the torso. Reach comes from the elbow angle.
    for side:Float in [-1,1] {
        let s=waist.point(V(0.172*side,0.518,0))
        let h=side>0 ? travel:1-travel
        let upperArm=mix(V(0.96*side,0.108,-0.751),V(side*0.367,1.103,0.741),h)
        let lowerArm=mix(V(0.89*side,0.282,-0.49),V(-side*0.217,1.16,0.481),h)
        let e=s+waist.vec(unit(upperArm))*0.348
        let z=unit(waist.vec(lowerArm))
        g.ball(s,0.063,porcelain,16)
        let w=e+z*0.304
        let palm=w+unit(z+waist.z*0.45-waist.y*0.18)*0.068
        let a=mix(s,e,0.57)+waist.z*0.017
        limb([s,a,e,mix(e,w,0.31),w,palm],[0.0654,0.052,0.042,0.046,0.025,0.031],porcelain)
        let tx=unit(cross(z,waist.z))
        let finish=unit(z+waist.z*0.29-waist.y*0.28)
        for j in 0..<4 {
            let k=Float(j)-1.5
            let base=palm+0.012*k*tx
            let tip=base+finish*(0.062-0.006*abs(k))+tx*k*0.006
            limb([base,mix(base,tip,0.62)+0.002*waist.y,tip],[0.009,0.007,0.0029],porcelain,7)
        }
        let thumb=mix(palm,w,0.52)
        limb([thumb,thumb+tx*0.029*side+z*0.033,palm+tx*0.031*side+z*0.024],[0.012,0.012,0.006],porcelain,7)
    }
    // A raised nose and eyelids are sculpted into the fired porcelain.
    let neck=waist.point(V(0,0.53,0))
    let collar=waist.point(V(0,0.728,0.003))
    limb([neck,mix(neck,collar,0.55),collar],[0.078,0.055,0.061],porcelain,18)
    let head=Frame(collar,waist.x,waist.y,waist.z) * .rx(-0.64*tilt-0.098) * .ry(-0.36+0.24*sinf(t*4.6))
    let centerHead=head.offset(V(0,0.096,0.042))
    func face(_ u:Float,_ v:Float)->V {
        let a=(u-0.25)*tau, b=(v-0.5)*pi
        let y=sinf(b), w=cosf(b)
        let r=0.13*(0.911+0.089*y)
        let x = -r*w*sinf(a)
        let bridge=hump(x*43)*hump((y+0.253)*2.43)*max(cosf(a),0)
        let z=0.132*w*cosf(a)+0.022*bridge
        return centerHead.point(V(x,0.173*y,z))
    }
    g.patch(60,38,porcelain,wrap:true){u,v in face(u,v)}
    for side:Float in [-1,1] {
        g.wire(15,0.0037,hair,6){u in
            let x=0.152+0.068*u
            let q=side>0 ? x:0.50-x
            return face(q,0.479-0.009*sinf(pi*u))+centerHead.z*0.001
        }
        g.ball(centerHead.point(V(0.121*side,-0.033,0)),0.024,pearl,10)
    }
    g.wire(14,0.0049,pink,7){u in
        face(0.214+0.072*u,0.344-0.011*sinf(pi*u))+centerHead.z*0.001
    }
    let coif=centerHead.offset(V(0,0.042,-0.038))
    g.oval(coif,V(0.134,0.15,0.132),hair,40,24)
    for j in 0..<14 {
        let a=Float(j)*tau/14
        g.wire(22,0.0035,bronze,6) {u in
            let b=(u-0.49)*pi*0.833
            let q=a+0.43*u
            return coif.point(V(0.135*cosf(b)*cosf(q),0.151*sinf(b),0.133*cosf(b)*sinf(q)))
        }
    }
    let bun=coif.offset(V(0,0.111,-0.093))
    g.oval(bun,V(0.093,0.086,0.105),hair,32,18)
    g.torus(bun,0.094,0.012,gold,52,7)
    for i in 0..<13 {
        let a=0.1+Float(i)*2.94/12
        let pos=centerHead.point(V(0.128*cosf(a),0.136*sinf(a)+0.052,0.021))
        g.ball(pos,0.012+0.009*sinf(a),i==6 ? ruby:pearl,10)
    }
    // Out-of-focus stage lamps with suspended gilt flakes.
    for side:Float in [-1,1] {
        for j in 0..<5 {
            let x=side*(2.08+0.358*Float(j))
            let f=Frame(V(x,0,-2.513))
            g.patch(19,23,plum,f){u,v in
                let z=0.192*sinf(tau*u)
                return V(side*(0.375*u+0.391*v*v),6*v-3,z)
            }
            if j%2==0 {g.wire(24,0.02,bronze){u in f.point(V(side*0.391*u*u,6*u-3,0.196))}}
        }
        for ring in 0..<3 {
            let pos=V(side*(2.29+0.31*Float(ring)),0.73,-2.11)
            let f=Frame(pos)
            g.wire(42,0.014,gold,8){u in
                f.point(V(side*u*0.36,-0.76*u+0.26*sinf(pi*u)-0.16*Float(ring),0))
            }
            let tassel=f.point(V(side*0.36,-0.76-0.16*Float(ring),0))
            g.ball(tassel,0.042,gold,12)
            for j in 0..<7 {
                let a=Float(j)*tau/7
                let b=tassel+V(0,-0.23,0)+pol(a,0.038)
                g.bar(tassel,b,0.0077,bronze,6)
            }
        }
        for j in 0..<36 {
            let f=Float(j)/35
            let pos=V(side*(0.85+f*4.69),1.57-0.684*sinf(f*3.4),-3.09)
            let k=0.45+0.41*cosf(f*4.51+3.12*t)
            g.sparkle(pos,0.053,V(0.92,0.431,0.142)*k)
        }
    }
    for j in 0..<63 {
        let dx=hash(331+j)*9.72-4.86
        let dy=hash(181+j)*6.29-3.31
        let depth = -2.41-1.56*hash(j+221)
        let size=0.025+0.126*hash(j+281)
        let w=0.27+0.48*sq(sinf(Float(j)+t*3))
        let tint=mix(V(0.77,0.273,0.14),V(0.179,0.329,0.812),hash(j+351))
        g.sparkle(V(dx+0.13*sinf(t*3),dy,depth),size,w*tint*0.391)
    }
    g.dust(123,V(0.58,0.431,0.213),3.41,534,0.84)
}
