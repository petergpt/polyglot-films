import Darwin
import simd

extension Shader {
    // A curved two-wall window. Sample the already shaded interior through
    // a finite glass path, with a separate displaced return from its rear.
    func glass(_ hit:Hit,_ ray:V,_ at:U,_ source:Level)->V {
        let tri=tt[Int(hit.index)]
        let a=Int(tri.a),b=Int(tri.b),c=Int(tri.c)
        let z=1/hit.q
        let u=hit.u*points[b].z*z,v=hit.v*points[c].z*z,k=1-u-v
        let p=eye+ray*z
        let view=unit(-ray)
        let q=s.ship.local(p)
        var n=unit(vv[a].n*k+vv[b].n*u+vv[c].n*v)
        let wav=grain.n(q.x*13.7,27.41*q.y+11.72*q.z)-0.5
        let ripple=grain.n(q.x*6.1,10.4*q.z-7.8*q.y)-0.5
        n=unit(n+V(0.019*wav,0.012*ripple,0.026*ripple))
        if dot(view,n)<0 {n = -n}
        let v0=saturate(dot(view,n)),b0=1-v0
        let rim=fifth(b0)
        let faced=screen.lens.frame.unvec(n)
        let scale=screen.f*hit.q
        let bottom=ease(-1.323,-1.548,q.x)
        let neck=ease(0.296,0.958,q.x)
        let thickness=0.024+0.054*bottom+0.017*neck
        let shift=scale*thickness*(0.3+0.71*b0+2.71*fourth(b0))
        let offset=U(faced.x,-faced.y)*shift*1.26
        let a0=at-offset
        let a1=at+offset*2.41
        let inside=source.read(a0.x,a0.y)
        let ghost=source.read(a1.x,a1.y)
        let front=n*(2*v0)-view
        let light=mirror(front)
        let tint=V(0.744,0.972,0.918)-V(0.704,0.391,0.352)*b0
        let frost=0.046+0.514*b0+0.148*bottom+0.187*neck
        var glass=mix(inside,ghost,frost)*tint
        let fresnel=0.064+0.751*rim
        let refraction=0.947-0.711*sq(b0)-0.279*bottom
        glass=glass*refraction+light*fresnel
        let ridge=hump(15.3*(v0-0.231))+0.414*hump(21.1*(v0-0.337))
        let glow=hump(11.41*(v0-0.57))
        glass+=V(0.394,1.174,1.049)*(ridge*0.634+glow*0.029)
        let belly=hump((q.x+0.694)*0.898)
        glass+=V(0.009,0.162,0.132)*((0.153+0.067*wav)*belly)
        let skyBand=ease(0.033,0.004,abs(front.y-0.517+front.x*0.311))
        glass+=V(1.38,1.403,1.374)*skyBand*(0.046+0.224*belly)
        let horizon=front.y+0.136*front.x
        let keyLine=hump(74*(horizon+0.31))*belly
        glass+=V(0.637,1.452,1.294)*(0.167*keyLine)
        let edge=flash(dot(front,s.sun),517)
        let heel=bottom*hump(16*(v0-0.701))
        glass+=V(1.34,1.111,0.67)*(edge*5.69+0.759*heel)
        let h=swell(p.x,p.z,s.f)
        let wet=ease(0.14,-0.009,p.y-h)
        glass=mix(glass,glass*V(0.119,0.733,0.719)+V(0.006,0.151,0.176),0.477*wet)
        glass+=V(0.486,0.896,0.737)*(0.523*hump((p.y-h-0.031)*33.6))
        return glass
    }
}

final class Studio {
    let w:Int,h:Int
    let rgba:Block<UInt8>
    let depth:Block<Float>
    let raster:Raster
    let grain=Grain()
    let source:Level,full:Level,half:Level,small:Level,low:Level,wide:Level
    let tmp:Block<V>
    init(_ width:Int,_ height:Int) {
        w=width;h=height
        rgba=Block(width*height*4,0);depth=Block(width*height,0)
        raster=Raster(width,height)
        source=Level(width,height);full=Level(width,height)
        half=Level(max(2,width/2),max(2,height/2))
        small=Level(max(2,width/4),max(2,height/4))
        low=Level(max(2,width/8),max(2,height/8))
        wide=Level(max(2,width/16),max(2,height/16))
        tmp=Block(max(256,width*height/16),O)
    }
    func draw(_ s:Stage,_ debug:Bool) {
        let t=clock()
        let g=Scene(s)
        let spindrift=Scene(s)
        ocean(g,w,spindrift)
        wharf(g)
        let vessel=Scene(s)
        bottle(g,vessel)
        let q=clock()
        shade(g,false)
        if !spindrift.faces.isEmpty {splash(spindrift)}
        shade(vessel,false,true)
        let a=clock()
        let shell=Scene(s)
        glassShell(shell)
        shade(shell,true)
        let b=clock()
        for particle in g.spray {droplet(particle)}
        dew(s)
        catches(s)
        finish(s)
        if debug {
            let screen=raster.screen
            let start=screen.project(s.ship.point(V(-1.55,0,0)))
            let end=screen.project(s.ship.point(V(1.64,0,0)))
            let dx=end.x-start.x,dy=start.y-end.y
            let mid=U(start.x+end.x,start.y+end.y)*0.5/U(Float(w),Float(h))
            let fraction=sqrtf(dx*dx+dy*dy)/Float(w)
            let angle=atan2f(dy,dx)*180/pi
            fputs("frame \(s.f) triangles \(g.faces.count) scene \(q-t) base \(a-q) glass \(b-a) film \(clock()-b) cpu \(Float(clock()-t)/Float(CLOCKS_PER_SEC)) midpoint \(mid) length \(fraction) angle \(angle)\n",stderr)
        }
    }
    func shade(_ g:Scene,_ transparent:Bool,_ interior:Bool=false) {
        raster.draw(g)
        let sc=raster.screen
        let aim=g.lens.frame.p
        let layer=source.data.p, final=full.data.p, front=depth.p
        let samples=raster.samples.p
        g.vs.withUnsafeBufferPointer{ vertices in g.faces.withUnsafeBufferPointer{ tris in g.mats.withUnsafeBufferPointer{ materials in
            let shade=Shader(s:g.s,eye:aim,screen:sc,grain:grain,vv:vertices.baseAddress!,tt:tris.baseAddress!,mats:materials.baseAddress!,points:raster.projected.p)
            for y in 0..<h {
                for x in 0..<w {
                    let i=y*w+x
                    let pair=samples[i]
                    let a=pair.a,b=pair.b
                    if interior && max(a.q,b.q)==0 {continue}
                    let uv=U(Float(x),Float(y))
                    let ray=sc.ray(uv+0.5)
                    if transparent {
                        if max(a.q,b.q)<=front[i] {
                            final[i]=layer[i];continue
                        }
                        let first=a.q>front[i] ? a:b
                        let edge=min(a.q,b.q)<=front[i]
                        var c=shade.glass(first,ray,uv,source)
                        if edge {c=mix(layer[i],c,0.5)}
                        else if a.index != b.index {c=mix(c,shade.glass(b,ray,uv,source),0.5)}
                        final[i]=c
                        front[i]=max(a.q,b.q)
                    } else {
                        if interior {
                            // A water hit between the front and back walls is
                            // displaced by the sealed bottle. Retain a wave
                            // or foam hit in front of the outer glass.
                            if front[i]>max(a.q,b.q) {
                                let p=g.s.ship.local(aim+ray/front[i])
                                if p.x < -1.493 || p.x > 0.441 || sq(p.y)+sq(p.z)>0.252 {continue}
                            }
                            let chosen=a.q>0 ? a:b
                            var col=shade.surface(chosen,ray)
                            if min(a.q,b.q)==0 {col=mix(layer[i],col,0.5)}
                            else if a.index != b.index {col=mix(col,shade.surface(b,ray),0.5)}
                            layer[i]=col
                            continue
                        }
                        front[i]=max(a.q,b.q)
                        if a.index<0 && b.index<0 {layer[i]=shade.sky(unit(ray));continue}
                        var c=a.index<0 ? shade.sky(unit(ray)):shade.surface(a,ray)
                        if b.index != a.index {
                            let d=b.index<0 ? shade.sky(unit(ray)):shade.surface(b,ray)
                            c=mix(c,d,0.5)
                        }
                        layer[i]=c
                    }
                }
            }
        }}}
    }
    // Refract the submerged parts of the near breaking sheet against a
    // copy of the water field before the glass itself goes over it.
    func splash(_ g:Scene) {
        raster.draw(g)
        half.reduce(source)
        let sc=raster.screen
        let front=depth.p, layer=source.data.p
        let samples=raster.samples.p
        g.vs.withUnsafeBufferPointer{ vertices in g.faces.withUnsafeBufferPointer{ tris in g.mats.withUnsafeBufferPointer{ materials in
            let shade=Shader(s:g.s,eye:sc.lens.frame.p,screen:sc,grain:grain,vv:vertices.baseAddress!,tt:tris.baseAddress!,mats:materials.baseAddress!,points:raster.projected.p)
            for y in 0..<h {
                for x in 0..<w {
                    let i=y*w+x
                    let pair=samples[i]
                    let a=pair.a,b=pair.b
                    if max(a.q,b.q)<=front[i] {continue}
                    let first=a.q>b.q ? a:b
                    let tri=tris[Int(first.index)]
                    let uv=U(Float(x),Float(y))
                    let ray=sc.ray(uv+0.5)
                    let material=materials[Int(tri.m)]
                    var color=shade.surface(first,ray)
                    if material.style == .sheet {
                        let j=Int(tri.a),k=Int(tri.b),l=Int(tri.c)
                        let n=unit(vertices[j].n*(1-first.u-first.v)+vertices[k].n*first.u+vertices[l].n*first.v)
                        let o=sc.lens.frame.unvec(n)
                        let offset=U(o.x,-o.y)*(Float(h)*0.025)
                        let base=half.read((uv.x+offset.x)*0.5,(uv.y+offset.y)*0.5)
                        let rim=1-abs(dot(unit(ray),n))
                        let h0=vertices[j].uv.y
                        let weight=0.231+0.437*sq(rim)+0.169*h0
                        color=mix(base,color,weight)
                        color+=V(0.016,0.143,0.166)*h0
                    }
                    if material.style == .sheet || material.style == .foam {
                        // Near the base of the curling sheet its thickness
                        // goes to zero at the advancing surface of the wave.
                        let p=sc.lens.frame.p+ray/first.q
                        let delta=p-g.s.heel
                        let radius=sqrtf(delta.x*delta.x+delta.z*delta.z)
                        let am=max(0,g.s.hit)
                        let ring=radius-am*0.082
                        let wake=0.118*hump(3.19*ring)*ease(0,3,am)*ease(56,8,am)
                        let emergence=p.y-swell(p.x,p.z,g.s.f)-wake
                        let clear=ease(0.009,0.159,emergence)
                        if clear<0.018 {continue}
                        color=mix(layer[i],color,clear)
                    }
                    if min(a.q,b.q)<=front[i] {color=mix(layer[i],color,0.5)}
                    layer[i]=color
                    front[i]=first.q
                }
            }
        }}}
    }
    func droplet(_ d:Drop) {
        let screen=raster.screen
        let p=screen.project(d.pos)
        let r=d.size*p.z*screen.f
        if p.z>5 || r<0.34 {return}
        let a=Int(p.x),b=Int(p.y)
        if a<0 || b<0 || a>=w || b>=h || depth.p[b*w+a]>p.z+0.0001 {return}
        let size=Int(r*d.stretch+1.99)
        let cols=full.data.p
        let f=max(0.94,r)
        for y in max(0,b-size)...min(h-1,b+size) {
            for x in max(0,a-size)...min(w-1,a+size) {
                let v=(Float(y)+0.5-p.y)/(f*d.stretch)
                let u=(Float(x)+0.5-p.x)/f+v*d.side*0.383
                let dd=u*u+v*v
                if dd>1 {continue}
                let i=y*w+x
                let glint=hump(6.51*(sq(u+0.31)+sq(v+0.426)))
                let reflect=V(0.012,0.223,0.249)+V(0.782,1.26,1.253)*(0.149+0.903*sq(dd)+0.267*v)
                let glow=reflect+V(5.72,5.1,3.721)*glint
                let alpha=saturate(1.68*r*(1-dd))
                cols[i]=mix(cols[i],glow,alpha)
            }
        }
    }
    func finish(_ s:Stage) {
        half.reduce(full)
        small.reduce(half)
        low.reduce(small)
        wide.reduce(low)
        small.smooth(tmp);low.smooth(tmp);wide.smooth(tmp)
        let dst=rgba.p
        let h0=Float(h),w0=Float(w)
        let a=s.drop
        let r=a.radius*h0
        let d0=U(a.cx*w0,a.cy*h0)
        let glint=ease(28,42,s.f)*ease(47,42,s.f)
        let noise=grain.noise.p
        for y in 0..<h {
            let row=Float(y)+0.5
            for x in 0..<w {
                let i=y*w+x
                let col=Float(x)+0.5
                let a0=U(col,row)
                let vignette=1-0.519*sq(col/w0-0.5)-0.42*sq(row/h0-0.5)
                let mist=wide.read(col/16-0.5,row/16-0.5)
                let b0=low.read(col/8-0.5,row/8-0.5)
                let b1=small.read(col/4-0.5,row/4-0.5)
                var c=full.data.p[i]
                let distance=1/max(0.0001,depth.p[i])
                let blur=abs(distance-s.lens.focus)
                let amount=ease(0.89,4.22,blur)
                if amount>0 {c=mix(c,mix(b1,b0,0.473),amount*0.643)}
                c+=simd_max(b1-0.49,O)*0.091+simd_max(b0-0.137,O)*0.074+mist*0.043
                var alpha:Float=1
                if s.f<47 {
                    let raw=(a0-d0)/r
                    let stretch=ease(11,32,s.f)*ease(47,36,s.f)
                    let uv=U(raw.x*(1+0.143*stretch),raw.y)
                    let radius=simd_length(uv)
                    if radius<1.157 {
                        let rr=radius
                        let belt=hump((rr-0.91)*26)
                        let shine=0.81*hump((rr-0.971)*47)
                        let lip=ease(0.822,0.971,rr)
                        let ring=(0.039+0.091*lip+0.168*belt+shine*0.671)
                        let arc=hump(0.981*(uv.x+0.28)) * ease(0.09,-0.39,uv.y)
                        let rim=V(0.238,0.699,0.684)*ring+V(2.069,2.048,1.491)*(arc*(belt+shine))
                        let point=hump(67*(sq(uv.x+0.483)+sq(uv.y+0.752)))
                        let beam=hump((uv.x+uv.y*0.31-0.86+0.201*(s.f-32))*5)
                        let flash=glint*beam
                        let fog=(0.012+0.81*lip+0.143*belt+0.843*point+0.933*flash)*ease(0,7,s.f)
                        let active=ease(1.157,1,rr)*ease(47,43,s.f)
                        let shadow=hump((rr-0.948)*21.5)*ease(-0.51,0.249,uv.y)
                        let surface=c*(0.361+0.341*lip-0.356*shadow)+rim+V(6.59,5.637,3.851)*(point+0.541*flash)
                        c=mix(c,surface,active)
                        alpha=1-a.iris*ease(0.989,0.855,rr)*(1-saturate(fog))
                    }
                }
                let hdr=simd_max(c*(vignette*0.873),O)
                let film=((hdr*(2.51*hdr+0.03))/(hdr*(2.43*hdr+0.59)+0.14)).squareRoot()
                let dust=(noise[(i &* 68297) & 262143]-0.5)*1.871
                let rgb=simd_clamp(film*255+(0.5+dust),O,I*255)
                dst[4*i]=UInt8(rgb.x);dst[4*i+1]=UInt8(rgb.y);dst[4*i+2]=UInt8(rgb.z)
                dst[4*i+3]=UInt8(saturate(alpha)*255+0.5)
            }
        }
    }
}
