import kotlin.math.*

private val surf by lazy {paper(0x61eddb,.097)}
private val shoal by lazy {paper(0x0187aa,.081)}
private val cobaltInk by lazy {paper(0x10437c,.096)}
private val pool by lazy {paper(0x05aebf,.127)}
private val skyPaper by lazy {paper(0x048dbe,.18)}
private val mist by lazy {paper(0xacf8e5,.147)}
val shellFoam by lazy {paper(0xfff2d2,.117)}
private val forest by lazy {paper(0x01615f,.112)}
private val moss by lazy {paper(0x1a937b,.097)}
private val chalk by lazy {paper(0xd4a363,.073)}
private val rock by lazy {paper(0x383b54,.117)}
private val stripeRed by lazy {paper(0xec3832,.158)}

private fun Stage.cloud(p:V,r:Double){
    val count=6
    for(i in 0 until count){
        val u=i/(count-1.0)
        val radius=r*(.142+.207*sin(PI*u))
        val q=p+V(r*(u-.5),.16*r*sin(PI*u),.006*i)
        disk(q,radius,if(i<3)mist else shellFoam,23)
        plate(q-X*(radius*.119),X*(radius*.86),Y*(radius*.32),if(i<3)mist else shellFoam)
    }
    val q=p+Y*(.021*r)+Z*.044
    plate(q,X*(r*.676),Y*(r*.106),shellFoam)
    for(i in 0..2) {
        val b=p+V(-.424*r+i*.166*r,-.231*r-.037*i,.031)
        plate(b,X*(r*(.164+.227*rr(i+672))),Y*(r*.017),mist)
    }
}
// Fold the blue stage from the two halves of the binding.
private fun Stage.skyPanel(side:Int,k:Double) {
    if(k<=.001)return
    val s=side.toDouble()
    val q=V(.0,.223,-1.761)
    val unfold=sm(.0,.367,k)
    if(unfold<.007)return
    axes(q,X*s,Y,Z){
        pose(rx=(1-k)*1.384){
            val w=2.611
            fun height(u:Double)=1.419+.436*sm(1.0,.733,u)+.318*sin(PI*u)+.513*(1-u)
            
            val band=Array(12){paper(tint(0x0ebfbc,0x1278af,it/11.0),.371)}
            for(j in 0..11){
                grid(30,1,band[j]){u,v->
                    val a=(j+v)/12
                    val y=height(u)*a*unfold
                    val pleat=-.116*(if(j%2==0)v else 1-v)*(1-unfold)
                    val dir=if(j%2==0)1 else -1
                    point(V(w*u,y,pleat-.047*u),V(.0,(1-unfold)*dir,unfold).unit(),w*u,y)
                }
            }
            grid(28,1,shellFoam){u,v->
                val h=height(u)*unfold
                point(V(w*u,h+.039*v*unfold,-.047*u),Z,u,v)
            }
            if(unfold<.998)return@pose
            if(side>0){
                val p=V(1.413,1.494,.01)
                for(j in 0 until 20){
                    val a=j*TAU/20+.021*t
                    val d=X.rz(a)
                    val q=Y.rz(a)*.034
                    flap(p+d*.348+q,p+d*.348-q,p+d*.631,yolk)
                }
                disk(p+Z*.011,.379,cream,48)
                disk(p+Z*.027,.351,yolk,48)
                rim(p+Z*.041,.305,.009,lace,38)
                cloud(V(1.941+.083*sin(t*.081),1.285,.126),.711)
                cloud(V(.442+.181*sin(t*.041),2.042,.086),.426)
            }else{
                cloud(V(.843+.19*sin(t*.041),1.834,.051),.528)
                cloud(V(1.846+.092*sin(t*.063),1.343,.061),.831)
            }
        }
    }
}
private fun Stage.gull(p:V,r:Double,phase:Double) {
    pose(p,ry=.161*sin(phase),rz=.14*sin(phase*.77)){
        for(s in intArrayOf(-1,1)) {
            val hinge=V(.389*s,.221+.224*sin(phase),-.055)*r
            val end=V(.943*s,.247+.479*sin(phase-.88),-.168)*r
            val q=V(.044*s,.023,.089)*r
            face(q,hinge,end,at(end,q,.461)-Y*(.038*r),shellFoam)
            flap(end,at(end,hinge,.291),at(end,q,.193),ink)
        }
        egg(O,r*.089,r*.071,r*.252,shellFoam,9)
        rod(Z*(r*.169),Z*(r*.362),r*.041,tangerine,6,r*.005)
    }
}
private fun Stage.hills(p:V,l:Double,h:Double,m:Mat,shade:Mat,seed:Int) {
    val n=11
    fun crest(i:Int):V{
        val u=i.toDouble()/n
        val v=max(.0,sin(PI*u)).pow(.653)
        return p+V(l*u,h*(.121+.873*v)*(.731+.362*rr(i+seed)),.094*sin(i*4.311))
    }
    for(j in 0 until n){
        val a=crest(j);val b=crest(j+1)
        val c=p+X*(l*j/n);val d=p+X*(l*(j+1)/n)
        flap(a,b,c,if(j%2==0)m else shade)
        flap(b,c,d,if(j%2==0)shade else m)
        face(a,b,b-Y*.057,a-Y*.078,leaf)
    }
}
private fun Stage.cypress(p:V,h:Double){
    val w=.211*h
    rod(p,p+Y*(h*.681),.011,rock,5)
    for(i in 0..2) {
        val q=p+Y*(h*(.15+.213*i))
        val tip=q+Y*(.436*h)
        val d=X*(w*(1-.174*i))
        flap(q-d,q+Z*.067,tip,forest)
        flap(q+d,q+Z*.067,tip,moss)
    }
}
private fun Stage.house(p:V,w:Double,h:Double,m:Mat,roof:Mat) {
    val r=w*.546;val d=w*.417
    box(p+Y*(h*.5),w,h,d*2,m)
    val base=p+Y*h
    for(k in intArrayOf(-1,1)){
        val q=base+Z*(d*k)
        flap(q-X*r,q+X*r,q+Y*(w*.419),m)
        val u=base+X*(k*r)-Y*.016
        val v=base+Y*(w*.432)
        face(u+Z*(d+.019),u-Z*(d+.019),v-Z*(d+.019),v+Z*(d+.019),roof)
        val a=p+X*(k*w*.269)+Y*(h*.616)+Z*(d+.002)
        plate(a,X*(w*.079),Y*(h*.144),ink)
        plate(a+Z*.007,X*(w*.039),Y*(h*.101),yolk)
    }
    val q=p+Y*(h*.198)+Z*(d+.002)
    plate(q,X*(w*.104),Y*(h*.198),forest)
    box(base+V(.104*w,.296*w,.09*w),.047,.183,.047,pulp)
}
private fun Stage.tower(p:V){
    val q=p+Y*.843
    val s=8
    for(i in 0..4){
        val h=.171*i
        rod(p+Y*h,p+Y*(h+.171),.229-.021*i,if(i%2==0)shellFoam else stripeRed,s,.208-.021*i)
    }
    for(i in 0..2) {
        val m=p+Y*(.194+i*.238)+Z*(.207-i*.021)
        plate(m,X*.027,Y*.047,ink)
    }
    rod(q-Y*.017,q+Y*.049,.21,cobaltInk,11)
    rim(q+Y*.118,.203,.009,shellFoam,15,Y)
    for(j in 0..9){
        val a=TAU*j/10
        val v=X.ry(a)
        rod(q+v*.202,q+v*.202+Y*.121,.008,cobaltInk,6)
        if(j%2==0)rod(q+v*.117,q+v*.117+Y*.263,.011,ink,6)
    }
    val k=.617+.381*sin(.282*t)
    rod(q+Y*.047,q+Y*.249,.104,lit(0xffc42a,1.488+k),10)
    rod(q+Y*.25,q+Y*.373,.174,stripeRed,10,.021)
    ball(q+Y*.395,.031,gilding,9)
    glow(q+Y*.151+Z*.132,.32,0xff8c13,.36+.424*k)
}
private fun Stage.harbour(side:Int,f:Double){
    if(f<.001)return
    val deploy=sm(.0,.436,f)
    if(deploy<.002)return
    val base=V(.0,.238,-.927)
    axes(base,X*side.toDouble(),Y*deploy,Z*deploy){
        // The cliff is a concertina with staggered valley and mountain folds.
        pose(rx=1.307*(1-f)){
            hills(V(.511,.0,-.366),2.069,1.018,forest,moss,side*332)
            hills(V(1.054,.0,.0),1.544,.923,cobaltInk,rock,side*551)
            hills(V(1.306,.0,.155),1.343,.581,rock,chalk,side*191)
            for(i in 0..5){
                val q=V(.791+.214*i,.483+.128*sin(i*.71),-.149)
                cypress(q,.358+.272*rr(i+312+side*21))
            }
            if(side<0) {
                rod(V(1.991,.0,.094),V(1.991,.682,.094),.369,rock,7,.272)
                rod(V(1.991,.646,.094),V(1.991,.688,.094),.291,leaf,7)
                tower(V(1.991,.669,.094))
                house(V(1.444,.467,.084),.321,.366,cream,stripeRed)
            }else{
                for(i in 0..3){
                    val q=V(1.119+i*.377,.397+.343*sin(i*.979),.093)
                    val m=when(i){1->yolk;2->cream;else->blaze}
                    val pier=V(q.x,q.y*.5,.078)
                    box(pier,.336,q.y,.321,if(i%2==0)rock else cobaltInk)
                    box(q-Y*.024,.383,.064,.346,chalk)
                    house(q,.324,.396+.381*rr(i+674),m,if(i%2==0)stripeRed else cobaltInk)
                }
            }
        }
    }
}
private fun Stage.wave(p:V,width:Double,h:Double,index:Int,m:Mat,rise:Double,front:Boolean) {
    if(rise<.004)return
    val n=96
    val period=.694+.056*sin(index*9.16)
    val phase=index*1.071+.113*t+.017*index*t
    fun height(x:Double):Double {
        val k=TAU*x/period+phase
        val end=sm(.627,2.611,abs(x))
        val crest=.51+.261*sin(k)+.157*sin(2*k+.911)+.118*cos(k*.47)
        return h*(.559+.331*crest+.212*end)+if(front)end*(.091+.234*crest) else .115*crest
    }
    fun edge(x:Double,y:Double,offset:Double=.0):V{
        val top=height(x)
        val u=top*y
        val z=(if(index%2==0)1.0 else -1.0)
        val lean=cos((rise-.031)*PI*.5)
        val b=PI*.5*(1-rise)
        val back=offset+.03*sin(TAU*x/1.104)*rise
        return p+V(x,u*rise,back+u*lean*z)
    }
    for(i in 0 until n) {
        val x=-width*.5+i*width/n
        val j=x+width/n
        val b=edge(x,.0);val c=edge(j,.0)
        val a=edge(x,1.0);val d=edge(j,1.0)
        face(a,b,c,d,m)
        val u=edge(x,.923,.003);val v=edge(j,.923,.003)
        face(a,d,v,u,if(index%2==0)shellFoam else surf)
    }
    if(rise<.168)return
    for(i in 0 until 12) {
        val x=(i-5.5)*.396+.028*sin(.098*t+i)
        val a=edge(x,.543,.009)
        val j=index*41+i
        val b=edge(x+.117+.083*rr(j),.543,.012)
        ribbon(a,b,.011,if(i%3==0)surf else mist,Z)
    }
    for(j in -6..6){
        val x=period*(j+.19-phase/TAU)
        if(abs(x)>width*.5-.191)continue
        val idx=j+12*index
        if(rr(idx+723)<.371)continue
        val k=sm(width*.5-.191,width*.5-.342,abs(x))*rise*(.543+.531*rr(idx+361))
        if(k<.017)continue
        val q=edge(x,.957,.016)
        val r=(if(front).079 else .091)*k
        path(23,.019*k,shellFoam,6,.005){u->
            val phi=5.323*u
            val rad=r*(1-.703*u)
            q+V(-rad*cos(phi),rad*sin(phi),.012*u)
        }
        val d=q+V(-.104,.068,.026)*k
        disk(d,.017*k,shellFoam,8)
        disk(d+V(.046,.056,.0)*k,.021*k,shellFoam,8)
    }
}
fun Stage.seaSurface(x:Double,z:Double,rise:Double):V {
    val h=.168+.023*sin(11.6*x+7.791*z-.173*t)+.019*cos(12.51*z-3.1*x+.139*t)
    val splash=bellAt(97.0,6.732,t)*.046*sin(19*abs(z-.719)-.772*t)
    val ds=sm(.0,.211,rise)
    val start=if(x<.0).208 else .176
    val rip=sm(.54,1.0,rise)*.011*sin(x*19+z*9)
    return V(x,lerp(start,.217,ds)+rise*(h+splash)+rip,z)
}
private fun Stage.deck(rise:Double){
    if(rise<.001)return
    val n=43
    fun p(x:Double,z:Double)=seaSurface(x,z,rise)
    grid(n,28,paper(tint(0x147ca4,0x00b4bf,rise),.066)){u,v->
        val x=5.257*(u-.5);val z=v*2.249-.547
        val q=p(x,z)
        point(q,((p(x,z+.011)-q) cross (p(x+.011,z)-q)).unit(),x,z)
    }
    for(i in 0..114){
        val z=-.474+2.143*rr(i*419)
        val x=-2.498+4.762*rr(i*483)+.119*sin(.112*t+i)
        val a=p(x,z)+Y*.008
        val b=p(x+.049+.167*rr(i*311),z)+Y*.009
        ribbon(a,b,.012*rise,if(i%3==0)lace else surf)
    }
    for(i in intArrayOf(-1,1)){
        val z=1.701
        val q=p(2.63*i,z)
        for(j in 0..7){
            val v=j/8.0
            val a=p(2.63*i,-.547+2.248*v)
            val b=p(2.63*i,-.547+2.248*(v+1.0/8))
            face(a,b,b-Y*(rise*.217),a-Y*(rise*.217),cobaltInk)
        }
    }
}
fun Stage.paperSea(turn:Double) {
    for(side in intArrayOf(-1,1)){
        val start=if(side<0)59.0 else 52.0
        val f=sm(start,79.0,t)
        skyPanel(side,f)
        harbour(side,sm(start+5,82.0,t))
    }
    deck(sm(66.0,79.0,t))
    val colors=arrayOf(azure,shoal,pool,lagoon,cobaltInk)
    for(i in 0..4){
        val p=V(.0,.216,-.929+.268*i)
        wave(p,5.258,.856-.127*i,i,colors[i],sm(61.0+i*2,79.0+i*1.6,t),false)
    }
    wave(V(.0,.209,1.424),5.251,.334,6,pool,sm(68.0,86.0,t),true)
    wave(V(.0,.211,1.723),5.322,.246,7,lagoon,sm(71.0,87.0,t),true)
    val flock=sm(74.0,91.0,t)
    for(i in 0..4){
        val u=fract(rr(i*39)+.00681*t)
        val x=-2.263+4.521*u
        val y=1.939+.189*sin(9*u+41*i)+.389*rr(i+241)
        val r=(.084+.112*rr(i+11))*flock*sm(.0,.13,u)*sm(1.0,.89,u)
        if(r>.012)gull(V(x,y,-.748-.081*i),r,.413*t+19*i)
    }
    paperBoat()
}
