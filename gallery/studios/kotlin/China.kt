import kotlin.math.*

val china by lazy {Mat(0xfdf9ea,.72,7,.04,.0,stone,.63)}
val cobalt by lazy {Mat(0x1456a3,.55,7,.11,.0,etched)}
val tea=Mat(0x9b370e,.65,7,.27,.023)
fun Stage.saucer(p:V,r:Double,m:Mat=china,trim:Mat=cobalt) {
    lathe(p,Y,m,44,.0,.0,.002,r*.42,r*.07,r*.81,r*.17,r,r*.20,r,r*.19,r*.93,r*.09,r*.54,r*.083,.0)
    rim(p+Y*(r*.18),r*.952,r*.017,trim,45,Y)
    rim(p+Y*(r*.145),r*.788,r*.008,trim,44,Y)
}
fun Stage.teaCup(p:V,r:Double,m:Mat=china,trim:Mat=cobalt,coffee:Mat=tea) {
    saucer(p,r*1.55,m,trim)
    val q=p+Y*(r*.122)
    lathe(q,Y,m,44,.0,.0,.0,.48*r,.09*r,.50*r,.15*r,.62*r,.31*r,.77*r,.56*r,.89*r,.96*r,.973*r,1.08*r,r,1.12*r,.992*r,1.09*r,.94*r,.83*r,.92*r,.26*r,.52*r,.19*r,.0)
    rim(q+Y*(r*1.108),r*.975,r*.024,gold,55,Y)
    rim(q+Y*(r*.88),r*.969,r*.043,trim,48,Y)
    rim(q+Y*(r*.75),r*.954,r*.011,trim,48,Y)
    disk(q+Y*(r*.921),r*.938,coffee,54,Y)
    wire(q+V(.928,.87,.0)*r,q+V(1.75,1.42,.0)*r,q+V(1.72,.39,.0)*r,q+V(.77,.32,.0)*r,.083*r,m,19,9)
    for(i in 0 until 18){
        val a=i*TAU/18
        val d=V(cos(a),.0,sin(a))
        egg(q+Y*(r*.515)+d*(r*.88),r*.049,r*.089,r*.048,trim,7,4)
    }
}
fun Stage.teaPot(p:V,r:Double,m:Mat=china,trim:Mat=cobalt) {
    lathe(p,Y,m,56,.0,.0,.0,r*.62,.06*r,r*.65,.13*r,r*.62,.21*r,r*.75,.48*r,r*.945,.84*r,r,.99*r,r*.97,1.24*r,r*.82,1.47*r,r*.49,1.52*r,r*.50,1.57*r,r*.56,1.58*r,.0)
    rim(p+Y*(r*.131),r*.625,r*.026,trim,54,Y)
    rim(p+Y*(r*.473),r*.953,r*.039,trim,54,Y)
    rim(p+Y*(r*.392),r*.910,r*.017,gold,56,Y)
    rim(p+Y*(r*1.24),r*.819,r*.029,trim,54,Y)
    rim(p+Y*(r*1.291),r*.75,r*.014,gold,56,Y)
    rim(p+Y*(r*1.563),r*.552,r*.032,gold,48,Y)
    egg(p+Y*(1.61*r),r*.54,r*.14,r*.54,trim,36)
    ball(p+Y*(1.83*r),r*.139,gold,18)
    wire(p+V(.72,.51,.0)*r,p+V(1.39,.71,.0)*r,p+V(1.18,1.12,.0)*r,p+V(1.64,1.32,.0)*r,.316*r,m,23,18,.136*r)
    val mouth=p+V(1.64,1.32,.0)*r
    val angle=V(.87,.49,.0).unit()
    rim(mouth,.146*r,.018*r,gold,21,angle)
    disk(mouth+angle*.002,r*.143,black,22,angle)
    wire(p+V(-.70,.34,.0)*r,p+V(-1.92,.35,.0)*r,p+V(-1.64,1.61,.0)*r,p+V(-.68,1.32,.0)*r,.092*r,trim,27,10)
    for(i in 0 until 24) {
        pose(p,ry=TAU*i/24) {
            val b=V(.0,r*.826,r)
            egg(b,r*.061,r*.19,r*.021,trim,8,5)
            egg(b+Z*(r*.023),r*.023,r*.106,r*.017,gold,8,4)
            ball(b-Y*(r*.249)-Z*(r*.015),r*.037,trim,7)
            ball(b+Y*(r*.251)-Z*(r*.062),r*.038,trim,7)
        }
    }
}
fun Stage.steam(src:V,height:Double,radius:Double,seed:Int=5,amount:Double=.19,c:Int=0xe8eee8,wind:Double=.08) {
    for(i in 0 until 99){
        val j=seed+i*1057;val u=fract(rr(j+21)+t*(2.12+rr(j+27)*.64))
        val k=rr(j+17)
        val x=(k-.5)*radius+.75*radius*sin(u*8.0+8.2*t+1.87*k)+wind*u*u*height
        val z=.32*radius*cos(k*5+u*6+t*5)
        val a=radius*(.52+1.36*u)*(.46+.7*rr(j+4))
        val q=src.off(x,u*height,z)
        glow(q,a,c,.92,4,amount*sm(.0,.16,u)*sm(1.0,.13,u))
    }
}
fun Stage.tableLamp(p:V,r:Double,m:Mat=gold,c:Int=0xffbc5e) {
    val h=3.72*r
    lathe(p,Y,m,38,.0,.0,.0,r*.78,.07*r,r*.84,.22*r,r*.79,.32*r,r*.3,.42*r,r*.16,.53*r,r*.16,.71*r,r*.26,.89*r,r*.25,1.23*r,r*.106,h*.78,r*.093,h*.84,r*.32,h*.9,r*.13,h,.0)
    val shade=p+Y*(h*.81)
    val n=64
    for(i in 0 until n) {
        val a=i*TAU/n;val b=(i+1)*TAU/n
        val d=V(cos(a),.0,sin(a));val e=V(cos(b),.0,sin(b))
        val lo=r+if(i%2==0).058*r else .0
        val hi=r+if(i%2==1).058*r else .0
        val top=shade+Y*r
        face(shade+d*lo,shade+e*hi,top+e*(hi*.57),top+d*(lo*.57),lit(c,if(i%2==0)1.23 else .72))
    }
    rim(shade,r*1.048,r*.027,m,64,Y)
    rim(shade+Y*r,r*.607,r*.026,m,54,Y)
    ball(shade+Y*(1.06*r),.095*r,m,16)
    glow(shade+Y*(.34*r)+Z*(.96*r),r*2.33,c,.18)
}
