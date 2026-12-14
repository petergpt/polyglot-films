import kotlin.math.*

private val petalSilk by lazy {
    Texture(512){x,y,i->
        val v=y+.025*cos(TAU*x*2+.91)+.013*sin(TAU*x*6)
        val lines=noise(4*x,64*v,27,4)
        val pulp=noise(32*x,64*y,172,32)
        .828+.172*lines+.085*pulp+.056*rr(i)+.046*sin(v*TAU*14)
    }
}
private val palmTones=intArrayOf(0x184830,0x2f6e37,0x457828,0x608d34,0x145946,0x358942,0x285447)
private val leaves by lazy {Array(palmTones.size){ Mat(palmTones[it],.29,5,.11,.035,stone,1.43) }}
private val blade by lazy {Mat(0x7fa142,.21,4,.04,.074,linen)}
private val stalk by lazy {Mat(0x4d742a,.23,4,.07,.0,steel)}
private val fernLine by lazy {Mat(0x89aa48,.17,4,.04,.041,steel)}
private fun Stage.frond(p:V,d:V,length:Double,seed:Int,fine:Boolean) {
    val ortho=(Y cross d).unit()
    val elevation=.52+.89*rr(seed+89)
    val sway=sin(5*t+seed)
    fun at(u:Double):V = p+(d*(u*(.71-.06*u))+Y*(elevation*(u-.69*u*u)+.069*u*u*sway)+ortho*(.082*sin(u*2.9+seed)*u))*length
    val m=leaves[seed%leaves.size]
    val n=if(fine)15 else 9
    path(n,.008*length,stalk,5,.001){at(it)}
    for(j in 0..n){
        val u=.11+.875*j/n
        val h=.164*length*(.12+sqrt(max(.0,sin(PI*u))))
        val q=at(u)
        for(s in intArrayOf(-1,1)){
            val a=q+ortho*(s*h)+d*(h*.62)+Y*(.036*length*(sin(u*4)+.3*s))
            val b=at(min(u+.088,1.0))+ortho*(s*h*.32)+Y*(h*.12)
            val c=q+ortho*(s*h*.63)+d*(h*.14)
            face(q,b,a,c,m)
            if(fine){
                val tip=at(u+.021)
                val d1=at(u+.047)+ortho*(s*h*.661)+Y*(h*.163)
                face(tip,d1,a,b,leaves[(seed+j)%leaves.size])
            }
        }
    }
}
private fun Stage.blade(p:V,axis:V,length:Double,w:Double,curl:Double,m:Mat,tip:Double=.0,detail:Boolean=false) {
    val d=(Y cross axis).unit()
    val axis1=axis.unit()
    fun loc(u:Double,v:Double):V {
        val a=(sin(u*PI).coerceAtLeast(.0)).pow(.7)*w
        val x=v*sqrt(abs(v))
        val y=length*curl*(u-u*u*1.24)+.082*length*sin(4*u+tip)*u+(.21*v*v+.071*cos(12*u+3*v))*a
        return p+axis1*(length*u)+d*(x*a)+Y*y
    }
    grid(if(detail)13 else 7,4,m){u,v->
        val a=v*2-1;val q=loc(u,a)
        val n=((loc(u+.001,a)-q) cross (loc(u,a+.004)-q)).unit()
        point(q,n,u*length,v*w*2)
    }
    path(9,.006*length,if(detail)fernLine else m,5,.001){loc(it,.0)+Y*.003}
    if(detail)for(i in 0 until 6)for(side in -1..1 step 2){
        val u=.081+.126*i
        path(4,.0029,fernLine,4,.001){loc(u+.141*it,it*side)+Y*.004}
    }
}
private fun Stage.glasshouse() {
    val dark=metal(0x244438,5)
    val stonepot=Mat(0xbd5842,.21,4,.11,.0,stone)
    val shine=metal(0x52865f,5)
    val floor=Mat(0x18241d,.31,4,.16,.0,marble)
    box(-Y*.19,19.0,.39,12.42,floor)
    for(j in 0..9) {
        val z=-7.08+j*1.31
        val q=V(.0,1.64,z)
        rim(q,4.32,.061,dark,44,Z,7,.0,PI)
        rim(q,4.19,.031,bronze,41,Z,6,.0,PI)
        for(i in 0..20){
            val d=V(cos(PI*i/20),sin(PI*i/20),.0)
            if(j<9)rod(q+d*4.25,q+d*4.25+Z*1.31,.037,dark,6)
        }
        for(s in -1..1 step 2) {
            val p=V(s*4.23,.0,z)
            rod(p,p+Y*1.82,.092,dark,11)
            val b=p-X*(s*.262)+Y*.473
            lathe(b,Y,stonepot,19,-.473,.266,-.041,.32,.052,.358,.109,.347)
            rim(b+Y*.067,.341,.034,bronze,19,Y)
            for(k in 0..8){
                val d=V(sin(3.1*k),.52+rr(k+iSeed(j)),cos(3.7*k))
                blade(b,d,.74+rr(k+71),.156,.69,leaves[k%7],5*t)
            }
        }
    }
    val base=V(.0,1.625,-6.91)
    for(i in 0..25){
        val d=V(cos(PI*i/25),sin(PI*i/25),.0)
        rod(base,base+d*4.23,.032,shine,7)
    }
    for(i in 0..3)rim(base,1.09+.81*i,.041,dark,45,Z,6,.0,PI)
    for(i in -8..8) {
        val x=i*.509
        box(V(x,.804,-6.91),.074,1.65,.073,dark)
        box(V(x,1.604,-6.91),.519,.081,.083,dark)
    }
    for(i in 0..142){
        val q=V(-6.719+rr(i+73)*13.5,-.31+rr(i+453)*4.193,-6.45-rr(i+811)*5.01)
        val m=leaves[i%7]
        egg(q,.599,.851,.512,m,10,6)
    }
    for(i in 0..96){
        val q=V(-4.56+rr(i+531)*9.21,.43+rr(i+381)*5.17,-6.52-rr(i+29)*3.12)
        glow(q,.124+.342*rr(i+44),0xbfee61,.23*(.51+.42*cos(4*t+i)))
    }
    for(i in 0 until 320) {
        val p=V(lerp(-4.71,5.26,rr(i*3)),6.0-6.67*fract(rr(i+49)+1.08*t),-2.22-4.43*rr(i+94))
        val d=V(-.059,-.111-.189*rr(i*31),.0)
        rod(p,p+d,.004,lit(0x9fbfc2,.46),4)
        glow(p+d,.016,0xfffddb,.54,1)
    }
}
private fun iSeed(a:Int)=a*73
private fun Stage.petals(open:Double) {
    val outer=intArrayOf(0x4b641c,0xbd224b,0xea3761,0xfa5a7f,0xf5965a)
    val tips=intArrayOf(0x739d28,0xf44877,0xff93ba,0xffc6c4,0xffef99)
    for(layer in 0 until 5){
        val n=intArrayOf(10,16,14,12,10)[layer]
        val mats=Array(23) { j->
            val c=tint(outer[layer],tips[layer],sm(.18,1.0,j/22.0))
            Mat(c,.28,5,.06,if(layer==0).032 else .068+.056*layer,petalSilk,1.86)
        }
        val line=Mat(tips[layer],.31,4,.02,.178)
        for(i in 0 until n){
            val theta=TAU*(i+.5*(layer%2))/n+.043*layer
            val d=V(cos(theta),.0,sin(theta))
            val e=V(-sin(theta),.0,cos(theta))
            val k=sm(.024*layer+.065*rr(i+755),.67+.04*layer+.12*rr(i+100),open)
            val length=(1.656-.221*layer)*(.89+.16*rr(i*18+layer))
            val width=length*(.194+.021*layer)
            val theta0=.581-.055*layer+k*(.625-.121*layer)
            val theta1=-.796+.108*layer+k*(2.342-.28*layer)+.09*rr(i)+.054*sin(8*t+i)
            val a0=theta1-theta0
            fun loc(u:Double,v:Double):V {
                val a=theta0+a0*u
                val width0=width*max(.0,sin(PI*u)).pow(.545)
                val r=(if(abs(a0)<.00001)u*sin(a) else (cos(theta0)-cos(a))/a0)*length+.108-.012*layer
                val h=(if(abs(a0)<.00001)u*cos(a) else (sin(a)-sin(theta0))/a0)*length+.039*layer
                val scallop=.052*sin(9*u+i)*u*.63+.119*v*v+.046*abs(v)
                val bend=width0*scallop
                return d*(r-bend*cos(a))+Y*(h+bend*sin(a))+e*(width0*v+.045*u*u*sin(i+4*t))
            }
            val steps=22;val slices=8
            var last=arrayOfNulls<Vertex>(slices+1)
            for(j in 0..steps) {
                val row=arrayOfNulls<Vertex>(slices+1)
                val u=.5-.5*cos(PI*j/steps)
                for(l in 0..slices) {
                    val v=l*2.0/slices-1
                    val q=loc(u,v)
                    val nx=(loc(u+.002,v)-q)
                    val ny=(loc(u,v+.002)-q)
                    val normal=(nx cross ny).unit()
                    val vert=point(q,normal,u*.67,v*.25)
                    row[l]=vert
                    if(l>0&&j>0)quad(last[l-1]!!,last[l]!!,vert,row[l-1]!!,mats[j])
                }
                last=row
            }
            if(layer!=0) {
                path(15,.0039,line,5,.001){loc(it,.0)+Y*.004}
                for(j in 0 until 4){
                    val u=.47+.347*rr(i*21+j*73)
                    val p=loc(u,.87*rr(j+i+118)-.42)+Y*.014
                    val r=.033*rr(i*741+j)+.009
                    glow(p,r,0xffefdf,.71,2)
                    glow(p+V(-r*.26,r*.33,.0),r*.24,0xffffff,1.36,1)
                }
            }
        }
    }
    val bright=sm(.33,.81,open)
    val gold0=Mat(0xffb739,.26,4,.03,.33+bright*.28,stone)
    val head=lit(0xffb51a,.86+1.33*bright)
    egg(Y*.303,.257,.192,.251,gold0,29)
    for(j in 0..94) {
        val a=j*2.39996
        val d=V(cos(a),.0,sin(a))
        val u=sqrt(j/95.0)
        val p=Y*.363+d*(.194*u)
        val q=p+Y*((.199+.179*(1-u))*(.08+.92*bright))+d*(u*.159*bright)
        rod(p,q,.008,gold0,6,.004)
        egg(q,.023,.027,.015,head,7)
    }
    glow(Y*.624,.84,0xffac39,.29*bright)
}
fun Stage.verdure() {
    val u=sm(.0,1.0,t)
    val open=sm(-.126,1.13,t)
    val c=V(-.08+.32*u,.986+.282*u,.314)
    val eye=V(-1.49+2.74*u,1.794+2.358*u,3.71+.97*u)
    val target=c+Y*(.767-.513*u)
    lens(eye,target,32.7+4.6*u,-.074+.214*u,1.38,(target-eye).len())
    light(V(-2.31,6.714,-2.794),V(.0,1.65,.0),9.1,rgb(0xeaffaf,2.58),rgb(0x83c8d7,.419),rgb(0xb5e266,.146))
    lamp(V(-1.85,2.23,1.811),0xffba98,1.31,.83)
    lamp(c+V(.01,.89,-.24),0xff7c37,.198+.274*u,.53)
    lamp(V(1.41,1.66,2.38),0x75d6dd,1.36,.662)
    deep=rgb(0x8dcedb,.94)
    exposure=.692;vignette=.73;bloom=.191;air=.121;haze=rgb(0x4a9b91,.34);fogStart=4.47;contrast=1.07
    rayColor=rgb(0xffe794,.013);rayStart=1.3;rayEnd=9.2
    glasshouse()
    val stem=V(-.14,.04,.27)
    wire(stem,stem+Y*.41,c-X*.154-Y*.407,c,.068,stalk,23,9,.043)
    for(i in 0..26){
        val a=TAU*i/27
        val q=V(cos(a),.0,sin(a))
        val d=q+Y*(.068+.32*rr(i+81))
        val p=stem+Y*(.124+.024*i)
        val r=.994+rr(i+314)
        blade(p,d,r,.194+.26*rr(i),.647+.38*rr(i+11),leaves[i%leaves.size],i+3*t,true)
    }
    for(i in 0..24){
        val a=i*TAU/25
        val d=V(cos(a),.0,sin(a))
        val p=d*(2.33+rr(i+23))
        val axis=V(cos(a+PI+.87*sin(i*.73)),.0,sin(a+PI+.87*sin(i*.73)))
        frond(p,axis,.852+rr(i+26)*1.21,i,true)
    }
    for(i in 0..67) {
        val a=i*2.39996
        val d=V(cos(a),.0,sin(a))
        val q=d*(1.34+rr(i+37)*2.14)
        blade(q,d+Y*(.31+rr(i+77)*.731),.707+rr(i+15),.179+.154*rr(i+3),1.06,leaves[i%7],i+3*t)
    }
    for(j in 0..9){
        val a=TAU*j/10
        val q=V(cos(a),.0,sin(a))*2.36
        if(q.z>1.34)continue
        val b=q+Y*(1.272+rr(j))
        wire(q,q+Y*.862,b+X*.37,b,.041,stalk,16)
        for(k in 0..6){
            val p=at(q,b,k/7.0)
            val d=V(cos(k*2.24),.68,sin(k*2.24))
            blade(p,d,.924,.137,.72,leaves[(k+j)%7],k+4*t)
        }
        val pink=Mat(0xdb2958,.17,4,.0,.11,petalSilk)
        pose(b,rx=.48*sin(j*4.1),rz=.38*sin(j*3.5+.44*t)) {
            egg(O,.121,.269,.118,pink,17)
            for(i in 0..6) {
                val d=V(cos(i*TAU/7),.0,sin(i*TAU/7))
                val primary=Mat(tint(0x952138,0xf45487,rr(i+j*63)),.27,4,.03,.121,petalSilk)
                val v=V(-d.z,.0,d.x)
                val k=.21+.093*rr(i*53+j)
                grid(7,4,primary){u,x->
                    val q=Y*(u*(k+.23)-.231)+d*(.042+.095*sin(u*PI)) +v*((x-.5)*.133*sin(u*PI))
                    point(q,d+v*(x-.5)+Y*(u-.5),u,x)
                }
                grid(7,3,leaves[(j+i)%7]){u,x->
                    val q=Y*(u*.356-.266)+d*(.053+.101*sin(u*PI*.6))+v*((x-.5)*.113*sin(PI*u))
                    point(q,d+Y*(u-.5),u,x)
                }
            }
        }
    }
    pose(c,rx=.37-.14*u,ry=.24*u,rz=.157-.32*u){petals(open)}
    for(i in 0 until 384){
        val a=i*2.39996+1.93*t;val k=sat((t-.43-.26*rr(i))/ .54)
        if(k>.0) {
            val v=rr(i+842)
            val d=V(cos(a),.0,sin(a))*(.144+k*(.741+1.18*v))
            val p=c+Y*(.412+k*(1.13+rr(i+21)))+d
            glow(p,.003+.015*rr(i+73),0xffd739,1.41*sm(.0,.21,k)*sm(1.0,.78,k),1)
        }
    }
    drift(91,346,V(-3.2,.14,-3.719),V(3.21,3.58,1.84),0xf6ee67,.69,.013,.92)
}
