import kotlin.math.*

private val shadowGreen by lazy {paper(0x184c40)}
private val stipple by lazy {paper(0x733220)}
private val blush by lazy {paper(0xffc49a)}
private val band by lazy {paper(0x215448)}

private fun Stage.frond(base:V,direction:V,width:Double,style:Int){
    val d=direction
    val v=(Y cross d).unit()
    fun stem(u:Double)=base+d*u+v*(width*.359*sin(PI*u))
    fun edge(u:Double,side:Double):V{
        val c=sin(PI*sat(u))
        val broad=if(style==0).61 else .407
        val k=max(.0,c).pow(broad)
        val serration=if(style==2)1-.133*sq(cos(17*PI*u)) else 1.0
        return stem(u)+v*(side*width*k*serration)+Y*(.003*c*abs(side))
    }
    for(s in intArrayOf(-1,1)){
        val m=if(style==1){if(s==1)leaf else fern} else if(s==1)fern else shadowGreen
        val steps=if(style==2)34 else 13
        grid(steps,2,m){u,a->point(edge(u,a*s),Y,u,.13*a)}
        for(j in 1..9){
            val u=j*.0909
            val n=if(style==1)spruce else leaf
            ribbon(stem(u)+Y*.005,edge(u+.144*(1-u),s*.907)+Y*.005,width*.041,n,Y,3)
        }
    }
    path(16,width*.041,leaf,5,.001){u->stem(u)+Y*.006}
}
private fun Stage.inset(p:V,r:Double,variant:Int){
    val count=9+variant%3
    for(j in 0 until count){
        val a=j*TAU/count+variant*1.187
        val d=X.ry(a)
        val v=Y cross d
        val c=p+Y*(.0011*j)
        val q=c+d*r
        val m=when(variant%4){
            0 -> if(j%2==0)garnet else crimson
            1 -> if(j%2==0)yolk else tangerine
            2 -> if(j%2==0)cream else lace
            else -> if(j%2==0)blaze else blush
        }
        grid(7,2,m){x,y->
            val t=PI*x
            val w=.24*sqrt(max(.0,sin(t)))
            point(at(c,q,x)+v*((2*y-1)*r*w)+Y*(.003*sin(t)),Y,x,y)
        }
        ribbon(c+Y*.005,q-d*(r*.214)+Y*.005,.007,if(variant%4==2)tangerine else blush,Y,3)
    }
    val q=p+Y*.018
    disk(q,r*.233,stipple,16,Y)
    for(k in 0..8)disk(q+X.ry(k*TAU/9)*(r*.163)+Y*.002,r*.058,yolk,7,Y)
}
// An engraved stalk drawn with two-tone leaves and raised petal veins.
private fun Stage.botanical(p:V,d:V,w:Double,seed:Int){
    val v=(Y cross d).unit()
    fun stem(u:Double)=p+d*u+v*(.294*w*sin(u*5.671))
    path(23,.014,spruce,7,.004){stem(it)}
    for(j in 0..7){
        val s=if(j%2==0)-1.0 else 1.0
        val n=j+seed*19
        val t=.103+.092*j
        val q=stem(t)
        val b=q+v*(s*w*(.281+.341*rr(n+51)))+d*(.172+.17*rr(n+253))
        frond(q,b-q,.123*w*(.62+.719*rr(n+7)),j%3)
        if(j%3==1) {
            inset(b+Y*.01,.137*w,(j+seed)%4)
        }
    }
    inset(stem(1.0)+Y*.011,w*.286,seed)
}
private fun Stage.margins(p:V){
    frame(p,1.244,1.847,.013,gilding)
    frame(p+Y*.001,1.182,1.779,.011,band)
    frame(p+Y*.002,1.155,1.751,.007,gilding)
    for(i in intArrayOf(-1,1)){
        for(j in intArrayOf(-1,1)){
            val q=p+V(i*1.17,.004,j*1.767)
            diamond(q,.079,.086,band)
            diamond(q+Y*.003,.045,.052,glint)
            for(k in 0..4){
                val a=q-X*(i*.086*(k+1))
                diamond(a,.027,.054,if(k%2==0)band else gilding)
            }
        }
        for(j in -15..15){
            val q=p+X*(i*1.215)+Z*(j*.103)+Y*.003
            diamond(q,.022,.042,if(j%2==0)gilding else band)
        }
    }
}
private fun Stage.lily(p:V,c:Camera) {
    val inner=c.open
    val flat=1-sm(37.0,49.0,t)
    grid(80,29,shadowGreen){u,v->
        point(p+Y*.007+X.ry(u*TAU)*(1.089*v),Y,u*TAU,v)
    }
    rim(p+Y*.01,1.097,.019,glint,62,Y)
    for(k in 0 until 60){
        val a=k*TAU/60
        val d=X.ry(a)
        val q=p+d*1.042+Y*.02
        val e=(Y cross d)
        flap(q-d*.058-e*.042,q+d*.045,q-d*.058+e*.042,if(k%2==0)gilding else leaf)
    }
    for(layer in 0..2) {
        val n=14-3*layer
        val innerR=inner+(2-layer)*(.062+.023*sin(t*.06))
        val h=.015+.014*layer
        for(j in 0 until n) {
            val a=TAU*(j+.31*layer)/n+.341*sm(.0,36.0,t)
            val radius=max(.024,(1.038-.163*layer)*(.99+.053*sin(j*4.441+layer))-innerR)
            fun petal(u:Double,v:Double):V{
                val k=sin(PI*u)
                val band=if(layer==2).79 else .728
                val w=.301*(1-u)+band*sqrt(max(.0,k))
                val phi=a+.143*u+.06*sin(u*3.3+j)+w*v*TAU/n
                val d=X.ry(phi)
                val d2=innerR+radius*u
                val y=h+flat*(.031+.033*layer)*k*(1-.32*abs(v))+.007*v
                return p+d*d2+Y*y
            }
            val m=when(layer){0->if(j%2==0)garnet else crimson;1->if(j%2==0)lace else blush;else->if(j%2==0)blaze else crimson}
            grid(13,6,m){u,v->
                val v2=2*v-1
                val q=petal(u,v2)
                val normal=((petal(u+.001,v2)-q) cross (petal(u,v2+.001)-q)).unit()
                point(q,normal,u,v)
            }
            for(k in -2..2){
                val stick=if(layer==1)blaze else blush
                path(10,.0046,stick,4,.001){u->petal(u*.743,k*.236*u)+Y*.003}
            }
            val top=petal(.937,.0)
            disk(top+Y*.017,.019,yolk,8,Y)
        }
    }
    val q=V(p.x,PLATE,p.z)
    if(inner>.001){
        disk(q,inner+.035,live,96,Y)
        rim(q+Y*.011,inner+.015,.011,glint,88,Y)
    } else disk(q,.102,gilding,33,Y)
    for(i in 0 until 35){
        val d=X.ry(TAU*i/35+.321*sm(9.0,39.0,t))
        val r=inner+.033+.069*rr(i+91)
        val a=q+d*(inner+.011)+Y*.017
        val b=q+d*r+Y*(.021+flat*.083*rr(i))
        rod(a,b,.006,glint,6)
        egg(b,.012,.012,.022,yolk,8)
    }
}
fun Stage.garden(right:Boolean,c:Camera) {
    if(right){
        val p=V(PAGE*.5,FLOOR+.003,.0)
        margins(p)
        for(i in intArrayOf(-1,1)){
            val q=p+V(-.99,.011,1.359*i)
            botanical(q,V(1.849,.0,.017*i),.433,1+i)
            frond(q+X*.389,V(-.371,.0,-.389*i),.163,2)
            frond(q+X*1.44,V(.488,.0,-.479*i),.151,2)
            inset(q+X*1.038+Y*.019,.174,if(i<0)1 else 0)
        }
        lily(V(iris.x,FLOOR+.008,iris.z),c)
    }else{
        val p=V(-PAGE*.5,.172,.0)
        axes(p,X,Y*.619,Z){
            margins(O)
            val stem=V(-.127,.004,1.536)
            botanical(stem,V(-.223,.0,-2.716),.992,0)
            botanical(stem,V(.933,.0,-1.717),.771,1)
            botanical(stem,V(-.763,.0,-1.181),.616,3)
            frond(V(-.433,.0,.681),V(-.51,.0,-1.396),.231,2)
            frond(V(.609,.0,.259),V(-.179,.0,-1.544),.269,0)
            inset(V(.617,.031,-.826),.437,3)
            inset(V(-.431,.038,-.394),.399,0)
            inset(V(.388,.04,.627),.369,2)
            for(i in 0..3){
                val q=V(.818,.018,1.386-.239*i)
                disk(q,.089,if(i%2==0)fern else blush,19,Y)
                rim(q+Y*.002,.097,.006,bronze,18,Y,4)
            }
        }
    }
}

// On the reverse, a shoal of gilt flying fish is impressed into blue paper.
// Short segments follow the same cylindrical bend as the turning sheet.
private val lineGold by lazy {Mat(0xfcc66a,.277,4,.293,.171,etched)}
private val marineInk by lazy {paper(0x19476a,.122)}
private val seaGlass by lazy {paper(0x58d8c5,.182)}
private fun Stage.flyingFish(r:Double,seed:Int){
    fun pointAt(u:Double,v:Double,h:Double=.0):V{
        val w=.29*sqrt(max(.0,1-sq(2*u-1)))*(.659+.473*u)
        return V(1.46*(u-.5)*r,h,r*(w*v-.193*sin(PI*u+1.269)))
    }
    for(s in intArrayOf(-1,1)){
        val a=pointAt(.059,.0)
        val b=a+V(-.441,.0,.319*s)*r
        val c=a+V(-.191,.0,.0)*r
        flap(a,b,c,lineGold)
        for(i in 0..3)ribbon(a,at(b,c,.1+.25*i)+Y*.002,.009,marineInk,Y,4)
        val p=pointAt(.621,s*.16)
        val q=pointAt(.063,1.976*s,.0)
        val d=pointAt(.32,1.467*s)
        for(i in 0..10){
            val u=i/11.0
            val a=at(q,d,u)
            val b=at(q,d,u+1.0/11)
            grid(11,1,if(i%2==0)seaGlass else lineGold){v,w->
                val spot=at(p,at(a,b,w),v)
                point(spot+Y*.002,Y,v,w)
            }
        }
        grid(21,3,if(s>0)marineInk else seaGlass){u,v->point(pointAt(u,s*v,.004),Y,u,v)}
        path(25,.012*r,lineGold,5,.007*r){u->pointAt(u,s.toDouble(),.009)}
    }
    path(21,.008,lineGold,5,.004){u->pointAt(u,.0,.013)}
    for(k in 0..6) {
        val u=.131+.089*k
        path(12,.0048,lineGold,5){z->pointAt(u+.041*sin(PI*z),2*z-1,.012)}
    }
    val p=pointAt(.829,-.364,.016)
    disk(p,.073*r,lineGold,14,Y)
    disk(p+Y*.002,.043*r,marineInk,13,Y)
    for(i in 0..5){
        val q=p+V(.331+.116*i,.004,-.029-.21*rr(i+33+seed))*r
        rim(q,.036*r*(.6+rr(i+seed)),.005,lineGold,9,Y,4)
    }
}
fun Stage.reverse(right:Boolean){
    val x=if(right)1.337 else 1.341
    val y=if(right)FLOOR-.028 else FLOOR-.012
    val n=if(right)1.0 else -1.0
    axes(V(x,y,.0),X,Y*n,Z){
        frame(O,1.264,1.859,.014,lineGold)
        frame(Y*.001,1.218,1.813,.008,seaGlass)
        for(k in -1..1 step 2){
            for(i in 0..13) {
                val p=V(1.236*k,.002,.241*(i-6.5))
                diamond(p,.019,.058,lineGold)
            }
        }
        if(!right){
            pose(V(-.153,.0,.162),ry=.617){flyingFish(.717,81)}
            pose(V(.432,.0,.784),ry=.484){flyingFish(.357,14)}
            for(i in 0..8){
                val q=V(.0,.002,-1.404+.064*i)
                path(34,.006,if(i%3==0)lineGold else seaGlass,4){u->
                    q+V(2.239*(u-.5),.0,.141*sin(11*u+.133*i))
                }
            }
            for(i in 0..4){
                val q=V(.0,.002,1.395+.058*i)
                path(31,.005,lineGold,4){u->
                    q+V(2.239*(u-.5),.0,.081*sin(13*u-.169*i))
                }
            }
        } else {
            pose(V(.063,.0,-.929),ry=-.426){flyingFish(.584,4)}
            for(i in 0..4){
                val q=V(.0,.002,1.383+.064*i)
                path(31,.006,if(i%3==0)lineGold else seaGlass,4){u->
                    q+V(2.267*(u-.5),.0,.101*sin(16*u+.214*i))
                }
            }
        }
    }
}
