import Darwin
import simd

typealias V = SIMD3<Float>
typealias Q = SIMD2<Float>
typealias S = SIMD4<Float>
let xAxis = V(1,0,0), yAxis = V(0,1,0), zAxis = V(0,0,1)
let black = V.zero, white = V(repeating:1)
let pi = Float.pi, tau = 2*Float.pi
@inline(__always) func sq(_ a:Float)->Float { a*a }
@inline(__always) func dot(_ a:V,_ b:V)->Float { simd_dot(a,b) }
@inline(__always) func cross(_ a:V,_ b:V)->V { simd_cross(a,b) }
@inline(__always) func length(_ a:V)->Float { simd_length(a) }
@inline(__always) func unit(_ a:V)->V { a / sqrtf(max(1e-16, dot(a,a))) }
@inline(__always) func sat(_ a:Float)->Float { max(0,min(1,a)) }
@inline(__always) func sat(_ a:V)->V { simd_clamp(a, black, white) }
@inline(__always) func mix(_ a:V,_ b:V,_ t:Float)->V { a + (b-a)*t }
@inline(__always) func mix(_ a:Float,_ b:Float,_ t:Float)->Float { a+(b-a)*t }
@inline(__always) func ease(_ x:Float)->Float { let t = sat(x); return t*t*(3-2*t) }
@inline(__always) func step(_ a:Float,_ b:Float,_ x:Float)->Float { ease((x-a)/(b-a)) }
@inline(__always) func peak(_ x:Float)->Float { let a = sat(1-x*x); return a*a }
@inline(__always) func fract(_ x:Float)->Float { x-floorf(x) }
@inline(__always) func power4(_ x:Float)->Float { sq(sq(x)) }
@inline(__always) func power8(_ x:Float)->Float { sq(power4(x)) }
@inline(__always) func rotate(_ p:V,_ a:Float)->V {
    let c=cosf(a), s=sinf(a)
    return V(c*p.x-s*p.y, s*p.x+c*p.y, p.z)
}
@inline(__always) func rgb(_ hex:Int)->V { V(Float((hex>>16)&255),Float((hex>>8)&255),Float(hex&255))/255 }
@inline(__always) func hash32(_ n:UInt32)->UInt32 {
    var x = n
    x = (x ^ (x >> 16)) &* 0x7feb352d
    x = (x ^ (x >> 15)) &* 0x846ca68b
    return x ^ (x >> 16)
}
@inline(__always) func random(_ x:Int)->Float { Float(hash32(UInt32(truncatingIfNeeded:x)) & 65535) / 65535 }
@inline(__always) func signed(_ x:Int)->Float { random(x)*2-1 }
@inline(__always) func curve(_ p:V,_ a:V,_ b:V,_ q:V,_ t:Float)->V {
    let u = 1-t
    return p*(u*u*u) + a*(3*u*u*t) + b*(3*u*t*t) + q*(t*t*t)
}
func spline(_ points:[V], _ t:Float)->V {
    let f=sat(t)*Float(points.count-1)
    let i=min(points.count-2,Int(f))
    let u=f-Float(i)
    let a=points[max(0,i-1)], b=points[i], c=points[i+1], d=points[min(i+2,points.count-1)]
    let m = (c-a)*0.5, n=(d-b)*0.5
    let f1=(c-b)*3-2*m-n
    let f2=(b-c)*2+m+n
    return b+(m+(f1+f2*u)*u)*u
}

enum Mat: Int32 {
    case ivory, feather, beak, skin, eye, iris, lamp, enamel, chrome, brass, leather, tyre, 
         rim, paint, water, foam, spray, cliff, canvas, glass, spoke, featherDark, down
}
struct Vertex {
    var p:V
    var n:V
    var color:V
    var uv:Q
    init(_ p:V,_ n:V,_ c:V,_ uv:Q = .zero) { self.p=p; self.n=n; color=c; self.uv=uv }
}
struct Face {
    var a:Int32, b:Int32, c:Int32
    var mat:Mat
    init(_ a:Int,_ b:Int,_ c:Int,_ mat:Mat) {
        self.a=Int32(a); self.b=Int32(b); self.c=Int32(c); self.mat=mat
    }
}

final class Scene {
    var points=[Vertex]()
    var faces=[Face]()
    var glints=[(V,Float,V)]()
    init() {
        points.reserveCapacity(160000); faces.reserveCapacity(280000)
    }
    func grid(_ nu:Int,_ nv:Int,_ mat:Mat,_ shape:(Float,Float)->Vertex) {
        let base=points.count
        for i in 0...nu {
            for j in 0...nv {
                let u=Float(i)/Float(nu), v=Float(j)/Float(nv)
                points.append(shape(u,v))
                if i < nu && j < nv {
                    let a = base+i*(nv+1)+j, b=a+nv+1
                    faces.append(Face(a,b,b+1,mat))
                    faces.append(Face(a,b+1,a+1,mat))
                }
            }
        }
    }
    func surface(_ nu:Int,_ nv:Int,_ mat:Mat,_ wrap:Bool = false,_ shape:(Float,Float)->(V,V)) {
        let start=points.count
        grid(nu,nv,mat) { u,v in
            let (p,c)=shape(u,v)
            return Vertex(p,.zero,c,Q(u,v))
        }
        for i in 0...nu {
            for j in 0...nv {
                let k=start+i*(nv+1)+j
                let ia=i==0 ? k : k-nv-1
                let ib=i==nu ? k : k+nv+1
                let ja=j==0 ? (wrap ? k+nv-1:k) : k-1
                let jb=j==nv ? (wrap ? k-nv+1:k) : k+1
                let du=points[ib].p-points[ia].p
                let dv=points[jb].p-points[ja].p
                points[k].n=unit(cross(du,dv))
            }
        }
    }
    func egg(_ center:V,_ a:V,_ b:V,_ d:V,_ color:V,_ mat:Mat,_ n:Int = 18) {
        let an=a/max(1e-12,dot(a,a)), bn=b/max(1e-12,dot(b,b)), dn=d/max(1e-12,dot(d,d))
        grid(max(3,n/2),n,mat) { u,v in
            let phi=pi*(u-0.5), r=cosf(phi)
            let x=r*cosf(tau*v), y=sinf(phi), z=r*sinf(tau*v)
            return Vertex(center+a*x+b*y+d*z, unit(an*x+bn*y+dn*z), color,Q(u,v))
        }
    }
    func oval(_ p:V,_ size:V,_ c:V,_ mat:Mat,_ n:Int = 18,_ angle:Float = 0) {
        egg(p,rotate(xAxis*size.x,angle),rotate(yAxis*size.y,angle),zAxis*size.z,c,mat,n)
    }
    func ball(_ p:V,_ r:Float,_ c:V,_ mat:Mat,_ n:Int = 12) {
        oval(p,white*r,c,mat,n)
    }
    func rod(_ p:V,_ q:V,_ r:Float,_ c:V,_ mat:Mat,_ n:Int=12,_ rEnd:Float?=nil,_ caps:Bool = true) {
        let ab=q-p
        let z=unit(ab)
        let a=unit(cross(z,abs(z.z)<0.9 ? zAxis : yAxis)), b=cross(z,a)
        let end=rEnd ?? r
        let slope=z*((r-end)/max(1e-6,length(ab)))
        grid(1,n,mat) { u,v in
            let nrm=a*cosf(v*tau)+b*sinf(v*tau)
            return Vertex(p+ab*u+nrm*mix(r,end,u),unit(nrm+slope),c,Q(u,v))
        }
        if caps {
            disk(p,a*r,b*r,c,mat,n); disk(q,a*end,b*end,c,mat,n)
        }
    }
    func disk(_ p:V,_ a:V,_ b:V,_ c:V,_ mat:Mat,_ n:Int) {
        let norm=unit(cross(a,b))
        let start=points.count
        points.append(Vertex(p,norm,c))
        for i in 0..<n {
            let t=tau*Float(i)/Float(n)
            points.append(Vertex(p+a*cosf(t)+b*sinf(t),norm,c))
            faces.append(Face(start,start+1+i,start+1+(i+1)%n,mat))
        }
    }
    func hose(_ steps:Int,_ sides:Int,_ mat:Mat,_ up:V = zAxis,_ shape:(Float)->(V,Float,V)) {
        var y=up
        var a=V.zero, b=V.zero, p=V.zero, c=V.zero
        var r:Float=0
        grid(steps,sides,mat) { u,v in
            if v == 0 {
                let h = 0.35/Float(steps)
                let l=shape(max(0,u-h)), m=shape(u), q=shape(min(1,u+h))
                let axis=unit(q.0-l.0)
                if abs(dot(axis,y)) > 0.995 { y=abs(axis.x) < 0.8 ? xAxis : yAxis }
                a=unit(cross(axis,y)); b=cross(a,axis); y=b
                (p,r,c)=m
            }
            let norm=a*cosf(v*tau)+b*sinf(v*tau)
            return Vertex(p+norm*r,norm,c,Q(u,v))
        }
    }
    func path(_ line:[V],_ r:Float,_ c:V,_ mat:Mat,_ steps:Int=16,_ n:Int=10,_ end:Float?=nil) {
        hose(steps,n,mat) { u in (spline(line,u),mix(r,end ?? r,u),c) }
    }
    func ring(_ p:V,_ radius:Float,_ width:Float,_ c:V,_ mat:Mat,_ n:Int=48,_ m:Int=8,_ axis:V = zAxis,_ zScale:Float=1) {
        let a=unit(cross(abs(axis.y)<0.93 ? yAxis:zAxis,axis)), b=cross(axis,a)
        grid(n,m,mat) { u,v in
            let d=a*cosf(tau*u)+b*sinf(tau*u)
            let q=d*cosf(tau*v), z=axis*sinf(tau*v)
            return Vertex(p+d*radius+(q+z*zScale)*width,unit(q+z/zScale),c,Q(u,v))
        }
    }
}
