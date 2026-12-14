import Darwin
import simd

// A small, sun-bleached navigation light stands above the lee of the rocks.
func headland(_ s:Scene,_ k:Ride) {
    let clay=rgb(0xc64d34), paint=rgb(0xffeed5), slate=rgb(0x234861)
    let origin=V(52.923-k.travel,-0.62,-95.0)
    do {
        func tube(_ a:Float,_ b:Float,_ r:Float,_ end:Float,_ color:V) {
            s.rod(origin+yAxis*a,origin+yAxis*b,r,color,.cliff,20,end)
        }
        for i in 0..<26 {
            let f=Float(i)/25, u=2*f-1
            let y=peak(u*1.85)*0.512+0.21
            let half=0.368+0.312*random(i+32)
            let p=origin+V(6.6*u,y-0.19,signed(i+93))
            let tone=mix(rgb(0x1d5368),rgb(0x386369),random(i+11))
            s.oval(p,V(0.868,half,0.651),tone,.cliff,9,0.174*signed(777+i))
        }
        tube(0.731,1.46,1.25,1.16,slate)
        tube(1.461,1.948,0.925,0.881,clay)
        tube(1.948,3.52,0.881,0.713,paint)
        tube(3.52,4.09,0.713,0.66,clay)
        tube(4.09,5.296,0.66,0.543,paint)
        tube(5.296,5.47,0.887,0.895,slate)
        tube(5.47,5.55,0.603,0.581,clay)
        tube(5.55,6.304,0.451,0.451,slate)
        tube(6.304,6.883,0.746,0.063,clay)
        tube(6.88,7.22,0.051,0.042,slate)
        for i in 0..<12 {
            let u=Float(i)*tau/12
            let p=origin+V(cosf(u)*0.839,5.46,sinf(u)*0.839)
            s.rod(p,p+yAxis*0.434,0.024,slate,.cliff,5)
        }
        s.ring(origin+yAxis*5.89,0.839,0.032,slate,.cliff,24,5,yAxis)
        for i in 0..<3 {
            let p=origin+V(-0.29,2.506+1.068*Float(i),0.777-0.118*Float(i))
            s.oval(p,V(0.138,0.268,0.116),slate,.cliff,9)
        }
        let light=origin+V(-0.171,5.93,0.425)
        s.ball(light,0.234,V(1.234,1.001,0.704),.lamp,12)
        s.glints.append((light,1.27,V(0.48,0.289,0.11)))
    }
    func sail(_ x:Float,_ z:Float,_ r:Float,_ stripe:V,_ id:Int) {
        let bob=sinf(k.t*2.043+Float(id))
        let p=V(x-k.travel+0.281*k.t,-0.608+0.021*bob,z)
        let keel=p+V(0,0.066,0)
        let mast=V(0.05*bob,1.445,0)*r
        s.oval(keel,V(0.627,0.129,0.183)*r,slate,.canvas,16,0.027*bob)
        s.rod(keel,keel+mast,0.014*r,slate,.canvas,6)
        for side:Float in [-1,1] {
            let height:Float=side>0 ? 0.83:1
            s.surface(9,8,.canvas) { u,v in
                let width=(0.604-0.112*side)*(1-u)
                let point=keel+mast*(0.113+height*0.862*u)
                let curve=V(side*(0.026+width*v),0.061*v*(1-u),width*sinf(pi*v)*0.276)
                let tint=side>0 ? paint:mix(paint,stripe,step(0.198,0.22,u)*step(0.383,0.345,u))
                return (point+r*curve,tint)
            }
        }
        s.oval(p,V(0.932,0.034,0.121)*r,paint,.canvas,16)
    }
    sail(-17.841,-24.5,1.17,clay,1)
    sail(-15.96,-27.71,0.715,slate,2)
    sail(12.621,-24.638,0.92,clay,3)
    sail(29.273,-18.592,1.15,rgb(0xe99943),4)
}
