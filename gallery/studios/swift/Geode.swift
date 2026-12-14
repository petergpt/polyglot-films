import Darwin
import simd

// A time lapse across a geode. The crystallisation front travels outward,
// exposing hexagonal terminations, gold inclusions and fine transverse bands.
func geode(_ g:Scene) {
    let t=g.time
    let reveal=ease(0.075,0.926,t)
    let aim=V(0.0,-0.27+0.54*reveal,0.499+0.772*reveal+0.108*hump((t-0.57)*3.2))
    let a = -1.984+1.061*t
    let back=pol(a,4.71-0.69*reveal,1.51-0.62*reveal)
    let from=aim+back
    g.lens.look(from,aim,1.887+1.081*reveal+0.208*hump((t-0.536)*3.2),-0.061,1.76,0.019)
    g.lens.frame=Frame(from,normal:back,up:Z) * .rz(-0.064+0.102*t)
    g.light.key=unit(V(0.29-0.86*t,-0.571,0.929))
    g.light.hue=V(1.086,0.927,1.41)
    g.light.sky=V(0.327,0.317,0.835)
    g.light.halo=V(0.093,0.041,0.109)
    g.light.fade=V(0.001,0.002,0.009)
    g.light.center=U(0.73-0.198*t,0.34)
    g.light.bgSize=0.891
    g.light.yaw = -0.58+0.88*t
    g.light.pitch=0.241+0.36*sinf(t*3)
    g.light.exposure=0.779
    g.light.wash=V(1.04,0.931,1.09)
    g.light.bloom=0.112
    g.light.shadow=0.67;g.light.ao=1.27
    g.light.fog=0.091
    let stone=g.mat(V(0.033,0.018,0.064),0.49,0.446,.hammered,s:11.27)
    let rim=g.mat(V(0.114,0.036,0.271),0.439,0.174,.crystal,coat:0.87)
    let frost=g.mat(V(0.262,0.279,0.686),0.439,0.144,.crystal,coat:0.871)
    let pyrite=g.mat(V(0.875,0.612,0.218),0.921,0.226,.hammered,coat:0.221,s:2.187)
    let ink=g.mat(V(0.029,0.007,0.117),0.592,0.217,.crystal,coat:0.47)
    func rock(_ x:Float,_ y:Float)->Float {
        let rough=0.076*sinf(x*15.3+y*2.11)+0.04*cosf(y*12.67-0.511*x)
        let strata=0.213*cosf(x*2.76+y*0.573)+0.096*sinf(y*3.34-x*1.16)
        return rough+strata+0.164*abs(x)-0.128
    }
    g.patch(91,74,stone){u,v in
        let x=u*11-5.5,y=v*8.7-3.04
        return V(x,y,rock(x,y)-0.183)
    }
    func crystal(_ pos:V,_ direction:V,_ height:Float,_ radius:Float,_ seed:Int,_ hero:Bool) {
        let f=Frame(pos,normal:direction) * .rz(2.329*Float(seed))
        let n=6
        let bend=hash(seed*87+1)
        let top=V(0.16*radius*(bend-0.5),0.13*radius*(hash(seed+402)-0.5),height)
        let tip=f.point(top)
        let lift=min(height*0.37,0.87*radius+0.06)
        let color=mix(V(0.073,0.017,0.343),V(0.357,0.019,0.492),hash(seed+139))
        let dark=hash(seed+417)>0.231
        let pale=mix(V(0.232,0.327,0.844),V(0.687,0.278,0.571),hash(seed+521))
        let glow=0.264+0.414*hump((t-0.029*Float(seed%23)-0.46)/0.212)
        let body=g.mat(dark ? color:pale,0.31,0.132,.ice,coat:0.966,emit:glow,b:pale,k:Float(seed)*0.48)
        func ring(_ i:Int)->V {
            let k=i%n
            let r=radius*(0.936+0.094*hash(seed*12+k))
            let z=height-lift*(0.762+0.337*hash(100+seed*10+k))
            let a=tau*Float(k)/Float(n)
            return pol(a,r,z)
        }
        for i in 0..<n {
            let a=ring(i),b=ring(i+1)
            let c=V(a.x,a.y,-0.122),d=V(b.x,b.y,-0.122)
            let p=f.point(a),q=f.point(b)
            g.rect(f.point(c),f.point(d),q,p,body)
            g.facet(p,q,tip,(i+seed)%5==0 ? frost:body)
            if hero {
                let m=((i+seed)%4==2 ? pyrite:frost)
                g.bar(p,q,0.00248,m,6)
                g.bar(p,tip,0.00311,m,6)
                for j in 0..<5 {
                    let amount=0.23+0.122*Float(j)+0.021*hash(seed+131+j*5)
                    let k=j+seed
                    if k%3==0 {
                        g.bar(f.point(mix(c,a,amount)),f.point(mix(d,b,amount)),0.00138,ink,5)
                    }
                }
            }
        }
        let pulse=hump((t-0.253-0.663*hash(seed*5+42))/0.077)
        if pulse>0 && height>0.412 {
            let p=hero ? 0.036:0.019
            g.sparkle(tip,Float(p),V(3.13,2.78,4.19)*pulse,0.78)
        }
    }
    // The first long violet needle and its companion points.
    for j in 0..<19 {
        let a=Float(j)*2.39996
        let r=0.361*sqrtf(Float(j))
        let center=pol(a,r)
        let z=rock(center.x,center.y)
        let start=0.062+0.261*r+0.086*hash(193+j)
        let h=ease(start,start+0.538,t)
        let lower:Float = center.y<0 && center.x > -0.31 ? 0.57 : 1
        let length=(2.644-r*0.779)*(0.77+0.286*hash(411+j))*lower
        let pulse=0.028*sinf(3.31*t+a)
        let dir=unit(pol(a,0.091+0.41*r+pulse,1))
        let scale=0.326+h*0.674
        let rise=0.32+h*(length-0.32)
        let size=(0.274+0.047*hash(67+j))*scale
        crystal(center+Z*z,dir,rise,size,31+j,true)
    }
    // Shallow crystals grow over the bed and around the taller terminations.
    for j in 0..<715 {
        let a=Float(j)*2.39996
        let r=0.159*sqrtf(Float(j))+0.143*hash(j+18)
        let c=pol(a,r)
        if c.y < -2.213 {continue}
        let q=0.16+0.194*r-0.31*hash(723+j)
        let growth=ease(q,q+0.321,t)
        let z=rock(c.x,c.y)
        let h=0.079+0.699*sq(hash(191+j))*(0.49+0.51*growth)
        let r0=0.116+0.056*hash(296+j)
        let axis=unit(pol(a,0.51+0.31*hash(j),1))
        let pose=Frame(c+Z*z,normal:axis) * .rz(a)
        if j%3==0 {
            crystal(c+Z*(z-0.113),axis,h,r0,j+783,false)
        } else {
            let color=j%11==0 ? pyrite:(j%4==0 ? ink:rim)
            g.brilliant(pose,r0*1.078,color,5,1.27)
        }
    }
    // A wall of violet points at the back gives a sense of enclosure.
    for j in 0..<39 {
        let a=Float(j)*2.39996
        let r=3.81+0.419*hash(j+71)
        let p=pol(a,r,0.44)
        if p.y>0.79 && (p.x > 1.3 || p.x < -2) {
            let h=0.54+0.967*hash(j+55)
            crystal(p,unit(-0.079*p+Z),h,0.32,j+1200,false)
        }
    }
    for j in 0..<129 {
        let k=hash(j+1749)
        let a=Float(j)*2.39996
        let p=V(8*hash(98+j)-4,1.67+2.1*hash(386+j),0.44+2.806*k+0.31*t)
        let f=0.068+0.61*fourth(sinf(a+t*3.3))
        let v=V(0.783,0.283,0.086)*(f*0.53)
        g.sparkle(p+X*(0.11*cosf(t*4.7+a)),0.009+0.061*fourth(hash(j+5824)),v)
    }
    g.dust(267,V(1.589,0.707,0.301),3.88,491,1.571)
}
