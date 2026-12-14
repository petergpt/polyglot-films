import kotlin.math.*

private fun Stage.stars() {
    val distance=38.0
    fun sky(a:Double,b:Double)=V(sin(a)*cos(b),sin(b),-cos(a)*cos(b))*distance
    for(i in 0 until 3120) {
        val a=rr(i+34)*2.76-1.38
        val b=rr(i*913)*1.64-.11
        val p=sky(a,b)
        val r=.011+.059*rr(i+171).pow(8)
        val c=if(i%7==0)0xffcf85 else if(i%3==0)0xbddeff else 0xeaf7ff
        val k=.18+rr(i*127)*(.89+.31*sin(4*t+i))
        glow(p,r,c,k,1)
        if(r>.056)glow(p,r*4.31,c,.24)
    }
    for(i in 0..954){
        val a=1.78*(rr(i+4)-.5)
        val b=.763+.518*a+.072*cos(7.82*a)+.262*(rr(i+419)-.5)
        val p=sky(a,b)
        val c=if(a>.17)0xff8f73 else if(a>-.06)0xb660fb else if(i%2==0)0x567eff else 0x60e4fc
        val r=.73+2.49*rr(371+i)
        glow(p,r,c,.015+.041*rr(i*14))
        glow(p,r*.017,0xcaf4ff,.64)
    }
    val start=sm(.15,.6,t)
    val progress=sm(.216,1.137,t)
    fun tr(u:Double)=sky(.882-1.637*u,.857-.396*u+.08*sin(PI*u))
    val core=tr(progress)
    for(i in 0..380){
        val u=i/380.0
        val p=tr(progress-u*.376)
        val r=.207+2.454*u
        val dx=r*1.15*(rr(i+258)-.5)
        val q=p+V(.33*dx,dx,.0)
        glow(q,r*(.36+.28*rr(i+624)),if(i%11==0)0xff65df else 0x80ceff,start*(1.25+.31*rr(i+43))*sq(1-u))
        glow(q,.024+.038*rr(i),0xaaffff,start*sq(1-u),1)
    }
    for(j in 0 until 529) {
        val u=rr(j+39)
        val p=tr(progress-u*.414)
        val a=1.74*u*(rr(j*7+9)-.5)
        val q=p+V(a*.42,a+.32*sin(j+9*t)*u,.0)
        glow(q,.042+.079*rr(j+817),if(j%4==0)0xfeb17e else 0xb1fbff,start*sq(1-u)*2.4,1)
    }
    glow(core,.311,0xffffff,5.2*start,1)
    glow(core,2.29,0x93f4ff,1.61*start)
    glow(core,5.62,0x6585ff,.55*start,3)
    glow(core,6.75,0x3a89ff,.18*start)
}
private fun Stage.dome() {
    val open=.31+3.68*sm(.015,.644,t)
    val shell=Mat(0x264463,.32,4,.28,.0,steel,.46)
    val plate=Mat(0x192e46,.26,5,.45,.0,steel,.82)
    val flame=lit(0xffad52,2.24)
    val line=lit(0x5da6c7,.59)
    val r=7.09
    for(s in intArrayOf(-1,1)){
        val side=s.toDouble()
        fun hull(x:Double,a:Double,rr:Double=r):V {
            val u=sqrt(max(.0,rr*rr-x*x))
            return V(x*side,1.22+u*sin(a),-u*cos(a))
        }
        for(k in 0..7){
            val xa=4.02+k*.39
            val xb=min(r,xa+.39)
            grid(3,52,if(k%2==0)shell else plate){u,v->
                val p=hull(lerp(xa,xb,u),PI*v)
                point(p,(p-Y*1.22).unit(),u,v*9)
            }
            path(56,.084,if(k%2==1)bronze else iron,7){v->hull(xa,v*PI,r-.052)}
        }
        pose(V(side*open,.0,.0)) {
            for(j in 0 until 9) {
                val xa=j*.48;val xb=xa+.48
                grid(2,47,if(j%2==1)shell else plate){u,v->
                    val p=hull(lerp(xa,xb,u),v*PI,r+.09)
                    point(p,(p-Y*1.22).unit(),u,v*12)
                }
                path(49,.042,bronze,8){u->hull(xa,PI*u)}
            }
            for(i in 0 until 32) {
                val a=PI*i/32
                path(7,.046,iron,7){u->hull(4.25*u,a)}
                if(i%3==0) {
                    val d=hull(.38,a,r-.1)
                    ball(d,.08,flame,11);glow(d+Z*.12,.51,0xff9e2c,.28)
                }
            }
            path(60,.17,bronze){u->hull(.0,PI*u)}
            path(60,.068,gold){u->hull(.182,PI*u,r-.086)}
            path(60,.021,line){u->hull(.108,PI*u,r-.209)}
            for(i in 0 until 57) {
                val p=hull(.0,i*PI/57,r-.174)
                ball(p,.038,gold,8)
            }
        }
        val q=V(side*4.02,1.22,.0)
        val d=sqrt(r*r-4.02*4.02)
        for(j in 0..2) {
            val h=d-.14*j
            path(48,.084,if(j==1)gold else ebony,9){u->q+V(.0,h*sin(PI*u),-h*cos(PI*u))}
        }
    }
    for(i in 0 until 32) {
        val a=TAU*i/32
        pose(ry=a) {
            val p=V(.0,.0,-6.88)
            box(p,1.361,2.52,.27,oak,.012)
            box(p+Z*.149,1.23,2.18,.041,ebony,.014)
            box(p+Z*.188,1.02,1.91,.029,shell,.014)
            for(k in -1..1 step 2) {
                box(p+Z*.19+X*(.55*k),.031,1.92,.04,gold)
                box(p+Z*.19+Y*(.96*k),1.13,.03,.04,gold)
            }
            if(i%2==0) {
                val b=p+Y*.54+Z*.31
                lantern(b,.157,.54,0xffaa43)
                glow(b+Z*.22,.74,0xff7218,.37)
            }
            val top=p+Y*1.22+Z*.27
            box(top,1.41,.14,.47,bronze,.026)
            for(j in 0..6)box(top+V(-.584+.199*j,.05,.25),.065,.24,.10,gold)
        }
    }
    disk(V(.0,-1.09,.0),6.98,oak,68,Y)
    for(k in 0..4)rim(Y*(-1.053),2.53+k*.37,.033,gold,96,Y)
    for(i in 0..75) {
        val a=i*TAU/76
        val d=V(sin(a),.0,cos(a))
        rod(d*4.82-Y*.623,d*4.82+Y*.061,.034,bronze,7)
    }
    for(i in 0..1)rim(Y*(i*.78-.72),4.812,.061,gold,112,Y)
}
private fun Stage.telescope() {
    val enamel=Mat(0x04666d,.61,5,.33,.0,etched,.90)
    val ant=Mat(0x422c26,.42,5,.47,.0,walnut,.54)
    val brass=metal(0xffbd58,5)
    val p=V(-.25,1.816,.15)
    lathe(V(p.x,-1.09,p.z),Y,enamel,54,.0,.0,.0,1.23,.21,1.25,.38,.76,.61,.51,1.58,.40,1.69,.62,1.82,.66,1.9,.59,2.2,.43,2.24,.0)
    for(i in 0..13){
        val a=TAU*i/14
        val d=V(sin(a),.0,cos(a))
        val q=V(p.x,-1.09,p.z)
        rod(q+Y*.55+d*.56,q+Y*1.58+d*.38,.054,brass,9)
    }
    for(j in 0..2)rim(V(p.x,.49+.10*j,p.z),.615,.037,gold,54,Y)
    val angle=sm(.072,.74,t)
    val swing=sm(.12,1.064,t)
    pose(p,ry=.142+1.963*swing) {
        for(s in -1..1 step 2) {
            val z=s*.62
            val q=V(.0,.0,z)
            bar(q-Y*.92-Z*(s*.25),q,.39,.18,brass,Z,.031)
            rod(q-Z*.14,q+Z*.09,.448,ant,45)
            val a=q+Z*(s*.120)
            pose(a,ry=if(s==-1)PI else .0){
                gear(O,.534,.076,46,-.73*angle,bronze,8,gold)
                rim(Z*.074,.383,.026,brass,45)
                disk(Z*.075,.368,ivory,54)
                ticks(Z*.082,.351,60,black)
                val v=X.rz(2.87-.95*angle)
                rod(Z*.093-v*.12,Z*.093+v*.283,.023,copper,10,.012)
                rod(Z*.091,Z*.153,.075,brass,12)
                gear(V(.121,-.619,.0),.154,.091,17,2.33*angle,gold,5,bronze)
            }
        }
        pose(rz=.164+.608*angle-.198*sm(.76,1.04,t)) {
            // The optical axis runs along +X. Objective rings, finder and eyepiece ride the same cradle.
            lathe(O,X,enamel,48,-1.64,.0,-1.64,.181,-1.42,.31,-.38,.43,.48,.406,1.95,.493,2.54,.598,2.62,.57)
            for((j,x) in doubleArrayOf(-1.48,-1.32,-.61,-.42,.27,.47,1.15,1.79,2.25,2.47,2.57).withIndex()){
                val r=cat((x+1.64)/4.26,.258,.34,.43,.432,.423,.468,.533,.623)+.013
                val size=if(j%3==0).147 else .062
                rod(X*(x-size*.5),X*(x+size*.5),r,if(j==5)bronze else brass,48)
                rim(X*(x+size*.5),r,.022,gold,45,X)
            }
            for(j in 0..11) {
                val a=j*TAU/12
                val d=V(.0,sin(a),cos(a))
                rod(d*.421+X*.46,d*.531+X*2.19,.013,brass,7)
                rod(d*.331-X*1.32,d*.43-X*.61,.015,gold,7)
            }
            rod(X*2.49,X*2.93,.676,brass,58,cap=false)
            rim(X*2.932,.662,.044,bronze,54,X)
            disk(X*2.622,.608,metal(0x2b769d),58,X)
            for(j in 0..15){
                val a=TAU*j/16
                ball(V(2.534,.678*sin(a),.678*cos(a)),.023,ant,7)
            }
            rod(X*(-2.18),X*(-1.49),.118,brass,31)
            for(j in 0..4)rim(X*(-2.08+.052*j),.131,.019,bronze,24,X)
            rod(X*(-2.24),X*(-2.11),.179,iron,28)
            rod(X*(-2.294),X*(-2.226),.20,gold,29)
            disk(X*(-2.302),.163,metal(0x162949),25,-X)
            for(i in intArrayOf(-1,1)){
                rod(V(-.74+i*.484,.31,.12),V(-.74+i*.484,.63,.12),.063,brass,12)
            }
            rod(V(-1.47,.63,.12),V(.012,.63,.12),.113,brass,22,.153)
            for(j in 0..3)rim(V(-1.44+.461*j,.63,.12),.139,.026,ant,24,X)
        }
    }
}
fun Stage.observatory() {
    val swing=sm(.0,1.0,t)
    lens(V(1.72-3.18*swing,1.06-.15*t,5.63-.43*t),V(.03,2.66+.65*swing,-.12),53.4,-.068+.098*swing,.135,5.8)
    light(V(3.0,9.0,-2.67),V(.0,1.89,.0),13.7,rgb(0x73b7ff,2.85),rgb(0x77adff,.34),rgb(0xf47742,.16))
    lamp(V(-2.87,1.41,1.31),0xff8531,6.98,1.03)
    lamp(V(3.12,2.34,2.27),0xffb344,4.68,.91)
    lamp(V(.0,1.5,-2.9),0x3373ff,4.4,.72)
    lamp(V(2.24-4.38*t,4.8,-2.1),0x66cfff,8.4*sm(.35,.7,t),.91)
    deep=rgb(0x061847,.61)
    haze=rgb(0x345288,.13);air=.009;fogStart=3.81;fogEnd=8.1
    rayStart=1.5;rayEnd=9.1;rayColor=rgb(0x6f9eff,.007)
    exposure=.88;vignette=.72;bloom=.28;contrast=1.084
    dome();telescope();stars()
    drift(163,468,V(-5.37,.1,-4.71),V(5.31,6.12,2.78),0xffca65,.38,.012,.23)
}
