import Darwin
import simd

// A tonearm is a rigid pivot, including counterweight, bridge, coils and
// cartridge. The cantilever remains tangent to the record after touchdown.
func groove(_ g:Scene) {
    let t=g.time
    let contact=ease(0.051,0.314,t)
    let follow=ease(0.291,1,t)
    let spin:Float = -20.94395*t
    let traverse:Float = -1.646-0.217*ease(-0.031,0.26,t)-0.237*follow
    let lift:Float = -0.108*(1-contact)
    let axis=Frame(V(3.362,2.981,0.434)) * .rz(traverse)
    let arm=axis * .ry(lift)
    let tip=arm.offset(V(3.431,0,-0.434))
    let origin=tip.p
    let slide=ease(0.009,0.536,t)
    let out=ease(0.621,1,t)
    let pull=1.27*(1-slide)+0.542*out
    let aim=origin+V(-pull+0.132,-0.161+0.277*slide,0.108+0.088*slide)
    let az:Float = -1.541+0.749*sinf(t*3.827)
    let back=pol(az,4.46-1.886*slide+1.104*out,2.979-2.264*slide+1.306*out)
    g.lens.look(aim+back,aim,2.441-1.366*slide+0.928*out,0,1.466+1.041*slide,0.042)
    g.lens.frame=Frame(aim+back,normal:back,up:Z) * .rz(-0.128+0.211*t)
    g.light.key=unit(V(0.762,0.34,0.921))
    g.light.hue=V(1.274,1.013,0.816)
    g.light.sky=V(0.393,0.522,0.754)
    g.light.fade=V(0.001,0.013,0.034)
    g.light.halo=V(0.089,0.127,0.282)
    g.light.bgSize=0.811
    g.light.center=U(0.717-0.28*slide,0.289)
    g.light.yaw=0.51+0.752*t
    g.light.pitch=0.107+0.33*cosf(t*5.2)
    g.light.exposure=0.91
    g.light.shadow=0.658
    g.light.bloom=0.127
    g.local=tip
    let record=g.mat(noir,0.567,0.161,.vinyl)
    let edge=g.mat(V(0.031,0.032,0.043),0.729,0.173,.plain,coat:0.74)
    let ebony=g.mat(V(0.009,0.012,0.021),0.651,0.19,.brushed,coat:0.32)
    let steel=g.mat(V(0.59,0.652,0.726),0.923,0.135,.brushed,coat:0.312)
    let gold=g.mat(V(0.91,0.517,0.167),0.918,0.124,.plain,coat:0.523)
    let bronze=g.mat(V(0.76,0.228,0.043),0.921,0.178,.brushed,s:2.69)
    let orange=g.mat(V(1.018,0.137,0.013),0.214,0.216,.plain,coat:0.883)
    let ruby=g.mat(V(0.834,0.013,0.006),0.376,0.163,.crystal,coat:0.987,emit:0.537)
    let diamond=g.mat(V(0.673,0.841,0.989),0.447,0.13,.crystal,coat:0.964,emit:0.27)
    let sky=g.mat(V(0.028,0.681,0.881),0.46,0.188,.plain,emit:0.264)
    let paper=g.mat(V(0.981,0.14,0.029),0.22,0.47,.paper,emit:0.218)
    let cream=g.mat(V(0.989,0.697,0.351),0.323,0.251,.plain,emit:0.302)
    let dark=g.mat(V(0.079,0.007,0.027),0.143,0.284,.plain)
    let wood=g.mat(V(0.072,0.017,0.009),0.416,0.263,.brushed,s:2.262)
    let silver=g.mat(rhodium,0.953,0.089,.plain,coat:0.563)
    let f=Frame.rz(spin)
    // Flywheel, rubber mat and stroboscope marks.
    g.patch(34,34,wood){u,v in V(13.4*(u-0.5),13.4*(v-0.5),-0.551)}
    g.cyl(Frame(-Z*0.481),3.711,0.287,steel,158,bevel:0.054)
    g.torus(Frame(-Z*0.224),3.676,0.041,gold,168,14)
    g.cyl(Frame(-Z*0.211),3.658,0.141,ebony,176,bevel:0.029)
    for j in 0..<143 {
        let a=Float(j)*tau/143
        let p=f.offset(pol(a,3.709,-0.341)) * .rz(a) * .ry(0.5*pi)
        g.oval(p,V(0.03,0.038,0.017),j%8==0 ? bronze:silver,9,5)
    }
    g.cyl(Frame(-Z*0.071),3.581,0.063,edge,176,bevel:0.013)
    g.patch(147,29,record,wrap:true){u,v in pol(u*tau,1+2.569*v)}
    g.torus(Frame(),3.548,0.011,edge,176,8)
    // A split sun surrounded by a radial fan of foil lines. No lettering.
    g.cyl(f.offset(-0.006*Z),1.051,0.022,paper,123,bevel:0.006)
    g.disk(f.offset(0.017*Z),0.87,dark,112)
    for r:Float in [0.428,0.476,0.874,0.997] {
        g.torus(f.offset(0.018*Z),r,0.007,cream,126,7)
    }
    for j in 0..<45 {
        let a=Float(j)*tau/45
        let f0=f * .rz(a)
        let reach:Float=j%3==0 ? 0.868:0.726
        g.facet(f0.point(V(0.489,-0.016,0.021)),f0.point(V(reach,0.172,0.021)),f0.point(V(0.489,0.016,0.021)),j%3==0 ? cream : paper)
    }
    for j in 0..<8 {
        let dy=Float(j-4)*0.084
        let r=sqrtf(0.4*0.4-dy*dy)
        let h=0.038-0.002*Float(j)
        g.plane(f.offset(V(0,dy,0.025)),r,h,j<4 ? orange:cream)
    }
    g.cyl(f.offset(0.023*Z),0.169,0.061,bronze,55,bevel:0.024)
    g.cyl(f.offset(0.059*Z),0.127,0.091,steel,62,bevel:0.021)
    g.screw(f.offset(0.151*Z),0.082,silver,ebony,0.461)
    // Gimbal and machined bearing.
    let support=Frame(V(axis.p.x,axis.p.y,-0.546))
    g.cyl(support,0.416,0.23,ebony,67,bevel:0.076)
    g.cyl(support.offset(0.226*Z),0.349,0.614,steel,67,bevel:0.031)
    g.cyl(support.offset(0.491*Z),0.381,0.122,bronze,64,bevel:0.021)
    g.cyl(support.offset(0.811*Z),0.331,0.281,ebony,67,bevel:0.081)
    g.torus(axis,0.264,0.042,steel,86,10)
    g.cyl(axis,0.156,0.209,bronze,44,bevel:0.027)
    g.screw(axis.offset(0.211*Z),0.108,silver,ebony,0.697)
    g.bar(arm.point(-1.013*X),arm.point(2.789*X),0.081,silver,48)
    for (x,r,d,m) in [(Float(-0.968),Float(0.237),Float(0.416),ebony),(-0.814,0.241,0.061,gold),(1.941,0.093,0.431,ebony),(2.31,0.112,0.071,gold),(2.45,0.101,0.135,steel)] {
        let p=arm.offset(x*X) * .ry(0.5*pi)
        g.cyl(p,r,d,m,41,bevel:0.016)
    }
    for i in 0..<13 {
        let d:Float=2.372+0.016*Float(i)
        g.torus(arm.offset(X*d) * .ry(pi*0.5),0.093,0.009,i%2==0 ? steel:ebony,36,8)
    }
    // Bridge, fastening bolts, suspension blocks and paired signal leads.
    let outline=[U(-0.914,-0.087),U(-0.612,-0.177),U(-0.083,-0.194),U(0.094,-0.122),U(0.111,0.086),U(-0.051,0.187),U(-0.682,0.174),U(-0.914,0.087)]
    g.plate(tip.offset(0.388*Z),outline,0.09,ebony)
    for k in 0..<outline.count {
        let a=outline[k], b=outline[(k+1)%outline.count]
        g.bar(tip.point(V(a.x,a.y,0.413)),tip.point(V(b.x,b.y,0.413)),0.012,gold,9)
        g.bar(tip.point(V(a.x,a.y,0.472)),tip.point(V(b.x,b.y,0.472)),0.008,steel,9)
    }
    for side:Float in [-1,1] {
        let q=tip.offset(V(-0.199,0.127*side,0.479))
        g.screw(q,0.048,steel,ebony,0.34*side+0.231)
        let rear=tip.offset(V(-0.626,0.082*side,0.478))
        g.screw(rear,0.037,bronze,ebony,0.81*side)
        for j in 0..<2 {
            let p=tip.offset(V(-0.441,side*0.062,0.262+0.071*Float(j)))
            let line=(side<0 ? [ruby,cream]:[sky,dark])[j]
            let v=tip.point(V(-0.821,0.039*side,0.409))
            let control0=p.point(V(-0.23,0.139*side,-0.107))
            let control1=p.point(V(-0.393,0.124*side,-0.061))
            g.wire(41,0.014,line,9){u in bez(p.p,control0,control1,v,u)}
            g.cyl(p * .ry(-pi*0.5),0.024,0.091,gold,15,bevel:0.009)
        }
    }
    let body=[U(-0.461,-0.119),U(-0.087,-0.147),U(0.046,-0.109),U(0.046,0.109),U(-0.087,0.147),U(-0.461,0.119)]
    g.plate(tip.offset(0.213*Z),body,0.177,orange)
    for k in body.indices {
        let a=body[k], b=body[(k+1)%body.count]
        let q=tip.point(V(a.x,a.y,0.222))
        let v=tip.point(V(b.x,b.y,0.222))
        g.bar(q,v,0.006,bronze,8)
        g.ball(q,0.006,bronze,6)
    }
    let nose=[U(-0.277,-0.103),U(-0.161,-0.128),U(0.019,-0.086),U(0.019,0.086),U(-0.161,0.128),U(-0.277,0.103)]
    g.plate(tip.offset(0.151*Z),nose,0.068,ebony)
    for i in 0..<9 {
        let a=Float(i)
        let h:Float=0.332+0.028*cosf(a*0.491)
        let x:Float = -0.417+0.037*a
        for side:Float in [-1,1] {
            let y=side*(0.126+0.0028*a)
            g.bar(tip.point(V(x,y,0.257)),tip.point(V(x,y,h)),0.008,bronze,7)
        }
    }
    let needle=tip.offset(V(0,0,0.029))
    let socket=tip.offset(V(-0.233,0,0.153))
    g.bar(socket.p,needle.p,0.013,silver,15)
    g.oval(socket,V(0.066,0.077,0.039),bronze,24,15)
    g.bar(socket.p,mix(socket.p,needle.p,0.461),0.023,ebony,17)
    g.brilliant(needle,0.039,diamond,8,0.816)
    g.torus(needle,0.038,0.004,gold,41,8)
    let face=tip.offset(V(0.047,0,0.301)) * .ry(pi*0.5)
    g.cyl(face,0.061,0.011,ebony,37,bevel:0.004)
    g.setting(face.offset(0.014*Z),0.037,ruby,gold,8,1.284)
    // Lift tab is a single bent polished rod with a small enamel thumb pad.
    g.wire(41,0.021,silver,12){u in
        tip.point(bez(V(-0.153,0.123,0.457),V(-0.129,0.388,0.532),V(-0.019,0.407,0.636),V(0.042,0.454,0.659),u))
    }
    g.oval(tip.offset(V(0.033,0.433,0.654)),V(0.104,0.051,0.029),ebony,21,10)
    let pulse=hump((t-0.319)*29.2)+0.207*contact*sq(sinf(22.81*t))
    if pulse>0 {g.sparkle(needle.point(V(0.021,0,-0.011)),0.036,V(1.687,2.088,2.41)*pulse,0.783)}
    for j in 0..<163 {
        let a=Float(j)*2.39996+spin
        let v=hash(j+813)
        let p=pol(a,1.161+2.27*v,0.001)
        let f=0.039+0.28*fourth(sinf(a*3+v*8))
        g.sparkle(p,0.002+0.006*hash(j+71),V(0.68,0.76,0.974)*f)
    }
}

