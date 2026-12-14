import java.awt.*
import java.awt.geom.*
import kotlin.math.*

private fun p(x:Int,y:Int)=V(x.toDouble(),y.toDouble())
private data class Curve(val a:V,val b:V,val c:V,val d:V){
    fun at(u:Double)=bez(a,b,c,d,u)
    fun line()=path{m(a);c(b,c,d)}
}
private fun line(x:Int,y:Int,u:Int,v:Int,a:Int,b:Int,c:Int,d:Int)=Curve(p(x,y),p(u,v),p(a,b),p(c,d))
private fun ramp(x:Double,w:Double)=when{ x<=0 ->0.0; x>=w ->x-w/2; else ->x*x/(2*w) }

private class Horse(val t:Double,val c:Canvas) {
    val phase=.34+1.872*t+.29*ramp(t-2.72,.55)
    val turn=TAU*phase
    val extend=clamp((phase-5.32)/1.06)
    val altitude=-9.0+22*cos(turn-2.23)+4*cos(2*turn-3.2)
    val pitch=.045*sin(turn-2.29)
    val centre=V(928.0,420.0)
    val deep=0x200e0f
    fun world(x:Double)=x*1730+450*ramp(x-5.32,1.06)
    val distance=world(phase)
    fun mount(p:V)=centre+(p-centre).rot(pitch)+V(0.0,altitude)
    fun copper(f:Double)=when{
        f<.29 ->mix(0x8d210e,0xea4916,f/.29)
        f<.76 ->mix(0xea4916,0xffa344,(f-.29)/.47)
        else ->mix(0xffa344,0xffedbc,(f-.76)/.27)
    }
    private var serial=729
    private var energy=1.0
    // A bundle is an open fan of fine cubic fibres between two muscle lines.
    fun Graphics2D.bundle(a:Curve,b:Curve,n:Int,power:Double=1.0,warp:Double=5.0,fill:Double=0.0,edges:Double=.0){
        val tag=serial
        serial+=n*11
        if(fill>0){
            val s=path{m(a.a);c(a.b,a.c,a.d);l(b.d);c(b.c,b.b,b.a);closePath()}
            fill(s,deep,fill)
        }
        val perp=(a.d-a.a).perp().unit()
        for(i in 0 until n){
            val seed=tag+i*11
            val u=(i+rand(seed))/n
            val z=sin(u*Math.PI)
            val f=lerp(a.a,b.a,u)
            val q=lerp(a.d,b.d,u)
            val k=lerp(a.b,b.b,u)+perp*((rand(seed+1)-.5)*warp*2*z)
            val l=lerp(a.c,b.c,u)+perp*((rand(seed+2)-.5)*warp*2*z)
            val value=rand(seed+3)
            val shine=rand(seed+4)
            val bias=.18+.82*sq(shine)
            val alpha=(.19+.66*value)*power*bias*energy
            val w=.48+.87*sq(rand(seed+5))
            val color=copper(.05+.68*sq(value)+.25*sq(shine)+.13*(1-z))
            line(path{m(f);c(k,l,q)},color,w,clamp(alpha))
        }
        if(edges>.0){
            line(a.line(),0xffbc6a,1.42,edges*energy)
            line(b.line(),0xff8936,1.11,.66*edges*energy)
        }
    }
    fun Graphics2D.trace(a:Curve,w:Double=1.2,k:Double=1.0){
        line(a.line(),0xffb259,w,energy*k)
    }
    data class Step(val f:Double,val x:Double,val lift:Double,val angle:Double)
    data class Limb(val front:Boolean,val near:Boolean,val start:Double,val mid:Double,val ground:Double)
    val limbs=listOf(Limb(false,false,.0,725.0,830.0),Limb(true,false,.367,1191.0,830.0),
        Limb(false,true,.137,790.0,846.0),Limb(true,true,.506,1255.0,846.0))
    private val stance=.191
    // During support the toe is stationary in track coordinates, including the acceleration.
    fun toe(l:Limb):Step {
        val f=frac(phase-l.start)
        val base=phase-f
        fun planted(time:Double)=l.mid+world(time+stance*.5)-distance
        if(f<=stance) return Step(f,planted(base),0.0,.0)
        val extension=extend
        val end=planted(base)+distance-world(base+stance)-l.mid
        val begin=planted(base+1)+distance-world(base+1)-l.mid
        val pts=if(l.front) arrayOf(
            Step(stance,end,.0,.0),Step(.26,-272.0-extension*57,70.0,.91),
            Step(.37,-325.0-extension*45,167.0,1.32),Step(.48,-270.0,236.0,1.47),
            Step(.59,-108.0,221.0,1.47),Step(.693,52.0,212.0,1.27),
            Step(.78,174.0+extension*24,236.0,.81),Step(.865,290.0+extension*68,168.0,-.21),
            Step(.932,begin+94,69.0,-.26),Step(1.0,begin,.0,.0)
        )else arrayOf(
            Step(stance,end,.0,.0),Step(.256,-277.0-extension*54,65.0,.71),
            Step(.344,-368.0-extension*68,155.0,.9),Step(.434,-382.0-extension*76,195.0,.94),
            Step(.535,-304.0-extension*51,197.0,1.03),Step(.642,-108.0,184.0,1.2),
            Step(.739,61.0,167.0,.64),Step(.833,195.0,180.0,.21),
            Step(.905,begin+85,132.0,-.21),Step(.956,begin+63,50.0,-.14),Step(1.0,begin,.0,.0)
        )
        var j=0
        while(j<pts.size-2 && f>pts[j+1].f) j++
        val prev=pts[max(0,j-1)];val next=pts[min(pts.size-1,j+2)]
        val a=pts[j];val b=pts[j+1]
        val w=b.f-a.f
        val u=(f-a.f)/w
        fun sample(key:(Step)->Double,vel:Double=.0):Double{
            val ma=if(j==0)vel else (key(b)-key(prev))/(b.f-prev.f)
            val mb=if(j==pts.size-2)vel else (key(next)-key(a))/(next.f-a.f)
            return lerp(key(a),key(b),sq(u)*(3-2*u))+w*u*(1-u)*((1-u)*ma-u*mb)
        }
        return Step(f,l.mid+sample({it.x},-1730-extension*450),sample({it.lift}),sample({it.angle}))
    }
    fun Graphics2D.hoof(foot:V,angle:Double){
        layer{
            translate(foot.x,foot.y); rotate(angle)
            val cap=path{moveTo(-27.0,-8.0);curveTo(-27.0,-16.0,-19.0,-27.0,-14.0,-31.0)
                lineTo(13.0,-30.0);lineTo(31.0,-6.0);quadTo(8.0,4.0,-26.0,-3.0);closePath()}
            fill(cap,0x36120f)
            bundle(line(-25,-6,-21,-16,-18,-24,-14,-31),line(31,-6,22,-12,21,-22,13,-30),40,.89,1.0,.0,.9)
            line(cap,0xffaa54,1.7,energy)
            trace(line(-24,-5,-11,0,16,0,31,-6),2.4)
            trace(line(-22,-24,-12,-23,10,-23,17,-24),1.6)
        }
    }
    fun Graphics2D.leg(l:Limb){
        val q=toe(l)
        val foot=V(q.x,l.ground-q.lift)
        val ankle=foot+V(-22.0,-71.0).rot(q.angle)
        val pastern=foot+V(-1.0,-25.0).rot(q.angle)
        val front=l.front
        val socket=mount(if(front)V(1180+37*cos(q.f*TAU+.49),407.0)else V(704+21*cos(q.f*TAU+.15),366.0))
        val target=ankle-socket
        val raw=target.len()
        val l1=if(front)120.0 else 172.0
        val l2=if(front)166.0 else 171.0
        val l3=if(front)144.0 else 144.0
        val sign=if(front)1.0 else -1.0
        val dir=atan2(target.y,target.x)
        val room=acos(clamp((sq(raw)+sq(l1)-sq(l2+l3-2))/(2*raw*l1),-1.0,1.0))
        val fold=if(front)smooth(.16,.36,q.f)*smooth(.94,.77,q.f) else smooth(.14,.35,q.f)*smooth(.76,.55,q.f)
        val deflection=if(front)
            lerp(.997*room,min(clamp(2.0-dir,.10,1.26),.97*room),fold)
            else lerp(min(clamp(dir-.91,.10,1.30),.975*room),.958*room,fold)
        val elbow=socket+dir(dir+sign*deflection)*l1
        val lower=ankle-elbow
        val d=lower.len()
        val u=lower.unit()
        val projected=(sq(d)+sq(l2)-sq(l3))/(2*max(d,.001))
        val depth=sqrt(max(0.0,sq(l2)-sq(projected)))
        val knee=elbow+u*projected-u.perp()*(sign*depth)
        energy=if(l.near)1.0 else .62
        val upper=(elbow-socket).unit()
        val mid=(knee-elbow).unit()
        val shin=(ankle-knee).unit()
        val toe=(pastern-ankle).unit()
        val radius=if(front)61.0 else 84.0
        // A continuous offset spline follows both sides of the leg, including the
        // fat pad at the bend. There are no flat section cuts at the joints.
        val along=arrayOf(
            socket+V(-24.0,-62.0),socket,lerp(socket,elbow,.39),
            lerp(socket,elbow,.74),elbow,lerp(elbow,knee,.25),
            lerp(elbow,knee,.68),lerp(elbow,knee,.90),knee,
            lerp(knee,ankle,.16),lerp(knee,ankle,.54),lerp(knee,ankle,.83),ankle,
            lerp(ankle,pastern,.42),pastern)
        val normals=arrayOf(upper,upper,upper,upper,(upper+mid).unit(),mid,mid,mid,
            (mid+shin).unit(),shin,shin,shin,(shin+toe).unit(),toe,toe)
        val widths=doubleArrayOf(4.0,radius*.8,radius,radius*.77,radius*.59,radius*.49,
            21.0,18.3,21.9,15.4,11.9,12.3,16.3,13.5,15.3)
        val tag=8003+(if(l.front)64 else 0)+(if(l.near)128 else 0)
        fun fiber(u:Double,key:Int):List<V> {
            val offset=1-u*u
            return along.indices.map{ i ->
                val turn1=offset*(rand(tag+key,2)-.5)*.53*sin(i*.88+rand(key,tag)*TAU)
                val turn2=offset*(rand(tag,key)-.5)*.23*sin(3*i+key*.4)
                along[i]+normals[i].perp()*(widths[i]*(u+turn1+turn2))
            }
        }
        fun Path2D.Double.follow(v:List<V>,move:Boolean=true){
            if(move)m(v[0]) else l(v[0])
            for(i in 0 until v.lastIndex){
                val a=v[i];val b=v[i+1]
                val c0=a+(b-v[max(i-1,0)])*.162
                val c1=b-(v[min(i+2,v.lastIndex)]-a)*.162
                c(c0,c1,b)
            }
        }
        val left=fiber(1.0,0);val right=fiber(-1.0,0)
        val skin=path{follow(left);follow(right.reversed(),false);closePath()}
        fill(skin,grad(socket.x,socket.y,socket.x,socket.y+165,0x310f09,0x1b0e0f,.31,.97))
        for(i in 0..82){
            val u=(i+rand(i,tag))/41.5-1
            val strand=fiber(u,i)
            val shine=rand(tag+3,i)
            val color=copper(.18+.76*sq(shine))
            val alpha=(.17+.75*sq(rand(tag+23,i)))*energy
            val stroke=grad(socket.x,socket.y,knee.x,knee.y,color,color,alpha,alpha*.51)
            line(path{follow(strand)},stroke,.48+.96*sq(rand(tag+5,i)))
        }
        for(edge in listOf(left,right))line(path{follow(edge)},0xffbb6f,1.47,.85*energy)
        val n=upper.perp();val m=mid.perp()
        val root=socket+V(.0,-49.0)
        for(direction in listOf(-1.0,1.0)){
            val rim=n*(direction*radius)
            val side=m*(direction*21.0)
            bundle(Curve(root,lerp(socket,elbow,.46)+rim*1.32,elbow+(rim+side)*.39,knee+side*.58),
                Curve(socket,lerp(socket,elbow,.3)-rim*.15,elbow,knee-side*.73),32,.91,11.0)
            trace(Curve(root,lerp(socket,elbow,.56)+rim,elbow+rim*.67,lerp(elbow,knee,.78)+side*.7),1.14,.95)
        }
        for((center,radius2) in listOf(knee to 20.0,ankle to 14.0)){
            for(i in 0..8){
                val a=(i*.27+q.f*TAU)*sign
                val v=dir(a)*(radius2*(.68+.38*rand(i,1)))
                line(path{m(center-v);q(center+v.perp()*2.1,center+v)},copper(.3+rand(i,7)*.4),.84,.28*energy)
            }
        }
        hoof(foot,q.angle)
        energy=1.0
    }
    fun Graphics2D.tail(){
        val root=V(588.0,345.0)
        for(i in 0..230){
            val k=(i+331)*19
            val u=i/230.0
            val span=258+218*sqrt(rand(k,7))+57*extend
            val phase0=rand(k,8)*TAU
            val w=22+41*rand(k,9)
            val points=path{}
            for(j in 0..29){
                val v=j/29.0
                val x=root.x-span*v+8*sin(v*TAU+i)*v
                val lift=sin(v*5.9-turn*.97+phase0*.21+1.41)
                val y=root.y+117*v-38*sin(v*Math.PI)+
                    (u-.5)*(37+153*sqrt(v))+w*lift*v+11*sin(v*9.0-4.1*t+phase0)*v+16*cos(v*13.0-turn)*v
                if(j==0)points.moveTo(x,y)else points.lineTo(x,y)
            }
            val shine=rand(k,1)
            line(points,grad(574.0,378.0,573-span,378.0,copper(.36+.63*shine),copper(.13+.63*shine),.27+.69*sq(shine),.1+.24*sq(shine)),.54+1.01*sq(rand(k,4)))
        }
    }
    fun Graphics2D.barrel(){
        val shape=path{
            m(p(577,374));c(p(580,297),p(667,267),p(754,288))
            c(p(864,308),p(929,332),p(1034,302));c(p(1118,265),p(1250,279),p(1277,405))
            c(p(1306,527),p(1197,558),p(1040,558));c(p(920,557),p(882,512),p(800,513))
            c(p(718,526),p(562,496),p(577,374));closePath()
        }
        fill(shape,grad(700.0,262.0,742.0,557.0,0x401509,0x1c0c12))
        line(shape,0xff913c,2.2,.76)
        bundle(line(608,313,799,211,819,379,1102,284),line(596,415,717,614,991,487,1257,494),189,.81,22.0)
        bundle(line(781,306,936,335,994,317,1179,301),line(765,495,873,478,1036,619,1205,528),155,.82,18.0)
        bundle(line(622,324,782,240,904,365,1082,292),line(581,373,708,199,871,398,1127,292),45,1.09,10.0,.0,.86)
        bundle(line(787,503,916,486,1010,604,1198,528),line(792,490,934,373,1050,614,1236,510),46,.91,12.0)
        bundle(line(1122,312,1025,306,1040,463,757,473),line(1147,335,1075,337,962,565,766,493),79,.81,18.0)
        for(i in 0..19){
            val u=i/19.0
            trace(Curve(V(833+236*u,310+13*sin(u*4)),V(1016+146*u,359.0),V(935+116*u,481.0),V(835+180*u,493+50*u)),.85,.34)
        }
    }
    fun Graphics2D.neck(){
        val outline=path{m(p(963,347));c(p(1113,260),p(1168,293),p(1260,219));c(p(1334,154),p(1415,148),p(1464,182))
            l(p(1441,272));c(p(1347,276),p(1264,448),p(1232,470));l(p(1081,441));closePath()}
        fill(outline,grad(1051.0,363.0,1210.0,264.0,0x2b110d,0x2b110d,.06,.94))
        bundle(line(986,336,1191,261,1256,136,1452,171),line(1188,506,1309,447,1326,268,1444,267),166,.91,18.0,.0,.79)
        bundle(line(1070,302,1231,273,1281,141,1427,166),line(1146,326,1242,194,1323,169,1458,191),62,1.1,17.0)
        bundle(line(1090,442,1151,339,1329,278,1401,196),line(1175,490,1287,410,1296,269,1418,227),79,.88,15.0)
        bundle(line(1182,497,1311,463,1288,311,1431,246),line(1193,512,1318,458,1296,353,1430,257),52,.72,8.0,.0,.79)
        val comb=line(1451,170,1300,133,1297,257,1075,295)
        for(i in 0..259){
            val k=i*73131
            val u=(i+rand(k+1))/260
            val a=comb.at(u)
            val span=(.45+.72*sqrt(rand(k+2)))*(113+125*sin(u*Math.PI)+44*extend)
            val lift=(.55+.75*rand(k+5))*(45+45*sin(u*Math.PI))
            val flow=.48*turn-4.0*u
            val b=a+V(-span*.31,-lift+11*sin(flow))
            val q=a+V(-span*.69,-lift*.34+26*sin(flow+3.0))
            val d=a+V(-span,lerp(-79.0,64.0,rand(k+4))+29*sin(flow+4.0)+48*u)
            val glow=rand(k+7)
            line(Curve(a,b,q,d).line(),grad(a.x,a.y,d.x,d.y,copper(.5+glow*.51),copper(.13+glow*.74),.26+.73*glow,.11+.38*glow),.51+1.29*rand(k+8))
        }
    }
    fun Graphics2D.muscles(){
        // High points on the scapula and the round gluteal shape.
        bundle(line(704,286,580,280,538,404,620,496),line(716,294,848,358,681,459,694,490),128,.97,16.0,.45,.86)
        bundle(line(685,286,778,277,813,332,796,373),line(588,389,641,335,676,248,799,354),57,1.07,11.0)
        bundle(line(596,404,645,325,724,290,806,364),line(659,457,653,393,763,353,795,348),45,1.06,13.0)
        bundle(line(1165,286,1030,324,1026,546,1178,517),line(1123,298,1251,328,1206,452,1172,517),111,.85,18.0,.13,.52)
        bundle(line(1116,313,1221,300,1234,356,1256,459),line(1112,315,1153,356,1137,402,1204,461),70,.94,8.0)
        bundle(line(1180,344,1296,318,1316,457,1243,501),line(1180,362,1230,384,1245,415,1192,496),69,.77,8.0)
    }
    fun Graphics2D.head(){
        layer{
            rotate(.075*sin(turn-.22),1411.0,205.0)
            // Pinnae, then brow and masseter.
            bundle(line(1409,179,1389,157,1362,122,1374,96),line(1424,167,1445,132,1395,116,1374,96),54,.96,6.0,.85,.94)
            bundle(line(1430,172,1424,142,1426,108,1465,81),line(1458,177,1484,154,1465,117,1465,81),51,1.14,8.0,.91,.86)
            bundle(line(1441,162,1434,133,1460,106,1464,93),line(1443,168,1464,137,1464,117,1464,93),17,.71,2.0)
            val skull=path{
                m(p(1381,178));c(p(1453,128),p(1502,194),p(1524,219))
                c(p(1559,255),p(1624,265),p(1645,308))
                c(p(1667,348),p(1637,367),p(1609,357))
                c(p(1572,369),p(1546,329),p(1517,317))
                c(p(1485,312),p(1420,326),p(1388,276))
                c(p(1361,248),p(1364,206),p(1381,178));closePath()
            }
            fill(skull,grad(1421.0,180.0,1432.0,328.0,0x460f07,0x200e0f))
            line(skull,0xffc878,1.84,.92)
            bundle(line(1400,167,1460,133,1512,205,1546,235),line(1391,235,1401,292,1489,297,1536,298),76,.85,6.0)
            bundle(line(1381,193,1349,264,1409,327,1515,311),line(1416,186,1513,244,1423,265,1517,309),79,.98,8.0,.0,.84)
            bundle(line(1463,177,1510,197,1571,257,1639,297),line(1495,310,1522,308,1577,354,1613,349),85,.9,11.0)
            bundle(line(1508,213,1544,249,1601,251,1646,311),line(1530,254,1556,272,1622,301,1642,320),38,1.19,6.0)
            bundle(line(1624,283,1656,303,1666,356,1624,358),line(1612,313,1592,317,1573,357,1622,354),36,.87,5.0)
            bundle(line(1492,230,1558,266,1572,284,1622,305),line(1484,287,1576,336,1596,320,1645,343),41,.78,6.0)
            bundle(line(1472,295,1539,301,1578,368,1614,356),line(1496,301,1528,285,1581,356,1630,351),26,.79,3.0)
            val nostril=path{m(p(1604,315));c(p(1597,299),p(1611,294),p(1628,306));c(p(1641,319),p(1621,310),p(1616,323))
                q(p(1605,327),p(1604,315))}
            fill(nostril,0x150d0e);line(nostril,0xffbf72,1.6)
            line(line(1567,327,1587,341,1615,353,1649,333).line(),0x180d0b,4.2)
            trace(line(1568,331,1588,344,1613,357,1646,339),1.5)
            val eye=path{m(p(1476,218));q(p(1498,201),p(1508,221));q(p(1490,233),p(1476,218));closePath()}
            trace(line(1461,211,1470,197,1491,191,1510,209),2.1)
            fill(eye,0x180e0d);line(eye,0xffc27b,2.2)
            fill(oval(1493.0,218.0,6.8,6.4),0xcf6828)
            fill(oval(1492.0,219.0,5.3,4.2),0x35120c)
            fill(oval(1496.0,214.0,3.0),0xffffde)
            for(i in 0..28){
                val u=i/28.0
                trace(Curve(V(1455+22*u,171.0),V(1473.0+18*u,133+26*u+sin(3*i.toDouble())*15),V(1501.0+21*u,183.0+17*cos(i.toDouble())),V(1488.0+59*u,159.0+45*u+17*sin(turn+3*u)+13*rand(i,4))),.75,.62)
            }
        }
    }
    fun Graphics2D.actor(){
        for(l in limbs.take(2))leg(l)
        layer{
            translate(.0,altitude);rotate(pitch,centre.x,centre.y)
            tail()
            barrel()
            rotate(.039*sin(turn+.54),1110.0,331.0)
            neck()
        }
        for(l in limbs.drop(2))leg(l)
        layer{
            translate(.0,altitude);rotate(pitch,centre.x,centre.y)
            muscles()
            rotate(.039*sin(turn+.54),1110.0,331.0)
            head()
        }
    }
    fun Graphics2D.sparks(){
        for((li,l)in limbs.withIndex()){
            for(lift in 0..1){
                val dt=if(lift==0)0.0 else stance-.018
                val f=frac(phase-l.start-dt)
                val base=phase-f-dt
                val x=l.mid+world(base+stance*.5)-distance
                if(x< -80 || f>.58)continue
                val y=l.ground
                val k=f/(1.872+.29*extend)
                val n=if(lift==0)71 else 35
                val tag=li*977+base.toInt()*3751+lift*544
                val intensity=(if(l.near)1.0 else .77)*(if(lift==0)1.0 else .69)
                val flash=1-smooth(.0,.092,k)
                if(flash>0){
                    layer{
                        translate(x,y);scale(1.0,.28)
                        fill(oval(.0,.0,151.0),rad(.0,.0,151.0,0xffd48b,0xf62c06,flash*.78*intensity))
                    }
                }
                for(i in 0 until n){
                    val seed=tag+i*37
                    val life=k-rand(seed,1)*.037
                    if(life<0)continue
                    val vx=-890+1780*rand(seed,2)
                    val vy=178+1120*sq(rand(seed,3))
                    val a=x+vx*life+55*(rand(seed,4)-.5)
                    val b=y-vy*life+3250*life*life
                    if(b>y+3)continue
                    val p=V(a,b)
                    val q=p+V(vx-1500,-vy+6500*life)*(.0027+.005*rand(seed,5))
                    val alpha=1-smooth(.01,.217,life)
                    val hot=rand(seed,6)
                    val tone=if(hot<.13)0xbdd7f8 else copper(.24+.86*hot)
                    rule(p,q,tone,.79+2.15*rand(seed,7),alpha*intensity)
                    if(hot>.64)fill(oval(a,b,1.61),0xffdec4,alpha*intensity)
                }
            }
        }
    }
    fun landscape(){
        val w=c.w;val h=c.h
        for(j in 0 until h){
            val y=j/c.sy
            val sky=mix(0x050812,0x31577c,sq(clamp(y/692)))
            for(i in 0 until w){
                val x=i/c.sx
                val fog=noise(x*.002+distance*.000014,y*.014)*noise(x*.003+2.92,y*.009)
                val glow=1/(1+sq((x-1352)/644)+sq((y-501)/212))
                c.px[j*w+i]=if(y<840) add(light(sky,.83+fog*.34),0x5189ab,glow*(.15+.41*fog)) else 0x0b1220
            }
        }
        c.draw{
            for(i in 0..340){
                val x=frac(rand(i,4)-distance*.0000013)*1920
                val y=rand(i,5)*590.0
                val alpha=(1-y/612)*rand(i,6)*.84
                fill(oval(x,y,.41+rand(i,7)*1.29),0xb3d6ed,alpha)
            }
            for(l in 0..4){
                val height=doubleArrayOf(518.0,564.0,646.0,706.0,779.0)[l]
                val size=doubleArrayOf(166.0,114.0,78.0,48.0,22.0)[l]
                val z=doubleArrayOf(.009,.017,.031,.071,.165)[l]
                val color=intArrayOf(0x28415b,0x1a3049,0x101f39,0x081427,0x070d18)[l]
                val mesh=path{
                    moveTo(-4.0,860.0)
                    for(i in -1..641){
                        val x=i*3.0
                        val s=(x+distance*z)/262
                        val y=height-size*(1.2*noise(s,32.2+l*1.1)+.31*noise(4*s,11.2+l)+.095*noise(21*s,2.0*l)+.07*noise(80*s,l+1.6)-.71)
                        lineTo(x,y)
                    }
                    lineTo(1924.0,860.0);closePath()
                }
                fill(mesh,grad(.0,height-size*.61,.0,height+size,color,if(l>2)0x09172a else 0x213956))
                if(l==2 || l==3)for(i in 0..129){
                    val x=frac(rand(i,73)-distance*z/1920)*1920
                    if(noise((x+distance*z)*.01,14.3)<.26) continue
                    val y=height+24+rand(i,8)*38
                    val r=.51+rand(i,9)*1.55
                    fill(oval(x,y,r),if(i%6==0)0xfe9251 else 0xbedbed,.42*rand(i,5))
                }
            }
        }
        for(j in (763*c.sy).toInt() until h)for(i in 0 until w){
            val y=j/c.sy;val x=i/c.sx
            val z=(y-775)/303
            val ripple=noise((x+distance)*.014,y*.52)*noise((x+distance)*.0031,y*.167)
            val k=j*w+i
            c.px[k]=mix(c.px[k],rgb(4.0+ripple*26,9.0+ripple*46,19.0+ripple*61),smooth(771.0,805.0,y))
        }
    }
    fun reflect(){
        val w=c.w
        for(j in (849*c.sy).toInt() until c.h)for(i in 0 until w){
            val x=(i+.5)/c.sx;val y=(j+.5)/c.sy
            val d=y-849
            val mix=clamp(d/231)
            val wx=x+distance
            val surface=noise(wx*.012,y*.286)
            val fine=noise(wx*.073,y*.77+4*t)
            val slow=noise(wx*.003,y*.056)
            val tilt=(surface-.5)*1.35+(fine-.5)*.65
            val jitter=(.22+.78*mix)
            val dy=(tilt*126+(slow-.5)*116)*jitter
            val dx=(fine-.5)*24*jitter+(slow-.5)*51*jitter
            val ty=min(846.0,839-d*(1.08+1.33*smooth(34.0,245.0,d))+dy*.86)
            val tx=(x+dx)*c.sx
            val echo=light(c.sample(tx,ty*c.sy),1.24)
            val k=j*w+i
            val intensity=(.71-.19*mix)*clamp(1.07+tilt*1.22)
            c.px[k]=add(c.px[k],echo,intensity)
        }
    }
    fun glow(){
        val w=c.w;val h=c.h
        val d=if(w>=960)3 else 2
        val W=(w+d-1)/d;val H=(h+d-1)/d
        val a=FloatArray(W*H);val b=FloatArray(W*H)
        val speed=1.0/1760
        for(x in 0 until w){
            val u=(t-2.9-(1418-x/c.sx)*speed)
            val boost=exp(-sq(u/.145))
            for(y in 0 until h){
                val k=y*w+x;val p=c.px[k]
                val e=max(0,red(p)-blue(p)).toDouble()
                if(e<=0.0)continue
                val curve=smooth(564.0,312.0,y/c.sy)*boost
                val index=(y/d)*W+x/d
                a[index]+=((e*.82+.52*green(p))*(1.0+2.1*curve)/(d*d)).toFloat()
                if(curve>.001)c.px[k]=add(p,0xffdf89,curve*e*.0049)
            }
        }
        fun blur(rad:Int,power:Double,col:Int){
            for(k in 0..1){
                val len=rad*2+1
                for(y in 0 until H){
                    var sum=0.0
                    for(x in -rad until W){
                        if(x+rad<W)sum+=a[y*W+x+rad]
                        if(x-rad>0)sum-=a[y*W+x-rad-1]
                        if(x>=0)b[y*W+x]=(sum/len).toFloat()
                    }
                }
                for(x in 0 until W){
                    var sum=0.0
                    for(y in -rad until H){
                        if(y+rad<H)sum+=b[(y+rad)*W+x]
                        if(y-rad>0)sum-=b[(y-rad-1)*W+x]
                        if(y>=0)a[y*W+x]=(sum/len).toFloat()
                    }
                }
            }
            for(j in 0 until h){
                val py=max(.0,(j+.5)/d-.5)
                val row=py.toInt();val v=py-row
                val off=if(row<H-1)W else 0
                for(i in 0 until w){
                    val px=max(.0,(i+.5)/d-.5)
                    val x=px.toInt();val u=px-x;val idx=row*W+x
                    val dx=if(x<W-1)1 else 0
                    val s=(a[idx]*(1-u)+a[idx+dx]*u)*(1-v)+(a[idx+off]*(1-u)+a[idx+off+dx]*u)*v
                    if(s>.39)c.px[j*w+i]=add(c.px[j*w+i],col,s*power/255)
                }
            }
        }
        blur(max(1,(3.2*c.sx/d).roundToInt()),.57,0xff762f)
        blur(max(1,(17.5*c.sx/d).roundToInt()),.32,0xff4815)
        blur(max(1,(54*c.sx/d).roundToInt()),.22,0xe33a11)
        for(y in 0 until h)for(x in 0 until w){
            val k=y*w+x
            val v=1.03-.135*sq(x*2.0/w-1)-.12*sq(y*2.0/h-1)
            c.px[k]=light(c.px[k],v,(rand(x,y)-.5)*2.7)
        }
    }
    fun render(){
        landscape()
        c.draw{actor();sparks()}
        reflect()
        glow()
    }
}
fun scene(c:Canvas,t:Double)=Horse(t,c).render()
