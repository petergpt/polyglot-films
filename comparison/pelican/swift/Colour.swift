import simd
import Darwin

extension Painter {
    @inline(__always) func shade(_ p:V,_ normal:V,_ tint:V,_ uv:Q,_ m:Mat,_ x:Float,_ y:Float,_ q:Float)->V {
        if m == .lamp { return tint }
        let view=unit(cam.eye-p)
        let n=dot(normal,view)<0 ? -normal:normal
        let incidence=sat(dot(view,n))
        let edge=sq(1-incidence)
        let skyway=sat(n.y*0.5+0.5)
        let nl=dot(n,light)
        let key=dot(n,V(-0.613,0.721,0.322))
        let reflected=n*(2*incidence)-view
        let flare=sat(dot(reflected,light))
        let glitter=power8(flare)
        let softKey=step(-0.3,0.89,key)
        if m == .cliff || m == .canvas {
            let seaFog=step(8,105,1/q)
            let color=tint*(V(0.58,0.66,0.76)+V(0.61,0.39,0.2)*softKey)
            return mix(color,V(1.0,0.79,0.613),seaFog*0.59)
        }
        if m == .spray {
            let sea=V(0.346,0.672,0.769)
            let gleam=sat(dot(reflected,V(-0.52,0.511,0.681)))
            let caustic=peak((incidence-0.715)/0.177)
            let refraction=mix(sea,tint,0.536+0.247*skyway)
            let sparkle=1.59*power8(gleam)+0.374*edge+0.189*caustic
            return refraction+V(1.153,0.894,0.533)*sparkle
        }
        if m == .water || m == .foam {
            let gloss=power4(sat(dot(reflected,unit(cam.sun+yAxis*0.13))))
            let bubble=tint*(V(0.653,0.754,0.903)+V(0.48,0.31,0.12)*skyway)
            let warm=V(1,0.71,0.36)*(0.147*softKey+edge*0.184+gloss)
            return bubble+warm
        }
        let occlusion=ambient(n,x,y,q)
        let shadow=sunlight(p+n*0.004,0.0075,0.00119)
        let hairlight=sat(nl*1.6+0.25)*shadow*edge
        let warm=V(1.0,0.771,0.502)
        let ambientSky=mix(V(0.524,0.526,0.576),V(0.791,0.851,0.934),skyway)
        let bounce=V(0.215,0.113,0.072)*max(0,-n.y)
        let sunlit=step(-0.32,0.93,nl)*shadow
        let base=ambientSky+bounce+warm*(softKey*0.237+sunlit*0.44)
        let glint=warm*(shadow*glitter)
        var color:V
        switch m {
        case .ivory,.feather,.featherDark,.down:
            var texture:Float=1
            if m == .feather || m == .featherDark {
                let u=uv.x, v=uv.y-0.5
                let cut=abs(v)
                let thread=u-cut*0.28*(1-u*0.43)+0.03*v
                let detail=step(355,1800,Float(h))*step(0.04,0.24,u)
                let strand=0.65*noise(thread*76,v*3.1)+0.35*noise(thread*160,v*4.2)
                texture += detail*((strand-0.5)*0.146+0.013*sinf(thread*244))
                texture -= step(0.445,0.505,cut)*0.042
                texture += step(0.025,0.006,cut)*0.049*(1-u)
            }
            let sheen=step(0.12,0.83,key)
            var fill=mix(V(0.533,0.574,0.683),V(0.927,0.975,1.015),skyway)
            fill += V(0.184,0.079,0.041)*max(0,-n.y)
            fill += V(0.233,0.155,0.065)*sheen
            fill += V(0.364,0.231,0.092)*sunlit
            color=tint*fill*(texture*occlusion)
            let rim=warm*(0.61*hairlight+0.12*edge*skyway)
            color += rim+glint*0.19
            if m == .featherDark {
                let light=0.36*skyway+0.64*skyway*skyway
                color += V(0.124,0.161,0.219)*(light*occlusion)
                color += V(0.134,0.128,0.133)*sinf(uv.y*pi)*sunlit
            }
        case .beak,.skin:
            let satin=sq(sat(dot(reflected,V(-0.318,0.59,0.74))))
            color=tint*(base+V(0.109,0.085,0.074))*occlusion
            color += warm*(0.24*hairlight+0.046*edge)
            color += glint*0.41+V(0.237,0.186,0.138)*(sq(satin)*occlusion)
        case .eye,.iris:
            let band=step(0.16,0.74,reflected.y)
            color=tint*(0.91+key*0.21)+V(0.22,0.26,0.33)*(band*0.68+edge*0.3)
            color += glint*0.67
        case .chrome,.brass,.rim,.spoke,.glass:
            let sky=step(-0.045,0.07,reflected.y)
            let field=mix(V(0.71,0.47,0.324),V(0.117,0.198,0.25),step(-1.0,-0.066,reflected.y))
            let gradient=mix(V(1.17,1.04,0.841),V(0.451,0.652,0.774),sat(reflected.y))
            let streak=peak((reflected.y+0.37)/0.085)*0.52+peak((reflected.y-0.57)/0.097)*0.65
            let env=mix(field,gradient,sky)+warm*streak
            color=(env*tint+V(repeating:0.094))*occlusion
            color += glint*(1.2+4*power4(glitter))+warm*(hairlight*0.75)
            if m == .spoke { color=mix(backdrop(x,y),color,0.553) }
            if m == .glass { color+=V(0.08,0.1,0.13)*edge }
        case .enamel:
            let strip=peak((reflected.y-0.55)/0.126)
            let side=peak((reflected.y+0.38)/0.16)
            let glow=peak((reflected.y-0.10)/0.27)
            color=tint*(0.64+skyway*0.38+0.19*softKey)*occlusion
            let effect:Float=(strip*0.55+glow*0.126+side*0.133)*occlusion
            color += V(0.93,0.868,0.77)*effect
            color += warm*(0.4*hairlight+0.48*sunlit)*tint+glint*1.67
        default:
            color=tint*base*occlusion+warm*(0.215*hairlight)+glint*0.15
            if m == .leather { color += V(0.115,0.061,0.044)*(step(0.5,0.97,reflected.y)*occlusion) }
            if m == .tyre { color+=V(0.092,0.105,0.115)*(skyway*skyway*occlusion) }
        }
        return color
    }
    func finish(_ image:inout [V])->[UInt8] {
        // Two-pass soft optical diffusion, with tiny direct glints.
        for (position,r,col) in scene.glints {
            let p=cam.project(position), rad=max(0.8,r*p.z*cam.scale)
            if p.x <= -rad || p.x+1>=Float(w)+rad || p.y <= -rad || p.y+1>=Float(h)+rad { continue }
            let depth=ssao.depth(Int(p.x*aoScale),Int(p.y*aoScale))
            if depth>p.z+0.0007 { continue }
            for y in max(0,Int(p.y-rad))...min(h-1,Int(p.y+rad)) {
                for x in max(0,Int(p.x-rad))...min(w-1,Int(p.x+rad)) {
                    let dx=(Float(x)+0.5-p.x)/rad, dy=(Float(y)+0.5-p.y)/rad
                    let d=sat(1-(dx*dx+dy*dy))
                    let spark=power8(d)+peak(dx*15)*power4(sat(1-abs(dy)))+peak(dy*20)*power4(sat(1-abs(dx)))
                    image[y*w+x] += col*spark
                }
            }
        }
        let stepSize=max(1,h/201)
        let nw=(w+stepSize-1)/stepSize, nh=(h+stepSize-1)/stepSize
        var small=Array(repeating:V.zero,count:nw*nh)
        let gain:Float=0.076/Float(stepSize*stepSize)
        for y in 0..<h {
            let row=y/stepSize*nw
            for x in 0..<w {
                let v=image[y*w+x]
                let l=0.42*v.x+0.48*v.y+0.1*v.z
                let amount=step(0.79,1.22,l)+max(0,l-1.19)*0.31
                small[row+x/stepSize] += amount*v*gain
            }
        }
        var temp=small
        for radius in [3,5] {
            let count=Float(radius*2+1)
            for y in 0..<nh {
                for x in 0..<nw {
                    var c=V.zero
                    for j in -radius...radius { c+=small[y*nw+min(nw-1,max(0,x+j))] }
                    temp[y*nw+x]=c/count
                }
            }
            for y in 0..<nh {
                for x in 0..<nw {
                    var c=V.zero
                    for j in -radius...radius { c+=temp[min(nh-1,max(0,y+j))*nw+x] }
                    small[y*nw+x]=c/count
                }
            }
        }
        var raw=[UInt8](repeating:0,count:w*h*3)
        for y in 0..<h {
            let v=Float(y)/Float(stepSize)-0.5
            let j=min(nh-1,max(0,Int(v))), j1=min(nh-1,j+1), ty=sat(v-Float(j))
            let vy=sq((Float(y)/Float(h))-0.48)
            for x in 0..<w {
                let u=Float(x)/Float(stepSize)-0.5
                let i=min(nw-1,max(0,Int(u))), i1=min(nw-1,i+1), tx=sat(u-Float(i))
                let a=mix(small[j*nw+i],small[j*nw+i1],tx)
                let b=mix(small[j1*nw+i],small[j1*nw+i1],tx)
                let vignette=1-0.193*(vy+sq(Float(x)/Float(w)-0.5))
                let index=y*w+x
                let c=(image[index]+mix(a,b,ty))*vignette
                let high=simd_max(.zero,c-0.882)
                let softened=c-high+high/(1+high*6.25)
                let gr=(grain(x,y)-0.5)*0.006
                let bytes=sat(softened+gr)*255+0.5
                raw[index*3]=UInt8(bytes.x)
                raw[index*3+1]=UInt8(bytes.y)
                raw[index*3+2]=UInt8(bytes.z)
            }
        }
        return raw
    }
}
