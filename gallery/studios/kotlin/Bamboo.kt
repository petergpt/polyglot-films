import kotlin.math.*

private val cane by lazy {Mat(0x829445,.28,5,.23,.0,walnut,1.27)}
private val node by lazy {Mat(0xb4ab58,.26,5,.27,.0,steel)}
private val charred by lazy {Mat(0x402823,.28,4,.29,.0,walnut)}
private val moss by lazy {Mat(0x557834,.12,3,.03,.0,rust,.618)}
private val granite by lazy {Mat(0x7b8079,.11,3,.048,.0,rust,.88)}
private val scarlet by lazy {Mat(0xca371c,.31,5,.12,.0,walnut,.71)}
private val mapleTones=intArrayOf(0x9b150e,0xcf3012,0xe74811,0xff6c12,0xffa42b,0xc92211,0x7b2816,0xee8b21)
private val foliage by lazy {Array(8){Mat(mapleTones[it],.11,4,.0,.13,stone,.84)}}
private fun Stage.bamboo(a:V,b:V,r:Double,k:Int) {
    rod(a,b,r,cane,17,cap=false)
    val d=(b-a).unit()
    for(j in 0 until k){
        val p=at(a,b,(j+.5)/k)
        rod(p-d*(r*.13),p+d*(r*.13),r*1.06,node,17)
        rim(p-d*(r*.127),r*.995,r*.069,charred,18,d,5)
    }
    rim(b,r,.007,node,21,d,5)
    rim(a,r,.007,node,21,d,5)
    disk(b-d*.019,r*.93,charred,19,d)
    disk(a+d*.019,r*.93,charred,19,d)
}
private fun Stage.mapleLeaf(p:V,r:Double,m:Mat,angle:Double,tumble:Double) {
    pose(p,ry=angle,rx=tumble) {
        for(j in -3..3) {
            val a=j*.601
            val d=V(sin(a),.0,cos(a));val e=V(cos(a),.0,-sin(a))
            val h=r*(1-.15*abs(j));val w=r*.124
            val q=d*(h*.48)+Y*(.048*r)
            face(O,q+e*w,d*h+Y*(.162*r),q-e*w,m)
        }
        rod(-Z*(r*.51),Z*(r*.16),.003,bronze,4)
    }
}
private fun Stage.maple(p:V,seed:Int) {
    val q=p+V(.46,2.91,.22)
    wire(p,p+V(-.69,1.27,.17),q+V(.34,-1.07,.31),q,.238,charred,17,9,.122)
    for(i in 0..21) {
        val j=seed+131*i
        val a=TAU*rr(j);val d=V(cos(a),.0,sin(a))
        val b=q+d*(.716+rr(j+3)*1.99)+Y*(rr(j+51)*2.213-.913)
        val start=at(p,q,.561+rr(j+13)*.34)
        wire(start,start+d*.72+Y*.52,b-Y*.853,b,.103,charred,8,6,.012)
        for(k in 0..16) {
            val s=j+721*k
            val x=V(.943*(rr(s)-.5),.546*(rr(s+71)-.5),1.13*(rr(s+593)-.5))
            val c=b+x
            val r=.143+.287*rr(s+884)
            val m=foliage[(rr(s+21)*7.99).toInt()]
            if(k%3==0)egg(c,r,.147,r*.88,m,7,4)
            for(l in 0..4) {
                val q=c+V(.552*(rr(s+l)-.5),.17*(rr(s+l+27)-.5),.553*(rr(s+l+79)-.5))
                val a=TAU*rr(s+3*l)
                val d=V(cos(a),.0,sin(a))
                val e=V(-sin(a),.0,cos(a))
                val tip=q+d*(.228+.12*rr(s+l*7))+Y*(.13*sin(a+3.6*t))
                face(q,q+d*.133+e*.112+Y*.043,tip,q+d*.124-e*.098+Y*.065,m)
            }
        }
    }
}
private fun Stage.stoneLight(p:V) {
    lathe(p,Y,granite,8,.0,.0,.0,.417,.13,.44,.17,.32,.21,.231,.30,.144,.921,.117,1.03,.283,1.078,.423,1.151,.407)
    val q=p+Y*1.19
    rod(q,q+Y*.383,.264,lit(0xffb350,2.41),6)
    for(j in 0..5){
        val x=V(sin(TAU*j/6),.0,cos(TAU*j/6))*.297
        rod(q+x-Y*.047,q+x+Y*.456,.063,granite,7)
    }
    rim(q,.27,.033,granite,6,Y)
    val top=q+Y*.39
    lathe(top,Y,granite,8,.0,.268,.073,.611,.127,.567,.181,.328,.31,.112,.381,.068)
    lathe(top,Y,moss,8,.121,.59,.16,.538,.218,.32,.321,.134)
    ball(top+Y*.413,.137,granite,16)
    glow(q+V(.0,.18,.311),.722,0xff7b27,.52)
}
private fun swingTime(t:Double)=sm(.51,.626,t)*sm(.81,.679,t)
private fun drainAngle(t:Double)=.287-.693*swingTime(t)+.038*sin(101*t)*pulse(.784,.953,t,.053)
private val pivot=V(1.286,.591,-1.189)
private fun drainAt(t:Double)=pivot-X.rz(-drainAngle(t))*1.017
private fun Stage.fountain() {
    // The receiving tube pivots on brass pins. Water leaves its low end during the dump.
    val q=pivot+V(.14,1.182,-.14)
    val tip=V(.358,1.273,-1.192)
    bamboo(q-Y*1.71,q,.087,4)
    bamboo(q-Y*.293,tip,.082,2)
    wire(q-Y*.118,q+X*.018,q+Y*.049,q+V(.0,.067,.029),.028,charred,7,5)
    for(i in 0..4)rim(q-Y*(.261+i*.027),.092,.012,charred,18,Y,5)
    for(i in intArrayOf(-1,1)){
        val p=pivot+Z*(i*.156)
        bamboo(p-Y*.61,p+Y*.113,.074,2)
    }
    rod(pivot-Z*.275,pivot+Z*.275,.042,bronze,14)
    val a=drainAngle(t)
    val d=X.rz(-a)
    val end=drainAt(t)
    bamboo(end,pivot+d*.583,.115,4)
    for(i in 0..6)rim(pivot+d*(.119+i*.023),.123,.012,charred,16,d,5)
    val water=Mat(0x70bdcc,.78,6,.41,.183)
    val q0=tip-X*.013
    val h=max(.0,tip.y-end.y-.081)
    path(19,.023,water,7,.014){u->q0+V(-.012-.029*u,-h*u*u,.011*sin(29*t+u*6))}
    for(j in 0 until 18) {
        val u=fract(j*.176+4.21*t)
        glow(q0+V(-.018-.026*u,-h*u*u,.012+.011*sin(29*t+u*6)),.011,0xdfffff,.687)
    }
    val s=swingTime(t)
    if(s>.092) {
        val start=end-Y*.039
        path(19,.067*s,water,8,.027*s){u->start+V(-.237*u,-start.y*u*u,.023*u*sin(31*t))}
    }
    for(j in 0..126){
        val u=fract(rr(j)*.997+t*(3.44+rr(j+31)))
        val birth=t-u*.22
        val r=swingTime(birth)
        if(r<.4)continue
        val a=TAU*rr(j*13+57)
        val q=drainAt(birth)-X*.182
        val v=V(cos(a),.0,sin(a))*(u*(.168+.182*rr(j+39)))+Y*(u*(1-u)*.71*rr(j+85))
        glow(V(q.x,.026,q.z)+v,.007+.015*rr(j),0xedfcff,.68*r,1)
    }
}
private fun Stage.river() {
    val g=Mat(0x20382d,.09,3,.0,.0,stone)
    box(V(.0,-.156,-5.73),23.33,.49,5.27,moss)
    for(i in 0..38){
        val p=V(-6.29+i*.352,.093,-3.103+.47*sin(.87*i)+.27*rr(i+8))
        val r=.228+.561*rr(i*231)
        egg(p,r,.62*r,r,if(i%4==0)granite else g,10)
        egg(p+Y*(.38*r),r*.821,.31*r,.788*r,moss,9)
    }
    for(i in 0..69){
        val a=rr(i+71)*TAU
        val p=V(cos(a)*(2.722+.833*rr(i)),.0,sin(a)*2.517-.287)
        if(p.z>1.47)continue
        val r=.16+.25*rr(i+69)
        egg(p,r,r*.684,r*.81,if(i%3==1)moss else granite,9)
    }
    val lamp=V(-1.647,.071,-1.712)
    egg(lamp,.642,.233,.65,granite,13)
    stoneLight(lamp+Y*.102)
    egg(pivot-Y*.536,.546,.229,.418,moss,13)
    fountain()
    for(j in 0..2) {
        val p=V(-3.54+j*3.71,.089,-4.843-(j%2)*1.79)
        maple(p,540+j*336)
    }
    for(j in 0..53){
        val x=lerp(-10.8,10.8,rr(j+133))
        val p=V(x,.642+.91*rr(j+47),-8.6-1.52*rr(j+2))
        egg(p,.53+.47*rr(j+3),1.247+.731*rr(j+8),.661,if(j%3==0)foliage[3] else moss,10,6)
    }
    for(i in -24..24){
        val z=-6.34-rr(i+64)
        val x=.39*i
        bamboo(V(x,.0,z),V(x+.13*sin(i*.2),4.79,z),.083,6)
    }
    fun bridge(u:Double,z:Double)=V(-2.43+u*5.38,.391+.64*sin(PI*u),z)
    for(i in 0..38){
        val u=i/38.0
        val p=bridge(u,-3.298)
        pose(p,rz=.36*cos(u*PI)){box(O,.139,.094,.883,charred)}
    }
    for(z in doubleArrayOf(-3.718,-2.873)) {
        for(j in 0..1)path(36,.047,scarlet,8){bridge(it,z)+Y*(.29+j*.19)}
        for(i in 0..11) {
            val p=bridge(i/11.0,z)
            rod(p,p+Y*.636,.053,scarlet,9)
            ball(p+Y*.655,.067,bronze,8)
        }
    }
    for(i in 0 until 126) {
        val u=fract(rr(i*34)+t*(.47+.31*rr(i+49)))
        val p=V(lerp(-2.98,2.65,rr(i+197))+.37*sin(u*9+i),4.27*(1-u),lerp(-5.59,.19,rr(i+821))+.393*sin(u*11+i))
        mapleLeaf(p,.052+.071*rr(i*19),foliage[i%6],u*TAU+i,1.814*sin(12*u+i))
    }
}
private fun Stage.koi(seed:Int,c:Int) {
    val red=Mat(c,.34,5,.04,.062)
    val pale=Mat(0xf8e2c2,.36,5,.13,.092)
    val fin=Mat(tint(c,0xffbf79,.42),.29,5,.16,.053)
    val phase=TAU*t*2.62+seed
    fun p(u:Double)=V((u-.51)*.73,.0,.137*sq(1-u)*sin(phase-4*u))
    fun r(u:Double)=cat(u,.003,.033,.053,.076,.104,.111,.115,.109,.0)
    var last=arrayOfNulls<Vertex>(14)
    for(i in 0..24){
        val u=i/24.0
        val a=p(u);val rad=r(u)
        val row=arrayOfNulls<Vertex>(14)
        for(j in 0..13){
            val v=TAU*j/13;val d=V(.0,cos(v),sin(v))
            val q=a+d*V(.0,rad*.69,rad)
            row[j]=point(q,d,u,v)
            val m=if(noise(u*4,v*.62,seed)>.469)red else pale
            if(i>0&&j>0)quad(last[j-1]!!,last[j]!!,row[j]!!,row[j-1]!!,m)
        }
        last=row
    }
    for(s in intArrayOf(-1,1)){
        val q=p(.61)+Z*(s*.087)
        val a=V(-.097,.0,s*.106)
        face(q,q+a*.75,q+a-X*.048,q-X*.08,fin,Y)
        val b=p(.0);val c=b-X*.152+Z*(s*.093+.026*sin(phase))
        face(b,p(.22),c+X*.072,c,fin,Y)
        ball(p(.91)+V(.0,.025,.067*s),.014,black,8)
    }
}
private fun Stage.teaRoom() {
    val shift=.509+2.359*sm(.0,.423,t)
    val paper=Mat(0xf6cf92,.079,4,.0,.451,linen,.82,false)
    for(i in intArrayOf(-1,1)) {
        val x=i*shift
        val c=V(x+i*1.682,1.216,1.478)
        box(c,3.431,2.852,.078,paper)
        for(j in 0..9) {
            val p=c+V((j-4.5)*.3812,.0,.079)
            box(p,if(j==0||j==9).083 else .039,2.832,.089,if(j==0||j==9)charred else oak)
        }
        for(j in 0..6) {
            val p=c+V(.0,(j-3)*.451,.086)
            box(p,3.457,.051,.093,oak)
        }
        val handle=V(x+.148*i,1.081,1.608)
        rod(handle-Y*.191,handle+Y*.191,.036,bronze,14)
        for(j in intArrayOf(-1,1)) {
            val b=handle+Y*(j*.19)
            rod(b,b-Z*.122,.027,bronze,11)
        }
    }
    for(j in 0..5) {
        val p=V(.0,.072,1.23+.264*j)
        box(p,9.3,.21,.259,if(j%3==1)oak else charred,.017)
    }
    for(s in intArrayOf(-1,1)) {
        val q=V(s*2.414,1.71,1.133)
        box(q,.169,3.49,.19,charred)
        lantern(q-Y*.342+Z*.185,.143,.441,0xff9129,1.31,bronze)
    }
    val a=V(-.902,.181,1.928)
    box(a,.891,.076,.535,charred,.023)
    teaCup(a+V(-.138,.041,.0),.124,china,turquoiseB)
    steam(a+V(-.138,.198,.0),.47,.056,367,.047)
}
private val turquoiseB by lazy {Mat(0x34545e,.31,5,.19,.0,stone)}

private fun Stage.gardenCamera() {
    val advance=sm(.079,.98,t)
    val open=sm(.0,.418,t)
    val eye=V(-.45+1.07*advance,1.317+.37*advance,4.86-3.361*advance)
    val target=V(-.047+.505*advance,.758-.423*advance,-1.151+.292*advance)
    lens(eye,target,40.361+4.9*advance,.015*cos(t*6.35),.344,(target-eye).len())
    light(V(-2.417,6.692,-3.167),V(.0,.261,-.316),10.7,rgb(0xffdab2,1.983),rgb(0x90c8e4,.47),rgb(0xff9b45,.16))
    lamp(V(-1.621,1.628,-1.228),0xff9129,1.083,.61)
    lamp(V(1.942,2.194,.36),0xffb462,1.418,.811)
    deep=rgb(0xffd7b1,1.07);haze=rgb(0xffcea1,.442);air=.069;fogStart=3.261
    exposure=.752;contrast=1.063;vignette=.698;bloom=.19
}
fun Stage.bambooRoom() {
    gardenCamera()
    river();teaRoom()
    plate(V(.0,-.362,.0),X*8.63,Z*8.776,Mat(0x113f42,.19,4,.14,.047,stone,1.33))
    for(i in 0 until 4) {
        val u=t*1.38+i*PI*.5/1.63+.31
        val p=V(.183+.986*sin(u*1.63),-.131-.029*i,-.545+.572*cos(1.63*u))
        pose(p,ry=1.63*u){
            koi(i*57,intArrayOf(0xf0450d,0xffc327,0xf07e23,0xcb260f)[i])
        }
    }
}
// A second camera below the surface captures an inverted garden. Rays that reach the water
// before any solid object blend that reflection over the fish, with a travelling ripple normal.
private var reflected: Stage?=null
fun Stage.mirrorPond() {
    val w0=max(2*w/5,144);val h0=max(2*h/5,81)
    if(reflected?.w!=w0||reflected?.h!=h0)reflected=Stage(w0,h0)
    val pool=reflected!!
    pool.reset(t)
    pool.gardenCamera()
    pool.ao=.0
    pool.shadows=false
    val flip=V(1.0,-1.0,1.0)
    pool.eye=eye*flip;pool.up=up*flip;pool.right=right*flip;pool.dir=dir*flip
    pool.river();pool.shade();pool.sprites()
    val center=drainAt(.632)-X*.161
    val time=t
    val gain=pulse(.549,1.067,t,.089)
    for(y in 0 until h){
        val ry=(.5*h-.5-y)/f
        val z0=dir+up*ry
        for(x in 0 until w){
            val i=x+y*w
            val rx=(x+.5-.5*w)/f
            val dy=z0.y+right.y*rx
            if(dy>-.002)continue
            val d=-eye.y/dy
            if(d*depth[i]>=1.0)continue
            val qx=eye.x+d*(z0.x+right.x*rx)
            val qz=eye.z+d*(z0.z+right.z*rx)
            if(qz< -4.156||qz>1.27||abs(qx)>4.319)continue
            val r=sqrt(sq(qx-center.x)+sq(qz-center.z))
            val u=sin(44*r-42*time)
            val amp=gain*sm(.0,.199,r)*sm(.65,.0,abs(r-3.26*(time-.536)))
            val off=(.015*sin(qz*21+time*6.673)+.013*sin(qx*12.44-qz*9.82+time*4.827)+.109*u*amp)
            val fx=((x.toDouble()/w+.002*sin(qx*21+time*8.1))*w0).coerceIn(.0,w0-1.01)
            val fy=((y.toDouble()/h+.44*off)*h0).coerceIn(.0,h0-1.01)
            val j=fx.toInt();val k=fy.toInt()
            val ax=(fx-j).toFloat();val ay=(fy-k).toFloat()
            val e=j+k*w0
            fun sample(a:FloatArray):Float {
                val b=a[e]+ax*(a[e+1]-a[e])
                val c=a[e+w0]+ax*(a[e+w0+1]-a[e+w0])
                return b+ay*(c-b)
            }
            val fac=(.154+.41*sq(1.0+dy)+.073*amp).coerceIn(.13,.551).toFloat()
            val sparkle=(max(.0,u-.737)*.57*amp).toFloat()
            red[i]=red[i]*(1-fac)+sample(pool.red)*fac+sparkle
            green[i]=green[i]*(1-fac)+sample(pool.green)*fac+.93f*sparkle
            blue[i]=blue[i]*(1-fac)+sample(pool.blue)*fac+.71f*sparkle
        }
    }
}
