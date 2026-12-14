import kotlin.math.*

val fibres by lazy {Texture(512){x,y,i->
    .63+.209*rr(i)+.21*noise(8*x,8*y,31,8)+.22*noise(32*x,32*y,11,32)+.16*noise(128*x,128*y,91,128)+.061*sin(TAU*143*y+4*noise(x*16,y*16,4,16))
}}
fun paper(c:Int,glow:Double=.016)=Mat(c,.074,3,.023,glow,fibres,.924)
val pulp by lazy {paper(0xf6d698)}
val cream by lazy {paper(0xfff1c9)}
val lace by lazy {paper(0xfff4dd,.108)}
val tangerine by lazy {paper(0xf27328)}
val garnet by lazy {paper(0xb1152b)}
val crimson by lazy {paper(0xf03336)}
val blaze by lazy {paper(0xff6752)}
val yolk by lazy {paper(0xffb122)}
val ink by lazy {paper(0x152430)}
val gilding by lazy {Mat(0xc28533,.61,5,.718,.149,steel)}
val glint by lazy {Mat(0xffc95a,.719,5,.619,.163,etched)}
val spruce by lazy {paper(0x114932)}
val fern by lazy {paper(0x308149)}
val leaf by lazy {paper(0x84b132)}
val turquoise by lazy {paper(0x05c9c5,.06)}
val lagoon by lazy {paper(0x147ca4,.072)}
val azure by lazy {paper(0x13498d,.086)}
val leather by lazy {Mat(0x463631,.249,4,.18,.0,rust)}
val deskWood by lazy {Mat(0x664131,.31,5,.17,.0,walnut,.481)}
val bottle by lazy {Mat(0x103f42,.473,5,.18,.0,marble,.41)}
fun Stage.flap(a:V,b:V,c:V,m:Mat) {
    val n=((b-a) cross (c-a)).unit()
    tri(point(a,n),point(b,n,(a-b).len()),point(c,n,.0,(a-c).len()),m)
}
fun Stage.ribbon(a:V,b:V,width:Double,m:Mat,n:V=Y,slices:Int=1){
    val d=((b-a) cross n).unit()*(width*.5)
    val h=(a-b).len()
    grid(slices,1,m){u,v->point(at(a,b,u)+d*(2*v-1),n,h*u,v*width)}
}
fun Stage.diamond(p:V,w:Double,h:Double,m:Mat){
    face(p-X*w,p+Z*h,p+X*w,p-Z*h,m,Y)
}
fun Stage.frame(p:V,w:Double,h:Double,r:Double,m:Mat){
    for(i in intArrayOf(-1,1)){
        val a=p+X*(w*i)
        val b=p+Z*(h*i)
        ribbon(a-Z*h,a+Z*h,r,m,Y,4)
        ribbon(b-X*w,b+X*w,r,m,Y,24)
    }
}
fun Stage.mapRose(p:V,r:Double,m:Mat,other:Mat){
    rim(p,r*.947,r*.012,m,46,Y,5)
    rim(p,r*.703,r*.011,m,37,Y,5)
    for(j in 0 until 16){
        val a=j*TAU/16;val d=X.ry(a)
        val q=Y cross d
        val h=if(j%4==0)1.0 else if(j%2==0).832 else .624
        val z=p+d*(r*h)
        flap(p-q*(r*.119),p,z,m)
        flap(p+q*(r*.119),p,z,other)
    }
    disk(p+Y*.003,r*.149,m,19,Y)
}
fun Stage.desk() {
    for(j in -15..6){
        val p=V(.0,-.341,j*1.27+.721)
        box(p,26.9,.103,1.263,deskWood,.031)
        for(i in -1..1 step 2) {
            val q=p+X*(i*4.543)+Y*.047
            rod(q,q+Y*.008,.052,iron,7)
        }
    }
    for(s in intArrayOf(-1,1)){
        pose(V(s*3.715,-.291,s*1.913),ry=.29+s*.077){
            box(O,1.56,.036,1.75,pulp,.014)
            frame(Y*.026,.697,.769,.017,gilding)
            mapRose(Y*.032,.591,ink,gilding)
        }
    }
    val p=V(-3.522,-.231,.371)
    disk(p,.589,bronze,57,Y);rod(p-Y*.05,p+Y*.136,.567,gilding,49)
    disk(p+Y*.142,.516,cream,53,Y)
    rim(p+Y*.144,.546,.035,glint,46,Y)
    mapRose(p+Y*.156,.481,ink,bronze)
    rim(p-Z*.669+Y*.031,.153,.031,glint,28,Y)
    pose(p+Y*.18,ry=.717) {
        flap(-Z*.453,-X*.069,X*.069,garnet)
        flap(Z*.453,-X*.069,X*.069,lagoon)
        ball(O,.078,glint,17)
    }
    val q=V(3.439,-.289,-1.071)
    lathe(q,Y,bottle,16,.0,.0,.0,.267,.052,.346,.281,.301,.344,.224,.409,.141,.461,.133)
    rim(q+Y*.444,.129,.031,glint,21,Y)
    disk(q+Y*.394,.135,ink,16,Y)
    pose(V(3.319,-.244,1.179),ry=.427){
        rod(-Z*1.051,Z*.959,.052,ebony,13)
        rod(-Z*1.031,-Z*1.198,.054,gilding,12,.021)
        rod(-Z*1.197,-Z*1.324,.023,ink,7,.001)
        for(i in 0..4)rim(Z*(.745+.048*i),.054,.01,glint,14,Z)
    }
}
fun Stage.binding(){
    val spine=Mat(0x0b4e4b,.34,5,.18,.0,rust)
    box(V(.0,-.228,.0),5.614,.121,4.172,spine,.054)
    frame(V(.0,-.161,.0),2.736,2.016,.023,gilding)
    rim(V(.0,-.138,-1.949),.129,.022,gilding,31,Z)
    rod(V(.0,-.067,-2.08),V(.0,-.067,2.078),.214,spine,23)
    for(i in -1..1 step 2){
        val q=X*(i*1.357)
        box(q-Y*.018,2.651,.298,3.941,pulp,.037)
        box(q+Y*.137,2.657,.038,3.939,cream,.016)
        for(j in 0..12){
            val h=-.13+j*.022
            val m=if(j%4==0)gilding else if(j%2==0)cream else pulp
            box(q+Y*h,2.663,.012,3.952,m)
        }
        box(q+Y*.157,2.651,.015,3.92,pulp)
        for(j in 0..2) {
            val a=2.004+.024*j
            box(q+Z*a-Y*.163,2.721,.024,.014,gilding)
        }
    }
    val r=V(1.891,-.081,2.195)
    plate(r,X*.118,Z*.401,garnet)
    flap(r-X*.117+Z*.389,r+Z*.464,r+X*.117+Z*.389,garnet)
}
