import Darwin
import simd

struct Shader {
    let g:Scene
    let room:Room
    let screen:Screen
    let lamp:ShadowView
    let rotate:Frame
    let light:Light
    let projected:UnsafeMutablePointer<V>
    let shadows:UnsafeMutablePointer<Float>
    let pairs:UnsafeMutablePointer<Pair>
    let vv:UnsafePointer<Vertex>
    let tt:UnsafePointer<Tri>
    let materials:UnsafePointer<Finish>
    let pixel:Float
    let steps:Int
    init(_ scene:Scene,_ raster:Raster,_ box:Room,_ vs:UnsafePointer<Vertex>,_ tris:UnsafePointer<Tri>,_ fs:UnsafePointer<Finish>) {
        g=scene; room=box; screen=raster.screen; lamp=raster.lamp
        rotate=Frame.ry(scene.light.yaw) * .rx(scene.light.pitch)
        light=scene.light
        projected=raster.projected.p; shadows=raster.shadow.p; pairs=raster.samples.p
        vv=vs; tt=tris; materials=fs
        pixel=1/Float(raster.h); steps=max(2,raster.h/150)
    }
    @inline(__always) func sky(_ at:U)->V {
        let uv=U(at.x/Float(screen.w),at.y*pixel)
        if g.shot==7 {
            let r=screen.ray(at)
            return mix(V(0.133,0.261,0.431),V(0.025,0.073,0.161),ease(0.005,0.169,r.z))
        }
        let d=(uv-light.center)*U(1.7,1)/light.bgSize
        let a=1/(1+dot(d,d))
        return mix(light.fade,light.halo,a*a)
    }
    @inline(__always) func occlusion(_ x:Int,_ y:Int,_ i:Int,_ q:Float,_ n:V)->Float {
        let s=steps, b=screen.w, m=s*3
        if x<m || x>=screen.w-m || y<m || y>=screen.h-m {return 1}
        // Two radii of symmetric horizon samples. Reject depth steps lying
        // beyond the local neighbourhood to avoid outlining far backgrounds.
        let p=pairs
        let f=screen.f/(q*Float(s))
        let ax=dot(n,screen.lens.frame.x), ay=dot(n,screen.lens.frame.y)
        let az=abs(dot(n,screen.lens.frame.z))
        @inline(__always) func part(_ j:Int,_ k:Float,_ bias:Float)->Float {
            let d=(p[j].a.q-q)*k
            return saturate(d*az+bias-0.1)*saturate((5-abs(d))*0.31)
        }
        let a=part(i+s,f,ax)+part(i-s,f,-ax)
        let c=part(i+b*s,f,-ay)+part(i-b*s,f,ay)
        let e=part(i+m,f/3,ax)+part(i-m,f/3,-ax)
        let h=part(i+b*m,f/3,-ay)+part(i-b*m,f/3,ay)
        return max(0.22,1-light.ao*(0.123*(a+c)+0.084*(e+h)))
    }
    @inline(__always) func shade(_ hit:Hit,_ ray:V,_ x:Int,_ y:Int,_ i:Int)->V {
        let tri=tt[Int(hit.index)]
        let a=Int(tri.a), b=Int(tri.b), c=Int(tri.c)
        let mat=materials[Int(tri.m)]
        let z=1/hit.q
        let u=hit.u*projected[b].z*z, v=hit.v*projected[c].z*z
        let w=1-u-v
        let na=vv[a],nb=vv[b],nc=vv[c]
        var n=unit(na.n*w+nb.n*u+nc.n*v)
        let uv=na.uv*w+nb.uv*u+nc.uv*v
        let eye=unit(-ray)
        if dot(n,eye)<0 { n = -n }
        let p=screen.lens.frame.p+ray*z
        var base=mat.color, rough=mat.rough
        var coat=mat.coat, emit=mat.emit
        let metal=mat.metal
        var glitter:Float=1
        var oblique=max(0,dot(n,eye))
        let phase=uv.x*mat.scale, band=uv.y*mat.scale
        switch mat.style {
        case .refract:
            if let lens=g.optic {return glass(p,n,eye,lens)}
        case .amber:
            let loc=g.local.local(p)
            let rim=sq(1-oblique)
            let reflection=room.sample(rotate.vec(2*oblique*n-eye),0.069)
            let refracted=transmit(-eye,n,0.684)
            let inner=g.local.unvec(refracted)
            let slab=0.98*oblique
            let ray=loc+inner*slab
            let angle=sinf(5.6*g.time)
            let fx=ray.x+0.094*sinf(loc.y*3.4+g.time)
            let meniscus=0.088+0.018*angle*fx+0.009*sinf(9*fx+g.time*11)
            let edge=min(1-abs(ray.x),ray.y+1.21)
            let line=ray.y-meniscus-0.11*rim
            let filled=ease(0.013,-0.013,line)*ease(0.022,0.067,edge)
            let caustic=hump((edge-0.052)*15.4)+0.52*hump((line+0.018)*21)
            let glass=V(0.863,0.513,0.435)*(0.38+0.56*oblique)
            let transmitted=0.191+0.53*oblique+0.54*hump((ray.x+0.48)*2.35)
            let body=V(0.647,0.079,0.033)*transmitted
            var innerColor=mix(glass,body,filled)
            innerColor *= 0.74+0.28*sinf(7*ray.x+2*ray.y)
            let glint=hump((0.78-abs(loc.x)+0.14*loc.y)*13.5)
            let foot=hump((loc.y+1.123-0.069*loc.x*loc.x)*13)
            let halo=0.47*hump((ray.x-0.2*loc.y)*1.92)*hump((loc.y+1.09)*2.6)
            let liquid=V(1.01,0.37,0.042)*(0.23*glint+0.31*foot+halo)
            innerColor += liquid*filled
            let reed=hump((fx-0.037*ray.y)*37)
            innerColor*=1-0.35*reed
            innerColor += caustic*V(0.47,0.25,0.071)
            let film=reflection*(0.11+0.69*rim)
            let sharp=0.15*hump((loc.y+1.29)*16)
            return innerColor*(1-0.86*rim)+film+V(1,0.63,0.38)*sharp
        case .ground:
            let q=p-g.local.p
            let wall=V(0.161,0.025,0.012)
            let cream=V(1.49,0.845,0.513)
            let slide=p.x*0.72+p.y*0.66-g.time*1.84-0.87
            let glow=hump((slide+0.81)*0.43)+0.18*hump((slide-2.09)*1.54)
            let shadow=hump(q.x*0.43)*hump(q.z*0.49)*ease(-0.79,-1.12,q.y)
            let shade=hump(q.x*0.71)*hump(q.z*0.81)*ease(-0.99,-1.23,q.y)
            let light=mix(wall,cream,0.047+0.91*glow)
            let under=ease(-1.02,-1.30,q.y)
            let d=abs(q.x+0.42*q.z)-0.62-0.17*q.z
            let glowBand=hump(d*4.1)*hump(q.z*0.45)
            let contact=V(1.3,0.21,0.043)*under*glowBand
            return light*(1-0.54*shadow-0.43*shade)+0.51*contact
        case .ripple:
            return pond(p,eye,n,oblique)
        case .lacquer:
            let lp=V(0,uv.y,0)
            let theta=uv.x
            let ring=sinf(126*lp.y+1.2*sinf(theta*5))
            let grain=room.n(123*theta,251*lp.y)
            base *= 0.846+0.031*ring+0.162*grain
            let arc=0.151+0.258*sinf(3*theta)-0.074*cosf(7*theta)
            let h=abs(arc-lp.y)
            let band=abs(abs(lp.y+0.47)-0.019)
            if h<0.013 || band<0.007 || abs(lp.y-0.567)<0.007 {
                base=V(0.89,0.421,0.083)
                emit += 0.17
                rough=0.226
            }
            let id=floorf((theta+pi)*2.86479+0.5)
            let x=theta+pi-id*0.34906585
            let a=id*0.34906585-pi
            let peak=0.151+0.258*sinf(3*a)-0.074*cosf(7*a)
            let y=lp.y-peak
            let r=simd_length(U(1.35*x,y))
            if r<0.116 {
                let ang=atan2f(y,1.35*x)+id*1.91
                let petals=0.063+0.045*cosf(5*ang)
                if r<petals || r<0.023 {
                    base=mix(V(1,0.521,0.122),V(1,0.836,0.64),ease(0.019,0.101,r))
                    emit+=0.149
                }
            }
        case .jade:
            let pos=g.local.local(p)
            let t=room.n(pos.x*3.84+pos.y*0.79,pos.y*5.12)
            let m=room.n(19*pos.x,29*pos.y+1.34*t)
            let v=sinf(18*pos.x-7*pos.y+6*t+0.82*m)
            let edge=hump(3.24*v)
            base=mix(mat.color,mat.color2,0.34*t+0.49*m+0.16*edge)
            emit+=0.221*(1-oblique)+0.108*edge
        case .etched:
            // Artwork in the material coordinates of the unfolded silk.
            let x=uv.x, y=uv.y
            let sun=U(0.64,2.21+0.399*g.parameter.x)
            let d=simd_length(uv-sun)
            base=mix(V(1.09,0.659,0.331),V(0.553,0.781,0.714),ease(1.13,3.15,y))
            if d<0.379 {
                base=V(0.966,0.115,0.031)
                emit=0.219
            } else if abs(d-0.41)<0.009 || abs(d-0.444)<0.004 {
                base=V(1.0,0.561,0.104)
                emit=0.409
            }
            for k in 0..<5 {
                let j=Float(k)
                let u=x+j*6.91
                let a=0.216*sinf(2.51*u+0.43*j)
                let b=0.129*sinf(5.611*u+0.716*j)
                let c=0.076*sinf(13.9*u+1.31*j)
                let fine=room.n(u*51,j+0.47)*0.051+0.032*room.n(u*16,j)
                let slope=0.161*x*x
                let ridge=2.229-j*0.218+a+b+c+fine-slope
                if y<ridge {
                    let mist=ease(0.016,0.23,ridge-y)
                    let teal=mix(V(0.153,0.396,0.314),V(0.001,0.033,0.045),0.25*j)
                    let detail=room.n(u*97+1.32*y,j+11*y)
                    let grain=0.64+0.39*detail+0.24*room.n(u*13+y*8,j+2.6*y)
                    base=teal*grain+V(0.192,0.309,0.249)*mist*0.33
                    emit=0.016
                    if abs(ridge-y)<0.009 {base=V(1.03,0.58,0.18);emit=0.131}
                }
                let id=floorf(u*17.0)
                let treeHeight=0.038+0.112*sq(room.n(id*2.87,j))
                let rise=(y-ridge+fine-0.027)/treeHeight
                if rise>0 && rise<1 && j>0 {
                    let dw=abs(frac(u*17.0)-0.5)
                    let reach=(1-rise)*(0.27+0.19*frac(rise*4))
                    if dw<reach || dw<0.025 {
                        base=V(0.006,0.047,0.037)
                        emit=0.027
                    }
                }
            }
            let drift=x+0.64*g.parameter.x
            let cloud=2.413+0.141*sinf(drift*1.88)-0.081*drift*drift
            let wisp=abs(cloud-y)
            if wisp<0.041 && x<0.05 {
                let alpha=hump((x+0.94)*1.01)*ease(0.044,0,wisp)
                base=mix(base,V(1.01,0.72,0.386),alpha)
            }
            if -1.64<x && x<0.03 && y>2.12 {
                let a=3.9*(x+0.81)+g.parameter.x*1.71
                let bird=floorf(a)
                let xi=frac(a)-0.5
                let h=2.653+0.216*sinf(1.09*bird-1.41)+0.102*bird
                let curve=h+0.069*sinf(6.02*abs(xi))
                if abs(xi)<0.38 && abs(y-curve)<0.012*(1.1-1.61*abs(xi)) {
                    base=V(0.002,0.012,0.013); emit=0
                }
            }
            let threads=room.n(x*437,y*488)
            base *= 0.912+0.19*threads
            let rad=simd_length(uv)
            if rad<1.522 || rad>3.037 {
                let a=atan2f(x,y)
                let lattice=abs(sinf(121*a+49*rad))*abs(sinf(121*a-49*rad))
                base=0.56*lattice*V(1.0,0.67,0.29)+V(0.013,0.116,0.119)
            }
        case .body:
            let heat=g.parameter.x
            let wave=g.parameter.y
            let a=uv.x*tau
            let y=uv.y
            let twist=(1.388+wave)*y
            let cane=cosf(15*(a+twist)+0.29*sinf(8*y))
            let net=cosf(17*(a-twist)-0.22*sinf(14*y))
            let lattice=0.64*ease(0.87,0.93,cane)+0.47*ease(0.948,0.981,net)
            let ruby=V(0.482,0.009,0.004)
            let cool=V(0.006,0.18,0.287)
            let optic=saturate(0.46+0.514*cosf(4*a+2.32*y))
            base=mix(cool,ruby,optic)
            base=mix(base,V(1.0,0.692,0.299),saturate(lattice))
            let melt=V(1.19,0.147,0.009)*(0.64+0.54*oblique)
            let hot=0.49+0.45*sinf(pi*y)
            base=mix(base,melt,heat*(0.61+0.26*hot))
            let lines=0.34+0.61*max(0,cane)+0.07*max(0,net)
            emit += heat*(1.023+hot+0.63*lines)+0.133*lattice
            coat += 0.21*sinf(14*y)
        case .ice:
            let a=uv.x+0.318*mat.k
            let row=uv.y
            let mineral=room.n(a*11,row*7+mat.k)
            let grit=room.n(a*127,row*272)
            let cloud=room.n(a*3.67,row*3.82)
            let vein=room.n(a*13.73,row*506)
            let cut=row+0.026*mineral+0.07*cloud
            let ridge=hump((cut-0.331-0.37*frac(mat.k))*17.2)
            let frost=ease(0.486,1,cut)
            let tint=mix(base,mat.color2,0.029+0.217*ridge+0.267*frost)
            let mid=2.3*abs(uv.x-0.5)
            let h=ease(0.88,1,mid)
            let dx=0.145*floorf(2.9*uv.x+0.41*row)
            let dy=0.184*floorf(2.18*row-1.53*uv.x)
            let ref=unit(-eye+0.44*n+V(dx,dy,0.149*cloud))
            let reflected=room.sample(rotate.vec(ref),0.15)
            let light=mat.emit*(0.22+0.74*cloud+0.37*mineral)
            let grain=0.142*grit+0.19*vein
            base=tint*(0.071+light+grain+0.083*ridge+0.14*h)
            base += reflected*tint*(0.371+0.567*frost)
            let v=abs(row-0.053*uv.x-0.058*cloud-0.069*mineral-0.247)
            let agate=hump(v*118)+0.29*hump(abs(v-0.029)*93)
            let detail=0.54*hump((mineral*0.5+grit*0.5-1)*11.61)
            base+=mat.color2*(detail+0.206*agate+0.073*vein)
            emit=0.128+0.198*frost+0.076*ridge
        case .midnight:
            // Two oblique sets of cleavage lines are fixed in the stone.
            let q=g.local.local(p)
            let c=room.n(q.y*3.81-q.x*2.796,q.z*3.877+2.44*q.y)
            let a=q.x+0.949*q.z+0.318*q.y+0.211*c
            let b=q.y-1.716*q.z-0.396*q.x+0.238*c
            let hard=room.n(a*7.63,b*8.51)
            let grain=room.n(a*132.73,b*155.21)
            let frost=room.n(a*18.98,b*31.6)
            let cloud=room.n(a*1.84,b*2.78)
            let f=frac(1.92*a+0.27*hard+0.138*cloud)
            let spall=hump((f-0.53)*15.3)
            let vein=hump((frac(3.33*b+0.116*frost+0.214*hard)-0.5)*32.71)
            let dust=hump((grain+0.46*frost-1.474)*4.173)
            let glow=0.711*cloud+0.379*hard+0.244*grain+0.176*frost
            let light=0.091+0.397*spall+0.229*vein+0.68*dust
            let inner=unit(-eye+0.46*n+V(0.18*frost,0.41*hard,0.18*cloud))
            let src=room.sample(rotate.vec(inner),0.248)
            let body=mix(V(0.061,0.159,0.249),V(0.541,0.812,0.873),cloud)
            let scratch=V(0.083,0.023,0.011)*spall
            base=body*(light*0.67+glow*0.38)+body*src*0.358+scratch
            emit=0.085+0.243*light+0.216*cloud
            rough=0.167+0.261*cloud
            n=unit(n+V(0.182*(grain-0.5),0.124*(hard-0.5),0.17*(frost-0.5)))
        case .sunburst:
            let a=93.1*p.x+27.8*p.z
            let b=68.4*p.y-34.7*p.z
            let coarse=0.52*room.n(a,b)+0.48*room.n(69*p.z,61*p.x+19*p.y)
            let fine=room.n(a*2.69,b*2.87+p.z*301)
            let jitter=room.n(a*5.71+391*p.y,b*5.11)
            let sparkle=0.49*coarse+0.32*fine+0.19*jitter
            let gleam=hump((sparkle-0.969)*5.31)
            let swirl=0.019*sinf(0.77*a+0.63*b)+0.027*sinf(a-b)
            base*=0.26+0.81*sparkle+swirl
            n=unit(n+V(coarse-0.5,fine-0.5,jitter-0.5)*0.248)
            let crown=g.parameter.z*hump((p.z+0.371)*3.71)
            emit+=0.28*sparkle+1.171*gleam+0.596*crown
        case .vinyl:
            let q=U(p.x,p.y)
            let r=simd_length(q)
            let radial=V(q.x,q.y,0)/max(0.01,r)
            let tangent=V(-radial.y,radial.x,0)
            let a=atan2f(p.y,p.x)
            let spin=a+g.time*20.94395
            let bend=0.082*sinf(spin)+0.067*cosf(2*spin+0.38)
            let radius=r+0.0013*bend
            let spiral=radius*102.7+spin*0.15915494
            let between=frac(2.12*(r-1.029))
            let silent=ease(0.034,0.021,abs(between-0.957))
            let inclination=dot(eye,radial)/max(0.051,oblique)
            let cycles=102.7*z*sqrtf(1+sq(inclination))/screen.f
            let coverage=ease(0.536,0.243,cycles)
            let detail=room.n(spiral*0.261,sinf(spin)*0.43+0.13)
            let ramp=0.5+0.5*coverage*sinf(spiral*tau)
            let density=0.41+0.31*detail+0.28*ramp
            let base=V(0.006,0.008,0.014)*(0.33+0.84*density)
            // Anisotropic reflection follows the circular groove direction.
            let k=unit(eye+light.key)
            let across=dot(tangent,k)+0.013*bend
            let beam=hump(across*3.71)+0.531*hump(across*14.1)
            let strip=dot(tangent,unit(V(0.927,-0.444,0)))+0.051
            let cool=hump(4.31*strip)+0.83*hump(28*strip)
            let warm=hump(5.61*(strip-0.431))
            let glow=V(0.83,0.613,0.378)*(beam*0.497+warm*0.191)
            let shade=V(0.216,0.517,0.811)*(0.346*cool)
            let line=0.152+0.814*density-0.199*silent
            let brush=V(0.023,0.041,0.079)*(0.516+ramp*0.53)*(1-0.84*silent)
            var color=base+line*(glow+shade)+brush
            // The reflected headshell narrows into a long, dark streak.
            let arm=g.local.local(p)
            let ref=g.local.unvec(2*oblique*n-eye)
            let at=arm+ref*((0.224-arm.z)/max(0.09,ref.z))
            let d=simd_max(U(abs(at.x+0.21)-0.176,abs(at.y)-0.047),U.zero)
            let dist=simd_length(d)
            let mirrored=ease(0.21,0.003,dist)
            let edge=hump((dist-0.093)*14)
            color=mix(color,V(0.041,0.016,0.008)+V(0.179,0.036,0.006)*edge,mirrored*0.49)
            let axis=V(-0.233,0,0.124)
            let from=arm-V(0,0,0.029)
            let proj=dot(axis,ref)
            let amount=saturate((dot(from,axis)-dot(from,ref)*proj)/max(0.0001,dot(axis,axis)-sq(proj)))
            let diff=from-axis*amount
            let height=max(0,-dot(diff,ref))
            let slit=simd_length(diff+ref*height)
            let shadow=hump(slit/(0.037+0.047*amount))
            let glint=hump(slit/(0.014+0.021*amount))
            color*=1-0.66*shadow
            color+=V(0.259,0.397,0.478)*(glint*0.471)
            let spot=simd_length(U(arm.x,arm.y))
            let ground=0.69*hump(spot*1.97)+0.31*hump((arm.x+0.34)*1.89)*hump(arm.y*3.63)
            color*=1-0.74*ground
            if g.time>0.314 {
                let hit=10.34*(g.time-0.314)
                let dt=hit-spot*1.83
                let light=ease(0,0.24,dt)*ease(2.43,0.041,spot)
                let wave=hump((frac(dt)-0.41)*3.44)
                let fine=hump((frac(dt)-0.633)*27.1)
                let hue=spot*4.19-hit*1.31+2.11*across
                let dispersion=V(0.47+0.437*sinf(hue),0.38+0.336*sinf(hue+2.09),0.49+0.474*sinf(hue+4.189))
                color += dispersion*(light*density*(0.47*wave+0.809*fine))
            }
            return color
        case .petal:
            // Fired porcelain with translucent enamel, shell interference
            // and fine veins which follow the material coordinates of each leaf.
            let a=2*uv.x-1
            let b=uv.y
            let line=room.n(a*16.21+mat.k,b*3.41)
            let powder=room.n(a*168.16+mat.k,b*272.41)
            let flank=abs(a)
            let radius=a*(0.807+0.221*sinf(pi*b))
            let ridge=cosf(47*radius+1.72*sin(3.42*b+mat.k))
            let lobe=0.137*line+0.183*sq(flank)
            let color=ease(0.12,1.079,b+lobe-0.063*ridge)
            let glaze=mix(base,mat.color2,color)
            let veins=hump(17.8*(frac(6.2*b-1.39*flank+0.09*line)-0.5))
            let stripe=hump(a*54)
            let ir=7.18*oblique+0.53*line
            let shell=V(sinf(ir+2),sinf(ir+0.2),sinf(ir-1.93))
            let detail=0.902+0.152*powder+0.058*ridge+0.147*veins
            base=glaze*(I+0.126*shell)*detail
            base+=V(0.213,0.09,0.016)*(stripe*(1-b))
            let edge=ease(0.942,0.992,flank)
            let tip=ease(0.923,1,b)
            base+=V(0.244,0.093,0.028)*(edge+tip)*0.41
            n=unit(n+V(0.012*ridge,0.016*(powder-0.5),0.006*veins))
            emit+=0.129*sq(1-oblique)+0.082*color
        case .enamel:
            let ridges = cosf(phase*6.283185+band*0.22)
            let stipple=room.n(phase*19.1,band*24.2)-0.5
            let shimmer = saturate(0.46+0.5*cosf(6.2*oblique+0.41*phase-0.32*band))
            base=mix(base,mat.color2,shimmer)
            base *= (0.56+0.48*oblique+0.15*ridges+0.36*stipple)
            n=unit(n+V(ridges*0.017,stipple*0.024,0.0))
            glitter = 1+0.6*stipple
        case .brushed:
            let val=room.n(phase*0.34,band*835)
            let line=sinf(band*5200)*0.047
            base *= 0.88+val*0.24+line
            n=unit(n+Y*((val-0.5)*0.032))
        case .nacre,.pearl:
            let gr=room.n(phase*5,band*8)
            let a=9*oblique+0.62*gr+0.75*n.y
            let hue=V(sinf(a+2),sinf(a+0.3),sinf(a-1.7))
            base *= I+hue*(0.13+0.12*(1-oblique))
            base *= 0.84+0.32*oblique
            emit += 0.12*(1-oblique)
        case .crystal,.jewel:
            let r=rotate.vec(eye-2*oblique*n)
            let leak=room.sample(unit(r+X*0.33-Y*0.15),0.14)
            let a=sq(saturate(1-oblique))
            base *= V(repeating:0.31+1.25*a)+leak*0.86
            coat += 0.32
        case .vein:
            let cell=0.5*cosf((phase*1.0+band*0.15)*tau)+0.5
            let lustre=0.5+0.5*sinf(oblique*18-band*1.9)
            base=mix(base,mat.color2,lustre)
            base *= 0.45+0.35*cell+0.35*oblique
            emit += 0.025*cell
        case .eye:
            let num=max(1,mat.scale)
            let row=uv.y*num, col=uv.x*(num*1.7)+0.5*floorf(row)
            let x=(frac(col)-0.5)*2, y=(frac(row)-0.5)*2
            n=unit(n+V(0.091*x,0.097*y,0.012))
            base=mix(base,mat.color2,hump(0.71*(x*x+y*y)))
        case .hammered:
            let t=room.n(phase*14,band*14)-0.5
            let f=room.n(phase*14+50,band*14)-0.5
            n=unit(n+V(t*0.105,f*0.105,t*f*0.045))
        case .paper:
            let a=room.n(p.x*384,p.y*358)
            let b=room.n(p.x*32,p.y*136)
            let c=room.n(p.x*68,p.y*43)
            let edge=sinf((p.x+p.y)*2.7)
            let delta:Float = 0.73+0.25*a+0.17*b
            base *= delta+0.12*c+0.044*edge
            n=unit(n+V(a-0.5,b-0.5,0)*0.112)
            if g.shot==2 {
                let q=p-g.parameter
                let tilt=q.x*0.79+q.y*0.61
                let cross=q.x*0.61-q.y*0.79
                let dist=1/(1+simd_length_squared(q)*24)
                let width=0.26+max(0,tilt)*0.34
                let shade=hump(cross/width)*ease(-0.16,0.42,tilt)*ease(3.7,0.34,tilt)
                base *= 1.0-0.71*dist-0.49*shade
            }
        case .ink:
            let a=room.n(p.x*70,p.y*63)
            base *= 0.79+0.41*a
            let dry=ease(0.4,0.13,1-uv.y)
            coat *= dry
            rough=mix(0.51,rough,dry)
        case .velvet:
            let k=room.n(phase*1350,band*1350)
            let j=room.n(phase*4,band*14)
            let fold=cosf((phase+band)*6+j*2.2)
            base*=0.66+0.36*k+0.19*fold+0.27*j
            let back=powf(1-oblique,1.7)
            emit += 0.64*back
        case .silk:
            let a=room.n(phase*14,band*28)
            base *= 0.7+0.28*a+0.12*sinf(phase*78.54)
        default: break
        }
        oblique=saturate(dot(n,eye))
        let active=saturate(dot(n,light.key))
        let shadow = light.shadow>0 ? mix(1-light.shadow,1,lamp.illumination(p,active,shadows)) : 1
        let ao=light.ao>0 ? occlusion(x,y,i,hit.q,n) : 1
        let r=rotate.vec(2*oblique*n-eye)
        let env=room.sample(r,rough)*light.wash
        let sheen=room.sample(r,0.077)
        let exp=sq(1-oblique)
        let grazing=exp*exp*(1-oblique)
        let f0=mix(I*(0.024+0.04*coat),base,metal)
        let fres=mix(f0,I,grazing*(1-rough*0.65))
        let fill=light.sky*(0.36+0.29*n.y+0.16*n.z)
        let rim=sq(saturate(dot(n,unit(V(0.81,-0.25,-0.62)))))
        let direct=light.hue*(shadow*active*light.strength)
        let diffuse=(fill+direct+light.sky*rim)*(1-metal)
        let smooth=1-sq(rough)
        var spec = fres*env*(glitter*smooth)
        if coat>0 {spec += sheen*((0.053+0.18*grazing)*coat)}
        spec *= (0.63+0.37*shadow)
        var color=(diffuse*base+spec)*ao+base*emit
        if light.fog>0 {
            color=mix(color,light.halo,saturate(light.fog*(z-screen.lens.focus)))
        }
        return color
    }
    func fill(_ hdr:UnsafeMutablePointer<V>) {
        for y in 0..<screen.h {
            let sy=Float(y)+0.5
            for x in 0..<screen.w {
                let i=y*screen.w+x, p=pairs[i]
                let at=U(Float(x)+0.5,sy)
                if p.a.index==p.b.index {
                    if p.a.index<0 { hdr[i]=sky(at) }
                    else {
                        let q=0.5*(p.a.q+p.b.q), u=0.5*(p.a.u+p.b.u), v=0.5*(p.a.v+p.b.v)
                        let h=Hit(q:q,u:u,v:v,index:p.a.index)
                        hdr[i]=shade(h,screen.ray(at),x,y,i)
                    }
                } else {
                    let ds=U(0.242,y&1==0 ? -0.23 : 0.23)
                    let a = p.a.index<0 ? sky(at) : shade(p.a,screen.ray(at+ds),x,y,i)
                    let b = p.b.index<0 ? sky(at) : shade(p.b,screen.ray(at-ds),x,y,i)
                    hdr[i]=(a+b)*0.5
                }
            }
        }
    }
}
