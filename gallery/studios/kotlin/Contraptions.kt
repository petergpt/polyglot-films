import kotlin.math.*

fun Stage.gear(c:V,r:Double,depth:Double,n:Int,angle:Double,m:Mat=bronze,slots:Int=6,spokes:Mat=m) {
    pose(c,rz=angle){
        val ring=r*(1.0-1.48/n)
        washer(O,r*.725,ring,depth,m,n*2)
        rod(-Z*(depth*.72),Z*(depth*.72),r*.224,spokes,24)
        rim(Z*(depth*.735),r*.155,r*.017,m,24)
        for(i in 0 until slots){
            val a=TAU*i/slots
            val q=V(cos(a),sin(a),.0)
            bar(q*(r*.14),q*(r*.79),r*.14,depth*.79,spokes,Z,min(.022,r*.06))
            rod(q*(r*.82)+Z*(.47*depth),q*(r*.82)+Z*(.61*depth),r*.034,silver,7)
        }
        for(i in 0 until n){
            val a=TAU*i/n
            val d=V(cos(a),sin(a),.0)
            val w=PI*ring/n
            bar(d*(ring-w*.14),d*(r+w*.29),w*.926,depth,m,Z)
        }
    }
}
fun Stage.bookBlock(p:V,w:Double,h:Double,d:Double,cover:Mat,paper:Mat=ivory,closed:Boolean=true) {
    val c=min(h*.14,min(w,d)*.075)
    box(p,w*.955,h-2*c,d*.945,paper,c*.41)
    box(p-Y*(h*.5-c*.5),w,c,d,cover,c*.38)
    if(closed)box(p+Y*(h*.5-c*.5),w,c,d,cover,c*.38)
    rod(p-X*(w*.485)-Z*(d*.493),p-X*(w*.485)+Z*(d*.493),h*.52,cover,14)
    for(j in intArrayOf(-2,-1,1,2)){
        val z=p-X*(w*.485)+Z*(d*j*.168)
        rod(z-Z*(d*.013),z+Z*(d*.013),h*.534,gold,13)
    }
}
fun Stage.ticks(c:V,r:Double,n:Int,m:Mat=black,angle:Double=.0) {
    for(i in 0 until n){
        val a=i*TAU/n+angle
        val d=V(cos(a),sin(a),.0)
        val l=r*if(i%5==0).128 else .067
        plate(c+d*(r-.5*l),d*(l*.5),(Z cross d)*(r*(if(i%5==0).014 else .006)),m)
    }
}
