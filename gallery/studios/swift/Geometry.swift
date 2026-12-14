// Parametric surfaces and mechanical primitives. Local coordinates are right handed.
import Darwin
import simd

typealias V = SIMD3<Float>
typealias U = SIMD2<Float>
let O = V.zero
let I = V(repeating: 1)
let X = V(1,0,0), Y = V(0,1,0), Z = V(0,0,1)
let pi = Float.pi
let tau = 2 * Float.pi
@inline(__always) func sq(_ x: Float) -> Float { x*x }
@inline(__always) func fourth(_ x: Float) -> Float { let y = x*x; return y*y }
@inline(__always) func saturate(_ x: Float) -> Float { min(max(x,0),1) }
@inline(__always) func mix(_ a:Float,_ b:Float,_ t:Float)->Float{ a+(b-a)*t }
@inline(__always) func mix(_ a:V,_ b:V,_ t:Float)->V{ a+(b-a)*t }
@inline(__always) func mix(_ a:U,_ b:U,_ t:Float)->U{ a+(b-a)*t }
@inline(__always) func ease(_ lo: Float,_ hi: Float,_ t: Float)->Float {
    let s = saturate((t-lo)/(hi-lo)); return s*s*(3-2*s)
}
@inline(__always) func frac(_ x:Float)->Float { x-floorf(x) }
@inline(__always) func hump(_ x:Float)->Float { let a = saturate(1-x*x); return a*a }
@inline(__always) func unit(_ v:V)->V { v * simd_rsqrt(max(simd_length_squared(v),1e-18)) }
@inline(__always) func pol(_ a:Float,_ r:Float = 1,_ z:Float = 0)->V { V(cosf(a)*r,sinf(a)*r,z) }
@inline(__always) func perp(_ v:V)->V { unit(cross(v,abs(v.z)<0.86 ? Z : Y)) }
@inline(__always) func rot2(_ v:V,_ a:Float)->V { let c = cosf(a), s = sinf(a); return V(v.x*c-v.y*s,v.x*s+v.y*c,v.z) }
@inline(__always) func hash(_ a:Int)->Float {
    var x = UInt32(truncatingIfNeeded: a &+ 1)
    x ^= x >> 16; x &*= 0x7feb352d; x ^= x >> 15; x &*= 0x846ca68b; x ^= x >> 16
    return Float(x >> 8) * (1.0 / 16777216)
}
func bez(_ p:V,_ q:V,_ r:V,_ s:V,_ t:Float)->V {
    let a = mix(p,q,t), b = mix(q,r,t), c = mix(r,s,t)
    return mix(mix(a,b,t),mix(b,c,t),t)
}
struct Frame {
    var p:V, x:V, y:V, z:V
    init(_ p:V = O, _ x:V = X,_ y:V = Y,_ z:V = Z) { self.p=p; self.x=x; self.y=y; self.z=z }
    init(_ p:V,normal n:V,up initial:V = Y) {
        self.p = p; z = unit(n); x = unit(cross(initial,z)); y = cross(z,x)
    }
    static func rx(_ a:Float)->Frame {
        let c=cosf(a),s=sinf(a)
        return Frame(O,X,V(0,c,s),V(0,-s,c))
    }
    static func ry(_ a:Float)->Frame {
        let c=cosf(a),s=sinf(a)
        return Frame(O,V(c,0,-s),Y,V(s,0,c))
    }
    static func rz(_ a:Float)->Frame {
        let c=cosf(a),s=sinf(a)
        return Frame(O,V(c,s,0),V(-s,c,0),Z)
    }
    @inline(__always) func vec(_ v:V)->V { x*v.x+y*v.y+z*v.z }
    @inline(__always) func point(_ v:V)->V { p+vec(v) }
    @inline(__always) func unvec(_ v:V)->V { V(dot(v,x),dot(v,y),dot(v,z)) }
    @inline(__always) func local(_ v:V)->V { unvec(v-p) }
    static func * (a:Frame,b:Frame)->Frame { Frame(a.point(b.p),a.vec(b.x),a.vec(b.y),a.vec(b.z)) }
    func offset(_ v:V)->Frame { Frame(point(v),x,y,z) }
}

struct Vertex { var p:V; var n:V; var uv:U }
struct Tri { var a:Int32, b:Int32, c:Int32, m:Int32 }
enum Surface:Int {
    case plain, enamel, vein, brushed, nacre, crystal, silk, eye, velvet, hammered, lacquer, paper, ice, jade, refract, etched, jewel, ground, midnight, sunburst, ripple, pearl, amber, vinyl, ink, body, petal
}
struct Finish {
    var color: V
    var metal: Float
    var rough: Float
    var coat: Float
    var emit: Float
    var style: Surface
    var color2: V
    var scale: Float
    var k: Float
}
struct Lens {
    var frame = Frame(V(0,0,9))
    var focus: Float = 9
    var span: Float = 4
    var aperture: Float = 0
    var aim: V = O
    mutating func look(_ from:V,_ to:V,_ width:Float,_ roll:Float = 0,_ fStop:Float = 0,_ plane:Float = 0) {
        frame = Frame(from,normal:from-to) * .rz(roll)
        focus = simd_distance(from,to)+plane
        span = width
        aim = to
        aperture = fStop
    }
}
struct Light {
    var key = unit(V(-0.65,0.52,0.8))
    var hue = V(1.16,0.99,0.84)
    var sky = V(0.32,0.4,0.54)
    var fade = V(0.015,0.03,0.04)
    var halo = V(0.12,0.2,0.23)
    var center = U(0.24,0.43)
    var bgSize:Float = 0.67
    var exposure:Float = 1.0
    var strength:Float = 1
    var yaw:Float = 0, pitch:Float = 0
    var bloom:Float = 0.1, glint: Float = 0.3
    var ao:Float = 1, shadow:Float = 0.7
    var noise:Float = 0.6
    var fog:Float = 0
    var wash = V(1,1,1)
}
struct Motif {
    let pos:V
    let size:Float
    let hue:V
    let star:Float
}
final class Scene {
    var vs = [Vertex]()
    var faces = [Tri]()
    var mats = [Finish]()
    var dots = [Motif]()
    var optic:Refractor?
    var pool:PoolImage?
    var paths=[LightPath]()
    var lens = Lens()
    var light = Light()
    var time:Float
    var shot:Int
    var parameter = O
    var local = Frame()
    init(_ id:Int,_ t:Float) { shot=id; time=t; vs.reserveCapacity(60000); faces.reserveCapacity(100000) }
    @discardableResult func mat(_ color:V,_ metal:Float = 0,_ rough:Float = 0.25,_ style:Surface = .plain,
                               coat:Float = 0,emit:Float = 0,b:V = O,s:Float = 1,k:Float = 0)->Int {
        let i = mats.count
        mats.append(Finish(color:color,metal:metal,rough:rough,coat:coat,emit:emit,style:style,color2:b,scale:s,k:k))
        return i
    }
    func sparkle(_ p:V,_ radius:Float,_ color:V,_ star:Float = 0) {
        dots.append(Motif(pos:p,size:radius,hue:color,star:star))
    }
    func triangle(_ a:Int,_ b:Int,_ c:Int,_ m:Int) {
        faces.append(Tri(a:Int32(a),b:Int32(b),c:Int32(c),m:Int32(m)))
    }
    func rect(_ a:V,_ b:V,_ c:V,_ d:V,_ m:Int) {
        let n = unit(cross(b-a,d-a)), i = vs.count
        vs.append(Vertex(p:a,n:n,uv:U(0,0))); vs.append(Vertex(p:b,n:n,uv:U(1,0)))
        vs.append(Vertex(p:c,n:n,uv:U(1,1))); vs.append(Vertex(p:d,n:n,uv:U(0,1)))
        triangle(i,i+1,i+2,m); triangle(i,i+2,i+3,m)
    }
    func facet(_ a:V,_ b:V,_ c:V,_ m:Int) {
        let n=unit(cross(b-a,c-a)), i=vs.count
        vs.append(Vertex(p:a,n:n,uv:U(0,0))); vs.append(Vertex(p:b,n:n,uv:U(1,0))); vs.append(Vertex(p:c,n:n,uv:U(0,1)))
        triangle(i,i+1,i+2,m)
    }
    func join(_ start:Int,_ nu:Int,_ nv:Int,_ m:Int) {
        for y in 0..<nv { for x in 0..<nu {
            let a = start+y*(nu+1)+x, b = a+nu+1
            triangle(a,a+1,b,m); triangle(a+1,b+1,b,m)
        }}
    }
    func patch(_ nu:Int,_ nv:Int,_ m:Int,_ pose:Frame = Frame(), wrap:Bool = false,_ f:(Float,Float)->V) {
        let start = vs.count
        for j in 0...nv {
            for i in 0...nu {
                let uv=U(Float(i)/Float(nu),Float(j)/Float(nv))
                vs.append(Vertex(p:pose.point(f(uv.x,uv.y)),n:O,uv:uv))
            }
        }
        let row = nu+1
        for j in 0...nv {
            for i in 0...nu {
                let k = start+j*row+i
                let qi = (i==nu ? (wrap ? 1-nu : 0) : 1)
                let pi = (i==0 ? (wrap ? nu-1 : 0) : -1)
                let du = vs[k+qi].p-vs[k+pi].p
                let dv = vs[j==nv ? k:k+row].p-vs[j==0 ? k:k-row].p
                var no = cross(du,dv)
                if simd_length_squared(no)<1e-21 {
                    let alt = j==0 ? k+row:k-row
                    no = cross(vs[alt+qi].p-vs[alt+pi].p,dv)
                }
                vs[k].n = unit(no)
            }
        }
        join(start,nu,nv,m)
    }
    func oval(_ pose:Frame,_ r:V,_ m:Int,_ nu:Int = 20,_ nv:Int = 12) {
        let start=vs.count
        for j in 0...nv {
            let v = Float(j)/Float(nv), a = pi*(v-0.5)
            let h = sinf(a), w = cosf(a)
            for i in 0...nu {
                let u = Float(i)/Float(nu), n = pol(tau*u,w,h)
                vs.append(Vertex(p:pose.point(n*r),n:pose.vec(unit(n/r)),uv:U(u,v)))
            }
        }
        join(start,nu,nv,m)
    }
    func ball(_ p:V,_ r:Float,_ m:Int,_ detail:Int = 12) { oval(Frame(p),I*r,m,detail,max(5,detail/2)) }
    func torus(_ f:Frame,_ radius:Float,_ gauge:Float,_ m:Int,_ nu:Int = 96,_ nv:Int = 10) {
        let start = vs.count
        for j in 0...nv {
            let v = Float(j)/Float(nv), a = tau*v, c = cosf(a), s = sinf(a)
            for i in 0...nu {
                let u = Float(i)/Float(nu), d = pol(tau*u), n=d*c+Z*s
                vs.append(Vertex(p:f.point(d*radius+n*gauge),n:f.vec(n),uv:U(u,v)))
            }
        }
        join(start,nu,nv,m)
    }
    func disk(_ f:Frame,_ r:Float,_ m:Int,_ nu:Int = 72) {
        let start=vs.count
        vs.append(Vertex(p:f.p,n:f.z,uv:U(0.5,0.5)))
        for i in 0...nu {
            let v = pol(Float(i)*tau/Float(nu))
            vs.append(Vertex(p:f.point(v*r),n:f.z,uv:U(0.5+0.5*v.x,0.5+0.5*v.y)))
            if i>0 {triangle(start,start+i,start+i+1,m)}
        }
    }
    func lathe(_ pose:Frame,_ profile:[U],_ m:Int,_ nu:Int = 96) {
        let start = vs.count, n = profile.count
        for j in 0..<n {
            let delta = simd_normalize(profile[min(j+1,n-1)]-profile[max(0,j-1)])
            let q = profile[j]
            for i in 0...nu {
                let u=Float(i)/Float(nu), v=Float(j)/Float(n-1)
                let p=pol(tau*u)
                vs.append(Vertex(p:pose.point(p*q.x+Z*q.y),n:pose.vec(p*delta.y-Z*delta.x),uv:U(u,v)))
            }
        }
        join(start,nu,n-1,m)
    }
    func cyl(_ f:Frame,_ r:Float,_ h:Float,_ m:Int,_ nu:Int = 64,bevel:Float = 0) {
        let b = min(bevel, min(0.47*h,0.47*r))
        if b>0 {
            let e = b*0.29
            lathe(f,[U(r-b,0),U(r-e,e),U(r,b),U(r,h-b),U(r-e,h-e),U(r-b,h)],m,nu)
        } else {lathe(f,[U(r,0),U(r,h)],m,nu)}
        disk(f.offset(Z*h),r-b,m,nu); disk(f,r-b,m,nu)
    }
    func bar(_ a:V,_ b:V,_ r:Float,_ m:Int,_ nu:Int = 16) {
        let dir=unit(b-a)
        let t=perp(dir)
        cyl(Frame(a,t,cross(dir,t),dir),r,simd_distance(a,b),m,nu)
    }
    func tube(_ path:[V],_ radii:[Float],_ m:Int,_ sides:Int = 8) {
        guard path.count>=2 else {return}
        let start=vs.count
        var x = perp(unit(path[1]-path[0]))
        for j in 0..<path.count {
            let z=unit(path[min(j+1,path.count-1)]-path[max(j-1,0)])
            let y=unit(cross(z,x)); x=cross(y,z)
            let r=radii.count==1 ? radii[0] : radii[j]
            for i in 0...sides {
                let u = Float(i)/Float(sides)
                let theta = tau*u, n = x*cosf(theta)+y*sinf(theta)
                vs.append(Vertex(p:path[j]+r*n,n:n,uv:U(u,Float(j)/Float(path.count-1))))
            }
        }
        join(start,sides,path.count-1,m)
    }
    func wire(_ nu:Int,_ radius:Float,_ m:Int,_ sides:Int = 8,_ fn:(Float)->V) {
        tube((0...nu).map{ fn(Float($0)/Float(nu)) },[radius],m,sides)
    }
    func tapered(_ nu:Int,_ m:Int,_ sides:Int = 8,_ fn:(Float)->(V,Float)) {
        let a = (0...nu).map{fn(Float($0)/Float(nu))}
        tube(a.map{$0.0},a.map{$0.1},m,sides)
    }
    func plane(_ f:Frame,_ w:Float,_ h:Float,_ m:Int) {
        rect(f.point(V(-w,-h,0)),f.point(V(w,-h,0)),f.point(V(w,h,0)),f.point(V(-w,h,0)),m)
    }
}
