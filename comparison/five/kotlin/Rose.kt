import java.awt.*
import java.awt.geom.*
import kotlin.math.*

private const val ox=960.0
private const val oy=828.0
private const val silk=0xad0926
private const val wine=0x510d26
private const val shadow=0x31172a
private const val gilt=0xe79f32
private const val straw=0xffea90
private const val azure=0x275164
private const val turquoise=0x12817a
private const val bone=0xffe1ac
private const val skin=0xbc623c
private const val flesh=0xffbd7b
private const val umber=0x79312d
private const val hair=0x251526
private fun v(x:Number,y:Number)=V(x.toDouble(),y.toDouble())
private fun V.shift(x:Double=.0,y:Double=.0)=V(this.x+x,this.y+y)
private fun longitudinal(a:V,b:V,c:Int,d:Int)=grad(a.x,a.y,b.x,b.y,c,d)
private fun Graphics2D.box(x:Double,y:Double,w:Double,h:Double,color:Int,opacity:Double=1.0){
    fill(rect(x,y,w,h),color,opacity)
}
private fun Graphics2D.piping(a:V,b:V,w:Double){
    rule(a,b,0x86451a,w+1.8)
    rule(a,b,gilt,w)
    rule(a.shift(.0,-.6),b.shift(.0,-.6),straw,w*.41)
}
private fun Graphics2D.rose(x:Double,y:Double,r:Double,k:Int,detailed:Boolean=false){
    val hue=intArrayOf(0xca1531,0xed392d,0xae0934,0xe44261)[abs(k)%4]
    fill(oval(x,y,r,r*.89),0x6e142b)
    val count=if(detailed)17 else 6
    for(i in 0 until count){
        val phi=i*2.4+k*.7
        val a=r*(.62-.51*i/count)
        val p=V(x,y)+dir(phi)*a
        val color=mix(hue,0xffbaa0,.49*rand(i,k))
        if(detailed){
            val u=dir(phi)
            val n=u.perp()
            val shape=path{m(p-n*a*.92);q(p+u*(r*.92),p+n*a);q(p+u*(r*.09),p-n*a*.92);closePath()}
            fill(shape,color)
            line(shape,0xffb288,.62,.64)
        }else fill(oval(p.x,p.y,r*.42,r*.35),color)
    }
}
private fun Graphics2D.leaf(a:V,b:V,k:Double,c:Int){
    val v=(b-a).perp()
    fill(path{m(a);q(lerp(a,b,.48)+v*k,b);q(lerp(a,b,.62)-v*k,a);closePath()},c)
}
private fun Graphics2D.star(x:Double,y:Double,r:Double,n:Int,c:Int,k:Double=.61){
    val p=path{}
    for(j in 0 until n*2){
        val q=V(x,y)+dir(j*Math.PI/n)*r*(if(j%2==0)1.0 else k)
        if(j==0)p.m(q)else p.l(q)
    }
    p.closePath()
    fill(p,c)
}
private fun Graphics2D.capital(x:Double,y:Double,s:Double){
    layer{
        translate(x,y);scale(s,s)
        fill(poly(v(-32,-9),v(32,-9),v(21,11),v(-21,11)),grad(-30.0,.0,27.0,.0,0xffefc4,0xbc7f50))
        for(i in -2..2){
            fill(oval(i*10.8,-3.0,5.6,6.3),0xaa633f)
            fill(oval(i*10.8,-3.7,4.5,4.6),bone)
            fill(oval(i*10.8,-2.8,2.4,3.2),turquoise)
        }
        for(i in 0..2){
            box(-33.0-i*2,-8-i*5.0,66+i*4.0,5.0,if(i==1)0xb47146 else bone)
            box(-23.0+i,10+i*3.0,46-i*2.0,3.0,if(i==1)0xaa6945 else 0xffd190)
        }
    }
}
private fun Graphics2D.column(x:Double,top:Double,bottom:Double,s:Double){
    val r=s*19
    fill(rect(x-r,top,2*r,bottom-top),grad(x-r,top,x+r,top,0xffedc7,0xbc7756))
    box(x-r,top,5*s,bottom-top,0xfff5df,.79)
    box(x+3*s,top,3*s,bottom-top,0xa95d40,.41)
    for(i in 0..5)box(x-r+s*i*7.1,top+4*s,s,bottom-top-23*s,0x77462c,.27)
    for(i in 0..4){
        val y=bottom-(24-i*5.0)*s
        val w=r+s*(3+1.7*i)
        fill(rect(x-w,y,w*2,5*s),grad(x-w,y,x+w,y,if(i%2==0)bone else 0xe39d65,if(i%2==0)0xa66547 else 0x8d4831))
    }
    val y=bottom-68*s
    box(x-r,y,r*2,43*s,azure)
    for(i in -1..1)for(j in 0..3){
        star(x+i*11*s,y+(j*10+6)*s,5.4*s,8,if((i+j)%2==0)0x48b4a4 else 0xffbf70)
    }
    for(j in 0..2)box(x-r-2*s,y+(j-1)*4*s,r*2+4*s,4*s,if(j==1)gilt else bone)
    capital(x,top,s)
}
private fun courtEdge(x:Double)=562+max(0.0,abs(x-960)-354)*.44
private class Court(val c:Canvas){
    fun Graphics2D.garden(){
        fill(rect(.0,.0,1920.0,1080.0),grad(.0,.0,.0,594.0,0x79c5d9,0xffe8b2))
        fill(rect(432.0,206.0,1095.0,381.0),grad(.0,206.0,.0,549.0,0xffe7bb,0xc38055))
        for(i in 0..18){
            val x=469+i*57.0
            val y=220.0+31*rand(i,3)
            box(x,y-62,36.0,90.0,0xffe5aa)
            box(x+4,y-55,11.0,12.0,0xb16435,.58)
            val frame=path{m(V(x,y+224));l(V(x,y+89));c(V(x,y+58),V(x+28,y+56),V(x+47,y+89));l(V(x+47,y+224));closePath()}
            fill(frame,grad(x,y,x,y+229,0x9a5845,0xb7a479))
            line(frame,0xffce83,3.0)
        }
        for(i in 0..46){
            val x=470+i*22.0;val y=rand(i,17)*114+349
            fill(oval(x,y,41.0,57.0),mix(0x416241,0xa2a258,rand(i,18)))
        }
        fill(rect(500.0,373.0,934.0,161.0),grad(.0,375.0,.0,484.0,0xe9c185,0xffecb6,.0,.66))
        for(s in listOf(-1,1)){
            val u=960+s*184.0
            box(u-4,281.0,8.0,232.0,0x987047)
            for(i in 0..10){
                val a=i*TAU/11
                val edge=v(u+117*cos(a),284+79*sin(a)+41)
                val start=v(u,281)
                val bend=v(u+82*cos(a),233+82*sin(a))
                line(path{m(start);q(bend,edge)},0x547749,2.0)
                for(j in 0..18){
                    val v=j/19.0
                    val p=lerp(lerp(start,bend,v),lerp(bend,edge,v),v)
                    leaf(p,p+V(sin(a+v)*18,19+23*rand(i,j)),.17,0x4b704e)
                }
            }
        }
        fill(rect(478.0,.0,990.0,545.0),grad(630.0,148.0,1200.0,415.0,0xffe7b3,0xffe7a5,.36,.53))
        for(i in 0..4){
            val x=734+i*113.0
            fill(rect(x,452.0,99.0,91.0),grad(x,453.0,x+91,519.0,0xe5af6e,0xf7db94))
            for(j in 0..5)star(x+8+j*16,470.0,7.1,8,0x8a7b4e)
        }
        fill(rect(617.0,491.0,701.0,90.0),grad(619.0,490.0,1120.0,523.0,0xf4be78,0xffffd2))
    }
    // Arch rings are tessellated between two projected curves. Every alternate
    // voussoir is dark terracotta. Side bays recede towards a shared horizon.
    fun Graphics2D.arcade(section:(Double,Double)->V,count:Int,scale:Double,shade:Double){
        fun panel(a:Double,b:Double,i:Int,n:Int,color:Int){
            val shape=path{
                for(j in 0..5){
                    val p=section(a,Math.PI*(i+j*.2)/n)
                    if(j==0)m(p)else l(p)
                }
                for(j in 5 downTo 0)l(section(b,Math.PI*(i+j*.2)/n))
                closePath()
            }
            fill(shape,light(color,shade));line(shape,light(color,shade),.72)
        }
        val arch=path{
            m(section(1.0,0.0))
            for(i in 1..80)l(section(1.0,Math.PI*i/80))
            l(section(1.0,Math.PI).shift(.0,-920.0))
            l(section(1.0,.0).shift(.0,-920.0))
            closePath()
        }
        fill(arch,grad(601.0,103.0,1302.0,327.0,light(0xffdd9b,shade),light(0xd59364,shade)))
        for(i in 0 until count){
            panel(.924,1.0,i,count,if(i%2==0)0x874532 else 0xb96745)
            panel(1.0,1.212,i,count,if(i%2==0)0xa2382d else 0xffe2a9)
            panel(1.221,1.275,i,count,if(i%2==0)0x965136 else 0xb36d48)
            val med=section(1.245,Math.PI*(i+.5)/count)
            fill(oval(med.x,med.y,2.9*scale),0xf7bc74)
        }
        for((r,color)in listOf(.918 to 0x632f28,1.0 to 0xffe3ac,1.216 to 0xffca86,1.293 to 0x853a2d,1.322 to 0xffdf9e)){
            val rim=path{m(section(r,.0));for(j in 1..81)l(section(r,Math.PI*j/81))}
            line(rim,light(color,shade),2.36*scale)
        }
    }
    fun Graphics2D.back(){
        for(depth in 0..2){
            val z=doubleArrayOf(.64,.806,1.0)[depth]
            val radius=337*z
            val bottom=407+155*z
            val top=407-89*z
            val curve={r:Double,a:Double -> V(960+radius*r*cos(a),top-((.86*r+.14)*238*z)*sin(a))}
            arcade(curve,39,z,.91+.06*depth)
            for(sign in listOf(-1,1)){
                val x=960+sign*radius
                val w=(86-22*depth)*z
                box(min(x,x+w*sign),top,w,bottom-top,0xc98458)
                column(x,top,bottom,z)
            }
            box(ox-radius,bottom-5,2*radius,6.0,0xdc995c)
            box(ox-radius,bottom-3,2*radius,3.0,bone)
        }
        fill(rect(594.0,42.0,731.0,519.0),grad(624.0,233.0,1240.0,268.0,0xfce3a8,0xffdf9f,.24,.09))
    }
    fun Graphics2D.lantern(x:Double,y:Double,s:Double){
        layer{
            translate(x,y);scale(s,s)
            rule(v(0,-28),v(0,-432),0x714330,2.2)
            for(i in 0..5)line(oval(.0,-38.0-i*9,2.4,5.52),0x8d4d2b,1.23)
            fill(poly(v(-17,-27),v(0,-48),v(17,-27),v(15,17),v(0,41),v(-15,17)),0x602e26)
            for(i in 0..2){
                val u=i*10.0-14
                fill(rect(u,-24.0,8.6,41.0),grad(u,17.0,u,-24.0,0xdf7529,0xffdb65))
                for(j in 0..3)star(u+4,-19.0+j*10,3.6,6,0xffecac)
            }
            for(i in listOf(-26,19))piping(v(-20,i),v(20,i),3.1)
            star(.0,-40.0,7.0,8,gilt)
            fill(oval(.0,45.0,4.5,7.3),gilt)
        }
    }
    fun Graphics2D.side(sign:Int){
        val depths=doubleArrayOf(.99,1.376,1.994,3.16)
        for(i in 0..2){
            val a=depths[i];val b=depths[i+1]
            val l=960+sign*355*a;val r=960+sign*355*b
            val z=(a+b)*.5
            val sill=poly(v(l,-20),v(r,-20),V(r,407+155*b),V(l,407+155*a))
            fill(sill,grad(l,161.0,r,562.0,0x422232,0xa8613a))
            val k=if(sign<0)0x236362 else 0x173643
            for(j in 0..16){
                val d=lerp(a,b,j/16.0)
                val x=960+sign*355*d
                val y=407+151*d
                box(x,-20.0,abs(l-r)*.068,y+20,k)
                rule(V(x,155.0),V(x,y),0x7ba998,1.68,.36)
                for(m in 0..7){
                    val cy=407+(m*25-73)*d
                    star(x,cy,4.7*d,8,if(j%2==0)0xb57d45 else 0x40776e)
                }
            }
            val curve={f:Double,phi:Double ->
                val d=lerp(a,b,.5-.5*cos(phi)*f)
                V(960+sign*355*d,407-(89+104*f*sin(phi))*d)
            }
            arcade(curve,21,z,if(sign>0).95 else .84)
            lantern((l+r)/2,407-71*z,.67*z)
            column(l,407-89*a,407+155*a,a)
            column(r,407-89*b,407+155*b,b)
        }
    }
    fun Graphics2D.branches(){
        for(side in listOf(-1,1)){
            for(i in 0..12){
                val k=i+side*73
                val x=960+side*(466+rand(i,41)*526)
                val y=400+rand(k,942)*156
                val u=960+side*(463+rand(k,12)*544)
                val h=174+rand(k,22)*296
                val top=V(u,y-h)
                val root=V(x,courtEdge(x)-5)
                val a=V(x+(u-x)*.12,y-h*.39)
                val b=V(u+side*125,y-h*.7)
                line(path{m(root);c(a,b,top)},0x31362a,3.51)
                for(j in 0..53){
                    val t=(j+.3)/54
                    val p=bez(root,a,b,top,t)
                    val q=p+dir(rand(k*41+j,31)*TAU)*(17+rand(k*11+j,32)*37)
                    val tone=mix(0x123c35,0x89964b,rand(k*37+j,41))
                    leaf(p,q,.32,tone)
                    if(j%7==2 && rand(k,j)>.38)rose(q.x,q.y,5.0+8*rand(k,j+77),j+k)
                }
            }
            for(i in 0..32){
                val x=960+side*(326+rand(i,side+5)*677)
                val y=courtEdge(x)-22
                val s=.61+rand(i,side)*1.06
                fill(oval(x,y-26*s,59*s,53*s),0x214434)
                for(j in 0..94){
                    val a=rand(i*13+j,7)*TAU
                    val p=V(x,y-24*s)+V(cos(a),-abs(sin(a)))*(rand(i*7+j,8)*78*s)
                    val q=p+dir(a+rand(i,j))*(22*s)
                    leaf(p,q,.42,mix(0x103c38,0xa9ad51,rand(i*17+j,55)))
                    if(j%9==2)rose(p.x,p.y,6.0+5*s,i*17+j)
                }
            }
            for(i in 0..13){
                val x=960+side*(174+i*61.0)
                val v=V(x,-32.0)
                val d=V(x+side*(36+120*rand(i,1)),21+99*rand(i,7))
                val c=V(x+side*62,59+12*rand(i,8))
                line(path{m(v);q(c,d)},0x33412c,3.4)
                for(j in 0..36){
                    val u=j/36.0
                    val p=lerp(lerp(v,c,u),lerp(c,d,u),u)
                    val q=p+dir(rand(i*99+j,3)*TAU)*(12+36*rand(i,j))
                    leaf(p,q,.31,mix(0x174134,0x92ab4d,rand(i*149+j,5)))
                    if(j%13==0)rose(p.x,p.y,9.4+3*rand(i,j),i*13+j)
                }
            }
        }
    }
    fun prepare(){
        c.draw{
            garden()
            back()
            side(-1);side(1)
            branches()
        }
        val src=c.px.clone()
        // A short depth of field softens the distant stone and foliage.
        for(j in 0 until c.h)for(i in 0 until c.w){
            val x=(i+.5)/c.sx;val y=(j+.5)/c.sy
            if(y>courtEdge(x))continue
            val depth=1.0-.61*abs(x-960)/960
            val r=(.29+1.93*depth)*c.sx
            val p=mix(c.sample(i-r,j+.45*r,src),c.sample(i+r,j-.45*r,src),.5)
            val q=mix(c.sample(i-.45*r,j-r,src),c.sample(i+.45*r,j+r,src),.5)
            val base=mix(src[j*c.w+i],mix(p,q,.5),.75)
            val haze=.083+.17*depth
            c.px[j*c.w+i]=mix(base,0xffebc9,haze)
        }
    }
}

private data class D(val x:Double,val h:Double,val z:Double){
    operator fun plus(v:D)=D(x+v.x,h+v.h,z+v.z)
    operator fun minus(v:D)=D(x-v.x,h-v.h,z-v.z)
    operator fun times(a:Double)=D(x*a,h*a,z*a)
    fun dot(v:D)=x*v.x+h*v.h+z*v.z
    fun cross(v:D)=D(h*v.z-z*v.h,z*v.x-x*v.z,x*v.h-h*v.x)
    fun length()=sqrt(dot(this))
    fun unit()=this*(1/max(.0001,length()))
    fun rotate(a:Double)=D(x*cos(a)+z*sin(a),h,z*cos(a)-x*sin(a))
    fun screen():V{
        val k=4480/(4480-z)
        return V(ox+x*k,oy+(.261*z-h)*k)
    }
}
private fun position(a:D,b:D,s:Double)=a+(b-a)*s
private fun spin(t:Double):Double{
    val u=clamp((t-1.5)/3)
    val d=.151
    val a=when{
        u<d->.5*u*u/d
        u>1-d->(1-d)-.5*sq(1-u)/d
        else->u-.5*d
    }
    return 2*TAU*a/(1-d)
}
private class Pose(val t:Double){
    val angle=spin(t)
    val before=smooth(.0,.91,t)*smooth(1.49,.86,t)
    val rise=smooth(1.31,1.85,t)*smooth(4.95,4.34,t)
    val flare=smooth(1.421,2.31,t)*smooth(5.63,4.31,t)
    val breath=1.7*sin(t*3.1)
    val lift=rise*13.2-9.1*before+2.1*cos(2*angle)+breath
    val weight=7+8*before+8*smooth(4.7,5.8,t)
    val waist=D(weight,401+lift,-3.5).rotate(angle)
    val shoulders=D(-8*before+2.0+7.6*sin(2.24*t),533+lift+breath,3.0).rotate(angle)
    val tilt=.046*sin(t*1.32)+.038*rise*sin(angle)
    val face=angle-.75*sin(angle)-.28*before+.19*smooth(4.51,4.99,t)*smooth(5.54,5.0,t)
    val head=shoulders+D(5*sin(t*1.48),79+1.91*breath,4.0).rotate(face)
    fun local(x:Double,h:Double,z:Double)=D(x,h,z).rotate(angle)
}
private class Fabric(val w:Int,val h:Int){
    // Only the region swept by the skirt is supersampled. Depth increases
    // towards the lens, which lets the legs appear between the two hems.
    val ss=if(w<930)3 else 2
    val sx=w/1920.0*ss;val sy=h/1080.0*ss
    val x0=(384*sx/ss).toInt();val y0=(267*sy/ss).toInt()
    val rasterWidth=(ceil(1180*sx/ss).toInt()).coerceAtMost(w-x0)*ss
    val rasterHeight=(ceil(629*sy/ss).toInt()).coerceAtMost(h-y0)*ss
    val depth=FloatArray(rasterWidth*rasterHeight)
    val tone=IntArray(rasterWidth*rasterHeight)
    val light=D(-.63,.73,.49).unit()
    val halfway=(light+D(.0,.21,1.0)).unit()
    data class Vertex(val x:Double,val y:Double,val z:Double,val red:Double,val green:Double,val blue:Double)
    fun triangle(a:Vertex,b:Vertex,c:Vertex){
        val xMin=max(0,ceil(min(a.x,min(b.x,c.x))-.5).toInt())
        val xMax=min(rasterWidth-1,floor(max(a.x,max(b.x,c.x))-.5).toInt())
        val yMin=max(0,ceil(min(a.y,min(b.y,c.y))-.5).toInt())
        val yMax=min(rasterHeight-1,floor(max(a.y,max(b.y,c.y))-.5).toInt())
        if(xMin>xMax || yMin>yMax)return
        val ax=b.x-a.x;val ay=b.y-a.y
        val bx=c.x-a.x;val by=c.y-a.y
        val det=ax*by-ay*bx
        if(abs(det)<1e-8)return
        val k=1.0/det
        for(j in yMin..yMax){
            val y=j+.5-a.y
            for(i in xMin..xMax){
                val x=i+.5-a.x
                val p=(x*by-y*bx)*k
                val q=(y*ax-x*ay)*k
                if(p<-.000001||q<-.000001||p+q>1.000001)continue
                val r=1-p-q
                val z=a.z*r+b.z*p+c.z*q
                val index=j*rasterWidth+i
                if(z<=depth[index])continue
                depth[index]=z.toFloat()
                tone[index]=rgb(a.red*r+b.red*p+c.red*q,a.green*r+b.green*p+c.green*q,a.blue*r+b.blue*p+c.blue*q)
            }
        }
    }
    fun cloth(pose:Pose){
        depth.fill(-10000f)
        val t=pose.t;val f=pose.flare
        val beta=.303+.879*f
        val length=322+59*f
        val drop=length*cos(beta);val spread=length*sin(beta)
        val radius=52.0
        val n=336
        val settle=max(.0,t-4.48)
        val after=sin(11.5*settle)*exp(-2.37*settle)
        for(tier in 0..4){
            val tabs=if(tier==0)DoubleArray(24){it/23.0}else doubleArrayOf(.0,.11,.21,.3,.39,.48,.57,.66,.73,.8,.86,.882,.904,.916,.937,.956,.97,.984,1.0)
            val start=if(tier==0 || tier==1).0 else .106+(tier-1)*.201
            val end=if(tier==0).872 else .388+(tier-1)*.204
            val bands=Array(tabs.size){j->
                val u=tabs[j]
                val v=lerp(start,end,u)
                val phase=spin(t-.143*v)+.39*after*v+.16*sin(t*2.35-3.8*v)*v
                val lift=if(tier>0)smooth(.0,.99,u)else .0
                val radial=if(tier==0).0 else (27+3*f)*lift
                val extra=if(tier==0).0 else (5.3+22*f)*lift
                val f1=sq(v)*f
                Array(n){i->
                    val a=TAU*i/n
                    val world=a+phase+.048*f1*sin(5*a+4*v)
                    val fold=sin(13*a+2.9*v-.46*t)
                    val gather=sin(23*a-1.1*v+1.1*fold+1.31*t+.9*tier)
                    val swell=sin(4*a-2.5*t+2.14*v)+.49*cos(7*a+3.1*t-1.8*v)+.46*sin(2*a+4.2*v+.79*t)
                    val liftR=(9.5+6.2*f)*v*fold+(5.7+3.1*f)*gather*lift
                    val offsetY=lift*((7.1+1.8*f)*gather+3.2*sin(38*a+2.3*v+t))
                    val r=radius+spread*v+14*v*v+liftR+radial+swelling(f,after,v,swell)
                    val height=pose.waist.h-drop*v+extra+offsetY+(7.6+18.7*f)*v*v*swell+18*after*v
                    val x=pose.waist.x*(1-.66*v)+r*sin(world)
                    val z=pose.waist.z+r*cos(world)*(.76+.24*smooth(.0,.37,v))
                    D(x,height,z)
                }
            }
            for(j in 0 until tabs.lastIndex){
                val mid=(tabs[j]+tabs[j+1])*.5
                val gold=if(tier==0)0 else if(mid>.958)2 else if(mid>.882 && mid<.905)1 else 0
                fun ring(index:Int):Array<Vertex>{
                    val u=tabs[index]
                    val v=lerp(start,end,u)
                    return Array(n){i->
                        val p=bands[index][i]
                        val dt=bands[index][(i+1)%n]-bands[index][(i+n-1)%n]
                        val ds=bands[min(index+1,bands.lastIndex)][i]-bands[max(index-1,0)][i]
                        val normal=ds.cross(dt).unit()
                        val view=normal.z+.23*normal.h
                        val exterior=view>=0
                        val front=if(exterior)normal else normal*(-1.0)
                        val lit=clamp(front.dot(light)*.79+.22)
                        val spec=sq(sq(sq(sq(clamp(front.dot(halfway))))))
                        val rim=sq(1-clamp(abs(view)))
                        val reflect=clamp(.38+.52*lit+.17*rim+.46*spec)
                        val ao=if(tier==0) .68+.20*(1-v) else if(tier==1).81+.19*smooth(.0,.48,u) else .36+.64*smooth(.0,.64,u)
                        val levels=ao*(if(exterior)1.0 else .66)
                        val hue=sin(i*TAU*9/n+.15*t)
                        val color=if(tier>0 && mid>.828 && mid<.86 && i%4==0){
                            mix(0xba5720,0xffb546,reflect*.83)
                        }else if(gold==0){
                            val shine=(.06+.72*lit+.13*rim+.067*hue)*levels
                            val fire=mix(0x39001a,0xe61b2c,shine)
                            add(fire,0xff9260,(.41*spec+.13*rim)*levels)
                        }else{
                            val goldBase=mix(0x7e310d,0xffbd41,reflect*.87)
                            val sparkle=if(gold==2).63*spec+.19*rim+.14*hue else .18*rim
                            add(goldBase,0xffeda3,.09+sparkle)
                        }
                        val q=p.screen()
                        Vertex(q.x*sx-x0*ss,q.y*sy-y0*ss,p.z,red(color).toDouble(),green(color).toDouble(),blue(color).toDouble())
                    }
                }
                val low=ring(j);val high=ring(j+1)
                for(i in low.indices){
                    val k=(i+1)%n
                    triangle(low[i],high[i],low[k])
                    triangle(high[k],low[k],high[i])
                }
            }
        }
    }
    fun swelling(f:Double,after:Double,v:Double,swell:Double)=(5.4+14*f+4*after)*sq(v)*swell
    fun composite(c:Canvas,front:Boolean){
        for(j in 0 until rasterHeight/ss)for(i in 0 until rasterWidth/ss){
            var r=0;var g=0;var b=0;var count=0
            for(k in 0 until ss)for(l in 0 until ss){
                val idx=(ss*j+k)*rasterWidth+ss*i+l
                val near=depth[idx]
                if(near< -9900 || ((near>=0)!=front))continue
                count++
                val col=tone[idx]
                r+=red(col);g+=green(col);b+=blue(col)
            }
            if(count==0)continue
            val idx=(j+y0)*w+i+x0
            val n=ss*ss-count
            val d=c.px[idx]
            val inv=1.0/(ss*ss)
            c.px[idx]=rgb((r+red(d)*n)*inv,(g+green(d)*n)*inv,(b+blue(d)*n)*inv)
        }
    }
}

private class Dancer(val p:Pose,val fabric:Fabric){
    val t=p.t
    val axis=p.angle
    val drop=p.rise
    val release=smooth(4.49,5.72,t)
    val welcome=smooth(4.87,5.86,t)
    val swell=sin(Math.PI*clamp((t-1.5)/3))
    val shoulders=p.shoulders.screen()
    val waist=p.waist.screen()
    val head=p.head.screen()
    fun Graphics2D.taper(a:V,b:V,ra:Double,rb:Double,belly:Double,k:Double=1.0){
        val dir=(b-a).unit()
        val n=dir.perp()
        val drop=lerp(a,b,.38)
        val shape=path{
            m(a+n*ra)
            c(lerp(a,b,.29)+n*belly,lerp(a,b,.61)+n*(.8*belly+.2*rb),b+n*rb)
            c(b+n*rb+dir*(rb*1.31),b-n*rb+dir*(rb*1.31),b-n*rb)
            c(lerp(a,b,.65)-n*(.47*belly+.53*rb),lerp(a,b,.39)-n*belly,a-n*ra)
            c(a-n*ra-dir*(1.31*ra),a+n*ra-dir*(1.31*ra),a+n*ra);closePath()
        }
        val sun=if(n.x+.51*n.y<0)1 else -1
        val rim=n*(sun*belly)
        fill(shape,longitudinal(drop-rim,drop+rim,light(0x84352c,k),light(0xffbd7b,k)))
        line(shape,0x642427,.96,.21)
        val q0=a+n*(.63*ra*sun);val q1=b+n*(.57*rb*sun)
        line(path{m(q0);q(drop+rim*.88,q1)},0xffdb92,1.16,.49*k)
    }
    fun Graphics2D.shoe(toe:D,angle:Double,ankle:D,free:Boolean){
        val tip=toe.screen()
        val joint=ankle.screen()
        val forward=D(.0,.0,1.0).rotate(angle)
        val heel=ankle-forward*12.0
        val lift=if(free)7.0+23*drop else 14.0+11*drop
        val end=(heel+D(.0,-lift,.0)).screen()
        val co=cos(angle);val si=sin(angle)
        val footTop=joint.shift(.0,-4.0)
        val width=12.2*abs(co)+5.5*abs(si)
        val body=path{
            m(footTop.shift(-10.3))
            c(joint.shift(-13.0,11.0),tip.shift(-width,-12.0),tip.shift(-width,0.0))
            q(tip.shift(.0,3.0),tip.shift(width,.0))
            c(tip.shift(width+3,-11.0),joint.shift(13.0,14.0),footTop.shift(10.1))
            q(joint.shift(.0,6.0),footTop.shift(-10.3))
        }
        rule(heel.screen(),end,wine,8.3)
        fill(body,grad(joint.x-13,joint.y,joint.x+12,tip.y,0xb30b25,0x47162b))
        line(body,wine,1.24)
        val strap=lerp(joint,tip,.36)
        rule(strap.shift(-width*.79,-2.8),strap.shift(width*.76,2.8),gilt,2.0)
        fill(oval(strap.x,strap.y,2.93),straw)
        line(path{m(tip.shift(-width,.0));q(tip.shift(.0,3.0),tip.shift(width,.0))},gilt,1.41)
    }
    fun Graphics2D.leg(sign:Int){
        val free=sign>0
        val legFlex=if(free)drop else .0
        val angle=axis+(if(free).79 else -.19)
        val toe=if(free)D(112-73*legFlex,94*legFlex,-45-27*legFlex).rotate(axis)
            else D(.0,.0,.0)
        val ankle=toe+D(.0,24+13*drop+6*legFlex,-26+9*drop).rotate(angle)
        val hip=p.waist+p.local(sign*29.0,-55.0,.0)
        val line=ankle-hip
        val along=line.unit()
        val forward=p.local(sign*.24,.0,1.0)
        val direction=(forward-along*forward.dot(along)).unit()
        val bend=sqrt(max(24.0,sq(163.0)-sq(line.length()*.5)))
        val knee=position(hip,ankle,.495)+direction*bend
        val k=if(free).84 else .95
        taper(hip.screen(),knee.screen(),31.3,18.31,27.4,k)
        taper(knee.screen(),ankle.screen(),17.6,10.31,22.7,k)
        shoe(toe,angle,ankle,free)
    }
    data class Arm(val sign:Int,val sh:D,val el:D,val wr:D,val hand:V,val behind:Boolean)
    fun arm(sign:Int):Arm{
        val l=sign.toDouble()
        val start=t+.094*l
        val lift=smooth(.02,1.48,start)
        val float=smooth(.18,1.39,start)
        val spread=swell*(.61+.45*cos(axis*.53+1.82*l))
        val upper=lerp(lerp(-1.2,1.046,lift)-1.23*spread,-.24+.078*l,release)
        val fore=lerp(lerp(-.79,2.173,float)-2.25*spread,.385+.092*l,release)
        val shoulder=p.shoulders+p.local(63*l,3+l*66*p.tilt,1.0)
        fun reach(a:Double,len:Double,z:Double):D {
            val norm=sqrt(1-z*z)
            return p.local(l*len*cos(a)*norm,len*sin(a)*norm,z*len)
        }
        val firstZ=.116+.125*sin(t*2.76+l)
        val secondZ=.17+.19*sin(t*2.26+l*1.19)
        val elbow=shoulder+reach(upper,105.0,firstZ)
        val wrist=elbow+reach(fore,94.0,secondZ)
        val bend=.46*sin(t*3.8+l)*(.61+.39*p.rise)
        val handAngle=lerp(fore+bend,if(sign>0).763 else .546,welcome)
        val palm=reach(handAngle,1.0,secondZ+.106)
        val palmDir=V(palm.x,-palm.h+.23*palm.z)
        val behind=shoulder.z< -6
        return Arm(sign,shoulder,elbow,wrist,palmDir,behind)
    }
    fun Graphics2D.hand(a:Arm){
        val wrist=a.wr.screen()
        val d=a.hand.unit()
        val n=d.perp()*a.sign.toDouble()
        val size=.6+.41*clamp(a.hand.len())
        val fan=(.31+.24*sin(t*3.21+a.sign)+.12*(1-drop))*(1-welcome)+welcome
        val knuckles=wrist+d*(21*size)
        val palm=path{
            m(wrist-n*5.82)
            q(wrist+d*11.0-n*10.8,knuckles-n*8.4)
            q(knuckles+d*6.0,knuckles+n*8.6)
            q(wrist+d*9.0+n*9.5,wrist+n*6.0);closePath()
        }
        fill(palm,longitudinal(wrist-n*10.0,wrist+n*10.0,flesh,skin))
        for(i in 0..3){
            val offset=(i-1.5)*4.45
            val root=knuckles+n*offset
            val direction=d.rot((i-1.48)*(.071+.207*fan)*a.sign)
            val len=doubleArrayOf(25.0,28.3,24.1,18.3)[i]*size
            val bend=direction*len
            val end=root+bend+n*(2.3*sin(3.2*t+a.sign)*(1-fan))
            val joint=root+bend*.58-n*(2.89*(1-fan))
            val color=mix(0xf5ad6e,0xb75b3c,i/3.0)
            rule(root,joint,color,4.33)
            rule(joint,end,color,3.61)
            rule(lerp(joint,end,.7),end,0xb7272d,2.28)
        }
        val thumb=wrist+d*(9*size)-n*5.3
        val corner=thumb+d*8.2-n*(6.3+3*fan)
        val tip=corner+d*9.3-n*(2.3+4*fan)
        rule(thumb,corner,flesh,6.16)
        rule(corner,tip,flesh,4.82)
        rule(tip-d*2.3,tip,0xbd3b2c,2.7)
        val along=(wrist-a.el.screen()).unit()
        for(i in 0..2){
            val mid=wrist-along*(i*4.1+2.3)
            piping(mid-along.perp()*8.4,mid+along.perp()*8.4,2.36)
        }
    }
    fun Graphics2D.armDraw(a:Arm){
        val sh=a.sh.screen();val el=a.el.screen();val wr=a.wr.screen()
        val k=if(a.behind).84 else 1.0
        taper(sh,el,17.61,12.4,17.46,k)
        taper(el,wr,12.1,7.11,12.67,k)
        val u=(el-sh).unit();val n=u.perp()
        val tab=sh+(el-sh)*.29
        val cap=path{
            m(sh-n*17.0)
            q(sh-u*31.0,sh+n*19.0)
            q(tab+n*24.0,tab+n*26.0)
            q(tab+u*8.0,tab-n*24.0)
            q(sh-n*23.0,sh-n*17.0)
        }
        fill(cap,longitudinal(sh-n*22.0,sh+n*24.0,0xe7232a,wine))
        for(i in 0..10){
            val z=(i-5)*4.59
            val root=sh+n*(z*.54)
            val tip=tab+n*z+u*(2+4*sin(2.5*i))
            line(path{m(root);q(lerp(root,tip,.58)+n*3.2,tip)},if(i%2==0)0xff7738 else 0x730f2a,2.71,.65)
            fill(oval(tip.x,tip.y,2.6),if(i%2==0)gilt else straw)
        }
        line(path{m(tab+n*25.0);q(tab+u*9.0,tab-n*25.0)},gilt,2.13)
        hand(a)
    }
    fun Graphics2D.bodice(){
        val front=cos(axis)
        val f=abs(front)
        val side=sin(axis)
        val rw=36+9*sq(f)
        val width=39+28*f*f
        val bust=43+17*f*f
        val s=shoulders;val w=waist
        val neck=lerp(s,head,.46)
        val a=s+V(-width,4+width*p.tilt)
        val b=s+V(width,4-width*p.tilt)
        val upper=path{
            m(a);q(s.shift(-59.0,-13.0),s.shift(-25.0,-14.0))
            q(s.shift(-14.0,-21.0),neck.shift(-16.0,-16.0))
            l(neck.shift(15.0,-16.0));q(s.shift(11.0,-19.0),s.shift(28.0,-15.0))
            q(s.shift(61.0,-12.0),b)
            l(s.shift(bust-5,67.0));l(s.shift(-bust+4,67.0));closePath()
        }
        fill(upper,longitudinal(a,b,0xffbc77,0x95382b))
        val neckShade=path{m(neck.shift(-16.0,-3.0));l(neck.shift(18.0,-9.0))
            l(s.shift(15.0,-19.0));q(s.shift(.0,-23.0),neck.shift(-16.0,-3.0))}
        fill(neckShade,0x772f27,.56)
        val notch=V(s.x+side*17,s.y+49+7*front)
        val corset=path{
            m(a);q(s.shift(-width*.6,18.0),notch)
            q(s.shift(width*.58,17.0),b)
            c(s.shift(bust+5,45.0),s.shift(bust+5,58.0),w.shift(rw,4.0))
            q(w.shift(.0,22.0),w.shift(-rw,4.0))
            c(s.shift(-bust-5,65.0),s.shift(-bust-2,41.0),a)
        }
        fill(corset,longitudinal(s.shift(-bust-6.0),s.shift(bust+8),0xd51b23,0x560b25))
        layer{
            clip(corset)
            for(i in 0..16){
                val phi=i*TAU/17+axis
                val z=cos(phi)
                if(z<=.0)continue
                val x=sin(phi)
                val start=s.shift(x*width,13.0)
                val end=w.shift(x*rw,7.0)
                val mid=lerp(s,w,.61).shift(x*(bust+8),.0)
                val seam=path{m(start);q(mid,end)}
                line(seam,if(i%2==0)0xff5729 else 0x390a1c,5.1,z*.32)
                line(seam,0xffb53a,1.26,z*.7)
                for(j in 3..7){
                    val q=j/8.0
                    val g=lerp(lerp(start,mid,q),lerp(mid,end,q),q)
                    fill(oval(g.x,g.y,1.32),straw,z*.71)
                }
            }
        }
        for(side0 in listOf(a,b)){
            val mid=lerp(side0,notch,.51).shift(.0,-10.0)
            val trim=path{m(side0);q(mid,notch)}
            line(trim,0x7f0c21,12.8)
            line(trim,0xd62321,9.4)
            for(i in 0..15){
                val u=i/15.0
                val r=lerp(lerp(side0,mid,u),lerp(mid,notch,u),u)
                fill(oval(r.x,r.y,3.3,5.1),if(i%2==0)0x8d0c1e else 0xef4026)
            }
            line(trim,straw,1.76)
        }
        val pendant=V(s.x+side*11,s.y+10+8*front)
        val chain=path{m(s.shift(-19.0,-15.0));q(lerp(s,pendant,.86).shift(-15.0),pendant);q(lerp(s,pendant,.89).shift(13.0),s.shift(19.0,-16.0))}
        line(chain,0x814426,3.78)
        line(chain,gilt,2.12)
        if(front>0){
            fill(oval(pendant.x,pendant.y+3,4.8,6.9),straw,front)
            fill(oval(pendant.x,pendant.y+3,3.0,4.72),turquoise,front)
        }
    }
    fun Graphics2D.sash(){
        val w=waist
        val r=46.0+5*sq(cos(axis))
        for(i in 0..4){
            val y=w.y-6+i*4.0
            val seam=path{m(V(w.x-r,y));q(V(w.x+2,y+11.4),V(w.x+r,y-2))}
            line(seam,if(i%2==0)gilt else 0x9a261c,4.7)
            if(i%2==0)line(seam,straw,1.2)
        }
        for(i in 0..17){
            val a=i*TAU/18+axis
            if(cos(a)>.0){
                val x=sin(a)
                star(w.x+r*x,w.y+6.4-3.1*x*x,5.0,6,if(i%2==0)0x6f1922 else straw)
            }
        }
    }
    fun Graphics2D.portrait(){
        val phi=p.face
        val s=sin(phi);val f=cos(phi)
        val k=abs(s)
        val side=if(s<0)-1.0 else 1.0
        val show=smooth(-.51,.05,f)
        val tilt=.074*sin(t*1.7)-.059*sin(phi)
        layer{
            translate(head.x,head.y);rotate(tilt)
            val bun=V(-s*32,-29+15*f)
            fill(oval(bun.x,bun.y,25.8,25.0),grad(bun.x-24,bun.y-20,bun.x+18,bun.y+11,0x5c3030,0x1b1424))
            line(oval(bun.x,bun.y,19.1,21.2),0x99583b,1.37,.72)
            fill(oval(-s*3,-5.1,36.8,39.0),grad(-34.0,-17.0,17.0,7.0,0x46242b,0x231329))
            for(i in 0..11){
                val q=i/11.0
                line(path{m(V(-9+26*q,-42.0));q(V(-52+103*q,-26.0),V(-30+61*q,22.0))},0x8f4e38,1.0,.41)
            }
            if(show>.015)layer{
                scale(side,1.0)
                // As the dancer spots, the far side of the face passes behind the hair.
                if(f<.28){
                    val edge=-43+89*smooth(.28,-.51,f)
                    clip(path{m(V(edge,-51.0));c(V(edge-12,-24.0),V(edge-7,19.0),V(edge+7,51.0))
                        l(V(63.0,51.0));l(V(63.0,-53.0));closePath()})
                }
                val chin=V(17*k,40.7-2*k)
                val brow=V(31.0,-5.0)
                val face=path{
                    m(chin)
                    c(V(-28+25*k,35.0),V(-33+22*k,10.0),V(-32+25*k,-6.0))
                    q(V(-31+24*k,-38.0),V(2+18*k,-33.0))
                    q(V(31.0,-32.0),brow)
                    q(V(32+3*k,.0),V(31+7*k*k,7.0))
                    q(V(31+6*k,9.0),V(30.0,11.0))
                    c(V(30.0,26.0),V(26.0,34.0),chin)
                }
                fill(face,grad(-31.0,-8.0,30.0,9.0,if(side>0)flesh else 0x9c402e,if(side>0)0xb45234 else flesh))
                line(face,0x793027,1.01)
                val bangs=path{
                    m(V(-32+24*k,10.0))
                    q(V(-27+17*k,-17.0),V(7+18*k,-26.0))
                    q(V(28.0,-24.0),V(32.0,-10.0))
                    q(V(33.0,-48.0),V(-3.0,-42.0))
                    q(V(-38.0,-42.0),V(-35.0,6.0))
                }
                fill(bangs,hair)
                for(i in 0..4){
                    val x=i*4.3
                    line(path{m(V(3+x*.2+11*k,-39+x*.39));q(V(-34+13*k,-23+x*.6),V(-34+x*.36+16*k,3.0+x*.27))},0xac6042,1.01,.47)
                }
                for(j in listOf(-1,1)){
                    val right=j>0
                    val wi=if(right)clamp(1-1.3*sq(k)) else (1-.28*k)
                    if(wi<.094)continue
                    val x=if(right)13.5+13*k else -13+26*k
                    val y=-.86+2.67*k
                    val blink=1-.90*(exp(-sq((t-.72)/.057))+exp(-sq((t-4.64)/.068)))
                    layer{
                        translate(x,y)
                        scale(wi,1.0)
                        fill(oval(-1.0,12.0,10.3,5.3),0xdb5539,.27)
                        val eye=path{m(v(-8,0));q(v(0,-4.9*blink),v(8,0));q(v(0,5.8*blink),v(-8,0));closePath()}
                        fill(eye,0xffd7a5)
                        fill(oval(.9,.31,2.7,2.95*blink),0x311820)
                        fill(oval(1.72,-.47,.81),0xfff4d1,.87*blink)
                        line(path{m(v(-9,-.8));q(v(.0,-4.33*blink),v(8.6,-.3))},0x301326,1.87)
                        line(path{m(v(-8,-6.8));q(v(-2,-10.3),v(8,-7.7))},0x4d2127,2.21)
                    }
                }
                val nose=V(32*k,11.9)
                line(path{m(nose.shift(-1.3,-11.8));q(nose.shift(-1.7,-4.3),nose.shift(2.51));l(nose.shift(-3.36,1.3))},0x74332b,1.18,.62)
                val mouth=V(23.4*k,22.4)
                layer{
                    translate(mouth.x,mouth.y);scale(1-.49*k,1.0)
                    fill(path{m(v(-9,-1));q(v(-5,-4),v(0,-1.8));q(v(4,-4),v(9,-1))
                        q(v(1,7),v(-9,-1));closePath()},0xb0172b)
                    line(path{m(v(-9,-.6));q(v(.0,.52),v(9,-1))},0x740f25,.81)
                    rule(v(-3,1.4),v(2,1.6),0xff8a71,.92)
                }
                val ear=V(-28+23*k,7.7)
                fill(oval(ear.x,ear.y,5.23,8.15),0xc47148)
            }
            for(sign in listOf(-1,1)){
                val x=sign*(31-20*k)
                val near=if(sign*s<0)1.0 else .61
                val a=V(x,13.0)
                val d=V(x+sin(2*axis+3*t+sign)*3.7,31.0)
                val visibility=if(sign*s>0)1-.93*k else 1.0
                rule(a,d,gilt,2.14,visibility)
                fill(oval(a.x,a.y,3.28),straw,visibility)
                fill(oval(d.x,d.y,3.46,6.04),gilt,visibility)
                fill(oval(d.x,d.y,1.9,3.87),0xfff5a8,near*visibility)
            }
            if(f<0){
                fill(oval(bun.x,bun.y+6,24.0,22.5),hair,smooth(.0,-.37,f))
                for(i in 0..6)line(oval(bun.x+i*.085,bun.y+6,23.0-2.8*i,21.0-2.4*i),0x643036,1.07,smooth(.0,-.39,f))
            }
            val roseX=-31*cos(phi)-20*sin(phi)
            val visible=clamp(.7+.53*sin(phi))
            rose(roseX,-24.0,11.4+4.1*visible,1,true)
            rose(roseX-7,-17.0,7.4,2,true)
        }
    }
    fun draw(c:Canvas){
        fabric.cloth(p)
        fabric.composite(c,false)
        val arms=listOf(arm(-1),arm(1))
        c.draw{
            if(cos(axis)>.0){leg(1);leg(-1)}else{leg(-1);leg(1)}
            for(a in arms)if(a.behind)armDraw(a)
            bodice()
            portrait()
        }
        fabric.composite(c,true)
        c.draw{
            sash()
            for(a in arms)if(!a.behind)armDraw(a)
        }
    }
}
private class Courtyard(val c:Canvas){
    private val stone=Canvas(c.w,c.h).also{Court(it).prepare()}
    private val cloth=Fabric(c.w,c.h)
    private val floor=IntArray(c.px.size)
    private val phase=DoubleArray(c.w*c.h)
    private val rings=listOf(.36,1.39,1.82,2.41,3.01,3.78,4.49,4.93)
    private val start=(550*c.sy).toInt()
    init{
        // Painted tile coordinates live on the ground plane. Rosettes and
        // grout follow its perspective before the layer of water is added.
        for(j in start until c.h)for(i in 0 until c.w){
            val x=(i+.5)/c.sx
            val y=(j+.5)/c.sy
            val k=j*c.w+i
            if(y<courtEdge(x))continue
            val d=(y-407)/421.0
            val u=(x-960)/(d*153)
            val v=(1/d-1)*12.4
            val U=floor(u).toInt();val Z=floor(v).toInt()
            val a=abs(frac(u)-.5);val b=abs(frac(v)-.5)
            val edge=min(.5-a,.5-b)
            val distance=sqrt(a*a+b*b)
            val star=max(a,b)*.53+(a+b)*.24
            val type=abs(U+Z)%2
            val glaze=rand(U,Z)
            var tile=if(type==0)0xf1c38b else 0xf9d99e
            if(edge<.028)tile=if(edge<.012)0x735d4e else 0xa87f51
            if(a+b>.82)tile=if(a+b>.86)0x236474 else 0xebac53
            if(star<.143)tile=if(star<.121)0x9e6d42 else 0xc78b50
            if(distance<.187){
                val r=.141+.027*cos(8*atan2(b,a))
                if(distance<r)tile=if(type==0)0x297885 else 0xb46349
                if(distance<.063)tile=0xfed97e
            }
            val diagonal=(x-960)+(y-827)*2.5
            val left=1-smooth(-618.0,-574.0,diagonal)
            val right=smooth(571.0,604.0,diagonal)
            val field=sin(diagonal*.0151+1.7)
            val foliage=clamp(noise(u*2.8,v*.63)+.38*noise(u*9,v*1.6)-.38)
            val shade=clamp((left+right)*(.51+.53*foliage)+.36*smooth(.53,.86,field)*smooth(237.0,702.0,abs(diagonal)))
            floor[k]=mix(light(tile,.93+.14*glaze),0x35485b,shade*.71)
        }
    }
    fun ripples(p:Pose){
        stone.px.copyInto(c.px)
        val t=p.t
        val radius=188+208*p.flare
        val ring=DoubleArray(1804)
        for(r in ring.indices){
            var v=.0
            for((i,birth) in rings.withIndex()){
                val dt=t-birth
                if(dt<=.0 || dt>3.18)continue
                val x=r-284*dt
                val force=if(i==1 || i==6)1.0 else if(i==0).51 else .77
                val alpha=smooth(.0,.098,dt)*smooth(3.18,.34,dt)
                if(abs(x)>156)continue
                val main=sin(.197*x)*exp(-sq(x/26))
                val secondary=.47*sin(.211*x+.31)*exp(-sq((x+48)/28))
                v+=force*alpha*(main+secondary)
            }
            ring[r]=v
        }
        for(j in start until c.h)for(i in 0 until c.w){
            val x=(i+.5)/c.sx
            val y=(j+.5)/c.sy
            val base=courtEdge(x)
            if(y<base)continue
            val k=j*c.w+i
            val z=y-base
            val u=x-ox;val v=(y-oy)/.261
            val r=sqrt(u*u+v*v)
            val h=noise(x*.018-t*.36,y*.175+t*.91)
            val wave=noise(x*.04+h,y*.48-t*1.21)
            val ringLevel=ring[min(r.toInt(),ring.lastIndex)]
            val yy=(h-.5)*12+(wave-.5)*7+ringLevel*25
            val xx=(h-.5)*5+(wave-.5)*2+ringLevel*u*.021
            phase[k]=yy
            val sy=base-z*.81+yy
            val sx=x+xx
            val reflection=stone.sample(c.sx*sx,c.sy*min(sy,courtEdge(sx)-2))
            val occlusion=exp(-sq((u-104)/(radius*.86))-sq((v-43)/(radius*.8)))
            val foot=1/(1+sq(u/24)+sq(v/39))
            val free=1/(1+sq((u-111)/29)+sq((v+46)/41))*(1-p.rise)
            val sun=smooth(-880.0,32.0,u)*smooth(740.0,-53.0,u)
            val light=.95-.46*occlusion-.51*foot-.42*free
            var col=light(floor[k],light)
            col=mix(col,light(reflection,.99-.16*occlusion),.33+.27*(1-sun)+.11*(1-clamp(z/301)))
            col=mix(col,0xb7e4e9,.098)
            val spray=smooth(.871,.984,(wave*.76+h*.33))
            col=add(col,0xfff1c6,spray*.49)
            col=light(col,1+ringLevel*.27)
            c.px[k]=col
        }
    }
    fun mirror(before:IntArray){
        val frame=c.px.clone()
        for(j in (oy*c.sy).toInt() until c.h)for(i in 0 until c.w){
            val k=j*c.w+i
            val x=(i+.5)/c.sx;val y=(j+.5)/c.sy
            val d=y-oy
            val offset=phase[k]*smooth(.0,29.0,d)
            val sy=(oy-d*1.21+offset)*c.sy
            val sx=(x+offset*.4)*c.sx
            val a=sy.toInt().coerceIn(0,c.h-1)*c.w+sx.toInt().coerceIn(0,c.w-1)
            if(before[a]!=frame[a]){
                val image=c.sample(sx,sy,frame)
                val r=clamp(.73-.21*d/240+.05*offset/8)
                c.px[k]=mix(c.px[k],image,r)
            }
        }
    }
    fun Graphics2D.petals(p:Pose,foreground:Boolean){
        val t=p.t
        val palette=intArrayOf(0x9c0625,0xd80f30,0xee4846,0xb92043)
        for(i in 0 until 232){
            val born=1.35+1.48*rand(i,51)
            val rest=4.42+1.58*rand(i,37)
            val phase=clamp((t-born)/(rest-born))
            val lift=sin(Math.PI*phase)
            val moving=i<165
            val a0=rand(i,2)*TAU
            val turns=.9+.87*rand(i,25)
            val angle=if(moving)a0+turns*TAU*smooth(.0,1.0,phase) else a0
            val distance=if(moving)231+247*rand(i,17)+93*lift+87*phase else 367+431*rand(i,12)
            val x=sin(angle)*distance
            val z=cos(angle)*distance
            val front=z>0
            if(foreground!=front)continue
            val height=if(moving)(188+553*rand(i,23))*lift else .0
            val center=D(x,height,z).screen()
            if(center.y<courtEdge(center.x)&&height<2) continue
            val drift=if(moving)lift else .0
            val r=(4.4+14.1*sq(rand(i,88)))*(1+z/1212)*(.95+.3*drift)
            val color=palette[i%4]
            val squash=.29+.77*abs(cos(a0+phase*23))*smooth(.0,.25,drift)
            val a=a0*.23+if(moving)phase*(19+4*rand(i,19)) else .0
            val dx=V(cos(a),sin(a)*squash)*r
            val dy=V(-sin(a),cos(a)*squash)*r
            val stem=center-dx*.67
            val end=center+dx*.85
            val shape=path{
                m(stem)
                c(center-dx*.36-dy*.96,center+dx*.89-dy*1.12,end+dy*(-.26))
                q(end+dy*(-.055),end-dx*.11)
                c(end+dx*.24+dy*.56,center+dy*1.06,stem);closePath()
            }
            if(height<29.0)fill(oval(center.x+3,center.y+3,r*.86,r*.27),0x5d251e,.27)
            fill(shape,longitudinal(stem,end,color,mix(color,0xff9a76,.39)))
            line(path{m(stem);q(center+dy*.16,end)},wine,.6,.57)
            line(path{m(stem);q(center+dy*.85,end)},0xffb37b,.84,.71)
            line(path{m(stem);q(center-dy*.48,end-dx*.11)},0x9a1731,.81,.4)
        }
    }
    fun render(t:Double){
        val p=Pose(t)
        ripples(p)
        c.draw{petals(p,false)}
        val before=c.px.clone()
        Dancer(p,cloth).draw(c)
        mirror(before)
        c.draw{petals(p,true)}
        for(j in 0 until c.h)for(i in 0 until c.w){
            val k=j*c.w+i
            val u=i.toDouble()/c.w;val v=j.toDouble()/c.h
            val fade=1.04-.126*sq(2*u-1)-.074*sq(2*v-1)
            val fleck=(rand(i,j)-.5)*5.0
            val shaft=smooth(.21,.046,abs(u-.24-v*.47))*smooth(.93,.12,v)
            c.px[k]=add(light(c.px[k],fade,fleck),0xffde8d,shaft*.108)
        }
    }
}
private var court:Courtyard?=null
fun scene(c:Canvas,t:Double){
    val hall=court?:Courtyard(c).also{court=it}
    hall.render(t)
}
