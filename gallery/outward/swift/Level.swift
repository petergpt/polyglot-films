import Darwin
import simd

struct Level {
    let w:Int,h:Int
    let data:Block<V>
    init(_ w:Int,_ h:Int){ self.w=w; self.h=h; data=Block(w*h,O) }
    @inline(__always) func read(_ x:Float,_ y:Float)->V {
        let fx=min(max(x,0),Float(w-1)-0.0005), fy=min(max(y,0),Float(h-1)-0.0005)
        let a=Int(fx), b=Int(fy), i=a+b*w
        let f=fx-Float(a), g=fy-Float(b)
        let p=data.p
        return mix(mix(p[i],p[i+1],f),mix(p[i+w],p[i+w+1],f),g)
    }
    func reduce(_ higher:Level) {
        let p=higher.data.p, s=higher.w
        for y in 0..<h {for x in 0..<w {
            let a=min(x*2,s-2)+min(y*2,higher.h-2)*s
            data.p[y*w+x]=(p[a]+p[a+1]+p[a+s]+p[a+s+1])*0.25
        }}
    }
    func smooth(_ tmp:Block<V>) {
        let q=tmp.p, f=data.p
        for y in 0..<h {for x in 0..<w {
            let i=y*w+x
            q[i]=f[i]*0.4+(f[max(i-1,y*w)]+f[min(i+1,(y+1)*w-1)])*0.3
        }}
        for y in 0..<h {for x in 0..<w {
            let i=y*w+x
            f[i]=q[i]*0.4+(q[max(0,y-1)*w+x]+q[min(h-1,y+1)*w+x])*0.3
        }}
    }
}
