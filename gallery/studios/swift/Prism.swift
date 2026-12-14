import Darwin
import simd

func spectrum(_ x:Float)->V {
    let red=ease(0.03,0.18,x)*ease(0.56,0.35,x)+0.41*ease(0.83,1,x)
    let green=ease(0.17,0.45,x)*ease(0.81,0.54,x)
    let blue=ease(0.47,0.728,x)*mix(1,0.48,ease(0.82,1,x))
    return V(red,green,blue)
}
func prism(_ g:Scene) {
    let t=g.time, slide=ease(0.039,0.86,t)
    let focus=ease(0.05,0.44,t)
    let a=0.22*cosf(t*pi*1.5)-0.14+0.11*slide
    let fx=Frame(V(-0.66-0.32*slide,-0.02+0.22*slide,-0.15)) * .ry(0.59-0.85*slide) * .rx(-0.28+0.51*slide) * .rz(a)
    g.lens.look(V(-1.9+2.9*t,0.94-1.08*t,7.21),V(-0.39+0.3*slide,0.118,0),3.35+0.34*slide,-0.16+0.13*slide,0.37)
    g.light=Light()
    g.light.yaw=0.25+0.79*t; g.light.pitch=0.44-0.42*t
    g.light.fade=V(0.0014,0.0021,0.0062)
    g.light.halo=V(0.016,0.041,0.087)
    g.light.center=U(0.342,0.49)
    g.light.bgSize=0.85
    g.light.exposure=0.89;g.light.bloom=0.21
    g.light.ao=0;g.light.shadow=0
    let m=g.mat(I,0.0,0.05,.refract)
    let rim=g.mat(V(0.49,0.74,0.85),0.52,0.14,coat:0.88,emit:0.095)
    let d:Float=1.306, r=d*0.5, z:Float=0.68
    let left=unit(V(-0.8660254,0.5,0)), right=unit(V(0.8660254,0.5,0))
    let cuts=[Cut(n:left,r:r),Cut(n:right,r:r),Cut(n:-Y,r:r),Cut(n:Z,r:z),Cut(n:-Z,r:z)]
    g.optic=Refractor(fx,cuts,1.53,V(0.022,0.003,0.001),0.041)
    let corners=[V(0,d,0),V(-d*0.8660254,-r,0),V(d*0.8660254,-r,0)]
    for sign:Float in [-1,1] {
        let arr=corners.map{fx.point($0+Z*sign*z)}
        g.facet(arr[0],arr[1],arr[2],m)
        for j in 0..<3 {
            let k=(j+1)%3
            g.bar(arr[j],arr[k],0.0092,rim,10)
            if sign>0 {
                let c=fx.point(corners[k]-Z*z), a=fx.point(corners[j]-Z*z)
                g.rect(arr[j],arr[k],c,a,m)
                g.bar(a,arr[j],0.008,rim,10)
            }
        }
    }
    let h=0.136+0.34*cosf(4.82*t+0.62)-0.071*t
    let input=V((left.y*h-r)/0.8660254,h,0.12)
    let incoming=pol(0.281+0.12*sinf(4.8*t-0.61))
    let from=input-incoming*6.7
    let white=V(1.51,1.81,2.41)*(0.41+1.22*focus)
    g.paths.append(LightPath(a:fx.point(from),b:fx.point(input),r0:0.025,r1:0.031,tint:white))
    g.parameter=V(0,h,focus)
    g.sparkle(fx.point(input),0.052,V(3.4,3.9,5.3),0.81)
    let beams=29
    for j in 0..<beams {
        let v=Float(j)/Float(beams-1)
        let ior=mix(1.386,1.641,v)
        let d=transmit(incoming,left,1/ior)
        let travel=(r-dot(input,right))/dot(d,right)
        let q=input+travel*d
        let exit=transmit(d,-right,ior)
        let tint=spectrum(0.12+0.88*v)
        let amp=0.17+0.91*focus
        g.paths.append(LightPath(a:fx.point(input),b:fx.point(q),r0:0.021,r1:0.031,tint:tint*(0.118*amp)))
        if simd_length_squared(exit)>0.8 {
            let to=q+exit*8.1
            g.paths.append(LightPath(a:fx.point(q),b:fx.point(to),r0:0.016,r1:0.312,tint:tint*(0.31*amp)))
            if j%3==0 {g.sparkle(fx.point(q),0.036,tint*amp,0.25)}
        }
    }
    g.dust(293,V(0.32,0.49,0.77),3.17,971,0.66)
    // Floating chips scattered at different focus distances.
    let silver=g.mat(V(0.14,0.28,0.41),0.84,0.107,.crystal,coat:0.7)
    for j in 0..<31 {
        let u=Float(j)
        let pos=V((hash(327+j)-0.5)*7.7,hash(j+853)*5.14-2.61,-2.5+hash(j+8390)*2.9)
        let f=Frame(pos+Z*t*0.4+Y*sinf(3*t+u)*0.188) * .rx(t*1.41+u) * .ry(2.31+t*1.96+3.1*u)
        if abs(pos.x)>1.95 || abs(pos.y)>1.12 {
            g.brilliant(f,0.016+0.063*sq(hash(j*13)),silver,5,1.037)
        }
    }
}

extension Shader {
    // A soft wavelength response lets colours overlap as a strip light
    // enters the field instead of resolving into three discrete images.
    func prismSpectrum(_ center:V,_ spread:V)->V {
        var flux=O, response=O
        for j in -6...6 {
            let offset=Float(j)*0.224
            let weight=V(hump((offset+0.853)*1.34),hump(offset*1.34),hump((offset-0.853)*1.34))
            flux+=weight*room.radiance(unit(center+offset*spread))
            response+=weight
        }
        return flux/response
    }
}
