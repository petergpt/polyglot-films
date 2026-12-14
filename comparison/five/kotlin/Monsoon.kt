import java.awt.*
import java.awt.geom.*
import kotlin.math.*

private const val dark=0x0d1625
private const val ink=0x0b101c
private const val gold=0xffab44
private const val cream=0xffe6a4
private const val HORIZON=546.0
private fun point(x:Int,y:Int)=V(x.toDouble(),y.toDouble())
private fun Graphics2D.glow(p:V,r:Double,color:Int,intensity:Double){
    fill(oval(p.x,p.y,r),rad(p.x,p.y,r,color,color,intensity))
}
private fun Graphics2D.bulb(p:V,r:Double,c:Int=gold,power:Double=1.0){
    glow(p,6*r,c,.23*power)
    glow(p,2*r,c,.53*power)
    fill(oval(p.x,p.y,r),mix(c,0xfff6d0,.79*power),.41+.59*power)
}
private fun Graphics2D.stripe(x:Double,y:Double,u:Double,v:Double,col:Int,w:Double,a:Double=1.0){
    rule(V(x,y),V(u,v),col,w,a)
}
private fun curb(x:Double)=566.0+abs(x-859)*.09
private fun vx(x:Double)=.25+.75*clamp((x-1020)/900)
private fun marquee(x:Double,u:Double):Double{
    val t=(x-1032)/900
    val nose=19*(1-smooth(0.0,.154,t))
    return lerp(342-202*t+nose,434-123*t-nose*.35,u)
}
private fun Graphics2D.person(base:V,h:Double,key:Int,umbrella:Boolean=false){
    layer{
        translate(base.x,base.y);scale(h/145*(.83+.34*rand(key,32)),h/145)
        val color=intArrayOf(0x551a2b,0x14374a,0x82362b,0x111420,0x223432,0x5c1840)[key%6]
        val lean=12*(rand(key,21)-.5)
        rotate(.048*(rand(key,22)-.5))
        for(sign in listOf(-1,1)){
            stripe(sign*8.0,-58.0,sign*10.0+lean,-4.0,ink,10.0)
            stripe(sign*10.0+lean,-2.0,sign*10.0+lean+8.0,-1.0,0x090d14,5.0)
        }
        val top=path{
            moveTo(-13.0,-118.0)
            quadTo(-1.0,-124.0,11.0,-119.0)
            quadTo(22.0,-114.0,16.0,-88.0)
            val bottom=if(key%3==0)-17.0 else -54.0+18*(rand(key,44)-.5)
            lineTo(23.0+lean,bottom);lineTo(-20.0+lean,bottom);lineTo(-16.0,-91.0)
            quadTo(-20.0,-113.0,-13.0,-118.0)
        }
        fill(top,grad(-19.0,-77.0,19.0,-79.0,0x090f1a,color))
        stripe(-15.0,-108.0,-19.0,-72.0,ink,8.3)
        stripe(15.0,-111.0,21.0,-84.0,color,7.3)
        stripe(21.0,-84.0,21.0,-64.0,0x341b23,6.0)
        fill(oval(.0,-132.0,11.0,13.5),0x432128)
        fill(oval(-2.0,-136.0,11.0,10.5),0x0c1018)
        if(key%3==0){
            fill(oval(-10.0,-132.0,6.8),0x0c1018)
            stripe(11.0,-116.0,-13.0,-70.0,0xf1a054,2.71,.51)
        }
        if(key%3!=0){
            val arm=V(12.0+7*rand(key,33),-110.0)
            val elbow=V(28.0,-84.0)
            val hand=V(19.0,-78.0-26*rand(key,45))
            rule(arm,elbow,color,7.5)
            rule(elbow,hand,0x673927,5.7)
            if(key%2==0)fill(oval(10.0,-135.0,5.7,4.4),0x10101b)
        }
        if(umbrella){
            stripe(18.0,-97.0,18.0,-176.0,0x070d16,1.93)
            val cover=path{
                moveTo(-53.0,-141.0)
                curveTo(-42.0,-179.0,48.0,-195.0,87.0,-153.0)
                for(i in 7 downTo 1){
                    val x=-53+i*20.0;val y=-141-i*1.71
                    quadTo(x-10,y-5,x-20,y+1.71)
                }
                closePath()
            }
            fill(cover,grad(.0,-178.0,.0,-143.0,if(key%2==0)0xc44736 else 0x336784,0x141421))
            line(cover,0x7fa7c1,1.1,.55)
        }
    }
}
private fun Graphics2D.palm(x:Double,y:Double,h:Double,c:Int,key:Int){
    layer{
        translate(x,y);scale(h/470,h/470)
        val tx=53.0;val ty=-466.0
        fill(path{m(point(-15,6));c(point(4,-264),point(-18,-311),V(tx-7,ty))
            l(V(tx+6,ty));c(point(13,-296),point(22,-230),point(17,6));closePath()},c)
        for(i in 0 until 19){
            val angle=frac(.19+.618*i)*5.96
            val size=138+rand(i,key)*156
            val a=V(tx,ty)
            val b=a+V(cos(angle),sin(angle)*.69-1.1)*(size*.31)
            val d=a+V(cos(angle),sin(angle)*.72+.37)*size
            val f=d+V(-.168*cos(angle),-.59)*size
            line(path{m(a);c(b,f,d)},c,3.2)
            for(j in 0..25){
                val v=(j+1)/27.0
                val p=bez(a,b,f,d,v)
                val q=bez(a,b,f,d,v+.04)
                val length=19+37*sin(v*Math.PI)
                for(s in listOf(-1.0,1.0)){
                    val tip=p+V(s*.28+.18*cos(angle),.5+rand(i*71+j,key+2))*(length*(1.0-v*.39))
                    fill(path{m(p);q(p+V(s*.147*length,19.0),tip);q(p+V(s*.11*length,8.0),q);closePath()},c,.89)
                }
            }
        }
    }
}

private class City(val c:Canvas){
    fun Graphics2D.skyline(){
        fill(rect(.0,.0,1920.0,700.0),grad(.0,.0,.0,613.0,0x14304c,0x97bac8))
        for(level in 0..2){
            for(i in 0..21){
                val x=30+i*93.0+rand(i,3+level)*74
                val width=58+rand(i,5+level)*120
                val h=(1.0-.22*level)*(136+rand(i,7+level)*351)
                val tone=light(intArrayOf(0x3c6683,0x2d506c,0x243e55)[level],.83+.23*rand(i,level))
                val top=581-h
                fill(rect(x,top,width,h),tone,.87)
                fill(rect(x+width*.72,top,width*.28,h),dark,.19)
                fill(rect(x+width*.11,top-13,width*.33,16.0),tone)
                stripe(x+17,top,x+17,top-39,tone,2.0)
                for(j in 0 until (h/20).toInt()){
                    for(k in 0 until (width/17).toInt()){
                        val on=rand(i*111+j*39+k,12+level)
                        fill(rect(x+7+k*17,top+8+j*20,8.0,8.0),if(on<.17)cream else 0x0d1c31,if(on<.17).26+.48*rand(i,j) else .33)
                    }
                }
            }
        }
        fill(rect(0.0,166.0,1920.0,431.0),grad(.0,166.0,.0,561.0,0x4b849e,0x75adbe,.0,.75))
        glow(V(810.0,498.0),318.0,0x92d5dd,.41)
        for(i in 0..62){
            val x=rand(i,7)*1920
            val y=526+rand(i,3)*44
            bulb(V(x,y),1.13+rand(i,1)*2.1,if(i%4==0)0xff6337 else 0xe6c993,.76)
        }
        palm(1038.0,582.0,326.0,0x234158,6)
        palm(625.0,580.0,348.0,0x21435b,61)
        for(j in 0..3){
            val x=-49+j*183.0;val w=224-j*16.0
            val top=-97+j*104.0;val base=631-18*j.toDouble()
            fill(poly(V(x,top),V(x+w,top+55),V(x+w,base-21),V(x,base)),grad(x,top,x+w,base,0x172a3e,0x38485b))
            fill(poly(V(x+w,top+55),V(x+w+34,top+43),V(x+w+34,base-22),V(x+w,base-21)),0x111e32)
            for(floor in 0..3){
                val y=top+49+floor*(128-j*15)
                if(y>480)continue
                for(k in 0..2){
                    val u=x+15+k*(w/3.2);val v=y+14*k
                    val lit=rand(j*4+k,floor+9)>.52
                    fill(rect(u,v,w*.19,66-j*6.0),if(lit)0xba6c40 else 0x101e2e)
                    for(q in 0..6)fill(rect(u,v+q*(9.0-j*1.0),w*.19,3.0),0x1b2630,.62)
                    stripe(u+w*.09,v,u+w*.09,v+63-j*6,0x131b29,3.0)
                }
                val v=y+74-j*7
                fill(poly(V(x-10,v),V(x+w+8,v+37),V(x+w+8,v+45),V(x-10,v+16)),0x0d1727)
                for(k in 0..25){
                    val u=k/25.0
                    stripe(x+u*w,v+u*37,x+u*w,v+u*37-25,0x111b2b,1.38)
                }
                stripe(x-8,v-25,x+w+7,v+12,0x0f1a2c,3.1)
            }
            stripe(x-12,top,x+w+5,top+55,0x102032,13.2)
            stripe(x+1,top-3,x+w+13,top+49,0x60768a,2.3)
        }
        palm(255.0,637.0,521.0,0x0b1a2a,317)
        palm(489.0,598.0,412.0,0x122639,715)
        for(i in 0..8){
            val u=i*15.0
            line(path{m(V(.0,31+u));c(V(417.0,104+u),V(724.0,501-u*1.25),V(1461.0,112+u*.14))},0x101a2a,if(i==2)3.3 else 1.17,.75)
        }
        for(i in 0..1){
            val x=413+i*242.0;val y=317+103*i.toDouble();val h=curb(x)-y
            stripe(x,y,x+4,curb(x),0x1a2230,if(i==0)8.0 else 4.0)
            stripe(x-19,y+10,x+28,y+4,0x0e1421,5.0)
            val tip=V(x+91-i*33,y-28.0)
            line(path{m(V(x,y+h*.25));q(V(x,y-53),tip)},0x131d30,4.5)
            fill(oval(tip.x,tip.y,15.0,6.0),0x172137)
            bulb(tip+V(0.0,5.0),7.0-i*2.5,0xffbc67)
        }
    }
    fun Graphics2D.stall(x:Double,w:Double,key:Int){
        val y=290+.256*x
        val z=curb(x)
        val h=z-y
        val v=1-x/976.0
        val shade=intArrayOf(0x9a2738,0x087681,0xe85c34,0x17546c,0x933342)[key]
        val alt=mix(shade,0xefe9bb,.67)
        fill(poly(V(x,y),V(x+w,y+w*.25),V(x+w,curb(x+w)),V(x,z)),grad(x,y,x+19,z,0x121826,0x3f2831))
        for(i in 0..6){
            val u=x+w*i/6
            val yy=y+(u-x)*.256+24*v
            stripe(u,yy-25*v,u,curb(u)+4,0x141829,4.0*v)
            if(i%2==0)continue
            val k=V(u,yy+35*v)
            stripe(u,yy,u,k.y,0x070e1a,1.2)
            val dye=if(key==1||key==3)0x74e1eb else 0xff7738
            glow(k,88*v,dye,.36)
            bulb(k,6.5*v,dye)
        }
        for(i in 0..16){
            val u=x+w*(.02+i*.061)
            val ly=y+(u-x)*.256
            val len=9+(23+rand(i,key)*63)*v
            stripe(u,ly,u,ly+len,0x492422,v*2.1)
            for(j in 0..8){
                val cx=u+sin(j*.6+key)*3.6*v;val cy=ly+len-j*4*v
                fill(oval(cx,cy,(1+rand(i,j)*4.0)*v,(4+rand(j,i)*3)*v),if(i%3==0)0xed6327 else 0xf39822,.82)
            }
        }
        for(i in 0..3){
            val u=x+w*(.02+.29*i)
            person(V(u,curb(u)-12*v),h*(.44+.07*rand(key,i)),key*7+i)
        }
        val counter=z-h*.30
        val y2=counter-w*.038
        fill(poly(V(x,counter),V(x+w,y2),V(x+w,curb(x+w)-5.0),V(x,z-5)),grad(x,counter,x,z,0x6f3621,0x0c1624))
        for(i in 0..13)stripe(x+w*i/13,counter,x+w*i/13,z-11,0x271d20,2.3*v)
        for(i in 0..7){
            val cx=x+w*(i+.5)/8
            val cy=lerp(counter,y2,(i+.5)/8)
            fill(oval(cx,cy,w/16.1,7*v),0xa5753a)
            for(j in 0..35){
                val fruit=intArrayOf(0xf77d2c,0xc03925,0x8cab4f,0xdccc3a)[(i+key)%4]
                val f=rand(i,j)
                val u=cx+(rand(j,i*9+key)-.5)*w*.121;val v2=cy-f*(1-abs(u-cx)/(w*.1))*23*v
                fill(oval(u,v2,3.7*v),light(fruit,.51+rand(j,i)*.62))
            }
        }
        stripe(x,counter+7*v,x+w,y2+7*v,0xd7743d,4.3*v)
        for(i in 0..2){
            val u=x+i*w*.49
            stripe(u,curb(u),u-5,y+(u-x)*.256-63*v,0x141523,5.9*v)
        }
        val a=V(x-15*v,y-75*v)
        val b=V(x+w-21*v,y+w*.256-50*v)
        for(i in 0 until 12){
            val s=i/12.0;val t=(i+1)/12.0
            fun edge(f:Double)=V(x+(w+31*v)*f,y+w*.256*f+9*v*sin(Math.PI*f))
            val l=edge(s);val r=edge(t)
            val color=if(i%4==0 || i%4==1)shade else alt
            val cloth=path{m(lerp(a,b,s));l(lerp(a,b,t));l(r);l(r+V(.0,17*v));q((l+r)*.5+V(.0,26*v),l+V(.0,17*v));closePath()}
            fill(cloth,grad(x,y-30*v,x+w*.11,y+20*v,light(color,.44),color))
            line(cloth,0xf3d6a2,.91,.3)
        }
        stripe(a.x,a.y,b.x,b.y,0x142239,7.7*v)
        stripe(x,y,x+w+27*v,y+w*.256,0x192630,3.0*v)
    }
    fun Graphics2D.poster(x:Double,y:Double,w:Double,h:Double,k:Int){
        layer{
            translate(x,y)
            scale(w/110,h/171)
            fill(rect(-6.0,-7.0,122.0,185.0),0x25141d)
            line(rect(-4.0,-4.0,118.0,179.0),0xdf9855,2.8)
            fill(rect(.0,.0,110.0,171.0),grad(.0,.0,.0,171.0,if(k%2==0)0x1a4562 else 0x8b1a2a,0xe0552a))
            fill(oval(59.0,76.0,40.0),0xffbe57)
            for(i in 0..13){
                val u=i*TAU/14
                rule(V(59.0,76.0)+dir(u)*42.0,V(59.0,76.0)+dir(u)*49.0,0xffbb6b,1.4)
            }
            fill(path{
                m(point(0,171));l(point(0,112));q(point(43,101),point(32,78))
                c(point(20,51),point(54,46),point(57,64));l(point(58,70));l(point(63,74))
                l(point(58,76));q(point(58,90),point(48,86));l(point(47,96))
                q(point(65,102),point(75,111));l(point(110,152));l(point(110,171));closePath()
            },0x152438)
            fill(path{m(point(18,171));q(point(75,127),point(71,107));q(point(57,107),point(58,95))
                l(point(52,94));l(point(62,84));c(point(61,57),point(97,65),point(93,95))
                q(point(91,119),point(110,126));l(point(110,171));closePath()},0x510e2b)
            line(path{m(point(15,164));q(point(85,109),point(69,105));q(point(58,107),point(58,95))},0xff653a,1.6)
        }
    }
    fun Graphics2D.theater(){
        val wall=poly(point(1130,131),point(1940,-323),point(1940,676),point(1130,596))
        fill(wall,grad(1140.0,222.0,1910.0,213.0,0x334051,0x752f31))
        for(i in 0..14){
            val x=1140+52.0*i
            val top=149-(x-1130)*.55
            val k=vx(x)
            fill(rect(x,top,38*k+3,337.0-top),grad(x,top,x+36*k,top,0x29152a,0x8b483a))
            stripe(x+2,top,x+2,358.0,0xffb658,1.2+2*k,.67)
            stripe(x+26*k,top+6,x+26*k,324.0,0xf27545,2*k,.78)
        }
        for(i in 0..4){
            val y=132+i*11.0
            stripe(1120.0,y,1928.0,y-445,if(i%2==0)0x381626 else 0xff8c3d,if(i%2==0)10.0 else 2.3)
        }
        // Deco tower with stepped cornices and a lighted fin.
        for(i in 0..5){
            val x=1351+i*22.0
            val top=78-i*35.0
            val w=421-i*43.0
            fill(rect(x,top,w,315-top),grad(x,top,x+w,top,0x441f30,0x892923))
            line(rect(x,top,w,315-top),if(i%2==1)0xff8845 else 0xfec261,3.0)
        }
        for(i in -2..2){
            val x=1564.0+26*i
            stripe(x,-12.0,x,297.0,0x240f1e,19.0)
            stripe(x-3,-12.0,x-3,297.0,0xffb54a,5.0)
            stripe(x+4,-12.0,x+4,297.0,0xff6034,2.8)
        }
        fill(poly(point(1111,361),point(1960,219),point(1960,671),point(1111,597)),grad(1210.0,362.0,1203.0,639.0,0x441222,0xb15a35))
        val columns=doubleArrayOf(1128.0,1216.0,1324.0,1461.0,1644.0,1876.0,2178.0)
        for(i in 0 until columns.lastIndex){
            val x=columns[i];val u=columns[i+1];val w=u-x
            val y=curb(x)-17*vx(x);val top=marquee(x,1.0)-8
            val k=vx(x)
            fill(rect(x+8*k,top,w-12*k,y-top),0x21131c)
            fill(rect(x+15*k,top,w-33*k,y-top-14*k),grad(x,top,x-5,y,0xffb14b,0x431424))
            if(i==0 || i==2 || i==4){
                poster(x+.17*w,top+(y-top)*.19,w*.68,(y-top)*.73,i/2)
            }else{
                for(j in 0..6){
                    val tx=x+w*(.09+j*.133)
                    stripe(tx,top,tx,y,0x431627,7*k)
                }
                for(j in 0..3){
                    val ty=lerp(top,y,.1+j*.215)
                    stripe(x+8,ty,u-3,ty,0x63262b,k*9)
                }
                glow(V(x+w*.6,lerp(top,y,.44)),92*k,0xff8731,.28)
                for(j in 0..3)person(V(x+w*(.17+.22*j),y-7),92*k+rand(i,j)*63*k,i*51+j)
            }
            fill(rect(x-w*.063,top,w*.144,y-top),grad(x-w*.06,top,x+w*.07,top,0x76271f,0xf7a849))
            stripe(x+w*.09,top,x+w*.09,y,0x441020,4*k)
            val point=V(x,lerp(top,y,.45))
            stripe(x,point.y-31*k,x,point.y+21*k,0xffb23e,11*k)
            stripe(x,point.y-27*k,x,point.y+17*k,0xfff2c7,5*k)
            glow(point,47*k,0xff7a30,.63)
        }
        for(i in 0..3){
            val y=585+i*3.2
            stripe(1110.0,y,1925.0,curb(1925.0)-36+i*11,0x3b2430,10.0)
            stripe(1110.0,y-4,1925.0,curb(1925.0)-40+i*11,0xf29150,1.6,.58)
        }
        for(i in 0..8){
            val x=1140+94*i.toDouble()+49*(rand(i,19)-.5)
            person(V(x,curb(x)-8),128*vx(x)+17+21*(rand(i,2)-.5),i+7,i%3==2)
        }
        fun strip(u:Double)=path{
            for(i in 0..96){
                val x=1032+i*9.6
                if(i==0)moveTo(x,marquee(x,u))else lineTo(x,marquee(x,u))
            }
        }
        val face=strip(.0);for(i in 96 downTo 0){val x=1032+i*9.6;face.lineTo(x,marquee(x,1.0))};face.closePath()
        val soffit=strip(1.0);soffit.lineTo(1950.0,370.0);soffit.lineTo(1153.0,468.0);soffit.closePath()
        fill(soffit,grad(1060.0,423.0,1900.0,331.0,0x722a1c,0xe97625))
        for(i in 0..24){
            val x=1060+i*35.0
            val y=marquee(x,1.0)
            stripe(x,y,x+109,y+38,0x59201a,2.8)
            bulb(V(x+54,y+19),2.6+3*vx(x))
        }
        fill(face,grad(1030.0,350.0,1924.0,209.0,0x4b1923,0xa6321e))
        line(face,0x280f1c,8.8)
        for(i in listOf(-.03,.021,.21,.266,.72,.776,.98,1.036)){
            line(strip(i),0x331723,7.6)
            line(strip(i),if(i>.3)0xff9336 else 0xffcc69,2.9)
        }
        for(i in 0..19){
            val x=1070+i*45.0
            val y=marquee(x,.51)
            val w=12*vx(x)+4
            val h=17*vx(x)+3
            val d=poly(V(x-w,y+3),V(x,y-h),V(x+w,y-3),V(x,y+h))
            fill(d,0x4a1220);line(d,0xff9747,1.92)
            bulb(V(x,y),1.8+1.7*vx(x))
        }
        // A sunburst surrounds a brass film spool. No lettering.
        val med=V(1557.0,marquee(1557.0,.46))
        layer{
            translate(med.x,med.y);rotate(-.17)
            for(i in 0..28){
                val d=dir(TAU*i/29)
                val r=86+71*sq(d.x)
                val a=d*54.0
                fill(poly(a+d.perp()*8.0,d*r,a-d.perp()*8.0),if(i%2==0)0xe5722a else 0xffc051)
            }
            for(r in listOf(75.0,62.0,55.0)) {
                fill(oval(.0,.0,r),if(r==62.0)0xfbb852 else 0x561326)
                line(oval(.0,.0,r),0xffc45f,3.1)
            }
            fill(oval(.0,.0,44.0),grad(-33.0,-40.0,25.0,41.0,0xffe698,0xe97825))
            for(i in 0..4){
                val u=dir(TAU*i/5-.34)*26.0
                fill(oval(u.x,u.y,11.9),0x471522)
            }
            fill(oval(.0,.0,6.1),0x441223)
        }
    }
    fun paint(){
        c.draw{
            skyline()
            for(i in 4 downTo 0){
                val x=doubleArrayOf(-38.0,264.0,475.0,606.0,701.0)[i]
                val w=doubleArrayOf(308.0,219.0,138.0,108.0,91.0)[i]
                stall(x,w,i)
            }
            for(i in 0..6){
                val x=63+i*110.0+29*(rand(i,71)-.5)
                person(V(x,curb(x)-3),194.0-15*i+rand(i,31)*26,i*7+3,i==1||i==3||i==6)
            }
            theater()
        }
    }
}

/** Coordinates inside the rickshaw are centimetres. The front contact patch
 * is the origin; x runs across the axle and z goes to the rear. */
private class Taxi(time:Double){
    // Ease speed as the tyre clears the deepest water and the driver steers across us.
    private val t=time-.35*max(.0,time-4.32)*smooth(4.32,4.71,time)
    val u=max(.0,t-3.59)
    val dt=t-4
    val z=415-336*dt+103*sq(max(.0,dt))
    val x=-34-6.2*t-173*u*u
    val theta=atan2(6.2+346*u,336-206*max(.0,dt))
    val co=cos(theta);val si=sin(theta)
    val s=1225/z
    val bounce=1.1*sin(16*t)+.61*sin(31*t)-6.2*sin(21*max(0.0,dt))*exp(-max(0.0,dt)*5)
    val roll=.011*sin(t*7.1)+.057*smooth(3.68,4.74,t)
    fun pt(a:Number,h:Number,d:Number,body:Boolean=true):V{
        val w=a.toDouble();val v=h.toDouble();val f=d.toDouble()
        val r=if(body)w+roll*v else w
        val k=1225/max(36.0,z+f*co-r*si)
        val dy=if(body)bounce-roll*w else .0
        return V(913+(x+r*co+f*si)*k,HORIZON+(57.5-v-dy)*k)
    }
    val wheel=pt(0,0,0,false)
    val lamp=pt(0,63,-18)
    val rear=pt(66,0,186,false)
    fun Graphics2D.tire(ax:Double,depth:Double,front:Boolean){
        val angle=if(front).24*smooth(3.29,4.3,t) else 0.0
        val ca=cos(angle);val sa=sin(angle)
        val rotation=-(336*t+36*u*u)/25
        fun edge(a:Double,r:Double,xOffset:Double):V{
            val f=r*cos(a)
            return pt(ax+xOffset*ca+sa*f,25+r*sin(a),depth+f*ca-sa*xOffset, false)
        }
        fun disk(r:Double,a:Double)=path{
            for(j in 0..48){
                val p=edge(TAU*j/48,r,a)
                if(j==0)m(p)else l(p)
            }
            closePath()
        }
        fill(disk(25.0,-7.0),0x060b14)
        val tread=path{
            for(i in 0..26){
                val a=TAU*(i+13)/52
                val p=edge(a,25.0,-7.0)
                if(i==0)m(p)else l(p)
            }
            for(i in 26 downTo 0)l(edge(TAU*(i+13)/52,25.0,7.0))
            closePath()
        }
        val center=pt(ax,25,depth,false)
        fill(tread,grad(center.x-9*s,center.y,center.x+6*s,center.y,0x171e27,0x050710))
        for(i in 0..41){
            val a=(i*TAU/42+rotation)
            if(cos(a)>.0)continue
            val p=edge(a,25.0,.0)
            rule(edge(a-.08,25.0,-6.8),p,0x5e7781,.38*s,.61)
            rule(edge(a-.08,25.0,6.8),p,0x5e7781,.38*s,.61)
        }
        fill(disk(25.0,7.0),0x101320)
        line(disk(23.0,7.03),0x303644,.6*s)
        fill(disk(14.0,7.1),grad(center.x,center.y-14*s,center.x,center.y+14*s,0x827279,0x1c2738))
        line(disk(13.6,7.1),0x9aafa9,.65*s)
        fill(disk(10.2,7.2),0x171e2c)
        for(i in 0..8){
            rule(edge(i*TAU/9+rotation,3.8,7.2),edge(i*TAU/9+rotation,10.7,7.2),0x6c7277,1.6*s)
        }
        fill(disk(6.3,8.0),0x6d6a5e)
        line(disk(5.3,8.0),0x1d2539,1.23*s)
    }
    fun Graphics2D.driver(){
        val head=pt(0,132,48)
        val d=s*z/(z+48)
        layer{
            translate(head.x,head.y);scale(d,d)
            val a=sin(6.8*t)*.033
            rotate(a)
            val torso=path{m(point(-26,56));l(point(-28,32));q(point(-30,17),point(-12,12))
                l(point(12,12));q(point(30,16),point(30,31));l(point(22,62));closePath()}
            fill(torso,grad(-30.0,33.0,25.0,46.0,0x152237,0x63513d))
            fill(poly(point(-12,11),point(11,11),point(3,28)),0x351e21)
            fill(poly(point(-13,12),point(-4,10),point(1,23),point(-12,20)),0x635447)
            fill(poly(point(4,22),point(7,11),point(13,12),point(17,20)),0xba945e,.66)
            fill(oval(0.0,1.0,10.6,14.0),grad(-9.0,.0,9.0,.0,0x1a1722,0x9b4a2b))
            fill(path{m(point(-10,1));q(point(-15,-15),point(-4,-15));q(point(12,-18),point(11,0))
                l(point(7,-7));q(point(-2,-4),point(-10,-7));closePath()},ink)
            val profile=smooth(.28,1.2,theta)
            stripe(-5.0-5*profile,6.0,4.0-9*profile,6.0,0x261920,1.82)
            stripe(-6.0-3*profile,.0,-2.0-5*profile,.0,ink,1.4,1-profile)
            stripe(2.0-9*profile,.0,6.0-8*profile,.0,ink,1.4)
            fill(oval(9.0-4*profile,1.8,1.75,2.87),0x7d472a,.89)
            fill(poly(V(-9.0,-1.0),V(-13.7,3.7),V(-8.0,4.9)),0x5c3021,profile)
            val bar=V(-31*profile,41.0)
            rule(bar+V(-26.0,.0),bar+V(26.0,.0),0x141722,1.99)
            rule(bar+V(.0,12.0),bar,0x111622,3.8)
            rule(bar+V(0.6,12.0),bar+V(.6,.0),0xb98e55,.82)
            for(sign in listOf(-1,1)){
                val p=V(sign*23.0,22.0);val q=V(sign*(28.0-12*profile),38.0);val r=V(sign*22.0-31*profile,40.0)
                rule(p,q,if(sign<0)0x26303a else 0x685545,10.6)
                rule(q,r,0x6b3625,6.2)
                fill(oval(r.x,r.y,4.0),0x9c5a39)
            }
        }
    }
    fun Graphics2D.drawCab(){
        if(t>5.43 || rear.x< -520) return
        fun p(x:Number,y:Number,z:Number)=pt(x,y,z)
        fun quad(a:V,b:V,d:V,e:V)=poly(a,b,d,e)
        fun paint(a:V,b:V,c:Int,d:Int)=grad(a.x,a.y,b.x,b.y,c,d)
        tire(-57.0,184.0,false)
        fill(quad(p(-65,30,36),p(65,30,36),p(70,35,219),p(-60,35,219)),0x080d1b)
        fill(quad(p(-65,31,18),p(-69,33,212),p(-65,167,212),p(-60,158,35)),0x111724)
        fill(quad(p(-67,46,219),p(70,46,219),p(68,165,220),p(-67,165,220)),0x11101b)
        fill(quad(p(-58,116,219),p(56,116,219),p(57,145,220),p(-57,145,220)),0x23445a)
        fill(quad(p(-65,51,150),p(61,51,150),p(64,53,197),p(-65,51,197)),0x4d302d)
        fill(quad(p(61,48,145),p(61,56,145),p(66,56,199),p(64,48,199)),0x9c633d)
        fill(quad(p(61,32,23),p(63,32,224),p(70,167,212),p(64,159,29)),0x0a1423)
        val sideGlass=quad(p(63,76,76),p(72,76,191),p(68,157,191),p(65,157,83))
        fill(sideGlass,paint(p(66,90,80),p(64,152,192),0x1c1722,0x493125))
        for(i in 0..3){
            val u=114+i*17
            rule(p(63,75,u),p(62,142,u+20),0xf49a48,.54*s,.36)
        }
        fill(quad(p(65,73,112),p(69,72,180),p(70,93,181),p(66,90,113)),0x8e4c2f,.35)
        tire(58.0,184.0,false)
        val quarter=path{
            m(p(64,32,20));l(p(64,74,24));l(p(69,79,177));l(p(67,162,179))
            l(p(67,164,214));q(p(71,155,227),p(69,111,228));l(p(69,34,228));l(p(68,32,212))
            c(p(68,69,199),p(67,70,162),p(68,32,151));closePath()
        }
        fill(quarter,paint(p(65,43,150),p(68,81,160),0x0c1424,0x293346))
        line(quarter,0x0a0b15,1.43*s)
        rule(p(65,69,29),p(69,74,221),gold,1.17*s)
        rule(p(65,62,29),p(69,66,221),0xde9633,.66*s)
        rule(p(64,34,20),p(69,34,154),0x889ca7,1.71*s)
        for(i in 0..7)rule(p(69,92+i*4,190),p(69,92+i*4,218),0x0e1124,1.99*s)
        for(i in listOf(73,107,177))rule(p(69,66,i),p(66,164,i+7),0x927055,1.51*s)
        for(i in listOf(51,104,178)){
            rule(p(68,74,i),p(64,171,i+11),0x17182a,3.7*s)
            rule(p(68,74,i),p(64,171,i+11),0xe5ae62,.54*s)
        }
        // Rounded yellow vinyl over the black passenger enclosure.
        val hood=path{m(p(-62,151,21));q(p(-58,184,25),p(-45,186,43))
            c(p(-35,189,26),p(42,191,19),p(60,180,35));q(p(72,176,40),p(70,154,40))
            l(p(66,144,18));closePath()}
        fill(hood,paint(p(-51,183,22),p(60,158,28),0xffca35,0xd67a09))
        line(hood,0x191521,1.21*s)
        val roof=path{m(p(54,184,35));q(p(62,190,73),p(62,186,203))
            q(p(66,186,226),p(69,172,228));l(p(71,152,228));l(p(69,153,43));q(p(65,180,37),p(54,184,35))}
        fill(roof,paint(p(66,184,103),p(68,152,103),0xfdb42d,0xc96910))
        line(roof,0x39241d,1.3*s)
        for(i in 0..6){
            val u=64+i*23
            line(path{m(p(64,185,u));q(p(66,171,u+4),p(70,154,u))},0x784522,.72*s,.66)
        }
        val chrome=intArrayOf(0xfce69c,0x562b20,0x9aa9aa)
        for(i in 0..2)rule(p(69,155-i*2,44),p(71,155-i*2,223),chrome[i],.92*s)
        val sideWindow=path{
            m(p(58,90,7));l(p(60,150,24));l(p(66,162,47));l(p(67,158,107))
            l(p(67,72,104));l(p(62,75,19));closePath()
        }
        fill(sideWindow,paint(p(60,149,25),p(67,82,95),0x1a2a3e,0x28202b))
        layer{
            clip(sideWindow)
            fill(quad(p(42,109,73),p(47,66,72),p(47,66,104),p(44,116,101)),0x151521)
            driver()
            fill(sideWindow,grad(p(62,135,24).x,p(62,135,24).y,p(66,96,91).x,p(66,96,91).y,0x3f82a3,0xe77839,.13,.078))
            for(i in 0..9){
                val a=33+rand(i,117)*75
                rule(p(66,161,a),p(66,72,a+18),if(i%2==0)0xb5d6e2 else 0xf29251,(.76+rand(i,91)*4)*s,.064)
            }
        }
        line(sideWindow,0x090f1c,2.27*s)
        rule(p(64,73,105),p(65,166,107),0xf3a04a,.68*s)
        rule(p(66,78,37),p(66,78,103),0x8f806a,.91*s)
        val customer=p(31,124,164)
        layer{
            clip(sideGlass)
            translate(customer.x,customer.y)
            val k=1225/(z+164*co)
            scale(k,k)
            val shawl=path{m(point(-16,61));q(point(-18,20),point(-6,12));q(point(12,4),point(19,18))
                q(point(28,27),point(27,65));closePath()}
            fill(shawl,grad(-16.0,44.0,16.0,25.0,0x502238,0x862e2d))
            line(path{m(point(-13,52));q(point(8,31),point(11,14))},0xffad64,1.4,.58)
            fill(oval(.0,1.0,10.8,13.0),grad(-12.0,1.0,8.0,1.0,0xa75131,0x31202b))
            fill(oval(4.0,-5.0,12.0,10.0),0x131622)
            fill(oval(13.0,3.0,6.0,8.0),0x131622)
            fill(oval(6.0,5.0,1.3,2.7),0xffbb71,.76)
            stripe(-4.0,1.0,-10.0,.0,0x111521,1.03)
        }
        for(i in 0..4){
            val y=48+i*1.42
            rule(p(66,y,36),p(68,y,113),if(i%2==0)0xd27d28 else 0x6f4725,.73*s,.58)
        }
        rule(p(69,60,139),p(69,60,151),0x222230,3.6*s)
        rule(p(69,61,140),p(69,61,151),0xe6aa58,1.2*s)
        val windshield=path{
            m(p(-61,86,7));q(p(-62,123,10),p(-58,151,21))
            c(p(-54,168,26),p(47,169,27),p(55,154,22))
            q(p(60,122,13),p(60,87,7));q(p(0,81,-10),p(-61,86,7));closePath()
        }
        fill(windshield,paint(p(-30,155,25),p(56,102,11),0x304662,0x131b27))
        layer{
            clip(windshield)
            driver()
            fill(windshield,grad(p(-48,149,21).x,p(-48,149,21).y,p(50,95,18).x,p(50,95,18).y,0x78cde8,0x8e9bbc,.31,.043))
            for(i in 0..10){
                val a=-82+rand(i,21)*154
                rule(p(a,167,23),p(a+18,85,7),if(i%3==0)0xffcd83 else 0xb1dbe2,(1+rand(i,32)*6)*s,.076)
            }
            for(i in 0..163){
                val a=rand(i,12)*127-64;val h=84+frac(rand(i,13)-t*(.31+.5*rand(i,18)))*86
                if(abs(a)<34 && h<128 && i%4!=1)continue
                rule(p(a,h,16),p(a-.13,h+rand(i,16)*2.4,16),0xe3f8ff,s*(.19+.56*rand(i,33)),.18+.42*rand(i,11))
            }
        }
        line(windshield,0xf9af1b,6.9*s)
        line(windshield,0x141626,3.2*s)
        line(windshield,0x87a1a6,.54*s)
        val wiper=sin(t*4.8)*.82
        val w0=p(-5,86,6)
        val w1=p(-5+sin(wiper)*37,86+cos(wiper)*37,11)
        rule(w0,w1,0x111421,1.2*s)
        rule(w1-dir(wiper-1.36)*14.0*s,w1+dir(wiper-1.36)*14.0*s,0x0c1019,1.73*s)
        val belly=path{
            m(p(-60,90,8));q(p(-69,65,7),p(-58,32,18))
            c(p(-47,27,8),p(38,27,5),p(61,33,20))
            q(p(69,65,18),p(61,90,8));q(p(0,81,-13),p(-60,90,8));closePath()
        }
        fill(belly,paint(p(-54,75,4),p(61,40,9),0x242a37,0x090f19))
        line(belly,0x0b1120,1.9*s)
        for(i in 0..3){
            val y=87-i
            line(path{m(p(-60,y,8));q(p(.0,y-9,-13),p(61,y,8))},if(i==3)0x7c3f0d else 0xfebe1e,1.1*s)
        }
        for(sign in listOf(-1,1)){
            val a=sign*59;val b=sign*75
            val base=p(a,96,11);val mirror=p(b,126,12)
            rule(base,p(b,115,8),0x251821,2.4*s)
            rule(p(b,115,8),mirror,0x977956,1.6*s)
            val lens=oval(mirror.x,mirror.y,5.5*s,9.1*s)
            fill(lens,0x121927);line(lens,0xe6b658,.71*s)
            val marker=p(sign*46,68,7)
            fill(oval(marker.x,marker.y,7.5*s,4.0*s),0x050c18)
            fill(oval(marker.x,marker.y,5.8*s,3.0*s),0xe85b17)
            bulb(marker,1.84*s,0xff7027,.68+.3*smooth(2.58,3.0,t)*cos(14*t))
            for(i in 0..2){
                rule(p(sign*(23+i*5),43,9),p(sign*(23+i*5),62,5),0x010613,2.8*s)
                rule(p(sign*(24+i*5),43,9),p(sign*(24+i*5),62,5),0x526376,.64*s)
            }
        }
        line(path{m(p(-58,39,12));q(p(0,31,-3),p(60,39,14))},0x9f9174,1.71*s)
        line(path{m(p(-56,35,13));q(p(0,28,-3),p(59,35,15))},0xfaaf23,.86*s)
        val arch=path{m(p(-58,152,22));c(p(-46,172,18),p(41,172,17),p(55,153,21))}
        line(arch,0x59331c,3.1*s)
        line(arch,0xffdc6c,1.2*s)
        val braid=path{m(p(-53,153,22));q(p(.0,134,18),p(51,154,22))}
        line(braid,0xb16b2a,.56*s)
        for(i in 0..28){
            val u=i/28.0
            val pos=p(-53+104*u,153-38*u*(1-u),20)
            fill(oval(pos.x,pos.y,1.51*s),if(i%3==0)0xb22225 else 0xf7b62b)
        }
        tire(.0,.0,true)
        for(i in listOf(-1,1)){
            rule(p(i*9,53,0),pt(i*9,25,0,false),0x121523,3.5*s)
            rule(p(i*9,48,0),pt(i*9,25,0,false),0xf0a52e,1.1*s)
        }
        val fender=path{m(p(-10,36,-23));q(p(-14,49,-16),p(-10,52,1))
            q(p(0,57,8),p(12,51,5));l(p(14,43,14));q(p(12,41,-19),p(10,36,-23));q(p(0,32,-23),p(-10,36,-23))}
        fill(fender,paint(p(-8,49,0),p(9,34,-16),0xf4ae1b,0x9c480d))
        line(fender,0xf4b947,1.4*s)
        val k=1.0-.23*si
        fill(oval(lamp.x,lamp.y,16.02*s*k,15.5*s),0x071121)
        line(oval(lamp.x,lamp.y,13.4*s*k,13.4*s),0xc2ac83,2.12*s)
        fill(oval(lamp.x,lamp.y,11.8*s*k,11.8*s),0xfff6c5)
        fill(oval(lamp.x,lamp.y,9.4*k*s,9.4*s),0xfffef6)
    }
}

private class Monsoon(val c:Canvas){
    val background=Canvas(c.w,c.h).also{City(it).paint()}
    val auto=Canvas(c.w,c.h)
    fun Graphics2D.chase(t:Double){
        for(row in 0..1){
            for(i in 0..43){
                val x=1042+20.7*i
                val y=marquee(x,if(row==0).116 else .88)
                if(abs(x-1557)<57)continue
                val phase=frac((if(row==0)i else 92-i)*.098-t*1.31)
                val power=.15+.85*sq(.5+.5*cos(TAU*phase))
                val r=2.4+4.4*vx(x)
                val center=V(x,y)
                glow(center,9*r,0xff721a,.14*power)
                bulb(center,r,0xff8d25,power)
            }
        }
        for(i in 0..21){
            val angle=TAU*i/22
            val p=V(1557.0,marquee(1557.0,.46))+dir(angle)*68.5
            bulb(p,3.46,0xff9925,.48+.51*sq(cos(angle-2.8*t)))
        }
    }
    fun water(t:Double,cab:Taxi){
        val src=c.px.clone()
        val impact=max(0.0,t-4)
        val x0=Taxi(4.0).wheel.x
        val y0=Taxi(4.0).wheel.y
        for(j in ((564*c.sy).toInt()) until c.h){
            val y=(j+.5)/c.sy
            for(i in 0 until c.w){
                val x=(i+.5)/c.sx
                val plane=curb(x)
                if(y<plane) continue
                val d=y-plane
                val k=j*c.w+i
                val ratio=clamp(d/435)
                val wave=noise(x*.012+t*.37,y*.15-t*1.14)
                val shimmer=noise(x*.083-t*1.71,y*.82+t*5.89)
                val swell=noise(x*.007-t*.21,y*.038+t*.53)
                val p=noise(x*.031,y*.327+t*1.35)
                val f=(wave-.5)*1.32+(shimmer-.5)*.62+(p-.5)*.47+(swell-.5)*.78
                val radius=sqrt(sq(x-x0)+sq((y-y0)*4.24))
                val wake=smooth(4.0,4.24,t)*smooth(0.0,157.0,impact*832-radius)*smooth(859.0,175.0,impact*718-radius)
                val wavelet=wake*(sin(radius*.066-46*t+.83*f)*.55+sin(radius*.111-53*t)*.26)
                val rough=(.071+.92*sqrt(ratio))*smooth(0.0,32.0,d)
                val dx=(wave-.5)*31+(shimmer-.5)*17+(p-.5)*24
                val sx=clamp(x+rough*(dx+wavelet*64),.0,1919.0)
                val sy=min(curb(sx)-1,(2*plane-y)-(f*153+wavelet*136)*rough)
                val reflected=c.sample(sx*c.sx,sy*c.sy,src)
                var result=rgb(7+9*swell,22+20*swell,35+31*swell)
                val sheen=.39+.33*wave+.18*p
                val shimmer2=clamp((.52+p*.61+f*.2+wavelet*.21)*(.96-.22*ratio))
                result=mix(result,light(reflected,.98+.15*swell),shimmer2)
                val rx=x-cab.wheel.x
                val waterline=cab.wheel.y-.104*rx
                val fromCar=y-waterline
                if(abs(rx)<470*cab.s && fromCar>=0 && t<5.51){
                    val ty=waterline-fromCar-.75*rough*(f*141+wavelet*175)
                    val car=auto.sample(sx*c.sx,ty*c.sy)
                    if((car and 0xffffff)!=0)result=mix(result,car,.76*sheen)
                    val shadow=1/(1+sq(rx/(75*cab.s))+sq(fromCar/(31*cab.s)))
                    result=light(result,1-.57*shadow)
                }
                val lamp=cab.lamp
                val lateral=x-lamp.x+rough*(dx*1.8+wavelet*63+f*61)
                val stretch=smooth(-15.0,67.0,y-lamp.y)*smooth(-10.0,48.0,fromCar)
                val width=4+cab.s*10+ratio*9
                val glint=stretch*(.55+1.68*wave*shimmer)/(1+sq(lateral/width))
                val trail=stretch*.21/(1+sq(lateral/(4.7*width)))
                result=add(result,0xffdd8d,(glint+trail)*(.63+shimmer*.86)*smooth(5.1,4.49,t))
                if(f>.48)result=add(result,0x97cde2,(f-.48)*.21)
                if(wake>0)result=add(result,0x98caea,clamp(wavelet-.16)*.46)
                c.px[k]=result
            }
        }
    }
    fun Graphics2D.rain(t:Double,cab:Taxi,fore:Boolean){
        val count=if(fore)1335 else 2790
        for(i in 0 until count){
            val a=i+if(fore)29381 else 1901
            val f=rand(a,3)
            val z=if(fore).51+f*.82 else .16+f*.34
            val x=frac(rand(a,4)-t*(.088+.099*z))*2070-60
            val y=frac(rand(a,5)+t*(1+1.41*z))*1260-114
            val length=(23+55*rand(a,8))*z
            val alpha=if(fore).079+.209*rand(a,6) else .055+.136*rand(a,6)
            val slope=.12+.066*sin(x*.002+t*.72)
            val color=if(x>1090 && y>260 && y<711)0xffdfa9 else 0xbfe5fd
            rule(V(x,y),V(x+slope*length,y-length),color,.54+z*.78,alpha)
        }
        if(!fore)return
        for(i in 0..1052){
            val phase=t*(1.04+rand(i,611)*1.51)+rand(i,711)
            val cycle=floor(phase).toInt()
            val q=frac(phase)
            val x=rand(i+100,cycle+67)*1920
            val z=rand(i+222,cycle+113)
            val y=curb(x)+2+z*(1091-curb(x))
            if(abs(x-cab.wheel.x)<58*cab.s && y<cab.wheel.y && y>cab.wheel.y-140*cab.s)continue
            val r=.91+q*(9+z*36)*(.52+.68*rand(i,cycle+307))
            val a=(1-q)*(.11+.46*rand(i,211))
            val tint=if(x>1150)0xffbb7c else if(abs(x-cab.lamp.x)<93)0xffd086 else 0x95d9ef
            val h=r*(.094+.13*z)
            if(i%4==1)line(oval(x,y,r,h),tint,.73+.9*z,a*.6)
            else line(Arc2D.Double(x-r,y-h,r*2,h*2,(i*37%360).toDouble(),151.0,Arc2D.OPEN),tint,.8+1.15*z,a)
            if(q<.21){
                val m=(1-q/.21)
                val l=m*(3+z*8)
                rule(V(x,y),V(x-4*m,y-l),tint,1.1+z,.59*m)
                rule(V(x,y),V(x+6*m,y-.82*l),tint,1.31+z,.48*m)
            }
        }
        for(k in 0..5){
            val x=doubleArrayOf(257.0,487.0,620.0,1042.0,1133.0,1840.0)[k]
            val top=if(k<3)310+x*.253 else marquee(x,1.0)
            val bottom=curb(x)
            for(i in 0..26){
                val q=frac(rand(i,k+2)+t*(2.6+.7*rand(i,k+7)))
                val y=lerp(top,bottom,q)
                val a=x+rand(i,k)*6-8*q
                stripe(a,y,a+1.1,min(y+14,bottom),if(k<3)0x90d9f2 else 0xffd690,1.24,.176)
            }
        }
    }
    fun Graphics2D.splash(t:Double,cab:Taxi){
        if(t>5.82) return
        // Small rolling bow waves at all times; a deeper pool lies under the front tyre at four seconds.
        if(cab.wheel.x> -192.0){
            val a=cab.wheel
            val s=cab.s
            for(i in 0..109){
                val q=frac(5.3*t+rand(i,1))
                val dx=(if(i%2==0)1 else -1)*(4+q*(8+rand(i,3)*21))
                val dy=2*rand(i,4)-sin(q*Math.PI)*(1+7*rand(i,5))
                val p=a+V(dx,dy)*s
                rule(p,p+V(dx*.11,-1.0)*s,if(i%3==0)cream else 0xb4dae7,s*.69,(1-q)*.76)
            }
        }
        if(t>3.66 && cab.rear.x> -60){
            val alpha=smooth(3.66,4.44,t)
            for(i in 0..196){
                val q=frac(t*4.7+rand(i,1))
                val c0=cab.rear+V(-6.0,3.0)
                val trail=V((3+46*q)*rand(i,71)*cab.s,-sin(q*Math.PI)*rand(i,89)*6.7*cab.s)
                rule(c0+trail,c0+trail+V(1.6*cab.s,-1.21),0xbadcec,.75*sqrt(cab.s),alpha*(1-q)*.81)
            }
        }
        if(t<4.0)return
        for(j in 0..3){
            val age=t-4.0-.134*j
            if(age !in 0.0..1.25)continue
            val base=Taxi(4.0+.134*j).wheel
            val r=47+age*673
            val h=r*.22
            val start=7.0
            line(Arc2D.Double(base.x-r,base.y-h,2*r,2*h,start,290.0,Arc2D.OPEN),0x8cd4eb,3.9*(1-age*.52),.39*(1-age*.77))
        }
        for(side in listOf(-1,1)){
            for(layer in 0..2){
                val birth=4.0+.097*layer
                val age=t-birth
                if(age<0||age>.94)continue
                val origin=Taxi(birth).wheel
                val scale=if(side<0).8 else 1.0
                val force=scale*(1.0-layer*.13)
                val alpha=smooth(.93,.38,age)*smooth(.0,.086,age)
                val col=if(side==1)0xa6d1eb else 0xffd38d
                val launch=V(lerp(origin.x,cab.wheel.x,.15*smooth(.71,.0,age)),origin.y)
                fun crest(v:Double):V{
                    val r=90+1348*v
                    val noise=214*(noise(11*v+layer*9,age*2)-.51)+137*(noise(v*43,age*3.2)-.42)
                    val rise=477+1002*sin((v*.91+.065)*Math.PI)+noise
                    val h=age*rise*force-1850*age*age
                    return origin+V(side*(19+age*r*force),-max(.0,h)+age*(18+63*v))
                }
                for(i in 0 until 84){
                    val v=i/84.0
                    val p=crest(v)
                    val q=crest((i+1)/84.0)
                    if(p.y>origin.y-3 && q.y>origin.y-3)continue
                    val a=V(lerp(launch.x,p.x,.38),origin.y+41*age)
                    val b=V(lerp(launch.x,q.x,.38),origin.y+41*age)
                    val dye=mix(col,0xf0ffff,.2+.66*rand(i,layer))
                    val cp=V(lerp(a.x,p.x,.28),lerp(a.y,p.y,.85))
                    val cq=V(lerp(b.x,q.x,.28),lerp(b.y,q.y,.85))
                    val body=path{m(a);q(cp,p);l(q);q(cq,b);closePath()}
                    fill(body,grad(p.x,p.y,a.x,a.y,dye,0x74b3ce,(.31+.19*rand(i,layer))*alpha,.21*alpha))
                    rule(p,q,0xe5f7fd,1.4+1.3*rand(i,3),.38*alpha)
                    if(i%3!=1){
                        line(path{m(a);q(cp,p)},dye,.61+rand(i,23)*1.12,.22*alpha)
                    }
                    for(r in 0..8){
                        val f=rand(i*21+r,layer+5)
                        val pos=lerp(lerp(a,cp,f),lerp(cp,p,f),f)
                        val a0=pos+V(rand(i*21+r,layer+7)-.5,rand(i*21+r,layer+8)-.5)*21.0
                        val hue=if(r%3==0)0x213040 else 0xd7f2fa
                        fill(oval(a0.x,a0.y,1.2+rand(i*71+r,42)*3.4,2.2+3.6*rand(i,2+r)),hue,.22*alpha)
                    }
                }
                for(i in 0..823){
                    val key=i+913*layer+side*311
                    val dt=age-.133*rand(key,17)
                    if(dt<=0)continue
                    val u=rand(key,13)
                    val vx=side*(121+1517*u)*force
                    val vy=(492+1068*sin(u*Math.PI))*(.48+.81*rand(key,4))*force
                    val h=vy*dt-1800*dt*dt
                    if(h<0)continue
                    val x=origin.x+side*(11+rand(key,5)*31)+dt*vx
                    val y=origin.y-h+dt*rand(key,8)*197
                    val a=V(x,y);val b=a+V(vx,3600*dt-vy)*(.001+.005*rand(key,6))
                    val intensity=.44+.49*rand(key,23)
                    rule(a,b,if(i%3==1)0xf0fafa else col,.87+3.2*sq(rand(i,85)),intensity*smooth(.92,.63,dt))
                }
            }
        }
    }
    fun finish(){
        // Small, diffused halos and a restrained grain bind the wet, backlit layers.
        val w=c.w;val h=c.h
        val f=max(2,(7*c.sx).roundToInt())
        val b=Canvas((w+f-1)/f,(h+f-1)/f)
        for(j in 0 until b.h)for(i in 0 until b.w){
            var r=0.0;var g=0.0;var u=0.0
            for(y in j*f until min(h,j*f+f))for(x in i*f until min(w,i*f+f)){
                val col=c.px[y*w+x]
                val q=smooth(136.0,251.0,max(red(col),blue(col)).toDouble())
                r+=q*red(col);g+=q*green(col);u+=q*blue(col)
            }
            val n=1.0/(f*f)
            b.px[j*b.w+i]=rgb(r*n,g*n,u*n)
        }
        var a=b
        repeat(3){
            val out=Canvas(a.w,a.h)
            for(y in 0 until a.h)for(x in 0 until a.w){
                var r=0.0;var g=0.0;var q=0.0
                for(j in -1..1)for(i in -1..1){
                    val k=a.px[(y+j).coerceIn(0,a.h-1)*a.w+(x+i).coerceIn(0,a.w-1)]
                    r+=red(k);g+=green(k);q+=blue(k)
                }
                out.px[y*out.w+x]=rgb(r/9,g/9,q/9)
            }
            a=out
        }
        for(y in 0 until h)for(x in 0 until w){
            val k=y*w+x
            val v=1.02-.127*sq(x*2.0/w-1)-.094*sq(y*2.0/h-1)
            val sparkle=a.sample((x+.5)/f-.5,(y+.5)/f-.5)
            val grain=(rand(x,y)-.5)*6.7
            c.px[k]=light(add(c.px[k],sparkle,.261),v,grain)
        }
    }
    fun render(t:Double){
        val cab=Taxi(t)
        background.px.copyInto(c.px)
        c.draw{
            chase(t)
            fill(rect(.0,310.0,1920.0,365.0),grad(.0,330.0,.0,600.0,0x81c9e5,0x89d0ed,0.0,.12))
            rain(t,cab,false)
        }
        auto.px.fill(0)
        auto.draw{drawCar(cab)}
        water(t,cab)
        val air=.28*smooth(4.1,0.0,t)
        for(i in auto.px.indices)if((auto.px[i] and 0xffffff)!=0)c.px[i]=mix(auto.px[i],0x84bed4,air)
        c.draw{
            if(cab.lamp.x> -312.0 && t<5.3){
                val p=cab.lamp
                glow(p,31*cab.s+54,0xffcf66,.156)
                glow(p,29*cab.s,0xffd86d,.27)
                bulb(p,9.3*cab.s+1.3,0xffc035,.88)
                fill(oval(p.x,p.y,6.9*cab.s),0xfffff6)
            }
            splash(t,cab)
            rain(t,cab,true)
        }
        finish()
    }
    fun Graphics2D.drawCar(cab:Taxi){with(cab){drawCab()}}
}
private var city:Monsoon?=null
fun scene(c:Canvas,t:Double){
    val m=city?:Monsoon(c).also{city=it}
    m.render(t)
}
