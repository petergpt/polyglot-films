import kotlin.math.*

/* The butterfly is parameterised in wing coordinates.  s follows the row of
   sockets on the membrane, v follows the length of an individual scale. */
private class Wing(val t:Double,val density:Double){
    val tilt=sin(t*2.91-1.0)*0.54+sin(t*1.4+0.7)*0.52
    val fold=cos(t*1.91)*0.8
    val shiftX=14*sin(2*t)
    val shiftY=23*sin(t*2.2-1)
    val pixel=1/density
    fun dx(y:Double)=shiftX+fold*(y-510)*0.034
    fun dy(x:Double)=shiftY+tilt*(x-920)*0.043
    fun thread(x:Double,y:Double,mag:Double=1.0):Int{
        val xx=x-dx(y); val yy=y-dy(xx)
        val s=0.858*xx-0.51*yy+79*sin(0.0027*xx+0.002*yy)+10*fold*sin(0.007*yy-0.001*xx)+11*sin(.008*xx-.006*yy)
        val v=0.51*xx+0.858*yy+43*sin(s*.004+1.0)+12*tilt*sin(s*0.006-.5)
        val row=floor((v+39)/63).toInt()
        val ed=pixel/mag
        var u=0.0;var f=0.0;var seed=0;var tip=0.0
        var occlusion=1000.0
        var side=0.0
        for(j in row..row+2){
            val z=j*63.0
            val k=s/95+(j and 1)*0.5
            val i=floor(k+0.5).toInt()
            seed=i*11719+j*309353
            f=v-z+18*(rand(seed+13)-.5)
            u=(k-i)*2+(rand(seed+8)-.5)*.13+f*.0017*(rand(seed+5)-.5)
            val w=1.017+rand(seed+2)*.114-.075*smooth(-30.0,-100.0,f)
            u/=w
            val au=abs(u)
            tip=13-24*sq(sq(au))+(rand(seed+4)-.5)*19 + 3.8*sin(u*8.95+seed%7)+2.3*cos(u*18.6+seed%15)-1.15*cos(u*41.0)
            side=(1-au)*48
            if(f<=tip && side>=0 || j==row+2) break
            occlusion=min(occlusion,max(f-tip,-side))
        }
        val margin=tip-f
        val scatter=rand(seed+7)
        val b=sqrt(sq((s-1180)*.86)+sq((v-1230)*.82))
        val angle=.38*tilt+.42*sin(.0038*s-.003*v+t*2.2)+.25*fold
        val field=sin(s*.010+v*.003+angle*.9)+.48*cos(v*.009+s*.003+angle)+angle+(.71*scatter-.35)
        // Interference varies across the camber and between neighbouring scales.
        val bluegreen=smooth(-.8,1.18,field+.15*u)
        var c=mix(0x1858cf,0x09dab3,bluegreen)
        c=mix(c,0x66ed7f,smooth(1.0,2.2,field))
        val amber=max(smooth(123.0,43.0,abs(b-366+angle*38+(scatter-.5)*88)),
            smooth(87.0,18.0,abs(s+110-126*sin(v*.003)-angle*47+(scatter-.5)*102)))
        val gold=mix(0xc35b12,0xffcb4a,.18+.72*scatter+.13*angle)
        c=mix(c,gold,amber)
        val blacks=max(smooth(227.0,163.0,b+(scatter-.5)*43),smooth(49.0,20.0,abs(b-502+angle*14+scatter*43)))
        c=mix(c,0x15162a,blacks)
        val veins=abs(s-652-97*cos(v*.0034)+22*sin(v*.0057))
        c=mix(c,0x101426,smooth(38.0,15.0,veins+(scatter-.5)*39))
        val ribs=(u*(7.3+scatter*.85))*(1.0+f*.0016)+.023*cos(f*.085+2*u)+.015*cos(15*u)+scatter
        val phase=frac(ribs); val rib=1-abs(phase*2-1)
        val barb=cos(2.26*f+rib*2+scatter*5.0+u*2)
        // Integrate the narrow crest over approximately one projected pixel.
        val filter=clamp((ed-.42)*.35)
        val sharp=lerp(sq(sq(rib)),.20+.24*cos(TAU*(phase-.5)),filter)
        val groove=lerp(.678,.41+.282*rib+.68*sharp,smooth(4.5,.97,ed))
        val septum=barb*.083*smooth(2.4,.5,ed)
        val spec=sq(sq(clamp(1.0-.6*abs(u-.43*angle+.31*fold+.57*(scatter-.5)))))
        val crest=sharp*(.75+.18*barb)*smooth(4.3,.6,ed)
        val lit=.8+.29*scatter+.18*cos(s*.0042+angle*2)-.18*u*u
        val glaze=clamp(.5+.29*angle-.25*sin(.0042*v-.005*s-.5*t)+.45*(scatter-.5))
        val underneath=(.33+.67*smooth(0.0,25.0,occlusion))*(.58+.42*smooth(0.0,5.0,side))
        val edge=smooth(2.3+ed,0.0,margin)*(.37+.63*rib)
        val flake=sq(sq(clamp(1-abs(scatter-.57+.16*angle+u*.14)*5.0)))
        val fleck=noise(ribs*9,f*.53)
        val glitter=.9+.22*fleck
        val shininess=(32*spec+crest*72*spec+45*crest+edge*95)*glaze*(1-.7*blacks)
        val glint=(shininess+edge*19.0+flake*(14+69*crest+19*fleck))*underneath
        val luminance=(groove+septum+.20*spec)*lit*underneath*glitter*(.84+.37*glaze)
        return rgb(red(c)*luminance+glint,green(c)*luminance+glint,blue(c)*luminance+glint*.88)
    }

    fun pos(t:Double)=V(266.0+t*217+9*sin(t*1.7),204.0+t*105+18*sin(t*1.95))
    fun anchor(p:V) = V(p.x+dx(p.y),p.y+dy(p.x))
    val roll=V(.9,.43589)
    fun point(i:Int):V {
        val tau=if(i==0)2.0 else 3.5
        return pos(tau)+roll*(if(i==0)253.0 else 286.0)+roll.perp()*(if(i==0)8.0 else -27.0)
    }
    fun drop(c:Canvas,centre:V,r0:Double,stretch:Double=1.0,tilt:Double=.0,other:V?=null,r2:Double=0.0,neck:Double=0.0){
        val xa=centre.x;val ya=centre.y;val xb=other?.x?:xa;val yb=other?.y?:ya
        val r1=r0*1.012
        val ax=cos(tilt);val ay=sin(tilt)
        val left=max(0,floor((min(xa-r1*1.6,xb-r2*1.45)-3)*c.sx).toInt())
        val right=min(c.w-1,ceil((max(xa+r1*2.1,xb+r2*2.1)+3)*c.sx).toInt())
        val top=max(0,floor((min(ya-r1*1.6,yb-r2*1.45)-3)*c.sy).toInt())
        val bottom=min(c.h-1,ceil((max(ya+r1*2.1,yb+r2*2.1)+3)*c.sy).toInt())
        for(j in top..bottom)for(i in left..right){
            val k=j*c.w+i
            val x=(i+.5)/c.sx;val y=(j+.5)/c.sy
            val dx=x-xa;val dy=y-ya
            val e=(dx*ax+dy*ay)/stretch
            val h=(-dx*ay+dy*ax)*stretch
            val a=sqrt(e*e+h*h)-r1
            val f=x-xb;val g=y-yb
            val b=if(other==null)10000.0 else sqrt(f*f+g*g)-r2
            val dmin=min(a,b)
            if(dmin>r1*1.1+pixel) continue
            val weight=if(other!=null) clamp(.5+(b-a)*.5/neck) else 1.0
            val d=lerp(b,a,weight)-neck*weight*(1-weight)
            val r=lerp(r2,r1,weight)
            val rim=1+d/r
            val u=lerp(f,e*ax-h*ay,weight)/r;val v=lerp(g,e*ay+h*ax,weight)/r
            val light=.575*u+.818*v
            val across=.818*u-.575*v
            val cast=sqrt(sq(rim-.325*light)+.05*sq(across))
            val shade=(.93-.42*smooth(.23,-.19,cast-1)-.36*smooth(.15,-.07,rim-1))+.07*smooth(1.0,1.28,rim)
            val caustic=smooth(.16,.0,abs(cast-.897))*smooth(.55,.92,light)
            val base=add(light(c.px[k],shade),0xffd983,caustic*.57)
            if(d>pixel){c.px[k]=base;continue}
            val nz=sqrt(max(.0005,1-rim*rim*.996))
            val bend=.38+.17*nz+.095*cos(rim*3.1)
            val unroll=1-smooth(.91,1.0,rim)
            val tx=x-r*u*bend*unroll-r*.034*nz;val ty=y-r*v*bend*unroll-r*.055*nz
            val warped=thread(tx,ty,2.28-1.9*smooth(.67,.96,rim))
            val shade2=(.92-.32*rim*rim+.18*light+.72*smooth(.48,.95,light))*(.38+.62*smooth(1.0,.87,rim))
            var water=light(warped,shade2,4.0)
            // Horizon, patches of sky and soft foliage in the curved surface.
            val rx=2*u*nz;val ry=2*v*nz
            val rz=2*nz*nz-1
            val skyline=ry+.12*rx+.28*rz+.19
            val mottling=noise(rx*6.0+rz*3,ry*6.0+rz*1.7)+.34*noise(rx*18+rz,ry*11-rz*2)
            val sky=smooth(.12,-.19,skyline+.43*(mottling-.56))
            val fres=.054+.90*sq(sq(1-nz))
            val refl=mix(0x0b1520,0xb2dce8,sky)
            water=mix(water,refl,fres+.15*sky)
            val jitter=.037*fold+.037*sin(.0036*xa)
            val key=sq((u+.364-.25*(v+.535)-jitter)/.183)+sq((v+.53+.39*(u+.364)+tilt*.045-.03)/.084)
            val second=sq((u+.11-jitter)/.051)+sq((v+.641+tilt*.045-.03)/.046)
            val glow=(1.0/(1+.57*key))*1.34+.28/(1+second)
            val spec=smooth(1.15,.79,key)+.88*smooth(1.0,.58,second)
            val flare=(.84+.16*cos(33*across))*smooth(.093,.0,abs(rim-.812))*smooth(.52,.85,light)
            val crescent=smooth(.029,.0,abs(.94-rim))*smooth(.30,.84,-light+.27*across)
            val edge=smooth(.035,.0,abs(1-rim))*smooth(.2,.7,light-.41*across)
            val thin=smooth(.039,.0,abs(.887-rim))*smooth(.8,1.0,-across-.44*light)
            water=add(water,0xc4edff,glow*.72+spec*1.2+thin*.81+crescent*.93+edge*.81)
            water=add(water,0xfff7d6,flare*.86+.36*caustic)
            val alpha=smooth(pixel*.72,-pixel*.72,d)
            c.px[k]=mix(base,water,alpha)
        }
    }
    fun beads(c:Canvas){
        // Satellites are attached to the moving wing and stay clear of the rolling lane.
        val pinned=mutableListOf<Pair<V,Double>>()
        for(i in 1..119){
            val p=V(rand(i,2)*1940,rand(i,3)*1080)
            val r=5.0+35*sq(sq(rand(i,4)))
            if(abs((p-V(255.0,204.0)).dot(roll.perp()))<235+r) continue
            if(pinned.any{(q,s)->(q-p).len()<r+s+7.0}) continue
            pinned.add(p to r)
            drop(c,anchor(p),r,1+.069*rand(i,6),.51)
        }
        val r0=160.0;val rA=93.0;val rB=116.0
        val q0=smooth(2.0,2.45,t);val q1=smooth(3.5,4.01,t)
        val r=Math.cbrt(r0*r0*r0+q0*rA*rA*rA+q1*rB*rB*rB)
        val p=anchor(pos(t))
        fun spring(time:Double):Double{
            val a=max(0.0,t-time)
            return sin(a*19.6)*exp(-a*3.87)
        }
        val bounce=spring(2.23)+spring(3.78)
        val shape=1.039+.017*sin(8.1*t)+.171*bounce
        val tilt=.487+.076*sin(4.11*t)+bounce*.31
        if(t<2.52){
            drop(c,anchor(point(1)),rB,1.018,.53)
            val other=anchor(lerp(point(0),pos(t),q0))
            drop(c,p,r,shape,tilt,other,rA*(1-q0*.71),.01+smooth(1.94,2.21,t)*74)
        }else if(t<4.10){
            val other=anchor(lerp(point(1),pos(t),q1))
            drop(c,p,r,shape,tilt,other,rB*(1-q1*.69),.01+smooth(3.44,3.72,t)*94)
        }else drop(c,p,r,shape,tilt)
    }
    private fun down(a:Canvas):Canvas{
        val b=Canvas(max(1,(a.w+1)/2),max(1,(a.h+1)/2))
        for(y in 0 until b.h)for(x in 0 until b.w){
            val k=y*2*a.w+x*2;val m=if(x*2<a.w-1)1 else 0;val n=if(y*2<a.h-1)a.w else 0
            b.px[y*b.w+x]=mix(mix(a.px[k],a.px[k+m],.5),mix(a.px[k+n],a.px[k+m+n],.5),.5)
        }
        return b
    }
    fun focus(c:Canvas){
        val half=down(c); val quarter=down(half);val eighth=down(quarter)
        val p=anchor(pos(t))
        for(y in 0 until c.h) for(x in 0 until c.w){
            val k=y*c.w+x
            val a=(x+.5)/c.sx-p.x;val b=(y+.5)/c.sy-p.y
            val across=-.436*a+.9*b
            val focus=clamp((abs(across)-162.0)*.00223+.0004*abs(a),0.0,1.54)
            val depth=sq(focus)*6.9*density
            var color=c.px[k]
            if(depth>.01){
                fun get(m:Canvas,f:Int)=m.sample((x+.5)/f-.5,(y+.5)/f-.5)
                color=when{
                    depth<1.65 ->mix(color,get(half,2),depth/1.65)
                    depth<3.6 ->mix(get(half,2),get(quarter,4),(depth-1.65)/1.95)
                    else ->mix(get(quarter,4),get(eighth,8),(depth-3.6)/4.4)
                }
            }
            val fade=1.103-.227*sq(x/(c.w*.5)-1)-.198*sq(y/(c.h*.5)-1)-.113*focus
            val grain=2.9*(rand(x,y)-.5)
            c.px[k]=light(color,fade,grain)
        }
    }
    fun paint(c:Canvas){
        for(j in 0 until c.h)for(i in 0 until c.w)c.px[j*c.w+i]=thread((i+.5)/c.sx,(j+.5)/c.sy)
        beads(c)
        focus(c)
    }
}
fun scene(c:Canvas,t:Double)=Wing(t,c.sx).paint(c)
