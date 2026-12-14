import kotlin.math.*

val back=V(-1.085,.627)
val front=V(1.127,.627)
val crank=V(-.097,.569)
val seat=V(-.386,1.536)
const val throwR=.221
const val vermilion=0xef2227
const val wine=0xae1827
const val nickel=0xc6d5da
const val champagne=0xffbc5e
const val rubber=0x252531
const val cocoa=0x713326
const val cream=0xffe8b8

// Phase integrates the slightly interrupted cadence as the gust hits the rider.
fun phase(t:Double)=.43-1.33*(1-ramp(.0,2.32,t))-4.39*t+.047*sin(8.78*t)+.79*ramp(3.12,3.98,t)-.33*ramp(4.24,5.35,t)
fun travel(t:Double)=(phase(0.0)-phase(t))*(2*.629)
fun pedal(t:Double,sign:Double)=crank+V(cos(phase(t))*throwR*sign,sin(phase(t))*throwR*sign,.276*sign)
fun pedalAngle(t:Double,sign:Double)=.045-.155*cos(phase(t))*sign
private fun radial(a:Double)=V(cos(a),sin(a))
private fun Studio.stripes(a:V,b:V,r:Double,f:Double=.11){
    val axis=(b-a).unit()
    for(i in 0..1){
        val p=mix(a,b,f)+axis*(.019*i)
        rod(p-axis*.005,p+axis*.005,r,if(i==0)cream else champagne,M.BRASS,18)
    }
}
private fun Studio.wheel(p:V,rear:Boolean){
    val roll=2*phase(time)+if(rear)PI*.38 else .0
    ring(p,.585,.045,.047,rubber,M.RUBBER,216,24)
    ring(p,.537,.025,.028,nickel,M.STEEL,190,18)
    ring(p,.52,.008,.031,0x887773,M.STEEL,160,8)
    for(sign in listOf(-1.0,1.0)){
        ring(p+Z*(.042*sign),.571,.015,.0065,cream,M.MATT,190,10)
        ring(p+Z*(.045*sign),.589,.0025,.0024,0xc69363,M.MATT,190,6)
        ring(p+Z*(.026*sign),.533,.003,.004,0x594c47,M.MATT,150,6)
        ring(p+Z*(.038*sign),.609,.002,.002,0x4c4750,M.RUBBER,160,6)
        rod(p+Z*(.033*sign),p+Z*(.058*sign),.054,nickel,M.STEEL,26)
        rod(p+Z*(.052*sign),p+Z*(.068*sign),.033,champagne,M.BRASS,22)
        rod(p+Z*(.062*sign),p+Z*(.110*sign),.019,0xa8a199,M.STEEL,14)
        rod(p+Z*(.102*sign),p+Z*(.125*sign),.029,nickel,M.STEEL,6)
        bead(p+Z*(.126*sign),.015,0x64687a,M.STEEL)
    }
    rod(p-Z*.043,p+Z*.043,.034,champagne,M.BRASS,24)
    for(i in 0 until 14){
        val sign=if(i%2==0) 1.0 else -1.0
        val angle=TAU*i/14+roll+.097*sign
        val d=radial(angle)
        val a=p+radial(angle+sign*.88)*.045+Z*(.042*sign)
        val b=p+d*.525+Z*(.009*sign)
        rod(a,b,.0027,if(i%3==1)0x55556a else 0x9daeb0,M.STEEL,5,steps=4)
        rod(b-d*.028,b,.0043,champagne,M.BRASS,6)
        if(i==5||i==6)rod(b-d*.085,b-d*.042,.0094,0xf59827,M.BRASS,8)
    }
    val v=radial(roll+.182)
    rod(p+v*.476,p+v*.523,.0051,0x332932,M.RUBBER,8)
    rod(p+v*.452,p+v*.479,.0077,0x452e2f,M.BRASS,8)
    // Narrow enameled guards, rolled bead and stays
    val g0=if(rear).58 else 1.13;val g1=if(rear)3.31 else 2.89
    grid(112,12,M.ENAMEL){u,vv->
        val d=radial(mix(g0,g1,u))
        val s=(vv-.5)*2
        Dot(p+d*(.674-.019*s*s)+Z*(.067*s),if(abs(s)>.9)wine else vermilion)
    }
    for(sign in listOf(-1.0,1.0)){
        ring(p+Z*(.067*sign),.655,.004,.004,nickel,M.STEEL,124,7,g0,g1)
        val a=p+Z*(.088*sign)
        val b=p+radial(g1-.17)*.659+Z*(.066*sign)
        rod(a,b,.0062,nickel,M.STEEL,8,steps=6)
        bead(b,.011,champagne,M.BRASS)
    }
    if(rear){
        val stop=p+radial(3.036)*.682
        egg(stop,.028,.05,.042,champagne,M.BRASS)
        egg(stop-X*.017,.024,.04,.036,0xf82f28,M.WET)
    }
}
private fun Studio.gears(){
    // Common external tangents, two oriented circular returns.
    val angle=phase(time)
    val c=crank+Z*.139;val b=back+Z*.139
    val r=.163;val s=r*.5
    val axis=(c-b).unit()
    val phi=atan2(axis.y,axis.x)
    val alpha=acos((s-r)/(c-b).len())
    val d0=radial(phi+alpha);val d1=radial(phi-alpha)
    val top0=b+d0*s;val top1=c+d0*r
    val low0=c+d1*r;val low1=b+d1*s
    val line=(top1-top0).len()
    val arc1=2*r*alpha;val arc2=2*s*(PI-alpha)
    val loop=2*line+arc1+arc2
    fun chain(t:Double):V{
        val f=t-loop*floor(t/loop)
        if(f<line)return mix(top0,top1,f/line)
        if(f<line+arc1)return c+radial(phi+alpha-(f-line)/r)*r
        if(f<2*line+arc1)return mix(low0,low1,(f-line-arc1)/line)
        return b+radial(phi-alpha-(f-2*line-arc1)/s)*s
    }
    for(i in 0..1){
        val o=if(i==0)c else b;val radius=if(i==0)r else s
        val count=if(i==0)32 else 16
        val toothPhase=if(i==0)angle else 2*angle
        ring(o,radius-.012,.016,.008,0xa6a3a1,M.STEEL,88,10)
        ring(o+Z*.008,radius-.025,.003,.004,champagne,M.BRASS,88,6)
        for(j in 0 until count){
            val d=radial(j*TAU/count+toothPhase)
            rod(o+d*(radius-.015),o+d*(radius+.006),.008,0x9fa09e,M.STEEL,6,.004)
        }
        for(j in 0..4){
            val d=radial(TAU*j/5+toothPhase)
            rod(o,o+d*(radius-.018),.019,nickel,M.STEEL,10,.012)
            bead(o+d*(radius-.034)+Z*.014,.007,champagne,M.BRASS)
        }
        rod(o-Z*.051,o+Z*.017,.037,0x696c79,M.STEEL,26)
    }
    val links=round(loop/(TAU*r/32)).toInt()
    for(i in 0 until links){
        val t=i*loop/links-r*angle
        val a=chain(t);val next=chain(t+loop/links)
        rod(a,next,.0095,0x3e3440,M.MATT,7)
        rod(a+Z*.007,next+Z*.007,.0062,if(i%2==1)0x88674a else 0xbb8a55,M.BRASS,7)
        bead(a+Z*.0117,.0058,0xf1ca93,M.STEEL,5,7)
    }
    for(sign in listOf(-1.0,1.0)){
        val pin=pedal(time,sign);val p=V(pin.x,pin.y,sign*.185)
        val a=crank+Z*(.185*sign)
        rod(a,p,.027,nickel,M.STEEL,14,.018)
        rod(a-Z*.022,a+Z*.022,.037,nickel,M.STEEL,20)
        bead(a+Z*(sign*.025),.017,0x83756c,M.STEEL)
        rod(p-Z*(.014*sign),p+Z*(.19*sign),.015,0x76645b,M.STEEL,12)
        val e=X.rot(pedalAngle(time,sign))
        for(u in listOf(-1.0,1.0)){
            val q=pin+e*(.069*u)
            rod(q-Z*.083,q+Z*.083,.019,rubber,M.RUBBER,8)
            val z=Z*(.084*u)
            rod(pin+z-e*.08,pin+z+e*.08,.019,nickel,M.STEEL,8)
            rod(pin+z*1.15-e*.053,pin+z*1.15+e*.053,.01,0xff9c23,M.WET,8)
        }
    }
}
private fun Studio.cockpit(top:V){
    val bar=V(.78,1.697)
    wire(top,top+V(-.07,.25),bar-X*.13,bar,.024,nickel,M.STEEL,Z,21,20)
    rod(bar-Z*.059,bar+Z*.059,.036,champagne,M.BRASS,18)
    for(s in listOf(-1.0,1.0)){
        val axis=Z*s
        val hand=bar+axis*.413+V(-.15,.115)
        val end=hand+V(-.194,-.018,.032*s)
        wire(bar,bar+axis*.291,hand+V(.181,.017,-.029*s),hand,.021,nickel,M.STEEL,Y,27,14)
        rod(hand,end,.029,cocoa,M.HIDE,20,steps=6)
        for(i in 0..13){
            val p=mix(hand,end,i/13.0)
            val border=i==0||i==13
            rod(p,p-X*.004,if(border).033 else .0298,if(border)champagne else 0xa15a32,if(border)M.BRASS else M.HIDE,14)
        }
        bead(end,.028,cocoa,M.HIDE)
        val lever=hand+V(.055,-.046,-.015*s)
        rod(lever,hand,.015,nickel,M.STEEL)
        wire(lever,lever-X*.07-Y*.057,end+X*.052-Y*.095,end-Y*.077,.0085,0x775e53,M.STEEL,Y)
        wire(lever,lever+V(.294,-.028,-.096*s),V(1.30,1.365,.119*s),V(.924,1.25,.043*s),.005,rubber,M.RUBBER,Y,27,7)
    }
    val bell=bar+V(.0,.146,.369)
    rod(bell-Y*.063,bell,.012,nickel,M.STEEL)
    egg(bell,.069,.044,.069,champagne,M.BRASS,28,28)
    bead(bell+Y*.044,.011,0x8d4b26,M.STEEL)
    val lamp=V(1.044,1.413)
    rod(V(.916,1.367),lamp,.018,nickel,M.STEEL)
    egg(lamp,.106,.083,.083,0xffd079,M.BRASS,26,28)
    rod(lamp+X*.047,lamp+X*.072,.082,nickel,M.STEEL,30)
    egg(lamp+X*.07,.03,.076,.076,0xffdfaa,M.WET)
    egg(lamp+X*.091+Y*.017,.013,.042,.042,0xfffccb,M.FLAT)
}
private fun Studio.saddle(){
    val base=seat-Y*.112
    for(s in listOf(-1.0,1.0)){
        val o=base+V(-.139,-.052,.092*s)
        pipe(52,7,Z,nickel,M.STEEL){t->
            Section(o+V(.029*cos(t*TAU*3.6),.10*t,.029*sin(t*TAU*3.6)),.006)
        }
        rod(o,base+V(.123,.026,.024*s),.009,0x875a3d,M.STEEL)
    }
    grid(36,28,M.HIDE,true){u,v->
        val r=sqrt(.0001+4*u*(1-u))
        Dot(seat+V(mix(-.316,.226,u),-.044+.066*r*cos(v*TAU)+.028*sq(2*u-1),sin(v*TAU)*r*(.072+.116*ramp(.71,.16,u))),
            if(cos(v*TAU)>.2)0xab522b else 0x6b2e27)
    }
    for(s in listOf(-1.0,1.0))for(i in 1..10){
        val u=i/14.0;val r=sqrt(4*u*(1-u))
        bead(seat+V(mix(-.316,.226,u),-.044+.028*sq(2*u-1),s*r*(.072+.116*ramp(.71,.16,u))),.006,champagne,M.BRASS,5,7)
    }
}
fun Studio.roadster(){
    startRiding()
    wheel(back,true);wheel(front,false)
    val head=V(.827,1.45);val crown=V(.925,1.167)
    val post=mix(crank,seat,.826)
    rod(crank,seat,.027,nickel,M.STEEL,22,steps=15)
    rod(crank,post,.046,vermilion,M.ENAMEL,26,steps=22)
    rod(post,head-Y*.036,.04,vermilion,M.ENAMEL,26,steps=26)
    rod(crank,crown,.049,vermilion,M.ENAMEL,28,steps=24)
    rod(head,crown,.055,vermilion,M.ENAMEL,26,steps=9)
    rod(crank-Z*.128,crank+Z*.128,.057,wine,M.ENAMEL,24)
    stripes(crank,crown,.0506);stripes(crown,crank,.0506)
    stripes(post,head-Y*.036,.0415);stripes(head-Y*.036,post,.0415)
    stripes(post,crank,.047);stripes(head,crown,.056)
    rod(post,post+Y*.025,.048,champagne,M.BRASS,24)
    rod(crown,crown+V(-.01,.032),.061,champagne,M.BRASS,24)
    rod(head,head+V(-.009,.025),.056,champagne,M.BRASS,24)
    for(sign in listOf(-1.0,1.0)){
        val hub=back+Z*(.088*sign)
        rod(hub,post+Z*(.032*sign),.018,wine,M.ENAMEL,14,.024,18)
        rod(hub,crank+Z*(.078*sign),.021,vermilion,M.ENAMEL,16,.029,16)
        val axis=Z*(sign*.086)
        wire(crown,crown+axis*.7-Y*.025,crown+axis-Y*.042,crown+axis+V(.017,-.104),.032,vermilion,M.ENAMEL,Z,18,16)
        wire(crown+axis+V(.017,-.102),V(1.022,.855,axis.z),V(1.024,.642,axis.z),front+axis,.031,vermilion,M.ENAMEL,Z,24,18,.018)
        stripes(crown+axis+V(.017,-.108),front+axis,.032,.102)
    }
    gears()
    cockpit(head)
    saddle()
}
