import kotlin.math.*

const val TAU=2.0*PI
const val HALF=PI*0.5
data class V(val x:Double=0.0,val y:Double=0.0,val z:Double=0.0) {
    operator fun plus(b:V)=V(x+b.x,y+b.y,z+b.z)
    operator fun minus(b:V)=V(x-b.x,y-b.y,z-b.z)
    operator fun unaryMinus()=V(-x,-y,-z)
    operator fun times(b:Double)=V(x*b,y*b,z*b)
    operator fun div(b:Double)=this*(1.0/b)
    infix fun dot(b:V)=x*b.x+y*b.y+z*b.z
    infix fun cross(b:V)=V(y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x)
    fun len()=sqrt(this dot this)
    fun unit()=this/max(1e-10,len())
    fun rot(a:Double)=V(cos(a)*x-sin(a)*y,sin(a)*x+cos(a)*y,z)
    fun yaw(a:Double)=V(cos(a)*x+sin(a)*z,y,-sin(a)*x+cos(a)*z)
    fun bank(a:Double)=V(x,cos(a)*y-sin(a)*z,sin(a)*y+cos(a)*z)
}
val O=V()
val X=V(1.0)
val Y=V(0.0,1.0)
val Z=V(0.0,0.0,1.0)
fun sat(x:Double)=min(1.0,max(0.0,x))
fun sq(x:Double)=x*x
fun smooth(x:Double):Double {val t=sat(x);return t*t*(3-2*t)}
fun ramp(a:Double,b:Double,t:Double)=smooth((t-a)/(b-a))
fun mix(a:Double,b:Double,t:Double)=a+(b-a)*t
fun mix(a:V,b:V,t:Double)=a+(b-a)*t
fun bez(a:V,b:V,c:V,d:V,t:Double):V {
    val u=1-t
    return a*(u*u*u)+b*(3*t*u*u)+c*(3*t*t*u)+d*(t*t*t)
}
fun bez(a:Double,b:Double,c:Double,d:Double,t:Double):Double {
    val u=1-t
    return a*(u*u*u)+b*(3*t*u*u)+c*(3*t*t*u)+d*(t*t*t)
}
fun hash(i:Int):Int{
    var x=i
    x=(x xor (x ushr 16))*0x7feb352d
    x=(x xor (x ushr 15))*(-2073254261)
    return x xor (x ushr 16)
}
fun rnd(i:Int)=((hash(i) ushr 1).toDouble()/2147483648.0)
fun noise(x:Double,y:Double):Double{
    val i=floor(x).toInt();val j=floor(y).toInt()
    val a=smooth(x-i);val b=smooth(y-j);val k=i+j*971983
    return mix(mix(rnd(k),rnd(k+1),a),mix(rnd(k+971983),rnd(k+971984),a),b)
}
fun red(c:Int)=c shr 16 and 255
fun green(c:Int)=c shr 8 and 255
fun blue(c:Int)=c and 255
fun byte(c:Double)=min(255,max(0,c.toInt()))
fun rgb(r:Double,g:Double,b:Double)=(byte(r) shl 16) or (byte(g) shl 8) or byte(b)
fun tint(c:Int,v:Double)=rgb(red(c)*v,green(c)*v,blue(c)*v)
fun blend(a:Int,b:Int,t:Double):Int{
    val u=sat(t)
    return rgb(red(a)+(red(b)-red(a))*u,green(a)+(green(b)-green(a))*u,blue(a)+(blue(b)-blue(a))*u)
}

enum class M(val sheen:Double=0.0,val sharp:Double=1.0,val edge:Double=0.0){
    FLAT, MATT(.035,18.0,.05), IVORY(.095,13.0,.07), DOWN(.105,9.0,.12),
    VANE(.105,9.0,.12), JET(.09,20.0,.14), BILL(.22,32.0,.045), WET(.6,65.0,.08), ENAMEL(.75,80.0,.12),
    HIDE(.22,28.0,.055), RUBBER(.06,22.0,.03), STEEL(.84,65.0,.35), BRASS(.76,38.0,.22),
    EYE(.26,128.0,.03), FOAM(.22,18.0,.08)
}
data class Dot(val p:V,val c:Int)
data class Section(val p:V,val r:Double,val s:Double= r)
class Camera(val time:Double,val width:Int,val height:Int) {
    private val loose=ramp(2.55,3.65,time)-ramp(4.24,5.77,time)
    val yaw=.512*(1-ramp(-.2,2.8,time))-.112*loose+.025*ramp(4.6,5.99,time)
    val distance=5.86+1.08*ramp(0.0,2.8,time)+.34*loose
    val target=V(.165+.085*ramp(0.0,2.4,time)-.18*loose,1.592+.241*loose-.044*(1-ramp(.0,1.82,time)),.0)
    val eye=target+V(0.0,-.37+.13*ramp(.0,3.0,time),distance).yaw(yaw)
    val forward=(target-eye).unit()
    val right=(forward cross Y).unit()
    val up=right cross forward
    val span=3.59-.123*ramp(.0,2.85,time)+.78*loose
    val lens=height*distance/span
    val cx=width*.5; val cy=height*.5
}
val sun=V(.55,.415,-1.0).unit()
private val key=V(.35,.82,.51).unit()
private val bounce=V(-.74,-.59,.14).unit()
private val across=(Y cross sun).unit()
private val high=sun cross across
private const val ss=1536
private const val density=257.0
private const val sOffset=ss*.5
private const val hOffset=ss*.5-1.56*density

// Retain a mesh as structure-of-arrays until the shadow pass is complete.
class Studio(val width:Int,val height:Int) {
    val aa=if(width<=900)3 else 2
    val w=width*aa;val h=height*aa
    private val depth=FloatArray(w*h)
    private val paint=IntArray(w*h)
    val result=ByteArray(3*width*height)
    val environment=IntArray(width*height)
    private val shadow=FloatArray(ss*ss)
    lateinit var cam:Camera
    var time=.0
    private var bankCos=1.0
    private var bankSin=.0
    // Roll the entire machine about the ground contact line. The slight
    // cadence weave is overtaken by a gust, then a damped counter-steer.
    fun startRiding(){
        val t=time
        val gust=.059*(ramp(3.028,3.299,t)-ramp(3.299,3.676,t))
        val check=-.036*(ramp(3.32,3.76,t)-ramp(3.76,4.128,t))
        val settle=.021*(ramp(3.826,4.208,t)-ramp(4.208,4.8,t))
        val angle=.016*sin(phase(t)+.6)+gust+check+settle
        bankCos=cos(angle);bankSin=sin(angle)
    }
    private fun leaned(v:V)=if(bankSin==.0)v else V(v.x,v.y*bankCos-v.z*bankSin,v.z*bankCos+v.y*bankSin)
    var vertices=0;var faces=0
    private var n=328000
    private var x=FloatArray(n);private var y=FloatArray(n);private var z=FloatArray(n)
    private var sx=FloatArray(n);private var sy=FloatArray(n);private var sz=FloatArray(n)
    private var nx=FloatArray(n);private var ny=FloatArray(n);private var nz=FloatArray(n)
    private var uvx=FloatArray(n);private var uvy=FloatArray(n)
    // Fine oblique barbs run along either side of the rachis. Construct a
    // local intensity field once, then interpolate its coordinates on each
    // flexing vane. The markings stay attached when a primary twists.
    private val barbs=FloatArray(512*128){i->
        val a=(i and 511)/512.0;val t=1-(1-a)*(1-a)
        val u=(i shr 9)/64.0-1.0
        val stroke=74*t-9.4*abs(u)+2.8*u*u+u*1.2
        val fiber=sin(stroke*TAU+.65*noise(stroke*.89,u*7.0))
        val tuft=noise(stroke*.34,13.0+u*5.8)-.5
        val stem=1-ramp(.003,.055,abs(u))
        val strand=(fiber*(1.8+tuft)+tuft*7.2+3.2*(rnd(i)-.5)+4.8*stem)
        (strand*ramp(.0,.25,t)*min(1.0,width/1850.0)).toFloat()
    }
    private var col=IntArray(n)
    private var mat=IntArray(n)
    private var indices=IntArray(n*6)
    fun reset(t:Double){
        time=t;cam=Camera(time,w,h);bankCos=1.0;bankSin=.0
        vertices=0;faces=0;depth.fill(0f);shadow.fill(-10f)
    }
    private fun room(v:Int,f:Int){
        if(vertices+v>=n){
            n=max(n*3/2,vertices+v+8000)
            x=x.copyOf(n);y=y.copyOf(n);z=z.copyOf(n)
            sx=sx.copyOf(n);sy=sy.copyOf(n);sz=sz.copyOf(n)
            nx=nx.copyOf(n);ny=ny.copyOf(n);nz=nz.copyOf(n)
            col=col.copyOf(n);mat=mat.copyOf(n);uvx=uvx.copyOf(n);uvy=uvy.copyOf(n)
        }
        if(faces+f*3>=indices.size)indices=indices.copyOf(max(indices.size*3/2,faces+f*3+8000))
    }
    private fun add(vertex:V,surface:V,c:Int,m:M){
        val p=leaned(vertex);val normal=leaned(surface)
        val i=vertices++
        val ray=p-cam.eye
        val inv=1.0/max(.02,ray dot cam.forward)
        x[i]=(cam.cx+cam.lens*(ray dot cam.right)*inv).toFloat()
        y[i]=(cam.cy-cam.lens*(ray dot cam.up)*inv).toFloat()
        z[i]=inv.toFloat()
        sx[i]=(sOffset+density*(p dot across)).toFloat()
        sy[i]=(hOffset+density*(p dot high)).toFloat()
        sz[i]=(p dot sun).toFloat()
        val f=if((ray dot normal)>0)-1f else 1f
        nx[i]=f*normal.x.toFloat();ny[i]=f*normal.y.toFloat();nz[i]=f*normal.z.toFloat()
        col[i]=c;mat[i]=m.ordinal
    }
    private fun tri(a:Int,b:Int,c:Int){
        indices[faces++]=a;indices[faces++]=b;indices[faces++]=c
    }
    private fun quad(i:Int,j:Int,k:Int,l:Int){
        tri(i,j,k);tri(i,k,l)
    }
    fun patch(a:Dot,b:Dot,c:Dot,d:Dot,m:M=M.FLAT){
        room(4,2)
        val i=vertices
        val norm=((b.p-a.p) cross (d.p-a.p)).unit()
        add(a.p,norm,a.c,m);add(b.p,norm,b.c,m)
        add(c.p,norm,c.c,m);add(d.p,norm,d.c,m)
        quad(i,i+1,i+2,i+3)
    }
    fun plate(a:V,b:V,c:V,d:V,color:Int)=patch(Dot(a,color),Dot(b,color),Dot(c,color),Dot(d,color))
    // Finite differences across the surface smooth a feather or the turned rim of a bell.
    fun grid(u:Int,v:Int,m:M,wrap:Boolean=false,cut:((Int,Int)->Boolean)?=null,sample:(Double,Double)->Dot){
        val start=vertices
        val k=if(wrap)v else v+1
        room((u+1)*k,2*u*v)
        val points=Array((u+1)*k){sample((it/k).toDouble()/u,(it%k).toDouble()/v)}
        for(i in 0..u) for(j in 0 until k){
            val ix=i*k+j
            val a=points[ix]
            val du=points[if(i==u)ix else ix+k].p-points[if(i==0)ix else ix-k].p
            val dv=points[if(j==k-1){if(wrap) ix-k+1 else ix}else ix+1].p-
                    points[if(j==0){if(wrap)ix+k-1 else ix}else ix-1].p
            val normal=if(m==M.FLAT)Y else (dv cross du).unit()
            if(m==M.JET || m==M.VANE){
                uvx[vertices]=i*511.0f/u;uvy[vertices]=j*127.0f/v
            }
            add(a.p,normal,a.c,m)
            if(i<u && j<v && cut?.invoke(i,j)!=true){
                val next=if(j==k-1)start+ix-k+1 else start+ix+1
                quad(start+ix,start+ix+k,next+k,next)
            }
        }
    }
    fun oval(center:V,a:V,b:V,c:V,color:Int,m:M=M.MATT,u:Int=14,v:Int=20){
        val start=vertices
        room((u+1)*v,u*v*2)
        val ax=a/max(1e-13,a dot a);val ay=b/max(1e-13,b dot b);val az=c/max(1e-13,c dot c)
        for(i in 0..u){
            val s=PI*i/u-HALF;val l=sin(s);val r=cos(s)
            for(j in 0 until v){
                val t=TAU*j/v;val yy=r*cos(t);val zz=r*sin(t)
                val p=center+a*l+b*yy+c*zz
                val normal=if(m==M.FLAT)Y else (ax*l+ay*yy+az*zz).unit()
                add(p,normal,color,m)
                if(i<u){
                    val q=start+i*v+j;val t1=if(j==v-1)q-v+1 else q+1
                    quad(q,q+v,t1+v,t1)
                }
            }
        }
    }
    fun egg(p:V,rx:Double,ry:Double,rz:Double,c:Int,m:M=M.MATT,u:Int=14,v:Int=20)=oval(p,X*rx,Y*ry,Z*rz,c,m,u,v)
    fun bead(p:V,r:Double,c:Int,m:M=M.MATT,u:Int=8,v:Int=10)=egg(p,r,r,r,c,m,u,v)
    fun rod(a:V,b:V,r:Double,c:Int,m:M=M.STEEL,sides:Int=10,endR:Double=r,steps:Int=1){
        val d=(b-a).unit()
        val e=((if(abs(d.z)<.94)Z else Y) cross d).unit();val f=d cross e
        val start=vertices
        room((steps+1)*sides+2,2*(steps+1)*sides)
        for(i in 0..steps){
            val j=i.toDouble()/steps;val center=mix(a,b,j);val radius=mix(r,endR,j)
            for(k in 0 until sides){
                val t=TAU*k/sides
                val n=e*cos(t)+f*sin(t)
                add(center+n*radius,n,c,m)
                val q=start+i*sides+k;val next=if(k==sides-1)q-sides+1 else q+1
                if(i<steps)quad(q,q+sides,next+sides,next)
                if(i==0)tri(q,next,start+(steps+1)*sides)
                if(i==steps)tri(q,next,start+(steps+1)*sides+1)
            }
        }
        add(a,-d,c,m);add(b,d,c,m)
    }
    fun pipe(steps:Int,sides:Int,axis:V,color:Int,m:M=M.MATT,sec:(Double)->Section){
        val secList=Array(steps+1){sec(it.toDouble()/steps)}
        val e=Array(steps+1){i->
            val d=(secList[min(i+1,steps)].p-secList[max(i-1,0)].p).unit()
            val f=(d cross axis).unit()
            (f cross d) to f
        }
        grid(steps,sides,m,true){u,v->
            val i=(u*steps+.5).toInt();val s=secList[i];val t=v*TAU
            Dot(s.p+e[i].first*(cos(t)*s.r)+e[i].second*(sin(t)*s.s),color)
        }
    }
    fun wire(a:V,b:V,c:V,d:V,r:Double,color:Int,m:M=M.STEEL,axis:V=Z,n:Int=16,k:Int=10,end:Double=r){
        pipe(n,k,axis,color,m){Section(bez(a,b,c,d,it),mix(r,end,it))}
    }
    fun ring(p:V,r:Double,w:Double,zr:Double,c:Int,m:M=M.STEEL,n:Int=120,k:Int=10,a:Double=.0,b:Double=TAU){
        grid(n,k,m,true){u,v->
            val theta=mix(a,b,u);val radius=r+w*cos(TAU*v)
            Dot(p+V(cos(theta)*radius,sin(theta)*radius,zr*sin(TAU*v)),c)
        }
    }
    // Triangle scan conversion. A single worker draws both the sun map and
    // the supersampled film gate. Depth is affine reciprocal distance.
    private fun pass(light:Boolean){
        val xx=if(light)sx else x;val yy=if(light)sy else y;val zz=if(light)sz else z
        val width=if(light)ss else w;val height=if(light)ss else h
        val buffer=if(light)shadow else depth
        var i=0
        while(i<faces){
            var a=indices[i++];var b=indices[i++];var c=indices[i++]
            if(light && (mat[a]==0 || mat[a]==M.FOAM.ordinal))continue
            if(yy[a]>yy[b]){val t=b;b=a;a=t}
            if(yy[a]>yy[c]){val t=c;c=a;a=t}
            if(yy[b]>yy[c]){val t=c;c=b;b=t}
            val top=max(0,ceil(yy[a]-.5f).toInt());val end=min(height,ceil(yy[c]-.5f).toInt())
            if(top>=end)continue
            val ax=xx[a];val bx=xx[b];val cx=xx[c]
            if(max(ax,max(bx,cx))<0 || min(ax,min(bx,cx))>=width)continue
            val ay=yy[a];val by=yy[b];val cy=yy[c]
            val abx=bx-ax;val acx=cx-ax;val aby=by-ay;val acy=cy-ay
            val area=abx*acy-acx*aby
            if(abs(area)<.00005f)continue
            val m0=acx/acy;val m1=if(aby==0f)0f else abx/aby;val m2=if(cy==by)0f else (cx-bx)/(cy-by)
            val bdx=acy/area;val cdx=-aby/area;val bdy=-acx/area;val cdy=abx/area
            val az=zz[a]
            val dzx=(zz[b]-az)*bdx+(zz[c]-az)*cdx
            val dzy=(zz[b]-az)*bdy+(zz[c]-az)*cdy
            val ca=col[a];val cb=col[b];val cc=col[c]
            val ra=red(ca);val ga=green(ca);val ba=blue(ca)
            val drx=(red(cb)-ra)*bdx+(red(cc)-ra)*cdx;val dry=(red(cb)-ra)*bdy+(red(cc)-ra)*cdy
            val dgx=(green(cb)-ga)*bdx+(green(cc)-ga)*cdx;val dgy=(green(cb)-ga)*bdy+(green(cc)-ga)*cdy
            val dbx=(blue(cb)-ba)*bdx+(blue(cc)-ba)*cdx;val dby=(blue(cb)-ba)*bdy+(blue(cc)-ba)*cdy
            val vane=mat[a]==M.JET.ordinal || mat[a]==M.VANE.ordinal
            val ux=if(vane)(uvx[b]-uvx[a])*bdx+(uvx[c]-uvx[a])*cdx else 0f
            val uy=if(vane)(uvx[b]-uvx[a])*bdy+(uvx[c]-uvx[a])*cdy else 0f
            val vx=if(vane)(uvy[b]-uvy[a])*bdx+(uvy[c]-uvy[a])*cdx else 0f
            val vy=if(vane)(uvy[b]-uvy[a])*bdy+(uvy[c]-uvy[a])*cdy else 0f
            for(row in top until end){
                val py=row+.5f;val dy=py-ay
                val x0=ax+dy*m0;val x1=if(py<by)ax+dy*m1 else bx+(py-by)*m2
                val lo=max(0,ceil(min(x0,x1)-.5f).toInt());val hi=min(width,ceil(max(x0,x1)-.5f).toInt())
                if(lo>=hi)continue
                val dx=lo+.5f-ax
                var dep=az+dx*dzx+dy*dzy
                var j=row*width+lo;val stop=j+hi-lo
                if(light){
                    while(j<stop){
                        if(dep>buffer[j])buffer[j]=dep
                        dep+=dzx;j++
                    }
                }else{
                    var su=uvx[a]+dx*ux+dy*uy;var sv=uvy[a]+dx*vx+dy*vy
                    var r=ra+dx*drx+dy*dry;var g=ga+dx*dgx+dy*dgy;var b1=ba+dx*dbx+dy*dby
                    while(j<stop){
                        if(dep>buffer[j]){
                            buffer[j]=dep
                            val d=if(vane)barbs[su.toInt().coerceIn(0,511)+(sv.toInt().coerceIn(0,127) shl 9)] else 0f
                            paint[j]=((r+d).toInt().coerceIn(0,255) shl 16) or ((g+d).toInt().coerceIn(0,255) shl 8) or (b1+d).toInt().coerceIn(0,255)
                        }
                        dep+=dzx;r+=drx;g+=dgx;b1+=dbx;su+=ux;sv+=vx;j++
                    }
                }
            }
        }
    }
    private val dx=DoubleArray(28){cos(it*2.399963)*sqrt((it+.5)/28)}
    private val dy=DoubleArray(28){sin(it*2.399963)*sqrt((it+.5)/28)}
    private fun lightAt(x:Double,y:Double,z:Double,n:Double):Double{
        if(x<9||y<9||x>ss-10||y>ss-10)return 1.0
        val center=shadow[y.toInt()*ss+x.toInt()]
        val penumbra=2.0+min(5.5,max(.0,(center-z)*6))
        val bias=z+.004+.004*penumbra*(1-n)
        var sum=.0
        for(i in 0..27){
            val c=shadow[(y+dy[i]*penumbra).toInt()*ss+(x+dx[i]*penumbra).toInt()]
            sum+=sat((c-bias)*80.0)
        }
        return 1-sum/28
    }
    fun groundLight(x:Double,z:Double):Double{
        val u=sOffset+density*(x*across.x+z*across.z)
        val v=hOffset+density*(x*high.x+z*high.z)
        if(u<12 || v<12 || u>=ss-12 || v>=ss-12)return 1.0
        val d=x*sun.x+z*sun.z+.018
        val radius=2+min(9.0,max(.0,(shadow[v.toInt()*ss+u.toInt()]-d)*5))
        var acc=0
        for(i in 0..17){
            if(shadow[(v+dy[i]*radius).toInt()*ss+(u+dx[i]*radius).toInt()]>d)acc++
        }
        return 1-acc/18.0
    }
    private fun shade(){
        val materials=M.entries
        val lens=cam.lens;val right=cam.right;val up=cam.up;val toward= -cam.forward
        for(i in 0 until vertices){
            val m=materials[mat[i]]
            if(m==M.FLAT)continue
            val c=col[i]
            val normal=V(nx[i].toDouble(),ny[i].toDouble(),nz[i].toDouble())
            val eye=(toward+right*((cam.cx-x[i])/lens)+up*((y[i]-cam.cy)/lens)).unit()
            val sunDot=normal dot sun
            val sunlight=if(sunDot>-.28)lightAt(sx[i].toDouble(),sy[i].toDouble(),sz[i].toDouble(),max(.0,sunDot)) else .0
            val day=sat((sunDot+.28)/1.28)*sunlight
            val fill=sat((normal dot key)*.65+.35)
            val floor=sat((normal dot bounce)*.65+.35)
            val cool=.521+fill*.381+.055*normal.y
            val side=1-sat(eye dot normal)
            val rim=side*side*(.52+.48*day)
            val gloss1=sat(normal dot (eye+sun).unit()).pow(m.sharp)*sunlight
            val gloss2=sat(normal dot (eye+key).unit()).pow(m.sharp*.7)
            val metal=m==M.STEEL||m==M.BRASS
            var warm=.49*day+.14*floor
            var ambient=cool
            if(metal){
                val altitude=2*normal.y*(eye dot normal)-eye.y
                val sky=ramp(-.08,.08,altitude)*(.79-.48*altitude)
                ambient=.23+sky+.4*ramp(-.14,-.5,altitude)
                warm=.45*day+.34*ramp(-.03,-.38,altitude)
            }
            val flash=(m.sheen*(gloss1*1.4+gloss2*.72)+m.edge*rim)*255
            val milk=if(m==M.IVORY || m==M.DOWN || m==M.VANE || m==M.BILL)rim*sunlight*sat(.68+sunDot)*115 else 0.0
            val feather=m==M.IVORY || m==M.DOWN || m==M.JET || m==M.VANE
            val glaze=if(feather) 1.0 else if(m==M.BILL).89 else .17
            val glow=glaze*sat(.39+.72*normal.x+.59*normal.y)*(.37+.63*side)
            val gild=glow*glow*128+glaze*rim*32
            if(m==M.BILL)ambient+=.132
            if(feather)ambient+=.04
            val r=red(c)*(.94*ambient+1.12*warm)+flash+milk+gild
            val g=green(c)*(.995*ambient+.83*warm)+flash*.94+milk*.77+gild*.62
            val b=blue(c)*(1.115*ambient+.45*warm)+flash*.84+milk*.47+gild*.156
            col[i]=rgb(r,g,b)
        }
    }
    private val taps=IntArray(20)
    private fun occlusion(j:Int,d:Float):Double{
        // Short-range screen-space contact shadowing. Ignore distant layers.
        if(d<.098f || j<w*38*aa || j>depth.size-w*38*aa)return 1.0
        var amount=.0
        for(i in 0..19){
            val other=depth[j+taps[i]]
            val diff=(other-d)*45
            if(diff>.001 && diff<.43)amount+=min(1.0,(diff-.001)*(if(i<10)70 else 30))*sat((.43-diff)*4)
        }
        return 1-.019*amount
    }
    private fun finish(){
        val radius=min(32.0,width*.007)
        for(i in taps.indices){
            val dist=aa*radius*(if(i<10).29 else 1.0)
            taps[i]=(cos(i*2.4)*dist).roundToInt()+w*(sin(i*2.4)*dist).roundToInt()
        }
        var out=0
        val scale=1.0/(aa*aa)
        for(row in 0 until height){
            val vy=sq(2.0*row/height-1)
            for(ix in 0 until width){
                val i=row*width+ix
                val base=environment[i]
                val j=row*aa*w+ix*aa
                var r=0;var g=0;var b=0
                for(iy in 0 until aa){
                    var p=j+iy*w
                    for(k in 0 until aa){
                        val c=if(depth[p]>0)paint[p] else base
                        r+=red(c);g+=green(c);b+=blue(c)
                        p++
                    }
                }
                val at=j+(aa/2)*(w+1)
                val occ=occlusion(at,depth[at])
                val vignette=1.0-.055*sq(sq(2.0*ix/width-1)+vy*.68)
                val factor=scale*vignette*occ
                val grain=(rnd(i*739+57)-.5)*4.0+.51
                result[out++]=byte(r*factor+grain).toByte()
                result[out++]=byte(g*factor+grain).toByte()
                result[out++]=byte(b*factor+grain).toByte()
            }
        }
    }
    // A short depth-of-field falloff behind the rider keeps the far ridge
    // atmospheric, and softens the sparkling high-frequency water surface.
    // The scratch space for the horizon is recycled for separable filtering.
    private fun focus(){
        if(width<196 || height<80)return
        val radius=max(1,(width*.00155).roundToInt())
        val inv=1f/(2*radius+1)
        val top=(height*.215).toInt()
        val end=(height*.84).toInt()
        for(y in top until end){
            var i=(y*width)*3
            var r=0;var g=0;var b=0
            for(j in -radius..radius){
                val j0=i+3*max(0,j)
                r+=result[j0].toInt() and 255;g+=result[j0+1].toInt() and 255;b+=result[j0+2].toInt() and 255
            }
            for(x in 0 until width){
                val a=i-3*min(radius,x)
                val c=i+3*min(radius+1,width-1-x)
                environment[y*width+x]=(((r*inv+.5f).toInt()) shl 16) or (((g*inv+.5f).toInt()) shl 8) or (b*inv+.5f).toInt()
                r+=(result[c].toInt() and 255)-(result[a].toInt() and 255)
                g+=(result[c+1].toInt() and 255)-(result[a+1].toInt() and 255)
                b+=(result[c+2].toInt() and 255)-(result[a+2].toInt() and 255)
                i+=3
            }
        }
        val r=IntArray(width);val g=IntArray(width);val b=IntArray(width)
        for(row in top until top+2*radius)for(i in 0 until width){
            val c=environment[row*width+i]
            r[i]+=red(c);g[i]+=green(c);b[i]+=blue(c)
        }
        val weight=min(.881,width/869.0)
        for(row in top+radius until end-radius){
            val y=row.toDouble()/height
            val strength=(weight*ramp(.24,.35,y)*(1-.53*ramp(.7,.805,y))*ramp(.818,.785,y)).toFloat()
            var i=row*width
            for(x in 0 until width){
                val c=environment[i+radius*width];val a=environment[i-radius*width]
                r[x]+=red(c);g[x]+=green(c);b[x]+=blue(c)
                val j=(row*aa+aa/2)*w+x*aa+aa/2
                if(depth[j]<.098f){
                    val p=i*3
                    val pr=result[p].toInt() and 255;val pg=result[p+1].toInt() and 255;val pb=result[p+2].toInt() and 255
                    result[p]=(pr+(r[x]*inv-pr)*strength+.5f).toInt().toByte()
                    result[p+1]=(pg+(g[x]*inv-pg)*strength+.5f).toInt().toByte()
                    result[p+2]=(pb+(b[x]*inv-pb)*strength+.5f).toInt().toByte()
                }
                r[x]-=red(a);g[x]-=green(a);b[x]-=blue(a)
                i++
            }
        }
    }
    fun draw(){
        pass(true)
        shore()
        shade()
        pass(false)
        finish()
        focus()
    }
}
