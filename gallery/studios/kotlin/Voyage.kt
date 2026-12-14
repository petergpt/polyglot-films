import kotlin.math.*

// A close pass. A travelling wave is strongest at the flukes and dies out at the eye.
private fun Stage.whale() {
    val phase=t*TAU*1.15+.23
    val skin=Mat(0x315663,.20,4,.16,.0,stone,.38)
    val pale=Mat(0x99c0bb,.12,4,.10,.0,stone,.84)
    val mid=Mat(0x4b747e,.14,5,.03,.0,stone,.65)
    val throat=Mat(0xace0dc,.12,4,.0,.0,rust,.73)
    val lip=Mat(0x192637,.08,4,.0)
    fun spine(u:Double)=V(((if(u>.84).84+.16*sin(PI*.5*(u-.84)/.16) else u)-.56)*7.72,.24*sin(u*PI)+1.28*sq(1-u)*sin(phase-5*u),.22*sin(u*PI*2+phase)*sq(1-u))
    fun ry(u:Double)=min(.995,max(.0,cat(u,.095,.145,.221,.385,.56,.73,.878,.832,.723,.47,.0)))
    fun rz(u:Double)=max(.0,cat(u,.076,.099,.184,.29,.49,.64,.74,.71,.66,.56,.0))
    fun body(u:Double,a:Double):V {
        val f=1.0
        return spine(u)+V(.0,ry(u)*sin(a)*f,rz(u)*cos(a))
    }
    val n=92;val k=54
    var prev=arrayOfNulls<Vertex>(k+1)
    for(i in 0..n){
        val u=i.toDouble()/n
        val row=arrayOfNulls<Vertex>(k+1)
        for(j in 0..k){
            val a=TAU*j/k
            val p=body(u,a)
            val tang=(body(min(.999,u+.001),a)-body(max(.0,u-.001),a)).unit()
            val normal=if(i==n)X else (tang cross (body(u,a+.02)-body(u,a-.02))).unit()
            row[j]=point(p,normal,u*5.0,a)
            if(i>0&&j>0){
                val e=sin(a-PI/k)
                val m=when {
                    e<-.24+.21*u && u>.56 -> throat
                    e<-.32&&u>.36 -> pale
                    e<-.17+.13*u -> mid
                    else -> skin
                }
                quad(prev[j-1]!!,row[j-1]!!,row[j]!!,prev[j]!!,m)
            }
        }
        prev=row
    }
    for(side in intArrayOf(-1,1)) {
        val s=side.toDouble()
        fun flank(u:Double,a:Double)=body(u,if(side>0)a else PI-a)
        path(44,.033,lip,8,.019){f->flank(.711+.287*f,-.102+.20*f+.09*sin(PI*f))+Z*(.009*s)}
        path(40,.024,pale,7,.008){f->flank(.714+.281*f,-.175+.20*f+.09*sin(PI*f))+Z*(.007*s)}
        for(j in 1..13) {
            val a=-.08-j*.108
            path(22,.013,mid,5,.004){f->flank(.542+.448*f,a+.13*f)}
        }
        for(j in 0..65) {
            val u=.74+.24*rr(987+j);val a=.43+rr(43+j)*.89
            val p=flank(u,a)
            val d=.006+.018*rr(44+j)
            egg(p,d*1.26,d,d,if(j%7==0)pale else mid,7,4)
        }
        val eye=flank(.70,.077)+Z*(.006*s)
        egg(eye,.139,.065,.032,lip,24)
        egg(eye,.070,.068,.048,bronze,22)
        egg(eye+Z*(.035*s),.052,.050,.032,black,18)
        glow(eye+Z*(.077*s)+Y*.022,.016,0xbcfffe,.83,1)
        val swing=.55*sin(phase-.6)
        // Long scalloped pectoral fins.
        fun pec(u:Double)=flank(.596,-.15)+V(-1.76*u-.38*sin(PI*u),-1.19*u+.23*sin(PI*u)+swing*u,s*(u*1.2+.35*sin(u*PI)))
        grid(31,12,if(side==1)pale else skin){u,v->
            val a=v*TAU
            val w=.351*(.1+.9*sqrt(max(.0,sin(PI*u))))*(1-.42*u)*(.98+.055*sin(53*u))
            val ax=V(.58,-.77-.25*u,.23*s).unit()
            val d=V(.32,.4,.82*s).unit()
            val norm=(ax*cos(a)+d*(3*sin(a))).unit()
            point(pec(u)+ax*(w*cos(a))+d*(w*.25*sin(a)),norm,u,v)
        }
        for(i in 0..13) {
            val u=(i+.6)/15
            val size=.020*(1-u*.55)
            ball(pec(u)+V(.05,-.06,.067*s),size,mid,8)
        }
        // Fluke sweeps through the horizontal plane, with a slight cupping at each tip.
        fun fluke(u:Double)=spine(.0)+V(-.79*u+.12*sin(PI*u),.19*sin(PI*u)+s*.88*u+u*(.46*cos(phase)),s*1.51*u)
        grid(30,14,skin){u,v->
            val a=v*TAU
            val w=.42*(1-u*u)*(.48+.52*sin(PI*u))
            val d=V(1.0,-.28*cos(phase),.39*s).unit()
            point(fluke(u)+d*(w*cos(a))+Y*(w*.23*sin(a)),(d*cos(a)+Y*(3*sin(a))).unit(),u,v)
        }
    }
    grid(16,12,skin){u,v->
        val a=TAU*v;val q=spine(.407)+Y*(ry(.407)-.15)
        point(q+V(-.42*u+.31*cos(a)*(1-u),.51*u,.134*(1-u)*sin(a)),V(cos(a),.5,sin(a)*2).unit(),u,v)
    }
}
private fun Stage.shoal() {
    val scale=Mat(0x92c7bd,.51,4,.44,.05)
    val navy=Mat(0x0c373d,.2,4,.0)
    for(i in 0 until 142) {
        val j=i*117;val d=rr(j+8)
        val x=lerp(-2.8,7.1,rr(j))+2.33-6.5*t
        val y=-1.3-.79*d+.27*sin(1.5*x+4*t)+.23*sin(3*t+rr(j)*6)
        val z=-1.48-2.9*rr(j+6)
        val r=.043+.128*rr(j+77)
        val m=if(i%5==0||i%7==2)scale else navy
        pose(V(x,y,z),ry=.3*cos(17*t+j),rz=.13*sin(x*2+t)) {
            egg(O,r,.29*r,.18*r,m,8,4)
            val q=V(r*.73,.0,.0);val tail=V(1.62*r,.0,r*.29*sin(36*t+j))
            tri(point(q,Z),point(tail+Y*(r*.37),Z),point(tail-Y*(r*.37),Z),m)
        }
    }
}
private fun Stage.bathysphere() {
    val wall=Mat(0x276266,.31,4,.34,tex=steel)
    val enamel=Mat(0x751d16,.43,6,.22,tex=steel)
    val dull=metal(0x543625,4,rust)
    val tin=metal(0x9f8460)
    val brass=metal(0xe2ad58)
    val plated=metal(0xca8133,4,etched)
    val hole=V(-.17,.14,.0)
    pose(hole) {
        annulus(O,1.90,9.0,wall,128)
        washer(Z*.07,1.93,2.56,.14,dull,128)
        washer(Z*.117,1.91,2.51,.123,wall,128)
        washer(Z*.193,1.88,2.31,.097,plated,132)
        rim(Z*.148,2.50,.022,brass,128)
        rim(Z*.222,2.294,.039,brass,132)
        rim(Z*.219,2.222,.015,dull,132)
        rim(Z*.222,2.036,.022,dull,132)
        rim(Z*.18,1.939,.117,brass,144, Z,12)
        washer(Z*.057,1.814,1.902,.38,iron,132)
        rim(Z*.238,1.836,.037,tin,136)
        rim(-Z*.105,1.81,.024,brass,136)
        for(i in 0 until 32) {
            val a=TAU*i/32;val p=V(cos(a),sin(a),.0)
            val q=p*2.132+Z*.247
            rod(q,q+Z*.037,.087,dull,19)
            rod(q+Z*.027,q+Z*.086,.066,brass,6)
            rod(q+Z*.084,q+Z*.112,.041,tin,12)
            ball(p*2.406+Z*.176,.044,tin,9)
        }
        for(i in 0 until 12) {
            val d=V(cos(TAU*i/12),sin(TAU*i/12),.0)
            bar(d*2.54,d*6.0,.038,.035,bronze,Z)
        }
        for(i in 0 until 38) {
            val a=rr(i+63)*TAU;val d=1.45+.32*rr(i+16)
            val p=V(d*cos(a),d*sin(a),.04)
            glow(p,.009+.024*rr(i+67),0xa2dbdc,.38,2)
        }
    }
    for(s in -1..1 step 2) {
        val side=s.toDouble()
        val x=side*3.57
        for(i in 0..3) {
            val d=side*(2.68+i*.41)
            pipe(V(d,-3.1,.14),V(d,3.1,.14),if(i==1).064 else .126,if(i%2==0)copper else dull,5,tin)
        }
        for(i in 0..2){
            val y=i*.29-1.62
            pipe(V(side*2.42,y,.325),V(side*5.32,y,.325),.114,if(i==0)brass else bronze,3,dull)
            val p=V(side*2.42,y,.325)
            val q=p-Z*.323
            wire(p,p-X*(side*.28),q-X*(side*.28),q,.114,if(i==0)brass else bronze,10,10)
            rod(q,q+Z*.083,.17,bronze,14)
        }
        for(j in 0 until 4){
            val y=1.79+j*.19
            val start=2.13+j*.18
            wire(V(side*start,3.04,.29),V(side*start,1.2,.29),V(side*3.16,y,.35),V(side*5.26,y,.42),.067,if(j==1)brass else copper,22)
        }
        box(V(x,.07,.38),.14,5.7,.12,dull,.035)
        if(s<0){
            val gaugeCenter=V(-3.0,.59,.46)
            gauge(gaugeCenter,.61,.83+.23*sin(TAU*t)+.021*sin(55*t),brass)
            gauge(V(-3.81,-.05,.61),.30,2.7-1.7*sm(.18,.81,t),copper)
            val p=V(-2.91,-.74,.88)
            rod(p-Z*.58,p,.17,iron,16)
            valve(p,.48,2.10+.5*sm(.23,.70,t),enamel)
            wire(p-Z*.12,V(-4.17,-.3,.48),V(-3.61,-2.26,.73),V(-4.2,-2.33,1.30),.067,black,25)
        } else {
            gauge(V(3.01,-.43,.56),.47,1.38+.46*cos(4.65*t),tin,Mat(0x86ad9c,.07,4,.0,.22),black)
            val p=V(2.756,.84,.698)
            box(p-Z*.252,.82,1.56,.139,dull,.075)
            lantern(p,.30,.98,0xffa03d,.95,bronze)
            glow(p+Z*.37,.84,0xff9a38,.24)
            for(j in 0..12){
                val x=3.33+.68*j/12
                rod(V(x,-.84,.63),V(x,.64,.63),.016,brass,8)
            }
            box(V(3.68,-.12,.59),.91,1.56,.053,iron,.02)
        }
    }
    for(i in 0..6) {
        val a=V(2.45+.139*i,2.43,.52)
        val b=V(4.89,1.42+.12*i,1.13)
        wire(a,a+V(.17,-1.5,.09),b+V(-1.4,-.51,.22),b,.037,if(i%3==1)black else dull,23)
    }
    // Instrument hood across the nearest quarter of the frame.
    pose(V(2.06,-2.03,1.18),rx=-.58,rz=-.12) {
        box(O,4.59,1.10,.29,iron,.063)
        box(Z*.15,4.42,.99,.085,wall,.04)
        for(j in 0..14) {
            val p=V(-2+j*.282,.313,.224)
            rod(p-Z*.036,p+Z*.026,.089,bronze,12)
            val on=sin(16*t+j*1.21)>.10
            ball(p+Z*.035,.063,if(on)lit(0xffa03b,1.95) else enamel,12)
            if(on)glow(p+Z*.12,.155,0xffa432,.14)
            rod(p-Y*.24,p-Y*.24+Z*.18,.044,silver,8)
        }
    }
    pose(V(-2.77,-2.20,1.47),rx=-.86,rz=.13){
        box(O,3.85,.47,1.18,ebony,.08)
        for(i in 0..5)rod(V(-1.38+.48*i,.22,.20),V(-1.38+.48*i,.48,.20),.132,brass,18)
    }
}
fun Stage.submarine() {
    val travel=sm(.0,1.0,t)
    lens(V(.35-.61*travel,.017+.067*sin(TAU*t),5.86-.52*travel-.40*sin(PI*t)),V(-.16+.24*travel,.143,.0),47.7,.043*cos(4.1*t),.31,7.62)
    light(V(-4.0,9.0,-4.1),V(.0,.1,-1.91),11.0,rgb(0xb4e9ff,1.14),rgb(0x7cd1eb,.38),rgb(0x4aa8bd,.12))
    lamp(V(2.24,1.03,1.53),0xff9d40,4.5,.63)
    lamp(V(-3.69,1.39,1.92),0xffb051,3.4,.62)
    lamp(V(-.4,2.17,-3.1),0x5adfff,6.6,.89)
    lamp(V(-.43,-2.69,1.93),0xf3631d,1.46,.67)
    deep=rgb(0x0c5261,.43);haze=rgb(0x0a7391,.37);air=.072;fogStart=5.82;fogEnd=26.0
    rayStart=5.44;rayEnd=16.0
    exposure=.87;vignette=.79;bloom=.21;ao=1.05;contrast=1.045
    bathysphere()
    for(j in 0..181) {
        val y=j*.1-9
        val m=lit(tint(0x041b31,0x1fd7ef,sm(-4.8,6.4,y)),.69)
        plate(V(.0,y,-15.5),X*19.0,Y*.052,m)
    }
    for(j in 0..4){
        val a=V(-4.3+2.38*j+.32*sin(4*t+j),6.8,-5.2+.41*sin(j*8.1))
        beam(a,a+V(-5.1,-14.3,-.93),.12+.21*rr(j+3),1.24,0x6df8ff,.26*rr(j+72)+.052)
    }
    for(j in 0..2) {
        val p=V(-2.59+2.82*j,4.94,-8.35)
        glow(p,6.0,0x54ebff,.23)
    }
    val x=-4.67+10.53*t+.75*sm(.56,1.0,t)
    pose(V(x,.12+.30*cos(5.5*t),-4.84+.80*sin(t*PI)),rx=.29+.24*cos(t*6),ry=.49*(t-.43),rz=.14-.29*t+.07*sin(5*t)) {whale()}
    shoal()
    for(j in 0 until 122) {
        val life=sm(.00,.18,t-.21*rr(j*79+2))*sm(1.02,.63,t)
        val p=V(x-3.3-rr(j*32)*4,.16+.14*cos(j*.27+t*8)+rr(37+j*61)*1.6+.32*sin(t*7),-4.71+rr(j*133+1)*1.3)
        glow(p,.012+.047*rr(j+11),0x8df4ff,.51*life,2)
    }
    for(j in 0..153) {
        val p=V(-4+rr(j*19)*8+.10*sin(j+8.3*t),-3.68+fract(rr(j+171)+(.55+.91*rr(j+63))*t)*7.4,-.75-rr(j*29+7)*5.8)
        val k=rr(j+112)
        glow(p,.014+.065*k*k,0x9bdde0,.26+.34*k,2)
    }
    drift(124,730,V(-5.4,-3.1,-8.92),V(5.3,2.97,-.4),0x9cf1ff,.34,.012,.49)
}
