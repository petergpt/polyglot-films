import static java.lang.Math.*;
import java.util.Arrays;

/** A miniature perspective renderer. All lengths are metres. Y is up, +Z faces the lens. */
class Light {
    static final double TAU=2*PI;
    record V(double x,double y,double z) {
        V add(V b){return new V(x+b.x,y+b.y,z+b.z);}
        V plus(double dx,double dy,double dz){return new V(x+dx,y+dy,z+dz);}
        V sub(V b){return new V(x-b.x,y-b.y,z-b.z);}
        V mul(double k){return new V(k*x,k*y,k*z);}
        V at(V b,double f){return new V(x+b.x*f,y+b.y*f,z+b.z*f);}
        V lerp(V b,double f){return new V(x+(b.x-x)*f,y+(b.y-y)*f,z+(b.z-z)*f);}
        V cross(V b){return new V(y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x);}
        double dot(V b){return x*b.x+y*b.y+z*b.z;}
        double len(){return sqrt(dot(this));}
        V unit(){return mul(1/max(1e-12,len()));}
        V rot(double a){return new V(cos(a)*x-sin(a)*y,sin(a)*x+cos(a)*y,z);}
        V turn(double a){return new V(cos(a)*x+sin(a)*z,y,cos(a)*z-sin(a)*x);}
    }
    static V v(double x,double y,double z){return new V(x,y,z);}
    static final V X=v(1,0,0),Y=v(0,1,0),Z=v(0,0,1),O=v(0,0,0);
    static double sat(double a){return max(0,min(1,a));}
    static double ease(double a,double b,double t){double u=sat((t-a)/(b-a));return u*u*(3-2*u);}
    static double sq(double x){return x*x;}
    static double peak(double t,double c,double w){return exp(-sq((t-c)/w));}
    static double mix(double a,double b,double t){return a+t*(b-a);}
    static double fract(double a){return a-floor(a);}
    static double rnd(int i){i ^= i>>>16;i*=0x7feb352d;i^=i>>>15;i*=0x846ca68b;i^=i>>>16;return (i&0x7fffffff)*4.656612873077393e-10;}
    static double noise(double x){int ix=(int)floor(x);double t=x-ix;return mix(rnd(ix),rnd(ix+1),t*t*(3-2*t));}
    static V bez(V a,V b,V c,double t){return a.lerp(b,t).lerp(b.lerp(c,t),t);}
    static V bez(V a,V b,V c,V d,double t){return bez(a,b,c,t).lerp(bez(b,c,d,t),t);}
    static int clip(double n){return n>255?255:n<0?0:(int)n;}
    static int rgb(double r,double g,double b){return clip(r)<<16|clip(g)<<8|clip(b);}
    static int r(int c){return c>>>16&255;} static int g(int c){return c>>8&255;} static int b(int c){return c&255;}
    static int tint(int c,double s){return rgb(r(c)*s,g(c)*s,b(c)*s);}
    static int blend(int a,int b,double t){return rgb(mix(r(a),r(b),t),mix(g(a),g(b),t),mix(b(a),b(b),t));}
    static int plus(int c,double r,double g,double b){return rgb(r(c)+r,g(c)+g,b(c)+b);}
    static int over(int c,int src,double f){
        int t=(int)(f*256),u=256-t;
        return (((c&0xff00ff)*u+(src&0xff00ff)*t)&0xff00ff00)>>>8 | (((c&65280)*u+(src&65280)*t)&0xff0000)>>>8;
    }
    final int w,h,aa,bw,bh;
    final int[] pixels,mesh;
    final float[] depth;
    final byte[] out;
    double cl,sl,time,yaw,pitch,dist,fov,focal,cy,cx,cyaw,syaw,cp,sp,track,spin,crank,gust,lean,shock,wob,flap,pride;
    V aim,right,up,eye,view;
    int xmin,xmax,ymin,ymax;
    Light(int width,int height){
        w=width;h=height;
        aa=2;
        bw=w*aa;bh=h*aa;
        pixels=new int[w*h];mesh=new int[bw*bh];depth=new float[bw*bh];out=new byte[3*w*h];
    }
    void action(double t){
        time=t;
        shock=peak(t,3.21,.162);gust=peak(t,3.51,.52);
        flap=ease(3.04,3.58,t)*(1-ease(4.06,4.89,t));
        pride=ease(4.42,5.28,t);
        double turn=ease(-.76,3.73,t);
        yaw=.435*(1-turn)+.054*gust+.022*sin(t*.93);
        pitch=.073-.017*turn+.013*gust;
        fov=4.526+.048*turn+.29*flap+.12*pride;
        dist=8.62+.9*turn;
        track=3.53*t-.12*(1+tanh((t-3.52)*2))+.043*sin(t*1.36);
        spin=track/.688;
        crank=spin*18/31+.27;
        wob=.012*cos(crank*2)+.006*sin(9.8*t);
        lean=.028*sin(crank)+.058*shock-.104*gust+.048*peak(t,4.21,.24);
        cl=cos(lean);sl=sin(lean);
        cyaw=cos(yaw);syaw=sin(yaw);cp=cos(pitch);sp=sin(pitch);
        aim=v(-.015+.013*turn,1.959+.04*flap+.022*pride,0);
        right=v(cyaw,0,-syaw);up=v(-syaw*sp,cp,-cyaw*sp);view=v(syaw*cp,sp,cyaw*cp);eye=aim.at(view,dist);
        focal=h*dist/fov;cx=w*.5;cy=h*.5;
        xmin=bw;xmax=0;ymin=bh;ymax=0;
        Arrays.fill(depth,100f);Arrays.fill(shadowMap,-100f);
    }
    V project(V a){
        V d=a.sub(aim);double z=dist-d.dot(view),s=focal/z;
        return v(cx+s*d.dot(right),cy-s*d.dot(up),z);
    }
    // Matte porcelain, satin lacquer, nickel, vitreous eyes, keratin, fibre, unlit accents.
    static final int MAT=0,LAC=1,NICKEL=2,GLASS=3,HORN=4,DOWN=5,FLAT=6,BRASS=7,VELVET=8,POUCH=9;
    static final V key=v(-.47,.79,.40).unit(), sun=v(-.55,.30,-.74).unit();
    int shade(V p,V n,int col,int mat,double oc){
        if(mat==FLAT)return col;
        V e=eye.sub(p).unit();
        double nv=n.dot(e),rim=1-sat(nv);
        double k=n.dot(key),s=n.dot(sun),sky=n.y(),warm=sat(.44+s*.64);
        double soft=.67+.27*k+.091*sky+.055*nv;
        double fres=sq(rim)*(.38+.62*warm);
        double kr=sat(2*k*nv-e.dot(key));
        double sr=sat(2*s*nv-e.dot(sun));
        double sunbeam=sat(s*1.28+.04)*(.63+.37*sat(s*1.5));
        double spec=0;
        if(mat==NICKEL||mat==BRASS||mat==LAC||mat==GLASS){
            double ry=2*sky*nv-e.y(),rx=2*n.x()*nv-e.x();
            double stripe=1-ease(.018,.16,abs(ry-.03));
            double refl=.21+.69*ease(.08,.28,ry)+.4*ease(-.18,-.82,ry)+stripe*.72;
            double pin=pow(kr,63)+pow(sr,52);
            refl+=.28*pow(sat(.5-.5*rx),5);
            if(mat==NICKEL||mat==BRASS){
                return rgb((r(col)*refl+pin*250+fres*107+stripe*13)*oc,(g(col)*refl+pin*208+fres*87)*oc,(b(col)*(refl+.115*ry)+pin*162+fres*64)*oc);
            }
            if(mat==LAC)spec=refl*20+pin*219+sq(stripe)*48+fres*87;
            else spec=pow(kr,94)*160+pow(sr,100)*210+sq(fres)*58+max(ry,0)*20;
        }else if(mat==POUCH){
            double filter=.23+.11*rim+.17*warm;
            soft+=filter;spec=pow(kr,32)*27+18*fres;
        }else if(mat==HORN){
            spec=pow(kr,24)*43+pow(sr,22)*77+fres*26;
            soft+=.03;
        }else if(mat==VELVET){
            spec=pow(kr,15)*15+fres*20;
        }else if(mat==DOWN){
            soft+=.037;spec=6*sq(kr)+3;
        }
        double glimmer=fres*(mat==DOWN?122:68)+sunbeam*22;
        double bounce=sat(-sky-.25);
        double shade=sat(.26-.64*k);
        return rgb(((soft-.063*shade+.32*sunbeam+.12*bounce)*r(col)+spec+glimmer+9*bounce)*oc,
                   ((soft+.15*sunbeam+.036*bounce)*g(col)+.93*spec+.69*glimmer+6*shade)*oc,
                   ((soft+.17*shade-.08*sunbeam)*b(col)+.8*spec+.28*glimmer+17*shade+11*bounce)*oc);
    }
    // A second orthographic raster from the high, soft key. Coordinates follow the rider.
    static final V light=v(-.529,.816,.407).unit(),uLight=v(.816,.529,0).unit(),vLight=light.cross(uLight);
    static final int RES=1408;
    static final double RANGE=RES/6.9;
    final float[] shadowMap=new float[RES*RES];
    static final int[] sampleSet={1,RES,2*RES+1,2-RES,RES-4,4*RES+1,3*RES+3,3*RES-3,6*RES-2,2*RES+6,5*RES+4,5*RES-4};
    void cast(P a,P d,P e){
        if(a.lv>d.lv){P o=a;a=d;d=o;}
        if(d.lv>e.lv){P o=e;e=d;d=o;}
        if(a.lv>d.lv){P o=a;a=d;d=o;}
        int y0=max(0,(int)ceil(a.lv)),y1=min(RES,(int)ceil(e.lv));
        if(y0>=y1)return;
        float dx=d.lu-a.lu,dy=d.lv-a.lv,hx=e.lu-a.lu,hy=e.lv-a.lv;
        float det=dx*hy-dy*hx;
        if(abs(det)<1e-6f)return;
        float zz=d.lz-a.lz,z3=e.lz-a.lz,zx=(zz*hy-z3*dy)/det,zy=(z3*dx-zz*hx)/det;
        float m0=hx/hy,m1=dy==0?0:dx/dy,m2=dy==hy?0:(hx-dx)/(hy-dy);
        for(int y=y0;y<y1;y++){
            float t=y-a.lv,xl=a.lu+t*m0,xr=y<d.lv?a.lu+t*m1:d.lu+(y-d.lv)*m2;
            int x0=max(0,(int)ceil(min(xl,xr))),x1=min(RES,(int)ceil(max(xl,xr)));
            float z=a.lz+zx*(x0-a.lu)+zy*t;
            for(int i=y*RES+x0,end=y*RES+x1;i<end;i++,z+=zx)shadowMap[i]=max(shadowMap[i],z);
        }
    }
    static float contribution(float d){return min(1f,max(0f,d*14f));}
    float shadeAt(double px,double py,float z){
        V p=view.mul(dist-z).at(right,(px-cx)*z/focal).at(up,(cy-py)*z/focal);
        int x=(int)(p.dot(uLight)*RANGE+RES*.5+.5),y=(int)(p.dot(vLight)*RANGE+RES*.5+.5);
        if(x<9||y<9||x>=RES-9||y>=RES-9)return 0;
        int mid=y*RES+x;
        float z0=(float)p.dot(light)+.014f;
        float sum=0;
        for(int k=0;k<sampleSet.length;k++){
            int off=sampleSet[k];
            float threshold=z0+k*.0021f;
            sum+=contribution(shadowMap[mid-off]-threshold)+contribution(shadowMap[mid+off]-threshold);
        }
        return sum/24;
    }
    record P(float x,float y,float z,int col,float lu,float lv,float lz){}
    P vertex(V point,V normal,int c,int mat,double ao){
        point=v(point.x(),point.y()*cl-point.z()*sl,point.z()*cl+point.y()*sl);
        normal=v(normal.x(),normal.y()*cl-normal.z()*sl,normal.z()*cl+normal.y()*sl);
        V q=project(point);
        V p=point.sub(aim);
        return new P((float)(aa*q.x()-.5),(float)(aa*q.y()-.5),(float)q.z(),shade(point,normal,c,mat,ao),
            (float)(p.dot(uLight)*RANGE+RES*.5),(float)(p.dot(vLight)*RANGE+RES*.5),(float)p.dot(light));
    }
    void triangle(P a,P d,P e){
        cast(a,d,e);
        if(a.y>d.y){P o=a;a=d;d=o;}
        if(d.y>e.y){P o=e;e=d;d=o;}
        if(a.y>d.y){P o=a;a=d;d=o;}
        int y0=max(0,(int)ceil(a.y)),y1=min(bh,(int)ceil(e.y));
        if(y0>=y1)return;
        float dx=d.x-a.x,dy=d.y-a.y,hx=e.x-a.x,hy=e.y-a.y;
        float det=dx*hy-dy*hx;
        if(abs(det)<1e-6f)return;
        float fx=hy/det,fy=-hx/det,gx=-dy/det,gy=dx/det;
        float zz=d.z-a.z,z3=e.z-a.z,zx=zz*fx+z3*gx,zy=zz*fy+z3*gy;
        int ar=r(a.col),ag=g(a.col),ab=b(a.col);
        float rr=r(d.col)-ar,r3=r(e.col)-ar,gg=g(d.col)-ag,g3=g(e.col)-ag,bb=b(d.col)-ab,b3=b(e.col)-ab;
        float rx=rr*fx+r3*gx,ry=rr*fy+r3*gy,sx=gg*fx+g3*gx,sy=gg*fy+g3*gy,bx=bb*fx+b3*gx,by=bb*fy+b3*gy;
        float m0=hx/hy,m1=dy==0?0:dx/dy,m2=dy==hy?0:(hx-dx)/(hy-dy);
        for(int y=y0;y<y1;y++){
            float t=y-a.y,xl=a.x+t*m0,xr=y<d.y?a.x+t*m1:d.x+(y-d.y)*m2;
            int x0=max(0,(int)ceil(min(xl,xr))),x1=min(bw,(int)ceil(max(xl,xr)));
            if(x0>=x1)continue;
            xmin=min(xmin,x0);xmax=max(xmax,x1); ymin=min(ymin,y);ymax=max(ymax,y+1);
            float u=x0-a.x,z=a.z+zx*u+zy*t,red=ar+.5f+rx*u+ry*t,green=ag+.5f+sx*u+sy*t,blue=ab+.5f+bx*u+by*t;
            int start=y*bw+x0,end=start+x1-x0;
            for(int i=start;i<end;i++,z+=zx,red+=rx,green+=sx,blue+=bx){
                if(z<depth[i]){
                    depth[i]=z;
                    mesh[i]=((int)red<<16)|((int)green<<8)|(int)blue;
                }
            }
        }
    }
    void strip(P[] a,P[] d){
        for(int j=1;j<a.length;j++){
            triangle(a[j-1],d[j-1],d[j]);
            triangle(a[j-1],d[j],a[j]);
        }
    }
    interface Path {V at(double t);}
    interface Pigment {int at(double t,double a);}
    interface Scalar {double at(double t);}
    // Sweep elliptical sections, allowing the conductor to vary the radius, tilt and pigment.
    void sweep(Path line,Path side,Scalar width,Scalar height,Pigment paint,int mat,int rows,int sides,double oc){
        P[] a=null;
        V[] centers=new V[rows+1];double[] widths=new double[rows+1],heights=new double[rows+1];
        for(int i=0;i<=rows;i++){
            double t=i/(double)rows; centers[i]=line.at(t);widths[i]=width.at(t);heights[i]=height.at(t);
        }
        V prior=null;
        for(int i=0;i<=rows;i++){
            double t=i/(double)rows;
            int hi=min(rows,i+1),lo=max(0,i-1);V p=centers[i],delta=centers[hi].sub(centers[lo]);
            double len=max(1e-8,delta.len()); V tangent=delta.mul(1/len);
            V guide=side==null?prior:side.at(t);
            if(guide==null||abs(guide.dot(tangent))>.9996)guide=abs(tangent.z())<.87?Z:Y;
            V q=tangent.cross(guide).unit(),s=q.cross(tangent).unit();
            prior=s;
            P[] curr=new P[sides+1];
            double wid=max(.00001,widths[i]),hei=max(.00001,heights[i]);
            double dw=(widths[hi]-widths[lo])/len,dh=(heights[hi]-heights[lo])/len;
            for(int j=0;j<sides;j++){
                double f=TAU*j/sides,u=cos(f),v=sin(f);
                V pos=p.at(s,u*wid).at(q,v*hei);
                V n=s.mul(u*hei).at(q,v*wid).at(tangent,-u*u*dw*hei-v*v*dh*wid).unit();
                curr[j]=vertex(pos,n,paint.at(t,f),mat,oc);
            }
            curr[sides]=curr[0];
            if(a!=null)strip(a,curr);
            a=curr;
        }
    }
    void stroke(Path path,Scalar radius,int c,int mat,int rows,int sides){
        sweep(path,null,radius,radius,(t,a)->c,mat,rows,sides,1);
    }
    void tube(Path path,double radius,int c,int mat,int rows,int sides){stroke(path,t->radius,c,mat,rows,sides);}
    void rod(V a,V b,double radius,int c,int mat,int sides){tube(t->a.lerp(b,t),radius,c,mat,1,sides);}
    void egg(V p,V a,V d,V e,int c,int mat,int sides){egg(p,a,d,e,(t,u)->c,mat,sides,1);}
    void egg(V p,V a,V d,V e,Pigment paint,int mat,int sides,double oc){
        V ia=a.mul(1/a.dot(a)),id=d.mul(1/d.dot(d)),ie=e.mul(1/e.dot(e));
        P[] prev=null;
        for(int i=0;i<=sides/2;i++){
            double f=(double)i/(sides/2),u=-cos(PI*f),v=sin(PI*f);
            P[] curr=new P[sides+1];
            for(int j=0;j<sides;j++){
                double t=TAU*j/sides,dx=cos(t)*v,dz=sin(t)*v;
                curr[j]=vertex(p.at(a,dx).at(d,u).at(e,dz),ia.mul(dx).at(id,u).at(ie,dz).unit(),paint.at(f,t),mat,oc);
            }
            curr[sides]=curr[0];
            if(prev!=null)strip(prev,curr);
            prev=curr;
        }
    }
    void oval(V p,double a,double d,double e,int c,int mat,int sides){egg(p,X.mul(a),Y.mul(d),Z.mul(e),c,mat,sides);}
    void ball(V p,double size,int c,int mat,int sides){oval(p,size,size,size,c,mat,sides);}
    // Paired opposite rays suppress darkening on sloping surfaces, while keeping concave contacts.
    float occ(float z,int ix,int off,float radius){
        float x=(z-depth[ix-off])/radius,y=(z-depth[ix+off])/radius;
        float a=x/(1+abs(x)),b=y/(1+abs(y));
        if(x>3)a=max(0,1-(x-3)*.34f); if(y>3)b=max(0,1-(y-3)*.34f);
        return max(0,a+b-.05f);
    }
    void resolve(){
        int f1=max(2,(int)(bw*.00185)),f2=max(3,(int)(bw*.0044)),f3=max(4,(int)(bw*.0104));
        float u=(float)(fov/bh);
        for(int y=max(0,ymin/2);y<min(h,(ymax+1)/2);y++){
            int k=y*w+xmin/2,x0=(xmin/2),x1=min(w,(xmax+1)/2);
            int top=y*2*bw+2*x0;
            for(int x=x0;x<x1;x++,k++,top+=2){
                float z=depth[top];int ix=top;
                if(z>50){z=depth[top+1];ix=top+1;}
                if(z>50){z=depth[top+bw];ix=top+bw;}
                if(z>50){z=depth[top+bw+1];ix=top+bw+1;}
                if(z>50)continue;
                float ao=1;
                if(x>f3&&y>f3&&x<w-f3&&y<h-f3){
                    float near=occ(z,ix,f1,u*f1)+occ(z,ix,bw*f1,u*f1);
                    float mid=occ(z,ix,(bw+1)*f2,u*f2*1.4f)+occ(z,ix,(bw-1)*f2,u*f2*1.4f);
                    float far=occ(z,ix,f3,u*f3)+occ(z,ix,bw*f3,u*f3);
                    ao=max(.6f,1-.102f*near-.095f*mid-.079f*far);
                }
                float shade=shadeAt(x+.5,y+.5,z);
                int bg=pixels[k],rr=0,gg=0,bb=0,back=0;
                for(int j=0;j<4;j++){
                    int q=top+(j&1)+(j>>1)*bw;
                    if(depth[q]>50)back++;
                    else{int a=mesh[q];rr+=r(a);gg+=g(a);bb+=b(a);}
                }
                pixels[k]=rgb(.25*(rr*ao*(1-.254*shade)+r(bg)*back),.25*(gg*ao*(1-.208*shade)+g(bg)*back),.25*(bb*(.09+.91*ao)*(1-.109*shade)+b(bg)*back));
            }
        }
    }
}
