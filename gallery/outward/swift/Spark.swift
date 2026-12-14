import Darwin
import simd

extension Studio {
    // Four short sun catches at the heel and mouth of the rolling glass.
    // The optional centre glint belongs to the droplet as it leaves the hull.
    func catches(_ s:Stage) {
        let sc=raster.screen
        func star(_ point:V,_ extent:Float,_ power:Float,_ angle:Float) {
            let p=sc.project(point)
            let x=Int(p.x),y=Int(p.y)
            if power<0.002 || x<1 || x>=w-1 || y<1 || y>=h-1 {return}
            if depth.p[x+y*w]-p.z>0.036 {return}
            let k=Float(h)/1080
            let r=max(3,extent*k)
            let size=Int(ceilf(r))
            let c=cosf(angle),ss=sinf(angle)
            for v in max(0,y-size)...min(h-1,y+size) {
                for u in max(0,x-size)...min(w-1,x+size) {
                    let a=(Float(u)+0.5-p.x)/r,b=(Float(v)+0.5-p.y)/r
                    let x=a*c-b*ss,y=b*c+a*ss
                    let d=x*x+y*y
                    if d>1 {continue}
                    let halo=0.43*hump(d)/(1+39*d)
                    let flash=1/(1+716*d)
                    let rx=hump(x)/(1+9354*y*y)
                    let ry=hump(1.31*y)/(1+9941*x*x)
                    let beam=0.371*rx+0.306*ry
                    let gain=power*(halo+flash*2.947+beam)*hump(d)
                    full.data.p[v*w+u]+=V(2.53,1.983,1.236)*gain
                }
            }
        }
        let key=s.ship
        let t=s.f
        star(key.point(V(-1.479,0.373,0.348)),72,hump((t-40)/6),0.237)
        star(key.point(V(1.367,0.164,0.161)),54,0.822*hump((t-56)/5),0.093)
        star(key.point(V(-1.433,0.069,0.504)),42,0.783*hump((t-74)/4),0.437)
        star(key.point(V(0.398,0.271,0.327)),48,0.844*hump((t-92)/6),0.316)
        star(key.point(V(1.322,0.163,0.162)),71,0.927*hump((t-107)/6.8),0.557)
        star(key.point(V(-1.321,0.425,0.269)),43,0.776*hump((t-124)/4.7),0.121)
        star(key.point(V(0.232,0.414,0.294)),49,0.617*hump((t-137)/6.3),0.213)
    }

    // The water that sticks to the glass after the splash follows its local
    // roll. The largest drops crawl down the curved wall under gravity.
    func dew(_ s:Stage) {
        if s.hit<3 {return}
        for j in 0..<159 {
            let f=hash(j+331)
            let x = -1.399+1.711*f
            let age=s.hit-3-9*(f+0.481*hash(j+263))
            let size=0.0032+0.014*fourth(hash(j+906))
            let gain=ease(0,4.1,age)
            if gain<0.1 {continue}
            let height=hash(j+393)
            let angle=1.211-1.853*height-0.231*size*max(0,age)
            let p=V(x,0.51*sinf(angle),0.51*cosf(angle))
            let a=s.ship.point(p)
            if a.y<swell(a.x,a.z,s.f) {continue}
            droplet(Drop(pos:a,size:size*gain,stretch:1.068+19.3*size,side:-0.442))
        }
    }
}
