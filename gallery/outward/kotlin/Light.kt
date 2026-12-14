import kotlin.math.*

private fun visibility(a:Float)=min(1f,max(0f,a+.5f))
private fun Stage.shadowAt(x:Float,y:Float,z:Float,bias:Float):Float {
    if(x<0 || y<0 || x>=S-1 || y>=S-1) return 1f
    val i=x.toInt();val j=y.toInt()
    val u=x-i;val v=y-j;val p=i+j*S
    val h=z+bias
    val k=40f
    val a=visibility((h-shadow[p])*k);val b=visibility((h-shadow[p+1])*k)
    val c=visibility((h-shadow[p+S])*k);val d=visibility((h-shadow[p+1+S])*k)
    return ((1-u)*a+u*b)*(1-v)+v*((1-u)*c+u*d)
}
private fun power(u:Float,n:Int):Float {
    var a=u.coerceIn(0f,1f)
    if(n>0)a*=a
    if(n>1)a*=a
    if(n>2)a*=a
    if(n>3)a*=a
    if(n>4)a*=a
    if(n>5)a*=a
    if(n>6)a*=a
    if(n>7)a*=a
    return a
}
private fun Stage.occlusion(i:Int,z:Float,px:Float,py:Float,pz:Float,rad:Int,k:Float):Float {
    val screen=z/f.toFloat()
    var v=0f
    var j=0
    while(j<8) {
        val sign=if((j and 1)==0)1 else -1
        val d=if(j<4)rad else max(1,(rad*23)/100)
        val a=if((j and 2)==0)d*sign else 0
        val b=if((j and 2)==0)0 else d*sign
        val x=if(j<4)a else a-b;val y=if(j<4)b else b+a
        val e=i+x+y*w
        if(e>=0&&e<sz) {
            val iz=depth[e]
            if(iz>.00001f) {
                val dz=z-1f/iz
                val lateral=(x*px+y*py)*screen
                val f=dz*pz+lateral-.001f
                val dist=dz*dz+(x*x+y*y)*screen*screen+.0000005f
                if(f>0f) v+=min(1f,f/sqrt(dist))*(1f/(1f+dist*k))
            }
        }
        j++
    }
    return max(.20f,1f-v*.185f)
}
fun Stage.shade() {
    val nf=f.toFloat();val mx=(w-1)*.5f;val my=(h-1)*.5f
    val ex=eye.x.toFloat();val ey=eye.y.toFloat();val ez=eye.z.toFloat()
    val fx=dir.x.toFloat();val fy=dir.y.toFloat();val fz=dir.z.toFloat()
    val rx=right.x.toFloat();val ry=right.y.toFloat();val rz=right.z.toFloat()
    val ux=up.x.toFloat();val uy=up.y.toFloat();val uz=up.z.toFloat()
    val lx=sun.x.toFloat();val ly=sun.y.toFloat();val lz=sun.z.toFloat()
    val ax=sunU.x.toFloat();val ay=sunU.y.toFloat();val az=sunU.z.toFloat()
    val bx=sunV.x.toFloat();val by=sunV.y.toFloat();val bz=sunV.z.toFloat()
    val aoX=(S*.5 - (sunU dot sunP)).toFloat();val aoY=(S*.5-(sunV dot sunP)).toFloat();val aoZ=(-sun dot sunP).toFloat()
    val nLamp=lamps.size
    val ls=FloatArray(nLamp*7)
    for(j in 0 until nLamp){
        val p=lamps[j];val b=j*7
        ls[b]=p.p.x.toFloat();ls[b+1]=p.p.y.toFloat();ls[b+2]=p.p.z.toFloat()
        ls[b+3]=p.color.x.toFloat();ls[b+4]=p.color.y.toFloat();ls[b+5]=p.color.z.toFloat();ls[b+6]=sq(p.radius).toFloat()
    }
    val rad=max(3,(h*.020).toInt())
    val bias=(1.45/sunScale).toFloat()
    val hazeR=haze.x.toFloat();val hazeG=haze.y.toFloat();val hazeB=haze.z.toFloat()
    val ar=ground.x.toFloat();val ag=ground.y.toFloat();val ab=ground.z.toFloat()
    val dr=sky.x.toFloat()-ar;val dg=sky.y.toFloat()-ag;val db=sky.z.toFloat()-ab
    val kr=key.x.toFloat();val kg=key.y.toFloat();val kb=key.z.toFloat()
    val begin=fogStart.toFloat();val end=fogEnd.toFloat();val den=air.toFloat()
    val aoF=ao.toFloat()
    val weight=(36.0/sq(focus*.30)).toFloat()
    for(y in 0 until h) {
        val dy=(my-y)/nf
        val rowX=fx+ux*dy;val rowY=fy+uy*dy;val rowZ=fz+uz*dy
        var i=w*y
        for(x in 0 until w){
            val mat=mtl[i]
            if(mat==null) {
                red[i]=deep.x.toFloat();green[i]=deep.y.toFloat();blue[i]=deep.z.toFloat();i++;continue
            }
            val dx=(x-mx)/nf
            val tx=rowX+rx*dx;val ty=rowY+ry*dx;val tz=rowZ+rz*dx
            val z=1f/depth[i]
            val px=ex+tx*z;val py=ey+ty*z;val pz=ez+tz*z
            val x0=normalX[i];val y0=normalY[i];val z0=normalZ[i]
            val nf0=1f/sqrt(x0*x0+y0*y0+z0*z0+1e-10f)
            val dotEye=tx*x0+ty*y0+tz*z0
            val k=if(dotEye>0f)-nf0 else nf0
            val nx=x0*k;val ny=y0*k;val nz=z0*k
            val cameraLength=1f/sqrt(1f+dx*dx+dy*dy)
            val nv=-dotEye*k*cameraLength
            val rr=2f*nv*nx+tx*cameraLength;val rg=2f*nv*ny+ty*cameraLength;val rb=2f*nv*nz+tz*cameraLength
            val tex=mat.tex
            var value=1f
            if(tex!=null) {
                val a=(texS[i]*mat.scale).toInt() and tex.mask
                val b=(texT[i]*mat.scale).toInt() and tex.mask
                value=tex.a[a+b*tex.size]
            }
            val m=mat.metal;val spec=mat.spec;val albedo=1f-m*.51f
            val cr=mat.r*value;val cg=mat.g*value;val cb=mat.b*value
            val aoFactor=if(aoF>0f&&mat.e<.3f)1f-aoF*(1f-occlusion(i,z,nx*rx+ny*ry+nz*rz,-nx*ux-ny*uy-nz*uz,-dotEye*k,rad,weight)) else 1f
            val metalR=1f+(cr-1f)*m;val metalG=1f+(cg-1f)*m;val metalB=1f+(cb-1f)*m
            val fres=power(1f-nv,2)
            val skySpec=(.5f+.5f*rg)
            val refl=spec*((m*.5f+.16f)*power(skySpec,2)+(.02f+m*.48f)*fres)
            val stripe=if(m>.1f) {
                val q=rg+.35f*rr-.24f*rb
                val u=max(0f,1f-abs(q-.48f)*6f)
                val b=max(0f,1f-abs(rr+.4f*rb+.55f)*7f)
                (.82f*u*u+.31f*b*b)*m*spec*value
            } else 0f
            val sh=.5f+.5f*ny
            val shine=refl+stripe
            val e=mat.e
            var r=(albedo*cr*(ar+dr*sh)+metalR*shine*(ar+dr*skySpec+.26f))*aoFactor+cr*e
            var g=(albedo*cg*(ag+dg*sh)+metalG*shine*(ag+dg*skySpec+.25f))*aoFactor+cg*e
            var b=(albedo*cb*(ab+db*sh)+metalB*shine*(ab+db*skySpec+.22f))*aoFactor+cb*e
            val nl=nx*lx+ny*ly+nz*lz
            if(nl>0f){
                val vis=if(shadows)shadowAt(px*ax+py*ay+pz*az+aoX,px*bx+py*by+pz*bz+aoY,px*lx+py*ly+pz*lz+aoZ,bias*(1f+.55f/(nl+.18f))) else 1f
                if(vis>0f){
                    val sheen=power(rr*lx+rg*ly+rb*lz,mat.gloss)*spec*(1.15f+1.3f*fres)*value
                    val base=albedo*nl
                    val intensity=vis*(.84f+.16f*aoFactor)
                    r+=kr*intensity*(cr*base+metalR*sheen)
                    g+=kg*intensity*(cg*base+metalG*sheen)
                    b+=kb*intensity*(cb*base+metalB*sheen)
                }
            }
            var l=0
            while(l<ls.size) {
                val cx=ls[l]-px;val cy=ls[l+1]-py;val cz=ls[l+2]-pz
                val dist=(cx*cx+cy*cy+cz*cz+.00001f)
                val diffuse=cx*nx+cy*ny+cz*nz
                if(diffuse>0){
                    val len=1f/sqrt(dist)
                    val att=aoFactor/(dist+ls[l+6])
                    val sheen=power((rr*cx+rg*cy+rb*cz)*len,max(2,mat.gloss-1))*spec*value*1.6f
                    val base=diffuse*len*albedo
                    r+=ls[l+3]*att*(cr*base+metalR*sheen)
                    g+=ls[l+4]*att*(cg*base+metalG*sheen)
                    b+=ls[l+5]*att*(cb*base+metalB*sheen)
                }
                l+=7
            }
            val u=den*max(0f,min(z,end)-begin)
            val tr=1f/(1f+u*(1f+u*(.50f+u*.25f)))
            red[i]=hazeR+(r-hazeR)*tr; green[i]=hazeG+(g-hazeG)*tr; blue[i]=hazeB+(b-hazeB)*tr
            i++
        }
    }
}
