import kotlin.math.*

private val basalt by lazy {Mat(0x171b26,.64,5,.48,.0,stone,.63)}
private val lapis by lazy {Mat(0x184f8a,.59,5,.37,.018,marble,.69)}
private val ochre by lazy {Mat(0xa26a3e,.123,3,.11,.0,rust,.316)}
private val malachite by lazy {Mat(0x00817f,.43,6,.27,.036,marble,.735)}
private val sunStone by lazy {metal(0xd79032,5)}
private val deepGold by lazy {metal(0xffbf51,5)}
private val doorStone by lazy {Mat(0x745040,.121,3,.04,.0,stone,.432)}
private fun Stage.brazier(p:V,k:Double,seed:Int) {
    lathe(p,Y,basalt,18,.0,.411,.121,.42,.24,.237,1.741,.137,1.882,.221,2.063,.479,2.237,.628)
    for(j in 0..2)rim(p+Y*(2.026+j*.093),.497+.063*j,.035,sunStone,22,Y,6)
    disk(p+Y*2.212,.53,lit(0xff6012,.372+1.78*k),24,Y)
    for(i in 0..26) {
        val phase=TAU*rr(i+16+seed)+t*29
        val r=.48*sqrt(rr(i+53))
        val d=V(sin(i*2.39),.0,cos(i*2.39))*r
        val q=p+d+Y*2.233
        val v=V(.173*sin(phase),.31+.59*(.59-r)+.442*rr(i+18)+.227*cos(phase*.74),.1*cos(phase*.56))*k
        val m=lit(when(i%3){0->0xffd577;1->0xff861c;else->0xf03f10},1.087+1.302*rr(i))
        wire(q,q+Y*(.23*k),q+v*.681+X*(.243*sin(phase*.83)),q+v,.132*k,m,9,6,.002)
        val b=q+v*.671
        glow(b,.622*k,0xff5f13,.192)
    }
    for(i in 0..34){
        val u=fract(t*2.93+rr(seed+i))
        val q=p+V(sin(i*.76+u)*.34,2.311+1.938*u,cos(i*6.0+u)*.472)
        glow(q,.024,0xff9f17,1.87*k*(1-u),1)
    }
}
private fun Stage.papyrusColumn(p:V) {
    lathe(p,Y,ochre,28,.0,.0,.0,.867,.22,.864,.324,.747,.518,.68,7.23,.55,7.485,.693,7.913,.91,8.033,.825)
    for(j in 0..15){
        val a=TAU*j/16
        val d=V(cos(a),.0,sin(a))
        rod(p+d*.613+Y*.421,p+d*.516+Y*7.41,.069,doorStone,8)
        val b=p+d*.553+Y*7.24
        val c=p+d*.871+Y*7.949
        rod(b,c,.069,if(j%2==0)lapis else malachite,8,.181)
    }
    for(j in 0..4){
        rim(p+Y*(.423+j*.102),.687,.043,if(j%2==0)sunStone else lapis,29,Y,6)
        rim(p+Y*(6.858+j*.112),.588,.043,if(j%2==0)sunStone else lapis,29,Y,6)
    }
    rim(p+Y*7.985,.927,.062,sunStone,32,Y)
}

// Cross sections run from the nape to the end of the muzzle.
// The upper and lower jaw share a continuous, polished ridge.
private fun mask(u:Double,v:Double):V {
    val w=cat(v,.003,.584,.831,.862,.739,.503,.361,.278,.272,.217,.004)
    val h=cat(v,.007,.682,.914,.903,.764,.526,.383,.328,.302,.207,.008)
    val y=cat(v,.013,.015,.016,.004,-.042,-.147,-.226,-.274,-.290,-.271,-.254)
    val z=cat(v,-.93,-.786,-.458,.03,.496,.786,1.076,1.404,1.764,1.94,2.012)
    val a=TAU*u
    val ca=cos(a);val sa=sin(a)
    val m=.903-.219*sm(.49,.77,v)
    val cx=sign(ca)*abs(ca).pow(m)
    val cy=sign(sa)*abs(sa).pow(m)
    val f=exp(-sq((v-.358)*9.67))
    val ridge=.118*exp(-sq((cy+.17)*2.9))*f
    val crease=.121*exp(-sq((cy-.229)*4.36))*f
    return V(cx*(w+ridge-crease),y+cy*h,z)
}
private fun Stage.jackalSkull(k:Double) {
    grid(48,58,basalt){u,v->
        val q=mask(u,v)
        val dn=(mask(u+.001,v)-mask(u-.001,v)) cross (mask(u,v+.001)-mask(u,v-.001))
        point(q,dn.unit(),u*TAU,v*3.31)
    }
    val obsidian=Mat(0x07070b,.46,6,.27,tex=stone)
    egg(V(.0,-.163,1.911),.253,.166,.148,obsidian,28)
    pose(V(.0,-.268,1.986),rx=.154) {
        box(O,.031,.184,.018,sunStone,.009)
    }
    for(sign in intArrayOf(-1,1)){
        val s=sign.toDouble()
        axes(O,X*s,Y,Z) {
            // Thin ridges trace the lips, cheekbones and nose.
            path(28,.018,sunStone,8,.009){v->mask(-.057-.012*v,.466+.484*v)+X*.002}
            path(31,.026,deepGold,8,.011){v->mask(-.083-.015*sin(PI*v),.364+.551*v)+X*.014}
            path(37,.038,deepGold,8,.007){v->mask(-.092+.068*v,.319-.171*v)+X*.027}
            egg(V(.121,-.169,2.035),.064,.029,.024,black,13)
            path(14,.014,sunStone,7){u->V(.112+.074*cos(PI*u),-.169+.049*sin(PI*u),2.038-.033*cos(PI*u))}
            templeEar()
            templeEye(k)
            shroud()
        }
    }
    // A miniature solar jewel and cobralike golden crest at the brow.
    val forehead=V(.0,.571,.756)
    pose(forehead,rx=-.541) {
        disk(O,.19,deepGold,28)
        rim(Z*.041,.182,.021,sunStone,24)
        egg(Z*.069,.151,.151,.074,malachite,24)
        rod(Z*.135,Z*.157,.059,lit(0xffd35b,.54+1.47*k),18)
        glow(Z*.159,.287,0xffaf3f,.349*k)
        wire(-Y*.292,-Y*.082,Y*.099,Y*.302,.013,sunStone,12,7,.032)
        wire(Y*.251,Y*.386+Z*.072,Y*.449+Z*.086,Y*.498+Z*.034,.028,sunStone,12,8,.079)
    }
}
private fun Stage.templeEar(){
    fun pin(v:Double,a:Double):V {
        val h=v
        val p=V(.459+.356*h+.049*sin(PI*h),.491+2.103*h,-.083-.114*h)
        val r=.379*sqrt(max(.000001,1.0-h*h))*(1-.611*h)
        val theta=a*TAU
        val q=cos(theta)
        val b=if(sin(theta)>.0)sin(theta)*(.882-.73*sm(.02,.234,h)*sm(1.0,.834,h)*sq(sin(theta))) else sin(theta)*.57
        return p+V(q*r,-.104*q*r,r*b)
    }
    grid(32,18,basalt){u,v->
        val q=pin(v,u)
        val n=(pin(v+.001,u)-pin(v-.001,u)) cross (pin(v,u+.001)-pin(v,u-.001))
        point(q,n.unit(),u*1.663,v*2.112)
    }
    grid(18,13,lapis){v,u->
        val a=.111+u*.277
        val h=.202+v*.681
        val q=pin(h,a)+Z*.013
        val n=(pin(h+.001,a)-pin(h-.001,a)) cross (pin(h,a+.001)-pin(h,a-.001))
        point(q,n.unit(),u,v)
    }
    for(b in intArrayOf(-1,1)) {
        path(37,.031,deepGold,8,.012){v->pin(.137+.806*v,.25+b*.144)+Z*.024}
        path(37,.026,sunStone,8,.009){v->pin(.03+.938*v,.25+b*.228)+Z*.01}
    }
    for(i in 0..5) {
        val h=.204+.082*i
        path(14,.013,deepGold,7){v->pin(h+.051*abs(2*v-1),.123+v*.253)+Z*.024}
    }
    path(15,.046,deepGold,8){u->pin(.135,.039+.405*u)+Z*.027}
}
private fun Stage.templeEye(k:Double) {
    // Place the eye along the sloping cheek and shade its inset lids.
    pose(V(.629,.134,.633),ry=.934,rz=.261) {
        fun lid(x:Double,upper:Boolean):V {
            val y=sin(PI*x)*(if(upper).158 else -.129)
            return V((x-.5)*.652,y+.021*(x-.5),.097-.242*sq(x-.5))
        }
        val sunlit=Mat(0xffc342,.84,6,.37,.017+4.91*k,steel,.43,false)
        grid(26,9,sunlit){x,u->
            val bulge=.053*sq(sin(PI*u))*sin(PI*x)
            val p=at(lid(x,false),lid(x,true),u)+Z*bulge
            point(p,V((x-.5)*.49,(u-.5)*.63,1.0).unit(),x,u)
        }
        for(side in listOf(false,true))path(24,if(side).041 else .026,deepGold,9,.033){u->lid(u,side)+Z*.019}
        path(31,.042,deepGold,9,.009){x->lid(x,true)+V(.214*x-.048,.09-.052*x,-.054*x)}
        val q=lid(1.0,true)
        wire(q,q+V(.142,.023,.0),q+V(.301,-.08,-.119),q+V(.461,-.04,-.281),.039,deepGold,16,8,.009)
        val a=lid(.685,false)
        wire(a,a+V(.038,-.236,.027),a+V(.131,-.263,-.014),a+V(.227,-.321,-.069),.017,deepGold,14,7,.008)
        val b=lid(.377,false)
        wire(b,b+V(.061,-.207,.013),b+V(.214,-.291,-.036),b+V(.423,-.403,-.13),.017,deepGold,18,7,.008)
        if(k>.006) {
            val eye=Z*.163
            glow(eye,.648,0xff9f27,.413*k)
            glow(eye,1.329,0xffaf47,.232*k,3)
            glow(eye,.223,0xffffcd,1.814*k)
            lamp(eye+Z*.164,0xff902b,.218*k,.441)
        }
    }
}
private fun Stage.shroud(){
    fun p(u:Double,v:Double):V {
        val a=PI*.91*u
        val x=.481+.564*sin(a)+.301*v+.313*sm(.531,.997,v)
        val y=.639-2.033*v+.034*cos(a*2)-.153*sin(PI*u)*sin(v*PI)
        val z=-.238+.714*cos(a)+.121*v+.461*v*v
        return V(x,y,z)
    }
    for(i in 0..17){
        val j=i/18.0
        val m=if(i%2==0)sunStone else lapis
        grid(28,3,m){u,v->
            val b=j+v/18
            val q=p(u,b)
            val n=((p(u+.001,b)-p(u-.001,b)) cross (p(u,b+.001)-p(u,b-.001))).unit()
            point(q,n,u*2.26,b*2.101)
        }
        path(22,.019,sunStone,7){u->p(u,j)}
    }
    path(22,.052,deepGold,9){u->p(u,1.0)}
    path(19,.041,deepGold,9){v->p(.0,v)}
    val q=p(.0,.374)
    egg(q,.119,.151,.079,deepGold,18)
    egg(q+Z*.064,.079,.112,.051,malachite,16)
    rim(q-Y*.169,.132,.027,sunStone,22)
}

private fun Stage.broadCollar(center:V,power:Double) {
    pose(center) {
        lathe(O,Y,basalt,40,-4.617,.0,-4.617,1.194,-4.559,1.317,-3.02,1.284,-2.634,1.318,-2.179,1.286,-1.852,1.093,-1.591,.936,-1.116,.767,-.622,.685,-.229,.662)
        for(i in 0..3){
            rim(Y*(-4.491+.117*i),1.315,.058,if(i%2==0)sunStone else lapis,48,Y)
            rim(Y*(-1.349+.158*i),1.153-.134*i,.076,if(i%2==0)lapis else deepGold,51,Y)
        }
        fun frame(a:Double,v:Double)=V(sin(a)*(1.141+1.049*v),-1.256-.669*v-(.356+.52*v)*cos(a),cos(a)*(1.138+1.007*v))
        fun vert(a:Double,v:Double):Vertex {
            val q=frame(a,v)
            val n=((frame(a+.001,v)-q) cross (frame(a,v+.001)-q)).unit()
            return point(q,n,a,v)
        }
        val count=46
        for(i in 0..6) {
            val v=i/7.0
            path(61,.033,deepGold,7){a->frame(TAU*a,v)}
            for(j in 0 until count){
                val a=j*TAU/count;val b=a+TAU/count
                val m=when(i){0,5->sunStone;1,4->if(j%2==0)malachite else lapis;2->if(j%2==0)sunStone else doorStone;3->malachite;else->if(j%3==0)lapis else deepGold}
                quad(vert(a,v),vert(a,v+1.0/7),vert(b,v+1.0/7),vert(b,v),m)
                rod(frame(a,v),frame(a,v+1.0/7),.017,deepGold,6)
                if(i==2||i==5) {
                    val q=frame((a+b)*.5,v+.073)
                    ball(q,.054,if(i==5)lapis else malachite,10)
                }
            }
        }
        path(65,.053,deepGold,9){a->frame(TAU*a,1.0)}
        for(i in 0 until count) {
            val a=(i+.5)*TAU/count
            val q=frame(a,1.0)
            rod(q,q-Y*.197,.083,deepGold,9,.016)
            ball(q-Y*.2,.045,malachite,11)
        }
        val q=frame(.0,.871)+Z*.095
        disk(q,.361,deepGold,24)
        disk(q+Z*.039,.31,lapis,24)
        rim(q+Z*.106,.339,.044,sunStone,28)
        egg(q+Z*.113,.153,.221,.123,malachite,18)
        glow(q+Z*.236,.51,0x35fcff,.55*power)
    }
}
private fun Stage.sunGate(p:V,open:Double) {
    for(i in -15..15)for(j in 0..9){
        val q=V(i*1.18+.59*(j%2),.695+1.39*j,-4.627)
        box(q,1.179,1.384,.552,if((i+j)%2==0)ochre else doorStone,.046)
    }
    for(j in 0..4)box(V(.0,8.472+j*.357,-2.762),29.44,.314,3.78,if(j%2==0)ochre else doorStone,.042)
    val r=3.295
    val m=lit(0xffac3f,.195+2.399*open)
    disk(p,r,m,86)
    annulus(p+Z*.054,r*.29,r*.79,lit(0xffd067,.251+3.612*open),62)
    annulus(p+Z*.121,r*.858,r*.993,bronze,75)
    for(j in 0..3)rim(p+Z*.166,r*(.78+.069*j),.054,if(j%2==0)deepGold else lapis,82)
    for(j in 0 until 56) {
        val a=TAU*j/56+.334*open
        pose(p+Z*.216,rz=a){
            val b=.691+.165*open
            val q=Y*(r*b)
            val u=Y*(r*.983)
            face(q-X*.046,u-X*.122,u+X*.122,q+X*.046,if(j%2==0)lapis else malachite)
            bar(q,u,.021,.02,deepGold)
            egg(Y*(r*.917),.049,.101,.046,sunStone,9)
        }
    }
    // Shutters part along the diameter and throw two sharp bars of sunlight.
    for(s in intArrayOf(-1,1)){
        axes(p+Z*.274+X*(s*(.033+3.786*open)),X*s.toDouble(),Y,Z) {
            box(X*1.873,3.744,8.149,.436,doorStone,.053)
            for(j in 0..6) {
                val q=X*(.106+.613*j)+Z*.276
                box(q,.116,8.031,.107,sunStone,.026)
                if(j==6)continue
                for(i in -3..3) {
                    val v=q+X*.308+Y*(i*1.003)
                    box(v-Z*.046,.497,.901,.11,ochre,.037)
                    val x=v+Z*.043
                    for(k in 0..4) {
                        val d=Y.rz(TAU*k/5)
                        rod(x+d*.023,x+d*.183,.013,lapis,6,.052)
                    }
                    ball(x,.069,deepGold,10)
                    for(a in intArrayOf(-1,1))bar(x+X*.204+Y*(a*.312),x-X*.204+Y*(a*.312),.043,.042,lapis)
                }
            }
        }
    }
}
fun Stage.guardian() {
    val open=sm(.097,.781,t)
    val swing=sm(.231,.816,t)
    val glow=sm(.51,.62,t)*(.698+.302*sq(cos(t*26)))
    val lift=sm(.08,.521,t)
    val p=V(.0,4.464+.112*lift,.0)
    val eye=V(2.154*(1.0-swing)-.51*t,3.817+.653*t+.414*sin(PI*t),10.217-2.225*t)
    val at=p+V(-.343*(1-swing),-.181+.426*t,.236)
    lens(eye,at,38.865-2.911*sm(.547,1.0,t),-.043*(1-swing),.372,(eye-at).len()-.289)
    light(V(-4.269,9.613,2.621),p,11.739,rgb(0xffb866,2.419),rgb(0x6fa4e2,.281),rgb(0xff8a3e,.062))
    deep=rgb(0x150f0c,.81);haze=rgb(0xb4622e,.18);air=.042;fogStart=6.3;vignette=.688
    exposure=.914-.163*open;contrast=1.069;bloom=.217
    lamp(V(-1.343,5.331,3.941),0xffcd8e,8.872,1.417)
    lamp(V(3.277,6.395,-.916),0x46ceff,16.48,.994)
    lamp(V(-.672,5.063,-2.542),0xff902b,2.71+open*32.66,1.306)
    val solar=V(.0,4.788,-3.729)
    sunGate(solar,open)
    for(sign in intArrayOf(-1,1)) {
        val s=sign.toDouble()
        for(j in 0..2) papyrusColumn(V(s*(4.521+.218*j),.0,-2.311+2.964*j))
        val b=V(s*3.209,.471,1.344)
        val fire=.351+.649*sm(.29+s*.108,.47+s*.108,t)
        brazier(b,fire,sign*135)
        lamp(b+Y*2.792,0xff7017,fire*(5.712+.82*sin(57*t+s)),.639)
        beam(solar+X*(1.964*s)+Y*.46,V(6.23*s,2.91,5.149),.25,1.76,0xffbd5e,open*.116)
        beam(solar+X*(1.266*s)+Y*1.24,V(3.044*s,6.523,4.263),.21,.991,0xffcb64,open*.238)
    }
    box(V(.0,-.131,.0),42.5,.261,24.419,ochre)
    box(V(.0,.218,.0),8.12,.49,5.34,doorStone,.084)
    box(V(.0,.496,.0),4.93,.22,4.46,sunStone,.044)
    broadCollar(p,glow)
    val yaw=-1.011+.979*swing+.131*sm(.853,1.027,t)
    pose(p,rx=.264-.297*lift+.153*sm(.651,1.01,t),ry=yaw,rz=-.064*sin(5.371*t)) {
        jackalSkull(glow)
    }
    drift(347,381,V(-6.123,.06,-3.33),V(6.56,7.748,4.361),0xffce81,1.37,.014,-1.228)
    for(i in 0 until 327){
        val u=sat((t-.165-rr(i+671)*.62)*2.42)
        if(u<=.0||u>=1.0)continue
        val v=V((if(i%2==0)1 else -1)*(.163+3.549*open),7.721,-2.914)
        val q=v+V((rr(i-81)-.5)*.72,-6.116*u*u,.69*rr(i+521))
        glow(q,.016+.022*rr(i*117),0xffb353,1.816*(1-u),5)
    }
}
