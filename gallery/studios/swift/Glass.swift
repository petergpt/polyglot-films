import Darwin
import simd

// Convex crystal optics shared by the prism and brilliant. The camera ray
// starts from the rasterized front face and follows back-face intersections
// through total internal reflection and a wavelength-dependent exit angle.
struct Cut { var n:V; var r:Float }
struct LightPath {
    var a:V, b:V
    var r0:Float, r1:Float
    var tint:V
}
final class Refractor {
    let f:Frame
    let planes:Block<Cut>
    let ior:Float
    let loss:V
    let dispersion:Float
    init(_ f:Frame,_ list:[Cut],_ ior:Float,_ loss:V,_ dispersion:Float) {
        self.f=f; planes=Block(list.count,Cut(n:Z,r:0))
        for (i,a) in list.enumerated() { planes.p[i]=a }
        self.ior=ior; self.loss=loss; self.dispersion=dispersion
    }
    @inline(__always) func exit(_ p:V,_ d:V)->(Float,V) {
        let a=planes.p
        var t:Float=99999, n=Z
        for k in 0..<planes.count {
            let side=a[k], dv=dot(side.n,d)
            if dv>0.000001 {
                let dist=(side.r-dot(side.n,p))/dv
                if dist<t && dist>0.00001 { t=dist; n=side.n }
            }
        }
        return (t,n)
    }
}
@inline(__always) func transmit(_ d:V,_ outward:V,_ eta:Float)->V {
    let cosA = -dot(d,outward)
    let k=1-eta*eta*(1-cosA*cosA)
    return k<0 ? O : eta*d+(eta*cosA-sqrtf(k))*outward
}
extension Shader {
    @inline(__always) func glass(_ p:V,_ n:V,_ eye:V,_ lens:Refractor)->V {
        let a=lens.f.local(p), e=lens.f.unvec(eye), normal=lens.f.unvec(n)
        let ob=saturate(dot(n,eye))
        let r=rotate.vec(2*ob*n-eye)
        var surface=g.shot==3 ? room.radiance(unit(r)):room.sample(r,0.068)
        if g.shot==3 {surface /= I+surface*0.57}
        let base=(-(lens.ior-1)/(lens.ior+1))
        let f0=base*base, fres=mix(f0,1,fourth(1-ob)*(1-ob))
        var d=transmit(-e,normal,1/lens.ior)
        var origin=a
        var distance:Float=0
        var beam=O
        for bounce in 0..<6 {
            let (t,face)=lens.exit(origin,d)
            if t>1000 {break}
            distance+=t
            origin+=t*d
            let cosA=dot(face,d)
            let k=1-sq(lens.ior)*(1-cosA*cosA)
            if k>0 {
                let q=(d-face*cosA)*lens.ior+face*sqrtf(k)
                let exitRoom=rotate.vec(lens.f.vec(q))
                let dv=rotate.vec(lens.f.vec((q-face)*lens.dispersion))
                let spec:V
                if g.shot==3 {
                    spec=prismSpectrum(exitRoom,dv)
                } else {
                    let rr=room.sample(unit(exitRoom-dv),0.062)
                    let gg=room.sample(exitRoom,0.062)
                    let bb=room.sample(unit(exitRoom+dv),0.062)
                    spec=V(rr.x,gg.y,bb.z)
                }
                let attn=I+distance*lens.loss
                let trans=I/(attn*attn)
                beam=spec*trans
                if g.shot==3 {
                    let amt:Float = bounce>0 ? 0.26:0.12
                    let ice=0.11+0.11*(0.5+0.5*q.y)
                    let tint=V(0.06,0.19,0.33)*ice
                    // Two long cards seen reflected at the exit facet.
                    let card=origin.x+0.54*origin.y+1.52*exitRoom.y-0.47
                    let warm=0.51*hump((card+0.011)*4)+0.48*hump((card-0.14)*50)
                    let ghost=hump((origin.y-origin.x*0.091+0.59)*25)
                    let prism=V(0.19,0.44,0.62)*warm+V(0.55,0.51,0.38)*(ghost*0.58)
                    beam = beam*amt+tint*(0.34+0.43*ob)+prism
                    beam /= I+beam*1.19
                    let internalGlare=hump((origin.y-g.parameter.y)*8.1)
                    beam += V(0.114,0.156,0.25)*(internalGlare*g.parameter.z)
                    beam += light.fade
                }
                break
            }
            d -= 2*cosA*face
        }
        if g.shot==15 {
            let depth=saturate(1.41*a.z+0.63)
            let frost=V(0.004,0.127,0.317)*(0.227+0.527*depth)
            let glow=beam*V(0.43,1.07,1.19)
            return surface*fres+(glow+frost)*(1-fres)
        }
        if g.shot==12 {
            let cool=V(0.044,0.071,0.098)
            let glint=surface/(I+surface*0.55)
            let leakage=room.sample(unit(r+0.284*Z),0.163)
            let bounce=leakage*V(0.076,0.108,0.173)
            let inner=beam*1.642+cool+0.12*bounce
            return glint*fres+inner*(1-fres)
        }
        return surface*fres + beam*(1-fres)
    }
}
extension Studio {
    // Integrate energy along a narrow, tapered cylinder in the image plane.
    // The beam is laid over the glass to make the luminous internal path legible.
    func line(_ path:LightPath) {
        let s=raster.screen
        let u=s.project(path.a), v=s.project(path.b)
        let a=U(u.x,u.y), b=U(v.x,v.y)
        let p=b-a, len=simd_length(p)
        if len<0.005 {return}
        let dir=p/len, ortho=U(-dir.y,dir.x)
        let ra=path.r0*s.f*u.z, rb=path.r1*s.f*v.z
        let r=max(ra,rb)*2+2
        let lo=max(0,Int(min(u.x,v.x)-r)), hi=min(w-1,Int(max(u.x,v.x)+r))
        let bottom=max(0,Int(min(u.y,v.y)-r)), top=min(h-1,Int(max(u.y,v.y)+r))
        if lo>hi || bottom>top {return}
        for y in bottom...top {
            var x0=lo,x1=hi
            if abs(dir.y)>0.03 {
                let c=a.x+(Float(y)+0.5-a.y)*dir.x/dir.y
                let width=r/abs(dir.y)
                x0=max(lo,Int(c-width)); x1=min(hi,Int(c+width))
                if x0>x1 {continue}
            }
            for x in x0...x1 {
                let pt=U(Float(x)+0.5,Float(y)+0.5)-a
                let t=dot(pt,dir)/len
                if t<0 || t>1 {continue}
                let width=max(0.6,mix(ra,rb,t))
                let k=dot(pt,ortho)/width
                let fall=(hump(k)*0.82+hump(k*0.43)*0.18)
                if fall<=0 {continue}
                let dust=0.71+0.49*room.n(Float(x)/27,Float(y)/27)
                full.data.p[y*w+x] += path.tint*(fall*dust)
            }
        }
    }
}
