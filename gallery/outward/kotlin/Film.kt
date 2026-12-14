import kotlin.math.*

// Participating light and local cones. Integrate on a coarse lattice then bilinearly filter.
fun Stage.scatter() {
    if(rayColor==O&&beams.isEmpty())return
    val step=if(w>=900)7 else 4
    val nx=w/step+2;val ny=h/step+2
    val a=FloatArray(nx*ny*3);val n=24
    val rcx=rayColor.x.toFloat();val rcy=rayColor.y.toFloat();val rcz=rayColor.z.toFloat()
    val su=(S*.5+((eye-sunP) dot sunU)).toFloat();val sv=(S*.5+((eye-sunP) dot sunV)).toFloat();val sz0=((eye-sunP) dot sun).toFloat()
    for(y in 0 until ny)for(x in 0 until nx) {
        val ix=min(w-1,x*step);val iy=min(h-1,y*step)
        val ray=dir+right*((x*step-w*.5)/f)+up*((h*.5-y*step)/f)
        val z=min(rayEnd,1.0/depth[ix+iy*w])
        if(z<=rayStart)continue
        val dt=((z-rayStart)/n).toFloat();val phi=rr(x*6783+y*78912)*.9
        var d=(rayStart+dt*phi).toFloat()
        val a1=(ray dot sunU).toFloat();val a2=(ray dot sunV).toFloat();val a3=(ray dot sun).toFloat()
        val qx=ray.x.toFloat();val qy=ray.y.toFloat();val qz=ray.z.toFloat()
        var r=0f;var g=0f;var b=0f
        for(i in 0 until n){
            val u=(su+d*a1).toInt();val v=(sv+d*a2).toInt()
            if(u in 0 until S && v in 0 until S && sz0+d*a3>shadow[u+S*v]) {
                r+=rcx;g+=rcy;b+=rcz
            }
            for(j in 0 until beams.size){
                val l=beams[j]
                val px=eye.x-l.origin.x+qx*d;val py=eye.y-l.origin.y+qy*d;val pz=eye.z-l.origin.z+qz*d
                val h0=px*l.z.x+py*l.z.y+pz*l.z.z
                if(h0>.0&&h0<l.limit) {
                    val rr=l.radius+l.slope*h0
                    val d2=px*px+py*py+pz*pz-h0*h0
                    if(d2<rr*rr) {
                        val s=(1-d2/(rr*rr))*(1-h0/l.limit)
                        r+=(s*l.strength.x).toFloat();g+=(s*l.strength.y).toFloat();b+=(s*l.strength.z).toFloat()
                    }
                }
            }
            d+=dt
        }
        val p=(x+y*nx)*3;a[p]=r*dt;a[p+1]=g*dt;a[p+2]=b*dt
    }
    for(y in 0 until h){
        val dy=(y%step).toFloat()/step
        for(x in 0 until w){
            val ix=x/step;val iy=y/step;val dx=(x%step).toFloat()/step
            val i=(ix+iy*nx)*3;val j=i+nx*3
            val q=y*w+x
            red[q]+=(a[i]*(1-dx)+a[i+3]*dx)*(1-dy)+(a[j]*(1-dx)+a[j+3]*dx)*dy
            green[q]+=(a[i+1]*(1-dx)+a[i+4]*dx)*(1-dy)+(a[j+1]*(1-dx)+a[j+4]*dx)*dy
            blue[q]+=(a[i+2]*(1-dx)+a[i+5]*dx)*(1-dy)+(a[j+2]*(1-dx)+a[j+5]*dx)*dy
        }
    }
}
fun Stage.sprites() {
    for(s in specks){
        val p=s.p-eye
        val z=p dot dir
        if(z<near)continue
        val cx=(w*.5+f*(p dot right)/z-.5).toFloat();val cy=(h*.5-f*(p dot up)/z-.5).toFloat()
        val r=max(1.0,s.rad*f/z).toFloat()
        val h0=if(s.kind==3)max(r*.025f,1.1f) else r
        val x0=max(0,floor(cx-r).toInt());val x1=min(w-1,ceil(cx+r).toInt())
        val y0=max(0,floor(cy-h0).toInt());val y1=min(h-1,ceil(cy+h0).toInt())
        if(x1<x0||y1<y0)continue
        val r0=s.color.x.toFloat();val g0=s.color.y.toFloat();val b0=s.color.z.toFloat()
        val iz=(1.0/z).toFloat()
        val limit=1f/(z-s.rad*.18).coerceAtLeast(near).toFloat()
        for(y in y0..y1){
            val dy=(y-cy)/h0
            for(x in x0..x1) {
                val i=y*w+x
                if(depth[i]>limit)continue
                val dx=(x-cx)/r;val d=dx*dx+dy*dy
                if(d>=1f)continue
                val u=1f-d
                val k=when(s.kind) {
                    0 -> u*u*u/(1f+5f*d)
                    1 -> min(1f,u*4f)
                    2 -> max(0f,1f-abs(d-.72f)*4.5f)*(.22f+.12f*dy+.7f*abs(dx*dy))+max(0f,1f-10f*((dx+.39f)*(dx+.39f)+(dy+.51f)*(dy+.51f)))
                    3 -> u*u/(1f+dy*dy*4f)
                    4 -> u*u*.55f
                    5 -> u
                    6 -> max(0f,1f-abs(d-.78f)*6f)
                    else-> u*u
                }
                val a=(k*s.fade.toFloat()).coerceAtMost(1f)
                val trans=if(s.kind==4)1f-a else 1f
                red[i]=red[i]*trans+r0*a;green[i]=green[i]*trans+g0*a;blue[i]=blue[i]*trans+b0*a
            }
        }
    }
}
private fun blur(w:Int,h:Int,a:FloatArray,t:FloatArray,r:Int) {
    val k=1f/(2*r+1)
    for(y in 0 until h) {
        val base=y*w
        var sum=0f
        for(i in -r..r)sum+=a[base+i.coerceIn(0,w-1)]
        for(x in 0 until w) {t[x+base]=sum*k;sum+=a[base+min(w-1,x+r+1)]-a[base+max(0,x-r)]}
    }
    for(x in 0 until w) {
        var sum=0f
        for(i in -r..r)sum+=t[x+w*i.coerceIn(0,h-1)]
        for(y in 0 until h) {a[x+y*w]=sum*k;sum+=t[x+w*min(h-1,y+r+1)]-t[x+w*max(0,y-r)]}
    }
}
fun Stage.halo(){
    if(bloom<.0001)return
    val q=if(w>1000)6 else 4;val nx=(w+q-1)/q;val ny=(h+q-1)/q
    val tmp=FloatArray(nx*ny);val dst=FloatArray(nx*ny)
    val k=(bloom/(q*q)).toFloat()
    val threshold=(.29/exposure).toFloat()
    for(channel in arrayOf(red,green,blue)) {
        java.util.Arrays.fill(dst,0f)
        for(y in 0 until h)for(x in 0 until w){
            val c=channel[x+y*w]
            dst[x/q+(y/q)*nx]+=min(9f,max(0f,c-threshold))
        }
        val r=max(1,(ny*.017).toInt())
        blur(nx,ny,dst,tmp,r);blur(nx,ny,dst,tmp,r)
        val broad=dst.copyOf()
        blur(nx,ny,broad,tmp,r*4);blur(nx,ny,broad,tmp,r*4)
        for(i in dst.indices)dst[i]=(dst[i]+broad[i]*.8f)*k
        for(y in 0 until h){
            val fy=max(0f,(y+.5f)/q-.5f);val j=fy.toInt();val t=fy-j
            val p=j*nx;val b=min(ny-1,j+1)*nx
            for(x in 0 until w){
                val fx=max(0f,(x+.5f)/q-.5f)
                val a=fx.toInt();val c=min(nx-1,a+1);val s=fx-a
                channel[y*w+x]+=(dst[p+a]+(dst[p+c]-dst[p+a])*s)*(1-t)+(dst[b+a]+(dst[b+c]-dst[b+a])*s)*t
            }
        }
    }
}
private fun curve(v:Float):Float {
    val x=max(0f,v)
    return sqrt(min(1.0f,(x*(1.68f*x+.12f))/(x*(1.60f*x+.67f)+.21f)))
}
private val grainTable=FloatArray(65536){(rr(it*171531)-.5).toFloat()}
fun Stage.finish() {
    // Reuse the normal buffers for the raw projected colours.
    val r=normalX;val g=normalY;val b=normalZ
    val strength=(aperture*h*.012).toFloat()
    val exp=exposure.toFloat()
    val vign=vignette.toFloat()
    val F=focus.toFloat()
    val taps=9
    val tx=FloatArray(taps){(sqrt((it+.5)/taps)*cos(it*2.39996)).toFloat()}
    val ty=FloatArray(taps){(sqrt((it+.5)/taps)*sin(it*2.39996)).toFloat()}
    for(y in 0 until h) {
        val dy=(y+.5f)/h-.5f
        for(x in 0 until w) {
            val i=y*w+x
            val dx=(x+.5f)/w-.5f
            var cr=red[i];var cg=green[i];var cb=blue[i]
            val coc=min(h*.016f,abs(1f-depth[i]*F)*strength)
            if(coc>.73f) {
                var j=0;var count=1f
                while(j<taps) {
                    val p=(x+(tx[j]*coc).roundToInt()).coerceIn(0,w-1)
                    val q=(y+(ty[j]*coc).roundToInt()).coerceIn(0,h-1)
                    val e=p+q*w
                    if(depth[e]<=depth[i]*1.03f || abs(1f-depth[e]*F)*strength>coc*.75f) {
                        cr+=red[e];cg+=green[e];cb+=blue[e];count++
                    }
                    j++
                }
                cr/=count;cg/=count;cb/=count
            }
            val rad=dx*dx+dy*dy
            val e=exp*max(.15f,1f-vign*rad*(1.0f+1.5f*rad))
            r[i]=curve(cr*e);g[i]=curve(cg*e);b[i]=curve(cb*e)
        }
    }
    val grainAmount=grain.toFloat();val cs=contrast.toFloat()
    for(y in 0 until h)for(x in 0 until w){
        val i=x+y*w
        val a=max(0,i-1);val c=min(sz-1,i+1);val j=max(0,i-w);val k=min(sz-1,i+w)
        val dx=abs(g[a]-g[c])+abs(r[a]-r[c])*.6f+abs(b[a]-b[c])*.5f
        val dy=abs(g[j]-g[k])+abs(r[j]-r[k])*.6f+abs(b[j]-b[k])*.5f
        val amount=min(.10f,.018f+.13f*(dx+dy))
        val base=1f-4f*amount
        val e=(.5f-.5f*cs+grainTable[(i*719+y*31337) and 65535]*grainAmount)*255f+.5f
        val scale=255f*cs
        output[i*4+3]=(-1).toByte()
        output[i*4]=((r[i]*base+(r[a]+r[c]+r[j]+r[k])*amount)*scale+e).toInt().coerceIn(0,255).toByte()
        output[i*4+1]=((g[i]*base+(g[a]+g[c]+g[j]+g[k])*amount)*scale+e).toInt().coerceIn(0,255).toByte()
        output[i*4+2]=((b[i]*base+(b[a]+b[c]+b[j]+b[k])*amount)*scale+e).toInt().coerceIn(0,255).toByte()
    }
}
