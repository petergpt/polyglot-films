import kotlin.math.*

const val PAGE=2.684
const val FLOOR=.207
const val PLATE=FLOOR+.042
val iris=V(1.357,PLATE,-.111)
val live=Mat(0xdd9847,.19,5,.24,.04,casts=false)

class Turn(p:Double) {
    private val twist=sin(PI*p)
    private val k=.657*twist
    private val rot=PI*p
    private fun base(z:Double)=rot-.441*k*PAGE+.077*z*twist
    fun theta(q:V)=base(q.z)+q.x*k
    fun warp(q:V):V {
        val a=base(q.z)
        val b=a+q.x*k
        val h=q.y-FLOOR
        if(k<1e-7)return V(q.x*cos(a)-h*sin(a),FLOOR+q.x*sin(a)+h*cos(a),q.z)
        return V((sin(b)-sin(a))/k-h*sin(b),FLOOR+(cos(a)-cos(b))/k+h*cos(b),q.z)
    }
}

class Camera(val frame:Double) {
    val retreat=sm(-4.1,38.0,frame)
    val leaning=sm(37.0,97.0,frame)
    val centre=sm(14.0,44.0,frame)
    val wake=sm(50.0,143.0,frame)
    val pan=sm(83.0,143.0,frame)
    val angle=.127*sm(14.0,40.0,frame)-.403*sm(37.0,82.0,frame)+.528*sm(73.0,150.0,frame)
    val pitch=rot(58.4*leaning+6.72*wake)
    val span=1.572+5.841*retreat-.831*leaning+.316*pan
    val open=1.071*(1-sm(2.0,38.0,frame))
    val target=V(iris.x*(1-centre)-.094*leaning+.314*pan,PLATE+.517*leaning+.077*wake,iris.z*(1-centre)+.191*leaning+.443*wake)
    val oldX=.5+((iris.x-target.x)*cos(angle)-(iris.z-target.z)*sin(angle))/span
    val oldY=.5+((iris.x-target.x)*sin(angle)+(iris.z-target.z)*cos(angle))*16.0/(9*span)
    val scale:Double
    init {
        val raw=(open*2.101+.046)*16.0/(9*span)
        // Round the change from the full-bleed plate to its smaller tracked view.
        scale=when{raw>=1.08->1.0;raw>.92->1.0-sq(1.08-raw)/.32;else->raw}.coerceAtLeast(.027)
    }
    fun track()=if(frame==.0)"0.5 0.5 1 0" else "$oldX $oldY $scale ${angle*180.0/PI}"
    fun place(s:Stage){
        val distance=span*.28125/tan(rot(16.7-3.21*leaning-1.78*pan))
        val side=X.ry(angle)
        val radial=Z.ry(angle)
        val axis=radial*sin(pitch)+Y*cos(pitch)
        val p=target+axis*distance
        s.lens(p,target,33.4-6.42*leaning-3.56*pan,.0,.176+.376*leaning,distance-.146*leaning)
        s.right=side;s.up=(side cross s.dir).unit()
        s.f=s.w.toDouble()*distance/span
    }
    fun aperture(s:Stage){
        if(open<.0001)return
        val x0=s.w*oldX;val y0=s.h*oldY
        val r=s.w*open/span
        val y1=max(0,floor(y0-r-1).toInt());val y2=min(s.h-1,ceil(y0+r+1).toInt())
        val x1=max(0,floor(x0-r-1).toInt());val x2=min(s.w-1,ceil(x0+r+1).toInt())
        for(y in y1..y2)for(x in x1..x2){
            val i=x+y*s.w
            if(s.mtl[i]!==live)continue
            val dx=x+.5-x0;val dy=y+.5-y0
            val u=dx*cos(angle)+dy*sin(angle);val v=dy*cos(angle)-dx*sin(angle)
            if(abs(u)>=s.w*scale*.5||abs(v)>=s.h*scale*.5)continue
            val a=sat((sqrt(u*u+v*v)-r+.782)*.639)
            s.output[4*i+3]=(a*255+.5).toInt().toByte()
        }
    }
}
fun Stage.world(c:Camera){
    c.place(this)
    light(V(-3.3,7.611,-2.36),V(.0,.392,.0),7.91,rgb(0xffe0b3,1.68),rgb(0xb5d6fa,.39),rgb(0xffbd86,.196))
    lamp(V(2.45,3.582,1.575),0xffcf80,3.037,1.734)
    lamp(V(-2.51,2.071,1.296),0xb1deff,1.812,1.19)
    lamp(V(.167,2.08,1.9),0xffe0b2,2.017*c.leaning,1.121)
    lamp(V(-.194,4.522,3.082),0xffe0bb,5.815*c.leaning,1.628)
    deep=rgb(0x26586c,.567);haze=rgb(0x659ec6,.27);air=.026;fogStart=6.371
    exposure=.784;contrast=1.077;vignette=.587;bloom=.138;grain=.022
    val turn=sm(37.5,64.0,t)
    desk()
    binding()
    if(turn<.992) garden(false,c)
    if(turn>.0) plate(V(PAGE*.5,FLOOR-.031,.0),X*(PAGE*.5),-Z*1.947,lagoon)
    if(turn>.0)reverse(true)
    if(turn<1.0){
        sheet=Turn(turn)
        grid(64,9,pulp){u,v->point(V(PAGE*u,FLOOR,3.886*(v-.5)),Y,PAGE*u,3.886*v)}
        if(turn<.533) garden(true,c)
        grid(64,9,lagoon){u,v->point(V(PAGE*u,FLOOR-.008,3.886*(v-.5)),-Y,PAGE*u,3.886*v)}
        if(turn>.289)reverse(false)
        sheet=null
    } else{
        plate(V(-PAGE*.5,FLOOR+.008,.0),X*(PAGE*.5),-Z*1.943,lagoon)
        sheet=Turn(1.0)
        reverse(false)
        sheet=null
    }
    if(turn>.005) paperSea(turn)
}
fun main(args:Array<String>) {
    Thread.currentThread().priority=Thread.MIN_PRIORITY
    if(args.size==1&&args[0]=="track"){
        for(j in 0..47)println(Camera(j.toDouble()).track())
        return
    }
    require(args.size==4)
    val (w,h,first,count)=args.map{it.toInt()}
    require(w>0&&h>0&&first>=0&&count>0&&first+count<=144)
    val s=Stage(w,h)
    val profile=System.getenv("PROFILE")!=null
    val tm=java.lang.management.ManagementFactory.getThreadMXBean()
    val out=java.io.FileOutputStream(java.io.FileDescriptor.out)
    for(frame in first until first+count){
        val start=tm.currentThreadCpuTime
        if(frame>0){
            val c=Camera(frame.toDouble())
            s.reset(c.frame);s.world(c)
            s.shade();s.sprites();s.halo();s.finish()
            if(frame<47)c.aperture(s)
        }
        out.write(s.output)
        if(profile)System.err.println("frame $frame cpu ms "+(tm.currentThreadCpuTime-start)/1000000)
    }
}
