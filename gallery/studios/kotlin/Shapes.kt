import kotlin.math.*

fun Stage.face(a:V,b:V,c:V,d:V,m:Mat,n:V=((b-a) cross (d-a)).unit(),su:Double=(b-a).len(),sv:Double=(d-a).len()) {
    quad(point(a,n),point(b,n,su,.0),point(c,n,su,sv),point(d,n,.0,sv),m)
}
fun Stage.plate(p:V,x:V,y:V,m:Mat,n:V=(x cross y).unit())=face(p-x-y,p+x-y,p+x+y,p-x+y,m,n)
fun Stage.box(p:V,x:Double,y:Double,z:Double,m:Mat,b:Double=.0) {
    if(b>0){bevel(p,x,y,z,m,b);return}
    val i=X*(x*.5);val j=Y*(y*.5);val k=Z*(z*.5)
    plate(p+k,i,j,m,Z);plate(p-k,i,j,m,-Z)
    plate(p+j,i,k,m,Y);plate(p-j,i,k,m,-Y)
    plate(p+i,k,j,m,X);plate(p-i,k,j,m,-X)
}
private fun Stage.bevel(p:V,x:Double,y:Double,z:Double,m:Mat,r:Double) {
    val d=min(r,min(x,min(y,z))*.49)
    val i=X*(x*.5-d);val j=Y*(y*.5-d);val k=Z*(z*.5-d)
    plate(p+k+Z*d,i,j,m,Z); plate(p-k-Z*d,i,j,m,-Z)
    plate(p+j+Y*d,i,k,m,Y); plate(p-j-Y*d,i,k,m,-Y)
    plate(p+i+X*d,k,j,m,X); plate(p-i-X*d,k,j,m,-X)
    fun edge(center:V,v:V,a:V,b:V) {
        // Mixed normals give the exposed edge a polished highlight without many strips.
        val n=(a+b*.26).unit();val l=(b+a*.26).unit()
        val e=v.len()
        quad(point(center-v+a*d,n,-e,.0),point(center+v+a*d,n,e,.0),point(center+v+b*d,l,e,d),point(center-v+b*d,l,-e,d),m)
    }
    for(ix in -1..1 step 2)for(iy in -1..1 step 2){
        val a=ix.toDouble();val b=iy.toDouble()
        edge(p+i*a+j*b,k,X*a,Y*b)
        edge(p+i*a+k*b,j,X*a,Z*b)
        edge(p+j*a+k*b,i,Y*a,Z*b)
        for(iz in -1..1 step 2) {
            val c=iz.toDouble();val q=p+i*a+j*b+k*c
            tri(point(q+X*(a*d),X*a),point(q+Y*(b*d),Y*b),point(q+Z*(c*d),Z*c),m)
        }
    }
}
fun Stage.bar(a:V,b:V,w:Double,d:Double,m:Mat,up:V=Z,round:Double=.0) {
    val x=(b-a).unit();val y=if(abs(x dot up)>.999)x.ortho().unit() else (up cross x).unit()
    axes((a+b)*.5,x,y,x cross y){box(O,(b-a).len(),w,d,m,round)}
}
inline fun Stage.grid(nx:Int,ny:Int,m:Mat,vertex:Stage.(Double,Double)->Vertex) {
    var row=Array(nx+1){vertex(it.toDouble()/nx,.0)}
    for(j in 1..ny) {
        val v=j.toDouble()/ny
        val next=Array(nx+1){vertex(it.toDouble()/nx,v)}
        for(i in 0 until nx)quad(row[i],row[i+1],next[i+1],next[i],m)
        row=next
    }
}
fun Stage.egg(p:V,x:Double,y:Double,z:Double,m:Mat,n:Int=18,k:Int=n/2) {
    grid(n,k,m){u,v->
        val a=TAU*u;val b=(v-.5)*PI;val h=cos(b);val i=cos(a)*h;val j=sin(b);val l=sin(a)*h
        point(p.off(x*i,y*j,z*l),V(i/x,j/y,l/z).unit(),u*TAU*x,v*y*PI)
    }
}
fun Stage.ball(p:V,r:Double,m:Mat,n:Int=12)=egg(p,r,r,r,m,n)
fun Stage.rod(a:V,b:V,r:Double,m:Mat,n:Int=12,end:Double=r,cap:Boolean=true) {
    val h=(b-a).len();if(h<.000001)return
    val z=(b-a)/h;val x=z.ortho().unit();val y=z cross x;val slope=(r-end)/h
    val centerA=point(a,-z);val centerB=point(b,z)
    var prev=point(a+x*r,(x+z*slope).unit());var top=point(b+x*end,(x+z*slope).unit(),.0,h)
    var pa=point(a+x*r,-z,r,.0);var pb=point(b+x*end,z,end,.0)
    for(i in 1..n){
        val t=TAU*i/n;val d=x*cos(t)+y*sin(t);val norm=(d+z*slope).unit()
        val s=point(a+d*r,norm,t*r,.0);val q=point(b+d*end,norm,t*r,h)
        quad(prev,s,q,top,m);prev=s;top=q
        if(cap) {
            val da=point(a+d*r,-z,r*cos(t),r*sin(t));val db=point(b+d*end,z,end*cos(t),end*sin(t))
            tri(pa,centerA,da,m);tri(pb,db,centerB,m);pa=da;pb=db
        }
    }
}
fun Stage.disk(p:V,r:Double,m:Mat,n:Int=48,z:V=Z) {
    val x=z.ortho().unit();val y=z cross x
    val o=point(p,z)
    var prev=point(p+x*r,z,r,.0)
    for(i in 1..n){
        val a=i*TAU/n
        val q=point(p+(x*cos(a)+y*sin(a))*r,z,r*cos(a),r*sin(a))
        tri(o,prev,q,m);prev=q
    }
}
fun Stage.annulus(p:V,inside:Double,out:Double,m:Mat,n:Int=64,z:V=Z,phase:Double=.0,span:Double=TAU) {
    val x=if(abs(z.z)>.999)X else z.ortho().unit();val y=z cross x
    grid(n,1,m){u,v->
        val d=lerp(inside,out,v);val a=u*span+phase
        point(p+(x*cos(a)+y*sin(a))*d,z,u*span*out,v*(out-inside))
    }
}
fun Stage.washer(p:V,ri:Double,ro:Double,th:Double,m:Mat,n:Int=64,z:V=Z) {
    val v=z*(.5*th)
    annulus(p+v,ri,ro,m,n,z);annulus(p-v,ri,ro,m,n,-z)
    rod(p-v,p+v,ri,m,n,cap=false);rod(p-v,p+v,ro,m,n,cap=false)
}
fun Stage.rim(p:V,r:Double,t:Double,m:Mat,n:Int=48,z:V=Z,sides:Int=8,phase:Double=.0,span:Double=TAU) {
    val x=if(abs(z.z)>.999)X else z.ortho().unit();val y=z cross x
    grid(n,sides,m){u,v->
        val a=u*span+phase;val d=x*cos(a)+y*sin(a)
        val b=v*TAU;val l=d*cos(b)+z*sin(b)
        point(p+d*r+l*t,l,u*span*r,v*TAU*t)
    }
}
// Revolve a profile of height-radius pairs. Tapered pottery and machined parts share this lathe.
fun Stage.lathe(p:V,axis:V,m:Mat,n:Int,vararg coords:Double) {
    val x=axis.ortho().unit();val y=axis cross x;val k=coords.size/2
    var row=arrayOfNulls<Vertex>(n+1)
    for(j in 0 until k){
        val h=coords[j*2];val r=coords[j*2+1]
        val a=max(0,j-1);val b=min(k-1,j+1)
        val rise=coords[b*2]-coords[a*2];val run=coords[b*2+1]-coords[a*2+1]
        val next=arrayOfNulls<Vertex>(n+1)
        for(i in 0..n){
            val angle=TAU*i/n;val radial=x*cos(angle)+y*sin(angle)
            val q=point(p+axis*h+radial*r,(radial*rise-axis*run).unit(),angle*r,h)
            next[i]=q
            if(j>0&&i>0)quad(row[i-1]!!,row[i]!!,q,next[i-1]!!,m)
        }
        row=next
    }
}
fun Stage.line(points:List<V>,r:Double,m:Mat,n:Int=8,end:Double=r) {
    if(points.size<2)return
    var last: Array<Vertex>?=null;var l=.0;var axis=(points[1]-points[0]).unit().ortho().unit()
    for(i in points.indices) {
        val p=points[i]
        val z=(points[min(points.size-1,i+1)]-points[max(i-1,0)]).unit()
        if(i>0)l+=(points[i]-points[i-1]).len()
        val y=(z cross axis).unit();axis=(y cross z).unit()
        val radius=lerp(r,end,i.toDouble()/(points.size-1))
        val row=Array(n+1){j->
            val a=TAU*j/n;val d=axis*cos(a)+y*sin(a)
            point(p+d*radius,d,l,a*radius)
        }
        val prev=last
        if(prev!=null)for(j in 0 until n)quad(prev[j],prev[j+1],row[j+1],row[j],m)
        last=row
    }
}
inline fun Stage.path(k:Int,r:Double,m:Mat,n:Int=8,end:Double=r,at:(Double)->V) =
    line(List(k+1){at(it.toDouble()/k)},r,m,n,end)
fun Stage.wire(a:V,b:V,c:V,d:V,r:Double,m:Mat,k:Int=20,n:Int=8,end:Double=r) =
    path(k,r,m,n,end){curve(a,b,c,d,it)}
