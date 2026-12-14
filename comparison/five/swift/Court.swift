import Darwin
import CoreGraphics

// Geometry is in dancer coordinates, in sample units, with Y up and Z
// towards the camera. Larger Z wins the visibility test.
private typealias Point = SIMD3<Double>
private let up=Point(0,1,0),right=Point(1,0,0),front=Point(0,0,1)
@inline(__always) private func scalar(_ a:Point,_ b:Point)->Double { a.x*b.x+a.y*b.y+a.z*b.z }
@inline(__always) private func vector(_ a:Point,_ b:Point)->Point {
    Point(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x)
}
@inline(__always) private func norm(_ a:Point)->Point { a/max(0.0001,sqrt(scalar(a,a))) }
@inline(__always) private func turn(_ p:Point,_ r:Double)->Point {
    let a=cos(r),b=sin(r)
    return Point(a*p.x+b*p.z,p.y,a*p.z-b*p.x)
}
@inline(__always) private func lean(_ p:Point,_ r:Double)->Point {
    let a=cos(r),b=sin(r)
    return Point(a*p.x-b*p.y,a*p.y+b*p.x,p.z)
}

private struct Vertex {
    let x:Double,y:Double,z:Double,rgb:RGB
}
private final class Raster {
    let f:Film,w:Int,h:Int,x0:Int,ny:Int,nx:Int
    let color:UnsafeMutablePointer<UInt32>
    let depth:UnsafeMutablePointer<Float>
    let freq=2
    init(_ out:Film) {
        f=out
        x0=Int(85/out.dx); nx=out.w-2*x0; ny=out.h
        w=nx*freq;h=out.h*freq
        color = .allocate(capacity:w*h);depth = .allocate(capacity:w*h)
    }
    deinit {color.deallocate();depth.deallocate()}
    func reset() {
        depth.initialize(repeating:-100000,count:w*h)
    }
    @inline(__always) func vertex(_ p:Point,_ rgb:RGB)->Vertex {
        let k=2670/(2670-p.z)
        let x=((960+p.x*k)/f.dx-Double(x0))*Double(freq)
        let y=(362+(494-p.y)*k)/f.dy*Double(freq)
        return Vertex(x:x,y:y,z:p.z,rgb:rgb)
    }
    @inline(__always) func triangle(_ a:Vertex,_ b:Vertex,_ c:Vertex) {
        let ax=b.x-a.x,ay=b.y-a.y,bx=c.x-a.x,by=c.y-a.y
        let d=ax*by-ay*bx
        if abs(d)<0.00001 {return}
        let l=max(0,Int(min(a.x,b.x,c.x))),r=min(w-1,Int(max(a.x,b.x,c.x)))
        let top=max(0,Int(min(a.y,b.y,c.y))),bot=min(h-1,Int(max(a.y,b.y,c.y)))
        if r<l || bot<top {return}
        let d0=1/d
        let bz=b.z-a.z,cz=c.z-a.z,bc=b.rgb-a.rgb,cc=c.rgb-a.rgb
        let xb=by*d0,xc = -ay*d0
        for y in top...bot {
            let px=Double(l)+0.5-a.x,py=Double(y)+0.5-a.y
            var u=(px*by-py*bx)*d0, v=(py*ax-px*ay)*d0
            let start=y*w
            for x in l...r {
                if u >= -1e-7 && v >= -1e-7 && u+v <= 1.0000001 {
                    let z=Float(a.z+bz*u+cz*v),index=start+x
                    if z>depth[index] {
                        depth[index]=z
                        color[index]=pack(a.rgb+bc*u+cc*v)
                    }
                }
                u+=xb;v+=xc
            }
        }
    }
    func bridge(_ a:[Vertex],_ b:[Vertex]) {
        for k in 1..<a.count {
            triangle(a[k-1],a[k],b[k])
            triangle(a[k-1],b[k],b[k-1])
        }
    }
    // Two by two coverage, composited over the moving water and courtyard.
    func composite() {
        for y in 0..<ny {
            for x in 0..<nx {
                let i=2*y*w+2*x
                if depth[i] < -10000 && depth[i+1] < -10000 && depth[i+w] < -10000 && depth[i+w+1] < -10000 {continue}
                let k=y*f.w+x+x0, base=f.pixels[k]
                let a=depth[i] < -10000 ? base:color[i]
                let b=depth[i+1] < -10000 ? base:color[i+1]
                let d=depth[i+w] < -10000 ? base:color[i+w]
                let e=depth[i+w+1] < -10000 ? base:color[i+w+1]
                f.pixels[k]=pack((unpack(a)+unpack(b)+unpack(d)+unpack(e))*0.25)
            }
        }
    }
}

final class Scene {
    let f:Film,c:Canvas,bg:Film,painter:Canvas
    private let r:Raster
    let saffron=RGB(255,186,68),porcelain=RGB(255,237,198),skin=RGB(214,125,79)
    let umber=RGB(78,31,22),dark=RGB(29,13,20),ruby=RGB(162,7,26)
    private let sun=norm(Point(0.73,0.89,0.39)),half=norm(Point(0.73,0.89,1.39))
    var t=0.0, yaw=0.0, chest=0.0, gaze=0.0, speed=0.0, lift=0.0, open=0.0
    private var origin=Point.zero, crown=Point.zero
    var breath=0.0, attitude=0.0
    init(_ out:Film){
        f=out;c=Canvas(out);bg=Film(f.w,f.h);painter=Canvas(bg);r=Raster(f)
        courtyard()
    }
    func turnAngle(_ time:Double)->Double {
        let u=clamp((time-1.5)/3)
        let k=0.12
        let s=u<k ? 0.5*u*u/k : (u>1-k ? 1-k-0.5*sq(1-u)/k:u-0.5*k)
        return 2*tau*s/(1-k)
    }
    private func project(_ p:Point)->V {
        let s=2670/(2670-p.z)
        return V(960+p.x*s,362+(494-p.y)*s)
    }
    private func location(_ x:Double,_ y:Double,_ z:Double)->Point {
        origin+turn(Point(x,y,z),chest)+Point((y-448)*attitude,breath,speed*3)
    }
    private func position(_ time:Double) {
        t=time; yaw=turnAngle(t)
        speed=smooth(1.46,1.98,t)*smooth(4.53,4.05,t)
        lift=smooth(0.08,1.55,t)
        open=smooth(4.28,5.62,t)
        chest=yaw+0.15*sin(2.6*t)*smooth(1.55,1.13,t)+0.09*sin(yaw)*speed
        gaze=yaw-0.86*sin(yaw)+0.36*sin(2.44*t)*smooth(1.85,1.25,t)-0.28*smooth(4.27,4.82,t)*(1-open)
        attitude=0.081*cos(t*2.04)*smooth(1.94,1.17,t)+0.028*speed*sin(yaw+0.4)-0.046*open
        breath=4.2*sin(t*3.75)+10*speed+5*sin(yaw*2)*speed
        let shift=24*(1-speed)+9*cos(yaw-0.1)
        origin=Point(shift-12+7*sin(t*2.31),0,-7)
        crown=location(0,653,2)
    }
    private func lit(_ albedo:RGB,_ normal:Point,_ ambient:Double=1,_ gloss:Double=0.12)->RGB {
        let facing=scalar(normal,sun), glint=max(0,scalar(normal,half))
        let diffuse=0.58+0.57*clamp(0.17+facing)
        let rim=sq(sq(1-abs(normal.z)))*max(0,normal.x+0.28)
        let spec=gloss*sq(sq(sq(sq(glint))))+0.26*rim
        let bounce=RGB(22,8,11)*smooth(0.1,-0.92,facing)
        return albedo*ambient*diffuse+bounce+RGB(255,217,147)*(spec*ambient)
    }
    private func tube(_ points:[Point],_ radii:[Double],_ tint:RGB,_ n:Int=16,_ gloss:Double=0.1) {
        var previous=[Vertex]()
        let mainAxis=norm(points.last!-points[0])
        let ref=abs(mainAxis.z)>0.91 ? right:front
        for j in 0..<points.count {
            let d=norm(points[min(points.count-1,j+1)]-points[max(0,j-1)])
            let a=norm(vector(d,ref)),b=vector(a,d)
            var ring=[Vertex]()
            for k in 0...n {
                let theta=Double(k)*tau/Double(n)
                let normal=a*cos(theta)+b*sin(theta)
                let p=points[j]+normal*radii[j]
                ring.append(r.vertex(p,lit(tint,normal,1,gloss)))
            }
            if j>0 {r.bridge(previous,ring)}
            previous=ring
        }
    }
    private func ball(_ center:Point,_ scale:Point,_ angle:Double,_ tint:RGB,_ n:Int=24,_ gloss:Double=0.09) {
        var previous=[Vertex]()
        for i in 0...(n/2) {
            let a=pi*(Double(i)/Double(n/2)-0.5)
            var ring=[Vertex]()
            for j in 0...n {
                let b=tau*Double(j)/Double(n)
                let normal=Point(cos(a)*sin(b),sin(a),cos(a)*cos(b))
                let p=center+turn(normal*scale,angle)
                let surface=turn(norm(normal/scale),angle)
                ring.append(r.vertex(p,lit(tint,surface,1,gloss)))
            }
            if i>0 {r.bridge(previous,ring)}
            previous=ring
        }
    }
    private func leg(_ side:Double) {
        let fixed=side<0
        let start=origin+turn(Point(side*35,360+breath,0),yaw)
        let angle=yaw+side*(fixed ? 0.49:0.92)
        let drawUp=smooth(1.32,1.92,t)*smooth(4.73,4.02,t)
        let flex=fixed ? 0.0:drawUp
        let toe=fixed ? Point(-12,4,3):turn(Point(104-25*flex,4+90*flex,31-118*flex),yaw)
        let ankle=toe+turn(Point(0,32+18*speed+9*flex,-43+23*speed+13*flex),angle)
        let mid=mix(start,ankle,0.52)
        let knee=mid+turn(Point(13*side+54*flex,5*flex,19+105*flex),yaw)
        let calf=mix(knee,ankle,0.34)
        let tone=RGB(171,91,59)
        tube([start,mix(start,knee,0.44),mix(start,knee,0.87),knee,calf,mix(knee,ankle,0.73),ankle],
             [35,31,21,19.3,21,12,9.3],tone,25)
        ball(knee,Point(18.5,18.2,20),yaw,tone,21)
        let heel=ankle+turn(Point(0,-12,-4),angle)
        let shoe=RGB(110,7,28)
        tube([ankle,mix(ankle,toe,0.45),toe],[10,12,12],tone,18)
        tube([heel,mix(heel,toe,0.56),toe],[13,12.7,13],shoe,20,0.21)
        ball(toe+Point(0,3,0),Point(13,8,18),angle,shoe,22)
        ball(heel,Point(13,13,14),angle,shoe,22)
        let strap=mix(ankle,toe,0.71)
        tube([strap,strap+norm(toe-ankle)*6],[13.5,13.5],shoe,21)
        tube([strap,strap+norm(toe-ankle)*2],[13.68,13.68],saffron,21)
        let lift=19-13*speed
        tube([heel,heel-Point(0,lift,0)],[6,3.9],dark,12)
        tube([ankle,ankle+Point(0,5,0)],[11,11],saffron,18,0.48)
    }
    private func torso() {
        // Elliptical cross-sections through waist, rib cage, collar and neck.
        let levels:[(Double,Double,Double)]=[(349,66,44),(388,62,43),(428,49,34),(446,46,32),(471,51,37),(489,57,42),(511,65,48),(532,68,46),(548,74,37),(559,82,32),(568,77,29),(575,48,25),(585,26,22),(599,21,20),(634,23,21)]
        var last=[Vertex]()
        for j in 0...182 {
            let y=349+285*Double(j)/182
            var k=0
            while k<levels.count-2 && levels[k+1].0<y {k+=1}
            let a=levels[k],b=levels[k+1],q=(y-a.0)/(b.0-a.0)
            let width=mix(a.1,b.1,q), depth=mix(a.2,b.2,q)
            var ring=[Vertex]()
            for i in 0...112 {
                let phi=Double(i)*tau/112
                let co=cos(phi),si=sin(phi)
                let cut=514+max(0,co)*(10+21*exp(-sq((abs(si)-0.54)/0.33)))+8*abs(si)
                let p=location(si*width,y,co*depth+3*smooth(0,1,co))
                let n=turn(norm(Point(si,0.07+0.35*smooth(562,575,y)-0.19*smooth(575,590,y),co)),chest)
                let level=y-cut
                var tone=skin
                var gloss=0.11
                if level<0 {
                    let seam=pow(0.5+0.5*cos(phi*14),10)
                    tone=mix(RGB(148,4,25),RGB(206,18,31),0.45+0.29*cos(phi*6))
                    tone+=RGB(37,12,7)*seam
                }
                if (level > -5.1 && level<0) || (y>430 && y<437) || (y>450 && y<455) {
                    tone=saffron;gloss=0.54
                }
                if y>=437 && y<=450 {tone=RGB(86,3,19)}
                let shade=0.72+0.28*smooth(598,550,y)
                let ambient=shade
                ring.append(r.vertex(p,lit(tone,n,ambient,gloss)))
            }
            if j>0 {r.bridge(last,ring)}
            last=ring
        }
        for j in -5...5 {
            let p=location(7.7*Double(j),443,35*sqrt(max(0,1-sq(7.7*Double(j)/48))))
            ball(p,Point(2.6,2.6,2.6),chest,saffron,9,0.6)
        }
        for j in -28...28 {
            let a=Double(j)/28
            let px=a*27,py=548+26*abs(a)
            let p=location(px,py,42-16*sq(a))
            ball(p,Point(1.49,1.49,1.49),chest,saffron,8,0.56)
        }
        ball(location(0,546,44),Point(5,8,4),chest,saffron,17,0.63)
        ball(location(0,546,47),Point(2.8,4.8,1.65),chest,ruby,15,0.56)
    }
    private func arm(_ side:Double) {
        let sign=side<0
        let shoulder=location(73*side,556,0)
        let time=t-(sign ? 0.0:0.18)
        let upward=smooth(0.05,1.34,time)
        let relax=smooth(4.19,5.45,time)
        let beat=sin(t*2.4+side*0.63)*speed
        var a=mix(0.49,sign ? 2.51:2.09,upward)
        a=mix(a,sign ? 1.27:1.11,relax)+0.21*beat
        var b=mix(0.76,sign ? 3.67:2.63,upward)
        b=mix(b,sign ? 1.97:1.83,relax)+0.37*beat
        let accent=0.5*(1-cos(0.5*yaw))*speed
        a -= sign ? 0.26*accent:1.02*accent
        b -= sign ? -0.18*accent:0.72*accent
        let range=0.27*speed+0.12
        let first=turn(norm(Point(side*sin(a),-cos(a),range)),chest)
        let second=turn(norm(Point(side*sin(b),-cos(b),0.14+0.18*speed+0.13*relax)),chest)
        let elbow=shoulder+first*121
        let wrist=elbow+second*105
        ball(shoulder,Point(20,19,20),chest,skin)
        tube([shoulder,mix(shoulder,elbow,0.31),mix(shoulder,elbow,0.81),elbow],[18,17.7,13.2,12.6],skin,24)
        ball(elbow,Point(12.6,12.6,12.6),chest,skin,20)
        tube([elbow,mix(elbow,wrist,0.29),mix(elbow,wrist,0.79),wrist],[12.2,13.1,9.2,7.65],skin,22)
        for j in 0..<3 {
            let p=wrist-second*(6+4*Double(j))
            tube([p,p+second*2.8],[9.4,9.6],saffron,23,0.51)
        }
        // Two gathered, gold-tipped sleeves attached to the rotating humeri.
        let outer=norm(vector(first,turn(front,chest))), normal=vector(outer,first)
        for tier in 0...1 {
            var previous=[Vertex]()
            for j in 0...8 {
                let u=Double(j)/8, s=Double(tier)
                var ring=[Vertex]()
                for i in 0...64 {
                    let theta=Double(i)*tau/64
                    let outward=cos(theta)*outer+sin(theta)*normal
                    let wave=sin(theta*8+s*3+0.67*t)
                    let p=shoulder+first*(7+13*s+17*u+3.1*u*wave)+outward*(19+u*(8+3.8*wave))
                    let shade=lit(j==8 ? saffron:ruby,norm(outward-first*0.27),0.91+0.19*wave)
                    ring.append(r.vertex(p,shade))
                }
                if j>0 {r.bridge(previous,ring)}
                previous=ring
            }
        }
        let wristTurn=0.39*sin(3.5*t+0.8*side)
        let fingers=mix(b+wristTurn+0.24*upward,sign ? 1.87:1.96,open)
        let hand=turn(norm(Point(side*sin(fingers),-cos(fingers),0.19)),chest)
        let spread=turn(norm(Point(side*cos(fingers),sin(fingers),0)),chest)
        let knuckle=wrist+hand*24
        let mid=wrist+hand*12
        tube([wrist,mid,knuckle],[7.7,10,8.1],skin,16)
        for i in 0...3 {
            let q=Double(i)-1.5
            let anchor=knuckle+spread*(4.64*q)
            let fan=mix(0.084,0.25,open)+0.04*speed
            let forward=norm(hand+spread*(q*fan))
            let tip=anchor+forward*[20,27,24,19][i]+spread*(open*3)
            let bend=turn(front,chest)*(3.8-2.3*open)
            tube([anchor-hand*7,anchor,mix(anchor,tip,0.55)+bend,tip],[2.66,2.6,2.04,1.25],skin,11)
            ball(tip,Point(1.32,1.32,1.32),chest,ruby,8)
        }
        tube([mid,mid+spread*12+hand*2,mid+spread*(14+5*open)+hand*12],[4.6,3.6,2.1],skin,12)
    }
    private func face() {
        let tilt=0.07*cos(2*t)-0.08*open
        func head(_ local:Point)->Point { crown+turn(lean(local,tilt),gaze) }
        let hair=RGB(31,15,19)
        let levels:[(Double,Double,Double,Double)]=[(-51,1,2,13),(-47,13,21,13),(-40,22,29,9),(-27,30,34,6),(-9,35,38,4),(9,36,39,2),(24,37,40,1),(38,34,36,-2),(51,26,29,-4),(59,12,14,-6),(62,1,1,-6)]
        var previous=[Vertex]()
        let blink=1-0.91*max(exp(-sq((t-0.72)/0.045)),exp(-sq((t-4.63)/0.047)))
        for k in 0...172 {
            let y=113*Double(k)/172-51
            var j=0
            while j<levels.count-2 && y>levels[j+1].0 {j+=1}
            let a=levels[j],b=levels[j+1]
            let u=(y-a.0)/(b.0-a.0)
            let width=mix(a.1,b.1,u),depth=mix(a.2,b.2,u),oz=mix(a.3,b.3,u)
            var ring=[Vertex]()
            for i in 0...258 {
                let angle=Double(i)*tau/258,s=sin(angle),d=cos(angle)
                let x=width*s, ax=abs(x)
                let hairline=28-24*pow(abs(s),3)+7*s+4*exp(-sq((s+0.37)/0.28))
                let sideburn=abs(s)>0.94 && y > -20
                let scalp = y>hairline || (d<0.08 && y > -38+19*abs(s)) || sideburn
                let forward=smooth(0,0.49,d)
                let bridge=7.5*exp(-sq(x/4.5)-sq((y+9)/11))
                let tip=6.1*exp(-sq(x/6.3)-sq((y+15)/3.5))
                let socket=exp(-sq((ax-13)/9.5)-sq((y-2)/6.4))
                let extra=forward*(bridge+tip-socket*2.3)
                var p=Point(x,y,oz+d*depth+extra)
                var base=RGB(238,155,102)
                var gloss=0.062
                let cheek=exp(-sq((ax-19)/10)-sq((y+14)/9))
                base=mix(base,RGB(209,72,56),cheek*0.48)
                base*=1-0.17*socket*forward
                if scalp {
                    let wave=sin(51*angle+0.081*y+sin(3*angle))
                    base=hair+RGB(15,8,5)*(0.67*wave+0.29*cos(angle*19))
                    p+=Point(s,0.32,d)*(3+wave*0.49)
                    gloss=0.18
                } else if d>0.28 {
                    let side=x>0 ? 1.0:-1.0
                    let ex=(ax-13.3)/8.8
                    let middle=0.02+1.25*ex-0.55*side
                    let aperture=blink*2.78*max(0,1-ex*ex)
                    let eyelash=middle+aperture
                    if abs(ex)<1 && abs(y-middle)<aperture {
                        let pupil=abs(ax-12.8-1.02*sin(gaze))
                        base=pupil>3.05 ? RGB(255,235,200):RGB(44,18,19)
                        if pupil<1.94 {base=RGB(25,10,14)}
                        if abs(y-middle-0.7)<0.72 && abs(ax-11.4)<0.92 {base=RGB(255,250,229)}
                    }
                    if ex > -0.93 && ex < 1.32 && abs(y-eyelash)<1.13 {base=dark}
                    if abs(ex)<0.95 && abs(y-middle+aperture)<0.63 {base=umber}
                    let browY=10.8+2*exp(-sq((ex-0.39)*1.43))-0.96*sq(ex)
                    if abs(ex)<1.16 && abs(y-browY)<1.92-0.54*abs(ex) {base=RGB(61,21,20)}
                    if abs(x+0.93)<1 && y < -3 && y > -13 {base=RGB(255,194,142)}
                    if sq((ax-3.55)/1.92)+sq((y+16.8)/0.98)<1 {base=RGB(119,54,34)}
                    let lipX=x/11.6
                    let lipY=y+27.2-2.32*lipX*lipX
                    if abs(lipX)<1 {
                        let arch=1-lipX*lipX
                        if lipY > -3.4*arch && lipY<(1.8+1.42*exp(-sq((ax-3.6)/2.45)))*arch {
                            base=lipY>0 ? RGB(161,12,31):RGB(214,34,48)
                            if abs(lipY)<0.68 {base=RGB(88,7,22)}
                        }
                    }
                }
                let n=turn(lean(norm(Point(s+extra*x*0.011,0.017*y,d)),tilt),gaze)
                ring.append(r.vertex(head(p),lit(base,n,1,gloss)))
            }
            if k>0 {r.bridge(previous,ring)}
            previous=ring
        }
        let bun=head(Point(0,21,-43))
        ball(bun,Point(35,34,29),gaze,hair,35,0.21)
        for i in 0..<16 {
            let a=Double(i)*tau/16
            let p=bun+turn(Point(23*sin(a),20*cos(a),-13),gaze)
            ball(p,Point(12,11,11),gaze,hair+RGB(6,2,1)*cos(4*a),13)
        }
        for side in [-1.0,1.0] {
            let ear=head(Point(side*34,-8,1))
            ball(ear,Point(6.5,12,5.4),gaze,skin,15)
            ball(ear+up*(-7),Point(4.2,4.2,4.2),gaze,porcelain,12,0.55)
            var loop=[Point]()
            for i in 0...20 {
                let a=Double(i)*tau/20
                let z=7*sin(a)
                let pendant=Point(4*side*sin(a),10*cos(a)-18,z)
                loop.append(ear+turn(pendant,gaze+speed*0.73)-right*(3*sin(t*9)*speed))
            }
            tube(loop,Array(repeating:1.29,count:loop.count),saffron,7,0.51)
        }
        let rose=head(Point(-35,17,-8))
        for k in 0..<18 {
            let a=Double(k)*2.4, d=3.45*sqrt(Double(k))
            let p=rose+turn(Point(-13+0.62*d,d*sin(a),d*cos(a)),gaze)
            ball(p,Point(7.5,5.8,6.8),gaze+a,mix(RGB(123,4,29),RGB(239,31,42),Double(k)/18),12)
        }
    }

    // Five interacting surfaces. A broad base supports successive rows
    // of gathered cloth, each delayed by its distance from the waist.
    private func pointOnSkirt(_ a:Double,_ s:Double,_ u:Double,_ tier:Int)->Point {
        let index=Double(tier)
        let lag=0.04+0.16*s+0.012*cos(2*a)
        let local=t-lag
        let flare=smooth(1.52,2.14,local)*smooth(5.38,4.35,local)
        let time=max(0,local-4.31)
        let settling=exp(-time*3.2)*sin(9*time)
        let angle=turnAngle(local)+a+0.028*sin(a*5+local*3)*s+0.29*settling*s
        let acceleration=flare*(1+0.035*cos(6.63*local+0.3))
        let lift=0.48+0.52*sin(3*a+local*2.31)
        let mainFold=sin(11*a+2.64*s+0.16*sin(4*t)+0.3*cos(a*4))
        let fold=sin(22*a+0.82*mainFold-0.33*cos(2.9*t)+1.22*s)
        let hem=sin(27*a+2.2*s+index*1.23+0.56*mainFold)
        let micro=sin(47*a+index*2.41-1.36*s+0.39*fold)
        let periphery=0.83+0.17*sin(2*a+0.93*t)
        let bias=s*s*(17*mainFold+8*fold)
        let width=mix(52+137*pow(s,1.35),51+391*s,acceleration)
        let ripple=(29*sin(3*a+local*2.8)+13*mainFold+6*fold)
        var radial=width+bias+9*flare*lift*s+13*settling*s
        var height=430-363*s+breath
        height+=s*(flare*(192+17*lift)+9*mainFold+7*fold+2*micro)
        height+=s*s*(periphery*flare*ripple+14*settling)
        if tier>0 {
            let curve=u*u, ruche=1.3+0.36*hem+0.24*micro
            radial+=(8+21*curve*ruche)*(1-0.52*flare)
            height+=flare*(15-4.8*curve*ruche)+2
            radial+=6*u*hem+4*u*micro
            height+=u*(6*hem+2*micro)+11*sin(u*pi)
        }
        let p=Point(sin(angle)*radial,max(9,height),cos(angle)*radial*mix(0.81,0.98,s))
        return origin+p
    }
    private func skirt() {
        let intervals:[(Double,Double)]=[(0.0,1.0),(0.045,0.34),(0.232,0.53),(0.43,0.70),(0.602,0.862),(0.774,1.018)]
        let n=468
        for k in 0..<intervals.count {
            let m=k==0 ? 41:34
            let (a,b)=intervals[k]
            var mesh=[Point](),last=[Vertex]()
            mesh.reserveCapacity(n*(m+1))
            for j in 0...m {
                let u=Double(j)/Double(m)
                for i in 0..<n {mesh.append(pointOnSkirt(tau*Double(i)/Double(n),mix(a,b,u),u,k))}
            }
            for j in 0...m {
                let u=Double(j)/Double(m)
                var row=[Vertex]()
                row.reserveCapacity(n+1)
                for i in 0...n {
                    let idx=i%n
                    let p=mesh[j*n+idx],angle=tau*Double(i)/Double(n)
                    let tangent=mesh[j*n+(idx+1)%n]-mesh[j*n+(idx+n-1)%n]
                    let across=mesh[min(m,j+1)*n+idx]-mesh[max(0,j-1)*n+idx]
                    var normal=norm(vector(across,tangent))
                    if scalar(normal,Point(-p.x,494-p.y,2670-p.z))<0 {normal = -normal}
                    let thread=0.91+0.12*sin(22*angle+1.83*u)
                    let gleam=clamp(scalar(normal,sun))
                    let fold=0.35+0.49*smooth(0.15,0.76,u)+0.27*gleam
                    let shadow=k==0 ? 0.6:fold
                    var red=mix(RGB(127,0,23),RGB(190,8,36),thread*0.59+0.32*gleam)
                    var gloss=0.092
                    if k>0 {
                        let braid=0.797+0.049*sin(angle*31.0)
                        let thread=1-smooth(0.009,0.028,abs(u-braid))
                        red=mix(red,RGB(251,161,58),0.51*thread)
                    }
                    if k>0 && (j>=m-1 || j==m-5) {
                        red=(j==m-5 ? RGB(172,55,19):RGB(255,192,81))
                        gloss=0.46
                    }
                    let tint=lit(red,normal,thread*shadow,gloss)
                    row.append(r.vertex(p,tint))
                }
                if j>0 {r.bridge(last,row)}
                last=row
            }
        }
    }
    private func petals(){
        for i in 0..<136 {
            let u=h(i+998),v=h(i+815),z=h(i+51)
            let launch=1.49+1.75*u
            let end=5.02+0.93*h(i+616)
            let life=clamp((t-launch)/(end-launch))
            let height=sin(pi*life)
            let radius=219+439*v+154*life*(z-0.33)
            let a=tau*z+(2.71+8.21*u)*life*(1.34-0.34*life)
            let y=4+(245+579*h(i+612))*height+34*sin(12*life+2.9*z)*height
            let near=radius*sin(a), depth=0.79*radius*cos(a)
            let drift=smooth(175,85,abs(near))*smooth(0,74,depth)*max(0,y-492)
            let point=Point(near,y-drift,depth)
            let vec=norm(Point(cos(a),height*sin(8*life+a),sin(a)))
            let third=norm(vector(vec,up))
            let angle=height*(13*life+2*pi*u)
            let lateral=cos(angle)*third+sin(angle)*up
            let normal=norm(vector(vec,lateral))
            let size=5+8*h(i+234)
            let tint=mix(RGB(162,8,30),RGB(255,63,72),h(i+393))
            var last=[Vertex]()
            for k in 0...6 {
                let s=Double(k)/6
                let span=sin(pi*s)*(0.85+0.59*s)
                var row=[Vertex]()
                for q in -2...2 {
                    let side=Double(q)*0.5
                    let shape=(2*s-1)*vec+0.82*span*side*lateral+normal*(0.24*sq(side)*span-0.27*s*s)
                    let p=point+size*shape
                    let col=lit(tint,norm(normal+vec*0.62*s),0.7+0.53*s)
                    row.append(r.vertex(p,col))
                }
                if k>0 {r.bridge(last,row)}
                last=row
            }
        }
    }

    // A standing view through both arcades of a Moorish patio.
    let sunStone=RGB(253,223,166), shadowStone=RGB(135,80,59),blush=RGB(204,103,68)
    let stone=RGB(230,164,104), glazed=RGB(21,98,101)
    func garland(_ x:Double,_ y:Double,_ width:Double,_ height:Double,_ count:Int,_ seed:Int) {
        let b=painter
        for i in 0..<count {
            let n=seed+67*i
            let angle=tau*h(n+38), r=sqrt(h(n+241))
            let p=V(x+width*r*cos(angle),y+height*r*sin(angle))
            let sz=2.5+7.7*h(n+492)
            let facing=polar(angle+2.51*h(n+71))
            let col=mix(RGB(26,71,55),RGB(111,152,71),h(n+565))
            b.poly([p-sz*facing,p+sz*0.55*perp(facing),p+sz*facing,p-0.62*sz*perp(facing)],col)
            if h(n+71)>0.79 {
                let tint=mix(RGB(139,19,38),RGB(238,74,68),h(n+425))
                b.ellipse(p,sz*0.73,sz*0.75,tint)
                b.ellipse(p+V(2,-2),sz*0.38,sz*0.32,RGB(255,158,112),0.69)
            }
        }
    }
    func colonnade(_ foot:V,_ cap:V,_ width:Double,_ shade:Double) {
        let b=painter
        let k=width,top=cap.y,bottom=foot.y,x=cap.x
        let points=[V(x-0.43*k,top),V(x+0.43*k,top),V(x+0.53*k,bottom),V(x-0.53*k,bottom)]
        let hues=[RGB(91,51,43),RGB(165,98,72),RGB(222,165,107),sunStone,porcelain,RGB(194,131,81)]
        b.gradient(V(x-0.5*k,0),V(x+0.5*k,0),hues.map{$0*shade},1,points)
        b.g.saveGState();b.path(points);b.g.clip()
        for i in 0..<8 {
            let q=Double(i)/8-0.5
            let edge=V(x+q*k*0.86,top)
            b.line([edge,V(x+q*k*1.06,bottom)],shadowStone,max(0.51,k*0.012),0.28)
        }
        for i in 0..<14 {
            let n=i+Int(x)*500
            let y=mix(top,bottom,h(n+87)),rise=k*(0.3-h(n+78))
            let pts=spline([V(x-k,y),V(x-0.19*k,y+rise),V(x+0.11*k,y+0.67*rise),V(x+k,y+0.13*k)])
            b.line(pts,porcelain,k*0.013,0.29)
        }
        b.g.restoreGState()
        for j in 0..<8 {
            let w=k*[1.62,1.55,1.49,1.39,1.24,1.11,1.04,1.02][j]
            let y=top+Double(j)*k*0.081
            let tint=j%2==0 ? shadowStone:sunStone
            b.rect(x-w/2,y,w,k*0.082,tint*shade)
            b.rect(x-w/2,y,0.25*w,k*0.086,umber,0.41)
        }
        for j in 0..<6 {
            let q=Double(j)/5-0.5
            let p=V(x+q*1.29*k,top+0.29*k)
            b.ellipse(p,0.096*k,0.12*k,shadowStone)
            b.line([p+V(-0.07,-0.045)*k,p+V(0,0.097)*k,p+V(0.07,-0.045)*k],sunStone*shade,k*0.035)
        }
        for j in 0..<6 {
            let w=(1.12+0.11*Double(j))*k,y=bottom-(0.77-0.124*Double(j))*k
            b.rect(x-w/2,y,w,0.144*k,j%2==0 ? stone*shade:shadowStone*shade)
            b.rect(x-w/2,y,w,0.034*k,sunStone*shade)
        }
    }
    func arch(_ left:V,_ right:V,_ rise:Double,_ width:Double,_ shade:Double,_ count:Int) {
        let b=painter
        let axis=unit(right-left)
        func arc(_ u:Double,_ w:Double)->V {
            let a=pi*u
            let q=(1-cos(a))*0.5
            return mix(left,right,q) - axis*(w*cos(a)) - V(0,(rise+w)*sin(a))
        }
        func band(_ a:Double,_ z:Double)->[V] {
            (0...78).map {arc(a+(1-a)*Double($0)/78,z)}
        }
        let outline=band(0,0)
        let cut=[V(left.x,-440),V(right.x,-440)]+outline.reversed()
        b.gradient(V(0,-100),V(0,(left.y+right.y)*0.5),[sunStone*shade,stone*shade,shadowStone*shade],1,cut)
        let underside=outline+outline.reversed().map{$0+V(0,width*0.311)}
        b.poly(underside,RGB(113,62,47)*shade,0.9)
        for j in 0..<count {
            let u=Double(j)/Double(count),step=1/Double(count)
            var wedge=[V]()
            for m in 0...5 {wedge.append(arc(u+step*Double(m)/5,-1.1))}
            for m in (0...5).reversed() {wedge.append(arc(u+step*Double(m)/5,width))}
            let ca=j%2==0 ? RGB(153,55,35):RGB(255,221,168)
            let cb=j%2==0 ? RGB(181,72,40):RGB(255,237,195)
            b.gradient(arc(u,0),arc(u,width),[ca*shade,cb*shade],1,wedge)
            b.line([arc(u,0),arc(u,width)],umber,width*0.018,0.44)
        }
        for (j,a) in [0.0,0.042,0.98,1.06,1.15,1.23,1.40].enumerated() {
            b.line(band(0,width*a),[shadowStone,sunStone,shadowStone,porcelain,stone,shadowStone,porcelain][j]*shade,width*(j==6 ? 0.17:0.054))
        }
        for j in 0..<(count*2) {
            let p=arc((Double(j)+0.5)/Double(count*2),width*1.31)
            b.ellipse(p,width*0.051,width*0.051,umber,0.44)
        }
    }
    func pot(_ p:V,_ scale:Double) {
        let b=painter
        let shape=[V(-24,0),V(-34,-21),V(-37,-57),V(-46,-70),V(46,-70),V(37,-57),V(34,-21),V(24,0)].map{ p+$0*scale }
        b.gradient(p-V(35*scale,0),p+V(35*scale,0),[RGB(71,30,26),RGB(151,59,33),RGB(232,128,60),RGB(121,59,41)],1,shape)
        b.ellipse(p-V(0,70*scale),46*scale,9*scale,umber)
        b.line([p+V(-43,-63)*scale,p+V(43,-63)*scale],sunStone,4*scale)
        garland(p.x,p.y-97*scale,67*scale,47*scale,279,Int(p.x)*7)
        garland(p.x,p.y-140*scale,39*scale,35*scale,142,Int(p.x)*46)
    }
    func lantern(_ p:V,_ scale:Double) {
        let b=painter, brass=RGB(123,69,31)
        func point(_ x:Double,_ y:Double)->V {p+V(x,y)*scale}
        b.line([point(0,-159),point(0,-38)],brass,1.8*scale)
        let arch=[point(-19,-15),point(0,-44),point(19,-15),point(15,22),point(0,40),point(-15,22)]
        b.gradient(point(-19,0),point(17,0),[RGB(109,43,31),RGB(248,169,61),porcelain,RGB(132,54,32)],1,arch)
        b.line(arch+[arch[0]],brass,3.4*scale)
        for j in 0...4 {
            let v=Double(j)-2
            b.line([point(0,-42),point(v*9,-15),point(v*7,21),point(0,40)],brass,1.5*scale)
        }
        for k in [-17.0,-12,14,21] {b.line([point(-18,k),point(18,k)],brass,1.68*scale)}
        b.ellipse(point(0,42),4*scale,7*scale,saffron)
        b.halo(p,74*scale,RGB(255,183,77),0.49)
    }
    func courtyard() {
        let b=painter
        b.gradient(V(0,65),V(0,667),[RGB(102,185,185),RGB(202,227,193),RGB(246,226,167)])
        for i in 0..<33 {
            let x=Double(i)*62, y=350+47*sin(Double(i)*0.64)
            let hgt=127+80*h(i*515)
            b.rect(x,y,127,hgt,RGB(242,193,124))
            b.rect(x+81,y,43,hgt,RGB(188,120,74))
            for j in 0..<5 {b.rect(x+Double(j)*23,y-12,13,17,RGB(230,185,115))}
        }
        // A second cloister, distant cypresses and the sunlit garden beyond.
        for i in 0..<14 {
            let x=142*Double(i)+35, y=382+71*sin(0.64*Double(i)),sy=92+126*h(i+71)
            b.ellipse(V(x,y),24,sy,RGB(46,100,75))
            for k in 0..<234 {
                let v=2*h(k+i*569+1)-1
                let x0=x+25*sqrt(1-v*v)*(h(i*667+k+63)-0.5)*2
                let y0=y+sy*v
                b.ellipse(V(x0,y0),5,9,mix(RGB(40,94,64),RGB(150,164,75),h(i*571+k+138)),0.84)
            }
        }
        for i in 0..<13 {
            let x=Double(i)*159-74
            arch(V(x,448),V(x+159,448),129,21,1.03,15)
            colonnade(V(x,568),V(x,447),19,1.04)
        }
        b.rect(0,485,1920,137,RGB(46,96,79),0.32)
        for i in 0..<42 {garland(48*Double(i),504,43,23,86,948+i*35)}
        b.gradient(V(0,28),V(0,579),[RGB(109,183,192),RGB(250,230,174)],0.37,[V(0,0),V(1920,0),V(1920,571),V(0,571)])
        // Large horseshoe opening behind the dancer.
        arch(V(643,353),V(1277,353),297,64,0.99,29)
        b.rect(0,529,1920,51,glazed)
        for j in 0..<99 {
            let x=Double(j)*20
            let p=V(x,553)
            b.poly([p-V(11,0),p-V(0,17),p+V(11,0),p+V(0,17)],j%2==0 ? porcelain:stone,0.89)
            b.ellipse(p,6,6,glazed)
        }
        for j in 0..<4 { b.rect(0,527+Double(j)*13,1920,2,porcelain) }
        b.rect(0,576,1920,6,shadowStone)
        b.rect(0,582,1920,8,sunStone)
        for y in 0..<f.h {
            let py=(Double(y)+0.5)*f.dy
            if py<590 {continue}
            for x in 0..<f.w {
                let px=(Double(x)+0.5)*f.dx
                let size=494/(py-362),u=(px-960)*size/169,v=15.8*size
                let cell=h(Int(floor(u)),Int(floor(v)))
                let a=abs(fract(u)-0.5),b=abs(fract(v)-0.5)
                let border=smooth(0.47,0.51,max(a,b))
                let secondary=noise(0.02*px,0.11*py)
                let square=mix(RGB(235,188,130),RGB(255,232,175),cell)
                let mark=smooth(0.15,0.048,abs(a+b-0.53))
                let medallion=len(V((px-948)*size,(v-15.8)*169))
                let rim=abs(medallion-649)
                var tile=mix(square,RGB(34,114,110),0.14*mark)
                tile=mix(tile,RGB(103,72,53),border*0.61)
                let ray=atan2((v-15.8)*169,(px-948)*size)
                let rosette=smooth(33,12,abs(medallion-562-36*cos(28*ray)))
                let band=smooth(38,26,rim)
                tile=mix(tile,RGB(35,97,95),0.62*band+0.36*rosette)
                tile=mix(tile,sunStone,smooth(11,6,rim))
                let pattern=abs(fract((u-0.11*v)*0.22)-0.5)
                let shadow=smooth(0.29,0.45,pattern)
                tile*=0.87+0.14*secondary
                let weight=smooth(883,39,px-0.31*(py-850))*0.36+shadow*0.24
                tile=mix(tile,RGB(47,67,78),weight)
                bg.pixels[y*f.w+x]=pack(tile)
            }
        }
        for side in [-1.0,1.0] {
            let xs=[1010.0,701,526,437,382,346]
            let caps=[119.0,249,314,365,396,423]
            let base=[817.0,739,690,652,638,617]
            let widths=[104.0,84,54,37,29,24]
            // Each bay has its own angled spring line and sunlit mouldings.
            for j in (0...4).reversed() {
                let x1=960+side*xs[j],x2=960+side*xs[j+1]
                let l=V(x1,caps[j]),r=V(x2,caps[j+1])
                let stoneShade=(side>0 ? 1.06:0.77)+0.019*Double(j)
                let shape=[l,r,V(x2,base[j+1]),V(x1,base[j])]
                b.gradient(V(0,255),V(0,644),[RGB(78,40,34),RGB(117,74,47),RGB(47,81,77)],0.81,shape)
                for k in 0..<12 {
                    let u=Double(k)/12,x=mix(x1,x2,u)
                    let y=mix(base[j],base[j+1],u)
                    let s=widths[j]*0.69
                    let p=V(x,y-1.19*s)
                    let d=abs(x2-x1)/21
                    b.poly([p+V(0,0.59*s),p+V(d,0),p-V(0,0.59*s),p-V(d,0)],k%2==0 ? glazed:porcelain,0.81)
                    b.ellipse(p,0.59*d,0.12*s,stone,0.88)
                }
                let inner=side>0 ? r:l,outer=side>0 ? l:r
                arch(inner,outer,[245,173,124,89,67][j],widths[j]*0.81,stoneShade,17)
                if j<3 {
                    let p=mix(l,r,0.5)+V(0,63-Double(j)*14)
                    lantern(p,widths[j]/87)
                }
            }
            for j in (0...5).reversed() {
                let x=960+side*xs[j]
                let p=V(x,base[j])
                colonnade(p,V(x,caps[j]),widths[j],side>0 ? 1.05:0.82)
                if j==1 || j==3 {pot(p+V(-side*widths[j]*0.84,0),widths[j]/75)}
            }
            colonnade(V(960+side*317,607),V(960+side*317,353),54,side>0 ? 1.03:0.88)
            for j in 0..<14 {
                let x=960+side*(1015-Double(j)*44)
                let y=19+48*sin(Double(j)*0.7+1)
                garland(x,y,88,78,149,904+j*97+Int(side))
                if j%3==0 {
                    for k in 1...4 {
                        let v=Double(k)
                        garland(x+7*sin(v*1.54),y+41*v,41-7*v,47,64,913+15*k+712*j)
                    }
                }
            }
        }
        for side in [-1.0,1.0] {
            let x=960+side*358
            b.rect(x-6,0,13,348,shadowStone,0.44)
            b.rect(x-3,0,2,348,porcelain,0.81)
            b.rect(x+2,0,2,348,porcelain,0.53)
        }
        b.halo(V(1368,89),628,porcelain,0.59)
        b.halo(V(900,303),360,porcelain,0.26)
        b.poly([V(1680,0),V(1450,0),V(734,724),V(1078,698)],porcelain,0.074)
        b.poly([V(1760,0),V(1723,0),V(1047,721),V(1173,721)],porcelain,0.058)
        bg.soften(1.69,1)
    }
    func pressure(_ x:Double,_ y:Double)->Double {
        let d=len(V(x-948,(y-856)*5.21))
        var sum=0.0
        for when in [0.12,1.35,1.83,2.87,3.53,4.39,4.76] {
            let age=t-when
            if age<0 || age>3.6 { continue }
            let delta=d-288*age
            if abs(delta)<156 {
                let fade=smooth(0,0.12,age)*exp(-age*0.61)
                sum+=sin(delta*0.131)*exp(-sq(delta/64))*fade
            }
        }
        return sum
    }
    func water() {
        for y in 0..<f.h {
            let py=(Double(y)+0.5)*f.dy
            if py<590 {continue}
            for x in 0..<f.w {
                let px=(Double(x)+0.5)*f.dx
                let entry=603+0.302*max(0,abs(px-960)-250)
                if py<entry {continue}
                let d=py-entry
                let u=noise(px*0.015+t*0.32,py*0.17-t)
                let v=noise(px*0.027+t*0.23,py*0.22+1.3*t)
                let wake=pressure(px,py)
                let delta=wake*31+(u-0.5)*55+(v-0.5)*31
                let reflect=bg.sample(px+12*(v-0.5)+wake*9,entry-d*1.62+delta)
                let i=y*f.w+x
                var base=unpack(f.pixels[i])
                let sheen=0.34+0.37*sq((px-960)/960)
                base=mix(base,reflect,sheen)
                let pool=exp(-sq((px-1381)/337))
                base+=RGB(121,102,61)*(pool*sq(u)*v)
                base+=RGB(50,59,56)*wake
                f.pixels[i]=pack(base)
            }
        }
        c.halo(V(956,852),359+182*speed,RGB(55,28,41),0.58,0.18)
        c.halo(V(945,855),87,RGB(63,12,19),0.46,0.17)
    }
    func mirror() {
        for y in 0..<f.h {
            let py=(Double(y)+0.5)*f.dy
            if py<856 {continue}
            for x in 0..<f.w {
                let px=(Double(x)+0.5)*f.dx
                let a=pressure(px,py)
                let u=noise(px*0.011+t*0.48,py*0.14-t*1.27)-0.5
                let v=noise(px*0.037+t*0.62,py*0.33+1.47*t)-0.5
                let reflected=V(px+9*a+16*u+8*v,856-1.51*(py-856)+28*a+47*u+28*v)
                let source=f.sample(reflected.x,min(855,reflected.y))
                let dist=abs(px-956)
                let mask=smooth(596,334,dist)*smooth(856,877,py)
                let i=y*f.w+x
                let c=unpack(f.pixels[i])
                let col=mix(c,source,(0.41+0.14*clamp((source.x-source.y)/125))*mask)
                f.pixels[i]=pack(col)
            }
        }
    }
    func air() {
        for i in 0..<243 {
            let x=h(i+513)*1900+18+17*sin(0.8*t+Double(i)*2.1)
            let y=746*h(i+173)-t*(14+7*h(i+189))
            let s=h(i+581)
            c.ellipse(V(x,y),1.15+1.68*s,1.04+1.33*s,porcelain,0.47*sq(s))
        }
        for j in 0..<f.h {
            let y=Double(j)*f.dy
            for i in 0..<f.w {
                let x=Double(i)*f.dx
                let fall=0.14*sq((x-1011)/1012)+0.095*sq((y-518)/548)
                let idx=j*f.w+i
                let col=unpack(f.pixels[idx])
                f.pixels[idx]=pack(col*(1-fall)+RGB(5.2,2.4,5.1))
            }
        }
    }
    func render(_ time:Double) {
        position(time);r.reset()
        f.pixels.update(from:bg.pixels,count:f.w*f.h)
        water()
        leg(-1);leg(1);torso();face();arm(-1);arm(1);skirt();petals()
        r.composite()
        mirror()
        air()
    }
}
