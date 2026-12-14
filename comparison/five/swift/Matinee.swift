import CoreGraphics
import Darwin

// Rain on an Art Deco street, viewed from just above the flooded tarmac.
final class Scene {
    let f:Film, c:Canvas, plate:Film, back:Canvas, cab:Film
    let ink=RGB(6,15,29), teal=RGB(31,65,82), blue=RGB(61,121,145)
    let cream=RGB(255,227,147), lamp=RGB(255,252,209), ochre=RGB(231,139,25)
    let orange=RGB(255,126,31), red=RGB(181,31,31), cherry=RGB(239,41,49)
    let sky=RGB(157,209,222), white=RGB(248,251,245)
    var t=0.0, X=0.0, Z=0.0, co=1.0, si=0.0, tilt=0.0
    var headLamp=V.zero, frontWheel=V.zero
    let horizon=539.0, focus=1250.0
    init(_ film:Film) {
        f=film; c=Canvas(film)
        plate=Film(f.w,f.h); back=Canvas(plate); cab=Film(f.w,f.h)
        architecture()
    }
    func bulb(_ p:V,_ r:Double,_ col:RGB,_ a:Double=1,_ adapter:Canvas?=nil) {
        let g=adapter ?? c
        g.ellipse(p,r*1.25,r*1.25,col*0.44,0.7)
        g.halo(p,r*5.2,col,0.49*a)
        g.ellipse(p,r,r,mix(col,lamp,0.71*a),0.32+0.68*a)
    }
    func palm(_ base:V,_ height:Double,_ hue:RGB,_ dir:Double) {
        let top=base+V(height*dir,-height)
        let path=spline([base,mix(base,top,0.51)+V(-height*0.04,-3),top])
        back.line(path,hue,height*0.028)
        for k in 0..<12 {
            let u=Double(k)/12
            let heading=V(cos(tau*u),0.49*sin(tau*u)-0.27)
            let tip=top+height*(heading*0.53+V(0,0.17))
            let mid=top+height*(heading*0.29-V(0,0.087))
            let curve=spline([top,mid,tip],30)
            back.line(curve,hue,2.3)
            for i in 1..<30 {
                let a=Double(i)/30, len=height*0.138*sin(pi*a)
                let drop=V(heading.x*0.23,0.51+h(k*53+i)*0.49)*len
                let crown=curve[i]
                back.poly([curve[i-1],crown+drop,crown+V(0.18*len*heading.x,0.32*len),curve[i+1]],hue)
                back.line([crown,crown+V(3*heading.x,-0.39*len)],hue,1.55)
            }
        }
    }
    func architecture() {
        let g=back
        g.gradient(V(0,0),V(0,610),[RGB(33,74,120),RGB(86,141,176),RGB(180,202,196)])
        g.halo(V(782,421),620,RGB(175,225,232),0.55)
        for i in 0..<37 {
            let x=Double(i)*43, y=266+187*h(i+28), width=65+74*h(i+122)
            let tone=mix(RGB(85,136,160),RGB(120,172,190),h(i+41))
            g.rect(x,y,width,580-y,tone)
            g.rect(x+width*0.74,y,width*0.27,575-y,tone*0.89)
            g.rect(x+12,y-13,18,13,tone)
            g.line([V(x+34,y),V(x+34,y-50*h(i+85))],tone,1.4)
            for j in 0..<11 {
                for k in 0..<4 {
                    let p=V(x+Double(k)*12+5,y+Double(j)*19+9)
                    let lit=h(i*95+j*4+k)>0.85
                    g.rect(p.x,p.y,6,10,lit ? cream:teal,lit ? 0.5:0.36)
                }
            }
        }
        for i in 0..<8 {
            let x=Double(i)*104-40, high=2+Double(i)*48+41*sin(Double(i)*2.83)
            let color=mix(RGB(19,34,57),RGB(79,122,150),Double(i)/9)
            g.rect(x,high,146,586-high,color)
            g.rect(x+75,high,71,585-high,color*0.71)
            g.rect(x+11,high-28,32,28,color*0.82)
            for j in 0..<9 {
                let y=high+Double(j)*69
                if y>548 {break}
                for k in 0..<4 {
                    let wx=x+15+Double(k)*30
                    let warm=h(k*317+j*88+i+942)>0.76
                    g.rect(wx,y+7,19,48,warm ? RGB(255,175,89):ink,0.82)
                    if warm {g.halo(V(wx+10,y+24),45,orange,0.34)}
                    g.rect(wx+4,y+7,2,47,color);g.rect(wx,y+21,22,2,color)
                }
                g.rect(x-4,y+50,148,7,color*1.1);g.rect(x-4,y+57,148,8,color*0.59)
                g.rect(x-4,y+31,148,3,color*0.61)
                for k in 0..<18 {g.rect(x+8*Double(k),y+30,2.4,21,color*0.52)}
            }
            for k in 0..<4 {g.rect(x-4,high+Double(k)*4-10,148,2.4,color*(0.8+0.16*Double(k)))}
        }
        palm(V(1045,553),281,RGB(45,91,111),0.12)
        palm(V(652,554),340,RGB(30,68,83),-0.14)
        palm(V(407,543),480,RGB(15,37,52),0.32)
        for k in 0..<8 {
            let z=Double(k), p=V(408+79*z,290+18*z)
            g.line(spline([V(-30,13+24*z),p,V(932,391+14*z),V(1410,263+24*z)]),RGB(5,21,33),1+0.52*Double(k%3),0.69)
        }
        g.halo(V(884,537),359,RGB(152,182,190),0.67)
        for i in 0..<62 {
            let p=V(561+606*h(i+333),517+41*h(i+146))
            bulb(p,1+2.7*h(i+675),i%3==0 ? cherry:cream,0.86,g)
        }
        cinema()
        markets()
        g.rect(0,610,1920,470,RGB(18,41,61))
        for j in 0..<4 {
            let u=Double(j)/3
            let x=744-538*u, base=565+40*u, height=165+268*u
            let p=V(x,base-height)
            g.line([V(x,base),p],ink,4+6*u)
            let arm=spline([p+V(0,15),p+V(11+21*u,-17-36*u),p+V(64+54*u,-20-31*u)])
            g.line(arm,ink,3+4*u)
            let end=arm.last!
            g.ellipse(end,12+17*u,5+7*u,ink)
            g.halo(end,62+94*u,orange,0.7)
            g.halo(end,37+46*u,lamp,0.82)
            g.ellipse(end+V(1,4),10+12*u,3+2*u,lamp)
        }
    }
    func cinema() {
        let g=back
        // The fan facade sits above deep scalloped rows of chasing lamps.
        let wall=[V(1062,559),V(1062,176),V(1365,2),V(1443,-100),V(1980,-100),V(1980,650)]
        g.gradient(V(1062,0),V(1850,0),[RGB(31,68,93),RGB(77,101,110),RGB(24,46,65)],1,wall)
        for i in 0...9 {
            let u=Double(i)/9
            let x=1064+u*921, top=176-584*u
            let col=mix(RGB(60,101,122),RGB(26,51,68),u)
            g.rect(x,top,101,567-top,col)
            for j in 0..<5 {
                g.rect(x+9+Double(j)*14,top+11,7,530-top,col*0.65)
                g.rect(x+9+Double(j)*14,top+11,2,530-top,sky,0.47)
            }
            let window=[V(x+11,top+120),V(x+88,top+93),V(x+88,533),V(x+11,534)]
            g.poly(window,ink,0.83)
            if i%2==0 {g.rect(x+47,max(top+106,0),7,397-top,orange,0.62)}
        }
        for i in 0..<6 {
            let y=179+Double(i)*9
            g.line([V(1044,y),V(1690,y-416)],i%2==0 ? sky:ink,4,0.76)
        }
        g.line([V(1059,585),V(1059,171),V(1700,-242)],cherry,8)
        g.line([V(1059,585),V(1059,171),V(1700,-242)],RGB(255,152,89),2.7)
        for i in 0..<9 {
            let w=17-abs(Double(i)-4)*1.9
            let x=1340+Double(i)*28
            let cap=65-26*(4-abs(Double(i)-4))
            g.rect(x-6,cap,w+12,391,ink)
            g.rect(x-2,cap,w+5,395,RGB(105,67,51))
            g.rect(x,cap,w,393,orange)
            g.rect(x+4,cap,w*0.37,390,cream)
        }
        for i in 0..<17 {
            let a=pi+pi*Double(i)/16
            let point=V(1457,222)+polar(a)*(125+(i%2==0 ? 60:4))
            g.line([V(1457,224),point],RGB(81,33,31),20)
            g.line([V(1457,224),point],orange,7)
            g.line([V(1457,224),point],cream,2.4)
            bulb(point,4,orange,0.91,g)
        }
        for j in 0...3 {
            let p=V(1457,219), r=106-Double(j)*14
            g.ellipse(p,r,r, j%2==0 ? RGB(115,28,26):orange)
            g.line(oval(p,r,r),cream,3)
        }
        // Glass lobby, broad pillars and brass frames.
        g.poly([V(1032,427),V(1930,245),V(1930,645),V(1032,570)],ink)
        for i in 0...8 {
            let u=Double(i)/8,x=1048+u*888,bottom=567+u*56
            let open=[V(x+10,407-115*u),V(x+98,398-115*u),V(x+98,bottom),V(x+10,bottom-5)]
            g.gradient(V(x,369),V(x,bottom),[RGB(154,55,24),RGB(255,187,83),RGB(112,46,21)],1,open)
            for j in 0...2 {
                let xx=x+12+Double(j)*29
                g.rect(xx,341,6,bottom-339,RGB(68,34,26))
                g.rect(xx+4,341,2,bottom-341,cream,0.86)
                g.rect(xx+7,bottom-124,19,109,RGB(40,29,35),0.72)
                g.rect(xx+10,bottom-71,9,3,orange)
            }
            g.rect(x-5,318,17,bottom-312,RGB(44,30,33))
            g.rect(x,318,8,bottom-312,cream,0.58)
            g.rect(x-12,bottom-19,35,19,ink)
            g.ellipse(V(x+5,bottom-113),6,15,cream)
            g.halo(V(x+5,bottom-113),68,orange,0.75)
        }
        g.poly([V(987,398),V(1633,209),V(1950,207),V(1950,369),V(1196,430),V(1055,452)],RGB(76,30,27))
        for i in 0...8 {
            let x=1106+Double(i)*102
            g.line([V(1012,416),V(x,321)],RGB(229,121,55),2.4)
        }
        // Curved fascia with ribbed inset panels, no titles or typography.
        let top=marquee(0),bottom=marquee(1)
        let fascia=top+bottom.reversed()
        g.gradient(V(1150,165),V(1240,410),[RGB(62,14,20),RGB(181,34,26),RGB(62,15,26)],1,fascia)
        g.g.saveGState();g.path(fascia);g.g.clip()
        for i in 0..<111 {
            let x=967+Double(i)*9
            g.line([V(x,30),V(x,452)],i%2==0 ? ink:orange,i%2==0 ? 3:1.5,0.35)
        }
        g.g.restoreGState()
        for v in [0.0,0.1,0.18,0.7,0.8,0.97,1.0] {
            g.line(marquee(v),ink,13)
            g.line(marquee(v),orange,8)
            g.line(marquee(v),cream,3.4)
        }
        for i in 0..<18 {
            let u=Double(i)/17
            let p=curve(marquee(0.45),u)
            let a=curve(marquee(0.30),u),b=curve(marquee(0.60),u)
            let width=8+16*u
            g.line([p-V(width,0),a,p+V(width,0),b,p-V(width,0)],RGB(255,170,76),3)
            g.ellipse(p,2.5+u*2.5,2.5+u*2.5,cream)
        }
        for j in 0..<3 {
            let y=Double(j)*7
            g.line([V(1028,569+y),V(1950,628+y)],j==1 ? RGB(99,67,55):RGB(36,29,37),7)
        }
    }
    func marquee(_ u:Double)->[V] {
        spline([V(1015,343+84*u),V(1040,316+106*u),V(1161,276+132*u),V(1357,198+166*u),V(1582,125+193*u),V(1717,102+200*u),V(1958,116+192*u)],100)
    }
    func chase() {
        for j in 0...3 {
            let p=marquee([0.048,0.218,0.674,0.9][j])
            for i in 0...60 {
                let u=Double(i)/60, q=curve(p,u)
                let z=fract(u*10+(j<2 ? -1:1)*t*1.69+Double(j)*0.14)
                let a=0.06+0.94*sq(smooth(0,0.18,z)*smooth(0.82,0.26,z))
                bulb(q,(2.55+3.06*u)*(0.66+0.61*a),orange,a)
                if a>0.4 { c.halo(q,43,orange,0.61*(a-0.4)) }
            }
        }
        for j in 0...4 {
            let k=Double(j)/4
            for i in 0...28 {
                let u=Double(i)/28
                let q=curve(marquee(1),u)
                let p=q+V(44*k,(18+53*u)*k)
                let a=0.54+0.46*cos(u*32-8.7*t+1.49*k)
                bulb(p,1.8+u*3.3,orange,0.32+0.68*a)
            }
        }
    }
    func markets() {
        let g=back
        for j in 0..<5 {
            let a=Double(j)/4, s=0.31+0.86*a
            let x=675-680*a*a, y=571+43*a, w=342*s
            let dark=j%2==0 ? RGB(112,32,29):RGB(15,73,82)
            let bright=j%2==0 ? RGB(208,60,37):RGB(60,142,151)
            g.rect(x-w*0.7,y-s*200,w*1.3,200*s,ink)
            let p=V(x+20,y-94*s)
            g.halo(p,165*s,orange,0.77)
            for k in 0...4 {
                let xx=x-w*0.49+Double(k)*w/4
                let h=85*s+Double(k%2)*14
                g.rect(xx,y-h,9*s,h,dark*0.44)
                g.ellipse(V(xx,y-h),13*s,14*s,RGB(252,181,73))
            }
            for i in 0...75 {
                let r=h(i+86*j), u=h(i+j*98+373)
                let q=V(x+(r-0.5)*w,y-s*(29+31*u))
                g.ellipse(q,s*7,s*6,mix(orange,RGB(248,67,23),r),0.86)
                g.ellipse(q+V(-2,-3)*s,s*2,s*1.7,cream,0.61)
            }
            g.rect(x-w*0.55,y-41*s,w*1.15,43*s,RGB(33,24,29))
            g.rect(x-w*0.56,y-41*s,w*1.18,7*s,RGB(163,79,39))
            for m in 0...2 {
                let xx=x-w*0.46+w*0.44*Double(m)
                g.rect(xx,y-239*s,5*s,241*s,RGB(18,18,25))
                let top=V(xx+0.12*w,y-158*s)
                g.line([top,top+V(0,39*s)],ink,2.7)
                bulb(top+V(0,40*s),5.3*s,cream,1,g)
                g.halo(top+V(0,39*s),71*s,orange,0.84)
            }
            let start=V(x-w*0.7,y-s*285)
            let end=V(x+w*0.36,y-s*237)
            for i in 0..<16 {
                let u=Double(i)/16
                let top=mix(start,end,u), next=mix(start,end,u+0.0625)
                let edge=V(x-w*0.56+u*w*1.18,y-s*172+u*23*s)
                let right=edge+V(w*1.18/16,1.44*s)
                let col=i%2==0 ? bright:dark
                g.gradient(top,edge,[col*0.52,col,col*0.61],1,[top,next,right,edge])
                g.line([edge,right],sky,1.6,0.68)
                g.poly([edge,right,right+V(0,11*s),mix(edge,right,0.5)+V(0,17*s),edge+V(0,12*s)],col*0.83)
                g.line([edge,top],sky,0.7,0.34)
            }
        }
        for i in 0...6 {
            let u=Double(i)/6
            let x=49+145*u+660*(1-u), y=573+36*u
            let scale=0.43+0.61*u
            let top=V(x,y-157*scale)
            let skirt=[V(x-28*scale,y),V(x-16*scale,y-75*scale),V(x-18*scale,y-105*scale),V(x+7*scale,y-105*scale),V(x+17*scale,y)]
            g.poly(skirt,i%2==0 ? ink:RGB(38,24,31))
            g.ellipse(V(x-4,y-117*scale),12*scale,15*scale,ink)
            g.line([V(x+12*scale,y-72*scale),top],ink,2.4*scale)
            let shape=[V(x-66*scale,y-118*scale),top+V(-42,10)*scale,top,top+V(50,15)*scale,V(x+61*scale,y-119*scale)]
            let col=i%3==0 ? RGB(117,30,37):RGB(13,29,43)
            g.poly(spline(shape),col)
            g.line(spline(shape),sky,1.34,0.68)
            for m in 0...3 {
                let q=V(x+(-65+Double(m)*32)*scale,y-118*scale)
                g.line([top,q],sky,0.92,0.37)
            }
        }
    }
    func place(_ time:Double) {
        let e=max(0,time-3.82)
        X=0.64-0.31*time-1.14*e*e
        Z=14.6-2.87*time
        let yaw=atan2(0.31+2.28*e,2.87)
        co=cos(yaw);si=sin(yaw)
        tilt=0.006*sin(time*14)+0.02*exp(-sq((time-4.09)/0.15))*sin(26*(time-4))
        headLamp=q(0,0.655,-0.265)
        frontWheel=q(0,0,0)
    }
    func q(_ x:Double,_ y:Double,_ z:Double)->V {
        let depth=max(0.34,Z-x*si+z*co)
        let scale=focus/depth
        return V(960+(X+x*co+z*si+tilt*y)*scale,horizon+(0.48-y+tilt*x)*scale)
    }
    func wheel(_ x:Double,_ z:Double,_ front:Bool=false) {
        let radius=front ? 0.234:0.212
        let center=q(x,radius,z)
        if center.x < -710 || center.x>2400 {return}
        for j in 0...3 {
            let tx=x+Double(j)*0.05-0.075
            let track=(0...48).map { i -> V in
                let a=tau*Double(i)/48
                return q(tx,radius+radius*sin(a),z+radius*cos(a))
            }
            c.poly(track,RGB(6,11,17))
            c.line(track,RGB(62,76,82),2.5,0.74)
            if j==3 {
                let hub=(0...48).map { i -> V in
                    let a=tau*Double(i)/48
                    return q(tx+0.016,radius+0.65*radius*sin(a),z+0.65*radius*cos(a))
                }
                c.poly(hub,RGB(82,100,101));c.line(hub,ink,3.7)
                for k in 0..<10 {
                    let alpha=tau*Double(k)/10+t*12.7
                    let inner=q(tx+0.018,radius+0.26*radius*sin(alpha),z+0.26*radius*cos(alpha))
                    let outer=q(tx+0.019,radius+0.59*radius*sin(alpha),z+0.59*radius*cos(alpha))
                    c.line([inner,outer],ink,4.5)
                }
                let ax=q(tx+0.026,radius,z)
                let width=focus/max(0.62,Z+z)
                c.ellipse(ax,width*0.033,width*0.053,RGB(164,161,138))
            }
        }
        for i in 0..<24 {
            let a=tau*fract(Double(i)/24+t*2.08)
            if cos(a)>0 {continue}
            let d=radius*sin(a), b=radius*cos(a)
            c.line([q(x-0.065,radius+d,z+b),q(x,radius+d*1.045,z+b*1.045),q(x+0.07,radius+d,z+b)],RGB(68,82,93),1.75,0.46)
        }
    }
    func auto() {
        if t>5.48 {return}
        let scale=focus/max(0.4,Z)
        let yellow=RGB(248,175,29), pale=RGB(255,227,113), black=RGB(7,13,21)
        let chrome=RGB(143,173,175)
        let roofColor=RGB(253,184,30)
        func l(_ p:[V],_ color:RGB,_ width:Double,_ a:Double=1) {c.line(p,color,max(0.6,width*scale),a)}
        let rt=q(0.67,0,1.68)
        c.halo(mix(frontWheel,rt,0.55),scale*1.45,ink,0.86,0.16)
        wheel(-0.57,1.66);wheel(0.58,1.66)
        let sill=[q(-0.66,0.53,0.23),q(0.67,0.57,0.18),q(0.67,0.60,2.00),q(0.67,0.32,2.08),q(0.60,0.29,0.18),q(-0.53,0.34,0.08)]
        c.poly(sill,black);l(sill,teal,0.01)
        // Far side of the cab, seats, rails and the near side rain curtain.
        let cab=[q(-0.65,0.42,0.05),q(-0.67,1.50,0.51),q(0.46,1.52,2.02),q(0.64,0.36,2.06),q(0.67,0.38,0.53)]
        c.gradient(q(0,1.52,0.52),q(0,0.35,0.56),[black,RGB(40,44,48),black],1,cab)
        let sideWindow=[q(-0.65,1.37,0.6),q(-0.65,1.36,1.7),q(-0.65,0.85,1.71),q(-0.65,0.85,0.57)]
        c.poly(sideWindow,teal,0.8)
        for z in [0.72,1.74] {
            let seat=[q(-0.38,0.79,z),q(0.54,0.79,z),q(0.57,0.59,z-0.22),q(-0.40,0.57,z-0.22)]
            c.poly(seat,RGB(55,28,25));l(seat,RGB(161,91,50),0.007)
            let bench=[q(-0.46,0.54,z-0.25),q(0.57,0.56,z-0.26),q(0.56,0.54,z+0.05),q(-0.45,0.53,z)]
            c.poly(bench,RGB(52,37,34));l(bench,ochre,0.006)
        }
        for z in [0.57,1.11,1.86] {
            l([q(0.65,0.34,z),q(0.65,1.52,z)],black,0.041)
            l([q(0.66,0.34,z),q(0.66,1.52,z)],chrome,0.008)
        }
        let flank=[q(0.67,0.41,0.84),q(0.67,0.82,1.08),q(0.68,0.95,1.55),q(0.68,1.49,1.64),q(0.68,1.53,1.9),q(0.67,1.31,2.09),q(0.69,0.39,2.09),q(0.63,0.45,1.91),q(0.64,0.51,1.71),q(0.64,0.41,1.47)]
        c.gradient(q(0.67,1.34,1.8),q(0.67,0.39,1.8),[RGB(9,18,31),RGB(34,45,51),black],1,flank)
        l(flank,chrome,0.005)
        let stripe=[q(0.684,0.78,1.09),q(0.684,0.84,2.028),q(0.684,0.89,2.028),q(0.684,0.83,1.09)]
        c.poly(stripe,yellow)
        c.g.saveGState();c.path(flank);c.g.clip()
        for i in 0..<32 {
            let z=1.09+Double(i)*0.032
            let start=q(0.693,1.46,z), end=q(0.693,0.35,z+0.04*sin(Double(i)*0.8))
            c.line([start,end],i%4==1 ? orange:chrome,1.43+6*h(i+7),0.04+0.2*sq(h(i+357)))
        }
        c.g.restoreGState()
        for k in 0...7 {
            let z=1.125+0.117*Double(k)
            let p=q(0.691,0.712,z)
            let r=0.0072*focus/max(0.43,Z+z*co-0.69*si)
            c.ellipse(p,r,r,chrome,0.78)
        }
        let sidelight=q(0.69,0.62,2.01),sr=focus*0.041/max(0.42,Z+2*co-0.69*si)
        c.ellipse(sidelight,sr*0.65,sr*1.65,red)
        c.ellipse(sidelight-V(0.16,0.51)*sr,sr*0.4,sr*0.61,orange)
        c.halo(sidelight,sr*4,cherry,0.41)
        l([q(0.67,0.38,0.1),q(0.68,0.38,1.33)],chrome,0.013)
        let canopy=spline([q(-0.48,1.48,0.37),q(-0.44,1.61,0.45),q(-0.39,1.664,0.52),q(0.56,1.705,0.48),q(0.68,1.68,1.74),q(0.72,1.50,2.05),q(0.7,1.39,2.0),q(0.68,1.46,0.39)],52,closed:true)
        c.gradient(q(0.63,1.71,0.46),q(0.63,1.45,0.46),[pale,roofColor,RGB(164,79,10)],1,canopy)
        l(canopy,black,0.011)
        l([q(0.68,1.54,0.41),q(0.7,1.55,1.86),q(0.7,1.48,2.05)],pale,0.009)
        let front=spline([q(-0.51,0.37,0.12),q(-0.65,0.71,0.15),q(-0.62,1.04,0.16),q(-0.61,1.47,0.36),q(-0.51,1.58,0.40),q(0.54,1.58,0.40),q(0.62,1.44,0.34),q(0.62,1.02,0.12),q(0.65,0.74,0.15),q(0.51,0.36,0.18),q(0,0.32,0.06)],65,closed:true)
        c.gradient(q(-0.61,0.6,0.05),q(0.62,0.64,0.05),[teal,black,RGB(23,32,35),black,RGB(55,47,29)],1,front)
        l(front,black,0.016)
        c.g.saveGState();c.path(front);c.g.clip()
        for i in 0..<15 {
            let x=0.052*Double(i)-0.25,r=h(i+942)
            let a=q(x,0.87,-0.06),b=q(x+0.13,0.33,0.08)
            l([a,b],i%3==2 ? cream:sky,0.013+0.013*r,0.049*r)
        }
        c.g.restoreGState()
        let windshield=spline([q(-0.53,0.969,0.094),q(-0.535,1.275,0.23),q(-0.44,1.422,0.32),q(0.425,1.422,0.32),q(0.54,1.27,0.217),q(0.53,0.974,0.097),q(0.0,0.955,0.031)],48,closed:true)
        c.gradient(q(-0.5,1.4,0.28),q(0.53,0.95,0.12),[RGB(95,131,140),teal,RGB(17,36,45)],1,windshield)
        c.g.saveGState();c.path(windshield);c.g.clip()
        let driver=q(-0.012,1.222,0.51), s=focus/(Z+0.53)
        let coat=[driver+V(-0.23,0.305)*s,driver+V(-0.213,0.137)*s,driver+V(-0.075,0.089)*s,driver+V(0.056,0.089)*s,driver+V(0.22,0.143)*s,driver+V(0.234,0.358)*s]
        c.poly(spline(coat,29,closed:true),RGB(89,75,53))
        c.ellipse(driver,0.104*s,0.132*s,RGB(60,40,33))
        c.ellipse(driver+V(0.006,-0.061)*s,0.105*s,0.088*s,black)
        c.ellipse(driver+V(0.06,0.004)*s,0.032*s,0.078*s,RGB(134,74,36),0.75)
        l([driver+V(-0.069,0.032)*s,driver+V(-0.016,0.018)*s,driver+V(0.053,0.038)*s],black,0.017)
        for m in [-1.0,1.0] {
            let p=driver+V(m*0.202,0.212)*s
            l([driver+V(0.17*m,0.14)*s,p,driver+V(m*0.118,0.24)*s],RGB(72,50,37),0.046)
        }
        c.poly(windshield,blue,0.25)
        for k in 0..<9 {
            let x=Double(k)*0.15-0.67
            l([q(x,1.52,0.4),q(x-0.22,0.85,0.05)],k%2==0 ? sky:orange,0.035+0.02*h(k+91),0.12)
        }
        for i in 0..<144 {
            let x=1.2*h(i+1874)-0.6, y=1.5-0.57*fract(h(i+500)+t*(0.34+0.26*h(i+315)))
            let p=q(x,y,0.12)
            c.ellipse(p,0.0018*scale,scale*0.005,sky,0.65)
        }
        c.g.restoreGState()
        l(windshield,black,0.027);l(windshield,chrome,0.006)
        let wiper=q(0.21,0.967,0.080), angle = -1.96+0.73*cos(t*7.2)
        let end=wiper+polar(angle)*0.328*scale
        l([wiper,end],black,0.011)
        l([end-polar(angle-0.51)*0.119*scale,end+polar(angle-0.51)*0.10*scale],black,0.017)
        let cap=spline([q(-0.654,1.44,0.302),q(-0.634,1.581,0.352),q(-0.466,1.651,0.4),q(0,1.69,0.418),q(0.469,1.64,0.40),q(0.646,1.56,0.355),q(0.64,1.44,0.302),q(0,1.46,0.24)],48,closed:true)
        c.gradient(q(0,1.7,0.4),q(0,1.44,0.3),[pale,yellow,ochre],1,cap)
        l(cap,black,0.013);l([q(-0.5,1.59,0.3),q(-0.11,1.631,0.38),q(0.43,1.599,0.33)],pale,0.012)
        let band=[q(-0.632,0.943,0.12),q(0,0.927,-0.054),q(0.632,0.942,0.12),q(0.638,0.795,0.111),q(0,0.77,-0.109),q(-0.637,0.796,0.111)]
        c.gradient(q(-0.64,0.8,0.1),q(0.64,0.8,0.1),[ochre,pale,yellow,ochre],1,band)
        l(band,black,0.007)
        for side in [-1.0,1.0] {
            let mirror=q(0.751*side,1.14,0.125)
            l([q(0.605*side,0.94,0.137),mirror],chrome,0.011)
            c.ellipse(mirror,0.052*scale,0.077*scale,black)
            c.ellipse(mirror+V(0,-0.052)*scale,0.034*scale,0.012*scale,chrome)
            let marker=q(0.5*side,0.697,0.048)
            c.ellipse(marker,0.059*scale,0.042*scale,chrome)
            c.ellipse(marker,0.051*scale,0.033*scale,orange)
            c.halo(marker,0.17*scale,orange,0.49)
            l([q(0.591*side,0.413,0.112),q(0.515*side,0.696,0.058),q(0.151*side,0.736,-0.072)],teal,0.008)
            for k in 0...2 {
                let y=0.49+Double(k)*0.044
                l([q(0.396*side,y,0.012),q(0.248*side,y,-0.03)],chrome,0.008,0.62)
            }
        }
        l([q(-0.515,0.389,0.07),q(-0.35,0.345,0.018),q(0.35,0.345,0.018),q(0.515,0.389,0.07)],chrome,0.038)
        wheel(0,0,true)
        for k in [-1.0,1.0] {
            l([q(0.112*k,0.25,0),q(0.127*k,0.528,-0.042)],chrome,0.027)
        }
        let mudguard=spline([q(-0.152,0.332,-0.166),q(-0.127,0.456,-0.12),q(0,0.497,-0.095),q(0.127,0.456,-0.12),q(0.154,0.321,-0.166),q(0,0.37,-0.225)],35,closed:true)
        c.gradient(q(0,0.47,-0.11),q(0,0.36,-0.202),[yellow,RGB(129,71,18),black],1,mudguard)
        l(mudguard,black,0.011)
        let lampR=scale*0.118
        for (i,tint) in [black,chrome,black,cream,lamp,white].enumerated() {
            let r=lampR*[1.25,1.15,1.02,0.97,0.86,0.69][i]
            c.ellipse(headLamp,r*co,r,tint)
        }
        c.g.saveGState();c.g.setBlendMode(.plusLighter)
        c.halo(headLamp,scale*0.66,orange,0.36)
        c.halo(headLamp,scale*0.29,cream,0.52)
        c.halo(headLamp,scale*1.33,cream,0.43,0.029)
        c.halo(headLamp,scale*0.026,lamp,0.59,9)
        c.g.restoreGState()
    }
    func road() {
        let s=focus/max(0.4,Z)
        let age=max(0,t-4)
        let hub=V(704,731)
        for i in 0..<f.h {
            let y=(Double(i)+0.5)*f.dy
            if y<562 {continue}
            for j in 0..<f.w {
                let x=(Double(j)+0.5)*f.dx
                let edge=566+abs(x-866)*0.064
                if y<edge {continue}
                let z=(y-edge)/500, w=0.21+0.79*z
                let ripple=noise(x*0.007+1.16*t,y*0.094-2.12*t)
                let chop=noise(x*0.039-0.72*t,y*0.49+4.2*t)
                let fine=noise(x*0.13+1.55*t,y*0.84-7.9*t)
                let rippleX=noise(x*0.013-t,y*0.22+1.7*t)
                let distance=len(V(x-hub.x,(y-hub.y)*3.1))
                let delta=distance-age*649
                let impact=smooth(0.0,0.26,age)*exp(-sq((delta+197)/(132+age*91)))*(1-0.28*age)
                let wake=sin(0.084*delta+9*ripple+0.35*chop)*impact
                let u=x+(66*(rippleX-0.5)+42*(chop-0.5)+29*wake)*w
                let v=y-edge+w*(179*(ripple-0.5)+97*(chop-0.5)+21*(fine-0.5)+123*wake)
                let ref=f.sample(u,min(557,edge-v))
                let again=f.sample(u+11*w,min(552,edge-v*1.17))
                var result=mix(ref,again,0.31)*RGB(0.86,0.81,0.78)
                let grain=clamp(0.65+0.55*chop+0.52*(fine-0.5))
                result*=grain
                result+=RGB(15,56,87)*(0.24+0.36*ripple)
                if t<5.2 {
                    let cabin=frontWheel.x+s*0.24
                    let dist=abs((u-cabin)/s)
                    if dist<1.33 && y>frontWheel.y-75 {
                        let ry=min(frontWheel.y-2,2*frontWheel.y-y-(v-y+edge)*0.89)
                        let reflection=cab.sample(u,ry)
                        let mask=smooth(1.1,0.36,dist)*smooth(frontWheel.y-71,frontWheel.y+5,y)
                        result=mix(result,reflection*0.78,mask)
                    }
                    let lampY=y-frontWheel.y
                    let lampX=x-headLamp.x+(u-x)*1.6+26*(ripple-0.5)
                    let ww=s*0.13+0.115*max(0,lampY)
                    let streak=exp(-sq(lampX/ww))
                    let shaft=(0.61+0.39*smooth(0,279,s))*smooth(-16,23,lampY)*smooth(632,194,lampY)*clamp(0.38+chop*0.8+0.69*(ripple-0.5))
                    result += RGB(300,200,96)*(streak*shaft)
                    result += RGB(168,176,149)*(streak*streak*shaft*grain)
                }
                result+=RGB(27,72,98)*(impact*(0.31+0.65*wake))
                let vignette=1-0.19*z*z-0.18*sq((x-960)/960)
                f.pixels[i*f.w+j]=pack(result*vignette)
            }
        }
    }
    func ejection(_ delay:Double)->V {
        let time=4+delay,u=time-3.82
        return V(960,539)+V(0.64-0.31*time-1.14*u*u,0.48)*(1250/(14.6-2.87*time))
    }
    func spatter() {
        let time=t-4.0
        if time<0 || time>1.56 {return}
        let origin=V(703,731)
        for dir in [-1.0,1.0] {
            let power=dir<0 ? 1.07:1.21
            for j in 0..<18 {
                let delay=0.015*Double(j),age=time-delay
                if age<=0 {continue}
                let base=ejection(delay)
                if age>0.8 { continue }
                var crest=[V]()
                for k in 0...32 {
                    let u=Double(k)/32, ratio=sin(u*pi)
                    let vx=dir*(311+1225*u)-198
                    let vy=554+614*ratio+248*noise(u*7,Double(j)*0.25)
                    let height=max(0,age*(vy-1730*age))
                    crest.append(base+V(vx*age,-height+u*21))
                }
                c.poly([base]+crest+[crest.last!+V(0,max(0,base.y-crest.last!.y)),base+V(0,14)],blue,0.071)
                c.line(crest,sky,1.6,0.52*smooth(0.77,0.56,age))
            }
            for j in 0..<122 {
                let seed=j*31+(dir<0 ? 374:0)
                let d=0.311*h(seed+729),a=time-d
                if a<0 {continue}
                let vx=dir*power*(720+1013*h(seed+811))-227
                let vy=(652+1070*h(seed+822))*power
                let y=(vy-1759*a)*a
                if y<=0 {continue}
                let start=ejection(d)+V(-67*h(seed+64),8*h(seed+890))
                let sweep=V(vx*a,-y)
                let p=start+sweep
                let fall=V(-0.39*vx*a,y*0.72)
                let top=p+V(-4,0)
                let points=[start,top+fall,top,p+V(9,4),p+fall+V(21,4),start+V(44,0)]
                c.poly(points,mix(blue,sky,h(seed+22)),0.11+0.18*h(seed+21))
                c.line([p,p+V(vx,3520*a-vy)*0.023],white,1.26+1.73*h(seed+44),0.67)
            }
            for i in 0..<2988 {
                let seed=i*7+(dir>0 ? 1037:5672)
                let d=0.41*h(seed+49),a=time-d
                if a<=0 {continue}
                let impulse=h(seed+31),depth=h(seed+77)
                let vx=dir*(180+1569*impulse)-197
                let vy=266+1819*pow(h(seed+26),1.31)
                let rise=a*(vy-1680*a)
                if rise<0 {continue}
                let ball=ejection(d)+V((h(seed+2)-0.58)*107+vx*a,-rise+55*depth+55*a)
                let motion=V(vx,3360*a-vy)
                let r=0.75+3.86*sq(h(seed+39))
                let tint=mix(dir>0 ? RGB(172,201,199):sky,white,depth)
                c.line([ball,ball+motion*0.004],tint,r,0.76-depth*0.35)
            }
        }
        c.halo(origin+V(-100,0),579,sky,0.31*smooth(0,0.13,time)*smooth(1.15,0.54,time),0.25)
    }
    // Low continuous bow waves keep all three tyres in the flooded street.
    func rollingSpray() {
        if t>5.25 {return}
        for k in 0..<3 {
            let z=k==0 ? 0.0:1.66
            let x=k==0 ? 0.0:(k==1 ? 0.58:-0.57)
            let p=q(x,0,z)
            if p.x < -405 || p.x>2300 || (k==2 && abs(p.x-frontWheel.x)<focus*0.27/max(Z,0.4)) {continue}
            let scale=focus/max(0.57,Z-x*si+z*co)
            c.halo(p,scale*0.32,sky,0.41,0.17)
            c.ellipse(p,scale*0.105,scale*0.009,sky,0.64)
            for j in 0..<116 {
                let seed=j+k*287
                let a=fract(t*(2.9+h(seed+71)*1.8)+h(seed+543))
                let vx=h(seed+341)*0.54-0.23
                let rise=4*a*(1-a)*h(seed+419)*0.071
                let b=p+V(vx*(0.32+a),-rise+0.012*(h(seed+42)-0.5))*scale
                let col=j%5==0 ? cream:sky
                c.line([b,b+V(vx*0.065,-0.007)*scale],col,0.77+0.0029*scale,0.7*(1-a))
            }
        }
    }
    func rain(_ count:Int,_ depth:Double) {
        let a=0.64+0.84*depth
        for i in 0..<count {
            let j=i+Int(depth*4701)
            let speed=(0.64+0.6*h(j+91))*a
            let pos=t*speed
            let x=fract(h(j+467)-pos*0.193)*2210-108
            let y=fract(h(j+193)+pos*1.76)*1330-119
            let length=(12+53*h(j+1197))*a
            let start=V(x,y)
            let shine=exp(-sq((x-headLamp.x)/154)-sq((y-headLamp.y)/154))
            let hue=mix(sky,cream,smooth(950,1445,x))
            let intensity=(0.17+0.37*h(j+167))*a
            c.line([start,start+V(-0.178,1)*length],hue,(0.41+0.83*h(j+857))*a,intensity*0.67+shine*0.46)
        }
    }
    func drops() {
        for i in 0..<1630 {
            let z=h(i+443), x=h(i+879)*1964-22
            let y=580+68*abs(x-850)/1020+483*z*z
            let age=fract(t*(1.94+0.86*h(i+481))+h(i+692))
            let tone=x>1160 && h(i+101)>0.6 ? cream:sky
            let r=(5.4+29*z*z)*age
            if z<0.6 || age<0.19 {
                c.line([V(x,y),V(x-1,y-(1-age)*5.3*z)],tone,1.4,0.81*(1-age))
            }
            if z>0.22 {
                let ring=oval(V(x,y),r,r*(0.095+0.11*z),0,18)
                c.line(ring,ink,1.6,0.41*(1-age))
                c.line(Array(ring[1...8]),tone,1.3,0.64*(1-age))
            }
        }
    }
    func render(_ time:Double){
        t=time;place(t)
        f.pixels.update(from:plate.pixels,count:f.w*f.h)
        chase()
        if t<5.2 {
            auto()
            cab.pixels.update(from:f.pixels,count:f.w*f.h)
            f.pixels.update(from:plate.pixels,count:f.w*f.h)
            chase()
        }
        road()
        drops()
        c.halo(V(858,505),389,RGB(164,209,216),0.33,0.53)
        c.halo(V(1160,552),332,RGB(255,176,107),0.17,0.33)
        rain(2380,0.32)
        auto()
        rollingSpray()
        spatter()
        rain(860,0.78)
        f.bloom(154,0.48,18,RGB(0.88,0.53,0.33))
    }
}
