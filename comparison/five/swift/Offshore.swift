import Darwin
import CoreGraphics

// The near section curls in front of the receding face. Water coordinates
// accelerate up the face, across the top and down the projecting lip.
final class Scene {
    let f:Film,c:Canvas
    let sun=V(1653,325)
    var t=0.0, cx=0.0, cy=0.0, radius=0.0, top=0.0, drop=0.0
    var curl=0.0,rise=0.0,fall=0.0, roll=0.0, bob=0.0
    let horizon=574.0
    let pale=RGB(248,245,219), gold=RGB(255,188,96), spray=RGB(177,220,218)
    init(_ film:Film){f=film;c=Canvas(film)}
    @inline(__always)
    func field(_ x:Double,_ y:Double)->Double {
        let a=noise(x,y),b=noise(x*2.11+y*0.43+129,y*2.11-x*0.43)
        let d=noise(x*4.61-y*0.85,y*4.61+x*0.85+13.8)
        return 0.56*a+0.29*b+0.15*d
    }
    @inline(__always)
    func ridges(_ x:Double,_ y:Double)->Double {
        let a=abs(0.5-noise(x,y))*2
        let b=abs(0.5-noise(2.9*x+19,3.1*y+34))*2
        return sq(1.0-min(1,a*1.03+b*0.47))
    }
    func state(_ time:Double) {
        t=time
        rise=smooth(-0.8,1.93,t)
        curl=smooth(0.69,2.08,t)
        fall=smooth(3.72,4.61,t)
        cx=396+t*139+max(0,t-3.56)*124
        top=361-237*rise+26*sin(1.86*t)+91*fall
        cy=top+339-69*fall
        radius=468+19*sin(t*1.6)
        let s=clamp((t-1.16)/2.61)
        drop=top+91+497*s*(0.77+0.23*s)
        bob=14*sin(2.2*t+0.35)+4*sin(4.3*t)
        roll=0.012*sin(1.84*t)-0.007*sin(3.8*t)
    }
    func swell(_ x:Double)->Double {
        let u=x-cx
        let back=top+0.00017*sq(min(0,u))+0.038*min(0,u)
        let face=0.42*max(0,u)+0.000282*sq(max(0,u))
        let shoulder=back+face
        let collapse=smooth(3.86,4.66,t-0.00052*x-0.00205*max(0,x-1230))
        let r=field(x*0.0041-t*0.43,1.73+t*0.56)-0.5
        return mix(shoulder,611,collapse)+49*r+7*sin(x*0.015+1.34*t)
    }
    func trough(_ x:Double)->Double {
        let z=clamp((x-cx+247)/1112)
        let d=790+57*rise-212*z*z
        return d+42*sin(0.005*x-1.71*t)+17*sin(0.011*x+1.09*t)+48*(field(x*0.01,0.7*t)-0.5)
    }
    func sunlight(_ x:Double,_ y:Double)->RGB {
        let d=len(V(x-sun.x,y-sun.y))
        let a=smooth(-100,598,y)
        let b=0.36+0.64*smooth(300,1823,x)
        var light=mix(RGB(32,70,93),RGB(214,159,113),a*b)
        let cloud=field((x+31*t)*0.003,y*0.009+0.027*t)
        let mist=field(x*0.0016+t*0.052,(y+24*cloud)*0.032)
        let gust=field((x-24*t)*0.010+1.45*cloud,y*0.018+1.32*mist)
        let whorl=field(x*0.031+0.74*gust,y*0.043+1.79*cloud+0.68*t)
        let tint=smooth(0.32,0.68,cloud*0.49+0.27*mist+0.17*gust+0.07*whorl)
        let pearl=mix(RGB(108,132,143),RGB(255,206,161),b*a)
        light=mix(light,pearl,tint*0.87)
        light+=RGB(72,48,26)*(0.87*exp(-d/242))
        light+=RGB(96,115,96)*exp(-d/75)
        light+=RGB(240,202,196)*smooth(50,44,d)
        let cirrus=noise(x*0.011,0.084*y+t*0.052+mist)
        light+=RGB(61,45,36)*sq(cirrus)*(gust-0.47)
        light+=RGB(41,19,7)*exp(-sq((y-548)/82))
        return light
    }
    func sea(_ x:Double,_ y:Double)->RGB {
        let d=max(1,y-horizon),z=clamp(d/540),scale=1/(d+105)
        let u=(x-932)*scale*5.0
        let v=19046*scale
        let swell=field(u*0.42-t*0.28,v*0.16+t*1.02)
        let chop=field(u+0.63*swell-t*0.73,v*0.62+2.55*t+2.4*swell)
        let s=noise(u*3.9+4*chop+1.1*t,v*1.9+4.3*t)
        let micro=noise(u*7.16-t*1.7,v*5.74+10.1*t+1.57*chop)
        let grad=0.43*swell+0.48*chop+0.15*s+0.07*micro
        let grazing=sq(smooth(0.39,0.73,grad))
        let sheen=smooth(0.62,0.86,grad)
        let backlit=smooth(cx-184,cx+703,x)
        let pools=mix(RGB(3,27,40),RGB(13,74,76),smooth(0.28,0.57,grad))
        let blue=mix(RGB(45,110,121),RGB(131,160,145),backlit*(1-z))
        var color=mix(pools,blue,grazing*0.93)
        color+=RGB(53,90,98)*(sheen*0.74)
        let dx=(x-sun.x+164*(swell-0.5))/(73+198*z)
        let glitter=exp(-dx*dx)*smooth(0.49,0.75,grad+0.087*s)
        let glint=glitter*(1.22-0.42*z)*backlit
        color=mix(color,RGB(255,209,139),glint)
        color+=RGB(90,121,140)*(sq(glint))
        let detail=noise(u*18.3+0.61*micro+t*1.9,v*12.4-3.8*t+3*s)
        let fineLine=smooth(0.48,0.77,grad+0.23*(detail-0.5))
        color += RGB(65,97,92)*sq(fineLine)*smooth(0.35,0.95,z)*sq(detail)
        color*=0.92+0.16*detail
        let foam=max(0,ridges(u*0.56+swell,v*0.37+chop+t*1.6)-0.56)
        color+=RGB(140,168,165)*(foam*glide(grad))
        return mix(RGB(92,134,144),color,smooth(-14,47,d))
    }
    @inline(__always) func glide(_ x:Double)->Double { smooth(0.28,0.67,x) }
    func face(_ x:Double,_ y:Double,_ high:Double,_ low:Double)->RGB {
        let a=clamp((y-high)/max(low-high,1))
        let v=(y-cy)*0.00325
        let u=(x-cx)/radius
        let inward=0.92*v*v-0.27*v
        let material=x*0.006-1.33*inward+0.17*t+0.15*sin(4*u+v+1.61*t)
        let w=field((x+37*t)*0.003,y*0.004+1.07*t)
        let along=(y+211*t)*0.0023
        let mottled=field(material*2.15+0.82*w,along*2.1)
        let grain=noise(material*26+1.91*mottled,along*7.3+4*w+0.5*t)
        let water=0.48*w+0.27*mottled+0.25*grain
        let tunnel=exp(-1.49*(sq((u+0.06)*1.08)+sq((v-0.14)*1.21)))
        let occlusion=curl*smooth(0.02,0.72,tunnel)
        let jade=smooth(1.02,0.19,a+0.26*(water-0.43)+0.06*sin(u*4+t))
        let clear=sq(smooth(0.46,0.06,a))
        let shade=mix(RGB(1,40,52),RGB(8,163,123),jade)
        let emerald=mix(shade,RGB(122,210,137),clear*(0.64+0.39*water))
        var col=emerald*(0.44+1.02*water)
        col=mix(col,RGB(2,32,46)*(0.53+1.00*water),occlusion)
        let curlLine=0.7*u*u+0.85*v*v+0.15*w
        let ramp=abs(curlLine-0.91)
        let glint=clamp(0.77*(1-occlusion)+0.23)
        let current=field(material*5.6+0.68*w,along*1.95+0.68*mottled)
        let line=sq(smooth(0.47,0.91,current))
        col += RGB(41,97,86)*(line*(0.4+0.75*grain)*glint)
        let ribbon=exp(-sq(ramp/0.11))*curl
        col+=RGB(15,75,73)*(ribbon*current)
        let silt=field((x+85*t)*0.031+0.85*w,(y+135*t)*0.031+1.1*mottled)
        let creases=field(16*material+1.31*current+0.73*silt,along*12+0.83*w)
        let striation=ridges(material*3.2+1.35*mottled+0.68*silt,along*4.8+0.62*w+0.34*grain)
        let foam=sq(smooth(0.51,0.93,striation))*smooth(0.36,0.64,w)
        col=mix(col,spray,foam*(0.13+0.61*glint)*smooth(0.23,0.68,creases))
        let shafts=smooth(0.49,0.74,grain*0.39+0.61*current)
        col+=RGB(46,62,38)*(shafts*clear+0.22*shafts*line)
        let pooled=smooth(0.19,0.88,silt)
        col*=0.77+0.31*pooled+0.22*creases
        let shear=smooth(0.79,0.26,a)*smooth(0.34,0.87,creases)
        col+=RGB(40,63,31)*shear*(1-occlusion)
        let lacy=1-smooth(0.013,0.18,abs(0.56*current+0.21*creases+0.21*silt-0.57))
        col+=RGB(66,92,76)*lacy*grain*sq(1-occlusion)*smooth(0.48,0.81,w)
        let caustic=sq(smooth(0.68,1,a))*smooth(0.36,0.77,water)
        col+=RGB(80,142,131)*caustic
        return col
    }
    // A moving, thickening sheet wraps over the face. It overhangs the
    // dark part of the tube and falls faster as it pulls away.
    func lip(_ x:Double,_ y:Double,_ base:RGB)->RGB {
        if curl<=0 || t>4.81 || x<cx-180 || y<top-70 || x>cx+radius+111 || y>drop+131 {return base}
        let a=clamp((drop-top)/660)
        let dx=x-cx, dy=y-cy
        let u=dx+0.00012*sq(max(0,dy))-0.03*max(0,dy)
        let z=len(V(u/radius,min(0,dy)/(cy-top)))
        let w=field(0.009*(x-t*173),0.007*(y-352*t))
        let foam=field(x*0.036+2.5*w-t*1.72,y*0.024-6.39*t)
        let fine=field(x*0.109+4*w,y*0.116-22*t)
        let chop=(w-0.5)*59+(foam-0.5)*26+(fine-0.5)*14
        let width=0.41+0.105*smooth(-155,238,dy)+0.06*sin(w*7+a)
        let q=z+chop/417
        let extent=drop-y+chop*1.71+39*(1-sq((q-0.78)*3.6))
        let mask=smooth(1.028,0.98,q)*smooth(1-width-0.02,1-width+0.16,q)*smooth(-17,11,extent)
        let mixRatio=mask*curl*smooth(-178,53,dx)*smooth(4.76,4.07,t)
        if mixRatio<0.005 {return base}
        let n=clamp((1-q)/width)
        var col=mix(RGB(68,162,137),RGB(7,76,72),n)
        col*=0.67+w*0.59+foam*0.25
        let spin=sin(52*q+0.6*foam+2*w-t*2.4)
        let fi=0.52*w+0.31*foam+0.17*fine
        let front=smooth(0.72,0.95,q)
        let tail=smooth(197,6,extent)
        let aerated=0.39*front+0.24*tail+0.79*fi-0.16+0.074*spin
        let milk=mix(RGB(94,159,163),RGB(242,239,210),clamp(0.13+fi+0.21*front))
        col=mix(col,milk,smooth(0.39,0.87,aerated))
        let veins=ridges(q*19+0.75*w,(y-403*t)*0.009+2*foam)
        col+=spray*(0.18*veins*(0.6+fine)*smooth(0.4,0.73,q))
        return mix(base,col,mixRatio)
    }
    func breakers(_ x:Double,_ y:Double,_ base:RGB)->RGB {
        if t<3.50 {return base}
        let turbulence=field(x*0.0036-0.65*t,(y+181*t)*0.0041)
        let surge=field(x*0.0068+0.88*t+1.08*turbulence,y*0.008-1.14*t+0.72*turbulence)
        let age=t-3.64-0.00042*x-0.0032*max(0,x-1234)+0.30*(turbulence-0.48)
        let pressure=t-3.74-abs(x-1265)/(x<1265 ? 1780:227)+0.048*(surge-0.45)
        let frontAge=max(age,pressure)
        if frontAge < -0.08 {return base}
        let swell=smooth(-0.06,0.76,age)
        let drop=0.78+0.22*exp(-sq((age-0.68)*1.49))
        let plume=smooth(-0.08,0.42,pressure)*smooth(1.41,0.42,pressure)
        let explosion=(540+114*sin(x*0.0087+t*1.1)+138*(turbulence-0.49))*plume
        let wall=(491*drop+185*(turbulence-0.5)+84*sin(0.005*x-1.08*t))*swell
        let extent=max(wall,explosion)+0.117*min(wall,explosion)
        let front=752-extent-(307*(surge-0.43)+151*(turbulence-0.49))*smooth(-0.07,0.47,frontAge)
        let back=771+64*(turbulence-0.5)+455*smooth(0,1.31,frontAge)+83*plume
        if y<front-170 || y>back+101 {return base}
        let u=x*0.019+1.48*turbulence+0.85*surge-0.95*t
        let v=y*0.018+1.01*surge-1.77*t
        let bubble=field(u,v)
        let pearl=field(2.78*u+1.51*bubble,2.91*v+0.86*surge)
        let fine=noise(9*u+0.72*pearl,9*v-1.11*t)
        let streak=(bubble-0.5)*130+(pearl-0.5)*81+(fine-0.5)*52
        let topY=y-front+streak
        let bottomY=back-y+streak
        let froth=smooth(-24,29,topY)*smooth(-51,11,bottomY)*smooth(-0.08,0.23,frontAge)
        let glint=(0.28*surge+0.23*bubble+0.22*pearl+0.13*fine+0.14*turbulence)
        let highlights=0.21*exp(-max(0,topY)/136)+0.17*exp(-max(0,bottomY)/80)
        let pits=ridges(u*1.32+pearl,v*1.83+0.37*bubble)
        let light=clamp(1.86*glint-0.47+highlights+0.18*pits)
        let body=mix(RGB(28,79,93),RGB(183,218,215),smooth(0.09,0.62,light))
        let milk=mix(body,RGB(253,245,220),smooth(0.55,0.92,light))
        let mist=exp(-sq((topY-19)/87))*smooth(-0.02,0.26,frontAge)
        return mix(mix(base,pale,0.34*mist),milk,froth)
    }
    func filmic(_ x:Double)->Double {
        let a=max(0,x-188)
        return min(188,x)+a/(1+a/116)
    }
    func render(_ time:Double) {
        state(time)
        for i in 0..<f.w {
            let x=(Double(i)+0.5)*f.dx
            let crest=swell(x),floor=trough(x)
            let Y=bob+roll*(x-960)
            let edgeFade=smooth(horizon+118,horizon-97,crest)
            for j in 0..<f.h {
                let y=(Double(j)+0.5)*f.dy-Y
                let cover=smooth(crest-5,crest+4,y)*smooth(floor+26,floor-73,y)*edgeFade
                var pixel=RGB.zero
                if cover<1 {
                    let horizonY=horizon+2.25*noise(x*0.009+t*0.31,t)
                    if y<horizonY-3 { pixel=sunlight(x,y) }
                    else if y>horizonY+4 {pixel=sea(x,y)}
                    else {pixel=mix(sunlight(x,y),sea(x,y),smooth(horizonY-3,horizonY+4,y))}
                }
                if cover>0 {pixel=mix(pixel,face(x,y,crest,floor),cover)}
                if crest<horizon+50 && y<crest+129 && y>crest-184 {
                    let mist=field((x+238*t)*0.011,y*0.033+1.64*t)
                    let bubbles=field((x+178*t)*0.057,y*0.071+1.89*t)
                    let z=y-crest+19*(bubbles-0.48)+54*(mist-0.5)
                    let white=0.63*mist+0.37*bubbles
                    let ridge=exp(-sq(z/(11+26*white)))
                    let vapour=exp(-sq((z+29)/68))*smooth(0.24,0.81,mist)
                    let a=clamp(0.66*ridge+0.65*vapour)*edgeFade*smooth(horizon+50,horizon-14,crest)
                    pixel=mix(pixel,pale*(0.75+0.31*white),a)
                }
                pixel=lip(x,y,pixel)
                pixel=breakers(x,y,pixel)
                let vignette=1-0.11*sq((x-963)/960)-0.079*sq((y-521)/541)
                let value=pixel*vignette
                f.pixels[j*f.w+i]=pack(RGB(filmic(value.x),filmic(value.y),filmic(value.z)))
            }
        }
        sprayOff()
        if t>1.78 && t<4.34 { tears() }
        if t>3.58 { plume() }
        f.bloom(216,0.153,27,RGB(0.98,0.79,0.54))
    }
    // Spray trajectories leave the lip downward and the impact point upward.
    func tears() {
        let active=smooth(1.78,2.37,t)*smooth(4.34,3.71,t)
        let yy=drop-cy
        let proj=sqrt(clamp(1-sq(min(0,yy)/(cy-top))))
        for i in 0..<1601 {
            let age=fract(t*(1.44+0.91*h(i+27))+h(i+1941))
            let u=h(i+19)
            let speed=63+124*sq(h(i+217))
            let dx=radius*proj*(0.72+0.22*u)+37*(h(i+713)-0.5)
            let offset=age*(speed+54*age)-22
            let x=cx+dx-(23+112*h(i+78))*age
            let y=drop+offset+roll*(x-960)+bob
            let opacity=active*smooth(0,0.18,age)*sq(1-age)*smooth(823,751,y)
            let ray=V(-3,2+6*age)
            c.line([V(x,y),V(x,y)+ray],spray,0.57+1.2*h(i+858),0.67*opacity)
        }
    }
    func plume() {
        for i in 0..<4208 {
            let j=i*17
            let x=h(j+411)*1820
            let burst=3.62+0.00042*x+0.0032*max(0,x-1234)
            let strike=3.69+abs(x-1265)/(x<1265 ? 1780:227)
            let initial=min(burst,strike)+0.25*h(j+91)
            let a=t-initial
            if a<0 || a>1.5 { continue }
            let v=399+1260*h(j+53)
            let angle=h(j+798)*573-437
            let lift=(v-1120*a)*a
            if lift<=0 { continue }
            let point=V(x+angle*a,758-lift+roll*(x-960)+bob)
            let alpha=smooth(0,0.19,a)*smooth(1.37,0.51,a)
            let width=0.66+1.96*sq(h(j+499))
            c.line([point,point+V(angle,2240*a-v)*0.0065],pale,width,0.74*alpha)
        }
    }
    func sprayOff() {
        for i in 0..<4123 {
            let age=fract(1.53*t+h(i+214))
            let x=h(i+592)*2151
            let y=swell(x)
            if y>666 {continue}
            let wind=144+322*h(i+122)
            let hgt=60+284*sq(h(i+226))
            let p=V(x-wind*age,y+age*(-hgt+126*age)+bob+(x-960)*roll+26*(h(i+891)-0.5))
            let w=0.51+1.63*sq(h(i+343))
            let a=0.81*(1-age)*smooth(649,478,y)
            c.line([p,p+V(-wind,-hgt+252*age)*0.013],pale,w,a)
        }
    }
}
