import Darwin
import CoreGraphics

final class Scene {
    let f:Film, c:Canvas
    var t=0.0, stride=0.0, phase=0.0, drive=0.0, energy=0.0, light=0.0
    let copper=RGB(252,98,31), amber=RGB(255,170,71), gold=RGB(255,228,166), shadow=RGB(36,14,16)
    init(_ film:Film) { f=film;c=Canvas(film) }
    func circuit(_ z:Double)->Double {
        let u=clamp((z-4.4)/1.2)
        return 1520*z+460*(1.2*(u*u*u-0.5*u*u*u*u)+max(0,z-5.6))
    }
    func flash(_ x:Double)->Double { exp(-sq((light-x)/223)) }
    func body(_ x:Double,_ y:Double)->V {
        let u=clamp((x-640)/530)
        let dy=mix(27*sin(phase+0.78),27*sin(phase-1.26),u)-12*cos(phase+0.36)
        return V(x+5*sin(phase+1.2)+(x-900)*0.02*sin(phase-0.75),
                 y+dy+5*cos(t*1.2))
    }
    func head(_ x:Double,_ y:Double)->V {
        let neck=body(1160,302)
        let reach=0.5+0.5*cos(phase-2.15)
        let poll=neck+V(183+33*reach+18*drive,-133+24*sin(phase-1.95)+14*drive)
        return poll+rotate(V(x-1370,y-183),0.08*cos(phase+1.48)-0.09*drive)
    }
    func surface(_ top:[V],_ bottom:[V],_ count:Int,_ seed:Int,_ amount:Double=1,
                 _ bend:Double=0,_ opacity:Double=0.95) {
        let n=max(18,Int(len(top[0]-top.last!)/12)+9)
        let rail=spline(top,n), second=spline(bottom,n)
        let back=rail+second.reversed()
        c.poly(back,shadow,opacity)
        let hot=flash((rail[n/2].x+second[n/2].x)*0.5)
        let base=mix(copper,gold,0.5*hot)
        for j in 0..<count {
            let r=h(j+seed), s=h(j+seed+101), m=h(j+seed+301)
            let u=(Double(j)+r)/Double(count), bulge=4*u*(1-u)
            let start=Int(h(j+seed+38)*Double(n)*0.16)
            let end=n-Int(h(j+seed+911)*Double(n)*0.17)
            var stream=[V]()
            for i in start...end {
                let v=Double(i)/Double(n)
                let theta=v*8.1+u*19+sin(phase*0.5+v)
                let q=u+bulge*(0.051*sin(theta)+0.061*cos(4*v+2*u+6*r)+0.03*(s-0.5))
                let dir=unit(second[i]-rail[i])
                let offset=bulge*sin(v*pi)*(bend*(0.6+0.47*r)+2*sin(12*v+m*11))
                stream.append(mix(rail[i],second[i],q)-perp(dir)*offset)
            }
            let highlight=sq(max(0,cos(11*u+0.3+seedDistance(seed))))*0.65+0.08
            let stroke=mix(base,gold,r*r*highlight)
            let intensity=(0.20+0.54*highlight+0.35*s*s)*(1+0.40*hot)
            c.line(stream,stroke,0.47+1.14*pow(m,3),amount*intensity)
        }
        for (j,path) in [rail,second].enumerated() {
            c.line(path,copper,2.9,0.68*amount)
            c.line(path,mix(amber,gold,hot),j==0 ? 1.8:1.05,0.97*amount)
            let offset=path.enumerated().map{ (k,p) in p+V(1.7*sin(Double(k)*0.32),2.5*cos(Double(k)*0.4)) }
            c.line(offset,gold,0.69,0.72*amount)
        }
    }
    func seedDistance(_ seed:Int)->Double { h(seed)*4.6 }
    func trace(_ path:[V],_ intensity:Double=1,_ w:Double=1.4) {
        let p=spline(path,32)
        c.line(p,copper,w*3,0.45*intensity)
        c.line(p,gold,w,intensity)
    }
    func lock(_ a:V,_ b:V,_ x:Double,_ y:Double)->V {
        let length=len(a-b)
        let v=unit(b-a)
        let d=clamp((x*x-y*y+length*length)/(2*length),0,length)
        let height=sqrt(max(7*7,x*x-d*d))
        return a+v*d-perp(v)*height
    }
    func strokeLeg(_ centers:[V],_ widths:[Double],_ k:Double,_ id:Int) {
        var upper=[V](), lower=[V]()
        for i in 0..<centers.count {
            let axis=unit(centers[min(centers.count-1,i+1)]-centers[max(0,i-1)])
            let offset=perp(axis)*widths[i]
            upper.append(centers[i]+offset)
            lower.append(centers[i]-offset)
        }
        surface(upper,lower,21,id,k,0,1)
        let inside=zip(upper,lower).map {mix($0,$1,0.68)}
        trace(inside,k*0.86,1.7)
    }
    func key(_ u:Double,_ keys:[(Double,V)])->V {
        var i=0
        while i<keys.count-2 && u>keys[i+1].0 {i+=1}
        let a=keys[i],b=keys[i+1], l=keys[max(0,i-1)], r=keys[min(keys.count-1,i+2)]
        let step=b.0-a.0,v=clamp((u-a.0)/step)
        let m=(b.1-l.1)/(b.0-l.0),n=(r.1-a.1)/(r.0-a.0)
        return cubic(a.1,a.1+m*(step/3),b.1-n*(step/3),b.1,v)
    }
    func foot(_ front:Bool,_ near:Bool,_ u:Double,_ contact:Double)->(V,Double,Double) {
        let ground=near ? 831.0:811.0, stance=0.235
        let origin=(front ? 1198.0:661.0)+(near ? 32.0 : -32.0)
        let distance=circuit(contact+stance)-circuit(contact)
        let x1=origin+0.5*distance
        let x2=origin-0.5*distance
        let next=origin+0.5*(circuit(contact+1+stance)-circuit(contact+1))
        let reach=drive*69
        if u<stance {
            let toe=V(x1-(circuit(contact+u)-circuit(contact)),ground)
            let hock=mix(0.48,-0.46,u/stance)
            return (toe,0,hock)
        }
        let offset=near ? 25.0 : -25.0
        let path:[(Double,V)]
        let angle:[(Double,V)]
        if front {
            path=[(0.18,V(x2+91,ground)),(stance,V(x2,ground)),
                  (0.33,V(898+offset-0.8*reach,ground-81)),(0.44,V(918+offset,ground-179)),
                  (0.58,V(1109+offset,ground-224)),(0.69,V(1357+offset,ground-190)),
                  (0.79,V(1517+offset+reach,ground-145)),(0.89,V(1520+offset+reach,ground-63)),
                  (1,V(next,ground)),(1.08,V(next-126,ground))]
            angle=[(stance,V(0,0)),(0.37,V(1.25,0)),(0.55,V(1.77,0)),(0.71,V(0.32,0)),(0.82,V(-0.43,0)),(1,V(0,0))]
        } else {
            path=[(0.18,V(x2+91,ground)),(stance,V(x2,ground)),(0.34,V(380+offset-reach,ground-73)),
                  (0.44,V(401+offset-reach,ground-126)),(0.56,V(546+offset-reach*0.24,ground-162)),
                  (0.7,V(762+offset,ground-159)),(0.83,V(942+offset+reach*0.74,ground-110)),
                  (0.925,V(942+offset+reach,ground-42)),(1,V(next,ground)),(1.08,V(next-126,ground))]
            angle=[(stance,V(0,-0.46)),(0.34,V(1.19,-0.86)),(0.45,V(1.53,-0.59)),(0.55,V(1.22,0.25)),(0.67,V(0.76,0.88)),(0.76,V(0.31,1.03)),(0.9,V(-0.14,0.85)),(1,V(0,0.48))]
        }
        let s=key(u,angle)
        return (key(u,path),s.x,s.y)
    }
    func tendons(_ p:[V],_ k:Double) {
        let guide=spline(p,40)
        for j in 0..<14 {
            var points=[V]()
            let side=Double(j)/6.5-1.0
            for i in 0..<guide.count {
                let tangent=unit(guide[min(i+1,40)]-guide[max(0,i-1)])
                let radius=8+17*smooth(25,4,Double(i))
                let curve=sin(Double(i)*0.32+side*1.6)*3
                points.append(guide[i]+perp(tangent)*(radius*side+curve))
            }
            c.line(points,mix(copper,gold,sq(h(j+43))),0.85+0.4*h(j+12),0.49*k)
        }
    }
    func leg(_ front:Bool,_ near:Bool) {
        let lag=(front ? 0.354:0)+(near ? 0.132:0)
        let u=fract(stride-lag), origin=stride-u
        let (toe,a,angle)=foot(front,near,u,origin)
        let heel=toe+rotate(V(-22,-53),a)
        let k=near ? 1.0:0.54
        let shift=near ? 9.0 : -9.0
        let id=(near ? 4110:6120)+(front ? 270:0)
        var joint:V
        if front {
            let swing=clamp((toe.x-1190)/335,-1,1)
            let shoulder=body(1180+shift+53*swing,416-22*swing)
            let flex=smooth(0.4,0.57,u)*smooth(0.8,0.62,u)
            let elbow=body(1135+shift+119*swing+90*flex,491-20*flex-30*swing)
            joint=lock(elbow,heel,154,148)
            joint.y=max(joint.y,elbow.y+17)
            let low=mix(elbow,joint,0.34)
            let mid=body(1056+shift,324)
            surface([mid,body(1078,407),elbow+V(-52,-18),low+V(-16,9)],
                    [mid+V(50,-28),shoulder+V(49,-22),shoulder+V(40,33),low+V(18,-9)],55,id,k,7,near ? 0.46:0.94)
            trace([mid+V(18,-7),shoulder+V(20,16),elbow+V(-9,-4)],k*0.78)
            strokeLeg([elbow,mix(elbow,joint,0.31),mix(elbow,joint,0.78),joint,mix(joint,heel,0.12)],
                      [26,24,13,17,11],k,id+361)
            tendons([mid+V(63,18),mix(shoulder,elbow,0.63),elbow,mix(elbow,joint,0.43),joint,mix(joint,heel,0.37),heel],k)
        } else {
            let hip=body(661+shift,370)
            joint=heel-V(sin(angle),cos(angle))*151
            let natural=lock(hip,joint,163,170)-hip
            let radians=clamp(atan2(natural.x,natural.y),-0.25,1.055)
            let knee=hip+V(sin(radians),cos(radians))*162
            let projected=lock(heel,knee,153,168)
            joint=mix(joint,projected,0.53*smooth(0.42,0.68,u)*smooth(0.96,0.82,u))
            joint.y=max(joint.y,knee.y+22)
            let upper=body(612+shift,316)
            let mid=mix(knee,joint,0.46)
            let back=body(553+shift,388)
            surface([upper,back,body(589+shift,462),mix(knee,mid,0.4)+V(-56,-8),mid+V(-23,0)],
                    [upper+V(71,-20),body(744,352),knee+V(31,-54),knee+V(28,-4),mid+V(20,12)],65,id,k,11,near ? 0.50:0.94)
            trace([back+V(32,-39),hip+V(30,17),knee+V(-29,10),mid],0.71*k)
            strokeLeg([knee,mix(knee,joint,0.36),mix(knee,joint,0.81),joint,mix(joint,heel,0.12)],
                      [26,26,16,18,13],k,id+188)
            tendons([hip+V(21,-27),mix(hip,knee,0.6),knee,mix(knee,joint,0.43),joint,mix(joint,heel,0.37),heel],k)
        }
        strokeLeg([joint,mix(joint,heel,0.21),mix(joint,heel,0.73),heel,mix(heel,toe,0.39)],
                  [12,10,10,15,11],k,id+571)
        func hoof(_ x:Double,_ y:Double)->V { toe+rotate(V(x,y),a) }
        let cap=hoof(-8,-33)
        surface([heel+rotate(V(-12,0),a),hoof(-18,-29),hoof(-22,-4),hoof(-17,-1)],
                [heel+rotate(V(12,0),a),hoof(10,-29),hoof(22,-10),hoof(23,-1)],12,id+731,k,0)
        trace([hoof(-21,-3),hoof(-5,-1),hoof(23,-1)],k,2.1)
        trace([hoof(-19,-25),cap,hoof(12,-26)],k)
        if u<0.63 {
            let speed=1.54+0.24*drive, age=u/speed
            let contact=foot(front,near,0,origin).0
            let impact=contact-V(circuit(stride)-circuit(origin),0)
            c.g.saveGState();c.g.setBlendMode(.plusLighter)
            c.halo(impact,129,copper,0.56*exp(-u*8),0.21)
            for i in 0..<48 {
                let r=h(id+i+487),sp=(h(id+i+813)-0.7)*947
                let v=140+751*sq(r)
                let drop=age*(v-2030*age)
                if drop<0 {continue}
                let point=impact+V(sp*age+33*(h(id+i+500)-0.5),-drop)
                let delta=V((sp-1210)*0.007,(-v+4060*age)*0.012)
                c.line([point,point+delta],mix(copper,gold,r),0.74+2.5*r,clamp(1.4-age*3.64))
                if i%6==0 {c.halo(point,16,copper,0.4)}
            }
            c.g.restoreGState()
        }
    }

    func torso() {
        let b=body
        surface([b(558,368),b(608,306),b(723,296),b(876,313),b(1015,295),b(1115,284),b(1218,354)],
                [b(558,394),b(640,459),b(750,493),b(873,530),b(1030,537),b(1165,504),b(1246,426)],121,38,0.93,32)
        for j in 0..<58 {
            let u=Double(j)/58
            let start=b(648+354*u,305+11*sin(u*4))
            let end=b(774+340*u,490+33*sin(u*2.79))
            let line=spline([start,start+V(97,14),mix(start,end,0.65)+V(78,-6),end],26)
            c.line(line,mix(copper,gold,h(j+199)),0.64+0.46*h(j+120),0.22+0.24*cos(u*28))
        }
        trace([b(589,343),b(720,318),b(865,361),b(1004,337),b(1148,305)],0.72,1)
        trace([b(731,455),b(889,499),b(1058,507),b(1165,450)],0.89,1.4)
    }
    func neckpoint(_ u:Double)->V {
        curve([body(1032,298),body(1142,260),mix(body(1153,252),head(1314,164),0.54)+V(-3,-16),head(1314,157),head(1386,175)],u)
    }
    func neck() {
        let b=body, p=head
        surface([neckpoint(0),neckpoint(0.25),neckpoint(0.5),neckpoint(0.75),neckpoint(1)],
                [b(1094,494),b(1199,484),b(1261,425),p(1347,307),p(1428,265)],88,322,1,-30,0.42)
        trace([b(1135,481),b(1198,429),p(1253,281),p(1334,207)],0.73)
        trace([b(1182,300),p(1264,223),p(1364,183)],0.74,1.1)
        for j in 0..<19 {
            let u=Double(j)/19
            let s=spline([b(1098+u*67,485-10*u),b(1181+u*53,380),p(1271+u*43,247+27*u),p(1352,214+39*u)],25)
            c.line(s,amber,h(j+47)*0.93+0.65,0.61)
        }
    }
    func fascia(){
        let b=body
        for j in 0..<28 {
            let r=h(56+j),v=Double(j)/28
            let w=b(1068+v*18,453+32*r)
            let q=b(614+71*v,306+42*r)
            let pts=[q,b(680+80*v,378+48*r),b(810+90*v,410+67*r),b(966+44*v,461+36*r),w,b(1148,439-r*55),b(1190+44*v,347-r*33)]
            c.line(spline(pts,42),mix(copper,gold,0.76*r),0.71+0.37*r,0.27+0.23*v)
        }
        trace([b(570,369),b(617,314),b(700,305),b(846,341),b(1032,310),b(1143,282)],0.79,1.54)
        trace([b(858,505),b(995,521),b(1129,482),b(1196,405)],0.74)
    }
    func portrait() {
        let p=head
        for (i,x) in [1404.0,1363.0].enumerated() {
            let tip=p(x+(i==0 ? 33 : -21)+11*sin(phase+Double(i)*0.55),i==0 ? 113:95)
            surface([p(x-13,193),p(x-20,152),tip],[p(x+16,181),p(x+9,154),tip],15,542+i*85,i==0 ? 0.66:1)
            trace([p(x+1,173),mix(p(x,173),tip,0.63),tip],0.59,0.75)
        }
        surface([p(1349,170),p(1413,172),p(1457,194),p(1491,243),p(1555,303),p(1573,334),p(1568,355)],
                [p(1334,218),p(1329,274),p(1355,309),p(1414,320),p(1498,366),p(1522,388),p(1551,381)],69,712,1,1)
        surface([p(1335,205),p(1367,198),p(1416,228),p(1430,264),p(1416,303)],
                [p(1335,205),p(1328,263),p(1342,301),p(1388,313),p(1416,303)],33,209,0.69,-11,0.38)
        trace([p(1398,211),p(1441,202),p(1483,257),p(1559,323)],0.94,1.55)
        trace([p(1419,262),p(1469,301),p(1510,340)],0.73,1.4)
        let socket=spline([p(1405,227),p(1428,211),p(1451,219),p(1439,234),p(1425,236)],30,closed:true)
        c.poly(socket,RGB(26,10,9))
        c.line(socket,amber,1.5)
        let blink=1-smooth(0.044,0.005,abs(t-2.24))*0.93
        c.ellipse(p(1432,223),9,7.2*blink,gold)
        c.ellipse(p(1433,223),6,4.9*blink,shadow)
        c.ellipse(p(1436,221),2.7,2.2*blink,RGB(repeating:255))
        trace([p(1404,218),p(1422,207),p(1445,207)],0.9,2.1)
        let nostril=spline([p(1524,336),p(1533,319),p(1547,321),p(1553,337),p(1544,333),p(1534,342)],28,closed:true)
        c.poly(nostril,RGB(21,7,11));c.line(nostril,amber,1.7)
        let lips=spline([p(1501,345),p(1518,354),p(1544,365),p(1566,354)])
        c.line(lips,shadow,5.1);c.line(lips.map{$0+V(0,3)},gold,1.25)
        for i in 0..<11 {
            let r=h(i+44)
            c.line([p(1539+21*r,370-r*3),p(1550+r*34,395-r*12)],amber,0.7,0.48)
        }
        for i in 0..<24 {
            let r=h(i+7)
            trace([p(1388,175),p(1412,159-r*15),p(1448+r*11,177-r*12),p(1465,206+r*11)],0.37,0.7)
        }
    }
    func hair(_ tail:Bool) {
        let n=tail ? 243:207
        for j in 0..<n {
            let r=h(j+172),s=h(j+291),v=h(j+447)
            let a=Double(j)/Double(n)
            let root=tail ? body(587+r*17,346+28*(s-0.5)):neckpoint(0.23+0.73*a)
            let length=(tail ? 485:289)*(0.51+0.50*v)*(tail ? 1 : 0.87+0.2*a)
            var line=[V]()
            for i in 0...36 {
                let u=Double(i)/36
                let offset=length*u
                let retard=phase-offset*0.019
                let wave=sin(retard+r*1.91+0.8*a)
                let billow=sin(pi*u)
                let spread=36*(a-0.5)*u+24*(s-0.5)*billow
                var y=0.0
                if tail {
                    y=120*u-35*billow+spread*3.2+54*wave*u+18*sin(retard*1.86+s)*u
                    y += (1-drive)*32*u
                } else {
                    y = -billow*(16+52*s)+u*(34+65*(r-0.5))+spread*1.4
                    y += 28*wave*u+16*u*sin(0.012*offset-6.4*t+12*a)
                }
                line.append(root+V(-offset,y))
            }
            let hot=flash(root.x-length*0.72)
            let col=mix(copper,gold,min(1,s*s*0.81+hot))
            let alpha=(0.23+0.51*r+0.24*hot)
            c.line(line,col,0.42+1.23*sq(s),alpha)
            if j%9==0 {
                let flight=fract(t*2.16+s), end=line.last!+V(-166*flight,22*(s-0.5)*flight)
                c.line([end,end+V(7,2*waveT(j))],gold,1.33,(1-flight)*(0.57+0.4*hot))
            }
        }
    }
    func waveT(_ i:Int)->Double { sin(3*t+tau*h(i)) }
    func landscape() {
        c.gradient(V(0,0),V(0,709),[RGB(4,8,21),RGB(12,27,50),RGB(48,75,102),RGB(146,144,135)])
        c.halo(V(1514-t*6,479),701,RGB(115,163,188),0.36,0.84)
        for i in 0..<640 {
            let x=h(i+881)*2100-30-t*2, y=h(i+7)*570
            let rad=0.48+1.04*sq(h(i+91))
            c.ellipse(V(x,y),rad,rad,RGB(174,219,247),0.67*sq(h(i+313)))
        }
        let world=circuit(stride)
        for j in 0...3 {
            let z=Double(j)
            let k=[0.015,0.031,0.064,0.14][j]
            var p=[V(-5,800)]
            for i in 0...970 {
                let x=Double(i)*2-5
                let u=(x+world*k)/(329-40*z)
                let q=z*11.35+0.6
                let rough=noise(u,q)*180+noise(u*3,q+2)*53+noise(u*9,q+7)*25+noise(u*31,q+9)*8
                p.append(V(x,565+62*z-(0.98-0.17*z)*rough))
            }
            p.append(V(1935,800))
            let ink=[RGB(42,60,83),RGB(25,42,64),RGB(12,25,46),RGB(5,13,28)][j]
            c.gradient(V(0,430+44*z),V(0,811),[ink,ink+RGB(18,27,38)],1,p)
            if j==2 {
                for n in 0..<150 {
                    let x=fract(h(n+2172)-world*0.000031)*2110-85
                    let center=V(x,641+27*sin(x*0.004+world*0.00025)+11*h(n+81))
                    if h(n+228)>0.4 {
                        c.halo(center,10,amber,0.32)
                        c.ellipse(center,2.1,0.97,gold,0.63)
                    }
                }
            }
        }
        c.gradient(V(0,710),V(0,1060),[RGB(11,23,36),RGB(37,59,77),RGB(8,20,31),RGB(4,9,15)],1,
                   [V(0,708),V(1920,708),V(1920,1080),V(0,1080)])
        for i in 0..<430 {
            let z=h(i+613), y=713+115*z
            let x=fract(h(1471+i)-world*(0.00017+0.00026*z))*2320-390
            c.line([V(x,y),V(x+13+292*h(i+234),y)],RGB(90,140,164),0.65+2*sq(h(i+658)),0.12*h(i+27))
        }
        c.halo(V(949,821),770,RGB(111,53,22),0.58,0.096)
    }
    func reflection() {
        let world=circuit(stride)
        for y in 0..<f.h {
            let py=(Double(y)+0.5)*f.dy
            if py<832 {continue}
            let z=(py-832)/249
            for x in 0..<f.w {
                let px=(Double(x)+0.5)*f.dx
                let tx=px+world
                let broad=noise(tx*0.008,py*0.123)
                let chop=noise(tx*0.018+231,py*0.56+t*0.39)
                let ripple=noise(tx*0.0053+t,py*0.24)
                let scale=0.12+0.88*smooth(0,0.76,z)
                let u=px+scale*(38*(broad-0.5)+28*(chop-0.5))
                let v=min(829,823-z*756+scale*(64*(chop-0.5)+104*(ripple-0.5)))
                let ref=f.sample(u,v)
                let gleam=0.37+0.74*chop*chop
                let tint=RGB(0.96,0.87,0.95)*(1.02-z*0.30)
                var c0=ref*tint*gleam
                let shine=pow(max(0,0.58*ripple+0.45*chop),3)
                c0 += RGB(44,88,124)*(shine*0.66+0.057)
                c0 += RGB(59,23,7)*broad*sq(1-z)*0.22
                let prior=unpack(f.pixels[y*f.w+x])
                f.pixels[y*f.w+x]=pack(mix(prior,c0,smooth(0,0.033,z)))
            }
        }
    }
    func render(_ time:Double) {
        t=time
        drive=smooth(2.72,3.33,t)
        stride=0.305+1.54*t+0.23*(max(0,t-3)+0.15*sq(max(0,1-abs(t-3)/0.6)))
        phase=stride*tau
        light=1820-(t-2.71)*1840
        landscape()
        hair(true)
        leg(false,false);leg(true,false)
        torso()
        neck()
        leg(false,true);leg(true,true)
        fascia()
        hair(false)
        portrait()
        c.g.saveGState();c.g.setBlendMode(.plusLighter)
        c.halo(body(697,351),245,copper,0.16+0.56*flash(697))
        c.halo(body(1127,353),300,copper,0.12+0.53*flash(1127))
        c.halo(head(1388,221),172,amber,0.12+0.49*flash(1388))
        c.g.restoreGState()
        reflection()
        for i in 0..<361 {
            let x=fract(h(i+8976)-circuit(stride)/(2370-510*h(i+4186)))*2470-320
            let y=740+340*h(i+4186)
            let length=12+115*sq(h(i+111))
            let tint=i%5==0 ? copper:RGB(125,177,195)
            c.line([V(x,y),V(x+length,y)],tint,0.7+1.6*sq(h(i+721)),0.24*sq(h(i+121)))
        }
        f.bloom(99,0.96,21,RGB(1,0.64,0.35))
    }
}
