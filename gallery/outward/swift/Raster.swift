import Darwin
import simd

// Fixed-size arenas for a single render. Each visibility sample carries the
// winning triangle plus two *screen* barycentrics and reciprocal view depth.
final class Block<T> {
    let p: UnsafeMutablePointer<T>
    let count:Int
    init(_ n:Int,_ value:T) {
        count=n; p = .allocate(capacity:n)
        p.initialize(repeating:value,count:n)
    }
    deinit { p.deinitialize(count:count); p.deallocate() }
    @inline(__always) func reset(_ value:T) { p.update(repeating:value,count:count) }
}
struct Hit {
    var q: Float = 0
    var u: Float = 0
    var v: Float = 0
    var index: Int32 = -1
}
struct Pair {var a=Hit(), b=Hit()}
struct Screen {
    var w:Int, h:Int
    var center:U
    var f:Float, inv:Float
    var lens:Lens
    init(_ w:Int,_ h:Int,_ lens:Lens) {
        self.w=w; self.h=h
        center=U(Float(w)*0.5,Float(h)*0.5)
        self.lens=lens
        f = Float(h)*simd_distance(lens.frame.p,lens.aim)/lens.span
        inv=1/f
    }
    @inline(__always) func project(_ p:V)->V {
        let v=lens.frame.local(p), q = -1/min(v.z,-0.001)
        return V(center.x+f*q*v.x,center.y-f*q*v.y,q)
    }
    @inline(__always) func ray(_ at:U)->V {
        let d=(at-center)*inv
        return lens.frame.vec(V(d.x,-d.y,-1))
    }
}
final class Raster {
    let w:Int, h:Int
    let samples:Block<Pair>
    var screen:Screen
    var projected=Block<V>(1,O)
    init(_ w:Int,_ h:Int){
        self.w=w; self.h=h
        samples=Block(w*h,Pair())
        screen=Screen(w,h,Lens())
    }
    func draw(_ g:Scene) {
        screen=Screen(w,h,g.lens)
        if projected.count<g.vs.count { projected=Block(g.vs.count+4096,O) }
        let proj=projected.p
        g.vs.withUnsafeBufferPointer{ vv in
            let v=vv.baseAddress!
            g.faces.withUnsafeBufferPointer{ tt in
                let t=tt.baseAddress!
                samples.reset(Pair())
                for j in 0..<vv.count { proj[j]=screen.project(v[j].p) }
                rasterize(proj,t,tt.count,w,h,true)
            }
        }
    }
    @inline(__always)
    private func rasterize(_ proj:UnsafeMutablePointer<V>,_ tris:UnsafePointer<Tri>,_ n:Int,_ w:Int,_ h:Int,_ clip:Bool) {
        let dst=samples.p
        let fx=Float(w-1), fy=Float(h-1)
        for j in 0..<n {
            let f=tris[j]
            let a=proj[Int(f.a)], b=proj[Int(f.b)], c=proj[Int(f.c)]
            let lo=simd_min(simd_min(a,b),c),hi=simd_max(simd_max(a,b),c)
            if hi.z>998 || hi.x<0 || hi.y<0 || lo.x>fx+1 || lo.y>fy+1 { continue }
            let ax=max(0,Int(lo.x)), ay=max(0,Int(lo.y))
            let bx=min(w-1,Int(hi.x)+1), by=min(h-1,Int(hi.y)+1)
            let d=b-a,e=c-a
            let det=d.x*e.y-d.y*e.x
            if abs(det)<0.0001 || ax>bx || ay>by {continue}
            let s=1/det
            let dx = V(e.y,-d.y,d.y-e.y)*s
            let dy = V(-e.x,d.x,e.x-d.x)*s
            let offset:Float = 0.5
            let v0=Z+dx*(Float(ax)+offset-a.x)
            let y0=offset-a.y
            let rowClip=clip && bx-ax>24 && by-ay>5
            let margin=simd_abs(dx)*0.256+simd_abs(dy)*0.256+V(repeating:0.00001)
            let limits=V(repeating:Float(bx-ax)+2)
            let pos=simd_max(dx,V(repeating:1e-12))
            let neg=simd_min(dx,V(repeating:-1e-12))
            for y in ay...by {
                var weights=v0+dy*(Float(y)+y0)
                let start=y*w
                var left=ax,right=bx
                if rowClip {
                    let bound = -weights-margin
                    let lo=simd_reduce_max(simd_max(V.zero,simd_min(limits,V(
                        dx.x>0 ? bound.x/pos.x:0,dx.y>0 ? bound.y/pos.y:0,dx.z>0 ? bound.z/pos.z:0))))
                    let hi=simd_reduce_min(simd_min(limits,simd_max(-limits,V(
                        dx.x<0 ? bound.x/neg.x:limits.x,dx.y<0 ? bound.y/neg.y:limits.y,dx.z<0 ? bound.z/neg.z:limits.z))))
                    if hi<lo-1 { continue }
                    left=max(ax,ax+Int(lo)-1)
                    right=min(bx,ax+Int(hi)+1)
                    if left>right {continue}
                    weights += dx*Float(left-ax)
                }
                    let ds=dx*0.242 + dy*(y&1==0 ? -0.23 : 0.23)
                    for x in left...right {
                        let idx=start+x
                        let p=weights+ds, q=weights-ds
                        if simd_reduce_min(p)>=(-0.000001) {
                            let z=a.z + d.z*p.x+e.z*p.y
                            if z>dst[idx].a.q { dst[idx].a=Hit(q:z,u:p.x,v:p.y,index:Int32(j)) }
                        }
                        if simd_reduce_min(q)>=(-0.000001) {
                            let z=a.z + d.z*q.x+e.z*q.y
                            if z>dst[idx].b.q { dst[idx].b=Hit(q:z,u:q.x,v:q.y,index:Int32(j)) }
                        }
                        weights += dx
                    }
            }
        }
    }
}
