import kotlin.math.*
import java.util.Arrays

class Vertex(val p:V,val n:V,val u:Double,val v:Double,
    val x:Float,val y:Float,val iz:Float,val ax:Float,val ay:Float,val az:Float)
class Lamp(val p:V,val color:V,val radius:Double)
class Mist(val p:V,val rad:Double,val color:V,val kind:Int,val fade:Double)
class Veil(val origin:V,val z:V,val radius:Double,val slope:Double,val strength:V,val limit:Double)
class Stage(val w:Int,val h:Int) {
    var t=.0
    val sz=w*h
    val S=if(w>=1500)1536 else if(w>=800)1024 else 768
    val shadow=FloatArray(S*S)
    val depth=FloatArray(sz)
    val normalX=FloatArray(sz);val normalY=FloatArray(sz);val normalZ=FloatArray(sz)
    val texS=FloatArray(sz);val texT=FloatArray(sz)
    val mtl=arrayOfNulls<Mat>(sz)
    val red=FloatArray(sz); val green=FloatArray(sz);val blue=FloatArray(sz)
    val output=ByteArray(sz*4)
    var eye=O;var dir=-Z;var right=X;var up=Y;var f=1.0;var near=.11
    var space=Basis()
    var sun=V(.3,.8,.5).unit();var sunU=X;var sunV=Y;var sunP=O
    var sunScale=.0;var key=V(1.8,1.5,1.3);var shadows=true
    var sky=V(.15,.17,.2);var ground=V(.07,.04,.02)
    var haze=V(.010,.015,.02);var air=.018;var fogStart=.0;var fogEnd=500.0;var deep=V(.01,.02,.03)
    var focus=7.0;var aperture=.0;var bloom=.12;var exposure=1.0;var vignette=.38;var grain=.016;var contrast=1.0
    var ao=1.0;var rayColor=O;var rayStart=.0;var rayEnd=12.0
    var lamps=ArrayList<Lamp>();var specks=ArrayList<Mist>();var beams=ArrayList<Veil>()
    var cast=true
    fun reset(time:Double) {
        t=time
        Arrays.fill(depth,0f);Arrays.fill(shadow,-1e6f);Arrays.fill(mtl,null)
        lamps.clear();specks.clear();beams.clear();space=Basis()
    }
    fun lens(pos:V,target:V,degrees:Double=42.0,roll:Double=.0,stop:Double=.0,focusDistance:Double=(target-pos).len()){
        eye=pos;dir=(target-pos).unit()
        val r=(dir cross (if(abs(dir.y)>.998)-Z else Y)).unit();val b=(r cross dir).unit()
        right=r*cos(roll)+b*sin(roll);up=(right cross dir).unit()
        f=.5*h/tan(rot(degrees)*.5);aperture=stop;focus=focusDistance
    }
    fun light(position:V,target:V=O,span:Double=10.0,color:V=rgb(0xffdfb9,2.0),high:V=rgb(0x9ebbef,.32),low:V=rgb(0xfba76e,.1)) {
        sunP=target;sun=(position-target).unit()
        sunScale=S/span
        sunU=sun.ortho().unit()*sunScale;sunV=(sun cross sunU)
        key=color;sky=high;ground=low
    }
    fun lamp(at:V,c:Int,k:Double,r:Double=.4) { lamps.add(Lamp(space.pos(at),rgb(c,k),r)) }
    fun glow(at:V,r:Double,c:Int,k:Double,kind:Int=0,fade:Double=1.0){if(r>0&&k>0)specks.add(Mist(space.pos(at),r,rgb(c,k),kind,fade))}
    fun beam(a:V,b:V,r:Double,endRadius:Double,c:Int,k:Double) {
        val z=b-a
        beams.add(Veil(space.pos(a),space.dir(z.unit()),r,(endRadius-r)/z.len(),rgb(c,k),z.len()))
    }
    inline fun pose(at:V=O,rx:Double=.0,ry:Double=.0,rz:Double=.0,draw:Stage.()->Unit) {
        val save=space;space=space.nest(at,rx,ry,rz);this.draw();space=save
    }
    inline fun axes(at:V=O,x:V=X,y:V=Y,z:V=Z,draw:Stage.()->Unit) {
        val save=space;space=space.nest(at,x,y,z);this.draw();space=save
    }
    inline fun unlitShadow(draw:Stage.()->Unit){val save=cast;cast=false;this.draw();cast=save}
    var sheet:Turn?=null
    fun point(v:V,n:V,u:Double=.0,a:Double=.0):Vertex {
        val s=sheet
        val p=space.pos(v)
        val d=space.dir(n)
        if(s==null)return vertex(p,d,u,a)
        return vertex(s.warp(p),d.rz(s.theta(p)),u,a)
    }
    fun vertex(v:V,n:V,u:Double=.0,a:Double=.0):Vertex {
        val p=v-eye;val d=p dot dir
        val iz=1.0/max(d,.0001)
        val b=v-sunP
        return Vertex(v,n,u,a, (w*.5+f*(p dot right)*iz-.5).toFloat(), (h*.5-f*(p dot up)*iz-.5).toFloat(), (if(d<near) -1.0 else iz).toFloat(),(S*.5+(b dot sunU)).toFloat(),(S*.5+(b dot sunV)).toFloat(),(b dot sun).toFloat())
    }
    private fun cut(a:Vertex,b:Vertex):Vertex {
        val d=(a.p-eye) dot dir;val e=(b.p-eye) dot dir;val k=(near*1.0000001-d)/(e-d)
        return vertex(at(a.p,b.p,k),at(a.n,b.n,k),lerp(a.u,b.u,k),lerp(a.v,b.v,k))
    }
    fun tri(a:Vertex,b:Vertex,c:Vertex,m:Mat) {
        if(cast&&shadows&&m.casts) shadowTri(a,b,c)
        if(a.iz>=0&&b.iz>=0&&c.iz>=0){paint(a,b,c,m);return}
        if(a.iz<0&&b.iz<0&&c.iz<0)return
        val verts=arrayOf(a,b,c,a)
        val out=ArrayList<Vertex>(4)
        for(i in 0..2){val l=verts[i];val r=verts[i+1];if(l.iz>=0)out.add(l);if((l.iz<0)!=(r.iz<0))out.add(cut(l,r))}
        for(i in 1 until out.size-1)paint(out[0],out[i],out[i+1],m)
    }
    fun quad(a:Vertex,b:Vertex,c:Vertex,d:Vertex,m:Mat) { tri(a,b,c,m);tri(a,c,d,m) }
    private fun shadowTri(aa:Vertex,bb:Vertex,cc:Vertex) {
        var a=aa;var b=bb;var c=cc
        if(a.ay>b.ay){val t=a;a=b;b=t};if(a.ay>c.ay){val t=a;a=c;c=t};if(b.ay>c.ay){val t=b;b=c;c=t}
        val y0=max(ceil(a.ay).toInt(),0);val y1=min(c.ay.toInt(),S-1)
        if(y0>y1||c.ay<0||max(a.ax,max(b.ax,c.ax))<0||min(a.ax,min(b.ax,c.ax))>=S)return
        val xa=a.ax;val ya=a.ay;val xb=b.ax;val yb=b.ay
        val ac=(c.ax-xa)/max(c.ay-ya,1e-8f);val ab=(xb-xa)/max(yb-ya,1e-8f);val bc=(c.ax-xb)/max(c.ay-yb,1e-8f)
        val lateral=(xb-xa)-ac*(yb-ya);if(abs(lateral)<1e-6f)return
        val dzdy=(c.az-a.az)/(c.ay-ya)
        val dzdx=((b.az-a.az)-dzdy*(yb-ya))/lateral
        val az=a.az
        for(y in y0..y1) {
            val start=xa+ac*(y-ya)
            val end=if(y<yb)xa+ab*(y-ya) else xb+bc*(y-yb)
            val x0=max(0,ceil(min(start,end)).toInt());val x1=min(S-1,floor(max(start,end)).toInt())
            var z=az+dzdy*(y-ya)+dzdx*(x0-start)
            var i=y*S+x0;val last=y*S+x1
            while(i<=last){if(shadow[i]<z)shadow[i]=z;z+=dzdx;i++}
        }
    }
    // Scan-convert triangles at pixel centres with reciprocal-depth correction.
    private fun paint(aa:Vertex,bb:Vertex,cc:Vertex,m:Mat) {
        var a=aa;var b=bb;var c=cc
        if(a.y>b.y){val t=a;a=b;b=t};if(a.y>c.y){val t=a;a=c;c=t};if(b.y>c.y){val t=b;b=c;c=t}
        val y0=max(ceil(a.y).toInt(),0);val y1=min(c.y.toInt(),h-1)
        if(y0>y1||c.y<0||max(a.x,max(b.x,c.x))<0||min(a.x,min(b.x,c.x))>=w)return
        val xa=a.x;val ya=a.y;val xb=b.x;val yb=b.y;val yc=c.y
        val ac=(c.x-xa)/max(yc-ya,1e-8f);val ab=(xb-xa)/max(yb-ya,1e-8f);val bc=(c.x-xb)/max(yc-yb,1e-8f)
        val lat=(xb-xa)-ac*(yb-ya);if(abs(lat)<1e-6f||yc==ya)return
        val dx=1f/lat;val dy=1f/(yc-ya)
        val az=a.iz;val bz=b.iz;val cz=c.iz;val fy=(yb-ya)*dy;val dz=bz-az-(cz-az)*fy
        val nx=a.n.x.toFloat();val ny=a.n.y.toFloat();val nz=a.n.z.toFloat()
        val bx=b.n.x.toFloat()-nx;val by=b.n.y.toFloat()-ny;val bn=b.n.z.toFloat()-nz
        val cx=c.n.x.toFloat()-nx;val cy=c.n.y.toFloat()-ny;val cn=c.n.z.toFloat()-nz
        val su=a.u.toFloat();val sv=a.v.toFloat();val bu=b.u.toFloat()-su;val bv=b.v.toFloat()-sv
        val cu=c.u.toFloat()-su;val cv=c.v.toFloat()-sv
        for(y in y0..y1){
            val start=xa+ac*(y-ya)
            val end=if(y<yb)xa+ab*(y-ya) else xb+bc*(y-yb)
            val x0=max(0,ceil(min(start,end)-.0002f).toInt());val x1=min(w-1,floor(max(start,end)+.0002f).toInt())
            val dt=(y-ya)*dy
            val z0=az+dt*(cz-az)
            val line=y*w
            var x=x0
            while(x<=x1){
                val i=line+x
                val b0=(x-start)*dx;val iz=z0+dz*b0
                if(iz>depth[i]) {
                    depth[i]=iz
                    val ib=b0*bz/iz;val ic=(dt-b0*fy)*cz/iz
                    normalX[i]=nx+ib*bx+ic*cx;normalY[i]=ny+ib*by+ic*cy;normalZ[i]=nz+ib*bn+ic*cn
                    texS[i]=su+ib*bu+ic*cu;texT[i]=sv+ib*bv+ic*cv
                    mtl[i]=m
                }
                x++
            }
        }
    }
}
