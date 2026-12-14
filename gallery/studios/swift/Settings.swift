import Darwin
import simd

let richGold=V(0.98,0.58,0.19)
let paleGold=V(0.98,0.72,0.38)
let rhodium=V(0.74,0.8,0.88)
let blackGold=V(0.091,0.064,0.035)
let noir=V(0.008,0.009,0.012)

extension Scene {
    // Table, crown stars, upper girdle wedges and pavilion.
    func brilliant(_ f:Frame,_ r:Float,_ m:Int,_ n:Int = 8,_ aspect:Float = 1,_ pavilion:Bool = true) {
        let a=tau/Float(n)
        func wp(_ j:Float,_ radius:Float,_ z:Float)->V {
            f.point(pol(j*a,radius*r,z*r)*V(1,aspect,1))
        }
        for i in 0..<n {
            let j=Float(i)
            let t=wp(j,0.49,0.46), u=wp(j+1,0.49,0.46)
            let s=wp(j+0.5,0.73,0.29)
            let x=wp(j,1,0), y=wp(j+1,1,0), h=wp(j+0.5,1,0)
            facet(t,u,f.point(Z*r*0.46),m)
            facet(t,s,u,m)
            facet(x,t,s,m); facet(x,s,h,m)
            facet(y,h,s,m); facet(y,s,u,m)
            if pavilion {
                let p=f.point(-Z*r*0.74)
                facet(p,y,h,m); facet(p,h,x,m)
            }
        }
    }
    func setting(_ f:Frame,_ r:Float,_ gem:Int,_ bezel:Int,_ n:Int = 8,_ aspect:Float = 1) {
        brilliant(f,r,gem,n,aspect,false)
        let path=(0...32).map{ i in f.point(pol(Float(i)*tau/32,r*1.015,0)*V(1,aspect,1)) }
        tube(path,[r*0.095],bezel,8)
        for i in 0..<4 {
            let p=f.point(pol(Float(i)*pi/2+pi*0.25,0.91*r,0.132*r)*V(1,aspect,1))
            ball(p,r*0.108,bezel,8)
        }
    }
    func dust(_ count:Int,_ tint:V,_ length:Float,_ seed:Int,_ gain:Float = 1) {
        for i in 0..<count {
            let j=seed+i*13
            let fi=Float(i)*1.318
            let scale=hash(j+2)
            let f=hash(j+4)*0.56 + time*(0.07+0.08*hash(i))
            let p=lens.aim+V((hash(j)-0.5)*length*1.85+0.13*cosf(fi+time*5),
                             (hash(j+1)-0.5)*length*1.32+0.18*time,
                             -0.41+scale*0.62+0.07*sinf(f*6+fi))
            let glow=gain*(0.2+0.77*sq(sinf(fi+f*12)))
            let k=hash(j+7)
            let radius=(0.002+0.006*scale+0.023*fourth(k))*(length/3.5)
            sparkle(p,radius,tint*glow*(1-0.89*sq(k)))
        }
    }
    func jewelCore(_ f:Frame,_ radius:Float,_ m:Int,_ trim:Int,_ count:Int) {
        oval(f,V(1,1,0.68)*radius,m,32,20)
        torus(f,radius*1.017,radius*0.088,trim,60,10)
        for i in 0..<count {
            let a=Float(i)*tau/Float(count)
            ball(f.point(pol(a,radius*1.17,0)),radius*0.076,trim,8)
        }
    }
}
