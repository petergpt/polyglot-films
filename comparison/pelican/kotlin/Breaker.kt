import kotlin.math.*

// A wind-driven breaker sends up several connected curtains of water.
// The tips shred into ligaments and beads. Each bead retains its initial
// position and velocity, and travels under gravity independently.
fun Studio.breaker(){
    val t=time-3.0
    if(t<-.23 || t>1.56)return
    val tracking=travel(time)-travel(3.0)
    fun normalFoam(d:Double,x:Double,v:Double,layer:Int):Int{
        val deep=if(layer%2==0)0x2999ac else 0x388ca8
        val sea=blend(deep,0x96e7e6,ramp(-.26,.71,d))
        val froth=ramp(.58,.835,d)
        val foam=blend(0xe1f9ff,0xfff6da,.28+.46*v+.19*x)
        return blend(sea,foam,froth)
    }
    for(layer in 0..3){
        val z=-3.82+.38*layer
        val center=when(layer){0->-.81;1->-1.79;2->-.61;else->.26}
        val half=when(layer){0->2.24;1->1.16;2->1.43;else->.97}
        val reach=when(layer){0->.87;1->2.36;2->1.42;else->.78}
        val delay=when(layer){0->-.175;1->-.014;2->.019;else->.091}
        val age=t-delay
        val length=when(layer){0->1.08;1->.919;2->.828;else->.724}
        if(age<.0 || age>length+.154)continue
        val width=158;val height=41
        val heightAt=DoubleArray(width+1)
        fun sheet(u:Double,v:Double):V{
            val w=2*u-1
            val age0=age-.092*w*w+.053*w
            val progress=sat(age0/length)
            val f=(.55+.45*noise(u*9.3,layer*1.54))*sqrt(max(.0,1-w*w))
            val h=reach*4*progress*(1-progress)*f
            val shake=.021*sin(67*u+v*7)+.016*sin(139*u-v*5)
            val dx=(if(layer%2==0)1.01 else -.86)*v*age0
            val x=center+w*half*(1+.54*v*v)+dx-tracking*.414+shake*v
            val crest=.39+h*(.824+.219*noise(38*u+v*.44,3.9*layer)+.103*noise(91*u,layer+2.0))
            val q=z+v*.55+shake*1.96+.072*cos(w*8.6-v*2.47)
            val base=cam.eye.y+(.387-cam.eye.y)*(cam.eye.z-q)/(cam.eye.z+2.49)
            return V(x,mix(base,crest,v),q)
        }
        for(i in heightAt.indices)heightAt[i]=sheet(i.toDouble()/width,1.0).y
        grid(width,height,M.FLAT,cut={i,j->
            val v=j.toDouble()/height
            heightAt[i]<.447 || noise(i*.38+v*.66,j*.35+layer*3.36)<.03+.278*v*v+.17*ramp(.48,.96,age)
        }){u,v->
            val wave=noise(u*11+v*1.33,2.09*layer)
            val chop=noise(u*31.56+v*2.06,v*5.75+4.72*layer)
            val foam=noise(u*84.9+v*4.1,v*14.22+layer)
            val d=.581*v+.41*chop+.291*foam+.211*wave-.141+.36*ramp(.8,1.0,v)
            Dot(sheet(u,v),normalFoam(d,u,v,layer))
        }
        for(i in 0..170){
            val u=i/171.0
            val p=sheet(u,1.0-.077*rnd(i+912))
            val r=.011+.029*rnd(i+301+layer*139)
            if(p.y<.455)continue
            egg(p,r,r*(.84+.58*rnd(64+i)),r,blend(0xc6eeef,0xfff9dd,rnd(i+42)),M.FLAT,7,10)
        }
    }
    for(i in 1..1230){
        val k=i*17
        val group=i%5
        val x=rnd(k)*2-1
        val start=if(group<3)-1.48 else -.198
        val speed=if(group<3)1.0 else .82
        val direction=if(group<3)-1 else 1
        val delay=.195*sq(rnd(k+1))+.064*x*x
        val age=t-delay
        if(age<0 || age>1.42)continue
        val vy=(3.14+4.98*rnd(k+2))*speed*(.98-.28*x*x)
        val vx=direction*(.07+2.15*rnd(k+3))+x*2.19
        val vz=.48+2.49*rnd(k+4)
        val gravity=11.62
        val y=.476+age*(vy-.5*gravity*age)
        if(y<.413)continue
        val z=-3.45+age*vz+.734*rnd(k+5)
        val p=V(start+x*.966+vx*age+.74*age*age-tracking*.481,y,z)
        val r=(.003+.014*sq(rnd(k+6)))*(.77+.48*speed)
        val velocity=V(vx+1.48*age,vy-gravity*age,vz)
        val tangent=velocity.unit()
        val side=(Z cross tangent).unit()
        val normal=tangent cross side
        val color=blend(0x9edfe9,0xfffce1,rnd(k+7)*.79+.24)
        oval(p,tangent*(r+.004*velocity.len()),side*r,normal*r,color,M.FLAT,6,8)
        if(i%8==2 && y>.71){
            val c=p+V(.44,.52,.86)*r
            bead(c,r*.54,0xffffeb,M.FLAT,4,6)
        }
    }
}
