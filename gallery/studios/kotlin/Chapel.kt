import kotlin.math.*

private val lead by lazy {metal(0x29202e,4)}
private val sandstone by lazy {Mat(0xba9a79,.14,3,.06,.0,stone,.71)}
private val chalk by lazy {Mat(0xe0c8a3,.18,4,.03,.0,marble,.49)}
private val darkStone by lazy {Mat(0x564047,.14,4,.07,.0,stone,.69)}
private fun Stage.rose(p:V,r:Double,power:Double) {
    val colors=intArrayOf(0x154ecb,0x62dcff,0xe43248,0xffad21,0x844dff,0xffedaf)
    fun glass(i:Int,k:Double)=lit(colors[i],power*k)
    pose(p) {
        disk(O,r,lit(0x230e2d,.24),92)
        val n=16
        for(i in 0 until n) {
            pose(Z*.038,rz=(i+.5)*TAU/n) {
                val a=PI/n
                val main=if(i%2==0)2 else 0
                val edge=if(i%2==0)3 else 1
                // Radial lancets split into separate coloured voussoirs.
                fun coord(u:Double,v:Double):V {
                    val length=.135+.75*u
                    val width=.008+.146*sqrt(max(.0,sin(PI*u)))*(.84+.42*u)
                    return V(length*r,v*width*r,.0)
                }
                val chain=doubleArrayOf(-1.0,-.77,-.21,.21,.77,1.0)
                for(j in 0 until 8)for(k in 0 until 5){
                    val x0=(j+.033)/8;val x1=(j+.974)/8
                    val y0=chain[k]+.024;val y1=chain[k+1]-.024
                    val id=when(k) {
                        0,4 -> edge
                        1,3 -> if(j%3==0)4 else main
                        else -> if(j%2==0)5 else edge
                    }
                    val m=glass(id,.54+rr(j*911+k*13+i)*.69)
                    face(coord(x0,y0),coord(x1,y0),coord(x1,y1),coord(x0,y1),m,Z)
                }
                for(s in intArrayOf(-1,1)) {
                    path(19,.018,lead,6){u->coord(u,s.toDouble())+Z*.014}
                }
                val d=V(cos(a),sin(a),.0)
                val q=d*(.794*r)+Z*.028
                disk(q,r*.092,glass(1,.83),21)
                disk(q+Z*.008,r*.067,glass(main,1.19),16)
                rim(q,r*.092,.015,gold,20,Z,5)
                val star=q+Z*.02
                for(j in 0 until 8) {
                    val u=TAU*j/8
                    val a1=V(cos(u),sin(u),.0)
                    val a2=V(cos(u+.31),sin(u+.31),.0)
                    tri(point(star,Z),point(star+a1*(r*.055),Z),point(star+a2*(r*.053),Z),glass(5,1.3))
                }
                val b=d*(.492*r)+Z*.014
                disk(b,.051*r,glass(edge,1.4),11)
                rim(b,.053*r,.014,lead,12,Z,5)
                for(j in 0 until 7) {
                    annulus(Z*.018,r*.895,r*.971,glass(if(j%3==0)5 else if(j%2==0)4 else main,.93),3,Z,-a+(j+.085)*2*a/7,2*a*.83/7)
                }
            }
        }
        for(i in 0..3)rim(Z*.12,(.894+i*.039)*r,.026,if(i%2==0)lead else gold,93,Z,7)
        for(i in 0..2)rim(Z*.095,(1.052+i*.057)*r,.081,if(i%2==0)sandstone else bronze,94)
        disk(Z*.162,.155*r,lit(0xffc360,power*1.58),64)
        rim(Z*.18,.167*r,.046,gold,64)
        for(i in 0..11){
            val a=TAU*i/12
            val d=V(cos(a),sin(a),.0)
            val b=V(cos(a+.232),sin(a+.232),.0)
            tri(point(Z*.189,Z),point(d*(.14*r)+Z*.189,Z),point(b*(.102*r)+Z*.189,Z),glass(2,1.1))
        }
        disk(Z*.199,r*.047,lit(0xfff7a7,power*5.6),34)
        glow(Z*.26,r*.50,0xffc358,.29*power)
        glow(Z*.33,r*1.3,0xff8531,.071*power)
    }
}
private fun Stage.foldedWing(side:Double) {
    val pull=sm(.038,.728,t)
    fun p(u:Double,v:Double):V {
        val fr=sin(PI*v)
        val drape=.49*fr*cos(PI*u*.52)
        val x=.085+3.82*pull+u*(4.14-2.47*pull)+drape+.31*(1-pull)*v
        val y=10.12-v*8.44+(.037+.16*pull)*cos(14*PI*u)*v+.41*pull*fr
        val z=-4.76+(.218+.13*fr)*cos(15.6*PI*u+1.67*v+sin(4*v+7*t)*.68)+.22*fr+.21*sin(t*4+u)*fr
        return V(side*x,y,z)
    }
    val curtain=Mat(0x841331,.24,4,.10,.0,linen,.49)
    grid(77,27,curtain){u,v->
        val n=((p(u+.001,v)-p(u,v)) cross (p(u,v+.001)-p(u,v))).unit()
        point(p(u,v),n,u*4,v*7)
    }
    for(i in 0..1) {
        path(39,.018,gold){p(.013+i*.023,it)+Z*.026}
        path(64,.026,gold){p(it,.938+.043*i)+Z*.027}
    }
    for(i in 0 until 23){
        val a=p(i/22.0,.995)
        rod(a,a+V(.067*sin(i+7*t),-.24,.0),.022,bronze,7,.06)
    }
}
private fun Stage.pipes(side:Double) {
    val m=metal(0xeaba74,6)
    for(j in 0 until 31){
        val x=(.083+j*.147)
        val z=-3.52+.26*abs(sin(.83*x))+.18*cos(4.79*x)
        val end=1.89+.147*x+.526*sq(cos(x*2.34))+.91*sm(1.21,3.51,x)+2.90*sm(2.29,4.31,x)
        val p=V(x*side,.61,z)
        val r=.066
        val q=V(p.x,end,z)
        val mat=if(j%5==0)m else silver
        rod(p,p+Y*.58,r*.29,mat,13,r)
        rod(p+Y*.57,q,r,mat,14)
        rod(q,q+Y*.043,r*1.025,bronze,14)
        rod(q+Y*.043,q+Y*.071,.058,black,14)
        box(p+V(.0,.69,.057),.081,.127,.03,ebony)
        box(p+V(.0,.761,.067),.099,.013,.043,gold)
        rod(p+Y*.88,p+Y*.921,.078,m,14)
        if(j%6==4) {
            val b=q+Y*.104
            rod(b-Y*.118,b+Y*.23,.074,m,12,.003)
            ball(b+Y*.18,.038,gold,8)
        }
    }
    for(j in 0 until 5){
        val q=V((.883+j*.89)*side,1.19,-3.08)
        val h=1.07+.39*j+.31*j*j*.26
        box(q+Y*(h*.5),.132,h,.157,ebony,.023)
        lathe(q+Y*h,Y,bronze,16,.0,.103,.07,.119,.22,.052,.28,.083,.42,.0)
    }
}
private fun Stage.candle(p:V,h:Double,s:Double) {
    val r=h*.096
    val q=p+Y*h
    val wax=Mat(0xffdfa2,.10,4,.0,s*.42+.068,stone)
    rod(p,q,r,wax,12)
    rim(q,r*.92,.009,wax,14,Y,5)
    val flame=q+Y*(s*.13)
    rod(q,q+Y*.041,.008,black,7)
    if(s>.002){
        val c=flame+X*(.019*sin(45*t+h*36))
        egg(c,.044*s,.127*s,.044*s,lit(0xffab3a,2.98),8)
        glow(flame+Z*.049,.28*s,0xff9239,.76)
        glow(flame+Z*.083,.66*s,0xff5010,.078)
    }
}
fun Stage.chapel() {
    val motion=sm(.0,1.0,t)
    val bright=sm(.24,.83,t)
    lens(V(.52-.68*motion,1.45+1.08*motion,7.94-4.02*motion),V(.0,3.39+1.57*motion,-4.36),51.7-1.45*motion,.028-.034*motion,.224,10.72-2.15*motion)
    light(V(1.06,7.10,-7.96),V(-.36,.16,1.63),15.4,rgb(0xffb84f,.38+3.83*bright),rgb(0x9daaff,.184),rgb(0xff9159,.106))
    lamp(V(-2.46,3.13,.28),0xff6f24,6.46,1.17)
    lamp(V(2.27,3.4,-1.78),0xffa942,6.24,1.26)
    lamp(V(.0,5.74,-4.12),0xff8d36,2.14+9.88*bright,1.34)
    exposure=.834;vignette=.64;bloom=.188;contrast=1.033;haze=rgb(0x482248,.34);air=.014
    rayColor=rgb(0xffb858,.018*bright);rayStart=.89;rayEnd=14.3
    val center=V(.0,5.86,-6.1)
    annulus(center,2.52,14.0,darkStone,112)
    rose(center+Z*.05,2.56,.36+.97*bright)
    for(j in 0..3){
        val a=(j-1.5)*.91
        val q=center+V(a,.66*sin(a*3),.45)
        beam(q,q+V(-4.74,-6.09,8.99),.07+.14*rr(j),.67,intArrayOf(0xff832e,0xffc973,0xa6bfff,0x9567ff)[j],.288*bright)
    }
    val shine=(.04+.96*sm(.47,.882,t))
    glow(center+Z*.96,3.24,0xffd982,.147*shine,3)
    glow(center+Z*.96,.96,0xffc736,.31*shine)
    val floor=Mat(0x786352,.42,5,.26,.0,marble)
    plate(V(.0,.0,.0),X*8.0,Z*9.0,floor)
    plate(V(.0,.022,1.69),X*1.65,Z*5.46,velvet)
    for(k in 0..2) {
        val q=V(.0,.127+.222*k,-3.83-.372*k)
        box(q,10.23,.23,4.14,sandstone,.026)
        box(q+V(.0,.086,2.09),10.30,.071,.14,gold,.017)
    }
    box(V(.0,.99,-3.71),9.8,.86,1.28,ebony,.048)
    for(j in 0..33) {
        val q=V(-4.84+.294*j,.916,-3.063)
        box(q,.208,.363,.061,oak,.019)
        box(q+Z*.049,.113,.215,.024,bronze,.009)
    }
    box(V(.0,1.211,-3.0),9.98,.084,.312,bronze,.041)
    for(i in -1..1 step 2){
        val s=i.toDouble()
        pipes(s)
        foldedWing(s)
        box(V(5.81*s,4.93,.0),.32,11.35,14.32,darkStone)
        for(j in 0 until 5) {
            val p=V(s*4.94,.0,-4.96+j*2.42)
            lathe(p,Y,sandstone,18,.0,.616,.31,.59,.39,.48,.52,.44,.66,.36,5.61,.32,5.74,.51,5.99,.57,6.12,.43,10.08,.39)
            for(a in 0..7) {
                val d=V(cos(a*TAU/8),.0,sin(a*TAU/8))*.334
                rod(p+d+Y*.44,p+d+Y*5.73,.071,chalk,9)
            }
            for(k in 0..2)rim(p+Y*(5.69+k*.19),.486,.045,bronze,19,Y)
            for(k in 0..2){
                path(24,.137,if(k==0)bronze else sandstone,9){u->V(s*(4.96-k*.18)*cos(u*PI*.5),5.79+(4.53-k*.142)*sin(u*PI*.5),p.z)}
            }
        }
        for(j in 0 until 7){
            val strike=sm(.28+.064*j,.339+.064*j,t)
            val base=V(s*(2.26+.176*sin(.92*j)),.0,-2.15+j*1.46)
            val h=1.39+.191*cos(j*1.39)
            lathe(base,Y,bronze,18,.0,.37,.09,.42,.21,.21,.33,.11,h*.78,.074,h*.83,.16,h*.91,.065,h,.12)
            for(k in -2..2) {
                val b=base+V(.237*k,h+.18*(2-abs(k)),.0)
                val q=base+Y*(h*.7)
                wire(q,q+V(.31*k,.10,.0),b-Y*.23,b,.027,gold,12,6)
                rod(b,b+Y*.053,.111,bronze,10)
                candle(b+Y*.057,.51+.12*rr(j*133+k),strike)
            }
        }
        for(j in 0..2)box(V(s*(1.37+.044*j),.029,1.69),.018,.009,10.9,gold)
    }
    for(i in 0..14) {
        val x=-1.41+.2*i
        val p=V(x,1.402,-2.91)
        candle(p,.25+.15*rr(i+72),sm(.29+.009*abs(i-7),.373+.009*abs(i-7),t))
    }
    drift(841,1308,V(-4.27,.28,-5.83),V(4.81,8.32,2.72),0xffb452,.49,.013,.61)
}
