import kotlin.math.*

private fun Stage.winter() {
    val u=16.3*t
    // The horizon and stars are sufficiently far away to remain fixed in the shot.
    deep=rgb(0x152743,.73)
    unlitShadow {
        for(i in 0 until 132) {
            val y=i*.21-6.0
            plate(V(.0,y,-39.0),X*50.0,Y*.11,lit(tint(0xb7e2fa,0x1f2859,sm(-2.0,18.0,y)),.48))
        }
        for(i in 0 until 150){
            val p=V(lerp(-24.0,31.0,rr(i+71)),lerp(.7,15.8,rr(i*7)),-36.0)
            glow(p,.047+.068*rr(618+i),0xffffff,.38+.42*sin(i+3.8*t),1)
        }
        val moon=V(9.35-2.71*t,7.81,-34.0)
        disk(moon,1.48,lit(0xffefd7,2.56),80)
        glow(moon+Z*.03,4.32,0xe3f4ff,.43)
        for(layer in 0..2) {
            val z=-27+5.8*layer
            val peaks=intArrayOf(0x779bb9,0x466693,0x29416a)
            val shade=intArrayOf(0xc1d8e7,0x8ebfe4,0x75a1cb)
            for(i in 0..198){
                fun p(j:Int):V {
                    val x=-25.0+j*.28
                    val y=.53+1.67*abs(sin(.32*x+layer))+.74*noise(x,1.6+layer)+2.6*abs(sin(.151*x+3*layer))+.48*rr(j+layer*911)+1.28*noise(.7*x,layer.toDouble())-layer*1.34
                    return V(x-u*(.05+.085*layer),y,z)
                }
                val a=p(i);val b=p(i+1)
                val h=if(layer==2).26 else 1.12
                val c=a+V(-.32,-h*(.63+.56*rr(i-1)),.02)
                val d=b+V(-.32,-h*(.63+.56*rr(i)),.02)
                face(a,b,d,c,lit(randTint(shade[layer],i,.11),.69))
                face(c,d,d-Y*12.0,c-Y*12.0,lit(randTint(peaks[layer],i,.08),.64))
            }
        }
        val roof=flat(0x253142)
        for(i in 0..43){
            val p=V(-16+rr(i+21)*32-.44*u,-.79+.55*rr(i+792),-13+rr(i+719)*3)
            val r=.22+.36*rr(i*31)
            box(p,r*1.67,r*1.36,r,roof)
            for(j in -1..1 step 2){
                val q=p.off(.41*r*j,r*.907)
                pose(q,rz=-.57*j){box(O,r*1.14,r*.18,1.26*r,lit(0xb4d5f8,.61))}
                val w=p.off(.38*r*j,.29*r,r*.515)
                plate(w,X*(.13*r),Y*(.17*r),lit(0xffb14e,3.48))
                glow(w+Z*.1,r*.75,0xff8822,.39)
            }
        }
        for(layer in 0..1)for(i in 0..36){
            val x=-9+i*.95+.64*rr(i+5*layer)-u*(if(layer==0).56 else 1.0)
            if(abs(x)>11.0)continue
            val height=.86+rr(i+41*layer)*if(layer==0)2.69 else 3.12
            val p=V(x,-1.78+rr(i+18)*.33,-9.1+layer*4.1+rr(i)*1.12)
            val m=if(layer==0)lit(0x1c3760,.6) else lit(0x101c34,.42)
            val snow=if(layer==0)lit(0x93b6d4,.8) else lit(0x648ab2,.62)
            rod(p,p+Y*(height*.63),.055,black,6)
            val count=if(layer==0)9 else 12
            for(j in 0 until count){
                val frac=j.toDouble()/count
                val base=p+Y*(height*(.10+.80*frac))
                val w=(.196-.169*frac)*height
                val rise=.21*height*(1-.28*frac)
                val top=base+Y*rise
                for(k in 0 until 10){
                    val a=TAU*(k+.41*j)/10
                    val dir=V(cos(a),.0,sin(a))
                    val b=top+dir*(w*.16)-Y*(rise*.13)
                    val tip=base+dir*(w*(.61+.47*rr(i*1733+k*31+j*19)))+Y*(height*(.069*rr(i*155+k*9+j*22)-.024))
                    val ortho=V(-dir.z,.0,dir.x)
                    val c=at(tip,b,.146)
                    val d=at(tip,b,.78)
                    face(tip-ortho*(w*.28),tip+ortho*(w*.28),b,top,m)
                    face(c-ortho*(w*.34)+Y*.024,c+ortho*(w*.34)+Y*.024,d+ortho*(w*.17)+Y*.039,d-ortho*(w*.17)+Y*.039,snow)
                }
            }
        }
        plate(V(.0,-1.02,-9.9),X*32.0,Z*6.4,lit(0x93b0da,.57))
        for(i in 0..483) {
            val s=i*197+39
            val p=V(lerp(-5.7,5.7,fract(rr(s)-t*(1.11+1.17*rr(s+3)))),lerp(-1.83,4.63,fract(rr(s+5)-t*(.82+.52*rr(s+17)))),-.35-5.79*rr(s+12))
            glow(p,.012+.016*rr(s+6),0xcbdafe,.67,1)
        }
    }
}
private fun Stage.crossingTrain(x:Double){
    val cream=Mat(0xeec697,.37,4,.27,.14,steel)
    val paint=Mat(0xa02426,.44,5,.28,.09,steel)
    val shell=Mat(0x151e31,.44,5,.19,.1)
    unlitShadow {
        pose(V(x,-.44,-2.74)) {
            for(j in 0..1) {
                pose(V(4.48+j*9.11,.0,.0)) {
                    box(O,8.9,4.06,1.17,paint,.18)
                    box(Y*1.1,8.81,1.64,1.25,cream,.09)
                    box(Y*2.02,8.97,.38,1.43,shell,.17)
                    box(V(.0,1.854,.63),8.76,.088,.059,bronze)
                    box(V(.0,.243,.617),8.86,.071,.074,cream)
                    box(V(.0,.083,.61),8.90,.036,.048,bronze)
                    for(i in 0..6){
                        val q=V(-3.73+1.245*i,1.082,.682)
                        box(q,1.08,1.14,.11,shell,.048)
                        box(q+Z*.061,.974,1.05,.017,lit(if(i%4==1)0x315077 else 0xffba69,if(i%4==1).40 else 1.49))
                        if(i%4!=1){
                            val b=q+Z*.098
                            for(s in -1..1 step 2)box(b+X*(s*.36),.15,1.04,.079,lit(0xb87339,.68))
                            glow(q+Z*.23,1.14,0xff9426,.15)
                            box(b-Y*.39,.81,.29,.095,shell,.04)
                            box(b+Y*.40,.83,.23,.075,lit(0x976137,.59))
                            val table=b+V(.09,-.28,.056)
                            rod(table,table+Y*.16,.021,bronze,8)
                            rod(table+Y*.15,table+Y*.26,.095,lit(0xfff1ae,2.2),12,.051)
                            box(b+V(-.315,-.203,.071),.139,.514,.095,shell,.042)
                        }
                        box(q.off(.0,.21,.13),1.08,.041,.058,shell)
                    }
                    for(s in -1..1 step 2) {
                        val p=V(4.29*s,.013,.78)
                        ball(p,.094,lit(0xff6231,3.0))
                        glow(p+Z*.1,.41,0xff5514,.46)
                    }
                }
            }
        }
    }
}
private fun Stage.booth() {
    val wood=Mat(0x7f3423,.29,5,.11,.0,walnut,.64)
    val leather=Mat(0x25605e,.34,5,.11,.0,linen,.78)
    val fabric=Mat(0xa42c32,.13,4,.03,.0,linen,.51)
    val detail=Mat(0xe3ac57,.28,6,.24,.0,steel)
    val left=-2.39;val right=2.39;val bottom=-.36;val top=2.03
    for(y in doubleArrayOf(bottom,top)){
        val s=if(y==top)1 else -1
        box(V(.0,y+s*.96,.0),9.81,1.91,.58,wood)
        box(V(.0,y,.14),5.11,.169,.49,ebony,.033)
        box(V(.0,y,.393),4.98,.067,.055,detail,.014)
        box(V(.0,y+s*.18,.37),5.37,.13,.13,wood,.034)
        rod(V(-3.9,y+s*.27,.34),V(3.9,y+s*.27,.34),.024,gold,12)
        box(V(.0,y,.0),4.9,.049,.49,iron)
    }
    for(j in -1..1 step 2) {
        val x=if(j<0)left else right;val s=j.toDouble()
        box(V(x+s*1.32,.0,.0),2.64,6.0,.62,wood)
        box(V(x,.83,.0),.18,2.42,.67,ebony,.038)
        box(V(x,.83,.327),.076,2.44,.059,detail,.014)
        for(i in 0 until 14) {
            val z=.11+.259*i
            box(V(s*2.74,-.41,z),.35,2.44,.36,leather,.10)
            box(V(s*2.603,.62,z),.17,.11,.23,leather,.05)
            if(i%2==0)ball(V(s*2.553,.295,z),.046,bronze,9)
        }
        box(V(s*2.74,-.35,1.86),.38,2.35,3.56,leather,.072)
        for(row in 0..3)for(col in 0..8) {
            val q=V(s*2.524,.486-.39*row,.54+.391*col+.193*(row%2))
            ball(q,.028,bronze,8)
            for(side in -1..1 step 2){
                val next=q.off(.0,-.39,.195*side)
                rod(q,next,.013,Mat(0x38706b,.18,5,.16),6)
            }
        }
        rod(V(s*2.64,.703,.04),V(s*2.64,.703,3.57),.104,wood,19)
        rod(V(s*2.60,.772,.04),V(s*2.60,.772,3.57),.029,detail,14)
        box(V(s*2.34,-1.54,1.39),1.24,.36,2.88,leather,.14)
        for(i in 0..8){
            val x=s*(2.08+.09*i)
            rim(V(x,2.269,.68),.084,.016,bronze,18,X)
        }
        fun curtain(u:Double,v:Double):V {
            val pinch=sm(.0,.71,v)*sm(1.05,.67,v)
            val x=1.73+1.12*u+(.42+.12*sin(PI*u))*(pinch-.17*v)+.036*sin(5*t)*v
            val depth=.71+(.095+.042*v)*cos(12*PI*u+1.21*v)-.19*pinch
            val y=2.24-2.79*v+.036*sin(6*PI*u)*v
            return V(s*x,y,depth)
        }
        grid(54,22,fabric){u,v->
            val dx=curtain(u+.002,v)-curtain(u,v);val dy=curtain(u,v+.002)-curtain(u,v)
            point(curtain(u,v),(dx cross dy).unit(),u*3,v*3)
        }
        for(k in 0..1){
            path(34,.014,detail,7){v->curtain(.013+k*.038,v)+Z*.016}
            path(42,.019,detail,7){u->curtain(u,.662+k*.041)+Z*.13}
        }
        val cord=curtain(.10,.69)+Z*.14
        rod(cord,cord-Y*.23,.022,bronze,8)
        rod(cord-Y*.20,cord-Y*.42,.033,detail,13,.089)
    }
    rod(V(-3.2,2.27,.68),V(3.2,2.27,.68),.046,gold,22)
    box(V(.0,-.454,.59),5.36,.11,.63,wood,.045)
    for(i in 0..3)rod(V(-2.38,-.91+i*.092,.32),V(2.38,-.91+i*.092,.32),.029,ebony,9)
    for(i in -1..1 step 2) {
        val p=V(1.43*i,1.92,.071)
        box(p,.23,.11,.17,bronze,.018)
        rod(p,p-Y*.188,.036,bronze,11)
    }
    box(V(.0,1.952,.017),4.72,.049,.118,gold,.011)
}
fun Stage.railway() {
    val u=sm(.0,1.0,t)
    val sway=.011*sin(21*t)+.005*sin(71*t)
    val train=18.0-49*t
    val warm=pulse(.255,.848,t,.082)
    lens(V(-1.03+.91*u,.697+sway,5.33-.24*u),V(-.04,.296+.018*sin(15*t),.197),42.6,.012*sin(13*t)-.013,.295,4.09)
    light(V(3.76,6.29,-4.0),V(.0,.0,.42),9.6,rgb(0xa9ceff,1.53),rgb(0xa4cbf4,.31),rgb(0xffb974,.13))
    lamp(V(-1.105,.28,1.18),0xffad42,1.42,.54)
    lamp(V(1.31,1.72,2.15),0xffa345,1.37,.74)
    lamp(V(.21,-.35,2.75),0xff8641,.39,.73)
    if(warm>.001)lamp(V(.44*sin(33*t),1.83,-.58),0xff9823,warm*(3.40+.94*sin(t*41)),.94)
    exposure=.77;vignette=.73;contrast=1.046;bloom=.19
    haze=rgb(0x476ba0,.48);fogStart=5.25;fogEnd=23.0;air=.021
    winter()
    crossingTrain(train)
    booth()
    val cloth=Mat(0xffebce,.095,3,.0,.0,linen)
    val y=-.62
    box(V(.0,y-.12,1.43),3.42,.197,1.83,oak,.077)
    box(V(.0,y-.02,1.43),3.34,.031,1.77,cloth,.012)
    for(i in 0..2)box(V(-.187+.69*i,y-.002,1.43),.024,.005,1.744,bronze)
    tableLamp(V(-1.204,y,.973),.344)
    pose(V(-.154,y,1.224),ry=.21,rz=.009*sin(28*t)) {teaPot(O,.516)}
    val cup=V(.796,y,1.691)
    teaCup(cup,.266)
    steam(cup+Y*.30,.91,.108,39,.052,wind=-.18+.13*sin(13*t))
    steam(V(.638,.052,1.058),.69,.063,3,.022,wind=-.19)
    pose(V(-.81,y+.036,1.884),ry=.342) {
        box(O,.724,.080,.474,ivory,.01)
        for(j in 0..1)box(Y*(j*.081-.041),.761,.019,.49,velvet,.008)
        rod(V(-.369,.0,-.222),V(-.369,.0,.222),.054,velvet,12)
        for(j in 0..2)rim(Y*.054,.119-.011*j,.004,gold,29,Y,6)
    }
    rod(V(.672,y+.034,2.124),V(1.232,y+.042,2.007),.024,silver,11)
    egg(V(1.24,y+.053,1.991),.13,.034,.086,silver,19)
    saucer(V(1.337,y,1.005),.367,china,cobalt)
    pose(V(1.34,y+.114,1.024),ry=-.31) {
        for(i in -5..5){
            val u=i/5.0
            val p=V(.313*u,.014*(1-u*u),.141*u*u)
            pose(p,ry=-u*.9,rz=-.09*u) {
                val c=Mat(tint(0xf4912c,0xb54c19,abs(u)*.69),.3,4,.0,.0,rust)
                egg(O,.085-.037*abs(u),.112-.082*abs(u),.158-.103*abs(u),c,12)
            }
        }
    }
    for(i in 0..34) {
        val p=V(lerp(-2.19,2.18,rr(i+57)),1.95-.26*rr(i+33),.017)
        glow(p,.015+.024*rr(i),0xeaf8ff,.24,2)
    }
}
