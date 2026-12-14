import Darwin
import simd

@inline(__always) func fifth(_ x:Float)->Float {fourth(x)*x}
@inline(__always) func flash(_ d:Float,_ r:Float)->Float {
    let a=max(0,1-d)*r
    return 1/(1+a*a)
}

final class Grain {
    let noise=Block<Float>(512*512+514,0)
    init() {for i in 0..<noise.count {noise.p[i]=hash(i & 262143)}}
    @inline(__always) func n(_ x:Float,_ y:Float)->Float {
        let a=floorf(x),b=floorf(y)
        let ix=Int(a)&511, j=(ix+1)&511
        let iy=(Int(b)&511)*512, k=(iy+512)&262143
        let u=x-a,v=y-b
        let p=noise.p
        return mix(mix(p[iy+ix],p[iy+j],u),mix(p[k+ix],p[k+j],u),v)
    }
    @inline(__always) func fb(_ x:Float,_ y:Float)->Float {
        0.564*n(x,y)+0.281*n(2.11*x+1.37,2.08*y)+0.155*n(5.92*x+2,4.19*y+17)
    }
}

struct Shader {
    let s:Stage
    let eye:V
    let screen:Screen
    let grain:Grain
    let vv:UnsafePointer<Vertex>
    let tt:UnsafePointer<Tri>
    let mats:UnsafePointer<Finish>
    let points:UnsafePointer<V>

    func sky(_ d:V)->V {
        let tint=ease(-0.026,0.219,d.y)
        let lower=V(1.721,1.201,0.642)
        var c=mix(lower,V(0.221,0.582,0.768),tint)
        let cloud=grain.fb(9*d.x+0.04*s.f,28*d.y+0.11*s.f)
        c+=V(0.651,0.531,0.369)*(ease(0.56,0.82,cloud)*tint)
        let a=grain.fb(8.3*d.x,0.673)
        let b=grain.fb(27*d.x,0.537)
        let ridge=0.007+0.084*sq(a)+0.031*b
        c=mix(c,V(0.126,0.237,0.252),0.832*ease(ridge+0.001,ridge-0.001,d.y))
        let near=0.009+0.045*sq(b)+0.018*grain.fb(40*d.x,12)
        c=mix(c,V(0.025,0.103,0.112),ease(near+0.001,near-0.001,d.y))
        return c
    }

    // Moving sky and sun as reflected in the wet planks and curved glass.
    @inline(__always) func mirror(_ f:V)->V {
        let horizon=f.y+0.016*f.x
        let haze=ease(-0.04,0.117,horizon)
        let sky=mix(V(1.451,1.166,0.696),V(0.203,0.535,0.861),ease(0,0.67,f.y))
        let deep=mix(V(0.003,0.046,0.082),V(0.017,0.412,0.361),saturate(-f.y))
        var c=mix(deep,sky,haze)
        let d=dot(f,s.sun)
        c+=V(1,0.737,0.406)*(flash(d,36)*3.3+flash(d,520)*61)
        c+=V(3.63,3.84,3.43)*hump(31*(horizon-0.14))
        c*=1-0.89*hump(14*(horizon-0.026))
        let long=abs(f.y-0.688+0.188*f.x)
        let strip=ease(0.046,0.014,long)*ease(0.23,-0.14,f.x)
        c+=V(6.52,6.07,5.31)*strip
        let rail=abs(f.x+0.537*f.z+0.153)
        c+=V(3.4,3.72,3.83)*(ease(0.037,0.012,rail)*haze)
        return c
    }

    func sea(_ p:V,_ n0:V,_ eye:V,_ t:Surface,_ strength:Float)->V {
        let x=p.x,z=p.z,f=s.f
        let r=simd_length(self.eye-p)
        let far=ease(23,3,r)
        let micro=grain.n(x*6.24+2.47*z,z*16.01-0.32*f)
        let small=grain.n(x*26.232+10.831*z+0.279*f,z*46.294-0.6*f)
        let h=grain.n(x*14.019-0.43*f,z*5.138+1.19*x)
        let high=(micro-0.5)*0.162+(small-0.5)*0.142
        let ridge=0.046*sinf(28.73*z+15.74*x+5.3*h-0.201*f)
        let wind=0.049*sinf(50.01*z-21.69*x+7.08*micro+0.382*f)
        var n=unit(n0+V(high+ridge+wind,0,(h-0.5)*0.189-high*0.191-ridge+wind*0.57)*(far*0.86+0.14))
        if dot(eye,n)<0 {n = -n}
        let nv=saturate(dot(eye,n))
        let light=unit(eye+s.sun)
        let gleam=dot(n,light)
        let reflect=n*(2*nv)-eye
        let shallow=grain.fb(x*0.39,z*0.31-0.017*f)
        let scatter=ease(-0.23,0.287,n.x-n.z*0.91)
        let depthColor=mix(V(0.002,0.039,0.091),V(0.013,0.398,0.343),ease(0.136,0.831,shallow))
        var c=depthColor*(0.379+0.926*scatter)
        let caustic=grain.fb(1.95*x+0.363*n.x,4.51*z+0.11*f+0.661*n.z)
        c+=V(0.047,0.271,0.227)*(sq(caustic)*scatter*far)
        let fresnel=0.027+0.761*fifth(1-nv)
        let sky=V(0.482,0.971,1.22)*(0.831-0.321*reflect.y)
        c=mix(c,sky,fresnel)
        let d=flash(gleam,7681)*37.1+flash(gleam,881)*1.561+flash(gleam,136)*0.219
        let soft=flash(dot(n,unit(eye+V(-0.277,0.744,-0.703))),1679)
        c+=V(1.504,1.28,0.814)*(d+soft*0.647)
        let shadow=s.ship.local(p)
        let hull=sq(max(0,abs(shadow.x+0.451)-0.849))+sq(shadow.z)
        let ref=hump((hull-0.302)*2.18)
        let q=saturate(1-0.83*hull)
        let cover=ease(1.56,0.17,s.ship.p.y)
        c*=1-(0.674*q*q+0.18*ref)*cover
        c+=V(0.126,0.661,0.501)*(cover*ref*flash(gleam,13)*0.449)
        if t == .sheet {
            let froth=0.08+0.91*fifth(1-nv)+0.173*small
            c=mix(c,V(0.287,1.04,1.019),saturate(froth)*strength)
            c+=V(0.131,0.379,0.391)*(0.104+0.239*micro)
            c+=V(1.071,1.481,1.418)*(0.179*flash(dot(reflect,s.sun),72)+0.143*ease(0.87,0.93,small))
        }
        let air=ease(7.68,64,r)
        return mix(c,V(0.209,0.405,0.471),air*0.71)
    }

    func wood(_ p:V,_ base:V,_ n:V,_ eye:V,_ board:Float)->V {
        let uv=s.pier.local(p)
        let x=uv.x+board*1.785,z=uv.z
        let grain1=grain.n(x*0.893,z*7.112)
        let warp=z+0.031*grain1+0.009*sinf(3.67*x+z*16)
        let grain2=grain.fb(x*2.6+0.731,warp*86)
        let seam=grain.n(4.991*x,warp*246)
        let pore=grain.n(21.12*x,warp*561)
        let cut=0.347+0.621*grain2+0.541*grain1-0.179*seam+0.103*pore
        let b=s.ship.local(p)
        let side=abs(b.z)
        let end=max(0,abs(b.x+0.448)-0.888)
        let d=sqrtf(sq(end)+sq(side))
        let neck=sqrtf(sq(max(0,abs(b.x-0.906)-0.591))+sq(b.z))
        let coil=simd_length(U((uv.x+2.663)*0.851,z+1.469))
        let rope=0.612*hump((coil-0.514)*5.67)
        let stem=0.745*hump(1.903*simd_length(U(uv.x-2.286,z+1.11)))
        let curl=saturate((uv.x-2.441)/2.517)
        let offset=z+1.061+1.123*sinf(2.12*curl)+0.212*sinf(8.17*curl)
        let drift=hump(offset*8.17)*ease(0,0.012,curl)*ease(1,0.982,curl)
        let tail=saturate((-uv.x-2.148)/1.517)
        let tip=hump((z+1.222-0.86*sinf(2.51*tail))*7.71)*ease(0,0.11,tail)
        let under=0.864*hump(1.641*d)+0.654*hump(2.771*neck)
        let sh=1-under-rope-stem-0.456*drift-0.36*tip
        let reflection=0.23+0.33*grain2+0.167*pore
        let key=V(1.256,0.959,0.689)
        let cool=V(0.188,0.413,0.459)
        let light=mix(cool,key,0.417+0.566*saturate(sh))
        var c=base*light*cut*max(0.094,sh)
        let normal=unit(n+s.pier.z*(0.073*(grain2-0.5)+0.077*(seam-0.5))+s.pier.x*((pore-0.5)*0.047))
        let fresnel=0.026+0.364*fifth(1-saturate(dot(normal,eye)))
        let wet=0.174+0.731*ease(0.33,0.61,grain.fb(2.636*x,2.4*z))
        let h=dot(normal,unit(eye+s.sun))
        c+=V(0.221,0.598,0.731)*(0.083+0.49*reflection)*fresnel*wet
        c+=V(2.01,1.523,0.698)*flash(h,226)*wet
        let bend=0.056*sin(8.7*b.x+0.022*s.f)+0.053*grain2
        let halo=hump(16.7*(b.z-0.373+end+bend))*hump(0.803*(b.x+0.479))
        c+=V(0.314,0.738,0.421)*(halo*sq(seam+0.244)*grain2)
        c+=V(0.152,0.351,0.231)*(hump((d-0.217)*17)*0.111*grain2)
        return c
    }

    @inline(__always) func surface(_ hit:Hit,_ ray:V)->V {
        let tri=tt[Int(hit.index)]
        let a=Int(tri.a),b=Int(tri.b),c=Int(tri.c)
        let mat=mats[Int(tri.m)]
        let z=1/hit.q
        let u=hit.u*points[b].z*z,v=hit.v*points[c].z*z,w=1-u-v
        let p=eye+ray*z
        let dir=unit(-ray)
        var n=unit(vv[a].n*w+vv[b].n*u+vv[c].n*v)
        if dot(n,dir)<0 {n = -n}
        if mat.style == .water || mat.style == .sheet {
            return sea(p,n,dir,mat.style,mat.k)
        }
        if mat.style == .teak {return wood(p,mat.color,n,dir,mat.k)}
        var base=mat.color
        var spec:Float=0.047,rough:Float=127
        let loc=s.ship.local(p)
        let sun=unit(V(-0.682,0.717,0.244))
        let light=saturate(dot(n,sun))
        let rim=1-saturate(dot(n,dir))
        switch mat.style {
        case .paper,.red,.blue:
            let noise=grain.n(287*loc.x+61*loc.z,341*loc.y)
            let shade=0.807+0.106*noise+0.121*grain.fb(9*loc.x,17*loc.y)
            let v=0.33+0.51*light+0.52*saturate(n.z)
            base*=v*shade
            base+=V(1.43,0.816,0.314)*(fourth(rim)*0.621+0.041*light)
            return base*V(1.19,1.05,0.822)
        case .wax:
            let h=dot(n,unit(dir+sun))
            return base*(0.521+0.619*light)+V(2.85,1.67,0.81)*(flash(h,197)+0.19*fifth(rim))
        case .cord:
            let rough=grain.n(p.x*249+p.z*311,p.y*345)
            return base*(0.251+0.966*light+0.171*rough+0.138*rim)
        case .cork:
            let cut=grain.fb(123*loc.x+31*loc.z,156*loc.y+39*loc.z)
            let mark=grain.n(39*loc.x+21*loc.z,121*loc.y-33*loc.z)
            let shade=0.276+0.96*cut+0.198*mark-0.56*ease(0.58,0.72,mark)
            base*=shade
            spec=0.028
        case .brass:
            let ray=n*(2*dot(dir,n))-dir
            let wall=mirror(ray)
            return base*(0.11+0.417*light)+wall*base*(0.864+0.18*rim)
        case .edge:
            base*=0.34+0.411*grain.n(p.x*4,p.y*251)
        case .foam:
            return V(0.253,0.492,0.43)+V(0.882,0.956,0.91)*(light+fourth(rim))
        case .tar: rough=48
        default: break
        }
        let h=dot(n,unit(dir+sun))
        return base*(0.253+light*0.841)+I*(spec*flash(h,rough)+0.09*fourth(rim))
    }
}
