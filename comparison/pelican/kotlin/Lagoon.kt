import kotlin.math.*

private const val wall=-2.12
private const val lampX=.573
private const val lampY=.112
private fun frac(a:Double)=a-floor(a)
private fun spot(a:Double)=1.0/(1.0+a*a)
private fun cloud(s:Double,t:Double,time:Double):Double{
    val a=s*3.8-time*.034
    val y=t*29
    val w=noise(a+15,y*.46+7)
    val b=noise(a*1.8+54,y+2*w)
    val c=noise(a*3.6,y*1.61+7*w)
    return .54*w+.32*b+.14*c
}
private fun sky(s:Double,t:Double,time:Double):Int{
    val f=s-lampX;val g=t-lampY
    val dist=sqrt(f*f+g*g)
    val gradient=ramp(-.042,.305,t)
    val sunset=spot(dist*2.85)
    val base=blend(0xffdab0,0x367ca6,gradient)
    var color=blend(base,0xffba73,sunset*.84)
    val cloud=cloud(s,t,time)
    val cover=ramp(.52,.71,cloud)*ramp(.25,.105,t)
    color=blend(color,blend(0xffead8,0xeeabc0,.26+gradient),cover*.68)
    val highlight=(spot(dist*11)*.62+spot(dist*27)*.35)
    color=rgb(red(color)+131*highlight,green(color)+98*highlight,blue(color)+49*highlight)
    return blend(color,0xffffdc,ramp(.034,.0315,dist))
}
private fun sea(x:Double,z:Double,s:Double,t:Double,time:Double):Int{
    val q= -t
    val far=ramp(.112,.014,q)
    val sunDist=s-lampX
    val depth=sat(q/.239)
    val base=blend(0x235875,0x269c9d,depth)
    val ocean=blend(base,0xa8bec0,far*.67)
    val ripples=noise(x*.94+time*.46,z*1.9-time*.71)
    val rock=noise(x*.44-z*.072+time*.21,z*1.14+time*.41)
    val shimmer=noise(x*2.84-.33*time,z*5.84+1.67*time)
    val wave=(.37*ripples+.43*rock+.20*shimmer)
    val rim=ramp(.623,.677,wave)*ramp(.01,.128,q)
    var color=blend(tint(ocean,1+(wave-.51)*(.92-.65*far)),0x84e1d7,.62*rim)
    val shine=spot(sunDist*(6+4*far))
    val spray=ramp(.74-.28*shine,.78-.25*shine,wave)
    val flash=spray*(.27+.73*shine)*(.38+.62*ramp(.009,.065,q))
    val glow=shine*(.45+.23*far)
    color=blend(color,0xffcb91,glow)
    return blend(color,0xffffd8,1.58*flash)
}

private fun Studio.paving(x:Double,z:Double,date:Double,pixel:Double):Int{
    val px=x+date
    val b=(z-wall)*1.33
    val row=floor(b).toInt()
    val a=px*.795+row*.497
    val block=floor(a).toInt()
    val id=block+row*1103
    val fx=frac(a);val fy=frac(b)
    val edge=min(min(fx,1-fx)*1.26,min(fy,1-fy)*.75)
    val seed=noise(px*6,z*11)
    val tooth=noise(px*16,z*140)
    val grain=.48*seed+.52*tooth
    val joint=(1-ramp(.001,.006+pixel,edge+.003*grain))*(if(min(fx,1-fx)<.016).31 else 1.0)
    val bright=(1-ramp(.005,.012+pixel,edge))*(if(fx<.5 && fy>.5)1.0 else .36)
    val tone=.973+.077*(rnd(id)-.5)+.094*(grain-.5)-.21*joint+.064*bright
    var tile=tint(blend(0xcd8969,0xe0ae87,.23+.51*rnd(id+341)),tone)
    val sunlit=groundLight(x,z)*ramp(wall+.49,wall+1.03,z)
    val contact=(spot((x-back.x)*5.8)+spot((x-front.x)*5.8))*spot(z*8.4)
    val shade=1-.71*contact-.182*spot(x*.9)*spot(z*2.6)
    val floor=shade*(.66+.34*sunlit)
    tile=rgb(red(tile)*floor,green(tile)*floor*(1+.064*(1-sunlit)),blue(tile)*floor*(1+.262*(1-sunlit)))
    return tile
}
private fun masonry(x:Double,y:Double,z:Double,top:Boolean):Int{
    val random=noise(x*34,71*y+z*24)
    val tone=noise(x*9,y*14+z*7)
    val joint=(x*.867)+.005*random
    val f=frac(joint)
    val variation=.976+.047*(rnd(floor(joint).toInt())-.5)+.092*(random-.5)+.084*(tone-.5)
    val slab=if(top)0xffdcac else if(y>.299)0xd7a583 else if(y>.267)0x845756 else 0xad7e68
    val groove=.31*(1-ramp(.002,.012,min(f,1-f)))
    val line=.19*(1-ramp(.002,.014,abs(y-.366)))
    val shade=if(top)1.0 else .73+.214*ramp(.03,.206,y)
    return tint(slab,shade*variation*(1-groove+line))
}
fun Studio.shore(){
    val lens=cam.lens/aa
    val pos=cam.eye
    val dist=travel(time)
    for(j in 0 until height){
        val vert=(.5*height-j-.5)/lens
        val dir=cam.forward+cam.up*vert
        val dy=dir.y
        val floor=if(dy<0) -pos.y/dy else 10000.0
        var value=0
        for(i in 0 until width){
            val u=(i+.5-.5*width)/lens
            val dx=dir.x+u*cam.right.x;val dz=dir.z+u*cam.right.z
            val s=dx/(-dz);val t=dy/(-dz)
            if(dy>=0.0){
                value=sky(s,t,time)
            }else{
                val near=(wall-pos.z)/dz
                val heightWall=pos.y+dy*near
                if(floor<near){
                    value=paving(pos.x+dx*floor,pos.z+dz*floor,dist,1.7/width)
                }else if(heightWall<.388){
                    value=masonry(pos.x+dx*near+dist,heightWall,wall,false)
                }else if(heightWall+dy*(-.37/dz)<.388){
                    val d=(.388-pos.y)/dy
                    value=masonry(pos.x+dx*d+dist,.388,pos.z+dz*d,true)
                }else{
                    val water=(-.92-pos.y)/dy
                    value=sea(pos.x+dx*water+dist,pos.z+dz*water,s,t,time)
                }
            }
            environment[j*width+i]=value
        }
    }
}

private fun Studio.island(z:Double,start:Double,end:Double,height:Double,near:Int,far:Int,seed:Int){
    val offset=travel(time)
    fun ridge(x:Double):Double{
        val raw=noise(x*.043,seed*.31)*.64+noise(x*.157,seed*.14)*.26+noise(x*.717,seed*.87)*.10
        val shape=ramp(start,start+height*1.32,x)*ramp(end,end-height*1.83,x)
        return height*shape*(.13+raw)-.62
    }
    grid(390,6,M.FLAT){u,v->
        val ix=mix(start,end,u)
        val h=ridge(ix)
        val n=noise(ix*.22-v,v+seed.toDouble())
        val color=blend(far,near,.13+.72*v+.102*n)
        Dot(V(ix-offset,mix(-1.34,h,v),z+2.67*(1-v)),tint(color,.989+.025*noise(ix*.33-v,v+seed)))
    }
}

private fun Studio.lantern(){
    val x=-22.0-travel(time)
    val p=V(x,1.85,-92.0)
    // The lighthouse and curved cypress grove on the headland.
    fun taper(y0:Double,y1:Double,r0:Double,r1:Double,c:Int){
        grid(2,17,M.FLAT,true){u,v->
            val r=mix(r0,r1,u)
            Dot(p+V(r*cos(TAU*v),mix(y0,y1,u),r*sin(TAU*v)),blend(0x7a8291,c,.68+.3*cos(TAU*v)))
        }
    }
    taper(-.7,3.4,1.03,.668,0xffeed8)
    taper(3.4,4.38,.67,.56,0xc47455)
    taper(4.38,4.55,.81,.82,0x51556a)
    taper(4.55,5.31,.47,.47,0xffdd8d)
    taper(5.31,5.86,.793,.045,0x88403e)
    for(i in 0..4){
        val a=i*PI/4
        val d=V(.46*cos(a),.0,.46*sin(a))
        rod(p+d+Y*4.52,p+d+Y*5.32,.045,0x676b7a,M.FLAT,5)
    }
    for(i in 0..6){
        val q=p+V(-1.6-rnd(i+109)*8,-.76+i*.245,.29)
        val w=.25+.22*rnd(517+i)
        egg(q,w,1.12+.89*rnd(i+414),w,blend(0x4e7880,0x668582,rnd(i+110)),M.FLAT,8,6)
    }
    val a=p+V(-3.9,-.99,1.12)
    plate(a,a+X*2.95,a+V(2.95,1.76),a+Y*1.76,0xe4c6ad)
    plate(a+V(-.176,1.76),a+V(3.133,1.76),a+V(2.14,2.66),a+V(.8,2.66),0xc57663)
    for(i in 0..2){
        val b=a+V(.391+.93*i,.651,.023)
        plate(b,b+X*.32,b+V(.32,.48),b+Y*.48,0x6c7482)
    }
}

private fun Studio.boat(x:Double,z:Double,w:Double,colour:Int){
    val pitch=.043*sin(time*2.61+x)
    val o=V(x-travel(time)+.32*time,-.92+.064*cos(time*2.49+x),z)
    fun p(a:Double,b:Double,c:Double=.0)=o+V(a*w,b*w,c*w).rot(pitch)
    plate(p(-.36,-.039),p(.33,-.039),p(.5,.09),p(-.53,.09),0x476878)
    plate(p(-.47,.061,.018),p(.46,.061,.018),p(.484,.09,.018),p(-.51,.09,.018),0xffdfb4)
    rod(p(-.044,.08),p(-.044,1.18),.011*w,0x6f747e,M.FLAT,5)
    for(i in 0..1){
        val side=if(i==0)-1.0 else 1.0
        grid(14,9,M.FLAT){u,v->
            val px= -.044+.037*side+side*(.395*v*(1-u)+.057*sin(PI*v))
            val py=.139+.046*v+(if(i==0).941 else .772)*u
            Dot(p(px,py,.072*sin(PI*v)),blend(0x999baf,if(i==0)colour else 0xffeed7,.73+.22*v))
        }
    }
}

fun Studio.coast(){
    island(-194.0,-330.0,107.0,31.0,0x9198ae,0xf5c598,71)
    island(-146.0,-215.0,8.0,21.0,0x6987a1,0xe3b0a0,98)
    island(-105.0,-236.0,-12.0,15.2,0x4c738b,0xbe969c,33)
    island(-92.0,-86.0,-16.0,5.44,0x407584,0x748a95,152)
    lantern()
    boat(-37.1,-41.0,3.18,0xf8bb89)
    boat(34.0,-39.0,3.08,0xe27857)
    boat(42.1,-64.0,2.67,0xffead0)
    boat(-.81,-35.0,1.59,0xf8dbb4)
    breaker()
}
