import Darwin
import simd

private struct Bird {
    let s:Scene, k:Ride, head:Head
    func trunk() {
        // Paired profiles of the keel, breast, shoulders and mobile S-shaped nape.
        // x = horizontal centre, y = elevation, z = sagittal radius.
        let top=head.origin
        let profiles:[V]=[
            V(-0.36,1.173,0.052),V(-0.335,1.196,0.243),
            V(-0.37,1.277,0.531),V(-0.397,1.407,0.758),
            V(-0.419,1.56,0.89),V(-0.413,1.72,0.953),
            V(-0.332,1.879,0.9),V(-0.247,1.989,0.783),
            V(-0.132,2.073,0.639),V(0.023,2.145,0.45),
            V(0.126,2.223,0.302),V(0.171,2.336,0.242),
            V(0.227,2.457,0.254),V(0.309,2.568,0.278),
            V(0.39,2.685,0.236),V(0.411,2.795,0.151)
        ]
        let widths:[Float]=[0.056,0.173,0.307,0.403,0.444,0.469,0.435,0.382,0.347,0.306,0.254,0.225,0.231,0.277,0.228,0.129]
        let tilt=top-k.rider(V(0.411,2.609,0))
        func breast(_ u:Float,_ a:Float)->V {
            let profile=spline(profiles,u)
            let f=u*Float(widths.count-1), i=min(widths.count-2,Int(f))
            let w=mix(widths[i],widths[i+1],f-Float(i))
            let x=profile.x+profile.z*cosf(a)
            let y=profile.y
            let z=w*sinf(a)
            let expand=0.009*k.breath*step(0.1,0.52,u)
            let p=V(x+expand*cosf(a),y,z+expand*sinf(a))
            let flex=step(0.51,0.929,u)
            return k.rider(p)+tilt*flex
        }
        s.surface(64,64,.ivory,true) { u,v in
            let p=breast(u,v*tau)
            let t=0.17*step(0.5,0.95,u)
            return (p,mix(oyster,snow,t))
        }
        for side:Float in [-1,1] {
            // Short chest feathers catch the rim light and lift in the gale.
            for row in 0..<9 {
                for j in 0..<13 {
                    let id=483+row*31+j
                    let u=0.411+0.049*Float(row)+0.014*signed(id)
                    let a=side*(0.041+Float(j)*0.132+0.043*signed(id+13))
                    let root=breast(u,a)
                    let n=V(cosf(a),-0.102,sinf(a))
                    let raise=k.air*(0.026+0.021*sinf(k.t*16+Float(id)))
                    let tip=breast(u-0.111,a+0.153*side)+n*(-0.018+raise+0.027*step(0.407,0.535,u))
                    let tint=mix(chalk,snow,0.55+0.45*random(id))
                    s.plume(root-n*0.025,tip,n,n*0.018,0.052,tint,id,0)
                }
            }
            for j in 0..<11 {
                let id=154+j
                let a=side*(pi-0.084*Float(j))
                let u=0.536+0.026*Float(j)
                let p=breast(u,a)
                let tip=breast(u-0.052,a)+V(-0.088-0.154*k.air,0.037*signed(id),side*0.011)
                s.plume(p,tip,V(-0.81,0.26,side*0.84),V(-0.047,0.001,0),0.053,chalk,id,1)
            }
        }
        for i in 0...13 {
            let u=Float(i)/13-0.5
            let start=k.rider(V(-0.761,1.663,0.296*u))
            let height=1.655+0.043*sinf(2*k.crank+3.71*u)+0.125*k.air
            let tip=k.rider(V(-1.824+0.705*u*u,height-0.27*u*u,0.679*u))
            let color=i%3==0 ? smoke:storm
            s.plume(start,tip,V(0,1,0.841*u),V(-0.022,0.058,0),0.103,color,241+i,1,0.15,true)
        }
    }
    func legs(_ side:Float) {
        let pedal=k.pin(side), pitch=k.pitch(side)
        func foot(_ p:V)->V { k.cycle(pedal+rotate(p,pitch)+zAxis*(0.061*side)) }
        let ankle=foot(V(-0.113,0.089,0))
        let hip=k.rider(V(-0.156,1.431,0.225*side))
        let d=ankle-hip, l=length(d), e=unit(d)
        let thigh:Float=0.544, shank:Float=0.615
        let toward=(thigh*thigh-shank*shank+l*l)/(2*l)
        let reach=sqrtf(max(0.001,thigh*thigh-toward*toward))
        let hock=hip+toward*e+unit(cross(e,zAxis))*reach+zAxis*(side*0.036)
        let up=unit(hip-hock)
        s.rod(hip,hock,0.083,orange,.skin,18,0.057)
        s.ball(hock,0.062,coral,.skin,18)
        let knee=unit(ankle-hock)
        let ridge=unit(cross(knee,zAxis))
        s.hose(18,16,.skin) { t in
            let p=mix(hock,ankle,t)
            let r=0.04+0.013*power4(1-t)+0.008*power4(t)
            return (p,r,mix(coral,orange,step(0,0.29,t)))
        }
        for j in 0..<11 {
            let u=(Float(j)+1)/13
            let p=mix(hock,ankle,u)
            let r=0.04+0.013*power4(1-u)+0.008*power4(u)
            s.hose(9,5,.skin) { t in
                let a=(t-0.5)*pi*1.31
                let arc=(ridge*(-cosf(a))+zAxis*sinf(a))*r
                return (p+arc,0.0027,rgb(0xd66b17))
            }
        }
        // An oval of soft white leggings overlaps the hip and carries in the stroke.
        let end=mix(hip,hock,0.61)
        let cx=unit(cross(up,zAxis)), cz=unit(cross(up,cx))
        s.egg(mix(hip,end,0.38),cx*0.148,up*0.247,cz*0.137,oyster,.ivory,24)
        for j in 0..<12 {
            let a=tau*Float(j)/12, out=cx*cosf(a)+cz*sinf(a)
            let start=mix(hip,end,0.19)+out*0.126
            let tip=end-up*(0.021+0.045*random(99+j))+out*0.089
            s.plume(start,tip,out,out*0.032,0.058,oyster,199+j,0)
        }
        s.ball(ankle,0.051,orange,.skin,17)
        let heel=foot(V(-0.092,0.06,0))
        s.oval(heel,V(0.102,0.048,0.055),orange,.skin,18,pitch)
        let toeEnds=[V(0.151,0.077,-0.153),V(0.215,0.038,0),V(0.158,-0.027,0.153)]
        for j in 0...1 {
            s.surface(15,8,.skin) { u,v in
                let f=Float(j)+v-1
                let start=V(-0.112,0.081,f*0.031)
                let end=mix(toeEnds[j],toeEnds[j+1],v)-xAxis*(0.043*sinf(v*pi))
                var p=mix(start,end,u)
                p.y += 0.009*sinf(v*pi)*sinf(u*pi)
                p.y += 0.006*cosf(u*pi)
                return (foot(p),mix(rgb(0xf38516),rgb(0xffbc21),u))
            }
        }
        for j in 0...2 {
            let start=V(-0.119,0.082,0.026*Float(j-1))
            let q=toeEnds[j]
            s.hose(14,11,.skin) { u in
                var p=mix(start,q,u)
                p.y += 0.012*sinf(u*pi)
                let radius=0.008+0.017*sqrtf(1-u)+0.003*cosf(6.283*u*3)
                return (foot(p),radius,mix(coral,honey,u))
            }
            let p=foot(q)
            let qTip=foot(q+V(0.019,-0.018,0.008*Float(j-1)))
            s.rod(p,qTip,0.011,rgb(0x884621),.skin,8,0.001)
        }
    }
}

func pelican(_ s:Scene,_ k:Ride) {
    let head=Head(s,k)
    let bird=Bird(s:s,k:k,head:head)
    bird.trunk()
    for side:Float in [-1,1] {
        bird.legs(side)
        wing(s,k,side)
    }
    head.build()
}
