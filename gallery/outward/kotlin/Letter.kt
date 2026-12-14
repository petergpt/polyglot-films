import kotlin.math.*

private val vermilion by lazy {Mat(0xe72b2f,.219,4,.027,.051,fibres)}
private val cobalt by lazy {paper(0x174a94)}
private val wax by lazy {Mat(0xc4101b,.391,5,.132,.037,stone,1.571)}
private val liner by lazy {paper(0xe5b782)}
private val shadow by lazy {paper(0x87543b)}
private fun Stage.seal(p:V,n:V){
    val z=n.unit()
    val x=(if(abs(z.x)<.93)X else Z)
    val y=(z cross x).unit()
    axes(p,y cross z,y,z){
        for(i in 0..8){
            val q=X.rz(TAU*i/9)*(.073+.012*rr(i+661))
            egg(q,.043,.034,.021,wax,12)
        }
        rod(O,Z*.026,.104,wax,26)
        rim(Z*.029,.092,.011,vermilion,26)
        rim(Z*.029,.073,.008,wax,22)
        egg(Z*.026,.078,.078,.011,wax,17)
        rim(Z*.033,.055,.004,vermilion,26)
    }
}
private fun Stage.envelope(roll:Double,lift:Double,split:Double) {
    val width=.969
    val side=.446
    val arc=1.194*roll
    val turn=sm(67.0,84.0,t)
    val crease=sm(62.0,73.0,t)
    for(sign in intArrayOf(-1,1)){
        val s=sign.toDouble()
        fun half(x:Double,y:Double,h:Double=.0):V {
            val end=sm(.586,1.01,abs(x))
            val w=width*(1.0-.33*turn*(1-y)*end+.057*turn*y*end)
            val lift=.088*turn*end
            val d=.089+side*y*cos(arc)
            val z=s*d*(1.0-end*turn)
            val h1=side*y*sin(arc)+lift*y+.012*.66*abs(x)*crease
            val n=V(sin(arc)*end*.346*x.sign,cos(arc),sin(arc)*s).unit()
            return V(x*w,h1,z)+n*h
        }
        fun facet(x0:Double,x1:Double,y0:Double,y1:Double,h:Double,m:Mat){
            val a=half(x0,y0,h);val b=half(x1,y0,h);val c=half(x1,y1,h);val d=half(x0,y1,h)
            flap(a,b,d,m);flap(b,c,d,m)
        }
        val cuts=doubleArrayOf(-1.0,-.913,-.741,-.583,.0,.583,.741,.913,1.0)
        for(i in 0 until cuts.size-1){
            val a=cuts[i];val b=cuts[i+1]
            val m=if(i==0||i==7)liner else if(i==2||i==5)cream else lace
            facet(a,b,.0,1.0,.0,m)
            facet(a,b,.778,.971,.006,cream)
            facet(a,b,.769,.777,.008,gilding)
            val q=half(a,.0)
            val r=half(b,.0)
            face(q,r,r-Z*(.089*s),q-Z*(.089*s),cream)
        }
        // The diagonals of the side gussets survive the hull fold.
        for(k in intArrayOf(-1,1)){
            val u=k.toDouble()
            path(13,.0046,liner,5,.001){v->half(u*(1-.619*v),1-v,.013)}
            path(12,.006,liner,5,.002){v->half(u*(1-.327*v),v,.009)}
            for(j in 0..3){
                val v=.078+j*.161
                flap(half(u*.968,v,.009),half(u*.914,v+.114,.009),half(u*.968,v+.089,.009),if(j%2==0)vermilion else cobalt)
            }
        }
        for(i in 0 until 21){
            val a=-.973+i*.0928
            val b=a+.054
            face(half(a,.803,.012),half(b,.803,.012),half(b+.022,.96,.012),half(a+.022,.96,.012),if(i%2==0)vermilion else cobalt)
        }
        path(29,.0067,cream,5){v->half(2*v-1,1.0,.002)}
        if(sign==1) {
            val a=.138+.236*roll
            val n=V(.0,cos(arc),sin(arc))
            seal(half(.0,a,.017),n)
        }
        val base=V(s*.036*split,.017+.391*lift+.126*sin(PI*split),-.534+.513*lift-.143*sin(PI*split))
        // Two right triangles share the flap's centre crease. Orthogonal
        // bases keep their material dimensions as their free points separate.
        val theta=lift*(if(sign>0)1.509 else 1.607)
        val phi=split*(if(sign<0)1.491 else 1.709)
        val mast=X*(s*cos(theta))+Y*sin(theta)
        val foot=Z*cos(phi)+(X*(s*sin(theta))-Y*cos(theta))*sin(phi)
        val front=(foot cross mast).unit()*s
        val head=base+mast*(width*(1.0-if(sign>0).203*split else .0))
        val tack=base+foot*(.663-.076*split*s)
        fun triangle(u:Double,v:Double,k:Double=.0):V{
            val rim=at(head,tack,v)
            val q=at(base,rim,u)
            val b=sin(PI*u)*v*split*(.089+.023*cos(.311*t+s))
            return q+front*(b+k)
        }
        for(j in 0..2){
            val m=if(j==1)lace else if(sign==1)cream else paper(0xffeac1)
            grid(7,4,m){u,v->
                val a=(v+j)/3.0
                val q=triangle(u,a)
                val n=((triangle(u+.001,a)-q) cross (triangle(u,a+.001)-q)).unit()
                point(q,n,u,a)
            }
        }
        path(13,.0064,liner,6){u->triangle(1.0,u,.004)}
        path(12,.0067,cream,6){u->triangle(u,.0,.006)}
        for(k in 0..2)path(16,.0027,liner,5,.0014){u->triangle(u,k*.332,.006)}
        if(lift<.999){
            for(k in 1..8){
                val a=k*.097
                val b=a+.052
                val r=min(.119,.086/a)*(1-lift)
                val q=triangle(a,.014,.008)
                val v=triangle(b,.014,.008)
                val w=triangle(b+.041,r,.008)
                val e=triangle(a+.041,r,.008)
                face(q,v,w,e,if((k+sign)%2==0)vermilion else cobalt)
            }
        }
        if(split>.003){
            val ribbon=if(sign<0)vermilion else cobalt
            grid(1,16,ribbon){u,v->
                val q=triangle(.837+u*.063*split,v,.009)
                point(q,front,u,v)
            }
            path(16,.0032*split,glint,5){v->triangle(.799,v,.011)}
        }
        if(sign<0&&lift>.0) {
            val tip=head+mast*(.095*lift)
            rod(base,tip,.014*lift,liner,9,.009*lift)
            ball(tip,.023*lift,glint,11)
            fun flag(u:Double,v:Double):V{
                return tip+V(-.371*u,-.012-.131*v*(1-u*.666)+.038*sin(7.43*u-.39*t)*u,.089*u*cos(9*u-.372*t))*lift
            }
            grid(14,3,vermilion){u,v->
                val q=flag(u,v)
                val n=((flag(u+.003,v)-q) cross (flag(u,v+.003)-q)).unit()
                point(q,n,u,v)
            }
        }
    }
}
fun Stage.paperBoat(){
    val slide=sm(56.0,72.0,t)
    val lift=sm(66.0,86.0,t)
    val launch=sm(76.0,93.0,t)
    val sail=sm(84.0,150.0,t)
    val roll=sm(62.0,78.0,t)
    val split=sm(71.0,88.0,t)
    val b=TAU*(t-81)/33.9
    val x=1.317*(1-slide)-.343*slide+.893*sail
    val z=.514+.207*slide+.448*sail
    val y=.181+.122*slide+.087*launch+.023*launch*sin(b)+.171*bellAt(88.6,3.712,t)
    val q=V(x,y,z)
    val bank=.079*sin(b-1.16)*launch
    val yaw=.097*(1-slide)-.211*launch+.171*sail+.05*launch*cos(b*.683)
    pose(q,rx=.049*launch*sin(.813*b),ry=yaw,rz=bank) {
        axes(O,X,Y*(.089+.911*sm(46.0,51.0,t)),Z){envelope(roll,lift,split)}
    }
    if(launch>.012){
        val land=sm(89.0,96.0,t)
        val strike=bellAt(94.0,4.85,t)
        for(s in intArrayOf(-1,1)){
            for(k in 0..3) {
                val speed=fract(.058*t+.239*k)
                path(18,.013*launch*land,lace,6,.004){u->
                    val rx=x+.734-u*(1.261+.318*speed)-.143*speed
                    val rz=z+s*(.154+.291*u+(.071+.212*u)*speed)
                    seaSurface(rx,rz,1.0)+Y*(.024+.042*sin(PI*u)*speed)
                }
            }
            for(i in 0..28){
                val f=(t-89.3-rr(i+79)*3.653)/10.2
                if(f<.0||f>=1.0)continue
                val u=rr(i+163)*1.42-.71
                val p=V(x+u*(1+.233*f),.377+f*(1-f)*(.819+.932*rr(i+847)),z+s*(.212+f*(.196+.428*rr(i+37))))
                val r=(.011+.033*rr(i+47))*(1-f*.718)
                egg(p,r,.043*strike+.019,r,shellFoam,7)
            }
        }
    }
    if(launch>.01)for(i in 0..42) {
        val j=i*71
        val v=fract(t*.058+rr(j+313))
        val s=if(i%2==0)-1 else 1
        val start=V(x+.726,y+.063,z+s*.219)
        val r=start+V(-v*(1.16+rr(j+8)),.214*sin(PI*v)-.137*v,s*.403*v)
        val size=(.012+.034*rr(j+561))*sin(PI*v)*launch
        if(size>.003)egg(r,size*.637,size,size*.572,lace,7)
    }
}
fun bellAt(at:Double,width:Double,x:Double)=exp(-sq((x-at)/width))
