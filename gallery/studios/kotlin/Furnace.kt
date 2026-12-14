import kotlin.math.*

private val oxide=Mat(0x433739,.301,4,.563,.0,rust,.762)
private val cinder=Mat(0x5b4644,.19,3,.19,.0,rust,.675)
private val hotBand=Mat(0x99311b,.142,3,.19,.234,rust)
private val furnaceIron=Mat(0x202832,.54,6,.43,.0,steel,.419)
private val hazard=Mat(0xe7a53b,.18,4,.21,.01,steel,.84)
private val smelt=lit(0xff8a1f,4.11)
private fun Stage.foundry() {
    val steelDeck=Mat(0x172126,.49,5,.41,.0,etched,.692)
    box(V(.0,-1.614,.0),49.0,.221,27.291,steelDeck)
    box(V(.0,2.84,-8.43),45.3,10.96,.41,oxide)
    for(i in -11..8) {
        val x=i*2.01
        val p=V(x,2.86,-7.98)
        box(p,.318,10.829,.697,furnaceIron)
        box(p+Z*.312,.753,10.829,.124,furnaceIron)
        for(j in 0..13) {
            val q=V(x+1.004,-1.46+j*.739,-7.596)
            box(q,1.51,.58,.029,if(j%4==0)steelDeck else cinder)
            if(j%3==1) {
                plate(q+Z*.022,X*.622,Y*.143,lit(if(i%3==0)0x2dc2db else 0x97c4d7,.744))
                glow(q+Z*.061,.891,0x419eb8,.21)
            }
        }
        if(i%3!=1){
            val q=V(x+.469,-1.5,-5.032)
            pipe(q,q+Y*8.842,.169,oxide,6,iron)
            pipe(q+X*.336,q+X*.336+Y*8.842,.078,bronze,8,steelDeck)
        }
    }
    for(j in 0..2){
        val y=.411+j*2.479
        val z=-4.837-.623*j
        box(V(.0,y,z),19.07,.173,.864,steelDeck)
        box(V(.0,y-.19,z+.33),20.11,.246,.092,oxide)
        for(i in -18..18) {
            val p=V(i*.548,y,z+.397)
            rod(p,p+Y*.764,.022,if(j==0)hazard else oxide,7)
            if(i%4==0){
                val a=p-Y*.413
                box(a,1.48,.081,.117,lit(0x62dbff,1.117))
                glow(a+Z*.091,.732,0x2bbfff,.221)
            }
        }
        for(k in 0..1) {
            val p=V(-10.0,y+.338+.402*k,z+.412)
            rod(p,p+X*20.0,.027,if(j==0)hazard else iron,8)
        }
    }
    for(i in -4..3) {
        val x=i*2.579
        val p=V(x,3.889,-3.894)
        bar(p,p+V(2.574,1.92,.0),.147,.187,oxide)
        bar(p+Y*1.92,p+X*2.574,.148,.194,cinder)
        box(p+X*1.289,2.58,.18,.31,oxide)
        box(p,.233,9.69,.31,furnaceIron)
        for(k in 0..8)ball(p+Z*.179+Y*(k*.243),.051,iron,8)
    }
    for(side in intArrayOf(-1,1)){
        val p=V(4.52*side,1.387,-3.722)
        gear(p,1.334,.224,54,side*t*2.41,iron,8,oxide)
        gear(p+V(.892*side,1.823,-.001),.751,.22,32,-side*t*4.07,oxide,8,iron)
        box(p+V(.0,-1.29,-.619),1.451,3.22,1.071,oxide)
        val q=V(3.49*side,-.79,-1.73)
        box(q,1.532,1.472,1.876,iron,.071)
        for(i in 0..6) {
            val g=q+V(.0,-.339+i*.121,.952)
            box(g,1.163,.073,.052,lit(0xff4f0d,.871+.54*sin(i+14*t)))
        }
        for(j in intArrayOf(-1,1)){
            val post=q+X*(.683*j)+Z*.981
            box(post,.097,1.462,.123,oxide,.014)
            for(k in 0..5)ball(post+Z*.068+Y*(k*.244-.612),.034,bronze,9)
        }
        for(j in -2..2){
            val v=q+V(j*.25,.746,.0)
            rod(v-Z*.873,v+Z*.863,.049,oxide,8)
        }
        val cover=q+Z*.989
        for(j in 0..3) {
            val v=cover+X*(j*.338-.49)
            rod(v-Y*.441,v+Y*.44,.024,furnaceIron,9)
        }
        val tube=q+Y*.702-Z*.524
        pipe(tube,tube+Y*4.535,.183,cinder,6,oxide)
        val bracket=p+V(-.418*side,2.064,1.341)
        lantern(bracket,.166,.416,0xff7a1e,1.26,oxide)
    }
    for(i in -5..5){
        val x=i*.587
        box(V(x,-1.481,1.831),.491,.023,1.926,oxide)
    }
}

private fun tilt(t:Double)=sm(.031,.486,t)*sm(1.0,.759,t)
private fun center(t:Double)=V(-1.782+.312*tilt(t),2.318+.282*tilt(t),-.156)
private fun tip(t:Double)=-.129-.925*tilt(t)
private fun spout(t:Double)=center(t)+V(1.311,.87,.0).rz(tip(t))
private fun rate(t:Double)=sm(.146,.35,t)*sm(.866,.691,t)
private fun metalLevel(t:Double)=-.994+.497*sm(.219,.936,t)
private fun Stage.crucible() {
    val p=center(t)
    val angle=tip(t)
    pose(p,rz=angle) {
        lathe(O,Y,oxide,48,-1.062,.0,-1.062,.754,-.974,.829,.664,1.065,.794,1.123,.904,1.132,.928,1.003,.889,.951,.711,.942,-.947,.728)
        for(j in 0..6) {
            val y=-.847+.26*j;val r=.858+.0325*j
            rod(Y*(y-.041),Y*(y+.041),r+.022,if(j==0||j==6)cinder else furnaceIron,46,cap=false)
            rim(Y*(y+.038),r+.023,.016,if(j%3==0)hotBand else oxide,47,Y,6)
        }
        for(j in 0 until 28){
            val a=TAU*j/28
            val d=V(sin(a),.0,cos(a))
            rod(d*.856-Y*.938,d*1.056+Y*.641,.017,cinder,7)
            for(k in 0..2){
                val q=d*(.883+.097*k)+Y*(-.844+.777*k)
                rod(q,q+d*.071,.037,iron,6)
            }
        }
        rim(-Y*1.015,.811,.056,steelMat,43,Y)
        rim(Y*.876,1.085,.054,hotBand,51,Y)
        disk(Y*.612,.953,smelt,54,Y)
        val a=V(.861,.797,.0)
        val b=V(1.338,.862,.0)
        bar(a,b,.097,.49,hotBand,Z)
        for(i in intArrayOf(-1,1)){
            rod(a+Z*(.232*i),b+Z*(.232*i),.092,cinder,11)
        }
        if(rate(t)>.01) {
            rod(a-Y*.077,b,r=rate(t)*.185,m=lit(0xffb81d,4.61),n=14)
        }
    }
    for(i in intArrayOf(-1,1)) {
        val q=p+Z*(1.196*i)
        rod(p+Z*(.85*i),p+Z*(1.476*i),.304,oxide,26)
        rod(q,q+Z*(.171*i),.393,iron,32)
        rim(q+Z*(.178*i),.342,.032,bronze,29)
        val d=q+Z*(.233*i)
        bar(q-Y*.079,q+Y*1.992,.206,.153,furnaceIron,Z,.017)
        for(j in 0..7){
            val b=q+Y*(.381+.179*j)
            bar(b-X*.102,b+X*.102+Y*.108,.067,.176,hazard,Z)
        }
        if(i>0){
            gear(d,.297,.052,23,-angle,oxide,7,bronze)
            rod(d,d+Z*.087,.113,iron,7)
        }
        rod(q+Y*1.818,q+Y*6.723,.058,iron,9)
    }
    val top=p+Y*1.96
    box(top,.31,.432,2.816,iron,.027)
    for(j in 0..2) {
        val x=spout(t)
        glow(x+V(-.102,.201,.038),.761*(1+.5*j),0xff6513,.15+.13*rate(t))
    }
}
private val steelMat by lazy {metal(0x715f57,4,rust)}
private fun Stage.mould() {
    val p=V(.638,-1.517,-.119)
    val ring=V(p.x,-.434,p.z)
    val inside=1.044
    washer(p+Y*.561,inside,1.211,1.132,oxide,58,Y)
    rim(ring,1.131,.088,cinder,61,Y)
    for(j in 0..2){
        val h=.14+j*.294
        rim(p+Y*h,1.19,.062,iron,53,Y)
    }
    for(i in 0 until 16){
        val d=V(sin(TAU*i/16),.0,cos(TAU*i/16))
        val q=p+d*1.225
        rod(q,q+Y*1.084,.063,furnaceIron,9)
    }
    val base=V(p.x,metalLevel(t),p.z)
    val heat=sm(.191,.536,t)
    val liquid=Mat(tint(0x47171a,0xff6523,heat),.57,5,.21,heat*3.33,rust,.81)
    grid(54,23,liquid){u,v->
        val a=TAU*u;val y=heat*(.024*sin(32*v-32*t)+.018*cos(11*a+t*55+4*v))*(1-v)
        val q=base+V(cos(a)*inside*v,y,sin(a)*inside*v)
        point(q,V(.23*cos(32*v-31*t),1.0,.31*sin(5*a-t*37)),v,u)
    }
    for(i in 0..73){
        val a=rr(i)*TAU+t*(.617+rr(i+44))
        val d=V(sin(a),.0,cos(a))
        val q=base+d*(.881*sqrt(rr(i+842)))+Y*.029
        val r=.025+.101*rr(i+377)
        if(heat>0.0)egg(q,r,.024,r*.54,lit(if(i%3==0)0xff290c else 0xffbe1e,heat*1.892),9,4)
    }
    for(i in -1..1 step 2){
        val q=p+X*(i*1.492)
        box(q+Y*.478,.257,.966,.371,iron,.024)
        rod(q+Y*.837,q+Y*.837-X*(i*.393),.168,oxide,17)
    }
}
private fun molten(now:Double,u:Double):V {
    val source=spout(now-u*.106)
    val x=.519*u+.122*u*u+.029*u*sin(now*72-23*u)
    return source+V(x,-(source.y-metalLevel(now))*u*u,.041*u*cos(23*u-now*67))
}
private fun Stage.pouring() {
    val current=rate(t-.105)
    val impact=molten(t,1.0)
    val fire=lit(0xffb941,6.17)
    val slag=lit(0xff5619,4.18)
    for(j in 0..10) {
        val a=j*TAU/11
        val m=if(j%3==0)slag else fire
        val h=.141-.076*rr(j+27)
        grid(31,7,m){u,v->
            val rate=rate(t-u*.106)
            val p=molten(t,u)
            val r=h*rate*(1.0-.66*u+.134*cos(t*63-16*u+j)+.82*u.pow(9))
            val b=a+.153*sin(7*u+13*t+j)
            val mid=p+V(cos(b),.0,sin(b))*(r*.929)
            val n=V(sin(TAU*v),.0,cos(TAU*v))
            point(mid+n*(r*.56),n,u,v)
        }
    }
    for(i in 0 until 40){
        val u=i/40.0
        val p=molten(t,u)
        glow(p+Z*.121,.269+.221*rr(i),0xff4411,.124*rate(t-u*.106))
    }
    if(current>.001) {
        glow(impact+Y*.132,.594,0xffbf21,1.14*current)
        glow(impact+Y*.397,1.361,0xff3b0c,.54*current)
    }
    // Ballistic droplets follow the point where the stream met the bath at launch.
    for(i in 0 until 1233) {
        val a=rr(i*11+17)*TAU;val life=.094+.166*rr(i*355)
        val u=fract(t/life+rr(i*3671))
        val birth=t-u*life
        val r=rate(birth-.106)
        if(r<=.002)continue
        val base=molten(birth,1.0)
        val d=V(cos(a),.0,sin(a))
        val speed=.163+rr(i*993)*2.883
        val height=(.031+rr(i+189).pow(2)*2.92)*(.46+.54*r)
        fun traj(v:Double)=base+d*(v*speed)+Y*(3.23*height*v*(1-1.398*v))
        val p=traj(u)
        if(p.y< -1.43) continue
        val z=.003+.014*rr(i+61)
        val col=if(i%4==0)0xffad17 else 0xff4d06
        val e=sm(1.0,.394,u)*r
        val q=traj(max(.0,u-.016))
        if(e>.041)rod(p,q,z*e,if(i%3==1)fire else slag,5,z*e*.3)
        glow(p,.032+z*4,col,e*.351)
    }
    for(i in 0 until 126) {
        val u=fract(t*1.718+rr(i))
        val birth=t-.476*u
        val p=V(.47+1.822*u+.32*sin(u*7+i),-.26+u*3.4,-.807+.71*rr(i+47))
        glow(p,.123+.817*u,0x916e69,.413,4,.093*sm(.0,.157,u)*sm(1.0,.44,u)*rate(birth-.106))
    }
}
fun Stage.furnace() {
    val arc=sm(.0,1.0,t)
    val pour=rate(t)
    val hit=rate(t-.106)
    val hot=sm(.212,.53,t)
    lens(V(2.98-4.017*arc,1.981+1.667*arc,7.381-2.032*arc),V(-.74+.882*arc,1.289-.847*arc,-.172),41.127+.624*cos(t*7),.052-.108*arc,.391,7.21-.942*arc)
    light(V(-4.97,7.09,-3.671),V(.0,1.521,-1.639),13.24,rgb(0x75e0ff,2.78),rgb(0xb3d0ed,.366),rgb(0xff9259,.218))
    lamp(spout(t)+Y*.273,0xff5813,3.93+6.4*pour,.546)
    lamp(molten(t,1.0)+Y*.332,0xff641c,.35+6.56*hit+1.644*hot,.693)
    lamp(V(3.416,.81,-1.414),0xff5a14,3.34,.78)
    lamp(V(-2.59,3.47,1.73),0x3babff,5.21,1.047)
    lamp(V(3.673,2.74,-3.43),0x51cdff,4.11,1.219)
    haze=rgb(0x3e6b7c,.31);air=.073;fogStart=4.63
    bloom=.337;exposure=.748-.146*hit;vignette=.63;contrast=1.072
    beam(V(1.241,4.951,-3.83),V(3.166,-1.53,-.074),.127,1.41,0x48dfff,.074)
    foundry();crucible();mould();pouring()
    drift(836,456,V(-4.27,-1.51,-3.381),V(4.194,4.63,1.482),0xfa7f35,.731,.012,2.12)
}
