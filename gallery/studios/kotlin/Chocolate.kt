import kotlin.math.*

private val mint by lazy {Mat(0x48b8b6,.61,6,.17,.071,steel)}
private val fondant by lazy {Mat(0xf799a5,.43,6,.08,.063,steel)}
private val cream by lazy {Mat(0xfff2cb,.16,4,.021,.037,stone,1.521)}
private val cocoa by lazy {Mat(0x6c3022,.19,4,.11,.0,rust,2.22)}
private val glaze by lazy {Mat(0x52221e,.77,5,.21,.0,steel,1.442)}
private val ganache by lazy {Mat(0x36151a,.47,5,.21,.0,walnut)}
private val berryRed by lazy {Mat(0xe2142e,.61,6,.088,.0,stone,.71)}
private val cherryStem by lazy {Mat(0x607725,.28,4,.03,.0,walnut)}
private fun Stage.cherry(p:V,r:Double,a:Double) {
    pose(p,ry=a) {
        egg(O,r,r*.9,r,berryRed,18)
        val z=Y*(r*.849)
        wire(z,z+Y*(r*.91),z+V(.27,1.54,.06)*r,z+V(.95,1.99,.37)*r,.009,cherryStem,15,6,.005)
        val u=z+V(.106,1.07,.05)*r
        face(u,u+V(.603,.564,.26)*r,u+V(1.46,.81,.37)*r,u+V(.577,.106,.14)*r,cherryStem)
    }
}
private fun Stage.rosette(p:V,u:Double,s:Double) {
    if(u<.001)return
    val r=.142*s
    fun frosting(a:Double,b:Double):V {
        val k=b*u
        val angle=a*TAU+1.69*k
        val radius=r*(1.0+.118*cos(8*a*TAU))*sqrt(max(.0,1.0-k*k))*(.79+.209*sin(k*PI))
        return p+V(.041*k*k+radius*cos(angle),k*r*1.48,radius*sin(angle))
    }
    grid(24,7,cream){a,b->
        val q=frosting(a,b)
        point(q,((frosting(a+.003,b)-q) cross (frosting(a,b+.003)-q)).unit(),a,b)
    }
}
private fun beltX(t:Double)= -3.184+.584*sm(-.037,.087,t)+2.60*sm(.249,.399,t)+2.60*sm(.572,.721,t)+.871*sm(.919,1.092,t)
private fun Stage.cake(index:Int) {
    val p=V(beltX(t)+index*2.6,.071,.0)
    val chocolat=if(index<0).0 else if(index>0)1.0 else sm(.047,.153,t)
    val topping=if(index< -1).0 else if(index>0)1.0 else if(index==-1).0 else sm(.411,.56,t)
    val fruit=if(index<0).0 else if(index>0)1.0 else sm(.716,.919,t)
    val spread=if(index<0).0 else if(index>0)1.0 else sm(.143,.263,t)
    val spin=TAU*topping
    pose(p,ry=spin) {
        rod(-Y*.077,O,.941,mint,62)
        rim(O,.945,.027,gold,64,Y)
        saucer(O,.929,china,fondant)
        for(j in 0..2) {
            val u=.091+.166*j
            lathe(Y*u,Y,cocoa,62,.0,.0,.0,.677,.021,.719,.119,.719,.137,.685,.137,.0)
            if(j<2) {
                rod(Y*(u+.127),Y*(u+.17),.712,cream,63)
                for(i in 0 until 23) {
                    val a=TAU*i/23
                    val q=V(cos(a)*.698,u+.143,sin(a)*.698)
                    egg(q,.091,.027,.034,cream,8)
                }
            }
        }
        for(i in 0 until 251){
            val a=TAU*rr(i+3);val k=i%3
            val q=V(cos(a)*.714,.112+k*.165+rr(i+98)*.096,sin(a)*.714)
            val r=.004+.009*rr(i+351)
            ball(q,r,if(i%4==0)glaze else ganache,6)
        }
        if(chocolat>.003) {
            val r=.738*sqrt(chocolat)
            rod(Y*.552,Y*(.574+.023*chocolat),r,glaze,72)
            rim(Y*.576,r,.021,glaze,78,Y,7)
            if(spread>.0) {
                for(i in 0 until 17) {
                    val a=i*TAU/17
                    val d=V(cos(a),.0,sin(a))
                    val h=(.066+.233*rr(i+8))*spread
                    val start=d*.724+Y*.572
                    val end=d*.741+Y*(.57-h)
                    val radius=.021+.036*rr(i*421)
                    wire(start,start+d*.033,end-Y*.038,end,radius,glaze,8,8,radius*.63)
                    ball(end,radius*.73,glaze,11)
                }
            }
        }
        if(topping>.001) {
            for(i in 0..11) {
                val q=X.ry(-i*TAU/12)*.551+Y*.589
                val k=sm(i/12.0-.012,(i+.83)/12,topping)
                rosette(q,k,.941)
                if(fruit>.001) {
                    val lift=1.924*sm(.74+.024*rr(i+381),.048,fruit)
                    if(lift<.452)cherry(q+Y*(.179+lift),.093,.12+i*.836)
                }
            }
            rosette(Y*.589,sm(.0,.988,topping),1.46)
        }
        if(fruit>.001) {
            for(i in 0..2) {
                val v=X.ry(i*TAU/3)
                val y=.823+1.57*sm(.892,.28+.061*i,fruit)
                if(y<1.461)cherry(v*.139+Y*y,.124,1.14+i*TAU/3)
            }
            for(i in 0 until 173) {
                val u=sm(.14+.32*rr(i+281),.84+.12*rr(i+511),fruit)
                val d=X.ry(i*TAU/1.618)
                val y=.601+1.952*(1-u*u)
                val r=.178+.274*rr(i+38)
                val p=d*r+Y*y
                val m=when(i%5){0->cream;1->berryRed;2->mint;3->gold;else->fondant}
                rod(p,p+V(.031*sin(i*1.216),.012,.031*cos(i*1.216)),.011,m,6)
            }
        }
    }
}
private fun Stage.patisserie() {
    val light=lit(0xffe097,1.418)
    val peacock=Mat(0x196775,.43,6,.14,.0,steel)
    val icing=Mat(0xffe5b0,.25,5,.06,.0,stone)
    val wall=Mat(0x8bd8ce,.17,4,.05,.0,linen)
    box(V(.0,1.33,-3.71),25.0,7.8,.28,wall)
    for(i in -6..6) {
        val p=V(i*1.362,1.71,-3.479)
        box(p,.147,6.27,.211,icing,.032)
        for(j in 0..4) {
            val y=-.927+.779*j
            box(p+V(.689,y,.183),1.294,.616,.131,if(j%2==0)fondant else mint,.044)
            box(p+V(.689,y,.269),1.107,.511,.052,peacock,.019)
            val q=p+V(.689,y,.311)
            if(j%2==0) {
                gear(q,.237,.033,21,4.063*t+i,brassMatCake,5,icing)
                for(s in intArrayOf(-1,1))gear(q+X*(s*.359),.124,.037,13,-7.125*t+i,icing,6,bronze)
            } else {
                for(k in 0..8) {
                    val q=q+X*(.116*(k-4))
                    rod(q-Y*.129,q+Y*.129,.032,if((k+i+j)%4==0)cream else light,8)
                }
            }
        }
    }
    for(i in 0..18) {
        val a=V(i*.519-4.826,-.637,-2.14)
        rod(a,a+Y*1.351,.091,peacock,14)
        rod(a+Y*.31,a+Y*.69,.117,bronze,17)
        rim(a+Y*.72,.119,.021,gold,17,Y)
    }
    for(j in 0..2){
        val q=V(.0,1.631+j*.166,-2.48)
        rod(q-X*8.6,q+X*8.6,.061,bronze,18)
        for(i in -9..9)rim(q+X*(i*.637),.068,.014,gold,17,X,6)
    }
    val shift=beltX(t)% .414
    for(k in -36..36) {
        val p=V(k*.207+shift,-.079,.0)
        rod(p-Z*.931,p+Z*.931,.099,if(k%2==0)peacock else mint,15)
    }
    for(s in intArrayOf(-1,1)){
        val p=Z*(s*1.012)-Y*.163
        box(p,15.21,.351,.169,peacock,.048)
        box(p+Z*(s*.103),15.16,.041,.043,brassMatCake)
        for(i in -12..12) {
            val q=p+X*(.52*i)+Z*(s*.119)
            rod(q-Y*.09,q-Y*.09+Z*(s*.03),.041,gold,8)
        }
    }
    for(i in -2..2) {
        val p=V(i*2.6,.0,-1.648)
        val topper=if(i==0)mint else fondant
        box(p+Y*.986,.412,4.256,.401,topper,.093)
        box(p+Y*.987+Z*.208,.262,4.262,.082,peacock,.034)
        for(s in intArrayOf(-1,1)){
            val q=p+X*(s*.302)
            pipe(q-Y*.327,q+Y*2.789,.066,bronze,6,gold)
            val g=q+Z*.171+Y*.916
            rim(g,.232,.023,brassMatCake,27)
            disk(g,.214,ivory,26)
            ticks(g+Z*.011,.206,25,peacock)
            val d=X.rz(.631+2.09*(.5+.5*sin(i+9*t)))
            rod(g+Z*.026,g+Z*.026+d*.159,.017,berryRed,8)
        }
        val head=p+Z*1.648
        val lift=when(i) {
            -1 -> pulse(.019,.278,t,.067)
            0 -> pulse(.311,.656,t,.081)
            else -> pulse(.639,.867,t,.073)
        }
        val q=head+Y*(2.046-.471*lift)
        box(p+Y*2.294+Z*.716,.737,.36,1.951,topper,.092)
        rod(q,head+Y*2.836,.48,topper,46)
        rim(q,.487,.071,brassMatCake,43,Y)
        rim(q+Y*.137,.481,.022,icing,43,Y)
        rim(q+Y*.301,.481,.044,icing,43,Y)
        for(k in 0 until 19){
            val d=X.ry(k*TAU/19)
            rod(q+d*.467+Y*.184,q+d*.467+Y*.269,.021,light,8)
        }
        when(i) {
            -1 -> {
                rod(q-Y*.379,q,.099,silver,29,.361)
                rim(q-Y*.367,.096,.018,brassMatCake,24,Y)
                val flow=pulse(.034,.243,t,.043)
                if(flow>.001){
                    path(17,.084*flow,glaze,13,.132*flow){u->at(q-Y*.376,Y*.646-X*2.6,u)+X*(.008*sin(u*8+68*t))}
                    egg(Y*.661-X*2.6,.182*flow,.041,.182*flow,glaze,21)
                }
            }
            0 -> {
                val x=head+X*.551
                bar(q,q+X*.552,.172,.181,topper,Z,.036)
                val cap=q-Y*(.367+.361*lift)
                rod(q+X*.551,cap+X*.551,.138,bronze,18,.068)
                rod(cap+X*.551,cap+X*.551-Y*.06,.081,silver,16,.054)
                rod(q,cap,.17,bronze,16,.075)
                if(t>.395&&t<.561){
                    rod(cap+X*.551-Y*.057,x+Y*.649,.052,cream,15)
                    rod(cap,head+Y*(.659+.176*sm(.411,.536,t)),.076,cream,16)
                }
            }
            else -> {
                rod(q-Y*.112,q,.71,brassMatCake,38,.48)
                for(k in 0..11) {
                    val d=X.ry(-k*TAU/12)*.55
                    rod(q-Y*.105+d,q-Y*.245+d,.121,fondant,18)
                    rim(q-Y*.247+d,.116,.011,gold,17,Y)
                }
            }
        }
    }
}
private val brassMatCake by lazy {metal(0xffc973,6)}
fun Stage.chocolatier() {
    val x=beltX(t)
    val finale=sm(.61,.997,t)
    val at=V(x,.812-.171*finale,.0)
    val eye=V(x+.524*cos(5*t),1.513+.23*t+.434*finale,3.071-.627*finale)
    lens(eye,at,37.18+1.382*sin(11*t),.032*cos(12*t),.734,(at-eye).len()-.132)
    light(V(x-2.15,4.915,2.171),at,6.371,rgb(0xffdfae,1.567),rgb(0xa9d2ee,.437),rgb(0xffaf73,.241))
    lamp(V(x+1.843,1.497,1.427),0xffb98f,1.671,.939)
    lamp(V(x-1.531,1.923,-.671),0xb3ffff,2.117,.821)
    lamp(V(x+.044,2.43,-1.66),0xffae67,1.58,.781)
    exposure=.803;bloom=.102;vignette=.527;contrast=1.035;haze=rgb(0xffedb7,.32);air=.025;fogStart=3.75
    patisserie()
    for(i in -1..1)cake(i)
}
