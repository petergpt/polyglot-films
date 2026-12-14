import kotlin.math.*

private val soot by lazy {Mat(0x262134,.44,4,.53,.0,rust,1.691)}
private val alchemist by lazy {metal(0xf5b768,5,etched)}
private val electrum by lazy {metal(0xffda85,6,steel)}
private val tinctures=intArrayOf(0x14620e,0x4b2eb9,0x21385a,0xc22247,0xe38920,0x156d78,0x452a42)
private fun Stage.vial(p:V,r:Double,h:Double,id:Int,polish:Boolean=false) {
    val c=tinctures[abs(id)%tinctures.size]
    val m=Mat(c,.753,6,.114,.052+.215*rr(id),marble,.904)
    val a=r*(.237+.248*rr(id+827))
    val neck=.701+.142*rr(id+82)
    val kind=abs(id)%3
    if(kind==0)lathe(p,Y,m,16,.01,.0,.02,r*.736,h*.108,r,h*.465,r,h*.526,r*.932,h*.617,a,h*.923,a)
    if(kind==1)lathe(p,Y,m,18,.01,.0,.012,r*.636,h*.117,r*.866,h*.269,r,h*.383,r*.919,h*.48,r*.673,h*.537,a,h*.926,a)
    if(kind==2)lathe(p,Y,m,16,.011,.0,.012,r*.912,h*.064,r,neck*h,r*.796,(neck+.041)*h,a,h*.929,a)
    rim(p+Y*(h*.898),a*1.021,a*.19,alchemist,16,Y,6)
    rod(p+Y*(h*.881),p+Y*h,a*.903,oak,8,a*1.111)
    rim(p+Y*(h*.119),r*.913,r*.033,alchemist,18,Y,6)
    if(polish){
        for(s in intArrayOf(-1,1)) {
            val q=p+Y*(h*.632)+X*(a*.832*s)
            wire(q,q+Y*(.166*h),q+Y*(.178*h),q+Y*(.248*h),.012,ivory,11,6,.006)
        }
        rim(p+Y*(h*.28),r*.981,r*.037,alchemist,19,Y,7)
        rim(p+Y*(h*.267)+Z*r,r*.343,r*.043,electrum,18)
        disk(p+Y*(h*.267)+Z*r,r*.296,ivory,16)
        val q=p+Y*(h*.267)+Z*(r+.002)
        for(i in 0..2)rod(q+Y.rz(i*TAU/3)*(r*.231),q+Y.rz((i+1)*TAU/3)*(r*.231),.011,soot,7)
    }
}

private fun Stage.spiritsRoom() {
    val inky=Mat(0x311c43,.18,4,.14,.0,walnut)
    val n=V(.0,2.04,-3.248)
    box(n,17.34,8.61,.331,inky)
    val m=n+Z*.207
    disk(m,1.972,lit(0x303671,.413),80)
    for(i in 0 until 173) {
        val a=TAU*rr(i*21)
        val p=m+X.rz(a)*(1.938*sqrt(rr(i+132)))+Z*.008
        glow(p,.018+.033*sq(rr(i+1329)),0xd1fcff,.518+.446*sin(t*9+81*rr(i)),5)
    }
    rim(m,1.863,.086,alchemist,77)
    rim(m,1.676,.022,electrum,74)
    rim(m,1.949,.133,ebony,74)
    pose(m+Z*.088,rz=-t*.161) {
        rim(O,1.51,.029,alchemist,71)
        rim(O,1.29,.019,alchemist,66)
        for(i in 0..11) {
            val d=Y.rz(i*TAU/12)
            val q=d*1.447
            rod(q,d*1.773,.022,alchemist,7)
            ball(q,.063,electrum,10)
            rim(d*.856,.61,.013,alchemist,38)
        }
    }
    for(s in intArrayOf(-1,1)){
        val x=s.toDouble()
        for(i in 0..1) {
            val p=V(x*(2.507+i*2.385),.0,-2.493)
            for(k in 0..4){
                val q=p+Y*(k*.937-.31)
                box(q,2.486,.111,.772,ebony,.042)
                box(q+Z*.381,2.486,.031,.022,alchemist)
                for(j in 0..5){
                    val id=143+j+13*k+53*i+119*s
                    val b=q+Y*.052+X*((j-2.5)*.376)+Z*(rr(id*719)*.139)
                    vial(b,.119+.054*rr(id+74),.342+.481*rr(id*221),id)
                }
            }
            box(p+Y*1.37+X*(1.169*x),.173,5.221,.806,oak,.036)
        }
        val b=V(x*1.369,.0,-1.991)
        rod(b,b+Y*4.33,.057,bronze,12)
        for(i in 0..3)rim(b+Y*(.119+.847*i),.067,.023,alchemist,18,Y)
        val q=V(2.329*x,2.327+.059*sin(7*t+x),-1.438)
        lantern(q,.161,.462,0xff871c,.934,alchemist)
        lamp(q,0xff871c,1.697,.613)
        path(39,.017,bronze,7){u->q+Y*(.316+1.7*u)+V(.032*sin(32*u),.0,.032*cos(32*u))}
        val base=V(1.754*x,.0,-1.691)
        pipe(base,base+Y*1.889,.036,copper,4,electrum)
        rim(base+Y*1.199,.266,.016,alchemist,32,Y)
        path(144,.028,copper,8){u->
            val a=u*TAU*5.72
            val r=.247+.034*cos(TAU*u)
            base+V(cos(a)*r,.584+1.174*u,r*sin(a))
        }
        val top=base+Y*1.893
        val tip=V(x*1.057,1.784,-1.266)
        wire(top,top+Y*.486,tip+X*(x*.264)+Y*.251,tip,.043,copper,24,11)
        val nozzle=V(x*.113,.091,-.099).unit()
        rod(tip-nozzle*.031,tip+nozzle*.134,.068,alchemist,13,.057)
        rim(tip,.068,.012,electrum,17,nozzle)
        val begin=sat((t-.103-.017*x)*12.13)
        if(begin<.999) {
            val end=V(x*.289,1.041,.054)
            val m=lit(0xff8311,2.43)
            path(26,.043*(1-.797*begin),m,9,.014){v->
                val u=lerp(begin,1.0,v)
                at(tip,end,u)+V(.012*sin(57*t+18*u),.622*u*(1-u),.012*cos(49*t+14*u))
            }
            for(k in 0..17) {
                val u=fract(t*9.144+rr(k+71))
                if(u<begin)continue
                val q=at(tip,end,u)+Y*(.622*u*(1-u))+X*(.028*cos(74*t+14*u))
                glow(q,.044,0xffdf7e,1.341,5)
            }
            glow(end+Y*.041,.429,0xff8727,.851)
        }
        vial(base,.223,.613,9+s,true)
        val front=V(x*1.751,.0,-.464)
        vial(front,.204,.751,4-s,true)
        for(j in 0..2){
            val q=front+Z*(.623+.289*j)+X*(x*(.216-.299*j))
            vial(q,.116+j*.023,.584+.107*sin(j*13.0+x),j+2*s,true)
        }
    }
    box(-Y*.129,12.012,.258,4.099,oak,.024)
    for(j in 0..6) {
        val a=V(.0,-.024,j*.534-1.464)
        box(a,9.5,.062,.531,if(j%2==0)ebony else inky,.008)
    }
    for(i in 0..1) {
        val p=V((-1+2*i)*1.923,.364,.937)
        rod(p,p-Y*.336,.078,ivory,19)
        rod(p,p+Y*.04,.013,soot,6)
        val q=p+Y*.089
        egg(q,.034,.078,.032,lit(0xffd36f,3.329),11)
        glow(q,.386,0xff8718,.843+.134*sin(t*75+11*i))
        rod(p-Y*.307,p-Y*.354,.13,bronze,19)
    }
}

private val brew by lazy {Mat(0x0ae9d6,.637,5,.237,.762,marble,1.292,false)}
private fun Stage.cauldron(burst:Double) {
    val c=Y*.021
    lathe(c,Y,soot,60,.124,.0,.116,.386,.181,.584,.326,.762,.572,.864,.686,.839,.821,.777,.909,.713,1.036,.781,1.034,.733,.977,.691,.32,.641,.258,.0)
    for(i in 0..2) {
        val a=i*TAU/3+.683
        val v=X.ry(a)
        rod(c+v*.625,c+v*.567+Y*.31,.061,alchemist,12,.142)
        egg(c+v*.621,.112,.052,.109,electrum,14)
        rim(c+Y*(.827+.102*i),if(i==1).724 else .783,.023+i*.011,alchemist,64,Y)
    }
    rim(c+Y*.423,.824,.023,alchemist,67,Y)
    for(i in 0 until 40) {
        val a=i*TAU/40
        pose(c,ry=a) {
            val p=Z*.858+Y*.61
            if(i%2==0){
                rim(p,.111,.012,alchemist,14)
                for(j in 0..2)bar(p+Y.rz(j*TAU/3)*.094,p+Y.rz((j+1)*TAU/3)*.094,.014,.012,electrum)
                ball(p,.032,lit(0x77f8ee,.862+1.387*burst),8)
            }else{
                rod(p-Y*.181-Z*.027,p+Y*.041,.023,bronze,6,.005)
                ball(p+Y*.121-Z*.041,.035,alchemist,7)
            }
        }
    }
    for(s in intArrayOf(-1,1)){
        val p=V(s*.806,.691,.0)
        rod(p-X*.08,p+X*.08,.131,alchemist,13)
        rim(p+X*(s*.214),.163,.042,electrum,27)
    }
    val base=c+Y*1.011
    fun water(a:Double,r:Double):V {
        val x=r*cos(a);val z=r*sin(a)
        val h=.021*sin(41*t+x*19+z*27)+.016*cos(63*t+x*31-z*9)+.027*sin(36*r-t*71)
        val b=burst*.312*(.921+.196*cos(7*a-25*t))*exp(-sq((r-.419)*6.67))
        return base+V(x,h*.84+b,z)
    }
    grid(64,21,brew){u,v->
        val a=u*TAU;val r=v*.748;val q=water(a,r)
        val n=((water(a+.009,r)-q) cross (water(a,r+.007)-q)).unit()
        point(q,n,q.x+t*.146,q.z)
    }
    glow(base+Y*.023,1.293,0x35ffe2,.229+burst*.796)
    lamp(base+Y*.066,0x35eada,1.171+burst*1.7,.779)
    for(i in 0..116){
        val u=fract(rr(i+541)+t*(2.04+4.129*rr(i+831)))
        val a=i*2.391-t*2.66
        val r=.213+.452*rr(i+323)
        val p=water(a,r)+V(.072*u*u,.16*u+(.209+burst)*u*u,.0)
        val h=.014+.048*rr(i+461)
        if(u<.226)egg(p-Y*.024,h,.051,h,brew,8)
        glow(p,h*(1.0-u*.51),0x8effff,1.737*(1-u),2)
    }
    for(i in 0..83){
        val u=(t-.251-rr(i+271)*.141)*3.743
        if(u<.0||u>1.0)continue
        val a=i*2.399
        val q=base+X.ry(a)*(.363+u*(.318+.522*rr(i+721)))+Y*(u*(4.17+1.531*rr(i+653)-5.997*u))
        val r=.014+.028*rr(i+269)
        egg(q,r,r*(1.123+abs(2*u-1)),r,brew,9)
        glow(q,r*3.15,0x42ffc9,.319)
    }
    for(i in 0..84) {
        val u=fract(rr(i+891)+t*.871)
        val a=i*2.387+u*2.11
        val q=base+X.ry(a)*(.412+.219*rr(i+903))+Y*(u*.978)
        glow(q,.112+.443*u,0x63ffef,.912,4,(1-u)*.147)
    }
}

// The hatchling bends around a single spine. Wing fingers share a moving
// wrist, but each finger lags behind the one before it on the downstroke.
private val scales by lazy {Texture(256){x,y,i->
    val u=fract(x*8+floor(y*8)*.5)-.5
    val v=fract(y*8)-.5
    val k=v-.333*sq(u*2)
    .843+.172*noise(8*x,8*y,41,8)+.119*rr(i)-.343*sm(.164,.073,abs(k+.151))
}}
private val carmine by lazy {Mat(0xbb242e,.472,5,.179,.03,scales,1.139)}
private val scaleGold by lazy {Mat(0xf9842a,.339,5,.139,.047,scales,1.051)}
private val blood by lazy {Mat(0x6a1019,.314,5,.163,.08,scales,1.317)}
private val roseWing by lazy {Mat(0xe94921,.289,5,.121,.13,linen,.917,false)}
private val horn by lazy {Mat(0xffc77c,.516,6,.188,.0,etched,2.239)}
private val dragonEye=Mat(0xfdd65c,.717,5,.139,.806)
private val pupil=Mat(0x100211,.527,7,.068)
private fun Stage.dragonWing(p:V,opened:Double,phase:Double){
    val shoulder=p
    val elbow=p+V(.211+.332*opened,.147+.153*opened+.112*sin(phase),-.217-.238*opened)*opened
    val wrist=elbow+V(.514,.829+.286*sin(phase-.391),.096+.274*cos(phase-.526))*opened
    val span=opened*.951
    if(opened<.003)return
    rod(shoulder,elbow,.081*span,carmine,12,.057*span)
    egg(elbow,.076*span,.072*span,.063*span,carmine,12)
    rod(elbow,wrist,.072*span,carmine,11,.051*span)
    ball(wrist,.062*span,scaleGold,12)
    wire(wrist,wrist+V(.096,.094,.0)*span,wrist+V(.084,.143,.06)*span,wrist+V(.032,.209,.21)*span,.036*span,horn,10,8,.003)
    fun bone(i:Int,u:Double):V {
        val a=i*.2
        val v=phase-.527-a*.671
        val end=when(i){
            0->V(1.327,.157,.219)
            1->V(1.259,-.442,.314)
            2->V(.974,-.883,.137)
            3->V(.517,-1.204,-.096)
            4->V(-.031,-1.416,-.293)
            else-> V(-.737,-1.419,.02)
        }
        val tip=wrist+(end+V(-.152*abs(sin(v)),.221*sin(v),.652*cos(v))*(1.0-.563*a))*span
        val e=if(i==5)at(tip,shoulder+V(.054,-.373,-.043),.863) else tip
        val b=at(wrist,e,.514)+V(.068*(1.0-a),.213,-.107)*span
        return arc(wrist,b,e,u)
    }
    fun web(j:Int,u:Double,v:Double):V {
        val m=sin(PI*v)
        val q=u*(1-.169*u*u*m)
        return at(bone(j,q),bone(j+1,q),v)+V(.011,.021,.107+.041*cos(phase-u*3))*span*(sin(PI*u)*m)
    }
    grid(13,5,blood){u,a->
        val q=bone(5,u)
        val b=if(u<.634)at(wrist,elbow,u/.634) else at(elbow,shoulder,(u-.634)/.366)
        point(at(q,b,a)+Z*(.048*sin(PI*a)),Z,u,a)
    }
    for(i in 0..5) {
        if(i<5) {
            grid(11,9,roseWing){u,v->
                val q=web(i,u,v)
                val n=((web(i,u+.003,v)-q) cross (web(i,u,v+.003)-q)).unit()
                point(q,n,u,v)
            }
            path(19,.012*span,scaleGold,7){v->web(i,1.0,v)}
            for(j in 1..2) {
                path(10,.005*span,blood,6,.003){u->web(i,u,j/3.0)+Z*.004}
            }
        }
        path(12,.036*span,carmine,8,.011*span){u->bone(i,u)}
        val tip=bone(i,1.0)
        rod(tip,tip+(tip-bone(i,.91))*.774,.016*span,horn,7,.002)
    }
}
private fun Stage.hatchlingFace(jaw:Double,fire:Double) {
    egg(V(.0,.0,-.066),.317,.294,.319,carmine,29,17)
    egg(V(.0,-.037,.198),.216,.148,.314,carmine,21)
    egg(V(.0,-.064,.414),.226,.117,.143,scaleGold,21)
    val pivot=V(.0,-.14,.0)
    pose(pivot,rx=.147+.443*jaw) {
        egg(V(.0,-.027,.233),.19,.063,.31,blood,21)
        egg(V(.0,-.066,.232),.198,.071,.297,scaleGold,22)
        egg(V(.0,.019,.301),.116,.031,.198,Mat(0xfc4a45,.328,6,.157),14)
        for(s in intArrayOf(-1,1))for(i in 0..3){
            val p=V(s*(.161-.017*i),.009,.202+.081*i)
            rod(p,p+Y*(.051+.014*rr(i+89)),.021,horn,8,.002)
        }
    }
    for(i in 0..3) {
        val q=V(.0,.194+.078*sin(i*.797),.136-.142*i)
        wire(q,q+V(.0,.063,-.041),q+V(.0,.122,-.093),q+V(.0,.143,-.197),.054,scaleGold,9,8,.002)
    }
    for(sign in intArrayOf(-1,1)){
        val s=sign.toDouble()
        axes(O,X*s,Y,Z) {
            egg(V(.211,-.049,.087),.142,.164,.176,carmine,19)
            val cheek=V(.273,-.046,.117)
            wire(cheek,cheek+V(.126,-.012,.0),cheek+V(.132,.059,-.163),cheek+V(.241,.189,-.312),.091,scaleGold,13,10,.002)
            for(i in 0..2) {
                val q=V(.278,-.046+.072*i,-.007)
                val a=q+V(.229,.07+.137*i,-.379)
                val b=q+V(.021,.104,-.413)
                face(q,a,b,q+Y*.073,roseWing)
                wire(q,at(q,a,.37)+Y*.046,at(q,a,.71)+Y*.053,a,.057,carmine,12,8,.004)
            }
            val hornBase=V(.168,.202,-.112)
            path(21,.089,horn,11,.003){u->hornBase+V(.136*u+.031*sin(8*u),.38*u,-.431*u*u-.137*u)}
            for(j in 0..4) {
                val a=j*.135
                val q=hornBase+V(.136*a+.031*sin(8*a),.38*a,-.431*a*a-.137*a)
                rim(q,.089*(1-a),.011,if(j%2==0)scaleGold else blood,14,V(.146,.378,-.862*a-.137).unit())
            }
            val p=V(.203,.069,.199)
            pose(p,ry=.681,rz=.193) {
                egg(O,.117,.109,.068,blood,19)
                val k=1.0-.898*exp(-sq((t-.673)*63))
                egg(Z*.042,.094,.086*k,.057,dragonEye,20)
                egg(Z*.095,.028,.079*k,.016,pupil,15)
                egg(Z*.106+X*.019+Y*(.026*k),.013,.019*k,.009,lit(0xffffff,2.82),10)
                wire(V(-.129,.056,.0),V(.007,.111,.091),V(.161,.127,.047),V(.227,.161,-.104),.04,carmine,15,9,.004)
            }
            val nostril=V(.111,.017,.476)
            egg(nostril,.046,.029,.041,blood,14)
            egg(nostril+Y*.013+Z*.017,.028,.019,.031,pupil,13)
            for(j in 0..3){
                val q=V(.161-.004*j,-.142,.244+j*.071)
                rod(q,q-Y*(.074+.026*rr(j+11)),.024,horn,8,.002)
            }
            val root=V(.166,-.093,.489)
            path(26,.009,horn,7,.002){u->
                root+V(.471*u,.021*sin(5.131*u)-.119*u+.069*u*cos(21*t+4*u),.122*sin(2.16*u)-.693*u*u)
            }
        }
    }
    if(fire>.001) {
        val base=V(.0,-.247,.496)
        val e=base+V(.0,-.044,1.514)*fire
        lamp(base+Z*.24,0xff7021,1.741*fire,.556)
        glow(base+Z*.174,.636,0xff7c17,.884*fire)
        for(i in 0..54){
            val u=fract(rr(i*443)+t*5.104)
            val q=at(base,e,u)+V(.136*sin(i*1.631+u*4.12)*u,.149*u*sin(9*u+i)+.341*u*u,.0)
            val r=(.076+.146*u)*(.41+.731*rr(i+93))*fire
            glow(q,r,if(i%2==0)0xff5d0d else 0xff9914,1.53*(1-u))
            glow(q,r*.423,0xffd864,2.167*(1-u),5)
        }
        for(i in 0 until 112) {
            val u=fract(rr(i+1289)+t*3.169)
            val q=base+V(.477*u*cos(i*2.391),.433*u*sin(i*2.391)+.416*u*u,(1.163+1.436*rr(i+287))*u)*fire
            glow(q,.013+.013*rr(i*49),0xffc55f,2.735*fire*(1-u),5)
        }
    }
}
private fun Stage.hatchling(rise:Double) {
    if(rise<.001)return
    val flap=43*t+.815
    val wing=sm(.387,.686,t)
    val breath=pulse(.725,.979,t,.061)
    val reach=sm(.327,.556,t)
    val y=.192+2.046*rise+.046*sin(24*t)+.057*wing*sin(flap-.33)
    val aim=sm(.589,.807,t)
    val twist=-.519*aim+.231*sin(t*7.141)
    val x=.181*sin(15*t)*rise-.144*aim
    val z=.041+.139*rise+.079*sin(13.56*t)
    fun spine(u:Double):V {
        val a=V(.0,.557,-.118)
        val b=V(.137*sin(12*t),.998,.173)
        val c=V(x-.178*sin(14.443*t),y-.447,-.336)
        return curve(a,b,c,V(x,y,z),u)
    }
    fun neck(u:Double,a:Double):V {
        val v=spine(u)
        val n=(spine(u+.001)-spine(u-.001)).unit()
        val left=(n cross Z).unit()
        val forward=(left cross n).unit()
        val radius=.148+.134*exp(-sq((u-.417)*4.164))+.048*sm(.792,.978,u)
        return v+(left*sin(a)+forward*cos(a))*radius
    }
    fun vert(u:Double,a:Double):Vertex {
        val q=neck(u,a)
        val n=((neck(u+.003,a)-q) cross (neck(u,a+.003)-q)).unit()
        return point(q,n,u*1.697,a*.234)
    }
    if(y>.913){
        grid(23,23,carmine){u,a->vert(u,.853+a*(TAU-1.706))}
        for(i in 0..17){
            val a=i/18.0
            grid(1,9,if(i%2==0)scaleGold else horn){u,b->vert(a+u/18.0,-.853+1.706*b)}
            path(9,.017,scaleGold,7){b->neck(a,-.853+1.706*b)}
            val q=neck(a,PI)
            val size=.149+.071*rr(i+133)
            wire(q,q-Z*.05,q+Y*.036-Z*.15,q+Y*.076-Z*size,.052,scaleGold,9,7,.003)
        }
        for(s in intArrayOf(-1,1)){
            val anchor=neck(.57,s*1.643)
            val v=V(anchor.x*s,anchor.y,anchor.z)
            axes(O,X*s.toDouble(),Y,Z){
                dragonWing(v,wing,flap)
                val a=v+Y*.061
                val b=at(v,V(.579+.049*sin(flap-.741),1.348+.034*sin(flap-.111),.126),reach)
                val c=at(v,V(.51,1.13+.127*sin(PI*reach),.527),reach)
                if(reach>.011){
                    rod(a,b,.104*reach,carmine,11,.087*reach)
                    wire(b,b+X*.096,b+X*.115+Y*.061,b+X*.123+Y*.136-Z*.041,.039*reach,scaleGold,11,7,.002)
                    ball(b,.094*reach,carmine,12)
                    rod(b,c,.089*reach,carmine,11,.064*reach)
                    egg(c,.103*reach,.063*reach,.089*reach,carmine,14)
                    for(j in -1..1) {
                        val k=c+X*(.063*j*reach)
                        val q=k+V(.031*j,-.062,.1)*reach
                        wire(k,k+Y*.041,q+Y*.049,q,.039*reach,scaleGold,11,7,.021)
                        wire(q,q+Z*.031,q-Y*.046+Z*.048,q-Y*.086,.022*reach,horn,8,7,.001)
                    }
                }
            }
        }
    }
    val yaw=twist+.07*sin(27*t)
    val dip=.42*sm(.53,.287,t)-.107*breath+.034*cos(26*t)
    pose(spine(1.0),rx=dip,ry=yaw,rz=.161*cos(t*12.221)){
        hatchlingFace(breath+.051*abs(sin(17.321*t)),breath)
    }
}
fun Stage.alchemy() {
    val rise=sm(.066,.556,t)
    val burst=exp(-sq((t-.321)*12.289))
    val pull=sm(.121,.696,t)
    val e=V(1.106-.176*t-.994*pull,2.342+.433*sin(PI*t)-.463*pull,2.718+2.49*pull)
    val q=V(-.053-.084*pull,.911+.842*pull,.112)
    lens(e,q,35.31+2.081*pull,.028*cos(5.46*t),.564,(e-q).len()-.134)
    light(V(-3.91,4.876,2.401),q,6.733,rgb(0xffae85,1.767),rgb(0x8364cc,.381),rgb(0x9b44da,.137))
    lamp(V(1.871,2.673,-.647),0x3cc1ff,4.218,.73)
    lamp(V(-1.281,2.634,-.961),0xdf54ff,3.836,.877)
    lamp(V(.4,2.611,2.737),0xffd596,1.319,.843)
    deep=rgb(0x1c0825);haze=rgb(0x663682,.268);air=.049;fogStart=3.611
    exposure=.743;bloom=.21;contrast=1.056;vignette=.671
    spiritsRoom()
    cauldron(burst)
    hatchling(rise)
    drift(472,241,V(-3.4,-.711,-1.966),V(3.4,2.876,1.461),0xffb144,1.611,.009,1.088)
}
