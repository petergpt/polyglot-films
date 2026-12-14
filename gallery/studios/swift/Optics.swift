import Darwin
import simd

struct Level {
    let w:Int,h:Int
    let data:Block<V>
    init(_ w:Int,_ h:Int){ self.w=w; self.h=h; data=Block(w*h,O) }
    @inline(__always) func read(_ x:Float,_ y:Float)->V {
        let fx=min(max(x,0),Float(w-1)-0.0001), fy=min(max(y,0),Float(h-1)-0.0001)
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
final class Studio {
    let w:Int,h:Int
    let raster:Raster
    let room=Room()
    let full:Level, half:Level, quarter:Level, eighth:Level, low:Level, wide:Level
    let rgb:Block<UInt8>
    let tmp:Block<V>
    init(_ w:Int,_ h:Int) {
        self.w=w; self.h=h
        raster=Raster(w,h)
        full=Level(w,h); half=Level(max(2,w/2),max(2,h/2)); quarter=Level(max(2,w/4),max(2,h/4))
        eighth=Level(max(2,w/8),max(2,h/8)); low=Level(max(2,w/16),max(2,h/16)); wide=Level(max(2,w/32),max(2,h/32))
        tmp=Block(max(w*h/4,256),O)
        rgb=Block(w*h*3,0)
    }
    func draw(_ g:Scene,_ debug:Bool = false) {
        let a=clock()
        raster.draw(g)
        let b=clock()
        g.vs.withUnsafeBufferPointer{ v in g.faces.withUnsafeBufferPointer{ t in g.mats.withUnsafeBufferPointer{ f in
            let shader=Shader(g,raster,room,v.baseAddress!,t.baseAddress!,f.baseAddress!)
            shader.fill(full.data.p)
        }}}
        let c=clock()
        for path in g.paths {line(path)}
        for dot in g.dots { splat(dot) }
        if g.shot==13 {hourGlassSkin(g)}
        half.reduce(full)
        quarter.reduce(half)
        eighth.reduce(quarter)
        low.reduce(eighth)
        wide.reduce(low)
        quarter.smooth(tmp); eighth.smooth(tmp); low.smooth(tmp); wide.smooth(tmp)
        let d=clock()
        resolve(g)
        if debug {
            let e=clock()
            fputs("tr \(g.faces.count) raster \(b-a) light \(c-b) glass \(d-c) film \(e-d) cpu \(Float(e-a)/Float(CLOCKS_PER_SEC))s\n",stderr)
        }
    }
    func splat(_ m:Motif) {
        let s=raster.screen
        let p=s.project(m.pos), x=Int(p.x),y=Int(p.y)
        let size=m.size*s.f*p.z
        if size<0.12 || p.z>20 {return}
        let reach=Int(ceilf(size*(1+5*m.star)))+1
        let start=max(0,x-reach), end=min(w-1,x+reach)
        let top=max(0,y-reach), bottom=min(h-1,y+reach)
        if start>end || top>bottom {return}
        let scale=1/max(0.25,size)
        let edge=1-saturate(2/size)
        for j in top...bottom {for i in start...end {
            let idx=i+w*j
            let pair=raster.samples.p[idx]
            if min(pair.a.q,pair.b.q)>p.z+0.001*size {continue}
            let a=(Float(i)+0.5-p.x)*scale, b=(Float(j)+0.5-p.y)*scale
            let d=a*a+b*b
            var pulse:Float = 0
            if m.star>0 {
                let h=abs(a+0.23*b),v=abs(b-0.23*a)
                let ray1=hump(v*3.0)*hump(h/(6*m.star))
                let ray2=hump(h*3.0)*hump(v/(4*m.star))
                pulse=0.18*m.star*(ray1+ray2)+hump(d)
            } else { pulse=ease(1,edge,d)*(0.65+0.35*d) }
            full.data.p[idx] += m.hue*pulse
        }}
    }
    func resolve(_ g:Scene) {
        let base=full.data.p, out=rgb.p
        let hits=raster.samples.p, cam=g.lens, l=g.light
        let amp = cam.aperture*Float(h)/1080
        let inv=1/Float(h)
        let ex = l.exposure, flare=l.bloom
        let noise=room.noise.p
        for y in 0..<h {
            let row=(Float(y)+0.5)
            let ty=sq(row*inv-0.50)
            for x in 0..<w {
                let idx=x+y*w
                let col=Float(x)+0.5
                let vig=1-0.46*(sq(col/Float(w)-0.50)+ty)
                let lo=low.read(col/16-0.5,row/16-0.5)
                let mist=wide.read(col/32-0.5,row/32-0.5)
                let small=eighth.read(col/8-0.5,row/8-0.5)
                var c=base[idx]
                if amp>0 {
                    let pair=hits[idx], q=max(pair.a.q,pair.b.q)
                    if q==0 && (g.shot==7 || g.shot==10) { c=lo }
                    if q>0 {
                        let coc=amp*abs(1/q-cam.focus)
                        if coc>5 { c=mix(small,lo,saturate((coc-5)*0.16)) }
                        else if coc>2 {
                            let blur=quarter.read(col/4-0.5,row/4-0.5)
                            c=mix(blur,small,(coc-2)/3)
                        } else if coc>0.74 {
                            let blur=quarter.read(col/4-0.5,row/4-0.5)
                            let med=half.read(col/2-0.5,row/2-0.5)
                            c=mix(med,blur,(coc-0.74)/1.26)
                        } else if coc>0.09 {
                            c=mix(c,half.read(col/2-0.5,row/2-0.5),saturate((coc-0.09)/0.65))
                        }
                    }
                }
                c += (small*0.40+lo*0.36+mist*0.55)*flare
                c = simd_max(c*(vig*ex),O)
                // A shoulder that keeps the tonal range of the softbox edges.
                let numerator=c*(2.51*c+0.03)
                let denominator=c*(2.43*c+0.59)+0.14
                let film=(numerator/denominator).squareRoot()
                let grain=(noise[(idx &* 63391) & 262143]-0.5)*l.noise*3.0
                let t=simd_clamp(film*255+(0.5+grain),O,I*255)
                out[idx*3]=UInt8(t.x); out[idx*3+1]=UInt8(t.y); out[idx*3+2]=UInt8(t.z)
            }
        }
    }
}
