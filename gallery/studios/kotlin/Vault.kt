import kotlin.math.*

private val gunmetal by lazy {Mat(0x425567,.55,6,.52,.0,steel,.62)}
private val armour by lazy {Mat(0x243342,.51,6,.74,.0,etched,.47)}
private val silverSteel by lazy {metal(0xb2c2c8,6)}
private val billiard by lazy {Mat(0x0a6b44,.48,6,.33,.0,linen,.54)}
private fun Stage.lockwork() {
    val unlock=sm(.12,.348,t)
    val swivel=sm(.019,.231,t)
    val open=sm(.365,.84,t)
    val p=V(-2.164,.0,.253)
    val root=V(.0,.0,-.436)
    val light=if(t<.336)0xff280b else 0x55ffbb
    for(s in intArrayOf(-1,1)) {
        val q=p+Y*(1.084*s)
        box(q-X*.267,.902,.533,.57,armour,.048)
        rod(q-Y*.501,q+Y*.501,.176,silverSteel,26)
        for(j in 0..2) {
            val a=q+Y*(j*.31-.31)
            rod(a-Y*.14,a+Y*.14,.207,gunmetal,27)
            rim(a-Y*.13,.215,.016,silver,27,Y)
        }
    }
    pose(p,ry=-open*1.527) {
        pose(-p) {
            val r=1.961
            rod(root,Z*.138,r,armour,98)
            rod(-Z*.477,-Z*.412,r*.92,silverSteel,94)
            for(k in 0..6) {
                val radius=1.902-k*.079
                rim(Z*.131,radius,.021,if(k%2==0)silverSteel else iron,74)
            }
            disk(Z*.147,1.737,gunmetal,85)
            washer(Z*.195,.522,.733,.097,bronze,68)
            rim(Z*.258,.68,.033,gold,74)
            for(j in 0 until 12) {
                val a=j*TAU/12
                pose(rz=a) {
                    val q=V(1.485-.249*unlock,.0,.27)
                    val end=V(1.147,.0,.268)
                    val m=if(j%3==0)spunGold else silverSteel
                    box(V(1.612,.0,.241),.516,.411,.175,armour,.033)
                    rod(q-X*.329,q+X*.591,.123,m,20)
                    rod(q-X*.342,q-X*.046,.159,gunmetal,22)
                    rim(q-X*.248,.169,.013,silverSteel,24,X)
                    for(i in 0..2){
                        val p1=end+X*(.341+i*.097)
                        rim(p1,.14,.018,bronze,24,X)
                    }
                    val tip=V(.758,.0,.278).rz(.387*unlock)
                    bar(q-X*.278,tip,.109,.091,silverSteel,Z,.014)
                    for(b in arrayOf(q-X*.278,tip)){
                        rod(b+Z*.014,b+Z*.117,.076,bronze,13)
                        rod(b+Z*.115,b+Z*.139,.046,silverSteel,6)
                    }
                    val bolt=V(1.739,.46,.179)
                    rod(bolt,bolt+Z*.067,.075,iron,16)
                    rod(bolt+Z*.066,bolt+Z*.11,.056,silverSteel,6)
                    val alarm=V(1.232,.337,.192)
                    rim(alarm,.068,.016,silver,14)
                    ball(alarm,.056,lit(light,1.81),12)
                    glow(alarm+Z*.093,.292,light,.27)
                }
            }
            gear(Z*.283,.842,.12,66,.387*unlock,bronze,8,armour)
            disk(Z*.379,.563,armour,68)
            rim(Z*.386,.529,.018,silverSteel,67)
            ticks(Z*.398,.51,80,ivory,swivel*.49)
            rod(Z*.394,Z*.473,.352,silverSteel,45)
            rod(Z*.472,Z*.514,.315,armour,45)
            val angle=4.91*swivel-.37*sm(.231,.284,t)+1.73*unlock
            val c=Z*.623
            pose(c,rz=angle){
                rim(O,.621,.047,silverSteel,64)
                rim(Z*.037,.624,.017,spunGold,62)
                for(i in 0 until 5) {
                    val d=X.rz(i*TAU/5)
                    rod(d*.127-Z*.049,d*.632,.048,silverSteel,12,.021)
                    ball(d*.61,.059,silverSteel,11)
                }
                rod(-Z*.129,Z*.036,.154,spunGold,36)
                rod(Z*.036,Z*.081,.119,armour,8)
                val tip=X*.601
                rod(tip,tip+Z*.291,.042,bronze,13)
                ball(tip+Z*.319,.082,ebony,17)
            }
            for(s in intArrayOf(-1,1)) {
                val q=p+Y*(1.084*s)
                box(q+X*.349,.697,.271,.14,armour,.04)
                rod(q+X*.41+Z*.012,q+X*.41+Z*.118,.072,silver,6)
            }
        }
    }
}
private val spunGold by lazy {metal(0xffc04d,6,etched)}
private fun Stage.bank() {
    annulus(Z*(-.461),2.067,12.47,armour,112)
    washer(Z*(-.237),2.034,2.367,.511,gunmetal,96)
    for(j in 0..3){
        val r=2.049+j*.098
        rim(Z*.024,r,.028,if(j%2==0)silverSteel else iron,92)
    }
    for(i in 0 until 52){
        val d=X.rz((i+.5)*TAU/52)
        val q=d*2.2+Z*.013
        rod(q,q+Z*.066,.041,silverSteel,6)
    }
    for(s in intArrayOf(-1,1)) {
        val side=s.toDouble()
        for(i in 0..6)for(j in -6..6) {
            val p=V(side*(2.613+i*.597),j*.428,-.348)
            box(p,.581,.403,.182,if((i+j)%3==0)gunmetal else armour,.029)
            val c=p+Z*.119
            box(c,.201,.082,.047,silverSteel,.008)
            box(c+Z*.028,.171,.056,.024,bronze)
            rod(c-Y*.102,c-Y*.102+Z*.032,.036,black,15)
        }
        for(i in 0 until 8){
            val p=V(side*2.513,.0,-.904-i*1.021)
            box(p,.376,5.88,.98,gunmetal,.045)
            box(p-X*(.206*side),.036,4.71,.042,lit(0xffdb70,2.14))
        }
        val b=V(side*2.49,.0,.08)
        rod(b-Y*1.911,b+Y*1.911,.064,bronze,20)
    }
    box(V(.0,-2.283,-.131),15.23,.287,18.03,gunmetal)
    box(V(.0,2.88,-3.88),6.32,.237,7.69,armour)
    box(V(.0,.0,-7.43),6.16,6.14,.247,ebony)
}
private fun Stage.facets(p:V,r:Double,c:Int,n:Int=8) {
    pose(p) {
        for(i in 0 until n) {
            val a=TAU*i/n
            fun cut(angle:Double,size:Double,z:Double)=V(cos(angle)*r*size,sin(angle)*r*size,z*r)
            val main=Mat(randTint(c,i,.16),.76,5,.43,.17+.49*rr(i+54))
            val edge=Mat(tint(c,0xffffff,.16),.65,6,.44,.156)
            val top=Z*(r*.706)
            val q=cut(a,1.0,.0);val b=cut(a+TAU/n,1.0,.0)
            val u=cut(a+.18,.61,.586);val v=cut(a+TAU/n+.18,.61,.586)
            val norm=((b-q) cross (u-q)).unit()
            face(q,b,v,u,main,norm)
            val n0=((v-u) cross (top-u)).unit()
            tri(point(u,n0),point(v,n0),point(top,n0),edge)
        }
        rim(O,r,r*.11,spunGold,19,Z,6)
        glow(Z*(.66*r),r*1.23,c,.092)
    }
}
private fun Stage.crown() {
    val gild=metal(0xffbd43,5)
    val silk=Mat(0x9e1847,.12,3,.09,.0,linen,1.37)
    val pearl=Mat(0xffefbf,.46,5,.18,.084)
    val red=0xe40827;val blue=0x05c5fa
    lathe(O,Y,silk,48,.0,.653,.083,.75,.43,.788,.67,.727,.89,.513,1.03,.126,1.092,.0)
    for(i in 0 until 10) {
        pose(ry=i*TAU/10) {
            val q=Z*.741
            wire(q+Y*.193,q+Z*.166+Y*.676,q+Z*.56+Y*1.14,Y*1.18,.043,gild,21,9,.032)
            for(j in 0..10) {
                val p=curve(q+Y*.193,q+Z*.166+Y*.676,q+Z*.56+Y*1.14,Y*1.18,(j+.86)/12)
                ball(p+V(.0,.02,.03),.036,pearl,9)
            }
            wire(Y*.321+Z*.777,Y*.812+Z*.85,Y*1.09+Z*.572,Y*1.076,.031,spunGold,17,8)
            val p=Z*.854+Y*.499
            for(s in intArrayOf(-1,1)){
                wire(p,p+V(s*.124,.324,.063),p+V(s*.286,.147,.064),p+V(s*.15,.116,.036),.029,gild,12,7,.019)
                ball(p+V(s*.15,.112,.036),.036,gild,8)
            }
            val tip=Y*1.079+Z*.944
            rod(p,tip,.07,gild,13,.009)
            ball(tip,.061,pearl,12)
            facets(p+Z*.076,.102,if(i%2==0)red else blue)
            val glint=sm(.966,1.0,cos(19*t+i*1.841))
            glow(p+Z*.177,.181,0xfff589,.667*glint)
            glow(p+Z*.19,.314,0xffeaba,glint,3)
            facets(q+Y*.148+Z*.081,.105,if(i%2==0)blue else red)
        }
    }
    washer(Y*.181,.71,.812,.314,gild,63,Y)
    for(k in 0..1){
        val y=.312*k+.025
        rim(Y*y,.817,.042,gild,67,Y)
        for(i in 0 until 54)ball(V(.813*cos(i*TAU/54),y,.813*sin(i*TAU/54)),.038,pearl,8)
    }
    ball(Y*1.178,.132,gild,21)
    pose(Y*1.37) {
        rod(-Y*.262,Y*.083,.049,spunGold,12)
        for(i in 0..7) {
            val d=X.rz(i*PI/4)
            rod(d*.041,d*(if(i%2==0).234 else .173),.036,spunGold,8,.008)
        }
        val cherry=Mat(0xdf1434,.72,7,.36,.21)
        egg(O,.109,.157,.112,cherry,12,8)
        for(i in 0..3)pose(ry=i*PI*.5){facets(Z*.094,.089,red,7)}
        glow(Z*.184,.272,0xff3014,.37)
    }
}
private fun Stage.strongroom() {
    for(s in intArrayOf(-1,1))for(i in 0..6)for(j in 0..7) {
        for(k in 0 until (4.9+.91*rr(i*471+s)-j*.247).toInt()) {
            val q=V(s*(1.077+k*.337),-2.014+.241*j,-1.08-.72*i)
            val angle=(rr(i*99+s)-.5)*.036
            pose(q,ry=angle) {
                box(O,.32,.236,.681,if((i+j+k)%4==0)bronze else spunGold,.041)
                box(Z*.335,.174,.061,.018,gold,.006)
                for(side in intArrayOf(-1,1))box(X*(.167*side),.014,.051,.342,gold,.006)
            }
        }
    }
    for(i in -3..3)for(j in 0..3)for(k in 0..3) {
        val p=V(.494*i,.273*j-1.819,-5.11-.414*k)
        box(p,.48,.258,.401,spunGold,.042)
    }
    for(j in 0..235){
        val p=V((rr(j+34)-.5)*2.086,-2.112+.038*rr(j),-1.04-rr(j+106)*3)
        rod(p,p+Y*.033,.094,if(j%8==0)silver else gold,13)
    }
    val rise=sm(.578,.935,t)
    val p=V(.0,-1.432+.934*rise,-3.17)
    val bottom=V(.0,-2.16,-3.17)
    rod(bottom,p,.611,bronze,48)
    for(j in 0..7){
        val q=p-Y*(.354+j*.153)
        rim(q,.61,.021,spunGold,36,Y)
    }
    rod(p-Y*.278,p-Y*.091,.982,gunmetal,46)
    rim(p-Y*.189,.967,.034,lit(0xffcf51,1.37),48,Y)
    rod(p-Y*.089,p,.914,billiard,48)
    rim(p,.906,.042,bronze,53,Y)
    pose(p+Y*.033,ry=rise*1.114+.312*t){crown()}
    for(k in 0..15) {
        val x=(k-7.5)*.281
        val q=V(x,.26,-6.94)
        box(q,.225,5.12,.314,if(k%3==0)bronze else ebony,.039)
        box(q+Z*.198,.021,4.22,.024,lit(if(k%2==0)0xffb338 else 0xff7038,1.2+.76*rise))
    }
    for(i in 0..4){
        val q=V(.0,.128,-6.34)
        rim(q,1.263+i*.149,.047,spunGold,56)
    }
    beam(V(.0,2.641,-2.184),p-Y*.73,.17,1.427,0xffd374,.19*rise)
}
fun Stage.vault() {
    val pull=sm(.0,.355,t)
    val enter=sm(.611,1.019,t)
    val door=sm(.361,.824,t)
    val eye=at(V(.32+.43*pull+.83*door,.22-.14*pull,2.32+3.05*pull+.28*door),V(.43,.648,.71),enter)
    val target=V(.13*door-.14*enter,.05+.154*enter,-.067-2.916*enter)
    lens(eye,target,44.2+2.5*pull-11.72*enter,.104*(1-pull)-.071*door+.05*enter,.251,max(1.42,(target-eye).len()-.24))
    light(V(-1.032,5.52,2.79),V(.0,.0,-1.32),8.727,rgb(0xa0d9ff,2.08),rgb(0x9fbeeb,.284),rgb(0xfdad5f,.132))
    lamp(V(1.761,1.56,1.181),0xbeeaff,3.27,.67)
    lamp(V(-1.831,1.031,.994),if(t>.337)0x23ffc3 else 0xf32619,1.41,.59)
    lamp(V(.46,1.737,-2.37),0xffbf61,4.81,1.15)
    lamp(V(-1.204,.09,-3.998),0xff8133,3.751,1.07)
    lamp(V(1.55,.05,-4.22),0xff9c39,2.61,.982)
    exposure=.578+.083*enter;vignette=.682;contrast=1.036;bloom=.197;air=.021;haze=rgb(0x503732,.34)
    bank();lockwork();strongroom()
    drift(194,453,V(-2.19,-2.08,-5.671),V(1.842,1.867,-.89),0xffb12e,.621,.012,.678)
}
