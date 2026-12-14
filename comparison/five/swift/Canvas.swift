import CoreGraphics
import Darwin

extension V {
    var cg:CGPoint { CGPoint(x:x,y:y) }
}
func color(_ x:Int)->RGB { unpack(UInt32(x)) }
func cubic(_ a:V,_ b:V,_ c:V,_ d:V,_ u:Double)->V {
    let v=1-u
    return a*(v*v*v) + b*(3*v*v*u) + c*(3*v*u*u) + d*(u*u*u)
}
func curve(_ p:[V],_ x:Double, closed:Bool=false)->V {
    let n=p.count
    let t=clamp(x)*Double(closed ? n : n-1)
    let i=Int(t), f=t-Double(i)
    func at(_ j:Int)->V { p[closed ? (n+j)%n : min(max(j,0),n-1)] }
    let a=at(i-1), b=at(i), c=at(i+1), d=at(i+2)
    let l=2*b-2*c+(c-a)*0.5+(d-b)*0.5
    let m = -3*b+3*c-(c-a)-(d-b)*0.5
    return ((l*f+m)*f+(c-a)*0.5)*f+b
}
func spline(_ p:[V],_ n:Int=32,closed:Bool=false)->[V] {
    (0...n).map { curve(p,Double($0)/Double(n),closed:closed) }
}
func oval(_ p:V,_ rx:Double,_ ry:Double,_ a:Double=0,_ n:Int=40)->[V] {
    let right=polar(a)*rx, up=polar(a+pi*0.5)*ry
    return (0...n).map { let t=tau*Double($0)/Double(n); return p+right*cos(t)+up*sin(t) }
}
final class Canvas {
    let f:Film,g:CGContext
    init(_ film:Film) { f=film; g=film.context() }
    func fill(_ c:RGB,_ a:Double=1) { g.setFillColor(red:clamp(c.x/255),green:clamp(c.y/255),blue:clamp(c.z/255),alpha:clamp(a)) }
    func stroke(_ c:RGB,_ a:Double=1) { g.setStrokeColor(red:clamp(c.x/255),green:clamp(c.y/255),blue:clamp(c.z/255),alpha:clamp(a)) }
    func path(_ points:[V],_ close:Bool=true) {
        g.beginPath()
        guard let p=points.first else { return }
        g.move(to:p.cg)
        for i in 1..<points.count { g.addLine(to:points[i].cg) }
        if close { g.closePath() }
    }
    func poly(_ p:[V],_ c:RGB,_ a:Double=1) { fill(c,a);path(p);g.fillPath() }
    func line(_ p:[V],_ c:RGB,_ w:Double=1,_ a:Double=1) {
        guard w>0 && a>0 else { return }
        stroke(c,a);g.setLineWidth(w);path(p,false);g.strokePath()
    }
    func rect(_ x:Double,_ y:Double,_ w:Double,_ h:Double,_ c:RGB,_ a:Double=1) {
        fill(c,a);g.fill(CGRect(x:x,y:y,width:w,height:h))
    }
    func ellipse(_ p:V,_ rx:Double,_ ry:Double,_ c:RGB,_ a:Double=1) {
        guard rx>0 && ry>0 else {return}
        fill(c,a);g.fillEllipse(in:CGRect(x:p.x-rx,y:p.y-ry,width:2*rx,height:2*ry))
    }
    func gradient(_ from:V,_ to:V,_ colors:[RGB],_ opacity:Double=1,_ clip:[V]?=nil) {
        if let points=clip {g.saveGState();path(points);g.clip()}
        var components=[CGFloat]()
        for c in colors { components.append(contentsOf:[clamp(c.x/255),clamp(c.y/255),clamp(c.z/255),opacity]) }
        let ramp=CGGradient(colorSpace:CGColorSpaceCreateDeviceRGB(),colorComponents:components,locations:nil,count:colors.count)!
        g.drawLinearGradient(ramp,start:from.cg,end:to.cg,options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
        if clip != nil {g.restoreGState()}
    }
    func halo(_ p:V,_ radius:Double,_ c:RGB,_ a:Double=1,_ aspect:Double=1) {
        guard radius>0 && aspect>0 && a>0 else {return}
        g.saveGState(); g.translateBy(x:p.x,y:p.y);g.scaleBy(x:1,y:aspect)
        var stops=[CGFloat]()
        for q in [1.0,0.67,0.325,0.125,0.036,0.0] {stops.append(contentsOf:[clamp(c.x/255),clamp(c.y/255),clamp(c.z/255),clamp(a*q)])}
        let ramp=CGGradient(colorSpace:CGColorSpaceCreateDeviceRGB(),colorComponents:stops,locations:nil,count:6)!
        g.drawRadialGradient(ramp,startCenter:.zero,startRadius:0,endCenter:.zero,endRadius:radius,options:[])
        g.restoreGState()
    }
}
extension Film {
    func soften(_ radius:Double,_ runs:Int=1) {
        let d=max(1,Int(radius/dx+0.5))
        let other=UnsafeMutablePointer<UInt32>.allocate(capacity:w*h)
        defer { other.deallocate() }
        for _ in 0..<runs {
            for axis in 0...1 {
                let src=axis==0 ? pixels : other,dst=axis==0 ? other : pixels
                let stride=axis==0 ? 1:w, count=axis==0 ? w:h, lines=axis==0 ? h:w
                let m=1/Double(2*d+1)
                for j in 0..<lines {
                    let offset=axis==0 ? j*w:j
                    var accum=RGB.zero
                    for k in (-d)...d { accum+=unpack(src[offset+min(max(k,0),count-1)*stride]) }
                    for i in 0..<count {
                        dst[offset+i*stride]=pack(accum*m)
                        accum += unpack(src[offset+min(i+d+1,count-1)*stride]) - unpack(src[offset+max(i-d,0)*stride])
                    }
                }
            }
        }
    }
    // Two bloom lobes are extracted from the current native image.
    func bloom(_ level:Double,_ power:Double,_ spread:Double,_ tint:RGB=RGB(1,0.8,0.48)) {
        let n=max(1,Int(4/dx))
        let glow=Film(max(1,w/n),max(1,h/n))
        for y in 0..<glow.h { for x in 0..<glow.w {
            var total=RGB.zero
            for j in 0..<n { for i in 0..<n {
                let c=unpack(pixels[(y*n+j)*w+(x*n+i)])
                total+=c*clamp((max(c.x,c.y,c.z)-level)/(255-level))
            }}
            glow.pixels[y*glow.w+x]=pack(total/Double(n*n))
        }}
        for pass in 0...1 {
            glow.soften(pass==0 ? 4:spread,2)
            let factor=tint*power*(pass==0 ? 0.65:1.3)
            for y in 0..<h { for x in 0..<w {
                let i=y*w+x
                let v=unpack(pixels[i])
                let light=glow.sample((Double(x)+0.5)*dx,(Double(y)+0.5)*dy)
                pixels[i]=pack(v+light*factor)
            }}
        }
    }
}
