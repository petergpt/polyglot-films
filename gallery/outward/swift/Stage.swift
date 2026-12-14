import Darwin
import simd

// The tiny lens is a sliding water bead. Its footprint is contained
// strictly inside the previous picture once it departs from the centre.
struct LensDrop {
    let cx:Float, cy:Float, scale:Float, angle:Float, radius:Float, iris:Float
    init(_ f:Float) {
        let l=max(0,f-7)
        let move=ease(8,44,f)
        let slip=ease(21,47,f)
        let s=expf(-powf(l/20.8,1.59))
        cx=0.5-0.086*move-0.021*slip
        cy=0.5+0.031*move+0.221*slip
        angle=3.2*move-12.3*slip
        scale=s
        radius=0.465*s+0.703*sq(1-saturate(f/7))
        iris=ease(45,36,f)
    }
}

@inline(__always) func swell(_ x:Float,_ z:Float,_ f:Float)->Float {
    let a=0.082*sinf(1.739*x+1.019*z-0.088*f)
    let b=0.049*sinf(2.741*z-1.631*x-0.117*f)
    let c=0.029*sinf(4.311*z+0.72*x-0.143*f)
    let d=0.015*sinf(6.259*x+3.222*z-0.203*f)
    let e=0.011*sinf(9.811*z-2.907*x-0.263*f)
    return a+b+c+d+e
}

struct Stage {
    let f:Float
    let lens:Lens
    let ship:Frame
    let pier:Frame
    let heel:V
    let crest:Float
    let drop:LensDrop
    let hit:Float
    let sun:V
    static func platform(_ f:Float)->Frame {
        let lean=ease(38,69,f)
        let height=0.93+0.151*sinf(f*0.084-1.38)+0.14*lean
        return Frame(Y*height) * .rz(0.037+0.041*sinf(f*0.075)+0.091*lean)
            * .rx(0.064+0.047*sinf(f*0.109-1.3)+0.426*lean)
    }
    static func upright(_ f:Float)->Frame {
        let angle=0.014*sinf(f*0.173)-0.022
        let roll = -0.023*sinf(0.087*f)+0.046*ease(50,66,f)
        return .ry(angle) * Frame.rx(roll)
    }
    init(_ t:Float) {
        f=t; drop=LensDrop(t)
        let launch:Float=66, touch:Float=78
        var board=Self.platform(t)
        board.p.z-=0.00471*sq(max(0,t-66))
        pier=board
        let glide=sq(saturate((t-41)/25))
        let position=board * Frame(V(-0.26+0.091*glide,0.511,-1.284*(1-glide)))
        let edge=Self.platform(launch) * Frame(V(-0.169,0.511,0))
        let delta=max(0,t-launch)
        let age=max(0,t-touch)
        hit=t-touch
        let d0=touch-launch
        let z0=edge.p.z, x0=edge.p.x
        let entryZ=z0+0.104*d0
        let entryX=x0+0.007*d0
        let firstAngle:Float=0.238
        let side=Frame.ry(-0.145) * .rz(firstAngle)
        let foot=side.vec(V(-1.417,-0.502,0))
        let spot=V(entryX+foot.x,0,entryZ+foot.z)
        let sea=swell(spot.x,spot.z,touch)
        heel=spot+Y*sea
        crest=sea-foot.y
        let yaw = -0.145+0.298*ease(79,134,t)+0.034*sinf(age*0.155)
        let tilt=firstAngle+0.163*sinf(age*0.222)*expf(-0.043*age)+0.066*sinf(age*0.131)+0.053*ease(6,22,age)
        var at=position * Self.upright(t)
        if t>launch {
            let u=saturate(delta/d0)
            let z=entryZ+0.89*(1-expf(-age*0.104))+0.007*age
            let x=entryX+0.011*age+0.042*sinf(age*0.091)
            let fall=mix(edge.p.y,crest,0.49*u+0.51*u*u)
            let resting=0.202+swell(x,z,t)
            let initial=0.202+swell(entryX,entryZ,touch)
            let rebound=(crest-initial)*expf(-0.177*age)*cosf(0.296*age)
            let pos=t<touch ? V(x0+0.007*delta,fall,z0+0.104*delta) : V(x,resting+rebound,z)
            let pitch=mix(0.086,tilt,u)
            let kick=0.138*sinf(age*0.195)*expf(-0.035*age)
            let spin=0.107*sinf(age*0.127)+kick
            let rot=Frame.ry(mix(-0.03,yaw,u)) * .rz(pitch) * .rx(0.526-0.496*u+spin)
            at=Frame(pos) * rot
        }
        ship=at
        let dolly=ease(2,57,t)
        let rush=ease(44,82,t)
        let drift=ease(87,145,t)
        let dip=ease(82,118,t)
        let pitch=0.094+0.094*dolly+0.645*rush-0.406*dip-0.058*drift
        let az = -0.096+0.303*dolly-0.399*rush+0.292*drift
        let width=0.412+2.041*dolly+1.025*rush-0.337*dip+1.24*drift
        let distance=1.908+2.61*dolly+2.289*rush+1.47*drift
        let target=at.point(V(-0.547+0.531*dolly-0.033*rush,0.073-0.039*dolly,0))
        let a=0.084*hump((t-75)/11)
        // Follow the release a little late, then catch up with the rebound.
        let leave=hump((t-65)/12)
        let strike=hump((t-81)/10)
        let rebound=hump((t-92)/7)
        let driftY=0.047*dolly-0.084*rush-a
        let carry = -0.261*leave+0.517*strike-0.129*rebound
        let base=target+V(0.213*leave-0.145*strike,driftY+carry,0)
        let axis=V(sinf(az)*cosf(pitch),sinf(pitch),cosf(az)*cosf(pitch))
        var cam=Lens()
        let roll = -0.024*dolly+0.057*rush-0.049*dip
        cam.look(base+axis*distance,base,width,roll)
        lens=cam
        sun=unit(V(-0.493,0.68,-0.722))
    }
}
