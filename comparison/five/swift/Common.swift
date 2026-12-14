import Darwin
import CoreGraphics

// All drawing coordinates refer to the 1920 by 1080 film gate.
let pi = Double.pi, tau = 2*Double.pi
typealias V = SIMD2<Double>
typealias RGB = SIMD3<Double>
@inline(__always) func sq(_ x:Double)->Double { x*x }
@inline(__always) func clamp(_ x:Double, _ a:Double=0, _ b:Double=1)->Double { max(a,min(b,x)) }
@inline(__always) func herm(_ x:Double)->Double { x*x*(3-2*x) }
@inline(__always) func smooth(_ l:Double,_ h:Double,_ x:Double)->Double { herm(clamp((x-l)/(h-l))) }
@inline(__always) func mix(_ x:Double,_ y:Double,_ t:Double)->Double { x+(y-x)*t }
@inline(__always) func mix(_ x:RGB,_ y:RGB,_ t:Double)->RGB { x+(y-x)*t }
@inline(__always) func mix(_ x:V,_ y:V,_ t:Double)->V { x+(y-x)*t }
@inline(__always) func dot(_ x:V,_ y:V)->Double { x.x*y.x+x.y*y.y }
@inline(__always) func len(_ x:V)->Double { sqrt(dot(x,x)) }
@inline(__always) func unit(_ x:V)->V { x/max(1e-9,len(x)) }
@inline(__always) func perp(_ x:V)->V { V(-x.y,x.x) }
@inline(__always) func polar(_ a:Double)->V { V(cos(a),sin(a)) }
@inline(__always) func rotate(_ p:V,_ a:Double)->V { let d=polar(a); return p.x*d+p.y*perp(d) }
@inline(__always) func fract(_ x:Double)->Double { x-floor(x) }
@inline(__always) func hash(_ n:Int)->UInt32 {
    var x=UInt32(truncatingIfNeeded:n)
    x = (x ^ (x>>16)) &* 0x7feb352d
    x = (x ^ (x>>15)) &* 0x846ca68b
    return x ^ (x>>16)
}
@inline(__always) func h(_ n:Int)->Double { Double(hash(n))*(1/4294967296.0) }
@inline(__always) func h(_ x:Int,_ y:Int)->Double { h(x &* 73856093 &+ y &* 19349663 &+ 7121) }
@inline(__always) func noise(_ x:Double,_ y:Double)->Double {
    let u=floor(x),v=floor(y),i=Int(u),j=Int(v),a=herm(x-u),b=herm(y-v)
    return mix(mix(h(i,j),h(i+1,j),a), mix(h(i,j+1),h(i+1,j+1),a), b)
}
@inline(__always) func byte(_ x:Double)->UInt8 { UInt8(clamping:Int(x+0.5)) }
@inline(__always) func unpack(_ c:UInt32)->RGB { RGB(Double((c>>16)&255),Double((c>>8)&255),Double(c&255)) }
@inline(__always) func pack(_ c:RGB)->UInt32 { 0xff000000 | (UInt32(byte(c.x))<<16) | (UInt32(byte(c.y))<<8) | UInt32(byte(c.z)) }

final class Film {
    let w:Int, h:Int, dx:Double, dy:Double
    let pixels:UnsafeMutablePointer<UInt32>
    private let bytes:UnsafeMutablePointer<UInt8>
    init(_ width:Int,_ height:Int) {
        w=width; h=height; dx=1920/Double(w); dy=1080/Double(h)
        pixels = .allocate(capacity:w*h)
        bytes = .allocate(capacity:w*h*3)
    }
    deinit { pixels.deallocate(); bytes.deallocate() }
    func write() {
        for i in 0..<w*h {
            let v=pixels[i]
            bytes[3*i]=UInt8(truncatingIfNeeded:v>>16)
            bytes[3*i+1]=UInt8(truncatingIfNeeded:v>>8)
            bytes[3*i+2]=UInt8(truncatingIfNeeded:v)
        }
        var remaining=w*h*3, offset=0
        while remaining>0 {
            let amount=Darwin.write(STDOUT_FILENO,bytes+offset,remaining)
            if amount<0 && errno==EINTR { continue }
            guard amount>0 else { exit(1) }
            remaining -= amount; offset += amount
        }
    }
    @inline(__always) func sample(_ x:Double,_ y:Double)->RGB {
        let tx=clamp(x/dx-0.5,0,Double(w-1)), ty=clamp(y/dy-0.5,0,Double(h-1))
        let i=Int(tx), j=Int(ty), l=min(w-1,i+1), b=min(h-1,j+1)
        let a=mix(unpack(pixels[j*w+i]),unpack(pixels[j*w+l]),tx-Double(i))
        let c=mix(unpack(pixels[b*w+i]),unpack(pixels[b*w+l]),tx-Double(i))
        return mix(a,c,ty-Double(j))
    }
    func context()->CGContext {
        let opt=CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        let g=CGContext(data:pixels,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:opt)!
        g.translateBy(x:0,y:CGFloat(h))
        g.scaleBy(x:1/dx,y:-1/dy)
        g.setLineJoin(.round); g.setLineCap(.round)
        return g
    }
}
