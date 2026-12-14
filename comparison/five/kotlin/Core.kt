import java.awt.*
import java.awt.geom.*
import java.awt.image.*
import kotlin.math.*

const val TAU = Math.PI*2
fun clamp(x: Double, a: Double=0.0, b: Double=1.0) = if(x<a) a else if(x>b) b else x
fun frac(x: Double) = x-floor(x)
fun sq(x: Double) = x*x
fun smooth(a:Double, b:Double, x:Double):Double { val f=clamp((x-a)/(b-a)); return f*f*(3-2*f) }
fun lerp(a:Double,b:Double,t:Double) = a+t*(b-a)
fun hash(n:Int):Int {
    var a=n
    a=(a xor (a ushr 16))*0x7feb352d
    a=(a xor (a ushr 15))*0x846ca68b.toInt()
    return a xor (a ushr 16)
}
fun rand(n:Int) = (hash(n) ushr 1)*(1.0/2147483648)
fun rand(x:Int,y:Int) = rand(x*60493+y*19990303)
fun noise(x:Double,y:Double):Double{
    val i=floor(x).toInt();val j=floor(y).toInt()
    val u=x-i;val v=y-j;val a=u*u*(3-2*u);val b=v*v*(3-2*v)
    return lerp(lerp(rand(i,j),rand(i+1,j),a),lerp(rand(i,j+1),rand(i+1,j+1),a),b)
}
fun byte(x:Double)=if(x<=0)0 else if(x>=255)255 else (x+0.5).toInt()
fun rgb(r:Double,g:Double,b:Double)=(byte(r) shl 16) or (byte(g) shl 8) or byte(b)
fun red(c:Int)=(c ushr 16) and 255
fun green(c:Int)=(c ushr 8) and 255
fun blue(c:Int)=c and 255
fun mix(c:Int,d:Int,a:Double):Int {
    if(a<=0) return c
    if(a>=1) return d
    val b=1-a
    return rgb(red(c)*b+red(d)*a,green(c)*b+green(d)*a,blue(c)*b+blue(d)*a)
}
fun light(c:Int,a:Double,b:Double=0.0) = rgb(red(c)*a+b,green(c)*a+b,blue(c)*a+b)
fun add(c:Int,d:Int,a:Double=1.0) = rgb(red(c)+red(d)*a,green(c)+green(d)*a,blue(c)+blue(d)*a)
fun col(c:Int, a:Double=1.0)=Color((c and 0xffffff) or (byte(a*255) shl 24),true)
data class V(val x:Double,val y:Double) {
    operator fun plus(p:V)=V(x+p.x,y+p.y)
    operator fun minus(p:V)=V(x-p.x,y-p.y)
    operator fun times(s:Double)=V(x*s,y*s)
    operator fun div(s:Double)=V(x/s,y/s)
    fun len()=sqrt(x*x+y*y)
    fun unit()=this/max(0.00001,len())
    fun perp()=V(-y,x)
    fun dot(p:V)=x*p.x+y*p.y
    fun rot(a:Double)=V(x*cos(a)-y*sin(a),y*cos(a)+x*sin(a))
}
fun lerp(a:V,b:V,t:Double)=a+(b-a)*t
fun dir(a:Double)=V(cos(a),sin(a))
fun bez(a:V,b:V,c:V,d:V,t:Double):V {
    val u=1-t
    return a*(u*u*u)+b*(3*u*u*t)+c*(3*u*t*t)+d*(t*t*t)
}
fun path(body:Path2D.Double.()->Unit)=Path2D.Double().apply(body)
fun Path2D.Double.m(p:V)=moveTo(p.x,p.y)
fun Path2D.Double.l(p:V)=lineTo(p.x,p.y)
fun Path2D.Double.q(p:V,b:V)=quadTo(p.x,p.y,b.x,b.y)
fun Path2D.Double.c(p:V,b:V,d:V)=curveTo(p.x,p.y,b.x,b.y,d.x,d.y)
fun poly(vararg v:V)=path{m(v.first()); for(i in 1..v.lastIndex) l(v[i]);closePath()}
fun oval(x:Double,y:Double,w:Double,h:Double=w)=Ellipse2D.Double(x-w,y-h,2*w,2*h)
fun rect(x:Double,y:Double,w:Double,h:Double)=Rectangle2D.Double(x,y,w,h)
fun grad(x:Double,y:Double,x2:Double,y2:Double,c:Int,d:Int,a:Double=1.0,b:Double=1.0)=
    GradientPaint(x.toFloat(),y.toFloat(),col(c,a),x2.toFloat(),y2.toFloat(),col(d,b))
fun rad(x:Double,y:Double,r:Double,c:Int,d:Int,a:Double=1.0,b:Double=0.0)=
    RadialGradientPaint(x.toFloat(),y.toFloat(),r.toFloat(),floatArrayOf(0f,1f),arrayOf(col(c,a),col(d,b)))
fun Graphics2D.fill(s:Shape,p:Paint){ paint=p; fill(s) }
fun Graphics2D.fill(s:Shape,c:Int,a:Double=1.0){ fill(s,col(c,a)) }
fun Graphics2D.line(s:Shape,p:Paint,w:Double=1.0){ paint=p;stroke=BasicStroke(w.toFloat(),1,1);draw(s) }
fun Graphics2D.line(s:Shape,c:Int,w:Double=1.0,a:Double=1.0){ line(s,col(c,a),w) }
fun Graphics2D.rule(a:V,b:V,c:Int,w:Double=1.0,alpha:Double=1.0){ line(Line2D.Double(a.x,a.y,b.x,b.y),c,w,alpha) }
fun Graphics2D.layer(draw:Graphics2D.()->Unit){
    val g=create() as Graphics2D;try{g.draw()}finally{g.dispose()}
}
class Canvas(val w:Int,val h:Int) {
    val img=BufferedImage(w,h,BufferedImage.TYPE_INT_RGB)
    val px=(img.raster.dataBuffer as DataBufferInt).data
    val sx=w/1920.0;val sy=h/1080.0
    fun graphics():Graphics2D=img.createGraphics().apply{
        setRenderingHint(RenderingHints.KEY_ANTIALIASING,RenderingHints.VALUE_ANTIALIAS_ON)
        setRenderingHint(RenderingHints.KEY_STROKE_CONTROL,RenderingHints.VALUE_STROKE_PURE)
        setRenderingHint(RenderingHints.KEY_RENDERING,RenderingHints.VALUE_RENDER_QUALITY)
        scale(sx,sy)
    }
    fun draw(body:Graphics2D.()->Unit){ val g=graphics();try{g.body()}finally{g.dispose()} }
    fun sample(x:Double,y:Double,src:IntArray=px):Int {
        val a=clamp(x,0.0,w-1.0); val b=clamp(y,0.0,h-1.0)
        val i=a.toInt();val j=b.toInt(); val k=j*w+i
        val dx=if(i<w-1)1 else 0; val dy=if(j<h-1)w else 0
        return mix(mix(src[k],src[k+dx],a-i),mix(src[k+dy],src[k+dx+dy],a-i),b-j)
    }
}
fun main(args:Array<String>){
    val(w,h,start,count,total)=args.map(String::toInt)
    require(w>0 && h>0 && start>=0 && count>=0 && total>0 && start+count<=total)
    val canvas=Canvas(w,h)
    val bytes=ByteArray(3*w*h)
    for(i in start until start+count){
        canvas.px.fill(0)
        scene(canvas,6.0*i/total)
        var o=0
        for(p in canvas.px){
            bytes[o++]=(p shr 16).toByte()
            bytes[o++]=(p shr 8).toByte()
            bytes[o++]=p.toByte()
        }
        System.out.write(bytes); System.out.flush()
    }
}
