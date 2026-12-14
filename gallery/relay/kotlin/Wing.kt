import kotlin.math.*

private const val SR=48000
private const val N=8*SR
private const val CUT=.75
private const val FRAMES=143.0/24
private const val TAU=2*PI
private fun sat(u:Double)=u.coerceIn(.0,1.0)
private fun sq(u:Double)=u*u
private fun mix(x:Double,y:Double,s:Double)=x+(y-x)*s
private fun smooth(a:Double,b:Double,x:Double):Double{
    val s=sat((x-a)/(b-a))
    return s*s*(3-2*s)
}
private fun bell(t:Double,c:Double,w:Double)=exp(-.5*sq((t-c)/w))
private fun frac(x:Double)=x-floor(x)
private fun filmTime(t:Double)=CUT+FRAMES*t
// Same integer sequence that assigns a departure and a path to each moth in the shot.
private fun key(i:Int):Double {
    var n=i*1103515245+123456789
    n=(n xor (n ushr 16))*0x7feb352d
    n=(n xor (n ushr 15))*-2073254261
    return ((n xor (n ushr 16)) ushr 8)*(1.0/16777216.0)
}
private class Grain(private var n:Int) {
    fun next():Double {
        n=n xor (n shl 13)
        n=n xor (n ushr 17)
        n=n xor (n shl 5)
        return n/2147483648.0
    }
}
// A light, damped resonator with a zero at each end of the audible band.
private class Mode(hz:Double,q:Double) {
    private val phi=TAU*hz/SR
    private val alpha=sin(phi)/(2*q)
    private val k=alpha/(1+alpha)
    private val f=2*cos(phi)/(1+alpha)
    private val g=(1-alpha)/(1+alpha)
    private var x1=.0;private var x2=.0
    private var y1=.0;private var y2=.0
    fun push(x:Double):Double{
        val y=k*(x-x2)+f*y1-g*y2
        x2=x1;x1=x;y2=y1;y1=y
        return y
    }
}
private class Scene {
    val left=DoubleArray(N)
    val right=DoubleArray(N)
    fun put(i:Int,x:Double,pan:Double){
        if(i !in 0 until N)return
        val u=pan.coerceIn(-.98,.98)
        left[i]+=x*sqrt(1-u)
        right[i]+=x*sqrt(1+u)
    }
    fun reflection(t:Double,level:Double,band:Double,balance:Double){
        val d=(t*SR).roundToInt()
        val a=1-exp(-TAU*band/SR)
        var l=.0;var r=.0
        val echoL=DoubleArray(N)
        val echoR=DoubleArray(N)
        for(i in d until N){
            l+=a*(right[i-d]-l);r+=a*(left[i-d]-r)
            echoL[i]+=l*level*sqrt(1-balance)
            echoR[i]+=r*level*sqrt(1+balance)
        }
        for(i in left.indices){left[i]+=echoL[i];right[i]+=echoR[i]}
    }
    // Set a common gain for both sides, remove subsonic content and close the file quietly.
    fun write(peak:Double){
        var high=.0
        for(buf in arrayOf(left,right)){
            var dc=.0
            val p=1-exp(-TAU*19/SR)
            for(i in buf.indices){
                dc+=p*(buf[i]-dc)
                val x=(buf[i]-dc)*smooth(.0,.014,i/SR.toDouble())*smooth(8.0,7.671,i/SR.toDouble())
                require(x.isFinite())
                buf[i]=x
                high=max(high,abs(x))
            }
        }
        require(high>.0)
        val scale=32767*peak/high
        val file=ByteArray(N*4)
        for(i in 0 until N){
            val l=(left[i]*scale).roundToInt()
            val r=(right[i]*scale).roundToInt()
            file[4*i]=l.toByte();file[4*i+1]=(l shr 8).toByte()
            file[4*i+2]=r.toByte();file[4*i+3]=(r shr 8).toByte()
        }
        java.io.FileOutputStream(java.io.FileDescriptor.out).use{it.write(file)}
    }
}

private data class Resonance(
    val ratio:Double, val strength:Double, val rise:Double, val decay:Double,
    val phase:Double=.0,val pan:Double=.0,val detune:Double=.0
)
private val plate=arrayOf(
    Resonance(1.0,.649,.00284,.514),
    Resonance(2.751,.252,.00161,.198,.16,.053),
    Resonance(5.382,.174,.00095,.106,.69,-.063),
    Resonance(8.886,.081,.00048,.046,.42,.021),
    Resonance(13.26,.047,.00047,.034,-.29,-.112),
    Resonance(18.47,.024,.00033,.019,.22,.127)
)
private val case=arrayOf(
    Resonance(1.0,.204,.026,.704,-.85,.043,.42),
    Resonance(1.0,.097,.046,.932,.821,-.124,-.834),
    Resonance(2.001,.111,.016,.416,.171,.159,.382),
    Resonance(2.747,.037,.011,.317,-.114,-.154,-.617),
    Resonance(3.997,.052,.008,.391,.094,.113,-.266),
    Resonance(2.002,.047,.121,.763,.682,.317,.836),
    Resonance(4.998,.025,.083,.333,-.327,-.312,.572),
    Resonance(6.007,.039,.013,.181,.592,-.207,-.83),
    Resonance(8.012,.011,.019,.376,.119,.567,1.481)
)
private fun Scene.strike(onset:Double,hz:Double,velocity:Double,pan:Double,id:Int) {
    val first=(onset*SR).roundToInt()
    val register=(440/hz).pow(.32)
    fun mode(r:Resonance,metal:Boolean) {
        val thinning=if(metal && r.ratio>1.0) .0043*sin(.0097*hz+1.342*r.ratio) else .0
        val f=r.ratio*hz*(1+thinning)+r.detune
        if(f>18400)return
        val attack=r.rise*register*(1.39-.58*velocity)
        val tau=r.decay*register*(.81+.21*velocity)
        val strength=velocity*r.strength*(if(metal&&r.ratio>1.1)velocity.pow(.89) else 1.0)
        val advance=TAU*f/SR
        val frames=min(N-first,(SR*tau*11).toInt())
        var amp=strength
        val fade=exp(-1.0/(SR*tau))
        var rising=1.0
        val approach=exp(-1.0/(SR*attack))
        val color=pan+r.pan
        for(k in 0 until frames){
            put(first+k,amp*(1-rising)*sin(advance*k+r.phase),color)
            amp*=fade;rising*=approach
        }
    }
    for(m in plate)mode(m,true)
    for(m in case)mode(m,false)
    val rng=Grain(376231+id*8737)
    val felt=Mode(2892+hz*.51,1.912)
    val wood=Mode(831.7+.16*hz,4.321)
    val shell=Mode(347.1+hz*.048,7.848)
    val click=Mode(4861.2+hz*.69,3.137)
    for(k in 0 until (SR*.12).toInt()){
        val t=k.toDouble()/SR
        val n=rng.next()
        val mallet=(felt.push(n)*.528+click.push(n)*.242)*exp(-t/.00494)
        val box=(wood.push(n)*1.019+shell.push(n)*1.263)*exp(-t/.0193)
        val hit=sin(TAU*(.427*hz*t+.578*(1-exp(-t/.0018))))*.163*exp(-t/.013)
        val pad=.253*sin(TAU*216.1*t+.041)*smooth(.0,.0017,t)*exp(-t/.018)
        // The felt key bottoms on the rail a few milliseconds after the strike.
        val k0=t-.0083-.0042*key(id+18)
        val catch=if(k0<.0).0 else
            (sin(TAU*647.7*k0)+.74*sin(TAU*1021.2*k0)+.35*sin(TAU*1603.2*k0))*
            .108*smooth(.0,.0008,k0)*exp(-k0/.012)
        val link=bell(t,.0322,.012)*sin(TAU*hz*2.014*t)*.042
        put(first+k,(mallet+box+hit+pad+catch+link)*smooth(.0,.00061,t)*velocity,pan*.72)
    }
}
private fun Scene.celesta(single:Boolean) {
    if(single)strike(.020,293.664768,.826,.0,7)
    else {
        val notes=intArrayOf(69,72,79,81,77,72)
        val start=doubleArrayOf(.0,1.5,2.0,3.5,4.0,6.0)
        val velocity=doubleArrayOf(.771,.648,.872,.751,.893,.713)
        for(i in notes.indices){
            val pitch=440.0*2.0.pow((notes[i]-69)/12.0)
            strike(CUT+start[i]*.75,pitch,velocity[i],(notes[i]-74)*.034,i)
        }
    }
    reflection(.00647,.104,4380.0,-.34)
    reflection(.01471,.077,3412.0,.45)
    reflection(.02129,.054,3011.0,-.21)
}

// Each page turns right to left. Its accelerated edge parts the air, then
// a brief series of curling creases reaches the spine before the sheet lands.
private fun Scene.leaf(j:Int){
    val a=filmTime(-.095+j*.076)
    val b=filmTime(.143+j*.076)
    val span=b-a
    val volume=doubleArrayOf(.843,1.0,.961)[j]
    val r=Grain(281491+j*143)
    val low=Mode(267.0+19*j,1.863)
    val mid=Mode(1195.0-116*j,1.272)
    val rasp=Mode(2942.0+412*j,1.771)
    val edge=Mode(6422.0+26*j,1.418)
    val first=max(0,(SR*a).toInt())
    val last=(SR*b).toInt()
    for(i in first until last){
        val sec=i.toDouble()/SR
        val u=(sec-a)/span
        val angle=smooth(.0,1.0,u)
        val press=sin(PI*u)
        val noise=r.next()
        val grain=.61+.34*sin(48.1*u+.536*j)+.223*sin(118.68*u+3.85*j)
        val fold=bell(u,.348+.014*j,.027)+bell(u,.817-.032*j,.037)*.81
        val w=(low.push(noise)*(.268+.327*fold)+mid.push(noise)*.118)*sq(press)
        val f=(rasp.push(noise)*.064+edge.push(noise)*.027)*(bell(u,.39,.148)+bell(u,.766,.076))
        val v=(w*grain+f)*smooth(CUT-.119,CUT+.023,sec)
        put(i,v*volume,.581*cos(angle*PI))
    }
    // A fan of tiny, non-periodic crinkles.
    for(k in 0..63){
        val seed=131*j+17*k+491
        val pos=.114+.819*key(seed)
        val time=a+span*pos
        val center=(SR*time).roundToInt()
        val pan=.54*cos(PI*smooth(.0,1.0,pos))+.119*(key(seed+2)-.5)
        val duration=.0015+.0082*sq(key(seed+3))
        val gain=volume*(.025+.202*sq(key(seed+7)))*sin(PI*pos)*smooth(CUT-.114,CUT+.018,time)
        val crisp=Mode(1930+5481*key(seed+8),1.121+2.7*key(seed+1))
        val damp=Mode(832+1371*key(seed+9),2.59)
        for(i in 0 until (SR*duration*5).toInt()){
            val x=i.toDouble()/SR
            val n=r.next()
            val e=smooth(.0,.00037,x)*exp(-x/duration)
            put(center+i,(crisp.push(n)+.818*damp.push(n))*e*gain,pan)
        }
    }
    val start=b-.069-.03*key(j+46)
    val f=(start*SR).roundToInt()
    val cardboard=Mode(498+113.0*j,2.051)
    val desk=Mode(163+7.0*j,4.887)
    val surface=Mode(2413+61.0*j,1.181)
    for(i in 0 until (SR*.29).toInt()){
        val x=i.toDouble()/SR
        val n=r.next()
        val contact=smooth(.0,.0178,x)*exp(-x/.023)+.47*smooth(.019,.034,x)*exp(-max(.0,x-.034)/.019)
        val touch=bell(x,.067+.011*j,.0092)*.276
        val thud=sin(TAU*(112*x+.742*(1-exp(-x/.006))))*smooth(.0,.002,x)*exp(-x/.030)
        val settle=exp(-x/.086)*smooth(.0,.009,x)
        val slap=(cardboard.push(n)*.512+surface.push(n)*.247)*(contact+touch)
        put(f+i,(slap+.048*thud+desk.push(n)*.207*settle)*volume,-.298-.114*exp(-x/.038))
    }
}
private fun Scene.swallowtail() {
    val period=FRAMES/4.59
    val powder=Grain(64479)
    for(stroke in 2..9){
        val t0=(stroke*.5+.028)/4.59
        val at=filmTime(t0)
        val flight=smooth(.217,.98,t0)
        val x=.23+.741*sin(2.01*PI*flight-.16)
        val origin=(x-.15)*.423
        val down=stroke%2==1
        val strength=doubleArrayOf(.277,.943,.478,.751,.398,.615,.237,.364)[stroke-2]
        val half=(.286*SR).toInt()
        val middle=(at*SR).roundToInt()
        for(side in -1..1 step 2){
            val s=side.toDouble()
            val soft=Mode(138+47*key(stroke+side),1.264)
            val wing=Mode(477+139*key(stroke*71+side),1.685)
            val powderSky=Mode(3445.4+337*side,1.538)
            val flex=Mode(1278.6+67*side,1.467)
            for(k in -half..half){
                val u=k.toDouble()/SR+.0051*s
                val width=if(down).069+.038*key(stroke) else .041+.02*key(stroke+29)
                val w=bell(u,-.031,width)*(.586+.12*sin(113*u+stroke))
                val hiss=bell(u,.032,.042)
                val pulse=bell(u,-.049,.016)+.461*bell(u,.048,.023)+.242*bell(u,-.092,.039)
                val n=powder.next()
                val low=soft.push(n)*.684+wing.push(n)*.259
                val mid=flex.push(n)*.111
                val high=powderSky.push(n)*.056
                val mass=sin(TAU*(99.0*u-72.0*u*u)+side*.127)*.013*bell(u,.0,.047)
                val movement=origin+s*(.122+.197*bell(u,-.03,.084))
                put(middle+k,(low*w+mid*pulse+high*hiss+mass)*strength,movement)
            }
        }
        if(stroke==3||stroke==4){
            // A tiny pressure release where the two luminous wings separate from the ink.
            val pitch=if(stroke==3)2137.0 else 2471.0
            val rise=if(stroke==3).011 else .005
            for(i in 0 until (SR*.731).toInt()){
                val x=i.toDouble()/SR
                val v=exp(-x/.124)*smooth(.0,.021,x)
                val a=pitch*x-43*(1-exp(-x/.107))*.7
                val b=1.531*pitch*x-31*(1-exp(-x/.154))
                put(middle+i,rise*v*(sin(TAU*a)+.51*sin(TAU*b)),origin)
            }
        }
    }
}
private fun Scene.moths(){
    for(j in 0..30) {
        val departure=.258+.521*key(j+71)
        val size=.064+.173*key(j+94)
        val factor=(1.0+2.51*key(34+j))
        val start=(filmTime(departure)*SR).roundToInt()
        val finish=(6.987*SR).roundToInt()
        val n=Grain(4241+j*1763)
        val wing=Mode(1628+1271*key(j+713),2.912)
        val high=Mode(4377+1794*key(j+111),2.481)
        val phase=TAU*key(j+33)
        val pitch=2803+2634*key(j+27)
        for(i in start until finish){
            val t=(i.toDouble()/SR-CUT)/FRAMES
            val u=(t-departure)/.648
            val a=7.15*key(j*192)+3.6*u
            val d=.29+factor*smooth(.0,.71,u)
            val x=d*sin(a)
            val pan=.748*tanh(x*.537)
            val q=7.2*TAU*t+j
            val flap=.11+.89*sq(sq(sq(cos(q-.119))))
            val k=size*smooth(.0,.212,u)*smooth(.985,.412,u)*smooth(1.034,.98,t)
            val dust=n.next()
            val hiss=(wing.push(dust)*.074+high.push(dust)*.062)*flap
            val chirp=.019*sq(flap)*sin(TAU*pitch*(t-departure)*FRAMES+3.2*sin(q)+phase)
            put(i,(hiss+chirp)*k,pan)
        }
    }
}
private fun Scene.binding() {
    val bend=Mode(237.7,7.41)
    val glue=Mode(753.4,9.37)
    val desk=Mode(129.5,8.317)
    val grain=Grain(67328141)
    for(k in 0 until (2.63*SR).toInt()){
        val t=k.toDouble()/SR
        val bows=bell(t,.201,.119)+.69*bell(t,.721,.084)+.727*bell(t,1.462,.21)
        val jerk=sq(sq(max(.0,sin(TAU*(49*t+.893*sin(9*t)+.11*sin(49*t))))))
        val n=grain.next()*(.171+jerk)
        val c=(bend.push(n)*.764+glue.push(n)*.341+desk.push(n)*.591)*bows
        put(k+36000,c*smooth(.0,.021,t),.069-.141*t)
    }
}
private fun Scene.scales() {
    // Brief metallic glints spread out from the swarm. Their positions and
    // timings come from the individual moth paths, with no fixed notes.
    for(j in 0 until 31){
        val hatch=.258+.521*key(j+71)
        val age=.086+.177*key(j+19)
        val a=7.15*key(j*192)+3.6*age
        val d=.29+(1.163+2.51*key(34+j))*smooth(.0,.71,age)
        val pan=.783*tanh(.716*d*sin(a))
        val start=(SR*filmTime(hatch+.648*age)).roundToInt()
        val n=Grain(631389+j*1839)
        val twig=Mode(2198+3461*key(j+653),4.351)
        val p=2057+2384*key(j+853)
        val c=.066+.121*key(j+763)
        val g=.001+.006*sq(key(j+94))
        for(i in 0 until (SR*.617).toInt()){
            val t=i.toDouble()/SR
            val v=g*exp(-t/c)*smooth(.0,.0068,t)
            val phi=TAU*(p*t-1.533*(1-exp(-t/.017)))
            val dust=sin(phi)+.472*sin(phi*1.106)+.347*sin(phi*1.608)
            put(start+i,(dust+twig.push(n.next())*3.346)*v,pan)
        }
    }
}
private fun Scene.world(){
    for(j in 0..2)leaf(j)
    binding()
    swallowtail()
    moths()
    scales()
    // Short, dark shelf returns. The hall beyond is left for the conductor.
    reflection(.01131,.115,4280.0,-.464)
    reflection(.02733,.093,3148.0,.541)
    reflection(.04363,.097,2147.0,-.119)
    reflection(.06147,.074,1824.0,.372)
}
fun main(args:Array<String>) {
    Thread.currentThread().priority=Thread.MIN_PRIORITY
    val s=Scene()
    when(args.single()){
        "note"->s.celesta(true)
        "music"->s.celesta(false)
        "world"->s.world()
        else->error("Select music, world or note")
    }
    s.write(if(args[0]=="world").743 else .714)
}
