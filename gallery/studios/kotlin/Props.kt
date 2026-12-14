import kotlin.math.*

fun Stage.gauge(p:V,r:Double,angle:Double,body:Mat=bronze,face:Mat=ivory,marks:Mat=black,n:Int=45) {
    val red=Mat(0xb5341a,.3,4,.2)
    val q=p+Z*(r*.11)
    rod(p-Z*(r*.33),q,r,body,40)
    disk(q+Z*.004,r*.88,face,52)
    rim(q,r*.905,r*.065,body,52)
    rim(q+Z*.008,r*.837,r*.011,marks,44)
    annulus(q+Z*.009,r*.574,r*.756,red,16,Z,-.62,1.0)
    for(j in 0..n) {
        val a=-.72+4.58*j/n
        val vec=V(cos(a),sin(a),.0)
        val len=if(j%5==0).49 else .63
        val d=q+Z*.012
        plate(d+vec*(r*(.79+len)*.5),vec*(r*(.79-len)*.5),(Z cross vec)*(r*if(j%5==0).021 else .009),marks)
        if(j%5==0)disk(d+vec*(r*.42),r*.028,body,8)
    }
    val center=q+Z*.023;val dir=V(cos(angle),sin(angle),.0)
    rod(center-dir*(r*.15),center+dir*(r*.785),r*.045,red,8,r*.012)
    rod(center,center+Z*(r*.092),r*.11,body,18)
    rim(center,r*.19,r*.012,marks,18)
}
fun Stage.valve(p:V,r:Double,angle:Double,body:Mat) {
    val n=6
    pose(p,rz=angle) {
        rim(O,r*.91,r*.082,body,52)
        for(i in 0 until n){
            val d=V(cos(TAU*i/n),sin(TAU*i/n),.0)
            val q=d*(r*.994)
            rod(Z*(-.14*r),q,r*.086,body,12,r*.057)
            ball(q,r*.102,body,12)
        }
        rod(Z*(-.32*r),Z*.028,.24*r,body,24)
        rod(Z*.028,Z*(.028+.07*r),r*.16,silver,6)
    }
}
fun Stage.lantern(p:V,r:Double,h:Double,c:Int=0xff9933,k:Double=1.0,case:Mat=bronze) {
    val q=p+Y*(h*.48);val a=p-Y*(h*.48)
    val m=lit(c,3.4*k)
    egg(p,r*.76,h*.48,r*.76,m,24)
    rod(a,q,r*.69,m,24)
    for(end in arrayOf(q,a)) {
        rod(end-Y*(r*.14),end+Y*(r*.14),r*1.22,case,28)
        rim(end,r*1.14,r*.1,case,32,Y)
    }
    for(i in 0 until 10) {
        val u=TAU*i/10;val d=V(sin(u),.0,cos(u))*(r*.92)
        rod(a+d,q+d,r*.044,case,7)
    }
    rim(p-Y*(h*.20),r*.93,r*.031,case,36,Y)
    rim(p+Y*(h*.20),r*.93,r*.031,case,36,Y)
    lathe(q,Y,case,32,.0,r*1.25,r*.29,r*1.07,r*.63,r*.52,r*.74,r*.39,r*.75,.0)
    glow(p+Z*r,r*3.4,c,.17*k)
    glow(p+Z*r,r*1.32,c,.21*k)
}
fun Stage.pipe(a:V,b:V,r:Double,m:Mat=bronze,cuffs:Int=2,cuff:Mat=gold) {
    rod(a,b,r,m,20)
    val d=(b-a).unit()
    for(i in 0 until cuffs){
        val p=at(a,b,(i+.5)/cuffs)
        rod(p-d*(.42*r),p+d*(.42*r),r*1.18,cuff,24)
        for(s in -1..1 step 2)rim(p+d*(s*.35*r),r*1.19,.04*r,m,24,d,6)
    }
}
fun Stage.drift(seed:Int,n:Int,min:V,max:V,c:Int,k:Double,r:Double=.008,v:Double=.24) {
    for(i in 0 until n) {
        val j=i*3001+seed
        val u=rr(j+13);val m=t*v
        val pos=V(lerp(min.x,max.x,rr(j+3))+.21*sin(TAU*(m+u)),lerp(min.y,max.y,rr(j+9))+m*(rr(j+8)+.5),lerp(min.z,max.z,rr(j+7))+.16*cos(TAU*(m+u)))
        glow(pos,r*(.4+1.5*rr(j+34)),c,k*(.12+.88*sq(cos(TAU*(u+t*.47)))),5)
    }
}
fun cat(x:Double,vararg a:Double):Double {
    val k=sat(x)*(a.size-1);val i=k.toInt().coerceAtMost(a.size-2);val u=k-i
    val p=a[max(0,i-1)];val q=a[i];val r=a[i+1];val s=a[min(a.size-1,i+2)]
    return q+.5*u*((r-p)+u*((2*p-5*q+4*r-s)+u*(3*(q-r)+s-p)))
}
