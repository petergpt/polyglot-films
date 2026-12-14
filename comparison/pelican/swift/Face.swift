import simd
import Darwin

struct Head {
    let s:Scene, k:Ride
    let origin:V, angle:Float, yaw:Float, startle:Float, blink:Float
    let mouth:Float, smile:Float, glance:Float
    init(_ s:Scene,_ k:Ride) {
        self.s=s; self.k=k
        let t=k.t
        let proud=k.proud
        startle=step(2.927,3.27,t)*step(4.16,3.52,t)
        let rock=0.029*sinf(2*k.crank+1.31)
        let tic=0.031*peak((t-1.07)/0.32)-0.049*peak((t-1.45)/0.39)
        let duck=peak((t-3.073)/0.17)
        let nod=peak((t-4.717)/0.27)-0.47*peak((t-5.105)/0.36)
        angle=rock+tic-0.195*duck+0.125*startle+0.286*proud-0.106*nod
        let x=0.411-0.109*startle+0.056*duck-0.066*proud
        let h=2.609+0.035*k.breath+0.022*cosf(k.crank*2)
        let y=h+0.119*proud-0.116*duck-0.049*nod+0.115*startle
        origin=k.rider(V(x,y,0))
        glance=peak((t-1.31)/0.717)+0.612*peak((t-3.42)/0.36)
        yaw=glance*0.151-0.03*cosf(2.8*t)
        let a=peak((t-0.712)/0.107),b=peak((t-2.293)/0.093)
        let c=peak((t-3.08)/0.114),d=peak((t-4.736)/0.134)
        blink=sat(1.25*(a+b+c+d))
        mouth=0.016+0.008*sin(6.9*t)+0.111*startle+0.027*peak((t-1.267)/0.31)
        smile=0.93-0.65*startle+0.20*proud
    }
    func axis(_ offset:V)->V {
        let p=rotate(offset,angle)
        let q=V(p.x*cosf(yaw)-p.z*sinf(yaw),p.y,p.z*cosf(yaw)+p.x*sinf(yaw))
        let tilt=k.roll*0.45
        return V(q.x,q.y*cosf(tilt)-q.z*sinf(tilt),q.y*sinf(tilt)+q.z*cosf(tilt))
    }
    func point(_ p:V)->V { origin+axis(p) }
    func build() {
        s.surface(42,72,.ivory,true) { u,v in
            let phi=(u-0.5)*pi, r=cosf(phi), h=sinf(phi)
            let cheek=peak((h+0.472)/0.618)
            let x=0.402*r*cosf(v*tau)-0.018*cheek
            let z=0.337*r*sinf(v*tau)*(1+0.071*cheek)
            let tint=mix(snow,rgb(0xffead5),0.266*cheek)
            return (point(V(x,h*0.361,z)),tint)
        }
        for side:Float in [-1,1] {
            for i in 0..<10 {
                let u=Float(i)/9
                let r=V(0.077-0.146*u,-0.074-0.107*u,side*(0.309-0.012*u))
                let tip=V(-0.172-0.127*u,-0.144-0.136*u,side*(0.298-0.091*u))
                let bow=V(-0.003,-0.009,side*0.018)
                s.plume(point(r),point(tip),axis(V(0,-0.26,side)),axis(bow),0.026,snow,96+i,1)
            }
            eye(side)
        }
        crest()
        bill()
    }
    func crest() {
        for i in 0..<19 {
            let u=Float(i)/18, z=(u-0.5)*0.478
            let a=1-sq(2*u-1)
            let height:Float=0.188+0.12*a
            let curl=0.038*sinf(10*k.t+u*4)+0.069*k.air
            let fan=0.032*sinf(8*k.t+u*6)+0.114*k.air+0.018*k.proud
            let root=V(0.095,height-0.05,z*0.73)
            let w=0.317+0.117*a+0.069*signed(i+32)+fan
            let tip=V(-w,height-0.104+0.091*a+curl+0.043*signed(i+9),z*1.15)
            let lift=V(0,0.082+0.033*a,0.153*z)
            let n=V(-0.099,0.8,z*2.1)
            let tint=mix(oyster,rgb(0xffdf9d),0.17*random(i+19))
            s.plume(point(root),point(tip),axis(n),axis(lift),0.052,tint,117+i,1,0.22*signed(i+30))
        }
    }
    func eye(_ side:Float) {
        let c=point(V(0.087,0.075,side*0.286))
        let n=axis(V(0.24,0,0.97077*side))
        let bx=axis(V(0.97077,0,-0.24*side)), by=axis(yAxis)
        let radius:Float=0.122
        let gaze=0.018-0.033*glance-0.008*startle+0.006*sinf(4.3*k.t)
        let gazeY=0.007+0.012*k.proud-0.025*startle+0.006*k.breath
        let browLift=0.013*k.proud+0.031*startle
        func coord(_ u:Float,_ v:Float,_ z:Float=0)->V { c+bx*u+by*v+n*z }
        s.egg(c-n*0.023,bx*0.156,by*0.159,n*0.059,creamSkin,.skin,32)
        s.egg(c,bx*0.137,by*0.14,n*0.064,rgb(0x512f21),.skin,34)
        // One continuous sclera over which moving upper and lower lids glide.
        let whiteEye=rgb(0xffedc9)
        s.egg(c,bx*radius,by*radius,n*0.104,whiteEye,.eye,40)
        func dome(_ u:Float,_ v:Float)->Float {
            0.104*sqrtf(max(0.00001,1-(sq(u)+sq(v))/sq(radius)))
        }
        let irisRadius:Float=0.091+0.006*startle
        s.grid(24,52,.iris) { u,v in
            let a=v*tau, r=irisRadius*u
            let ix=gaze+r*cosf(a), iy=gazeY+r*sinf(a)
            let depth=dome(ix,iy)
            let p=coord(ix,iy,depth+0.002)
            let norm=unit(bx*ix+by*iy+n*(depth*1.36))
            let fire=0.48-0.44*sinf(a)+0.053*sinf(41*a)
            let oc=mix(rgb(0x673821),rgb(0xffb333),fire)
            let dyed=mix(oc,rgb(0x26171c),step(0.847,0.96,u))
            let ink=mix(rgb(0x0e1020),dyed,step(0.67+0.081*startle,0.72+0.081*startle,u))
            return Vertex(p,norm,ink)
        }
        if blink < 0.98 {
            let x1=gaze-0.025, y1=gazeY+0.034
            let x2=gaze+0.032, y2=gazeY-0.023
            s.egg(coord(x1,y1,dome(x1,y1)+0.004),bx*0.018,by*0.019,n*0.008,V(1.35,1.32,1.25),.lamp,16)
            s.ball(coord(x2,y2,dome(x2,y2)+0.003),0.008,V(0.94,0.95,1.09),.lamp,10)
        }
        for top:Float in [-1,1] {
            let open:Float=top>0 ? 1.071+0.133*startle:0.876-0.139*k.proud+0.11*startle
            let gap=mix(top*open,-0.136,blink)
            func lid(_ u:Float,_ v:Float)->V {
                let a=(u-0.5)*pi
                let x=sinf(a), r=cosf(a)
                let b=mix(gap,top*1.57,v)-0.069*x*(1-v)
                return coord(0.129*x,0.132*r*sinf(b),0.119*r*cosf(b)+0.002)
            }
            s.surface(29,16,.skin) { u,v in (lid(u,v),mix(rgb(0x945124),creamSkin,step(0,0.5,v))) }
            s.hose(24,7,.skin) { u in (lid(u,0),0.0017+0.0047*sqrtf(max(0,sinf(u*pi))),rgb(0x45261f)) }
        }
        // The brow feathers pick up on the downbeat and fan on recovery.
        for j in 0..<4 {
            let start=coord(0.095,0.109+0.008*Float(j),-0.005)
            let lift=0.134+browLift+0.017*Float(j)
            let tip=coord(-0.172-0.014*Float(j),lift-0.034,-0.031)
            s.plume(start,tip,n+by*0.53,by*0.038+n*0.021,0.031,snow,344+j,1)
        }
    }
    func bill() {
        let peach=rgb(0xffb62d), mango=rgb(0xffcf48)
        let lip=rgb(0xfc9f14), rose=rgb(0xe34916)
        let wine=rgb(0x6e291e)
        let stretch=0.035*sinf(k.t*9.77+0.54)-0.034*k.jolt+0.066*startle
        let hitTime=max(0,k.t-3.063)
        let recoil=step(0,0.053,hitTime)*expf(-2.807*hitTime)
        func line(_ u:Float)->Float {
            let grin=0.068*smile*peak((u+0.017)/0.231)
            return -0.117-0.191*u-0.052*u*u+grin
        }
        func span(_ u:Float)->Float {
            let narrowing=0.229-0.151*u+0.081*peak(u/0.261)-0.026*peak(u/0.047)
            return narrowing*sqrtf(max(0.002,1-powf(u,13)))
        }
        func middle(_ u:Float)->Float { 0.158+1.425*u }
        func keel(_ u:Float)->Float {
            let amplitude=0.484+stretch+0.135*recoil*sinf(17.64*hitTime-4.11*u)
            let bulge=powf(max(0.0003,sinf(pi*powf(u,0.725))),0.69)
            return amplitude*bulge*(1.04-0.637*u)+0.012
        }
        func lower(_ u:Float)->Float {
            line(u)-0.018-mouth*sinf(u*pi*0.618)-0.015*peak((u-0.3)/0.22)
        }
        // The translucent throat hangs off a pair of flexible orange rails.
        s.surface(62,40,.skin) { u,v in
            let phi=(v-0.5)*pi
            let side=sinf(phi), depth=cosf(phi)
            let fold=1+0.008*sinf(phi*41+u*4)*sin(u*pi)
            let breadth=span(u)*(1+0.53*depth*sin(pi*u))
            let dz=breadth*side*fold
            let dy=lower(u)-keel(u)*depth*fold
            let dx=middle(u)-0.023*depth*peak((u-0.39)/0.28)
            let fade=step(0.08,0.865,depth)
            let base=mix(rgb(0xffae20),rgb(0xf97719),fade)
            let shade=mix(base,rose,0.32*depth+0.19*u)
            let stripe=0.97+0.028*cosf(phi*37+u*4.3)
            return (point(V(dx,dy,dz)),shade*stripe)
        }
        s.surface(37,18,.skin) { u,v in
            let f=2*v-1
            let y=lower(u)+0.005*(1-f*f)
            return (point(V(middle(u),y,span(u)*f)),wine)
        }
        for side:Float in [-1,1] {
            s.surface(58,5,.skin) { u,v in
                let dy=mix(lower(u),line(u),v)
                let inside=span(u)*side*(0.994-0.097*sinf(v*pi)*startle)
                return (point(V(middle(u),dy,inside)),mix(wine,rgb(0x421918),v))
            }
            s.hose(54,10,.beak) { u in
                let dy=lower(u)-0.006
                let r=0.005+0.012*(1-u*u)
                return (point(V(middle(u),dy,side*span(u))),r,lip)
            }
        }
        s.surface(66,37,.beak) { u,v in
            let phi=(v-0.5)*pi
            let ridge=cosf(phi)
            let depth=0.159-0.097*sqrtf(u)+0.139*peak(u/0.212)
            let crown=depth*powf(max(0.0001,ridge),0.58)
            let dy=line(u)+crown+0.019*peak(phi/0.31)*sinf(pi*u)
            let dz=(span(u)+0.01)*sinf(phi)
            let shade=mix(lip,mango,step(-0.02,0.93,ridge))
            return (point(V(middle(u),dy,dz)),mix(shade,rgb(0xff7922),step(0.814,1,u)))
        }
        for side:Float in [-1,1] {
            s.hose(53,8,.beak) { u in
                let height=line(u)+0.013
                return (point(V(middle(u),height,side*(span(u)+0.009))),0.0044+0.009*(1-u),peach)
            }
            let nostril=point(V(0.528,-0.105,side*0.174))
            s.egg(nostril,axis(V(0.045,-0.011,-0.008*side)),axis(yAxis*0.011),axis(zAxis*0.015),rgb(0xb95814),.skin,14)
        }
        let tip=[V(1.461,-0.314,0),V(1.543,-0.322,0),V(1.587,-0.346,0),V(1.588,-0.407,0),V(1.56,-0.448,0)]
        s.hose(20,15,.beak) { u in (point(spline(tip,u)),mix(0.046,0.003,u*u),mix(rgb(0xfd8120),rose,u)) }
    }
}
