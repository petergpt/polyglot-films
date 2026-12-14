import Darwin
import simd

// Single-threaded four-sample visibility rasterizer. All buffers are per print.
struct DepthField {
    let width:Int, height:Int
    var values:[Float]
    init(_ w:Int,_ h:Int,_ scene:Scene,_ positions:[V],_ onlyNear:Bool) {
        width=w; height=h
        values=Array(repeating:-1000,count:w*h)
        for face in scene.faces {
            if onlyNear && (face.mat == .cliff || face.mat == .canvas || face.mat == .foam || face.mat == .spray || face.mat == .water) { continue }
            let a=positions[Int(face.a)], b=positions[Int(face.b)], c=positions[Int(face.c)]
            let lx=max(0,Int(min(a.x,b.x,c.x))), hx=min(w-1,Int(max(a.x,b.x,c.x)))
            let ly=max(0,Int(min(a.y,b.y,c.y))), hy=min(h-1,Int(max(a.y,b.y,c.y)))
            if lx>hx || ly>hy { continue }
            let u=b-a, v=c-a
            let area=u.x*v.y-u.y*v.x
            if abs(area) < 0.0001 { continue }
            let inv=1/area
            let du=v.y*inv, dv = -u.y*inv
            for y in ly...hy {
                let yy=Float(y)+0.5-a.y, xx=Float(lx)+0.5-a.x
                var f=du*xx-v.x*inv*yy
                var g=dv*xx+u.x*inv*yy
                for x in lx...hx {
                    if f>=0 && g>=0 && f+g<=1 {
                        let z=a.z+f*u.z+g*v.z
                        let index=y*w+x
                        if z>values[index] { values[index]=z }
                    }
                    f += du; g += dv
                }
            }
        }
    }
    @inline(__always) func depth(_ x:Int,_ y:Int)->Float {
        if x<0 || x>=width || y<0 || y>=height { return -1000 }
        return values[y*width+x]
    }
}
let sampleX=S(-0.375,-0.125,0.125,0.375)
let sampleY=S(-0.125,0.375,-0.375,0.125)
typealias I4 = SIMD4<Int32>
let block=64
final class Painter {
    let scene:Scene, cam:Camera, k:Ride
    let w:Int,h:Int
    let proj:[V]
    let sunX:V,sunY:V,light:V
    let shadow:DepthField, ssao:DepthField
    let shadowSize:Float, aoScale:Float
    let occlusionOffsets:[V]
    init(_ scene:Scene,_ camera:Camera,_ k:Ride,_ w:Int,_ h:Int) {
        self.scene=scene; cam=camera; self.k=k; self.w=w; self.h=h
        let projected=scene.points.map { camera.project($0.p) }
        proj=projected
        let dim=min(2144,max(896,h+200))
        let d=unit(camera.sun+yAxis*0.376)
        let x=unit(cross(d,yAxis)), y=cross(x,d)
        shadowSize=Float(dim)
        let u=x*(Float(dim)/5.9), v=y*(Float(dim)/5.9)
        light=d; sunX=u; sunY=v
        let sh=scene.points.map { vert -> V in
            let p=vert.p
            return V(dot(u,p)+Float(dim)*0.47,dot(v,p)+Float(dim)*0.29,dot(d,p))
        }
        shadow=DepthField(dim,dim,scene,sh,true)
        let scale=min(1.5,1550/Float(w))
        aoScale=scale
        let screen=projected.map { V($0.x*scale,$0.y*scale,$0.z) }
        ssao=DepthField(Int(Float(w)*scale),Int(Float(h)*scale),scene,screen,false)
        var taps=[V]()
        for i in 0..<15 {
            let u=(Float(i)+0.68)/15, a=Float(i)*2.399966
            let r=0.003+0.13*u*u
            taps.append(V(cosf(a)*r,sinf(a)*r,1.1-0.32*u))
        }
        occlusionOffsets=taps
    }
    @inline(__always) func sunlight(_ p:V,_ bias:Float,_ spread:Float)->Float {
        let u=dot(sunX,p)+shadowSize*0.47, v=dot(sunY,p)+shadowSize*0.29
        if u<4 || v<4 || u>=shadowSize-4 || v>=shadowSize-4 { return 1 }
        let d=dot(p,light)+bias
        let radius=shadowSize*spread
        var sum:Float=0
        for j in -1...1 {
            for i in -1...1 {
                let a=Float(i)*radius, b=Float(j)*radius
                let value=shadow.depth(Int(u+a+b*0.37),Int(v+b-a*0.37))
                sum += step(0.009,-0.002,value-d)
            }
        }
        return sum/9
    }
    @inline(__always) func ambient(_ normal:V,_ sx:Float,_ sy:Float,_ q:Float)->Float {
        let distance=1/q
        let ar=cam.scale*aoScale*q
        let u=sx*aoScale, v=sy*aoScale
        let n=V(dot(normal,cam.right),-dot(normal,cam.up),dot(normal,cam.back))
        var total:Float=0
        for tap in occlusionOffsets {
            let ix=Int(u+tap.x*ar), iy=Int(v+tap.y*ar)
            let val=ssao.depth(ix,iy)
            let z=(val-q)*distance*distance
            if z < -0.16 || z > 0.16 { continue }
            let ds=V((Float(ix)+0.5-u)/ar,(Float(iy)+0.5-v)/ar,z)
            let len=sqrtf(dot(ds,ds)+0.000004)
            let angle=(dot(ds,n)-0.0011)/len
            total += max(0,angle-0.09)*sat(1-4.2*len)*tap.z
        }
        return max(0.45,1-total*0.102)
    }
    func bins(_ nx:Int,_ ny:Int)->[[Int32]] {
        var bins=Array(repeating:[Int32](),count:nx*ny)
        for i in scene.faces.indices {
            let face=scene.faces[i]
            let a=proj[Int(face.a)], b=proj[Int(face.b)], c=proj[Int(face.c)]
            let x0=max(0,Int(min(a.x,b.x,c.x))/block)
            let x1=min(nx-1,Int(max(a.x,b.x,c.x))/block)
            let y0=max(0,Int(min(a.y,b.y,c.y))/block)
            let y1=min(ny-1,Int(max(a.y,b.y,c.y))/block)
            if x0>x1 || y0>y1 { continue }
            for y in y0...y1 {
                for x in x0...x1 { bins[y*nx+x].append(Int32(i)) }
            }
        }
        return bins
    }
    @inline(__always) func paint(_ index:Int32,_ x:Float,_ y:Float)->V {
        let f=scene.faces[Int(index)]
        let i=Int(f.a), j=Int(f.b), l=Int(f.c)
        let a=proj[i], b=proj[j], c=proj[l]
        let dx=x-a.x, dy=y-a.y
        let u=b-a, v=c-a
        let inv=1/(u.x*v.y-u.y*v.x)
        let s=(dx*v.y-dy*v.x)*inv
        let t=(dy*u.x-dx*u.y)*inv
        let q=a.z+u.z*s+v.z*t
        let w=s*b.z/q, k=t*c.z/q, r=1-w-k
        let sa=scene.points[i], sb=scene.points[j], sc=scene.points[l]
        let p=sa.p*r+sb.p*w+sc.p*k
        if p.z < -2.28 {
            let wallY=cam.eye.y+(p.y-cam.eye.y)*((-2.28-cam.eye.z)/(p.z-cam.eye.z))
            if wallY<0.437 || p.y < -0.682 { return backdrop(x,y) }
        }
        let normal=unit(sa.n*r+sb.n*w+sc.n*k)
        let color=sa.color*r+sb.color*w+sc.color*k
        let tex=sa.uv*r+sb.uv*w+sc.uv*k
        return shade(p,normal,color,tex,f.mat,x,y,q)
    }
    func raster(_ list:[Int32],_ sx:Int,_ sy:Int,_ ids:inout [I4],_ depth:inout [S]) {
        let endX=min(w,sx+block)-1, endY=min(h,sy+block)-1
        for i in 0..<(block*block) {
            ids[i]=I4(repeating:-1)
            depth[i]=S.zero
        }
        for identifier in list {
            let f=scene.faces[Int(identifier)]
            let a=proj[Int(f.a)], b=proj[Int(f.b)], c=proj[Int(f.c)]
            let x0=max(sx,Int(min(a.x,b.x,c.x))), x1=min(endX,Int(max(a.x,b.x,c.x)))
            let y0=max(sy,Int(min(a.y,b.y,c.y))), y1=min(endY,Int(max(a.y,b.y,c.y)))
            if x0>x1 || y0>y1 { continue }
            let u=b-a, v=c-a
            let area=u.x*v.y-u.y*v.x
            if abs(area)<0.00001 { continue }
            let inv=1/area
            let xx=sampleX+(Float(x0)+0.5-a.x)
            let yy=sampleY+(Float(y0)+0.5-a.y)
            let ds=v.y*inv, dt = -u.y*inv, es = -v.x*inv, et=u.x*inv
            var startS=xx*ds+yy*es, startT=xx*dt+yy*et
            for y in y0...y1 {
                var s=startS, t=startT
                var k=(y-sy)*block+x0-sx
                for _ in x0...x1 {
                    let q=s*u.z+t*v.z+a.z
                    let valid=(s .>= 0) .& (t .>= 0) .& ((s+t) .<= 1) .& (q .> depth[k])
                    ids[k].replace(with:I4(repeating:identifier),where:valid)
                    depth[k].replace(with:q,where:valid)
                    s+=ds; t+=dt; k+=1
                }
                startS+=es; startT+=et
            }
        }
    }
    func develop()->[UInt8] {
        let nx=(w+block-1)/block, ny=(h+block-1)/block
        let lists=bins(nx,ny)
        var image=Array(repeating:V.zero,count:w*h)
        var ids=Array(repeating:I4.zero,count:block*block)
        var depth=Array(repeating:S.zero,count:block*block)
        for by in 0..<ny {
            for bx in 0..<nx {
                let sx=bx*block, sy=by*block, list=lists[by*nx+bx]
                if !list.isEmpty { raster(list,sx,sy,&ids,&depth) }
                for y in sy..<min(sy+block,h) {
                    for x in sx..<min(sx+block,w) {
                        let i=(y-sy)*block+x-sx
                        let a=Float(x)+0.5, b=Float(y)+0.5
                        let face=list.isEmpty ? I4(repeating:-1):ids[i]
                        let output:V
                        if face == I4(repeating:face.x) {
                            output=face.x<0 ? backdrop(a,b) : paint(face.x,a,b)
                        } else {
                            var result=V.zero
                            for j in 0...3 {
                                let u=a+sampleX[j], v=b+sampleY[j]
                                result += face[j]<0 ? backdrop(u,v):paint(face[j],u,v)
                            }
                            output=result*0.25
                        }
                        image[y*w+x]=output
                    }
                }
            }
        }
        return finish(&image)
    }
}
