import kotlin.math.*

private val porcelain by lazy {Mat(0xffe6d1,.32,6,.04,.024,stone,1.12)}
private val taffeta by lazy {Mat(0x256bb3,.47,6,.17,.041,linen)}
private val silkRose by lazy {Mat(0xcb4b73,.39,6,.16,.09,linen)}
private val ebonyHair by lazy {Mat(0x34212e,.48,5,.34,.0,walnut)}
private val silkIvory by lazy {Mat(0xfef1cc,.36,5,.16,.052,stone)}
private val tights by lazy {Mat(0xffddcf,.17,4,.02,.036,stone)}
private val roseGold by lazy {metal(0xeab472,5)}
private fun Stage.portrait() {
    // A turned porcelain head with a sculpted ridge, chin, eyelids and cheeks.
    fun skin(u:Double,v:Double):V {
        val a=(u-.5)*TAU
        val y=(v-.5)*.306
        val r=sqrt(max(.0,1.0-sq(2*v-1)))
        val x=r*sin(a)*.119*(.78+.22*sm(.0,.49,v))
        val z=r*cos(a)*.118+.017*(1-v)
        val nose=.027*exp(-sq(x/.019)-sq((y+.022)/.041))*sm(.0,.067,z)
        val cheek=.012*exp(-sq((abs(x)-.061)/.033)-sq((y+.026)/.033))*sm(.0,.078,z)
        return V(x,y,z+nose+cheek)
    }
    grid(58,35,porcelain){u,v->
        val p=skin(u,v)
        val n=((skin(u+.003,v)-p) cross (skin(u,v+.003)-p)).unit()
        point(p,n,u,v)
    }
    for(s in intArrayOf(-1,1)){
        val side=s.toDouble()
        egg(V(side*.108,-.014,.006),.019,.033,.017,porcelain,12)
        ball(V(side*.116,-.042,.017),.012,gold,9)
        ball(V(side*.116,-.059,.017),.012,silkIvory,9)
        path(13,.0032,ebonyHair,5,.001){
            val p=skin(.5+side*(.032+.081*it),.49-.017*sin(it*PI)+.023*it)
            p+Z*.002
        }
        path(12,.0026,ebonyHair,5,.0007){
            skin(.5+side*(.032+.088*it),.55+.027*sin(it*PI)+.015*it)+Z*.002
        }
    }
    path(12,.0041,silkRose,6,.0021){u->skin(.468+u*.064,.276-.010*sin(PI*u)) + Z*.002}
    val p=V(.0,.049,-.017)
    egg(p,.124,.126,.126,ebonyHair,29)
    egg(V(.0,.13,-.114),.087,.081,.082,ebonyHair,19)
    rim(V(.0,.123,-.089),.074,.009,gold,23,Z,7)
    for(i in 0..19) {
        val a=TAU*i/20
        val d=V(cos(a),.0,sin(a))
        val q=d*.119+V(.0,.069,-.014)
        wire(q,q+d*.018+Y*.115,p+Y*.127,V(.0,.13,-.119),.004,ebonyHair,12,5)
    }
    rim(V(.0,.09,-.008),.117,.007,gold,38,Y,6)
    for(i in -3..3) {
        val a=i*.242
        val p=V(.117*sin(a),.093,.117*cos(a)-.006)
        val top=p+Y*(.071-.011*abs(i))
        rod(p,top,.009,gold,7,.003)
        ball(top,.009,if(i%2==0)taffeta else silkIvory,8)
    }
}
private fun Stage.limb(a:V,b:V,r0:Double,r1:Double,r2:Double,m:Mat) {
    val d=(b-a).unit()
    val h=(b-a).len()
    lathe(a,d,m,14,.0,r0*.71,.067*h,r0,.267*h,r1,.509*h,.74*r1+.26*r2,.873*h,r2, h,r2*.93)
}
private fun Stage.shoe(a:V,d:V,shin:V) {
    val z=if(abs(d dot X)<.98)(X cross d).unit() else Z
    val x=(d cross z).unit()
    axes(a,x,d,z) {
        egg(Y*.083,.045,.109,.051,silkRose,18)
        egg(Y*.149,.043,.048,.044,Mat(0xe38a85,.27,4,.0),16)
        rod(Y*.168,Y*.197,.033,silkRose,17,.032)
        rim(Y*.053,.044,.006,roseGold,16,Y,5)
    }
    for(i in intArrayOf(-1,1)) {
        val u=i.toDouble()
        path(18,.009,silkRose,5){
            val angle=it*PI*2.4*u
            val u1=shin.ortho().unit();val v1=(u1 cross shin).unit()
            a-shin*(it*.168)+(u1*cos(angle)+v1*sin(angle))*(.037+.012*it)
        }
    }
}
private fun Stage.hand(a:V,d:V,s:Double) {
    val x=(d cross Z).unit();val z=(x cross d).unit()
    axes(a,x,d,z) {
        egg(Y*.034,.029,.057,.015,porcelain,13)
        for(i in 0..3){
            val x=(i-1.5)*.012
            val l=doubleArrayOf(.037,.046,.047,.043)[i]
            val q=V(x,.069,.0)
            val r=q+V(x*.25-.006*s,l,.008)
            rod(q,r,.006,porcelain,6,.004)
            ball(r,.0039,porcelain,6)
        }
        rod(V(-.013*s,.031,.0),V(-.046*s,.066,.012),.011,porcelain,8,.006)
    }
}
private fun Stage.tutu(turn:Double,extension:Double) {
    for(layer in 0 until 4) {
        val r=.414+.021*layer
        fun cloth(u:Double,v:Double):V {
            val a=TAU*u-.042*turn*v*v
            val fold=sin(16*a+v*.68+layer*.61)
            val rad=.098+r*v+.021*fold*v
            val back=sm(.36,1.0,-sin(a))*extension
            val y=.202-.036*layer-(.046+.027*layer)*v-.103*v*v+v*(.022*fold+.027*cos(5*a+12*t))+.129*back*v
            return V(rad*cos(a),y,rad*sin(a))
        }
        val m=if(layer%2==0)silkIvory else taffeta
        grid(114,7,m){u,v->
            val q=cloth(u,v)
            val n=((cloth(u+.001,v)-q) cross (cloth(u,v+.001)-q)).unit()
            point(q,n,u*2,v)
        }
        path(113,.009,if(layer==0)roseGold else silkIvory,6){cloth(it,1.0)}
        if(layer==0) {
            for(i in 0..31) {
                val u=(i+.5)/32
                val p=cloth(u,.914)+Y*.014
                ball(p,.013,roseGold,8)
                path(9,.006,taffeta,5){a->cloth((i+a)/32,.682+.17*sin(PI*a))+Y*.013}
            }
        }
    }
}
private fun Stage.figure(phase:Double) {
    val extend=sm(.131,.434,t)*sm(.989,.694,t)
    val gather=sm(.0,.42,t)
    val finish=sm(.679,1.014,t)
    val ankle=V(.0,.195,.0)
    val knee=V(.017,.667,.006)
    val hip=V(.013,1.118,-.036)
    val waist=V(.083,1.131,-.034)
    shoe(ankle,-Y,Y*-1.0)
    limb(ankle,knee,.037,.056,.053,tights)
    limb(knee,hip,.057,.079,.095,tights)
    ball(knee,.054,tights,13)
    val p=waist+V(.071,-.011,-.012)
    val bend=.213+.87*sin(PI*gather)*(1-.56*extend)+.17*finish
    val high=.14+1.396*extend
    val out=.178+.22*(1-extend)+.081*finish
    fun ray(a:Double)=V(sin(out),-cos(a)*cos(out),-sin(a)*cos(out))
    val b=p+ray(high)*.46
    val lower=ray(high+bend)
    val c=b+lower*.463
    limb(p,b,.098,.092,.053,tights)
    limb(b,c,.053,.062,.032,tights)
    ball(b,.055,tights,13)
    shoe(c,lower,lower)
    pose(waist,rx=.342*extend-.029,rz=.043-.123*finish) {
        egg(Y*.016,.166,.149,.108,taffeta,22)
        tutu(phase,extend)
        fun torso(u:Double,v:Double):V {
            val a=TAU*u
            val x=cat(v,.145,.151,.111,.091,.113,.151,.164,.167,.039)
            val z=cat(v,.11,.128,.089,.074,.08,.103,.117,.099,.059)
            return V(x*cos(a),.037+v*.534,z*sin(a))
        }
        grid(38,21,taffeta){u,v->
            val p=torso(u,v)
            point(p,((torso(u+.002,v)-p) cross (torso(u,v+.002)-p)).unit(),u,v)
        }
        for(i in 0..7) {
            path(11,.005,roseGold,5){v->torso((i+.5)/8,v)*V(1.027,1.0,1.027)}
        }
        for(i in 0..2)rim(Y*(.194+.021*i),.113-.005*i,.009,roseGold,22,Y,6)
        for(i in 0..6){
            val q=torso(.25,.47+i*.073)
            ball(q,.011,gold,9)
        }
        val neck=V(.0,.552,.0)
        rod(neck,neck+Y*.118,.053,porcelain,17,.046)
        rim(neck+Y*.012,.052,.009,gold,22,Y,6)
        pose(neck+Y*.203,rx=-.087-.252*extend+.21*finish,ry=-.492+.561*extend+.46*finish,rz=.09*sin(7*t)){
            portrait()
        }
        for(i in intArrayOf(-1,1)){
            val s=i.toDouble()
            val a=V(.154*s,.482,.0)
            val angle=-.99+1.18*gather+(if(i<0).172 else -.422)*extend+1.047*finish
            val swing=.19+(if(i<0)1.213 else -1.018)*extend+.13*finish
            fun arm(e:Double,az:Double)=V(s*cos(e)*cos(az),sin(e),sin(az)*cos(e))
            val d=arm(angle,swing)
            val elbow=a+d*.279
            val g=arm(angle+.163+.42*finish+.21*extend,swing+.24)
            val wrist=elbow+g*.243
            ball(a,.069,taffeta,16)
            limb(a,elbow,.055,.057,.034,porcelain)
            rim(a+d*.042,.056,.009,roseGold,16,d,6)
            ball(elbow,.035,roseGold,12)
            limb(elbow,wrist,.036,.04,.019,porcelain)
            rim(wrist-g*.017,.022,.006,roseGold,14,g,5)
            hand(wrist,arm(angle+.14+.412*finish,swing+.18),s)
        }
    }
}
private fun Stage.musicBox(rotation:Double) {
    val wood=Mat(0x70302b,.48,5,.29,.0,walnut)
    val turquoise=Mat(0x073f4c,.48,6,.39,.0,etched)
    box(V(.0,-1.136,.0),9.12,.15,6.363,wood,.03)
    lathe(-Y*1.047,Y,wood,73,.0,.0,.0,1.361,.061,1.407,.155,1.391,.253,1.221,.34,1.207)
    rim(-Y*.879,1.362,.034,roseGold,66,Y)
    rod(-Y*.812,-Y*.236,1.112,turquoise,52,cap=false)
    for(i in 0..15){
        val a=TAU*i/16
        pose(ry=a){
            val p=Z*1.139-Y*.541
            rod(p-Y*.265,p+Y*.264,.031,roseGold,9)
            for(s in intArrayOf(-1,1)) {
                val q=p+Y*(s*.171)
                rim(q,.061,.012,bronze,14,Z,5)
                ball(q,.028,roseGold,8)
            }
            gear(p+X*.214+Z*.041,.193,.029,14,(if(i%2==0)1 else -1)*rotation+.16*i,if(i%2==0)roseGold else bronze,5,bronze)
        }
    }
    rod(-Y*.263,-Y*.188,1.367,wood,72)
    rim(-Y*.181,1.337,.041,roseGold,69,Y)
    washer(-Y*.124,1.019,1.286,.077,turquoise,64,Y)
    pose(ry=rotation){
        rod(-Y*.183,-Y*.014,1.042,roseGold,74)
        disk(-Y*.011,1.043,taffeta,72,Y)
        for(i in 0..3)rim(-Y*.014,.672+.092*i,.011,roseGold,64,Y,6)
        for(i in 0..27) {
            val d=V(cos(i*TAU/28),.0,sin(i*TAU/28))
            val q=d*.814
            ball(q,.027,silkIvory,9)
            bar(d*.18,d*.61,.012,.012,roseGold,Y)
        }
        rod(-Y*.039,Y*.024,.028,roseGold,12)
        figure(rotation)
    }
    val p=X*1.196-Y*.526
    pose(p,rx=-rotation*1.414){
        rod(O,X*.62,.071,gold,15)
        for(k in intArrayOf(-1,1))rim(X*.677+Y*(.146*k),.153,.043,roseGold,24,Z)
    }
}
private fun Stage.atelier() {
    val wall=Mat(0x23545c,.23,3,.12,.0,linen)
    box(V(.0,1.61,-3.271),12.38,8.66,.36,wall)
    for(j in -4..4) {
        val x=j*1.31
        val p=V(x,1.543,-2.941)
        box(p,.064,6.112,.174,bronze)
        for(i in 0..2){
            val q=p+V(.64,.51*i-.56,.034)
            val r=if(i==1).331 else .211
            gear(q,r,.041,28,(if(i==1)1.3 else -2.11)*t+x,if(j%2==0)bronze else roseGold,6)
        }
    }
    for(i in -1..1 step 2) {
        val x=2.31*i
        val p=V(x,1.038,-1.942)
        val clockCase=Mat(0x522c21,.28,4,.14,.0,walnut)
        val frame=p-Z*.334
        box(frame+Y*.08,.981,3.87,.261,clockCase,.073)
        box(frame+Y*.08+Z*.139,.784,3.76,.056,ebony,.072)
        for(j in -1..1 step 2) {
            val u=frame+V(.438*j,-1.84,.223)
            rod(u,u+Y*3.74,.037,bronze,14)
            ball(u+Y*3.76,.071,gold,12)
        }
        val bob=p+V(.294*sin(16*t+i*1.713),-1.478+.035*cos(32*t),-.05)
        rod(p-Z*.055,bob,.014,gold,11)
        rod(bob-Z*.061,bob+Z*.068,.186,bronze,25)
        rim(bob+Z*.069,.143,.021,roseGold,28)
        for(j in 0..3)rim(p-Z*(j*.05),.877+.041*j,.032,bronze,56)
        
        val r=if(i<0).939 else .816
        rod(p-Z*.247,p,r,ebony,48)
        disk(p+Z*.01,r*.937,ivory,63)
        rim(p,r*.939,.043,roseGold,56)
        ticks(p+Z*.021,r*.834,60,ebony)
        for(j in 0..11){
            val d=X.rz(TAU*j/12)
            ball(p+d*(r*.916)+Z*.033,.021,roseGold,8)
        }
        for(j in 0..1){
            val d=X.rz(2.14+3.232*j+x-.157*t)
            val b=p+Z*(.03+j*.02)
            rod(b-d*.112,b+d*(.49+j*.183),.036,ebony,9,.009)
        }
        rod(p,p+Z*.089,.071,bronze,13)
        for(j in 0..6){
            val h=.26+.28*rr(j+17*i)
            val q=V(i*(1.656+j*.245),-1.062,-1.46+rr(j+11))
            rod(q,q+Y*h,.129,if(j%2==0)taffeta else silkRose,19)
            for(k in 0..1)rod(q+Y*(k*h-.013),q+Y*(k*h+.013),.167,oak,16)
        }
        val q=V(x,-1.04,.0)
        tableLamp(q,.418,roseGold,0xffbc59)
        glow(q+V(.0,1.242,.435),1.192,0xff9146,.248)
        for(j in 0..9) {
            val a=V(.96*i,2.65+.208*sin(j*.57),-2.191)
            val q=a+X*(j*.248*i)
            ball(q,.041,lit(0xffbd46,1.89),8)
            glow(q+Z*.051,.279,0xff9623,.269)
        }
    }
}
fun Stage.porcelain() {
    val spin=.81*t+.192*sm(.0,.113,t)+.019*sin(23*t)
    val yaw=.145+TAU*spin
    val progress=sm(.0,1.0,t)
    val lift=sin(PI*t)
    lens(V(-.673+.899*progress,1.219+.566*lift,4.863-.892*lift),V(.12,.759+.303*lift,.0),40.6-4.2*lift,.061-.084*progress,.692,4.628-.734*lift)
    light(V(1.31,4.291,-2.673),V(.0,.762,.0),6.177,rgb(0xffdc94,2.15),rgb(0xa7dbff,.41),rgb(0xffb496,.18))
    lamp(V(2.27,.477,.148),0xff9246,2.543,.72)
    lamp(V(-2.36,.378,.149),0xffb658,2.311,.77)
    lamp(V(-1.147,2.79,1.59),0xffefde,2.652,.922)
    lamp(V(.04,1.21,-1.2),0x317af2,1.48,.726)
    exposure=.701;vignette=.692;contrast=1.056;bloom=.201;haze=rgb(0x704039,.246);air=.029;fogStart=3.862
    musicBox(yaw)
    atelier()
    drift(185,581,V(-3.214,-.861,-2.461),V(3.121,3.132,1.461),0xffca77,.557,.009,.541)
}
