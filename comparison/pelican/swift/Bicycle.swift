import Darwin
import simd

private let red=rgb(0xf01816), scarlet=rgb(0xc70913), noir=rgb(0x141827)
private let nickel=rgb(0xeff4ff), gold=rgb(0xf8b94f), leather=rgb(0x803728)
private let rubber=rgb(0x151824), cream=rgb(0xffdfaf)
private func radial(_ angle:Float)->V { V(cosf(angle),sinf(angle),0) }

private struct Cycle {
    let s:Scene, k:Ride

    func wheel(_ c:V,_ front:Bool) {
        // Narrow champagne whitewall, rolled bead, polished rims, valve and butted spokes.
        let r=Ride.tyreRadius
        s.ring(c,r-0.047,0.047,rubber,.tyre,128,20,zAxis,0.876)
        s.ring(c,r-0.084,0.017,nickel,.rim,128,12,zAxis,1.32)
        for side:Float in [-1,1] {
            let p=c+zAxis*side*0.0384
            s.ring(p,r-0.052,0.0098,cream,.paint,128,8,zAxis,0.46)
            s.ring(p,r-0.067,0.0028,rgb(0xd3a159),.paint,128,6,zAxis,0.33)
            s.ring(c+zAxis*(side*0.022),r-0.087,0.0039,gold,.brass,112,6)
            let shaft=c+zAxis*side*0.042
            s.rod(c,shaft,0.033,nickel,.chrome,16)
            s.rod(shaft,shaft+zAxis*(side*0.017),0.051,nickel,.chrome,24)
            s.ring(shaft,0.046,0.0058,gold,.brass,30,6)
            s.rod(shaft,shaft+zAxis*(side*0.063),0.022,noir,.paint)
            s.rod(c+zAxis*(side*0.084),c+zAxis*(side*0.106),0.027,nickel,.chrome,6)
            s.rod(c+zAxis*(side*0.104),c+zAxis*(side*0.11),0.015,gold,.brass)
            for i in 0..<7 {
                let phase=tau*Float(i)/7+2*k.crank+(front ? 0.12:0)+side*0.2244
                let d=radial(phase)
                let anchor=shaft+radial(phase+0.657*side)*0.039
                let nip=c+d*(r-0.096)+zAxis*(side*0.008)
                s.rod(anchor,nip,0.0027,nickel,.spoke,5,nil,false)
                s.rod(nip-0.015*d,nip,0.0053,gold,.brass,6)
                s.ball(anchor,0.006,nickel,.chrome,6)
            }
        }
        let valve=radial(2*k.crank+(front ? 0.55:-0.67))
        s.rod(c+valve*(r-0.092),c+valve*(r-0.127),0.0065,noir,.paint,8)
        s.rod(c+valve*(r-0.125),c+valve*(r-0.141),0.0069,nickel,.chrome,8)
        // Rolled enamel mudguard. The side piping follows the compound curvature.
        let begin:Float=front ? 1.01:0.60
        let end:Float=front ? 2.78:3.336
        func blade(_ u:Float,_ v:Float)->V {
            let a=mix(begin,end,u)
            let t=(v-0.5)*2.36
            return c+radial(a)*(r-0.003+0.055*cosf(t))+zAxis*(sinf(t)*0.065)
        }
        s.surface(56,12,.enamel) { u,v in (blade(u,v),red) }
        for side:Float in [-1,1] {
            let v:Float=side>0 ? 1:0
            s.hose(49,6,.enamel) { u in (blade(u,v),0.0074,scarlet) }
            s.hose(49,5,.brass) { u in (blade(u,0.5+0.36*side),0.0026,gold) }
            let stay=blade(0.905,v)+zAxis*(0.009*side)
            s.rod(c+zAxis*(side*0.081),stay,0.0067,nickel,.chrome,7)
            s.ball(stay,0.011,nickel,.chrome)
        }
        let tip=blade(1,0.5)
        if !front {
            s.oval(tip+V(-0.006,0.041,0),V(0.026,0.046,0.042),gold,.brass,16)
            s.oval(tip+V(-0.023,0.041,0),V(0.018,0.036,0.035),rgb(0xff2914),.enamel,16)
        }
    }
    func structure() {
        let rear=Ride.rear, front=Ride.front, a=Ride.axle
        let seat=V(-0.302,1.045,0)
        let low=V(0.747,0.871,0), high=V(0.669,1.155,0)
        let axis=unit(high-low)
        let fork=low-axis*0.038
        for side:Float in [-1,1] {
            let f=front+zAxis*(side*0.075)
            let q=fork+zAxis*(side*0.066)
            let forkLine=[f,f+V(-0.081,0.037,0),V(0.805,0.729,0.069*side),q,low]
            s.path(forkLine,0.018,red,.enamel,28,14,0.036)
            s.path([f,f+V(-0.066,0.027,0),V(0.866,0.625,0.07*side)],0.0193,nickel,.chrome,14,12,0.024)
            let stay=rear+zAxis*(side*0.064)
            s.rod(stay,a+zAxis*(side*0.044),0.018,scarlet,.enamel,10,0.028)
            s.path([stay,V(-0.746,0.736,side*0.061),V(-0.452,0.985,0.052*side),seat],0.016,red,.enamel,20,12,0.023)
            s.rod(stay,stay+zAxis*(side*0.02),0.044,red,.enamel,17)
            s.rod(f,f+zAxis*(side*0.02),0.038,red,.enamel,17)
        }
        s.rod(a,seat,0.036,red,.enamel,18)
        let post=unit(seat-a)
        s.rod(seat,seat+post*0.088,0.026,nickel,.chrome,16)
        s.rod(seat-post*0.024,seat+post*0.013,0.043,nickel,.chrome,18)
        s.ring(seat-post*0.048,0.037,0.0045,gold,.brass,22,6,post)
        s.rod(fork,high,0.043,red,.enamel,20)
        s.rod(fork-axis*0.015,fork+axis*0.014,0.051,nickel,.chrome,20)
        s.rod(high,high+axis*0.029,0.048,nickel,.chrome,20)
        s.ring(high-axis*0.021,0.044,0.0045,gold,.brass,22,6,axis)
        s.ring(low+axis*0.008,0.044,0.0045,gold,.brass,22,6,axis)
        s.rod(a-zAxis*0.061,a+zAxis*0.062,0.067,scarlet,.enamel,24)
        let lower=[a,V(0.281,0.559,0),V(0.515,0.692,0),low]
        s.path(lower,0.042,red,.enamel,25,18)
        let arch=[seat-post*0.105,V(0.033,0.913,0),V(0.318,0.991,0),high-axis*0.21]
        s.path(arch,0.036,red,.enamel,30,16)
        s.hose(25,6,.brass) { u in (spline(arch,u)+zAxis*0.035,0.0036,gold) }
        s.hose(16,6,.brass) { u in (spline(lower,u)+zAxis*0.041,0.003,gold) }
        // Sprung leather saddle with a piped edge.
        let seatP=k.seat+V(-0.015,-0.046,0)
        for side:Float in [-1,1] {
            let spring=seatP+V(-0.068,-0.092,side*0.062)
            s.hose(32,6,.chrome) { u in
                (spring+V(0.024*cosf(6*pi*u),0.083*u,sinf(6*pi*u)*0.023),0.006,nickel)
            }
            s.path([spring,seat+post*0.065,seatP+V(0.129,-0.024,side*0.039)],0.008,nickel,.chrome)
        }
        s.surface(30,24,.leather,true) { u,v in
            let r=sqrtf(max(0.0001,1-sq(2*u-1)))
            let width=(0.137-0.077*step(0.25,0.63,u))*r
            let dip=0.049*r*cosf(v*tau)
            let height=dip+0.031*sq(2*u-1)
            return (seatP+V((u-0.5)*0.419,height,width*sinf(v*tau)),mix(leather,rgb(0xc06838),sat(cosf(v*tau))))
        }
        // High swept-back bars keep open air under the pelican's bill.
        let stem=high+axis*0.186
        let bar=stem+V(0.096,0.044,0)
        s.path([high,stem,bar],0.022,nickel,.chrome,17,14)
        s.rod(bar-zAxis*0.044,bar+zAxis*0.044,0.038,gold,.brass,16)
        for side:Float in [-1,1] {
            let joint=bar+V(-0.085,0.087,0.262*side)
            let handle=joint+V(-0.143,0.025,0.045*side)
            let curve=[bar,bar+V(0.042,0.013,0.161*side),bar+V(0.019,0.062,0.227*side),joint,handle]
            s.path(curve,0.018,nickel,.chrome,26,13)
            s.rod(joint,handle,0.028,leather,.leather,15,0.033)
            let along=unit(handle-joint)
            s.rod(joint-along*0.019,joint+along*0.009,0.029,gold,.brass,14)
            s.rod(handle-along*0.013,handle+along*0.011,0.034,nickel,.chrome,14)
            for j in 1...6 {
                s.ring(mix(joint,handle,Float(j)/7),0.029,0.0029,rgb(0x5c2a22),.leather,16,5,along)
            }
            s.path([joint,joint+V(-0.028,-0.048,0.03*side),handle+V(0.019,-0.071,0.043*side)],0.007,nickel,.chrome)
            let loop=[joint,bar+V(0.136,0.011,0.187*side),high+V(0.14,-0.038,side*0.106),low+V(0.016,0.016,0.051*side)]
            s.path(loop,0.005,noir,.paint,25,6)
        }
        let bell=bar+V(-0.021,0.102,0.176)
        s.rod(bell-yAxis*0.081,bell,0.009,nickel,.chrome)
        s.oval(bell,V(0.048,0.035,0.048),gold,.brass)
        s.ring(bell-yAxis*0.007,0.047,0.0045,noir,.paint,22,6,yAxis)
        let lamp=high+V(0.188,0.027,0)
        s.rod(high, lamp,0.017,nickel,.chrome)
        s.oval(lamp,V(0.103,0.081,0.079),gold,.brass,24)
        s.ring(lamp+xAxis*0.058,0.071,0.012,nickel,.chrome,29,8,xAxis)
        s.oval(lamp+xAxis*0.065,V(0.029,0.069,0.069),V(1.15,0.902,0.614),.glass,24)
        s.glints.append((lamp+V(0.084,0.041,0.022),0.089,V(1.1,0.834,0.55)))
    }
    func drive() {
        // Exact external tangents and closure of a 44:22 drivetrain.
        let a=Ride.axle+zAxis*0.094
        let b=Ride.rear+zAxis*0.094
        let d=length(a-b), e=unit(a-b), f=cross(zAxis,e)
        let links=120
        var r:Float=0.161
        for _ in 0..<8 {
            let theta=acosf(-r/(2*d))
            let len=2*sqrtf(d*d-r*r*0.25)+r*(theta+pi)
            r=len*44/(tau*Float(links))
        }
        let pitch=tau*r/44, theta=acosf(-r/(2*d))
        let tangent=sqrtf(d*d-0.25*r*r), arc=2*r*theta
        let circuit=Float(links)*pitch
        func polar(_ x:Float)->V { e*cosf(x)+f*sinf(x) }
        func chain(_ s:Float)->V {
            let l=fract(s/circuit)*circuit
            if l<tangent { return mix(b+polar(theta)*(r/2),a+polar(theta)*r,l/tangent) }
            if l<tangent+arc { return a+polar(theta-(l-tangent)/r)*r }
            if l<2*tangent+arc { return mix(a+polar(-theta)*r,b+polar(-theta)*(r/2),(l-tangent-arc)/tangent) }
            return b+polar(-theta-2*(l-2*tangent-arc)/r)*(r/2)
        }
        for i in 0..<links {
            let l=Float(i)*pitch-k.crank*r
            let p=chain(l), q=chain(l+pitch)
            let color=(i%2==0) ? rgb(0xcdb295):rgb(0x48362d)
            s.rod(p,q,0.0096,rgb(0x2e2930),.paint,6,nil,false)
            s.rod(p+zAxis*0.007,q+zAxis*0.007,0.0074,color,.rim,7,nil,false)
            s.rod(p+zAxis*0.012,p+zAxis*0.017,0.005,gold,.brass,7)
        }
        for front in [true,false] {
            let radius=front ? r:r/2
            let c=front ? a:b
            let teeth=front ? 44:22
            let phase=front ? k.crank:2*k.crank
            s.ring(c,radius-0.018,0.014,nickel,.rim,64,9,zAxis,0.81)
            s.ring(c+zAxis*0.012,radius-0.021,0.0045,gold,.brass,59,6)
            for j in 0..<teeth {
                let dir=radial(phase+Float(j)*tau/Float(teeth))
                s.rod(c+dir*(radius-0.013),c+dir*radius,0.007,nickel,.chrome,5)
            }
            for j in 0..<5 {
                let dir=radial(phase+Float(j)*tau/5+0.18)
                s.rod(c+dir*0.029,c+dir*(radius-0.025),front ? 0.019:0.012,nickel,.chrome,8,0.012)
                if front { s.ball(c+dir*(radius-0.019)+zAxis*0.011,0.006,gold,.brass,7) }
            }
            s.rod(c-zAxis*0.027,c+zAxis*0.018,0.044,nickel,.chrome,24)
        }
        for side:Float in [-1,1] {
            let c=Ride.axle+zAxis*(0.127*side)
            let pedal=k.pin(side)
            let tip=V(pedal.x,pedal.y,c.z)
            s.rod(c,tip,0.029,nickel,.chrome,12,0.021)
            s.rod(c-zAxis*0.021,c+zAxis*0.021,0.039,nickel,.chrome,17)
            s.rod(c-zAxis*0.027,c+zAxis*0.027,0.023,gold,.brass,8)
            s.rod(tip,pedal+zAxis*(0.141*side),0.016,nickel,.chrome,14)
            let slant=k.pitch(side)
            for ox:Float in [-0.082,0.082] {
                let bar=pedal+rotate(xAxis*ox,slant)
                s.rod(bar-zAxis*(side*0.02),bar+zAxis*(side*0.104),0.023,rubber,.tyre,10)
            }
            let cross=pedal+zAxis*(0.12*side)
            s.oval(cross,V(0.122,0.029,0.013),noir,.paint,16,slant)
            s.oval(cross+zAxis*(0.009*side),V(0.082,0.012,0.008),rgb(0xff9212),.enamel,14,slant)
            s.rod(cross,cross+zAxis*(0.022*side),0.013,nickel,.chrome)
        }
    }
}

func bicycle(_ scene:Scene,_ ride:Ride) {
    let start=scene.points.count
    let c=Cycle(s:scene,k:ride)
    c.wheel(Ride.rear,false); c.wheel(Ride.front,true)
    c.structure(); c.drive()
    for i in start..<scene.points.count {
        scene.points[i].p=ride.cycle(scene.points[i].p)
        scene.points[i].n=ride.cycle(scene.points[i].n)
    }
    for i in scene.glints.indices { scene.glints[i].0=ride.cycle(scene.glints[i].0) }
}
