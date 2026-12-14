import kotlin.math.*

// Rainy city glimpsed through the windows of the ballroom.
private fun Stage.skyline() {
    unlitShadow {
        val tones=intArrayOf(0x120d29,0x20162f,0x132746,0x29162c,0x221831,0x091e35)
        val lamps=intArrayOf(0xff8f42,0xf85a91,0x22d6ff,0xfec95a,0xa572ec)
        for(i in 0 until 38) {
            val x=rr(i*301)*30-15
            val h=1.41+rr(i*67+98)*7.77
            val y=-2.68+h
            val z=-12.8+rr(i+103)*6.9
            val w=.57+rr(i*452+48)*1.28
            val mat=Mat(tones[i%tones.size],.0,2,.0,.35,casts=false)
            val c=lamps[i%5]
            box(V(x,y-h*.5,z),w,h,.739,mat)
            box(V(x,y+.158,z),w*.47,.322,.52,mat)
            rod(V(x,y,z),V(x,y+.92,z),.024,mat,6)
            glow(V(x,y+.922,z),.095,0xff1734,.92+.42*sin(i+9*t),1)
            for(k in 0..3)for(j in 0 until (h/.284).toInt()){
                if(rr(143*j+i*319+k+11)<.52)continue
                val p=V(x+w*(k-1.5)*.212,y-.16-.284*j,z+.388)
                plate(p,X*(w*.066),Y*.063,lit(c,.57+.83*rr(i*690+j*18+k)))
                if(j%4==2)glow(p,.35,c,.17)
            }
            if(i%2==1){
                val p=V(x-w*.427,y-.18,z+.389)
                plate(p-Y*.74,X*.036,Y*.78,lit(c,1.92))
                glow(p-Y*.24,.69,c,.16)
            }
        }
        for(i in 0..323){
            val p=V(-6.45+rr(i*392)*12.8,6.26-7.31*fract(rr(i+211)+t*(.90+.31*rr(i*419))),-2.932)
            val d=V(-.029,-.11-.24*rr(i*7),.0)
            if(rr(i+79)>.45)rod(p,p+d,.006,lit(0x879fca,.34),4)
            glow(p+d,.012+.027*rr(i+34),0x65cfff,.34,2)
        }
    }
}
private fun Stage.salon() {
    val tint=Mat(0x4b1029,.34,5,.22,.0,linen,.72)
    val ebonyBar=Mat(0x180e26,.57,7,.41,.0,marble,.38)
    val brass=metal(0xb98246)
    val neon=lit(0xff2e72,2.76)
    val lit2=lit(0x25e2f9,1.93)
    box(V(.0,-.27,-.49),12.8,.41,5.093,ebonyBar,.092)
    for(j in 0..12) {
        box(V(.0,-.397+.086*j,-2.776),10.2,.13,.32,ebony)
    }
    box(V(.0,.683,-2.717),11.71,.16,.44,brass,.034)
    for(i in -2..2) {
        val x=i*2.26
        val p=V(x,.62,-2.62)
        box(p+Y*2.79,.201,5.83,.34,ebony,.024)
        box(p+Y*2.79+Z*.193,.038,5.83,.047,brass,.011)
        for(j in 0..2) {
            val r=1.116-.126*j
            rim(p+Y*2.413+X*1.13,r,.047,if(j==1)neon else brass,28,Z,7,.0,PI)
            for(s in -1..1 step 2){
                val q=p+X*(1.13+s*r)
                rod(q,q+Y*2.413,.021,if(j==1)neon else brass,8)
            }
        }
        for(j in 0..8) {
            val d=V(cos(PI*j/8),sin(PI*j/8),.0)
            val q=p+X*1.13+Y*2.413
            rod(q+d*.186,q+d*.827,.011,brass,6)
            ball(q+d*.87,.029,lit2,7)
        }
    }
    for(s in -1..1 step 2) {
        val p=V(s*3.29,3.64,-1.53)
        for(i in 0..3){
            val rad=.37+i*.078
            val edge=p-Y*(i*.26)
            rim(edge,rad,.029,brass,33,Y)
            val tex=if(i%2==0)lit(0xffaa54,1.71) else lit(0xf96b77,.87)
            rod(edge,edge+Y*.26,rad,tex,33)
            for(j in 0..13) {
                val q=edge+V(cos(TAU*j/14)*rad,.0,sin(TAU*j/14)*rad)
                rod(q,q+Y*.26,.014,brass,7)
            }
        }
        glow(p+V(.0,-.397,.54),1.45,0xff6435,.35)
        for(i in 0 until 7) {
            val q=V(s*(2.07+.282*i),-.05,-1.717-.25*sin(i*.729))
            val h=.49+.69*rr(7+i+s*101)
            val m=Mat(intArrayOf(0x8e2035,0x214638,0x69162b,0x9a5224)[i%4],.72,7,.31,.0,steel)
            lathe(q,Y,m,17,.0,.0,.0,.106,.04,.116,h*.63,.119,h*.71,.092,h*.77,.054,h,.041)
            rim(q+Y*(h*.49),.119,.013,gold,17,Y)
            rod(q+Y*h,q+Y*(h+.067),.049,brass,17)
        }
        val c=V(s*2.19,-.049,.03)
        val glass=Mat(0x5997b0,.83,6,.61,.061,steel)
        rod(c,c+Y*.036,.248,glass,24)
        rod(c+Y*.02,c+Y*.441,.019,gold,11)
        val drink=if(s>0)Mat(0x99163d,.67,7,.22,.15) else Mat(0x119ba6,.67,7,.32,.14)
        rod(c+Y*.439,c+Y*.727,.041,drink,28,.354)
        rim(c+Y*.448,.063,.012,glass,22,Y)
        rim(c+Y*.728,.354,.014,glass,32,Y)
        val fruit=c+V(.187*s,.785,.0)
        ball(fruit,.094,if(s>0)Mat(0xd01120,.32,6,.0) else Mat(0xa8b02f,.32,6,.0),14)
        rod(c+V(-.191*s,.644,.0),c+V(.483*s,.888,.0),.011,gold,6)
    }
}
private val record by lazy {Mat(0x161025,.72,6,.72,.0,steel,.48)}
private val label=Mat(0xad123e,.32,5,.12,.03)
private val piano by lazy {Mat(0x351727,.47,6,.42,.0,walnut)}
private val spun by lazy {metal(0xf9b756,5)}

private fun Stage.turntable(play:Double) {
    val base=V(-.14,.0,.0)
    val cobalt=Mat(0x163f51,.46,5,.33,.0,steel)
    for(j in 0 until 4) {
        val p=base+V(if(j<2)-1.38 else 1.38,-.02,if(j%2==0).849 else -.849)
        ball(p,.127,bronze,16)
    }
    box(base+Y*.244,3.04,.403,1.942,piano,.051)
    box(base+Y*.061,3.203,.109,2.065,bronze,.042)
    box(base+Y*.449,3.237,.133,2.123,ebony,.042)
    box(base+Y*.514,3.173,.052,2.08,spun,.017)
    box(base+Y*.545,3.145,.044,2.031,cobalt,.014)
    for(j in 0..27) {
        val a=j*PI/27
        val p=base+V(-1.393+.104*j,.248,.997)
        val h=.058+.076*abs(sin(a*6))
        bar(p-Y*h,p+Y*h,.045,.037,spun)
    }
    for(j in intArrayOf(-1,1)){
        val p=base+X*(1.473*j)
        for(i in 0..6) {
            val q=p+Y*(.156+.031*i)
            rod(q-Z*.861,q+Z*.86,.012,bronze,7)
        }
        box(p+Z*.983+Y*.242,.137,.342,.071,bronze,.019)
    }
    val diskPos=V(-.545,.625,.041)
    rod(diskPos-Y*.091,diskPos,.958,bronze,72)
    rim(diskPos,.935,.031,silver,81,Y)
    val theta=TAU*3.66*max(.0,t+.041)
    val drop=.44*sm(.22,.0,t)
    val p=diskPos+Y*(.036+drop)
    rod(diskPos,diskPos+Y*(.161+drop),.027,gold,14)
    pose(p,ry=theta) {
        rod(-Y*.024,O,.916,record,82)
        for(i in 0..30) {
            val r=.319+.0188*i
            annulus(Y*.002,r,r+if(i%8==0).014 else .008,if(i%8==0)metal(0x3f3142,6) else Mat(0x231d41,.48,5,.61),78,Y)
        }
        disk(Y*.005,.312,label,55,Y)
        for(i in 0..2)rim(Y*.011,.252+.021*i,.006,gold,49,Y,5)
        for(i in 0 until 10) {
            val a=TAU*i/10
            val d=V(cos(a),.0,sin(a))
            val v=V(-sin(a),.0,cos(a))
            val c=Y*.012
            tri(point(c+d*.079,Y),point(c+d*.201+v*.051,Y),point(c+d*.163-v*.031,Y),if(i%3==0)ivory else spun)
        }
        annulus(Y*.011,.848,.884,Mat(0x302639,.71,7,.59),29,Y,.31,1.386)
        rim(Y*.019,.079,.012,bronze,27,Y)
    }
    val root=V(.987,.564,-.306)
    lathe(root,Y,bronze,26,.0,.236,.024,.243,.082,.137,.32,.143,.382,.181,.48,.111,.51,.0)
    val tilt=1.384+1.266*sm(.085,.334,t)+.21*sm(.38,1.0,t)
    pose(root+Y*.367,ry=-tilt,rz=.21*sm(.388,.249,t)) {
        rod(-X*.192,X*.683,.054,spun,19)
        rod(-X*.254,-X*.065,.103,silver,21)
        val q=V(.959,-.097,.077)
        wire(X*.676,V(.803,.0,.0),V(.787,-.071,.078),q,.056,spun,14,10)
        rod(q-Z*.066,q+Z*.066,.124,bronze,28)
        disk(q+Z*.067,.086,silver,23)
        rod(q-Y*.074,q-Y*.168,.016,iron,9,.006)
    }
    for(j in 0..2) {
        val p=V(.722+j*.222,.594,.815)
        rod(p-Y*.024,p+Y*.091,.071,spun,14)
        rim(p+Y*.068,.073,.009,bronze,17,Y)
        if(j==0){
            val c=if(play>.15)0x5effce else 0xef1c29
            ball(p+Y*.093,.038,lit(c,2.4),10)
            glow(p+Y*.138,.18,c,.41)
        }
    }
    val h=V(.81,.567,-.757)
    rod(h,h+Y*.377,.162,spun,31)
    val mouth=V(-.693,1.859,-.718)
    wire(h+Y*.288,h+Y*1.08,mouth-V(.978,.117,.50),mouth,.119,spun,34,16,.184)
    val z=V(.431-.171*play,.383,.739).unit()
    val x=(Y cross z).unit()
    axes(mouth,x,z cross x,z) { phonograph(play) }
}
private fun Stage.phonograph(play:Double) {
    val brass=metal(0xdf9046,5)
    val cream=metal(0xffc069,5)
    val n=14
    fun pointOnBell(i:Int,u:Double,v:Double):V {
        val a=(i+u)*TAU/n
        val open=.186+.814*sm(.338,.873,t-.036*sin(a))
        val scallop=sin(PI*u)
        val q=sm(.29,1.0,v)
        val r=.165+.116*v+open*.862*(.63*v.pow(3.4)+.37*v*v)*(1-.064*scallop)
        val z=1.56*v-.169*q*scallop*open-.323*(1-open)*q
        return V(cos(a)*r,sin(a)*r,z)
    }
    disk(Z*.006,.166,iron,37)
    for(i in 0 until n){
        grid(9,24,if(i%2==0)cream else brass){u,v->
            val q=pointOnBell(i,u,v)
            val d=pointOnBell(i,u+.002,v)-q;val e=pointOnBell(i,u,v+.002)-q
            point(q,(d cross e).unit(),u,v*1.55)
        }
        path(24,.019,spun,6){pointOnBell(i,.0,it)}
        path(16,.033,spun,9){pointOnBell(i,it,1.0)}
        val h=pointOnBell(i,.5,.879)
        val x=V(cos((i+.5)*TAU/n),sin((i+.5)*TAU/n),.0)
        val gem=h-x*.024+Z*.013
        val on=.46+.415*sin(26*t+1.71*i)
        ball(gem,.033,lit(if(i%2==0)0xff582d else 0xffc557,.53+play*on*2.32),11)
        glow(gem+Z*.093,.246,0xff5b25,.26*on*play)
    }
    for(j in 0..4)rim(Z*(.038+j*.044),.176+.005*j,.018,bronze,34)
    glow(Z*.81,.311,0xff5326,.53*play)
}
fun Stage.gramophone() {
    val dive=sm(.139,.94,t)
    val music=sm(.321,.524,t)
    val pulse=music*(.21+.79*sq(.5+.5*sin(t*34)))
    val eye=at(V(.281,2.102,2.36),V(-1.174,2.785,5.426),dive)
    val target=at(V(-.341,.785,.026),V(-.031,1.667,.139),dive)
    lens(eye,target,38.3+3.432*dive,.102-.144*dive,.66,(target-eye).len()-.17)
    light(V(1.7,6.56,-1.62),V(.0,1.1,.0),8.94,rgb(0xffce76,1.35),rgb(0x9da1ec,.29),rgb(0xff634b,.117))
    deep=rgb(0x260a27,.62);haze=rgb(0x441734,.32);air=.041;fogStart=4.36
    lamp(V(1.98,1.85,.241),0x30d3ff,3.17+1.95*pulse,.894)
    lamp(V(-1.61,1.82,1.34),0xf24f69,2.74+2.15*pulse,.74)
    lamp(V(-.35,3.66,-1.32),0xff9346,3.62,1.02)
    lamp(V(.03,1.72,2.65),0xffbc55,.57+1.184*pulse,.84)
    exposure=.774;contrast=1.079;vignette=.66;bloom=.282
    skyline();salon();turntable(music)
    drift(601,412,V(-3.62,.12,-2.01),V(3.36,3.81,1.612),0xffb259,.417,.011,.36)
    for(i in 0 until 143){
        val u=fract(t*1.11+rr(373+i))
        val a=TAU*rr(937+i)+u*.61
        val p=V(.0,2.215,.582)+V(cos(a),sin(a),.3*rr(i+8))*(.121+u*2.229)
        glow(p,.011+.018*rr(i*39),if(i%3==0)0xf56174 else 0xffcf67,music*(1.0-u)*.96,1)
    }
}
