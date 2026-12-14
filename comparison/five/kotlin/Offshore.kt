import kotlin.math.*

/* The camera rides the short swell. A plunging breaker peels along an oblique
   line. Every section has its own rise, folded lip, fall, impact and runout. */
private fun bell(x:Double)=1.0/(1.0+sq(x))
private fun gauss(x:Double)=exp(-x*x)
private fun fb(x:Double,y:Double)=noise(x,y)*.56+noise(2.18*x+3.1,2.04*y)*.263+
    noise(4.71*x,4.42*y+17.1)*.123+noise(9.9*x,9.1*y)*.054
private fun turbulence(x:Double,y:Double)=
    abs(noise(x,y)-.5)+.56*abs(noise(x*2.21,y*2.08)-.5)+.28*abs(noise(x*4.9+3.7,y*4.43)-.5)+.16*abs(noise(x*10,y*9.2)-.5)
private fun impact(x:Double)=3.75+(max(.0,x-335))/601+.00041*min(.0,x-335)
private class Ocean(val c:Canvas,val t:Double){
    val rock=14*sin(2.52*t)+6.4*sin(5.9*t+.42)+18*gauss((t-4.22)/.28)
    val roll=.008*sin(2*t+.35)
    val horizon=538+rock
    val sunX=1654+8*cos(t*1.3)
    val sunY=horizon-147+roll*(sunX-960)
    val tubeX=528+126*t+328*max(.0,t-3.3)
    val tubeHeight=116+.54*(766-116)+rock+.13*max(0.0,tubeX-937)
    val tubeWidth=455-39*max(.0,t-3.6)
    val barrel=smooth(.73,2.13,t)*smooth(6.28,4.61,t)
    val wind=331*t
    fun level(x:Double)=horizon+roll*(x-960)
    fun crest(x:Double,time:Double=t):Double{
        val hill=1-smooth(365+169*time,1664+74*time,x)
        val rise=smooth(-1.47,2.17,time)
        val slump=smooth(impact(x)+.01,impact(x)+1.06,time)
        val wobble=sin(.0066*x-1.19*time)*19+sin(.014*x+time*.91)*7
        val big=71+388*rise
        val height=(big+22*sin(time*1.39)+wobble)*(.06+.94*hill)*(1-.375*smooth(4.55,6.2,time))
        val small=26*(fb(x*.013+31-time*.97,time*.6)-.5)
        return level(x)-height*(1-.81*slump)+small
    }
    fun lipY(x:Double,time:Double,p:Double,top:Double,end:Double):Double{
        val nose=326+494*max(.0,time-2.65)
        val hook=.17*sin(Math.PI*p)*gauss((x-nose)/219)
        val height=(end-top)*(.018+1.014*p*p+hook)
        val rough=39*(noise(x*.021-time*1.6,time*1.42)-.5)+18*(noise(x*.093-time*3.1,time*2.7)-.5)
        return top+height+rough*p
    }
    inner class Section(val x:Double){
        val local=impact(x)
        val age=t-local
        val horizon=level(x)
        val top=crest(x)
        val trough=horizon+275-.093*x+18*sin(.005*x+1.9*t)+13*sin(.011*x-2.6*t)
        val rise=trough-top
        val visible=smooth(15.0,71.0,horizon-top)
        val curl=clamp(1+age/3.19)
        val lip=lipY(x,t,curl,top,trough)
        val travel=max(1.0,lip-top)
        val pressure=smooth(.018,.43,curl)
        val sun=bell((x-sunX)/332)
        val green=bell((x-(1240+72*t))/510)
        val waveTop=1-smooth(.06,.78,age)
        val windward=clamp(.04+.89*pressure)
        val curlShadow=barrel*bell((x-tubeX)/512)
        val width=29+64*pressure
        val whiteStart=clamp((age+.097)*4.4)
        val whiteEnd=trough+29+215*min(1.6,max(.0,age))
        val whiteHeight=(440-.086*x)*(1-exp(-5.2*max(0.0,age+.025)))*(.69+.31*bell((age-.46)/.61))
        val whiteTop=trough-whiteHeight*(.68+.68*fb(.0087*x-t*.96,7.68+t*.97)+.092*sin(.016*x-3.11*t))
        val early=waveTop*smooth(-.48,1.34,t)
        fun sky(y:Double):Int{
            val high=clamp((horizon-y)/595)
            val xSun=x-sunX;val ySun=y-sunY;val d=sqrt(xSun*xSun+ySun*ySun)
            val aura=bell(d/448)
            var color=mix(0xffcc94,0x326777,sqrt(high))
            color=mix(color,0xff994d,aura*.67)
            val drift=x*.0039+wind*.00044
            val air=fb(drift,y*.0136)
            val edge=noise(drift*9+1.6,y*.156)*.08
            val haze=fb(drift+3*air,3+y*.0103+air*.92)
            val clouds=smooth(.53,.77,air+.24*haze+edge-.08)
            val undersides=mix(0x315968,0xd6976c,aura+.31*(1-high))
            val glow=smooth(.64,.485,air+.13*haze)*.42
            color=mix(color,mix(undersides,0xffd494,glow),clouds*.63)
            color=add(color,0xffa55b,.39*bell(d/189)+.51*bell(d/89))
            val disk=smooth(42.0,39.0,d)
            return mix(color,0xfffce6,disk*(1-.14*clouds))
        }
        fun sea(y:Double):Int{
            val f=max(.0,(y-horizon)/542)
            val inv=1/(.23+f)
            val u=(x-918)*.0106*inv+4.3
            val v=10.7*inv
            val swell=noise(u*.42+.55*t,v*.5+1.43*t)
            val wind=noise(1.41*u-1.71*t,v*2.77+3.2*t)
            val bump=noise(.31*u,v*1.46+2.51*t)
            val far=sin(1.4*u+.69*v+2.91*t+2.33*bump)+.4*sin(.66*u-4.47*v-3.4*t)
            val z=v+.29*far+.81*swell+.124*wind
            val grain=noise(u*15-.4*t,z*16+5.7*t)
            val chop=fb(u*1.8-.65*t,z*1.21+2.42*t)
            val face=sin(z*5.8+t*6.6+1.21*chop)+.42*sin(z*12.9-1.12*u+12*t+2.29*chop)+1.22*(chop-.5)
            val rippled=clamp(.39+.26*face+.68*(wind-.5)+.25*(grain-.5))
            val light=smooth(.23,.82,rippled)
            val shallows=clamp(.47*swell+.41*wind+.2*bump)
            val deep=mix(0x051e2c,0x1f646a,shallows*.94)
            val shade=smooth(-30.0,148.0,y-trough+.06*(x-578))*.48+.52
            val water=light(deep,.81+.31*face)
            val foam=smooth(.69,.87,chop+.27*(wind-.45)+.133*grain)*smooth(.36,.71,swell)
            val veins=smooth(.139,.0,abs(.52-chop+.11*(bump-.5)))*smooth(.57,.79,wind+.17*(grain-.5))
            val pattern=clamp(.58+.55*(grain-.5)+.31*(chop-.5))
            val skyShade=mix(0x7795ab,0xffad6a,sun*(.77+.2*swell))
            var tone=mix(water,skyShade,.31*light*pattern+.11*sq(rippled))
            val gold=bell((x-sunX+113*far*f)/(93+184*f))
            val spec=smooth(.76,1.0,rippled+.35*(grain-.5)+.39*(chop-.5))
            val glint=smooth(.82,.98,spec*(.58+.42*grain)+.24*(swell-.5))
            tone=add(tone,0xffbe76,gold*(.25*light+1.17*spec+1.47*glint))
            tone=add(tone,0x93dae6,spec*(.19+.39*glint))
            tone=mix(tone,0xc2dbd1,foam*(.41+.48*grain)+veins*.36)
            tone=light(tone,lerp(1.0,shade,visible))
            val distance=smooth(105.0,-18.0,y-horizon)
            val low=mix(0x74939d,0xfbc181,.84*sun)
            return mix(tone,low,.73*distance)
        }
        fun body(y:Double,base:Int):Int{
            val dy=y-top
            if(dy< -174 || y>trough+152 || visible<=.0)return base
            val h=clamp(dy/rise)
            val puff=fb((x+wind)*.014,(y+t*51)*.025)
            val ed=fb(x*.082-t*4.76,y*.052-t*2.97)
            val spray=early*windward*(.25+puff)
            val alpha=smooth(-14.0,17.0,dy+(puff-.5)*57+(ed-.5)*25)
            var air=base
            if(alpha<1.0){
                val halo=clamp(1+dy/(59+109*pressure))
                val slip=fb((x+wind)*.008,y*.031+(x+wind)*.009+2.8*t+1.24*puff)
                val cloud=halo*spray*smooth(.21,.72,.47*slip+.53*puff+.21*(ed-.5))
                air=mix(base,mix(0xadd1d7,0xffeaba,.29+sun),cloud*.86*visible)
                if(alpha<=0.0)return air
            }
            val tx=(x-tubeX+.48*(y-tubeHeight))/tubeWidth
            val ty=(y-tubeHeight)/245
            val rad=sqrt(tx*tx+ty*ty)
            val radius=rad+.067*(puff-.5)
            val shell=barrel*gauss((radius-1.21)/.42)
            val shadow=barrel*smooth(1.36,.15,radius)
            // Streamlines are lifted and then drawn around the barrel.
            val m=h-.5
            val u=x+rise*(.47*m-.68*m*m)+115*sin(h*3.7)*curlShadow-119*t
            val v=dy+132*t+62*curlShadow*(1-radius)
            val ripple=fb(u*.017,v*.0047)
            val refracted=fb(u*.011+ripple*1.68,v*.019+.64*ripple)
            val detail=noise(u*.093+.71*refracted,v*.038+puff)
            val band=fb(u*.031+refracted,.61*rad+v*.0068+ripple)
            val refraction=(.51*ripple+.27*refracted+.22*band)
            val teal=clamp(.14+.68*(1-h)+.17*shell+.19*green+.63*(refraction-.5))
            var face=mix(0x021a2c,0x018675,teal)
            val transmission=sq(clamp((1-h)*.87+.35*green+.28*shell+1.17*(refraction-.6)))
            face=mix(face,0x3ee3a0,transmission)
            val shimmer=transmission*(.27+.73*green)*smooth(.31,.83,refraction+.18*detail)
            face=mix(face,0xd0ef8c,shimmer)
            val caustic=1-smooth(.0,.127,abs(ripple*1.09+.42*band+.17*detail-.79))
            face=add(face,0x91f9ae,caustic*transmission*(.064+.16*refracted))
            val deep=clamp(shadow*.96+curlShadow*.19*h)
            face=mix(face,0x03182a,deep)
            val ribbon=fb(x*.018+.84*refracted,rad*9.4+.53*puff+1.2*t)
            val arc=smooth(.53,.75,ribbon+.13*(detail-.5))
            face=add(face,0x65c3d5,shell*arc*.33)
            val cross=fb(u*.11+1.56*band,v*.027+1.33*detail)
            val stream=smooth(.65,.87,cross+.25*(band-.42))
            val glass=stream*(.33+.25*detail)*(.13+transmission+.48*shell)
            face=add(face,0xa1f2ee,glass)
            val wrap=rad*29+.69*refracted+1.67*ripple+1.49*t
            val stria=fb(x*.027+.16*detail,wrap)
            val rings=smooth(.61,.84,stria+.16*(cross-.35))*shell
            face=add(face,0x92cabc,rings*.474)
            val foot=smooth(.36,1.0,h)
            val run=fb(u*.006-.62*ripple,v*.054-1.43*t+2.17*refracted+ty)
            val white=smooth(.62,.87,run+.26*(detail-.4)+.22*(cross-.51))
            face=mix(face,0x9fcad6,foot*white*.66)
            face=light(face,.81+.34*refracted+.17*detail)
            // The overturning sheet casts a mobile shadow. Its coordinates run
            // in the opposite direction to those in the rising face below.
            val fall=clamp(dy/max(1.0,travel))
            val foldX=x-121*fall*curl+61*sq(fall)*curl-121*t
            val foldY=dy-263*t-103*t*curl
            val cascade=fb(foldX*.016,foldY*.0063)
            val foam=turbulence(foldX*.032+cascade*1.91,foldY*.024+1.13*cascade)
            val scud=fb(foldX*.076+1.48*cascade,foldY*.016+foam*.94)
            val depth=lip-y+(ed-.5)*12+(scud-.5)*24
            if(depth> -104){
                val back=smooth(-126.0,3.0,depth)*pressure*.97
                face=light(face,1-.68*back)
                val sheet=clamp(.14+.73*fall+.77*(cascade-.5)+.36*(foam-.5))
                var glass=mix(0x0c8275,0x07333e,sheet)
                glass=mix(glass,0x69edb1,.56*green*(1-fall)*(.53+.87*scud))
                val froth=fb(foldX*.108+1.36*scud,foldY*.082+.96*foam)
                val aeration=smooth(.35,.87,foam*.37+scud*.81+(.45-cascade)*.33+.23*(froth-.5))
                val rim=smooth(width+13,-31.0,depth)
                val ceiling=smooth(92.0,-3.0,dy)
                val flakes=clamp(.07+.72*aeration+.41*rim+.28*ceiling)
                var spume=mix(0x518a9a,0xe6eee1,.22+.65*aeration+.32*ceiling-.25*fall)
                spume=add(spume,0xffeada,green*.12)
                val rind=clamp(.16+.32*curl+.76*rim+.68*ceiling)
                glass=mix(glass,spume,flakes*rind)
                val bubble=smooth(.58,.81,froth+.18*(scud-.35))
                glass=add(glass,0x95fff4,bubble*(.14+.24*rim+.13*ceiling))
                val weight=smooth(-3.0,4.0,depth)*pressure*waveTop
                face=mix(face,glass,weight)
                val spatter=smooth(34.0,.0,abs(depth))*smooth(.41,.79,scud+.38*(ed-.5))
                face=mix(face,0xc2e2e4,spatter*.86*pressure)
            }
            val crestWhite=smooth(46.0,-9.0,dy+18*(ed-.5))
            face=mix(face,mix(0xbbe0df,0xfff1c9,green),crestWhite*(.37+.51*puff)*early)
            val contact=smooth(trough+48.0,trough-61.0,y+66*(puff-.5)+38*(ed-.5))
            val glisten=smooth(.52,.86,run+.27*(ed-.31))*foot*smooth(.37,.92,h)
            face=add(face,0x88cbe3,glisten*.34)
            val fill=visible*contact*alpha*(.53+.47*waveTop)
            return mix(air,face,fill)
        }
        fun whitewater(y:Double,base:Int):Int{
            if(age< -.17 || y<whiteTop-191 || y>whiteEnd+205 || whiteStart<=0) return base
            val phase=4.3*t
            val u=x-147*t
            val v=y+144*t+103*age
            val eddy=fb(.0117*u,.0107*v)
            val curl=fb(u*.017+1.67*eddy,v*.018+1.73*eddy)
            val dx=x*.0211-3.09*t+1.32*eddy+.94*curl
            val dy=y*.0182+2.26*t+1.46*curl+.8*eddy
            val froth=turbulence(dx,dy)
            val fine=fb(dx*3.3+.57*froth,dy*3.3+.31*curl)
            val grain=fb(x*.21-phase+.95*curl,y*.19+phase+eddy)
            val surface=y-whiteTop+(.5-curl)*114+(.54-eddy)*189+(.53-froth)*81+(.47-grain)*43
            val thickness=whiteEnd-y+118*(curl-.5)+116*(eddy-.5)+84*(fine-.5)
            val rolls=fb(u*.0065+eddy,v*.012+curl)
            val relief=.13*(rolls-.54)+.21*max(.0,eddy-.37)*sin(dy*.72+curl)
            val bubble=clamp(.46+1.33*(curl-.5)+.87*(fine-.5)-.51*(froth-.5))
            val haze=smooth(-151.0,32.0,surface)*(.36+.62*fine)
            val fresh=smooth(152.0,-40.0,surface)
            val white=smooth(.16,.85,.62*bubble+.36*fine+.43*fresh)
            val core=clamp(.31+.47*white+.23*(grain-.5)+.19*(fine-.5)-.21*(eddy-.53)+.235*fresh+relief)
            val highlights=smooth(.36,.78,fine+.26*(grain-.5))
            var color=mix(0x0b4b65,0xd6ebeb,core)
            color=add(color,0xffe5c3,fresh*(.13+.11*green)+highlights*(.09+.21*grain))
            val mix=clamp(smooth(-19.0,31.0,surface)+.41*haze)
            val cover=mix*whiteStart*smooth(-46.0,48.0,thickness)
            var water=base
            if(thickness<83.0){
                val tongue=fb(u*.009+.66*curl,(y-whiteEnd)*.056+1.82*eddy+froth)
                val foam=smooth(.46,.72,tongue+.23*(grain-.46)+.33*(fine-.47))
                val bubbles=1-smooth(.0,.16,abs(tongue-.48))
                val run=smooth(-191.0,31.0,thickness)*whiteStart
                water=mix(base,0xc1e3ea,run*(foam*(.32+.63*grain)+.31*bubbles))
            }
            return mix(water,color,cover)
        }
    }
    fun dot(x:Double,y:Double,r:Double,color:Int,alpha:Double){
        if(alpha<.008 || x< -r || x>1920+r || y< -r || y>1080+r)return
        val sx=x*c.sx;val sy=y*c.sy
        val r0=r*c.sx
        val rr=max(.61,r0)
        val fade=alpha*min(1.0,r0/.61)
        for(j in max(0,(sy-rr-1).toInt())..min(c.h-1,(sy+rr+1).toInt()))
            for(i in max(0,(sx-rr-1).toInt())..min(c.w-1,(sx+rr+1).toInt())){
                val d=sq(i+.5-sx)+sq(j+.5-sy)
                if(d>sq(rr+.55)) continue
                val k=j*c.w+i
                c.px[k]=mix(c.px[k],color,clamp(rr+.55-sqrt(d))*fade)
            }
    }
    fun spray(){
        for(i in 0 until 19500){
            val f=t*(1.57+.62*rand(i,111))+rand(i,121)
            val age=frac(f)*.641
            val key=i+floor(f).toInt()*32357
            val x0=-80+2190*rand(key,13)
            val time=t-age
            val strength=smooth(.21,1.87,time)*smooth(impact(x0)+.42,impact(x0)-.0,time)
            val y0=crest(x0,time)
            val on=smooth(32.0,178.0,horizon-y0)
            if(on<=0.0)continue
            val w=(112+511*rand(key,14))*(.4+.73*strength)
            val lift=(106+412*sq(rand(key,15)))*(.25+.78*strength)
            val x=x0-w*age
            val y=y0-age*lift+279*age*age+28*(rand(key,16)-.5)
            val tint=mix(0xd8f2ef,0xffefc9,clamp(x0/1881))
            val alpha=(.42+.48*rand(key,17))*smooth(.63,.087,age)*on*smooth(.0,.032,age)
            val width=.44+1.16*sq(rand(i,21))
            dot(x,y,width,tint,alpha)
            dot(x-w*.004,y+(.5*age*1100-lift)*.004,width*.76,tint,alpha*.66)
            if(i%5==0)for(j in 2..6)dot(x-w*.004*j,y+(550*age-lift)*.004*j,width*.6,tint,alpha*(.63-j*.062))
        }
        for(i in 0 until 7118){
            val f=t*(1.48+rand(i,6))+rand(i,7)
            val age=.44*frac(f)
            val key=i+floor(f).toInt()*33779
            val x0=rand(key,34)*1960
            val time=t-age
            val a=time-impact(x0)
            val p=clamp(1+a/3.19)
            if(a>.07 || p<.28)continue
            val y0=crest(x0,time);val bottom=level(x0)+272-.09*x0
            val speed=.622*p*(bottom-y0)
            val y=lipY(x0,time,p,y0,bottom)+speed*age+766*age*age+13*rand(key,14)
            val x=x0+(rand(key,8)-.38)*264*age
            val size=.45+1.36*sq(rand(key,31))
            val opacity=smooth(.445,.06,age)*smooth(.27,.66,p)*.81*smooth(.0,.025,age)
            dot(x,y,size,0xc4eef4,opacity)
            dot(x,y-2.8,size*.68,0xc4eef4,opacity*.67)
        }
        if(t<3.52)return
        for(i in 0 until 18200){
            val x0=rand(i,12)*1900-160
            val time=impact(x0)+.66*rand(i,57)-.09
            val age=t-time
            if(age !in .0..1.62) continue
            val speed=720+728*rand(i,38)
            val x=x0+age*(-492+1361*rand(i,72))
            val y=level(x0)+251-.093*x0-age*speed+927*age*age
            val size=.52+1.76*sq(rand(i,33))
            val alpha=smooth(1.61,.5,age)*(.41+.54*rand(i,12))*smooth(.0,.035,age)
            dot(x,y,size,0xe2f5f7,alpha)
            dot(x,y-(1854*age-speed)*.0029,size*.72,0xe2f5f7,alpha*.76)
        }
    }
    fun paint(){
        for(i in 0 until c.w){
            val x=(i+.5)/c.sx
            val column=Section(x)
            for(j in 0 until c.h){
                val y=(j+.5)/c.sy
                val obscured=y>column.top+62 && y<column.trough-117 && column.visible>=1.0 && column.waveTop>=1.0
                val base=if(obscured)0 else if(y<column.horizon)column.sky(y)else column.sea(y)
                var out=column.body(y,base)
                if(t>3.49)out=column.whitewater(y,out)
                val vignette=1.04-.104*sq((x-960)/960)-.08*sq((y-531)/540)
                c.px[j*c.w+i]=light(out,vignette,(rand(i,j)-.5)*3.8)
            }
        }
        spray()
    }
}
fun scene(c:Canvas,t:Double)=Ocean(c,t).paint()
