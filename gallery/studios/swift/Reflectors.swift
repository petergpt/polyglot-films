import Darwin
import simd

// A studio full of flags and long diffusers, projected into an octahedral
// atlas. No image files. Mip levels simulate the bandwidth of brushed metals.
struct Card {
    let pose:Frame
    let span:U
    let tint:V
    let feather:Float
    init(_ p:V,_ w:Float,_ h:Float,_ a:Float,_ power:V,_ soft:Float=0.06) {
        pose=Frame(O,normal:p) * .rz(a)
        span=U(1/w,1/h); tint=power; feather=soft
    }
    func sample(_ d:V)->V {
        let v=pose.unvec(d)
        if v.z<=0 {return O}
        let t=U(abs(v.x),abs(v.y))*span/v.z
        let x=max(t.x,t.y)
        let weight=ease(1,1-feather,x)
        return tint*(weight*(1.0-0.32*x))
    }
}
final class Room {
    static let side=512
    let atlas=Block<V>(side*side*2,O)
    let noise=Block<Float>(512*512+513,0)
    private let panels = [
        Card(V(-0.68,0.52,0.43),0.54,0.24,0.33,V(5.8,5.25,4.7),0.075),
        Card(V(-0.85,0.26,-0.40),0.081,1.0,0.21,V(4.1,5.65,7.8),0.09),
        Card(V(0.56,0.65,-0.25),0.54,0.07,-0.35,V(8.0,7.25,6.4),0.08),
        Card(V(0.93,0.42,0.21),0.036,0.76,-0.1,V(4.0,4.82,5.10),0.09),
        Card(V(0.82,0.15,0.54),0.13,0.72,-0.11,V(1.22,1.74,2.4),0.52),
        Card(V(0.24,-0.47,0.76),0.42,0.17,-0.32,V(0.68,0.53,0.38),0.82),
        Card(V(-0.02,-0.47,-0.78),0.85,0.018,0.21,V(3.2,2.4,1.7),0.34),
        Card(V(0.64,-0.69,0.18),0.4,0.42,0.07,V(0.35,0.44,0.62),0.6),
        Card(V(-0.73,-0.6,-0.45),0.19,0.5,0.4,V(0.38,0.2,0.13),0.46),
        Card(V(0.15,0.31,-0.8),0.018,0.32,0.8,V(4.8,4.9,5.6),0.1)
    ]
    // The prism magnifies the edge of a strip light enough to resolve the
    // octahedral map's grid. Its rays evaluate these card edges directly.
    func radiance(_ d:V)->V {
        let upper=V(0.14,0.18,0.25)*(0.82+0.18*d.x)
        var c=mix(V(0.065,0.047,0.036),upper,ease(-0.27,0.41,d.y))
        c *= 1-0.87*ease(0.16,0.11,abs(d.y+0.022*d.x+0.03))
        c *= 1-0.81*hump((d.x-0.16*d.z)*2.7)
        c += V(0.42,0.46,0.54)*hump((d.y-0.79)*4.5)
        for a in panels {c += a.sample(d)}
        let spec = max(0,dot(d,unit(V(-0.26,0.76,0.63))))
        c += V(16,15.6,15.1)*hump(1100*(1-spec))
        return c
    }
    init() {
        let h=Self.side
        for y in 0..<h { for x in 0..<h {
            let u=(Float(x)+0.5)*2/Float(h)-1, v=(Float(y)+0.5)*2/Float(h)-1
            var d=V(u,v,1-abs(u)-abs(v))
            if d.z<0 { d.x=copysignf(1-abs(v),u); d.y=copysignf(1-abs(u),v) }
            d=unit(d)
            atlas.p[x+y*h]=radiance(d)
        }}
        var s=h,k=0
        while s>4 {
            let n=s/2
            for y in 0..<n {for x in 0..<n {
                let i=k+2*x+2*y*s, j=k+s*s+x+y*n
                let a=atlas.p[i]+atlas.p[i+1], b=atlas.p[i+s]+atlas.p[i+s+1]
                atlas.p[j]=(a+b)*0.25
            }}
            k+=s*s; s=n
        }
        for i in 0..<noise.count { noise.p[i]=hash(i & 262143) }
    }
    @inline(__always) func n(_ a:Float,_ b:Float)->Float {
        let u=floorf(a), v=floorf(b)
        let i=(Int(u)&511)+(Int(v)&511)*512
        let x=a-u, y=b-v
        let p=noise.p
        return mix(mix(p[i],p[i+1],x),mix(p[i+512],p[i+513],x),y)
    }
    @inline(__always) func sample(_ v:V,_ rough:Float)->V {
        let inv=0.5 / (abs(v.x)+abs(v.y)+abs(v.z)+0.0000001)
        var u=v.x*inv, w=v.y*inv
        if v.z<0 {
            let t=u
            u=copysignf(0.5-abs(w),t); w=copysignf(0.5-abs(t),w)
        }
        let k:Int = rough<0.08 ? 0 : (rough<0.13 ? 1 : (rough<0.22 ? 2 : (rough<0.34 ? 3 : (rough<0.5 ? 4 : (rough<0.78 ? 5 : 6)))))
        let s=512 >> k, of=(262144-s*s)*4/3
        let q=Float(s-1)-0.00002
        let a=(u+0.5)*q, b=(w+0.5)*q
        let x=Int(a), y=Int(b), i=of+y*s+x
        let p=atlas.p
        let fx=a-Float(x), fy=b-Float(y)
        let c=mix(p[i],p[i+1],fx)
        let d=mix(p[i+s],p[i+s+1],fx)
        return mix(c,d,fy)
    }
}
