import simd
import Darwin

struct Ride {
    let t:Float, turns:Float, crank:Float, travel:Float
    let air:Float, jolt:Float, flare:Float, proud:Float, breath:Float
    let roll:Float, sway:Float, seat:V
    static let tyreRadius:Float=0.524
    static let rear=V(-1.006,tyreRadius,0)
    static let front=V(0.986,tyreRadius,0)
    static let axle=V(-0.025,0.506,0)
    static let saddle=V(-0.358,1.196,0)
    static let arm:Float=0.282
    init(_ time:Float) {
        t=time
        let pause=step(2.98,3.95,t)
        turns=0.149+0.795*t-0.175*pause+0.016*sinf(3.1*t)
        crank = -tau*turns
        travel=turns*2*tau*Ride.tyreRadius
        air=step(2.79,3.13,t)*step(4.81,3.32,t)
        jolt=peak((t-3.16)/0.235)-0.44*peak((t-3.47)/0.292)
        flare=step(2.99,3.67,t)*step(5.08,4.08,t)
        proud=step(4.59,5.43,t)
        breath=sinf(3.75*t+0.5)
        roll = -0.035*cosf(crank)+0.143*peak((t-3.18)/0.33)-0.095*peak((t-3.77)/0.4)+0.032*peak((t-4.3)/0.37)
        sway=0.043*sinf(crank+0.25)-roll*0.47
        seat = Ride.saddle + yAxis*(0.009*cosf(2*crank)-0.028*jolt)
    }
    func cycle(_ p:V)->V {
        let c=cosf(roll*0.67),s=sinf(roll*0.67)
        return V(p.x,c*p.y-s*p.z,s*p.y+c*p.z)
    }
    func pin(_ side:Float)->V {
        Ride.axle + V(Ride.arm*cosf(crank)*side,Ride.arm*sinf(crank)*side,0.176*side)
    }
    func pitch(_ side:Float)->Float { -0.072-0.185*sinf(crank-0.95)*side+0.08*jolt }
    func rider(_ p:V)->V {
        let h=p.y-1.2
        let off=V(0.020*sinf(crank)-0.052*jolt,seat.y-Ride.saddle.y,sway)
        let q=p+off*step(0,0.62,h)
        return cycle(q+V(0.02*h*breath, (seat.y-Ride.saddle.y)*(1-step(0,0.62,h)), -h*roll*0.82))
    }
}

struct Camera {
    var eye:V, right:V, up:V, back:V, sun:V, focus:V
    var scale:Float, depth:Float, screen:Q
    init(_ k:Ride,_ w:Int,_ h:Int) {
        screen=Q(Float(w),Float(h))*0.5
        let progress = step(-0.23,3.12,k.t)
        let pull=step(2.53,3.49,k.t)*step(5.45,4.16,k.t)
        let yaw=0.51-0.433*progress+0.106*pull-0.042*k.proud
        let pitch=0.052-0.025*pull+0.006*sinf(k.t*1.25)
        let a=cosf(yaw), b=sinf(yaw)
        right=V(a,0,-b); back=V(b*cosf(pitch),sinf(pitch),a*cosf(pitch))
        up=cross(back,right)
        let centerX=0.084+0.086*progress-0.405*pull+0.045*k.proud
        focus=V(centerX,1.508+0.394*pull+0.069*k.proud+0.015*k.breath,0)
        depth=6.84+1.65*progress+0.6*pull
        eye=focus+back*depth
        scale=Float(h)*depth/(3.498+0.795*pull+0.143*k.proud+0.058*(1-progress))
        let bearing=0.306+0.821*yaw
        sun=unit(V(-sinf(bearing),0.101,-cosf(bearing)))
    }
    @inline(__always) func project(_ p:V)->V {
        let v=p-eye
        let z = -dot(v,back)
        let q=1/max(0.08,z)
        return V(screen.x+dot(v,right)*scale*q,screen.y-dot(v,up)*scale*q,q)
    }
    @inline(__always) func ray(_ x:Float,_ y:Float)->V {
        -back+right*((x-screen.x)/scale)-up*((y-screen.y)/scale)
    }
}
