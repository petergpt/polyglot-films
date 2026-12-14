import Darwin
import simd

extension Painter {
    // A short exposure integrates the moving reflection on the crossed spokes.
    // Keep the solid rotating wire cores as geometry, with a semitransparent
    // highlight in their swept path in front of the paving and the sea.
    @inline(__always) func backdrop(_ x:Float,_ y:Float)->V {
        let color=background(x,y)
        if y<cam.screen.y { return color }
        let ray=cam.ray(x,y)
        let n=k.cycle(zAxis), up=k.cycle(yAxis)
        let dn=1/dot(ray,n)
        let p=cam.eye-ray*(dot(cam.eye,n)*dn)
        let front=p.x>0
        let hub=front ? Ride.front:Ride.rear
        let u=p.x-hub.x, v=dot(p,up)-hub.y
        let rsq=u*u+v*v
        if rsq>0.188 || rsq<0.00144 { return color }
        let r=sqrtf(rsq)
        let z=0.042-0.034*sat((r-0.039)/0.389)
        let travel=2*k.crank+(front ? 0.12:0)
        var amount:Float=0
        for side:Float in [-1,1] {
            let delta=side*z*dn
            let a=u+delta*ray.x, b=v+delta*dot(ray,up)
            let rr=sqrtf(a*a+b*b)
            if rr<0.04 || rr>0.429 { continue }
            let lag=asinf(0.02559/rr)-0.0598
            let angle=atan2f(b,a)-travel-side*(0.2244+lag)
            let dist=abs(fract(angle*(7/tau)+0.5)-0.5)*(tau/7)
            let strength=min(0.4,0.046/rr)
            amount += peak(dist/0.107)*strength
        }
        let glimmer=peak((u/r-0.347)/0.208)
        let tint=V(0.819,0.84,0.875)+V(0.579,0.424,0.284)*glimmer
        return mix(color,tint,amount)
    }
    @inline(__always) func background(_ x:Float,_ y:Float)->V {
        let ray=cam.ray(x,y)
        let wallDistance=(-2.28-cam.eye.z)/ray.z
        let wallY=cam.eye.y+wallDistance*ray.y
        if wallY < 0.437 {
            if wallY<0 {
                let p=cam.eye-ray*(cam.eye.y/ray.y)
                return paving(p)
            }
            let point=cam.eye+ray*wallDistance
            return masonry(point,ray)
        } else if wallY < 0.54 {
            let farY=cam.eye.y+ray.y*((-2.74-cam.eye.z)/ray.z)
            if farY<0.437 {
                let p=cam.eye+ray*((0.437-cam.eye.y)/ray.y)
                return coping(p)
            }
        }
        return skywater(ray)
    }
    @inline(__always) func skywater(_ ray:V)->V {
        let d=unit(ray)
        let az=(d.x-cam.sun.x)
        let delta=length(d-cam.sun)
        let noon=1/(1+9*delta*delta)
        let skyHorizon=mix(rgb(0xf5b69c),rgb(0xffe598),noon)
        let shift=d.x-k.t*0.004
        let hillX=d.x+0.03*k.t
        let headland=step(-0.31,0.126,hillX)
        if d.y > 0 {
            // Ribbons of high cloud and bands of hot air over the distant bluffs.
            let clear=mix(rgb(0x59b5d1),rgb(0xfdc980),noon*0.94)
            let upper=mix(rgb(0x3b91c0),rgb(0xfda361),noon*0.74)
            var sky=mix(skyHorizon,clear,step(0.0,0.142,d.y))
            sky=mix(sky,upper,step(0.135,0.242,d.y))
            let whorl=ridges(shift*7.1,d.y*42+shift*2.3)
            let mist=step(0.52,0.71,whorl)*step(0,0.08,d.y)
            let milk=mix(rgb(0xffddd0),V(1.24,1.05,0.78),noon)
            sky=mix(sky,milk,mist*0.48)
            let under=0.019+0.006*sinf(11*shift)+0.025*noise(shift*7.4,88)
            let vapor=ridges(9.6*shift,d.y*72)
            let cloud=step(0.0,0.003,under+vapor*0.064-0.023-d.y)
            let puff=mix(rgb(0xeea492),rgb(0xffecbf),step(under-0.008,under+0.017,d.y))
            sky=mix(sky,puff,cloud*0.74)
            if d.y<0.15 {
                let boundary=headland*(0.046+0.093*(ridges(13*hillX,144)-0.46))
                let h2=headland*(0.021+0.067*(ridges(21*hillX,211)-0.45))
                let ridge=step(boundary+0.0018,boundary-0.001,d.y)
                let pastel=mix(rgb(0xcea5ab),rgb(0x8a92a3),headland*0.85)
                sky=mix(sky,pastel,ridge*0.77)
                let veil=step(h2+0.0015,h2-0.001,d.y)
                let blue=mix(rgb(0x5987a2),rgb(0xfdb284),noon*0.82)
                sky=mix(sky,blue,veil)
            }
            let halo=0.093/(1+380*delta*delta)+0.32/(1+3300*delta*delta)
            let sunDisk=step(0.0225,0.021,delta)
            return sky+V(1.2,0.865,0.422)*halo+V(1.15,1.28,1.12)*sunDisk
        }
        let dist=(cam.eye.y+0.68)/max(0.00001,-d.y)
        let u=cam.eye.x+k.travel+d.x*dist
        let v=cam.eye.z+d.z*dist
        let farBlur=step(103,20,dist)
        let lateral=0.48*u+0.079*v-0.19*k.t
        let along=1.84*v+0.098*u+0.48*k.t
        let swell=noise(lateral,along)
        let ripple=noise(1.24*u+0.21*k.t,4.72*v-0.27*k.t+1.76*swell)
        let grainWave=noise(4.86*u,14.8*v+4.14*ripple+1.7*k.t)
        let wave=0.55*swell+0.29*ripple+0.16*grainWave
        let b=step(0.0,0.18,-d.y)
        let blue=mix(rgb(0x7ca6b6),rgb(0x09748b),b)
        let aquamarine=mix(blue,rgb(0x63c4b8),b*step(0.44,0.84,wave))
        let wax=0.62/(1+35*sq(az))
        let red=mix(rgb(0xf5a96d),rgb(0xfdd870),noon)
        var sea=mix(aquamarine,red,wax*(1-0.43*b))
        sea += V(0.217,0.273,0.247)*((wave-0.5)*farBlur)
        let chop=step(0.78,0.85,ripple*0.75+0.25*swell)
        let spec=step(0.76,0.866,mix(ripple,grainWave,0.57))
        sea += (V(0.52,0.63,0.68)*chop+V(0.133,0.232,0.198)*spec)*farBlur
        let streak=0.23/(1+15*sq(az))
        let glimmer=step(0.85-streak,0.965-streak,0.43*swell+0.36*ripple+0.21*grainWave)
        let sparkling=glimmer*sat(1.38-abs(az)*3.85)
        let glint=V(1.08,0.792,0.443)*(sparkling*farBlur)
        let flare=V(0.688,0.431,0.114)/(1+684*sq(az))
        return sea+glint+flare*(0.52+0.54*(1-farBlur))
    }
    @inline(__always) func paving(_ p:V)->V {
        let z=(p.z+0.117)/0.865
        let x=(p.x+k.travel+0.3)/1.32+floorf(z)*0.5
        let yBeat=abs(fract(z)-0.5)
        let zEdge=(0.5-yBeat)*0.865, xEdge=(0.5-abs(fract(x)-0.5))*1.32
        let blurZ=0.006+0.506*sq(cam.eye.z-p.z)/(cam.eye.y*cam.scale)
        let blurX=0.017+0.376*(cam.eye.z-p.z)/cam.scale
        let xCut=step(blurX+0.007,0.007-blurX,xEdge)
        let zCut=step(blurZ+0.007,0.007-blurZ,zEdge)
        let cut=max(xCut,zCut)
        let glint=max(peak((zEdge-0.017)/(blurZ+0.007)),peak((xEdge-0.018)/(blurX+0.006)))
        let patch=grain(Int(floorf(x)),Int(floorf(z)))
        let limestone=mix(rgb(0xb47c63),rgb(0xd8a67d),patch*0.67+0.084)
        let micro=noise((p.x+k.travel)*13.5,p.z*17.2)
        let wet=step(0.45,0.83,noise(1.7*x,3.8*z))
        let polish=V(0.129,0.136,0.142)*(wet*(0.3+0.7*micro))
        var stone=limestone+polish+V(repeating:(micro-0.5)*0.042)
        stone *= 1-0.254*cut
        stone += V(0.067,0.052,0.041)*glint
        let cast=sunlight(p,0.009,0.0037)
        let broad=peak((p.x-0.28)/2.3)*peak((p.z-0.26)/0.86)
        let shadow=max(broad*0.35,(1-cast)*0.79)
        let dx=min(abs(p.x-Ride.front.x),abs(p.x-Ride.rear.x))
        let smudge=peak(dx/0.69)*peak(p.z/0.243)
        let contact=peak(dx/0.205)*peak(p.z/0.081)
        let occlusion=(1-0.29*smudge)*(1-0.73*contact)*step(-2.48,-1.81,p.z)
        let reflected=peak((p.x+1.85)/2.4)*(0.28+micro*0.34)
        let glowing=stone+V(0.299,0.194,0.089)*reflected
        return mix(glowing,stone*V(0.443,0.569,0.72),shadow)*occlusion
    }
    @inline(__always) func coping(_ p:V)->V {
        let u=(p.x+k.travel)/1.64
        let seam=step(0.012,0.002,0.5-abs(fract(u)-0.5))
        let t=noise(3*u,p.z*6)
        return mix(rgb(0xe8ad73),rgb(0xffdfaa),t)*(1-0.32*seam)
    }
    @inline(__always) func masonry(_ p:V,_ d:V)->V {
        if p.y>0.337 {
            let s=step(0.356,0.432,p.y)
            return coping(p)*(0.723+0.26*s)
        }
        let u=(p.x+k.travel)/1.32, v=p.y*6.04
        let a=u+0.423*floorf(v)
        let seam=min(0.5-abs(fract(a)-0.5),(0.5-abs(fract(v)-0.5))*0.25)
        let value=grain(Int(floorf(a)),Int(floorf(v)))
        let shade=0.71+0.19*step(0.021,0.107,p.y)-0.24*step(0.233,0.338,p.y)
        let stone=mix(rgb(0x91776f),rgb(0xc4987d),value)
        let texture=noise(26*u,4*v)-0.5
        return stone*(shade-0.25*step(0.011,0.001,seam)+0.064*texture)
    }
}

func coast(_ scene:Scene,_ ride:Ride) {
    headland(scene,ride)
    if ride.t>2.29 && ride.t<4.85 { Breaker(scene,ride).build() }
}
