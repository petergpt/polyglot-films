import Darwin
import simd

// Intersect each polishing plane with the rest of the solid. Triangulation
// and optical traversal therefore agree even halfway through a cut.
struct Lap {
    var cuts=[Cut]()
    var raw=[Bool]()
    mutating func trim(_ n:V,_ r:Float,_ rawSurface:Bool=false) {
        let a=1/simd_length(n)
        cuts.append(Cut(n:n*a,r:r*a))
        raw.append(rawSurface)
    }
    func shape(_ index:Int)->[V] {
        let c=cuts[index]
        let center=c.n*c.r, u=perp(c.n)*3.3, v=cross(c.n,u)
        var face=[center-u-v,center+u-v,center+u+v,center-u+v]
        for (j,d) in cuts.enumerated() where j != index {
            var prev=face.last!
            var x=dot(prev,d.n)-d.r
            var out=[V]()
            for p in face {
                let y=dot(p,d.n)-d.r
                if (x>0) != (y>0) {out.append(mix(prev,p,x/(x-y)))}
                if y<=0 {out.append(p)}
                prev=p; x=y
            }
            if out.count<3 {return []}
            face=out
        }
        return face
    }
    func surface(_ g:Scene,_ pose:Frame,_ rough:Int,_ polish:Int,_ edge:Int,_ ior:Float=2.402,_ loss:V=V(0.058,0.021,0.009),_ dispersion:Float=0.078) {
        var optical=[Cut]()
        for k in cuts.indices {
            let border=shape(k)
            if border.count<3 {continue}
            let vertex=pose.point(border[0])
            var prev=border.last!
            let m=raw[k] ? rough:polish
            var area:Float=0
            for i in border.indices {
                let a=pose.point(prev)
                let b=pose.point(border[i])
                if i>1 {
                    let scale=simd_length(cross(a-vertex,b-vertex))
                    if scale>0.000001 {
                        g.facet(vertex,a,b,m)
                        area+=scale
                    }
                }
                if simd_distance(a,b)>0.031 && !raw[k] {
                    g.bar(a,b,0.00073,edge,5)
                }
                prev=border[i]
            }
            if area>0.000001 {optical.append(cuts[k])}
        }
        g.optic=Refractor(pose,optical,ior,loss,dispersion)
    }
}
func lapidary(_ g:Scene) {
    let t=g.time
    let turn=ease(0,0.736,t)
    let mount=ease(0.542,0.877,t)
    let tilt=ease(0.694,1.05,t)
    let az:Float = -1.98+0.87*t
    let angle=0.319+0.316*sinf(4.81*t)+1.253*tilt
    let aim=V(-0.123+0.228*turn,-0.083,-0.178+0.012*tilt-0.096*mount)
    let back=pol(az,cosf(angle),sinf(angle))*5.16
    g.lens.look(aim+back,aim,2.49-0.427*turn+1.017*tilt,0,0.73,-0.257)
    g.lens.frame=Frame(aim+back,normal:back,up:Z) * .rz(0.215-0.316*turn+0.109*tilt)
    g.light.key=unit(V(-0.254,-0.627,0.973))
    g.light.hue=V(0.727,1.012,1.374)
    g.light.sky=V(0.169,0.336,0.457)
    g.light.halo=V(0.074,0.147,0.19)
    g.light.fade=V(0.002,0.002,0.004)
    g.light.center=U(0.716-0.41*t,0.257+0.398*turn)
    g.light.bgSize=0.733
    g.light.yaw=0.27+0.92*t
    g.light.pitch=0.176+0.47*cosf(5.41*t)
    g.light.exposure=0.973
    g.light.wash=V(1.056,1.117,1.224)
    g.light.bloom=0.163
    g.light.ao=0.936
    g.light.shadow=0.45
    let stone=g.mat(V(0.145,0.198,0.237),0.457,0.382,.midnight,coat:0.72,s:5.14)
    let clear=g.mat(I,0,0.069,.refract)
    let rim=g.mat(V(0.64,0.758,0.815),0.65,0.138,.plain,coat:0.53,emit:0.092)
    let glints=g.mat(V(0.601,0.919,0.993),0.615,0.162,.crystal,coat:0.71,emit:0.31)
    let gold=g.mat(paleGold,0.965,0.113,.plain,coat:0.34)
    let warm=g.mat(richGold,0.96,0.162,.brushed,coat:0.26)
    let band=g.mat(rhodium,0.98,0.127,.plain,coat:0.68)
    let spin:Float=0.311+3.734*turn+0.25*t
    let loose:Float=1.0-ease(0.123,0.812,t)
    let pose=Frame.ry(-0.22*loose) * .rx(0.239*loose) * .rz(spin)
    g.local=pose
    var lap=Lap()
    // Initial asymmetric rough is larger than the finished brilliant.
    if t<0.684 {
        for j in 0..<11 {
            let a=Float(j)*tau/11
            let z=0.22*(hash(j+193)-0.5)
            lap.trim(pol(a,1,z),1.051+0.143*hash(367+j),true)
            let b=a+0.03+0.227*hash(643+j)
            let slope=0.31+0.59*hash(928+j)
            lap.trim(pol(b,slope,1),slope+0.297+0.132*hash(j+73),true)
            lap.trim(pol(a+0.224,slope,-1),0.928+0.137*hash(j+104),true)
        }
        lap.trim(unit(V(0.127,0.141,1)),0.834,true)
        lap.trim(unit(V(-0.018,-0.133,-1)),1.042,true)
    }
    func facet(_ n:V,_ r:Float,_ begin:Float,_ duration:Float,_ travel:Float) {
        let v=ease(begin,begin+duration,t)
        if v>0 {lap.trim(n,r+travel*(1-v))}
    }
    facet(Z,0.352,-0.097,0.266,0.592)
    for j in 0..<8 {
        let f=Float(j), a=f*pi/4
        let stage=Float((j*3)%8)/7
        let r=pol(a)
        let foot=pol(a,0.825,-1)
        facet(foot,0.865,0.041+0.112*stage,0.252,0.83)
        facet(r*0.806+Z,0.806,0.033+0.219*stage,0.214,0.81)
        facet(pol(a+pi/8,0.466,1),0.5942,0.26+0.171*stage,0.138,0.178)
        for sign:Float in [1,-1] {
            let o=a+sign*pi/16
            let girdle=pol(o)
            facet(girdle,0.980785,0.053+0.116*stage,0.284,0.43)
            facet(girdle*1.092+Z,1.071,0.347+0.117*stage,0.138,0.237)
            facet(girdle*0.891-Z,0.91389,0.299+0.14*stage,0.146,0.24)
        }
    }
    lap.surface(g,pose,stone,clear,rim)
    for j in 0..<804 {
        let u=(t+0.011-0.591*hash(j+57))/(0.172+0.18*hash(639+j))
        if u<0 || u>1 {continue}
        let a=tau*hash(j+116)
        let dr=0.779+1.73*u
        let scatter:Float = j%2==0 ? 0.738 : -1.181
        let z=scatter*(0.131+u*2.07)*hash(j+253)-0.23*sq(u)
        let p=pol(a+u*0.179,dr,z)
        let q=ease(0,0.142,u)*ease(1,0.61,u)
        let size=q*(0.002+0.029*fourth(hash(j+413)))
        if size>0.009 {
            let f=Frame(p) * .ry(8.2*u) * .rx(a+u*4.04)
            g.brilliant(f,size,j%7==0 ? warm : glints,3,1.387)
        }
        g.sparkle(p,max(0.002,size*0.77),V(0.687,0.891,1.41)*(q*sq(sinf(23*u+a))))
    }
    // The band rises under the stone. Six open claws curl over its edge.
    if t>0.537 {
        let drop = -2.16*(1-mount)
        let close=ease(0.826,0.972,t)
        let f=Frame(Z*drop) * .rz(4.045+0.25*t)
        let boss=f.offset(-Z*0.489)
        let shank=f.offset(-Z*2.478) * .rx(pi*0.5)
        g.torus(shank,1.427,0.132,gold,160,25)
        g.torus(shank.offset(Z*0.124),1.438,0.024,warm,160,10)
        g.torus(shank.offset(-Z*0.124),1.438,0.024,warm,160,10)
        g.torus(boss,0.637,0.053,warm,120,14)
        g.torus(f.offset(-Z*0.873),0.419,0.065,gold,120,14)
        for j in 0..<6 {
            let a=Float(j)*pi/3
            let base=pol(a,0.274,-1.057)
            let mid=pol(a,0.581,-0.504)
            let elbow=pol(a,1.239+0.451*(1-close),0.082)
            let tip=pol(a,0.918+0.419*(1-close),0.136)
            g.tapered(48,gold,14){v in
                let p=bez(base,mid,elbow,tip,v)
                return (f.point(p),0.073+0.014*cosf(v*6.72))
            }
            g.oval(f.offset(tip),V(0.091,0.091,0.094),gold,18,12)
            let bulb=f.offset(pol(a+pi/6,0.673,-0.474)) * .rz(a+pi/6) * .ry(1.49)
            g.setting(bulb,0.083,glints,band,6,0.89)
        }
        for s:Float in [-1,1] {
            for side:Float in [-1,1] {
                let a=V(s*1.224,0,-1.742)
                let b=V(s*1.158,side*0.071,-0.631)
                let c=V(s*0.573,side*0.431,-0.71)
                let d=V(s*0.367,side*0.448,-0.459)
                g.wire(49,0.042,gold,12){v in f.point(bez(a,b,c,d,v))}
                for k in 0..<13 {
                    let v=0.137+0.054*Float(k)
                    let p=bez(a,b,c,d,v)
                    let n=unit(V(1.47*s*(1-v),0.41*side,0.52+v*0.972))
                    let p0=Frame(f.point(p+0.037*n),normal:f.vec(n),up:f.y)
                    g.setting(p0,0.041,glints,band,6,0.91)
                }
            }
        }
    }
    for j in 0..<5 {
        let a=Float(j)*pi/4+pi*0.5
        let pulse=hump((t-0.602-0.086*Float(j))*23)
        if pulse>0 {g.sparkle(pose.point(pol(a,1.002,0.002)),0.061,V(4.1,5.16,6.27)*pulse,0.86)}
    }
    g.dust(151,V(0.621,0.75,1.027),3.53,754,0.617)
}
