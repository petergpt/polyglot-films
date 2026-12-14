import kotlin.math.*

private val parchment by lazy {Mat(0xe2bd7a,.081,4,.0,.093,stone,1.17)}
private val leather by lazy {Mat(0x552631,.27,5,.16,.0,steel)}
private val indiaInk=Mat(0x49313b,.04,3,.0,.0)
private val turquoise=Mat(0x194853,.29,4,.21,.0)
private fun Stage.library() {
    val books=intArrayOf(0x703329,0x6e2625,0x713421,0x184048,0x092f41,0x857032,0x50312e,0x57233c,0x373542,0x805932,0x313622)
    val trims=Mat(0xdf9952,.36,4,.54,.092)
    val mats=Array(books.size){Mat(books[it],.19,5,.11,.0,linen)}
    for(section in -5..5) {
        val a=TAU*section/19
        pose(ry=a) {
            val base=V(.0,-1.04,-7.11)
            box(base+Y*5.27,2.44,11.75,.273,ebony)
            for(row in 0..13) {
                val y=.713*row
                val p=base+Y*y
                box(p+Z*.249,2.441,.085,.48,oak,.011)
                box(p+Z*.493,2.427,.016,.011,trims)
                for(i in 0 until 12) {
                    val s=(section+12)*19077+row*257+i*19
                    val h=.41+.25*rr(s+45);val x=-1.032+i*.188
                    val pos=p+V(x,.041+.5*h,.295+rr(s+43)*.12)
                    val m=mats[(rr(s+22)*mats.size).toInt()]
                    if(rr(s+9)<.077)continue
                    box(pos,.176,h,.194,m)
                    for(j in intArrayOf(-1,1)){
                        plate(pos+Z*.102+Y*(j*h*.338),X*.082,Y*.011,trims)
                    }
                    if(i%3==0)plate(pos+Z*.101+Y*.062,X*.061,Y*.052,leather)
                }
            }
            val post=base+X*1.172+Z*.421
            rod(post,post+Y*10.72,.083,oak,9)
            for(i in 0 until 3) {
                val y=3.566*i
                box(base+Y*y+Z*.296,2.49,.174,.93,oak,.023)
                rod(base+V(-1.27,y+.751,.931),base+V(1.27,y+.751,.931),.038,bronze,8)
                for(j in 0..10) {
                    val q=base+V(-1.178+j*.231,y,.921)
                    rod(q,q+Y*.751,.021,bronze,7)
                    if(j%2==0)ball(q+Y*.624,.041,gold,7)
                }
                if(section%2==0) {
                    val q=post+Y*(y+1.41)+Z*.339
                    lantern(q,.151,.431,0xffae47,1.32)
                    glow(q+Z*.11,.76,0xff7021,.32)
                }
            }
        }
    }
    for(k in -1..1 step 2) {
        pose(V(3.57*k,-1.08,-4.73),rx=-.11,ry=-.43*k) {
            for(s in -1..1 step 2)bar(X*(s*.389),V(s*.389,7.31,.0),.071,.089,oak,Z,.014)
            for(i in 0..20)rod(V(-.42,.24+.336*i,.0),V(.42,.24+.336*i,.0),.039,bronze,10)
        }
    }
    for(i in 0..25) {
        val a=TAU*i/26
        val d=V(cos(a),.0,sin(a))
        val p=d*6.82+Y*8.84
        val q=d*2.72+Y*11.58
        wire(p,p+Y*2.22,q+d*1.37,q,.121,oak,16)
    }
    rim(Y*11.49,2.68,.163,bronze,57,Y)
    disk(Y*11.54,2.69,lit(0x9eebff,2.17),58,Y)
    disk(-Y*1.042,7.34,oak,44,Y)
}
private fun Stage.codex() {
    val p=Y*.101
    box(-Y*.096,5.09,.20,3.14,oak,.072)
    for(k in -1..1 step 2){
        val s=k.toDouble()
        box(V(s*1.963,.011,.0),.028,.026,2.93,gold)
        box(V(.0,.012,s*1.293),4.34,.028,.029,gold)
        val q=V(.739*s,.055,.0)
        box(q,1.49,.068,2.092,leather,.021)
        box(q+Y*.105,1.39,.171,1.979,parchment,.017)
        for(j in 0..5){
            val a=q+Y*(.044+j*.021)
            box(a,1.403,.009,1.987,ivory)
        }
        val center=V(s*.733,.256,.0)
        for(j in 0..2) {
            val dx=.613-.032*j
            val dz=.924-.033*j
            for(side in -1..1 step 2) {
                plate(center+X*(dx*side),X*.006,Z*dz,indiaInk)
                plate(center+Z*(dz*side),X*dx,Z*.006,indiaInk)
            }
        }
        for(i in 0..5){
            val radius=.124+.072*i
            rim(center,radius,.006,if(i==3)turquoise else indiaInk,45,Y,5)
        }
        for(i in 0..23) {
            val a=i*TAU/24;val d=V(cos(a),.0,sin(a))
            val r=if(i%3==0).46 else .278
            val v=V(sin(a),.0,-cos(a))
            val c=center+Y*.002
            tri(point(c+v*.046,Y),point(c+d*r,Y),point(c-v*.046,Y),if(i%2==0)turquoise else leather)
            disk(c+d*.54,.019,indiaInk,7,Y)
        }
        for(side in -1..1 step 2)for(i in 0..21){
            val a=center+V(-.493+i*.047,.0,side*(.707+.056*sin(i*.89)))
            disk(a,.019+.01*sin(i.toDouble()),leather,7,Y)
            if(i%3==0)rim(a,.043,.005,turquoise,12,Y,5)
        }
        if(s<0){
            for(i in 0..3)pose(V(-1.914,.108+.181*i,-.631),ry=.35*sin(i*2.4)){bookBlock(O,.72,.183,1.08,if(i%2==0)leather else ebony)}
        }else{
            val pos=V(1.966,.0,-.416)
            lathe(pos,Y,turquoise,29,.0,.23,.063,.249,.29,.201,.349,.107,.394,.118)
            rim(pos+Y*.382,.12,.019,gold,32,Y)
            rod(pos+Y*.284,pos+V(.44,1.092,.119),.013,gold,10)
            for(i in 0..30){
                val u=i/30.0
                val a=pos+V(.24+.212*u,.71+.391*u,.124)
                val q=a+V(.174,.064,.0)*(sin(PI*u)*.78)
                rod(a,q,.011,ivory,5)
                rod(a,a+V(-.058,.142,.0)*sin(PI*u),.011,ivory,5)
            }
        }
    }
    rod(-Z*1.019+Y*.125,Z*1.024+Y*.125,.134,leather,18)
    for(i in 0..2){
        val a=sm(-.095+.076*i,.143+.076*i,t)
        
        val angle=PI*a
        fun page(u:Double,v:Double):V {
            val theta=angle+.34*sin(PI*a)*sin(u*PI+.71*v)
            return V(u*1.43*cos(theta),.267+.004*i+u*1.43*sin(theta)+.039*sin(PI*u),v*1.921-.961)
        }
        grid(19,6,parchment){u,v->
            val d=page(u+.001,v)-page(u,v)
            point(page(u,v),(Z cross d).unit(),u,v)
        }
        fun ink(u:Double,v:Double):V {
            val tangent=(page(u+.001,v)-page(u,v)).unit()
            return page(u,v)+(Z cross tangent)*(-.007)
        }
        for(j in 0..1) {
            path(19,.008,leather,5){u->ink(u,.074+.841*j)}
            path(14,.008,leather,5){v->ink(.052+.899*j,v)}
        }
        for(k in 0..4) {
            val r=.119+.057*k
            path(36,.006,indiaInk,5){v->ink(.5+r*cos(v*TAU),.5+r*.716*sin(v*TAU))}
        }
        for(k in 0..19) {
            val a=k*TAU/20
            val r=if(k%2==0).351 else .244
            path(9,.008,if(k%3==0)leather else turquoise,5){v->ink(.5+v*r*cos(a),.5+v*r*.715*sin(a))}
            val p=ink(.5+.387*cos(a),.5+.286*sin(a))
            ball(p,.019,leather,6)
        }
    }
}
private fun Stage.swallowtail(size:Double,phase:Double,hero:Boolean) {
    val dye=Mat(if(hero)0x1dabcd else 0xffac44,.31,5,.27,if(hero).62 else 1.71,stone)
    val ice=Mat(if(hero)0x80fcff else 0xffed9b,.44,6,.36,if(hero).88 else 2.0,steel)
    val midnight=if(hero)Mat(0x0b284d,.37,5,.37,.111,steel) else lit(0xffaf2e,.58)
    val goldLeaf=Mat(0xffb53c,.39,5,.26,.77,steel)
    val flap=sin(phase)
    for(si in intArrayOf(-1,1)){
        val side=si.toDouble()
        for(unit in 0..1){
            val upper=unit==0
            val root=if(upper)V(.021,.08,.0) else V(.013,-.064,.0)
            fun edge(u:Double):V {
                if(upper) {
                    return when {
                        u<.42 -> curve(root,V(.25,.59,.0),V(.81,.82,.0),V(.98,.716,.0),u/.42)
                        u<.72 -> curve(V(.98,.716,.0),V(.91,.38,.0),V(.785,.091,.0),V(.634,.024,.0),(u-.42)/.30)
                        else->curve(V(.634,.024,.0),V(.388,-.139,.0),V(.194,-.018,.0),root,(u-.72)/.28)
                    }
                }
                return when{
                    u<.38 -> curve(root,V(.54,.14,.0),V(.716,-.081,.0),V(.61,-.332,.0),u/.38)
                    u<.724 -> curve(V(.61,-.332,.0),V(.454,-.651,.0),V(.176,-.657,.0),V(.084,-.355,.0),(u-.38)/.344)
                    else -> curve(V(.084,-.355,.0),V(.03,-.262,.0),V(.03,-.198,.0),root,(u-.724)/.276)
                }
            }
            fun surface(u:Double,v:Double,off:Double=.0):V {
                val p=at(root,edge(u),v)
                val bend=.19+.81*sin(phase-.43*p.x+.34*p.y)+.108*p.x
                val z=.063*sin(v*PI)+.031*cos(u*PI*2)*v+off+if(upper).023 else .0
                return V((p.x*cos(bend)-z*sin(bend))*side,p.y,p.x*sin(bend)+z*cos(bend))*size
            }
            val count=if(hero)39 else 10
            val n=if(hero)7 else 2
            for(i in 0 until count)for(j in 0 until n) {
                val u=i.toDouble()/count;val u1=(i+1.0)/count
                val v=j.toDouble()/n;val v1=(j+1.0)/n
                val a=surface(u,v);val b=surface(u1,v);val c=surface(u1,v1);val d=surface(u,v1)
                val m=if(hero)when{
                    j==0||j==6 -> midnight
                    j==5&&i%3!=1 -> ice
                    j==4&&i%3==0 -> goldLeaf
                    j==1 -> midnight
                    else-> dye
                } else if(j==0)dye else ice
                face(a,b,c,d,m,((c-a) cross (d-b)).unit(),.16,.14)
            }
            if(hero) {
                for(j in 1..13) {
                    val u=j/14.0
                    path(7,.006*size,midnight,5){v->surface(u+.024*sin(PI*v),v,.012)}
                    val p=surface(u,.91,.009)
                    ball(p,size*.013,ice,6)
                }
                val q=surface(.481,.703,.054)
                val d=surface(.49,.703)-surface(.465,.703)
                val e=surface(.481,.74)-surface(.481,.676)
                val n0=(d cross e).unit()*side
                val norm=if(n0.z>0)n0 else -n0
                disk(q,size*.078,goldLeaf,23,norm)
                disk(q+norm*(.006*size),size*.052,midnight,21,norm)
                disk(q+norm*(.012*size),size*.028,ice,16,norm)
                if(!upper){
                    val end=surface(.52,.978)
                    wire(end,end+V(.11*side,-.31,.02)*size,end+V(.26*side,-.22,.0)*size,end+V(.15*side,-.449,.0)*size,.029*size,midnight,13,6,.004*size)
                }
            }
        }
        if(hero) {
            wire(Y*(.186*size),V(.071*side,.288,.046)*size,V(.151*side,.36,.071)*size,V(.173*side,.45,.01)*size,.007*size,midnight,10)
            ball(V(.173*side,.45,.01)*size,.019*size,goldLeaf,7)
        }
    }
    egg(Z*(.031*size),.052*size,.309*size,.049*size,midnight,12)
    if(hero) {
        ball(Y*(.213*size)+Z*.043,.066*size,goldLeaf,14)
        for(j in 0..6)rim(Y*((.082-j*.041)*size)+Z*(.032*size),size*.054,.009*size,goldLeaf,12,Y,5)
    }
}
fun Stage.folio() {
    val flight=sm(.217,.98,t)
    val lift=sm(.224,.463,t)
    fun route(u:Double):V {
        val x=.23+.741*sin(2.01*PI*u-.16)
        return V(x,.368+4.31*u+.134*sin(u*TAU*2),.04+.84*sin(PI*u))
    }
    val actor=route(flight)
    val at=V(actor.x*.56,.19+4.49*flight,-.043+.37*lift)
    val eye=V(.493-1.46*flight,3.238+1.331*flight,3.405+.801*lift)
    lens(eye,at,40.1+4.34*lift-.59*flight,-.14+.23*flight,.55,(actor-eye).len())
    light(V(-1.01,10.22,1.26),V(.0,2.1,.0),13.31,rgb(0x74c9ff,.42),rgb(0x739cf1,.272),rgb(0xd97439,.14))
    lamp(V(-2.29,1.65,.31),0xff873e,2.18,.715)
    lamp(V(2.47,1.36,1.78),0xffab43,2.19,1.03)
    lamp(actor+V(.0,.372,.5),0x72eaff,.17+.58*lift,.58)
    lamp(V(.27,4.36,-2.67),0xff8e45,3.68,1.44)
    exposure=.77;contrast=1.046;vignette=.67;bloom=.238;air=.023;haze=rgb(0x29437a,.26);fogStart=2.08
    beam(V(.0,10.4,-3.57),V(-.65,-.46,.0),1.49,1.81,0x5b9dff,.132)
    library();codex()
    val hatch=sm(.19,.338,t)
    if(hatch>.0) {
        pose(actor,rx=-1.51*(1-lift)-.112*lift,ry=.29*sin(PI*2*flight),rz=.19*cos(1.812*TAU*flight)) {
            swallowtail((.53+.56*lift)*hatch,4.59*TAU*t, true)
        }
    }
    for(i in 0..30) {
        val u=sat((t-.258-.521*rr(i+71))/.648)
        if(u<=.0)continue
        val a=7.15*rr(i*192)+3.6*u
        val d=.29+(1.163+2.51*rr(34+i))*sm(.0,.71,u)
        val p=V(d*sin(a),.26+5.86*u,-.29+1.83*cos(a)*u-1.28*u)
        val size=(.064+.173*rr(i+94))*sm(.0,.23,u)
        pose(p,rx=-.42,ry=.43*sin(a+7*t),rz=.64*sin(a*3+t)) {
            swallowtail(size,7.2*TAU*t+i,false)
        }
        glow(p+Z*.088,size*2.08,0xff9232,.38)
    }
    for(i in 0 until 485){
        val u=rr(i+802)
        val age=flight-u*.26
        if(age<0)continue
        val p=route(age)+V(rr(i+2)-.5,rr(i+21)-.56,rr(i+62)-.5)*(.76+1.17*u)
        glow(p,.007+.018*rr(i+35),if(i%4==0)0xffce63 else 0x68eaff,(1-u)*.86,1)
    }
    drift(63,767,V(-4.5,.33,-6.27),V(4.45,6.75,1.99),0xffb04a,.63,.014,.94)
}
