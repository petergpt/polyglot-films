import kotlin.math.*

const val milk=0xfff9ed
const val pearl=0xf7f7f5
const val linen=0xe5e7ef
const val sand=0xffd889
const val pumpkin=0xff9c31
const val orange=0xf36720
const val lip=0xbd3e23
const val ink=0x202133
const val azure=0x328997
private fun pulse(t:Double,a:Double,b:Double,c:Double,d:Double)=ramp(a,b,t)-ramp(c,d,t)

class Performance(val time:Double){
    val spin=phase(time)
    val rise=.019*sin(2*spin+.43)
    val storm=pulse(time,2.95,3.42,4.1,5.07)
    val recoil=pulse(time,3.01,3.24,3.32,3.71)
    val proud=ramp(4.45,5.26,time)
    val steady=pulse(time,3.43,3.78,3.9,4.3)
    val breath=sin(time*3.14)
    val shift=V(.034*cos(spin)-.058*recoil,rise-.046*recoil+.009*breath,.034*sin(spin)-.042*storm)
    val head=V(.394+.043*sin(spin-.3)-.092*recoil-.059*proud,2.766+.023*sin(2*spin-.11)+.038*proud+.036*storm-.084*recoil,.024*sin(spin))+shift*.6
    val tilt=-.175+.026*sin(spin+.56)+.037*breath-.023*pulse(time,.48,1.12,1.3,1.7)-.193*recoil+.168*steady+.234*proud
    val turn=.074*sin(1.4*time)-.168*pulse(time,.19,.65,1.07,1.72)-.18*recoil-.16*steady+.058*proud
    val gape=.008+.014*pulse(time,.19,.56,.75,1.0)+.101*pulse(time,3.1,3.4,3.68,4.10)+.04*pulse(time,4.36,4.49,4.53,4.79)
    val blink=max(pulse(time,1.22,1.288,1.316,1.414),max(pulse(time,3.021,3.119,3.173,3.295),pulse(time,4.91,4.998,5.026,5.14)))
    fun vector(p:V)=p.rot(tilt).yaw(turn)
    fun local(x:Double,y:Double,z:Double=.0)=head+vector(V(x,y,z))
    fun opened(s:Double):Double{
        val t=time+if(s<0).049 else .0
        return pulse(t,3.117,3.702,4.113,5.067)+.044*pulse(t,3.51,3.69,3.83,4.0)
    }
}
private fun Studio.leg(act:Performance,s:Double){
    val pin=pedal(time,s)
    val pitch=pedalAngle(time,s)
    val roll=s*(-.276+.079*cos(act.spin)*s-.103*act.storm)
    val heel=pin+V(-.121,.094,.01*s).rot(pitch)
    val hip=V(-.22,1.825,.255*s)+act.shift
    val axis=(hip-heel).unit()
    val hock=(hip+heel)*.5+(Z cross axis)*sqrt(max(.002,.694*.694-.25*sq((hip-heel).len())))+Z*(.026*s)
    // Leg above the hock is cloaked in flank feathers.
    pipe(27,24,Z,pearl,M.DOWN){u->
        val r=.048+.13*ramp(.01,.76,u)-.044*ramp(.78,1.0,u)
        Section(mix(hock,hip+V(.0,.12,-.104*s),u)+X*(.045*sin(PI*u)),r*.878,r)
    }
    val shaft=(heel-hock).unit()
    val sleeve=(hip-hock).unit()
    oval(hock+sleeve*.021,sleeve*.074,(sleeve cross Z).unit()*.061,Z*.06,pearl,M.DOWN,15,22)
    for(i in 0..10){
        val az=TAU*i/11
        val around=((sleeve cross Z).unit()*cos(az)+Z*sin(az)).unit()
        val root=hock+sleeve*.127+around*.037
        val end=hock-sleeve*(.042+.021*rnd(i+97))+around*.043
        plume(root,mix(root,end,.33)+around*.011,mix(root,end,.63)+around*.008,end,around,.028,pearl,milk,M.DOWN,.44,.009)
    }
    pipe(19,18,Z,0xf29030,M.BILL){u->
        Section(mix(hock,heel,u)+V(.017*sin(PI*u),.0,.0),.028+.017*sq(2*u-1))
    }
    for(i in 0..7){
        val u=i*.037+.63;val center=mix(hock,heel,u)+X*(.017*sin(PI*u))
        val e=(shaft cross Z).unit()
        oval(center,shaft*.011,e*(.034+.007*i/7),Z*(.033+.006*i/7),if(i%2==0)0xffab42 else 0xe68b32,M.BILL,6,12)
    }
    bead(hock,.036,pumpkin,M.BILL,10,16)
    fun foot(x:Double,y:Double,z:Double)=pin+V(x,y,z*s).bank(roll*ramp(-.09,.13,x)).rot(pitch)
    oval(foot(-.054,.062,.006),X.rot(pitch)*.116,Y.rot(pitch)*.050,Z*.073,pumpkin,M.BILL,16,20)
    bead(heel,.051,0xf79836,M.BILL,14,20)
    oval(foot(-.091,.074,.011),X.rot(pitch)*.072,Y.rot(pitch)*.049,Z*.058,pumpkin,M.BILL,16,18)
    val toes=arrayOf(foot(.138,.017,-.155),foot(.216,-.009,-.008),foot(.172,.016,.161))
    val root=foot(-.116,.086,.012)
    fun toeAt(i:Int,u:Double):V{
        val toe=toes[i]
        val from=mix(root,foot(-.039,.068,(i-1)*.035),.54)
        return bez(from,mix(from,toe,.34)+Y*.013,mix(from,toe,.81)+Y*.018,toe,u)
    }
    for(i in toes.indices){
        val tip=toes[i]
        pipe(16,14,Y,0xffac37,M.BILL){u->Section(toeAt(i,u),mix(.031,.015,u))}
        bead(tip,.016,0xf7932c,M.BILL,10,14)
        val nail=tip+V(.023,-.011,.008*(i-1)*s)
        rod(tip,nail,.012,0xa34d37,M.HIDE,10,.002)
        if(i<2)grid(18,12,M.BILL){u,v->
            val arc=sin(v*PI)
            val edge=u*(1-.171*arc)
            val web=mix(toeAt(i,edge),toeAt(i+1,edge),v)-Y*(.014*arc*u)
            Dot(web,blend(0xffb137,0xdc4a21,.41*u+.58*arc))
        }
    }
    wire(heel,heel+V(-.053,-.03),foot(-.179,.021,.033),foot(-.208,.018,.057),.023,pumpkin,M.BILL,Z,9,8,.009)
}

// A curved, convex feather with a narrow pale rachis. The local tangent and
// transverse vane axes change independently along the shaft.
fun Studio.plume(a:V,b:V,c:V,d:V,normal:V,width:Double,base:Int,tip:Int,mat:M=M.DOWN,
                 point:Double=.67,curve:Double=.03,rib:Boolean=false,detail:Int=12){
    val side=normal.unit()
    fun tangent(t:Double)=((b-a)*sq(1-t)+(c-b)*(2*t*(1-t))+(d-c)*sq(t)).unit()
    fun at(t:Double,w:Double):V{
        val cross=(side cross tangent(t)).unit()
        val f=if(mat==M.JET).005+(.81+.19*sin(PI*t))*sqrt(sat(1-t*t*t*t))*(1-.128*ramp(.64,.92,t))
              else .006+sqrt(sat(1-sq((t-point)/(if(t<point)point+.11 else 1-point))))
        val k=f*(1-.12*w)
        return bez(a,b,c,d,t)+cross*(width*w*k)+side*((1-w*w)*curve*k)
    }
    val material=when {
        mat==M.JET -> M.JET
        mat==M.DOWN && width>.066 -> M.VANE
        else -> mat
    }
    grid(detail+4,10,material){q,u->
        val t=1-(1-q)*(1-q)
        var w=u*2-1
        if(mat==M.JET && t>.42){
            val slit=1-ramp(.002,.008,abs(t-(.71+.087*sin(53*d.x))))
            w*=1-.21*slit*ramp(.55,.98,w)
        }
        val c0=blend(base,tip,smooth(t))
        val tone=1-.05*sq(w)-.02*(1.0-t)
        Dot(at(t,w),tint(c0,tone))
    }
    if(rib)pipe(14,6,side,blend(tip,0xffedc0,.188),M.IVORY){u->
        val t=.08+.85*u
        Section(at(t,.015)+side*.0009,.001+.002*(1-u))
    }
}

private fun Studio.torso(act:Performance){
    val drift=act.shift
    // Rounded breast tapering back into the tail.
    grid(57,64,M.DOWN,true){u,v->
        val a=TAU*v
        val r=sqrt(.0001+4*u*(1-u))*(.68+.56*u)
        val waist=.524+.023*act.proud
        val p=V(mix(-1.53,.526,u),2.02+.193*sq(1-u)+cos(a)*waist*r,sin(a)*.465*r)
        val contact=ramp(1.692,1.526,p.y)*ramp(.43,.179,abs(p.x+.386))
        val skin=p+drift-Y*(contact*(.024+drift.y))
        Dot(skin,blend(0xe4e9ef,milk,.47+.5*cos(a)))
    }
    for(i in -6..6){
        val q=i/6.0;val r=1-q*q
        val start=drift+V(-.94,2.136,q*.215)
        val end=drift+V(-1.81-.19*r,2.208+.08*r+.023*sin(time*5+i*.9)+act.storm*(.086+.029*cos(i*2.0+time*13)),q*.294)
        plume(start,start+V(-.44,.11),end+V(.20,-.044),end,Y+Z*q,.077,
            linen,if(i%3==1)pearl else milk,M.IVORY,.53,.026)
    }
    // An S shaped neck, broad low in the breast, belled again beneath the chin.
    val a=V(.018,1.961)+drift
    val d=act.head+act.vector(V(-.059,-.014))
    val b=a+V(.369+act.proud*.038,.419)
    val c=d+V(-.349,-.21-.05*act.proud)
    grid(48,56,M.DOWN,true){u,v->
        val phi=TAU*v
        val spine=bez(a,b,c,d,u)
        val t=((b-a)*sq(1-u)+(c-b)*(2*u*(1-u))+(d-c)*sq(u)).unit()
        val r=.193+.198*ramp(.58,-.18,u)+.069*ramp(.63,1.0,u)
        val e=V(t.y,-t.x,.0)
        val coord=spine+e*(r*cos(phi))+Z*(r*.959*sin(phi))
        val shade=blend(pearl,milk,.5+.5*cos(phi))
        Dot(coord,blend(shade,sand,.37*ramp(.20,.88,u)*ramp(.05,-.65,cos(phi))))
    }
    for(s in listOf(-1.0,1.0)){
        for(i in 0..7){
            val u=.36+.065*i
            val q=bez(a,b,c,d,u)
            val tangent=(bez(a,b,c,d,u+.03)-q).unit()
            val r=.196+.185*ramp(.58,-.18,u)+.069*ramp(.63,1.0,u)
            val dir=(V(-tangent.y,tangent.x,.0)+Z*(.67*s)).unit()
            val start=q+dir*(r-.035)
            val flick=.024*sin(time*7+i*.9)+act.storm*(.09+.049*sin(time*18+i*.66))
            val end=start+V(-.122-flick,-.17+flick*.49,.024*s)
            plume(start,start+dir*.055-Y*.042,mix(start,end,.76)+Y*.016,end,dir,.079,pearl,blend(milk,sand,.44*u),M.DOWN,.22,.016)
        }
    }
}

private fun Studio.beak(act:Performance){
    val flab=.298+.025*sin(2*act.spin-1.38)+.015*sin(time*3.85)+.046*act.recoil+.35*act.gape
    fun x(t:Double)=.141+1.503*t
    fun edge(t:Double)= -.037-.009*sin(PI*t)+.026*t*t+.042*exp(-sq(t/.106))
    fun radius(t:Double)=.078+.153*(1-t)+.013*sin(TAU*t)
    fun height(t:Double)=.049+.134*sq(1-t)+.008*cos(t*TAU)
    fun gape(t:Double)=act.gape*(.065+1.42*t)
    // The moving mandible and extensible pouch are separate from the horn of
    // the upper bill. Pigment becomes deep orange along the stretched seams.
    fun pouch(t:Double,u:Double):V{
        val a=u*PI
        val s=sin(a)
        val belly=(.039+flab*sqrt(.006+4*t*(1-t))*(1.27-.69*t)+.026*(1-t))
        val w=radius(t)*(1+.16*sin(PI*t))
        val ripples=.006*sin(17*a+t*5)*s*sin(PI*t)
        return act.local(x(t)-.12*s*(1-t),edge(t)-.023-gape(t)-belly*s+ripples,(w-ripples)*cos(a))
    }
    grid(65,54,M.BILL){t,u->
        val fiber=.021*cos(PI*u*17+t*5)+.016*sin(u*PI*8+2*t)
        val c=blend(0xff7127,0xffc33e,.27+.82*sin(u*PI)+.15*sin(PI*t))
        Dot(pouch(t,u),tint(c,1+fiber))
    }
    grid(68,32,M.BILL){t,u->
        val a=u*PI;val s=sin(a)
        val color=blend(0xff8922,0xffda68,.06+.92*s+.09*cos(4*PI*u))
        Dot(act.local(x(t),edge(t)+height(t)*s,radius(t)*cos(a)),blend(color,0xff5829,.52*ramp(.769,.988,t)))
    }
    for(sign in listOf(-1.0,1.0)){
        fun jaw(t:Double)=act.local(x(t),edge(t)-gape(t)-.017,radius(t)*sign)
        fun lipline(t:Double)=act.local(x(t),edge(t),radius(t)*sign)
        pipe(60,10,Y,0x88312b,M.HIDE){t->Section(lipline(t),.009+.005*(1-t))}
        pipe(60,10,Y,0xff9b29,M.BILL){t->Section(jaw(t),.021-.011*t)}
        val nostril=act.local(.354,.068,.171*sign)
        oval(nostril,act.vector(X*.046),act.vector(Y*.009),act.vector(Z*.015),0xb74d27,M.HIDE,12,12)
        for(i in 0..3){
            pipe(32,5,Y,if(i==0)0xff9d2c else 0xf88c31,M.BILL){u->
                val v=.045+.034*i+.021*sin(PI*u)
                Section(pouch(.037+.862*u,if(sign>0)v else 1-v),.001+.002*sin(PI*u))
            }
        }
    }
    grid(53,5,M.MATT){u,v->
        Dot(act.local(x(u),edge(u),radius(u)*(1.0-2*v)),0x79323b)
    }
    grid(53,5,M.MATT){u,v->
        Dot(act.local(x(u),edge(u)-gape(u)-.018,radius(u)*(1.0-2*v)),0xaf3b35)
    }
    // Rounded nail at the tip, with a forward sweep and hooked end.
    pipe(24,24,act.vector(Z),0xff592b,M.BILL){u->
        val center=bez(V(1.571,.001),V(1.676,.011),V(1.723,-.054),V(1.654,-.111),u)
        val r=.001+.077*sqrt(.001+1-u*u)+.01*sin(u*PI)
        Section(act.head+act.vector(center),r,r*.76)
    }
    oval(act.local(1.64,-.037-gape(1.0)),act.vector(X*.04),act.vector(Y*.028),act.vector(Z*.074),0xf17b28,M.BILL,14,20)
}

private fun Studio.eye(act:Performance,s:Double){
    val outward=act.vector(V(.361,.081,.93*s)).unit()
    val horizontal=act.vector(V(.93,.0,-.361*s)).unit()
    val vertical=(outward cross horizontal)*s
    val o=act.local(.137,.065,.271*s)
    fun at(x:Double,y:Double,z:Double)=o+horizontal*x+vertical*y+outward*z
    fun disc(x:Double,y:Double,z:Double,w:Double,h:Double,r:Double,c:Int,m:M=M.MATT){
        oval(at(x,y,z),horizontal*w,vertical*h,outward*r,c,m,22,28)
    }
    // Bare orbital skin follows the cheek, tapering into the lore.
    grid(16,52,M.BILL,true){u,v->
        val ang=TAU*v
        val x=.137+u*(.192+.023*cos(ang))*cos(ang)
        val y=.057+u*(.135-.022*sin(ang))*sin(ang)
        val z=.311*sqrt(max(.001,1-sq(x/.365)-sq(y/.313)))+.004
        val teal=ramp(.41,.85,-sin(ang)+.24*cos(ang))*.89
        val honey=blend(0xff992f,0xffdc7b,ramp(.14,.96,u))
        Dot(act.local(x,y,z*s),blend(honey,0x2f9ca4,teal))
    }
    disc(.0,.0,.013,.121,.108,.057,0x423243)
    disc(.0,.0,.025,.113,.103,.066,0xfff2ce,M.IVORY)
    val focus=pulse(time,.43,.69,1.06,1.35)+act.recoil+.43*act.storm
    val dx=.019-.041*focus
    val dy=-.006+.015*act.steady+.009*act.proud+.004*sin(time*4)+.011*act.recoil
    grid(14,96,M.BILL,true){u,v->
        val ang=TAU*v;val r=.0001+.073*u
        val color=blend(0x794023,0xffc849,.58-.41*sin(ang)+.32*(rnd((v*96).toInt()+40)-.5))
        val c=blend(color,0x281e32,ramp(.827,.989,u))
        Dot(at(dx+r*cos(ang),dy+r*sin(ang),.091+.016*sqrt(sat(1-u*u))),c)
    }
    disc(dx,dy,.101,.053,.055,.014,0x17152a,M.EYE)
    disc(dx-.019,dy+.024,.115,.017,.017,.005,0xffffff,M.FLAT)
    disc(dx+.027,dy-.023,.113,.006,.006,.004,0xc5ffff,M.FLAT)
    for(k in 0..1){
        val dir=if(k==0)1.0 else -1.0
        val expression=if(k==0).219*(1-act.storm)+.166*act.proud else .122+.08*act.proud
        val cover=mix(expression,1.04+.095*dir,act.blink)
        fun lid(u:Double,v:Double):V{
            val x=2*u-1
            val arc=sqrt(max(.0,1-x*x))
            val y=dir*mix(1.112,1.0-cover,v)*arc
            return at(x*.118,.112*y+.009*x,.038+.094*sqrt(max(.0,1-x*x-y*y)))
        }
        if(cover>.001){
            grid(31,9,M.BILL){u,v->Dot(lid(u,v),if(k==0)0xffc769 else 0x5db1b0)}
            pipe(32,8,outward,ink,M.MATT){u->
                Section(lid(u,1.0),.002+sin(u*PI)*(if(k==0).009 else .004))
            }
        }
    }
    val tilt=.03*act.storm-.023*act.proud
    plume(at(.131,.089+tilt,-.006),at(.063,.172,.016),at(-.116,.152-tilt,.024),at(-.196,.073-tilt,-.017),outward,.032,milk,0xffe0a2,M.DOWN,.44,.022)
}

private fun Studio.head(act:Performance){
    oval(act.head,act.vector(X*.365),act.vector(Y*.313),act.vector(Z*.311),milk,M.DOWN,55,65)
    // Fine golden wisps carried by the wind behind the crown.
    for(i in -7..7){
        val q=i/7.0;val r=sqrt(1-.83*q*q);val seed=rnd(i*617)
        val length=.392+.126*seed+.065*act.storm
        val lift=.029*sin(time*7.4+i*1.61)+act.storm*(.091+.053*cos(time*21+i*.923))
        val a=act.local(.085,.246*r,q*.248)
        val b=act.local(-.118,.348*r,q*.267)
        val c=act.local(-.311,.34*r+.036*seed+lift*.48,q*.26)
        val d=act.local(-length,(.123+.121*seed)*r+lift,q*(.218+.056*seed))
        plume(a,b,c,d,act.vector(Y+Z*q),.067,milk,blend(0xfebb53,0xffefbd,seed),M.DOWN,.3,.031)
    }
    beak(act)
    for(s in listOf(-1.0,1.0))eye(act,s)
}

fun Studio.pelican(){
    val act=Performance(time)
    torso(act)
    head(act)
    for(s in listOf(-1.0,1.0)){
        leg(act,s)
        wing(act,s)
    }
}
