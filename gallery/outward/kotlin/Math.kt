import kotlin.math.*

const val TAU = 2*PI
fun sat(x:Double)=x.coerceIn(0.0,1.0)
fun sq(x:Double)=x*x
fun lerp(a:Double,b:Double,u:Double)=a+(b-a)*u
fun sm(a:Double,b:Double,t:Double):Double { val u=sat((t-a)/(b-a));return u*u*(3.0-2.0*u) }
fun fract(t:Double)=t-floor(t)
fun pulse(a:Double,b:Double,t:Double,f:Double=.12)=sm(a,a+f,t)*sm(b,b-f,t)
fun rot(d:Double)=d*PI/180.0
fun rr(i:Int):Double {
    var n=i*1103515245+123456789
    n=(n xor (n ushr 16))*0x7feb352d
    n=(n xor (n ushr 15))*-2073254261
    return ((n xor (n ushr 16)) ushr 8)*(1.0/16777216.0)
}
data class V(val x:Double,val y:Double,val z:Double) {
    operator fun plus(b:V)=V(x+b.x,y+b.y,z+b.z)
    operator fun minus(b:V)=V(x-b.x,y-b.y,z-b.z)
    operator fun unaryMinus()=V(-x,-y,-z)
    operator fun times(k:Double)=V(x*k,y*k,z*k)
    operator fun div(k:Double)=this*(1.0/k)
    operator fun times(b:V)=V(x*b.x,y*b.y,z*b.z)
    infix fun dot(b:V)=x*b.x+y*b.y+z*b.z
    infix fun cross(b:V)=V(y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x)
    fun len()=sqrt(this dot this)
    fun unit()=this/max(1e-12,len())
    fun off(a:Double=0.0,b:Double=0.0,c:Double=0.0)=V(x+a,y+b,z+c)
    fun rx(a:Double)=V(x,y*cos(a)-z*sin(a),y*sin(a)+z*cos(a))
    fun ry(a:Double)=V(x*cos(a)+z*sin(a),y,z*cos(a)-x*sin(a))
    fun rz(a:Double)=V(x*cos(a)-y*sin(a),y*cos(a)+x*sin(a),z)
    fun ortho()=(if(abs(z)>.9) Y else Z) cross this
}
val O=V(0.0,0.0,0.0); val X=V(1.0,0.0,0.0); val Y=V(0.0,1.0,0.0); val Z=V(0.0,0.0,1.0)
fun at(a:V,b:V,u:Double)=a+(b-a)*u
fun arc(a:V,b:V,c:V,u:Double)=at(at(a,b,u),at(b,c,u),u)
fun curve(a:V,b:V,c:V,d:V,u:Double)=at(arc(a,b,c,u),arc(b,c,d,u),u)
fun rgb(hex:Int,s:Double=1.0)=V(sq((hex shr 16 and 255)/255.0)*s,sq((hex shr 8 and 255)/255.0)*s,sq((hex and 255)/255.0)*s)
fun tint(hex:Int,other:Int,u:Double):Int {
    fun c(s:Int)=(lerp((hex shr s and 255).toDouble(),(other shr s and 255).toDouble(),u)+.5).toInt().coerceIn(0,255)
    return (c(16) shl 16) or (c(8) shl 8) or c(0)
}
fun dark(hex:Int,u:Double)=tint(0,hex,u)
fun randTint(hex:Int,i:Int,k:Double=.13)=dark(hex,1.0+(rr(i)-.5)*2*k)

class Basis(val p:V=O,val x:V=X,val y:V=Y,val z:V=Z) {
    fun dir(q:V)=x*q.x+y*q.y+z*q.z
    fun pos(q:V)=p+dir(q)
    fun nest(at:V,dx:V,dy:V,dz:V)=Basis(pos(at),dir(dx),dir(dy),dir(dz))
    fun nest(at:V,ix:Double,iy:Double,iz:Double):Basis {
        fun r(v:V)=v.rx(ix).ry(iy).rz(iz)
        return nest(at,r(X),r(Y),r(Z))
    }
}

// Tiled procedural noise. The bulk of the texture work happens once per film.
fun noise(x:Double,y:Double,s:Int=0,period:Int=1024):Double {
    val a=floor(x).toInt();val b=floor(y).toInt()
    val u=sm(0.0,1.0,x-a);val v=sm(0.0,1.0,y-b)
    fun n(i:Int,j:Int)=rr((i and (period-1))*6173+(j and (period-1))*617957+s)
    return lerp(lerp(n(a,b),n(a+1,b),u),lerp(n(a,b+1),n(a+1,b+1),u),v)
}
class Texture(val size:Int=256,fn:(Double,Double,Int)->Double) {
    val mask=size-1
    val a=FloatArray(size*size) { i->fn((i%size)/size.toDouble(),(i/size)/size.toDouble(),i).toFloat() }
}
val steel by lazy {Texture {x,y,i->.80+.14*rr(i)+.16*noise(8*x,8*y,3,8)+.10*noise(32*x,32*y,1,32)+.12*(rr(i/256)-.5)}}
val stone by lazy {Texture {x,y,i->.65+.32*noise(4*x,4*y,1,4)+.26*noise(16*x,16*y,3,16)+.16*noise(64*x,64*y,7,64)+.09*rr(i)}}
val rust by lazy {Texture{x,y,i->.30+.53*rr(i)+.70*noise(8*x,8*y,2,8)+.21*noise(32*x,32*y,5,32)}}
val walnut by lazy {Texture(512){x,y,i->
    val sy=y+.02*noise(4*x,4*y,2,4)+.003*sin(19*x+TAU*y*3)
    val v=noise(8*x,256*sy,2,8)
    .58+.34*noise(4*x,64*sy,4,4)+.18*noise(2*x,32*sy,1,2)+.24*v+.14*sin(TAU*(sy*49+v*.35))+.09*rr(i)
}}
val marble by lazy {Texture(512){x,y,i->
    val n=3*x+2*y+.7*noise(4*x,4*y,1,4)+.23*noise(x*16,y*16,3,16)+.07*noise(x*64,y*64,7,64)+.02*rr(i)
    .94-.48*sm(.085,.0,abs(fract(n)-.5))+.17*noise(4*x,4*y,1,4)+.09*rr(i)
}}
val linen by lazy {Texture {x,y,i->.70+.12*sin(64*TAU*x)+.09*sin(64*TAU*y)+.25*rr(i)+.32*noise(10*x,10*y,12,8)}}
val etched by lazy {Texture(256){x,y,i->.72+.07*rr(i)+.22*rr(i/256)+.18*sm(.7,1.0,cos(16*x*TAU)*sin(8*y*TAU))+.10*noise(x*4,y*4,1,4)}}

class Mat(val hex:Int, spec:Double=.18, gloss:Int=4, metal:Double=0.0, emit:Double=0.0, val tex:Texture?=null, uvScale:Double=1.0, val casts:Boolean=true) {
    val r=rgb(hex).x.toFloat();val g=rgb(hex).y.toFloat();val b=rgb(hex).z.toFloat()
    val spec=spec.toFloat();val gloss=gloss;val metal=metal.toFloat();val e=emit.toFloat()
    val scale=(uvScale*(tex?.size?:1)).toFloat()
}
fun metal(c:Int,rough:Int=6,tx:Texture=steel)=Mat(c,.92,rough,.89,tex=tx)
fun flat(c:Int,tx:Texture?=null)=Mat(c,.04,3,.0,.0,tx)
fun lit(c:Int,e:Double=2.0,cast:Boolean=false)=Mat(c,.0,0,0.0,e,casts=cast)
val gold by lazy {metal(0xffc762)}
val bronze by lazy {metal(0xc28341)}
val iron by lazy {metal(0x464043)}
val silver by lazy {metal(0xc9c4b1)}
val copper by lazy {metal(0xce6d42)}
val black=Mat(0x151820,.16,4,.3)
val ivory by lazy {Mat(0xffefd8,.35,6,.12,tex=stone)}
val oak by lazy {Mat(0x974321,.22,5,.14,tex=walnut)}
val ebony by lazy {Mat(0x391d1c,.27,6,.22,tex=walnut)}
val velvet by lazy {Mat(0x9b1531,.1,3,.02,tex=linen)}
