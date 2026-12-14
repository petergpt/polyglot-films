import Darwin
import simd

extension Scene {
    func ring(_ f:Frame,_ r:Float,_ width:Float,_ height:Float,_ m:Int,_ n:Int=96) {
        let o=r+width*0.5,i=r-width*0.5,u=height*0.5,e=min(width,height)*0.19
        let profile=[U(i,-u+e),U(i,u-e),U(i+e,u),U(o-e,u),U(o,u-e),U(o,-u+e),U(o-e,-u),U(i+e,-u),U(i,-u+e)]
        lathe(f,profile,m,n)
    }
    func plate(_ f:Frame,_ poly:[U],_ h:Float,_ m:Int) {
        let pts=poly.map{f.point(V($0.x,$0.y,0))}, lift=f.z*h
        let center=pts.reduce(O,+)/Float(pts.count)
        for i in 0..<pts.count {
            let a=pts[i],b=pts[(i+1)%pts.count]
            rect(a,b,b+lift,a+lift,m)
            facet(a+lift,b+lift,center+lift,m)
            facet(center,b,a,m)
        }
    }
    func screw(_ f:Frame,_ r:Float,_ m:Int,_ slit:Int,_ angle:Float) {
        cyl(f,r,0.38*r,m,24,bevel:r*0.17)
        let q=(f * .rz(angle)).offset(Z*r*0.383)
        plane(q,r*0.83,r*0.097,slit)
        let d=V(0.0,0.13*r,0)
        for side:Float in [-1,1] {
            bar(q.point(-0.77*r*X+d*side),q.point(0.77*r*X+d*side),r*0.026,m,6)
        }
    }
    func cog(_ f:Frame,_ teeth:Int,_ pitch:Float,_ width:Float,_ depth:Float,_ m:Int,_ arms:Int=6) {
        let r=Float(teeth)*pitch/2, delta=tau/Float(teeth)
        ring(f,r-width*0.5-0.64*pitch,width,depth,m,max(64,teeth*2))
        let z=depth*0.48
        let tooth:[U]=[U(-1.01,-0.82),U(0.33,-0.56),U(0.96,-0.44),U(0.96,0.44),U(0.33,0.56),U(-1.01,0.82)].map{$0*pitch}
        for j in 0..<teeth {
            let a=Float(j)*delta
            let local=(f * .rz(a)).offset(V(r,0,-z))
            plate(local,tooth,2*z,m)
        }
        let radius=r-width-0.53*pitch
        if arms==0 || radius<0.113 {
            cyl(f.offset(-Z*z),radius+0.018,2*z,m,48)
        } else {
            let o=min(radius*0.46,0.142)
            cyl(f.offset(-Z*depth*0.79),o,depth*1.58,m,36,bevel:0.013)
            let base=0.151*radius
            let blade=[U(o*0.63,-base),U(radius+0.035,base*0.72),U(radius+0.035,base*1.61),U(o*0.41,base*0.64)]
            for i in 0..<arms {
                plate((f * .rz(Float(i)*tau/Float(arms))).offset(-Z*z),blade,2*z,m)
            }
        }
        torus(f.offset(Z*z),r-width*0.36-pitch,0.008,m,96,6)
    }
}
