import kotlin.math.*

private val griddle by lazy {
    Texture(512){x,y,i->
        val a=noise(x*4,y*4,918,4)
        val b=noise(32*x,32*y,71,32)
        val c=sm(.1,.89,a*.59+b*.34+.17*rr(i))
        .41+c*.81+.23*noise(128*x,128*y,0,128)+.34*sm(.74,.93,b)+.12*rr(i)
    }
}
private val crust by lazy {Mat(0xdf8332,.075,4,.01,.0,griddle,.52)}
private val dough by lazy {Mat(0xffc370,.081,4,.016,.0,stone,1.55)}
private val berry by lazy {Mat(0x2f3471,.43,5,.24,.0,stone,2.1)}
private val bloomBlue by lazy {Mat(0x4a5e98,.28,5,.28,.0,steel,2.5)}
private val sugar by lazy {Mat(0xfff3d8,.08,3,.0,.067,stone)}
private fun Stage.pancake() {
    val size=.897
    fun rad(a:Double)=size*(1+.007*sin(7*a)+.016*cos(4*a)+.005*cos(19*a))
    for(sign in -1..1 step 2){
        val s=sign.toDouble()
        val m=if(sign==1)dough else crust
        val h=.076*s
        grid(79,9,m){u,v->
            val a=u*TAU;val r=rad(a)*v
            val d=V(sin(a),.0,cos(a))
            val p=d*r+Y*(h+.003*sin(4*a+3*v)*v)
            point(p,(Y*s+d*(v*v*v*.17)).unit(),p.x+.92,p.z+.92)
        }
        grid(79,5,dough){u,v->
            val a=u*TAU;val b=.5*PI*v
            val d=V(sin(a),.0,cos(a))
            point(d*(rad(a)+.043*sin(b))+Y*(h*cos(b)+.003*sin(4*a+3)),Y*(s*cos(b))+d*sin(b),u*TAU,v)
        }
        for(i in 0 until 312){
            val a=TAU*rr(i+45)
            val p=V(cos(a),.0,sin(a))*(sqrt(rr(i+335))*.869)+Y*(s*.077)
            val r=.003+.011*rr(i)
            disk(p,r,if(i%4==0)dough else crust,5,Y*s)
        }
    }
    for(i in 0..91) {
        val a=rr(i+42)*TAU;val p=V(sin(a),.0,cos(a))*(.826*sqrt(rr(i+19)))
        val k=fract(rr(i+8)+t*2.24)
        val r=.012+.023*rr(i+1)
        val h=.0015+(.18+sm(.0,.66,k)*sm(.86,.68,k))*.38*r*sm(.47,.14,t)
        egg(p+Y*.075,r,h,r,dough,8,4)
        if(k>.76)disk(p+Y*.078,.61*r,crust,9,Y)
    }
    for(i in 0..131){
        val a=rr(i)*TAU;val r=rad(a)+.04
        val p=V(sin(a)*r,.06*rr(i+56)-.03,cos(a)*r)
        egg(p,.012,.006,.011,crust,6,3)
    }
}
private fun Stage.blueberry(p:V,r:Double,j:Int) {
    pose(p,rx=.24*PI+1.4*rr(j)+t,rz=.4*sin(j+t)) {
        egg(O,r,r*.917,r,if(j%3==0)bloomBlue else berry,14)
        val q=Y*(.898*r)
        disk(q,r*.23,black,11,Y)
        rim(q,r*.231,r*.065,bloomBlue,13,Y,5)
        for(i in 0..4) {
            val d=V(sin(i*TAU/5),.0,cos(i*TAU/5))
            rod(q+d*(r*.19),q+Y*(r*.146)+d*(r*.31),r*.107,berry,6,.001)
        }
    }
}
private fun Stage.skillet() {
    val castIron=Mat(0x282024,.29,4,.38,.0,rust,.45)
    lathe(O,Y,copper,72,.0,.0,.0,.989,.03,1.08,.11,1.152,.226,1.21,.309,1.245)
    lathe(O,Y,castIron,74,.057,.0,.057,.91,.069,1.048,.103,1.091,.162,1.137,.287,1.199,.312,1.24)
    rim(Y*.307,1.235,.024,silver,70,Y)
    for(i in 0..1){
        val q=V(.114*i,.0,.0)
        val a=q+V(1.108,.15,.26);val b=V(1.713,.412,.71)
        rod(a,b,.059,bronze,15)
        ball(a,.076,silver,11)
    }
    rod(V(1.59,.36,.604),V(3.55,.759,1.81),.088,ebony,21,.116)
    rod(V(1.68,.376,.64),V(1.85,.412,.752),.101,brassMat,17)
}
private val brassMat by lazy {metal(0xfda64c,5)}
private fun Stage.range() {
    val grout=flat(0xd5be91,stone)
    val wall=Mat(0x3d8b83,.38,6,.21,.0,stone)
    val glint=Mat(0x69b2a6,.51,7,.14,.0,stone)
    val granite=Mat(0x55403e,.28,4,.18,.0,marble,.49)
    box(V(.0,-.495,-.42),14.0,.33,6.09,granite,.065)
    box(V(.0,1.82,-3.55),28.0,8.0,.24,grout)
    for(i in -14..14)for(j in -2..9){
        val p=V(.503*i,.185+.503*j,-3.406)
        box(p,.488,.487,.049,if((i*43+j)%7==0)glint else wall,.024)
    }
    box(V(.0,1.034,-3.092),9.9,.103,.69,oak,.029)
    rod(V(-4.8,2.99,-2.98),V(4.8,2.99,-2.98),.036,bronze,16)
    for(i in -4..4) {
        val r=.32+.102*rr(551+i)
        val q=V(i*.944,1.946+rr(22+i)*.21,-2.68)
        val top=V(q.x,2.981,-2.98)
        rim(top,.099,.016,gold,22,X)
        rod(q,top-Y*.072,.047,ebony,10)
        rim(top-Y*.082,.054,.019,copper,13)
        pose(q,rx=.07*sin(i+4*t),ry=.071*cos(i*7.1)) {
            rod(-Z*.181,O,r,if(i%3!=0)copper else silver,39,.849*r)
            rim(-Z*.183,r,.031,brassMat,36)
            for(j in 0..3)rim(Z*(.001*j),r*(.71-.11*j),.009,if(i%3!=0)bronze else iron,29)
        }
    }
    for(i in 0..13){
        val c=intArrayOf(0xf7ebe0,0x8c351c,0xfdefc0,0xb52320,0x955832,0x7c9131)
        val p=V(-3.48+i*.54,-.322,-2.748-rr(i)*.17)
        val r=.164+.087*rr(i+47);val h=.46+.522*rr(i+257)
        val m=Mat(c[i%c.size],.45,6,.12,.0,stone)
        lathe(p,Y,m,19,.0,r*.83,.061,r,h*.79,r,h*.895,r*.82,h,r*.77)
        rod(p+Y*(h-.022),p+Y*(h+.083),r*.788,bronze,21)
        rim(p+Y*(h*.55),r,.024,gold,22,Y)
    }
    for(j in 0..26) {
        val x=-4.7+j*.367
        val p=V(x,1.08,-3.082)
        val r=.12+.037*rr(j+3);val h=.25+.22*rr(j+35)
        val m=Mat(intArrayOf(0xa53422,0x9a4319,0xffc45d,0xe4c298,0x753928)[j%5],.38,4,.27,.0,steel)
        rod(p,p+Y*h,r,m,16)
        rod(p+Y*h,p+Y*(h+.068),r*1.03,bronze,16)
        rim(p+Y*(h*.32),r,.014,ivory,17,Y)
        rim(p+Y*(h*.58),r,.014,ivory,17,Y)
    }
    val stove=Mat(0x202329,.57,6,.48,tex=steel)
    box(V(.0,-.295,-.14),4.54,.132,2.99,stove,.043)
    rod(-Y*.265,-Y*.176,.886,iron,52)
    rim(-Y*.167,.723,.048,silver,56,Y)
    for(i in 0 until 8){
        val d=V(sin(i*PI/4),.0,cos(i*PI/4))
        bar(d*.65-Y*.058,d*1.329-Y*.058,.115,.086,iron,Y,.012)
        box(d*1.175-Y*.134,.094,.205,.072,iron)
    }
    for(i in 0 until 41) {
        val a=i*TAU/41;val d=V(cos(a),.0,sin(a))
        val p=d*.823-Y*.158
        val h=.124+.052*sin(t*51+i*3.1)
        rod(p,p+Y*h+d*.083,.038,lit(0x367fff,3.21),8,.002)
        glow(p+d*.064,.181,0x227eff,.41)
    }
    for(side in -1..1 step 2){
        val p=V(side*2.21,-.31,-1.33)
        for(j in 0..4)saucer(p+Y*(.072*j),.664,china,bronze)
        if(side>0){
            lathe(p+Y*.39,Y,ivory,24,.0,.16,.05,.28,.25,.46,.42,.52)
            rim(p+Y*.81,.519,.022,cobalt,28,Y)
            for(j in 0..12)ball(p+V(.331*sin(j*1.35),.839+.129*rr(j),.197*cos(j*1.35)),.141,Mat(0xf9a326,.23,4,.0,.0,stone))
        }else{
            lathe(p+Y*.39,Y,velvet,24,.0,.16,.05,.28,.25,.46,.42,.52)
            for(j in 0..24)blueberry(p.off(.36*sin(j*3.92),.835+.082*rr(j),.34*cos(j*1.34)),.093,j)
        }
    }
}
fun Stage.breakfast() {
    val jump=sat((t-.18)/.43)
    val peak=4.0*jump*(1-jump)
    val before=sm(.0,.208,t)
    val landing=sm(.56,.760,t)
    val end=sm(.636,1.0,t)
    val x=.22*sin(PI*jump)
    val arcY=1.65*peak
    val raise=.218*pulse(.073,.699,t,.104)+.063*max(.0,sin((t-.60)*31))*pulse(.60,.81,t,.031)
    val angle=-.079*sin(PI*before)+.038*sin(PI*landing)
    val pan=V(-.16+.13*before-.14*end,raise+.012+.83*abs(angle),.18*before-.08*end)
    lens(V(1.23-2.15*t,1.734+.39*peak+1.31*end,4.42-.53*end),V(-.10+.23*peak,.443+1.218*peak-.22*end,.092),35.8+3.87*peak-.92*end,-.035+.064*jump,.73,4.565-.16*peak+.228*end)
    light(V(-3.65,5.45,1.66),V(.0,.0,.0),8.3,rgb(0xffdfad,1.84),rgb(0xaccfff,.45),rgb(0xff9d63,.25))
    lamp(V(-1.81,2.75,-1.37),0xffc16e,5.65,.84)
    lamp(V(2.71,1.16,1.92),0xff9251,2.52,.66)
    lamp(V(.0,-.186,.41),0x257cff,.24,.61)
    exposure=.704;bloom=.144;vignette=.78;contrast=1.045;air=.013;haze=rgb(0xe6b26f,.18)
    range()
    pose(pan,rz=angle) {
        skillet()
        val center=V(x,.141+arcY-.026*peak,.27*peak)
        val rot=PI*jump
        pose(center,rx=rot,ry=-.35*peak,rz=.26*peak){pancake()}
        for(i in 0 until 17){
            val u=sat((t-.608-i*.008)/.152)
            val a=TAU*i*.38196+.152*(rr(i+53)-.5)
            val r=.345+.425*rr(i+65)
            val y=if(u<1)3.74*(1-u*u) else .224*abs(sin(24*(t-.760-i*.008)))*sm(.225,.0,t-.760-i*.008)
            val size=.069+.034*rr(i+447)
            val d=V(cos(a),.0,sin(a))
            blueberry(d*(r*(1+.24*(1-u)))+Y*(.220+size+y),size,i)
        }
        val u=sat((t-.712)/.217)
        for(j in 0 until 307) {
            if(rr(j*74)>.0&&t>.81+.203*rr(j*74)) {
                val a=j*2.39996
                val p=V(cos(a),.0,sin(a))*(.894*sqrt(rr(j*53)))
                disk(p+Y*(.224),.009+.012*rr(j+42),sugar,5,Y)
            }
        }
        val y=3.82*(1-u*u)
        pose(V(-.017,.291+y,.0),rx=(1-u)*2.62,ry=.59+u,rz=(1-u)*2.4) {
            box(O,.389,.134,.366,Mat(0xffed8f,.29,5,.01,.0,stone),.024)
        }
    }
    for(i in 0 until 236){
        val u=sat((t-.108-.121*rr(i+58))/.59)
        val h=4*u*(1-u)
        val p=V((rr(i+2)*2-1)*(.62+h),.224+h*(.74+rr(i*339)*1.56),1.87*rr(i+766)-.99)
        if(u>0&&u<1)glow(p,.003+.017*rr(i+6),0xffd06d,1.3*h,1)
    }
    for(i in 0 until 312) {
        val u=fract(t*1.87+rr(i))
        val p=V((rr(i+39)-.5)*1.67,.32+2.33*(1-u),2.1*rr(i+7)-1)
        if(t>.78)glow(p,.009+.006*rr(i+17),0xfffbee,sm(.78,.959,t),1)
    }
    steam(pan.off(-.82,.29,.0),.91,.192,33,.020,wind=-.135)
    steam(pan.off(.79,.27,-.28),.98,.179,135,.024,wind=.21)
}
