import Darwin
import simd

// A bead strikes the water, driving a trough, annular sheet, broken rim,
// detached drops, capillary train and a delayed vertical jet.
func pearlDrop(_ g:Scene) {
    // The optical reflection and the visible mesh use exactly the same
    // radius. Frame 30 is the tangent instant on the still part of the pool.
    let t=g.time, hit:Float=30.0/143.0
    let radius=sqrtf(0.148)
    let phase=t-hit, p=max(0,phase)
    let impact=ease(0.003,0.081,p)
    let flight=ease(0.06,0.54,t)
    let aim=V(0,0,0.729-0.37*flight)
    g.lens.look(aim+V(-1.35+2.86*t,-5.61,1.76-0.76*flight),aim,2.46+0.27*flight+0.31*ease(0.74,1,t),-0.013+0.026*t,1.84)
    let from=g.lens.frame.p
    g.lens.frame=Frame(from,normal:from-aim,up:Z) * .rz(0.011*cosf(t*3.14))
    g.light.key=unit(V(-0.467,-0.31,1.0))
    g.light.fade=V(0.007,0.063,0.116)
    g.light.halo=V(0.613,1.126,1.348)
    g.light.center=U(0.461+0.20*t,0.447)
    g.light.bgSize=1.1
    g.light.hue=V(1.23,1.11,1.08)
    g.light.sky=V(0.464,0.582,0.76)
    g.light.wash=V(0.98,1.21,1.38)
    g.light.shadow=0;g.light.ao=0.73
    g.light.bloom=0.076;g.light.exposure=0.774
    g.light.yaw=0.19+0.42*t;g.light.pitch=0.26+0.31*t
    let water=g.mat(V(0.03,0.15,0.243),0.61,0.129,.ripple)
    let nacre=g.mat(V(0.866,0.634,0.519),0.124,0.231,.pearl,coat:1.05,emit:0.049,s:1.6)
    let drops=g.mat(V(0.17,0.48,0.637),0.68,0.1,.crystal,coat:1.63,emit:0.14)
    let jet=ease(0.146,0.413,p)*(1-ease(0.418,0.62,p))
    let depth=radius+0.158
    let speed=2*(1.309-radius)/hit
    let brake=2*depth/speed
    func penetration(_ age:Float)->Float {
        let u=saturate(age/brake)
        return depth*u*(2-u)
    }
    func contactRadius(_ age:Float)->Float {
        // Radius of the sphere's cross section at z=0, up to its equator.
        let cut=max(0,radius-penetration(age))
        return sqrtf(max(0,sq(radius)-sq(cut)))
    }
    let wet=contactRadius(p)
    let sink:Float
    if phase<0 {
        sink=1.309-(1.309-radius)*sq(t/hit)
    } else {
        sink=radius-penetration(p)+0.199*ease(0.119,0.29,p)
    }
    let height=sink+0.628*jet+0.072*sinf(19.3*p)*ease(0.56,0.71,p)
    let loc=V(-0.24*sq(max(0,1-t/hit)),0,height)
    let reflection=PoolImage()
    reflection.beads.append(PearlImage(center:loc,r2:sq(radius)))
    g.pool=reflection
    g.oval(Frame(loc) * .ry(t*1.22),I*radius,nacre,128,72)
    let crown=ease(0.015,0.103,p)*(1-ease(0.228,0.47,p))
    let still=ease(0.078,0.179,t)*(1-ease(0.049,0.16,p))
    // The main surface extends to the distance with a denser radial grid at impact.
    func sea(_ a:Float,_ r:Float)->V {
        let xy=pol(a,r)
        let x=xy.x, y=xy.y
        // Both the disturbed area and the wave energy start at zero.
        let reach=wet+3.43*p
        let front=r-reach
        let ramp=impact*ease(0.126+1.89*p,0.0,front)
        let release=ease(wet-0.029,wet+0.153,r)
        let envelope=hump((front+0.19)/1.04)
        let waves=0.092*ramp*release*sinf(13.6*front+0.47)*envelope/(1+0.42*r)
        let back=0.029*ramp*release*sinf(23.6*front+0.27)*hump((front+0.71)/1.53)
        let shift=0.8*sinf(5.13*x+2.2*y+1.83*t)
        let glint=0.004*sinf(3.11*x+7.31*y+t*4.26+shift)+0.003*sinf(14.2*x-8*y+6.17*t)
        let crest=0.014*sinf(x*2.27-3.58*y+t*1.81)+0.007*cosf(x*4.72+2.41*y+t*3.19)
        let trough=0.25*crown*hump(r*2.57)
        let returnWave=0.22*jet*hump(r*1.27)
        let calm=1-still*ease(1.16,0.62,r)
        let collar=0.029*ease(0,0.029,p)*(1-ease(0.033,0.086,p))
        let meniscus=collar*hump((r-wet-0.014)/(0.047+0.609*p))
        let z=(glint+crest)*ease(6,2,r)*calm+waves+back-trough+returnWave+meniscus
        return V(x,y,z)
    }
    g.patch(244,174,water,wrap:true) {u,v in
        let r=0.001+v*2.9+1.62*v*v*v+17*max(0,sinf(tau*u))*fourth(v)*fourth(v)
        return sea(tau*u,r)
    }
    // Sheet, rim and ejected grains share one continuous moving boundary.
    // The contact line expands before azimuthal instabilities set in.
    func lip(_ a:Float,_ age:Float)->V {
        let rest=1-ease(0.228,0.47,age)
        let rise=ease(0.009,0.119,age)*rest
        let wrinkle=ease(0.025,0.101,age)
        let r0=contactRadius(age)
        let progress=ease(0.016,0.087,age)
        let wave=mix(r0+0.014,0.324+1.31*age,progress)
        let crest=0.063*sinf(11*a+0.12)+0.127*sq(sinf(8*a+1.15))
        let flare=0.028*cosf(17*a+1.18)+0.039*sinf(7*a-0.2)
        let splash=powf(max(0,cosf(9*a)),9)
        let r=wave+0.361*rise+flare*wrinkle*rest
        let z=rise*(0.446+wrinkle*(crest-0.056+0.225*splash))
        return V(wave,r,z)
    }
    if p>0.01 && p<0.47 {
        let lc=lip(0,p)
        reflection.radius=mix(lc.x,lc.y,0.64)
        reflection.height=0.437*ease(0.009,0.119,p)*(1-ease(0.228,0.47,p))
        func rim(_ u:Float,_ v:Float)->V {
            let a=tau*u
            let l=lip(a,p)
            let arc=ease(0.019,0.108,p)
            let r=mix(l.x,l.y,v*v)-0.053*sinf(v*pi)*arc
            let floor=sea(a,l.x).z
            let base=floor-0.009-0.123*arc
            let top=mix(l.z,floor-0.022,ease(0.399,0.467,p))
            let height=mix(base,top,v)+v*(1-v)*0.125*arc
            return pol(a,r,height)
        }
        g.patch(234,16,water,wrap:true){u,v in rim(u,v)}
        let gauge=ease(0.018,0.094,p)*(1-ease(0.271,0.455,p))
        if gauge>0.01 {
            g.tapered(241,water,9){u in
                (rim(u,1),gauge*(0.017+0.013*sq(sinf(11*tau*u))))
            }
        }
    }
    if jet>0.002 {
        g.patch(91,31,water,wrap:true){u,v in
            let r=0.111+0.449*fourth(1-v)+0.174*sq(v)
            return pol(u*tau,r,0.67*jet*v-0.028)
        }
    }
    // Each droplet has its own launch velocity but shares the same gravity.
    for j in 0..<135 {
        let a=Float(j)*2.39996
        let release=0.057+0.102*hash(57+j)
        let s=phase-release
        if s<=0 {continue}
        let source=lip(a,release)
        let radial=1.34+2.81*hash(j+728)
        let speed=1.27+3.27*hash(j+814)
        let r=source.y+radial*s
        let z=source.z+speed*s-10.53*s*s
        if z < -0.119 {continue}
        let path=pol(a,r,z)
        let l=lip(a,p)
        let point=mix(pol(a,l.y,l.z),path,ease(0,0.022,s))
        let above=point.z-sea(a,r).z
        let scale=ease(0,0.017,s)*ease(-0.047,0.034,above)
        if scale<0.002 {continue}
        let size=(0.007+0.035*sq(hash(j+351)))*scale
        let squash=1.0+0.43*abs(speed-21.06*s)
        let dir=unit(pol(a,radial,speed-21.06*s))
        let frame=Frame(point,normal:dir)
        g.oval(frame,V(1,1,squash)*size,drops,10,8)
        if j%7==0 {g.sparkle(point+Z*size,size*0.53,V(1.8,2.4,3.1),0.31)}
    }
    // The three late beads hit the *local* moving wave. Each independent
    // contact sends out a small collar before the broken lip is visible.
    for k in 0..<3 {
        let a=Float(k)
        let f=t-0.682-0.071*a
        if f < -0.22 {continue}
        let x:Float = (k==1 ? 1.31:-1.08-0.54*a)
        let y:Float = k==0 ? -0.148:0.92
        let r=0.151-0.027*a
        let shift=sea(atan2f(y,x),sqrtf(x*x+y*y)).z
        let stop=r+0.038
        let u=saturate(f*9.11/(2*stop))
        let below=stop*u*(2-u)
        let surface=shift*ease(0.131,0.022,-f)
        let level=surface+r+9.11*max(0,-f)-below+0.077*ease(0.078,0.238,f)
        let position=V(x,y,level)
        g.ball(position,r,nacre,42)
        reflection.beads.append(PearlImage(center:position,r2:sq(r)))
        if f>0.003 && f<0.24 {
            let rise=ease(0.003,0.093,f)*(1-ease(0.097,0.24,f))
            let touch=sqrtf(max(0,sq(r)-sq(max(0,r-below))))
            let base=touch+0.64*f
            let wrinkles=ease(0.022,0.092,f)
            g.patch(71,11,water,wrap:true){u,v in
                let theta=tau*u
                let crest=0.223*rise*(0.9+0.241*wrinkles*cosf(11*theta))
                let edge=V(x,y,0)+pol(theta,base+v*v*0.099*rise)
                let q=sea(atan2f(edge.y,edge.x),simd_length(edge))
                let top=mix(q.z-0.016,shift+crest,ease(0,0.061,rise))
                let h=mix(q.z-0.012,top,v)
                return edge+Z*h
            }
        }
    }
    for j in 0..<46 {
        let x=hash(j+532)*10-5, y=2.53+2.14*hash(392+j)
        let z=0.411+1.343*hash(4412+j)
        let r=0.023+0.117*hash(1173+j)
        g.sparkle(V(x,y,z),r,V(0.269,0.546,0.735)*0.40)
    }
}

// The visible balls and the reflected balls share one set of centres.
// Suppress the far-side reflection if the lifted water blocks its view.
struct PearlImage {
    let center:V
    let r2:Float
}
final class PoolImage {
    var beads=[PearlImage]()
    var radius:Float=0
    var height:Float=0
    @inline(__always) func clear(_ p:V,_ r:V,_ distance:Float)->Float {
        if height<0.008 {return 1}
        let c=sq(p.x)+sq(p.y)-sq(radius)
        if c<=0 {return 1}
        let b=p.x*r.x+p.y*r.y
        let a=sq(r.x)+sq(r.y)
        let det=b*b-a*c
        if b>=0 || det<=0 || a<0.00001 {return 1}
        let t=(-b-sqrtf(det))/a
        if t<=0 || t>=distance {return 1}
        let blocked=ease(height+0.072,height-0.061,p.z+t*r.z)
        return 1-blocked*ease(0.008,0.139,height)*ease(0,0.18,c)
    }
}
extension Shader {
    func pond(_ p:V,_ eye:V,_ n:V,_ oblique:Float)->V {
        let r=2*oblique*n-eye
        let reflected=room.sample(rotate.vec(r),0.123)
        let low=V(0.003,0.041,0.064)
        let high=V(0.097,0.387,0.489)
        let sea=mix(low,high,0.54+0.46*sinf(4.83*r.z+0.78*r.x))
        let feather=0.47*hump((r.z-0.81+0.28*r.x)*9.5)
        let fill=reflected*V(0.42,0.75,0.91)
        let amount=0.26+0.72*fourth(1-oblique)
        let mist=0.48*hump((r.z+0.53)*6.4)
        let glaze=mix(sea,fill,amount)
        let c=glaze+V(0.63,0.9,1.24)*(feather+mist)
        let pool=mix(c*(0.86+0.14*oblique),V(0.133,0.261,0.431),ease(1.72,7.88,p.y))
        guard let lens=g.pool else {return pool}
        var nearest:Float=99
        var picked=O
        var coverage:Float=0
        for bead in lens.beads {
            let d=p-bead.center
            let q=dot(d,r)
            if q>=0 {continue}
            let dist2=dot(d,d)-q*q
            if dist2>=bead.r2 {continue}
            let distance = -q-sqrtf(max(0,bead.r2-dist2))
            if distance<=0 || distance>=nearest {continue}
            picked=unit(d+r*distance)
            nearest=distance
            coverage=dist2/bead.r2
        }
        if nearest>=99 {return pool}
        let dim=0.13+0.46*saturate(dot(picked,light.key))+0.15*abs(picked.z)
        let rr=room.sample(rotate.vec(r-2*dot(r,picked)*picked),0.21)
        let pearl=V(0.791,0.658,0.601)*dim+0.079*rr
        let weight=0.44+0.56*ease(1,0.257,coverage)
        let image=mix(sea,pearl,weight)+0.065*reflected
        // Longer paths cross more unresolved wavelets. Reduce the contrast
        // of the small reflected fragments far outside the contact area.
        let coherence=1/(1+fourth(1.587*nearest))
        let path=lens.clear(p,r,nearest)*ease(1,0.971,coverage)
        return mix(pool,image,path*coherence)
    }
}
