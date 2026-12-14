import Darwin

// The scale field lives in deformed wing coordinates. An independently
// evaluated height surface gives the water its edge, refraction and sky.
private struct Bead {
    let center:V, radius:Double, strain:Double
    init(_ c:V, _ r:Double, _ s:Double=0) {
        center=c; radius=r; strain=s
    }
}

final class Scene {
    let f:Film, scales:Film, tmp:Film
    init(_ film:Film){
        f=film; scales=Film(f.w,f.h); tmp=Film(f.w,f.h)
    }

    @inline(__always)
    private func iridescence(_ value:Double)->RGB {
        let a=mix(RGB(16,13,51),RGB(24,66,181),smooth(-1.3,-0.45,value))
        let b=mix(a,RGB(18,174,225),smooth(-0.49,-0.03,value))
        let c=mix(b,RGB(8,168,124),smooth(-0.02,0.45,value))
        let d=mix(c,RGB(228,156,55),smooth(0.55,0.86,value))
        return mix(d,RGB(161,54,18),smooth(0.94,1.45,value))
    }

    private func sheen(_ px:Double,_ py:Double,_ t:Double,_ step:Double)->RGB {
        let rel = px-960, y=py-540
        let phase = 1.68*t - rel*0.0027 + y*0.0011
        let bend = sin(phase), twist=cos(phase)
        let x0=rel + bend*24 + y*0.029*sin(1.68*t+1.3)
        let y0=y + twist*31 + 0.024*rel*sin(t*1.68) + 10*cos(rel*0.009+t)
        let a=x0*0.861-y0*0.509, b=x0*0.509+y0*0.861
        // A vein and the turn in the stream of scales on either side of it.
        let vein = a-661-0.00027*b*b + 45*sin(b*0.004)
        let u=a-0.000115*b*b+17*sin(0.0051*b)+11*sin(a*0.005+b*0.003)
            - 0.18*b*smooth(-50,60,vein)
        let v=b+61*sin(0.004*a+0.001*b)+15*cos(0.007*b-0.006*a)
        let pitch=68.0, width=104.0
        let row=Int(floor(v/pitch))
        var edge=0.0, frac=0.0, slope=0.0, seed=0.0, tip=0.0, zz=0.0, q=0.0
        var under=200.0
        for j in (row-1)...(row+2) {
            let urow = u/width + (j&1==0 ? 0 : 0.5) + 0.22*(h(j+190)-0.5)
            let i=Int(floor(urow))
            let id=i*17771+j*8511
            let r=h(id), s=h(id+1), d=h(id+2)
            let dx = 2*(fract(urow)-0.5)
            let cy=(Double(j)*pitch + 24*(s-0.5))
            let dy=v-cy
            let taper=dx*dx
            let root=1 - taper*taper
            let tu=dx*5.5+d*11
            let notch=5*abs(sin(tu))+2*sin(3*tu)
            let boundary=7 + 13*root - taper*17 + 9*dx*(r-0.5) + notch
            let bevel=(boundary-dy)/sqrt(1+sq(dx*0.42+dx*taper*1.07))
            if bevel >= 0 {
                edge=bevel; frac=dx; slope=dy; seed=r; tip=s; zz=d
                q=Double(j)*pitch
                break
            } else {
                under=min(under,-bevel)
            }
        }
        let contour=1-frac*frac
        let iris = 0.59*sin(0.0048*u+0.0018*v+0.7) + 0.29*cos(v*0.007-u*0.001)
        var band = iris+0.47*twist+0.16*sin(2*phase+u*0.006)+0.46*(seed-0.5)
        band += 0.1*frac + 0.11*sin(q*0.035+tip) - 0.09
        let diffraction=iridescence(band)
        // Curved flutes and cross-ribs. Feather their contrast at proof sizes.
        let flute=(frac*53 - 0.084*frac*slope + 0.0011*sq(slope)*(zz-0.5))
        let tooth=sin(flute*1.65+zz*9+0.21*sin(0.14*slope+tip*6))
        let grain=sin(0.156*flute+seed*3.4+0.02*slope)
        let ribs=sin(slope*1.54+frac*8+grain)
        let aa=1-smooth(0.8,2.45,step)
        let luster=0.74 + 0.42*seed + 0.18*grain + 0.27*contour + 0.15*twist
        let gleam = (0.25*tooth+0.064*ribs+0.055*sin(0.9*flute))*aa
        let light=(luster+gleam) * (0.38+0.62*smooth(-3,53,under))
        let shade=0.47+0.53*smooth(-0.06,0.24,contour)
        let worn = 0.73+0.27*smooth(-8,7,edge)
        let shadow=0.18 + 0.82*smooth(-0.5,10,under+1.3)
        var c = diffraction * (light*shade*worn*shadow)
        let fresnel=smooth(3.1,-0.7,edge)*(0.50+0.33*tooth*aa)
        let spark=sq(sq(clamp((tooth+0.32)*0.76)))*aa
        c += RGB(107,132,116)*(fresnel+spark*0.26*contour)
        c += RGB(71,74,59)*(0.35*smooth(0.86,1,frac)+0.18*smooth(0.93,1,-frac))
        // Sparse differently tilted scales catch the moving specular band.
        let glint = max(0,(zz-0.83)*6)*sq(sq(clamp(1-abs(twist+0.41*frac)*1.54)))
        c += RGB(116,114,88)*glint*shade*(0.4+0.7*grain+gleam)
        let dark=0.56+0.44*smooth(1.28,-0.05,abs(band))
        let cut=smooth(33,1,abs(vein))
        let spine=RGB(46,47,52)*(0.3+0.5*sin(vein*0.35)+0.36*sin(vein*1.3)+0.4*sin(b*0.05))
        c=mix(c*dark,spine,cut)
        let vign=clamp(1.09-0.28*sq(rel/960)-0.33*sq(y/540))
        let fine=(h(Int(5e4+u),Int(5e4+v))-0.5)*0.11*aa
        return c*(vign+fine)+RGB(3,5,9)
    }

    private func beadCenter(_ t:Double)->V {
        let x=306+205*t+18*sin(1.85*t)+17*smooth(1.93,2.23,t)+37*smooth(3.48,3.72,t)
        let y=222+95*t+10*sin(t*2.6)+11*smooth(1.95,2.3,t)+18*smooth(3.5,3.67,t)
        return V(x,y)
    }

    private func displacement(_ p:V,_ t:Double)->V {
        let x=p.x-960,y=p.y-540,a=1.68*t-0.0027*x+0.0011*y
        return V(24*sin(a)+0.029*y*sin(1.68*t+1.3),
                 31*cos(a)+0.024*x*sin(1.68*t)+10*cos(x*0.009+t))
    }

    private func makeDrops(_ t:Double)->[Bead] {
        let c=beadCenter(t)
        var radius=157.0, strain=0.018*cos(4.8*t)
        var drops=[Bead]()
        for (event,r) in [(2.0,91.0),(3.5,108.0)] {
            let d=t-event
            let merge=smooth(-0.035,0.35,d)
            let at=beadCenter(event)+V(0.87,0.493)*(radius+r+1)
            let shift=displacement(at,event)-displacement(at,t)
            let initial=at+shift
            if d<0.35 { drops.append(Bead(mix(initial,c,merge*merge),r*(1-0.99*smooth(0.21,0.35,d)))) }
            radius = pow(radius*radius*radius+r*r*r*merge,1.0/3.0)
            if d>0 { strain += 0.31*sin(22*(d+0.05))*exp(-3.64*d)*smooth(0.06,0.25,d) }
        }
        drops.insert(Bead(c,radius,strain),at:0)
        return drops
    }

    // Smooth union of signed height squares. Blend slopes too to get a
    // continuous neck with a saddle-shaped reflection as the drops meet.
    @inline(__always)
    private func water(_ p:V,_ drops:[Bead],_ base:RGB)->RGB {
        var height = -1e8, grad=V.zero, r=0.0
        for drop in drops {
            let delta=p-drop.center
            let x=delta.x+drop.strain*(-0.5*delta.x-0.85*delta.y)
            let y=delta.y+drop.strain*(0.5*delta.y-0.85*delta.x)
            let local=drop.radius*drop.radius - x*x - y*y
            let k=(0.33+0.91*smooth(-2400,8400,min(local,height)))*min(drop.radius*drop.radius,r*r)+1
            let blend=clamp(0.5+0.5*(local-height)/k)
            let n=V(x-drop.strain*(0.5*x+0.85*y),y+drop.strain*(0.5*y-0.85*x))
            grad=mix(grad,n,blend)
            r=mix(r,drop.radius,blend)
            height=mix(height,local,blend)+k*blend*(1-blend)
        }
        let signed=height/max(1,2*r)
        if signed < -96 { return base }
        let normal=grad/max(1,r)
        let sun=dot(normal,V(-0.59,-0.81))
        let castShadow=smooth(68,0,-signed)*(0.52-0.32*sun)
        let ground=base*(1-castShadow)+RGB(42,74,65)*(smooth(27,0,-signed)*clamp(sun)*0.34)
        if signed < -2 { return ground }
        let z=sqrt(clamp(height/(r*r)))
        let radial=clamp(1-z*z)
        let fresnel=0.055+0.94*sq(sq(1-z))
        let m=0.36+0.37*(1-z)+0.17*sq(radial)
        let q=p-grad*m
        var inside=scales.sample(q.x,q.y)*1.16
        let rim=smooth(0.59,0.92,radial)
        inside*=1-0.85*rim
        // The internal caustic pools on the side opposite the soft box.
        let caustic=exp(-sq((radial-0.69)*6))*smooth(-0.2,-0.94,sun)
        let thin=exp(-sq((radial-0.90)*40))
        inside += RGB(148,171,112)*(caustic*0.94+thin*(0.43-0.2*sun))
        let ref=normal*(z*2)
        let sky=smooth(0.29,-0.1,ref.y+0.12*sin(5*ref.x))
        let garden=smooth(-0.15,0.56,ref.x+0.26*sin(6*ref.y+1.4))
        let env=mix(RGB(17,34,24),RGB(151,215,242),sky)*(0.63+0.37*garden)
        var liquid=mix(inside,env,fresnel)
        let ridge=exp(-sq((radial-0.965)*66))*smooth(-0.74,0.46,sun)
        liquid+=RGB(140,191,214)*(ridge+0.22*sky)
        let lx=normal.x,ly=normal.y
        let boxX=0.83*lx-0.56*ly
        let boxY=0.56*lx+0.83*ly
        let d=sq(boxX/0.33)+sq((boxY+0.59-0.9*sq(boxX))/0.105)
        let d2=sq((boxX-0.14)/0.19)+sq((boxY+0.43)/0.034)
        let d3=sq((boxX+0.39)/0.056)+sq((boxY+0.41)/0.060)
        let soft=exp(-d*0.29)
        let white=smooth(1.4,0.73,d)+0.25*soft
        let fleck=smooth(1.44,0.63,d2)*0.6+smooth(1.5,0.61,d3)*1.1
        liquid += RGB(212,228,239)*(white+fleck)
        return mix(ground,liquid,smooth(-0.67*f.dx,0.67*f.dx,signed))
    }

    func render(_ t:Double) {
        let center=beadCenter(t)
        let drops=makeDrops(t)
        for y in 0..<f.h {
            let py=(Double(y)+0.5)*f.dy
            for x in 0..<f.w {
                let px=(Double(x)+0.5)*f.dx
                scales.pixels[y*f.w+x]=pack(sheen(px,py,t,f.dx))
            }
        }
        // Macro focus slides gently with the rolling bead.
        for axis in 0...1 {
            let src=axis==0 ? scales : tmp, dst=axis==0 ? tmp : f
            let inc=axis==0 ? 1 : f.w
            let size=axis==0 ? f.w : f.h
            for y in 0..<f.h {
                let py=(Double(y)+0.5)*f.dy
                for x in 0..<f.w {
                    let px=(Double(x)+0.5)*f.dx
                    let dist=py-center.y-0.42*(px-center.x)
                    let radius=(0.06+sq(clamp((abs(dist)-64)/615))*8)/f.dx
                    let width=Int(radius), extra=radius-Double(width)
                    let idx=y*f.w+x
                    if radius<0.01 { dst.pixels[idx]=src.pixels[idx]; continue }
                    let pos = axis==0 ? x:y
                    var total=RGB.zero
                    for j in (-width-1)...(width+1) {
                        let k=min(size-1,max(pos+j,0))
                        let weight=abs(j)>width ? extra : 1
                        total+=unpack(src.pixels[idx+(k-pos)*inc])*weight
                    }
                    dst.pixels[idx]=pack(total/(2*radius+1))
                }
            }
        }
        for y in 0..<f.h {
            let py=(Double(y)+0.5)*f.dy
            for x in 0..<f.w {
                let px=(Double(x)+0.5)*f.dx, i=y*f.w+x
                let base=unpack(f.pixels[i])
                let finish=water(V(px,py),drops,base)
                f.pixels[i]=pack(finish)
            }
        }
    }
}
