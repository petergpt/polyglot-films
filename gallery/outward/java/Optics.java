import java.util.*;
import static java.lang.Math.*;

/**
 * Small forward renderer. Geometry sees a multisampled depth buffer and its own
 * light-space visibility map. Backplates, atmosphere and optics are procedural.
 * RGB is stored in display-like units with 10-bit headroom for hot highlights.
 */
abstract class Optics extends Maths {
    int w,h,W,H;
    double t,lens,near=.11;
    int[] col;
    byte[] rgb;
    float[] depth, shadow;
    float shadowMix=.46f;
    V eye,right,up,forward,sun;
    V shadowX,shadowY,shadowZ,shadowOrigin;
    int S;
    double shScale,shBias;
    boolean inLight,readLight;
    double hazeFar=1800,hazeStart=0,skyGain=1,key=.83,fill=.58,bounce=.27;
    double opacity=1,contrast=1.06,lift=2,chroma=1.02,exposure=1,vignette=.33,grain=1.35,bloom=.38;
    int upper=0x1a6887,horizon=0xebedef,sunshine=0xffe3b2,skyLight=0xdef3ff,earthLight=0xaaaaa0,fog=0xe2e6ef;
    double sunCore=.006,sunPower=1,sunGlare=.28;
    boolean wantsSun=true,additive=false,coarseCloud=false;
    int bw,bh;
    float[] haze,blur,temp;
    static final int MATTE=0,PAINT=1,METAL=2,CHROME=3,GLASS=4,SILK=5,ENAMEL=6,VELVET=7,RUBBER=8,EMIT=9;
    final ArrayList<Speck> fx=new ArrayList<>();

    void init(int width,int height){
        w=width;h=height;W=2*w;H=2*h;
        col=new int[W*H];depth=new float[W*H];rgb=new byte[w*h*4];
        bw=(w+5)/6;bh=(h+5)/6;
        haze=new float[bw*bh*3];blur=new float[haze.length];temp=new float[haze.length];
        S=min(2048,max(768,w));
        shadow=new float[S*S];
        prepare();
    }
    boolean loop(){return false;}
    void prepare(){}
    final void frame(double time){
        t=time;inLight=readLight=additive=false;opacity=1;
        Arrays.fill(depth,0);
        fx.clear();
        scene();
        fx.sort((a,b)->Float.compare(a.p.z,b.p.z));
        for(Speck p:fx)p.paint(this);
        post();
    }
    abstract void scene();

    void view(V position,V target,double hfov,double roll,V direction){
        eye=position;forward=target.sub(position).unit();
        V r=Y.cross(forward).unit(),u=forward.cross(r);
        right=r.mul(cos(roll)).ma(u,sin(roll));
        up=forward.cross(right);
        sun=direction.unit();
        lens=.5*W/tan(.5*hfov*D);
    }
    void palette(int top,int edge,int l,int sky,int ground,int mist,double reach){
        upper=top;horizon=edge;sunshine=l;skyLight=sky;earthLight=ground;fog=mist;hazeFar=reach;
    }
    static int high(double r,double g,double b){return min(1023,max(0,(int)r))<<20|min(1023,max(0,(int)g))<<10|min(1023,max(0,(int)b));}
    static int hi(int c){return (c>>20)&1023;}
    static int md(int c){return (c>>10)&1023;}
    static int lo(int c){return c&1023;}
    static int hdr(int c,double v){return high(R(c)*v,G(c)*v,B(c)*v);}
    static int blend(int a,int b,double f){
        return high(lerp(hi(a),hi(b),f),lerp(md(a),md(b),f),lerp(lo(a),lo(b),f));
    }
    static int add(int a,int c,double f){return high(hi(a)+R(c)*f,md(a)+G(c)*f,lo(a)+B(c)*f);}
    // Backplate in world coordinates, evaluated once at every native sample.
    void backdrop(){
        double m=2.0/lens;
        for(int y=0;y<h;y++){
            V mid=forward.ma(up,(.5*h-y-.5)*m).ma(right,(.5-.5*w)*m);
            double rx=mid.x,ry=mid.y,rz=mid.z;
            int i=2*y*W;
            for(int x=0;x<w;x++,i+=2){
                double inv=1/sqrt(rx*rx+ry*ry+rz*rz);
                double dx=rx*inv,dy=ry*inv,dz=rz*inv;
                int sky=sky(dx,dy,dz,x,y);
                col[i]=col[i+1]=col[i+W]=col[i+W+1]=sky;
                rx+=right.x*m;ry+=right.y*m;rz+=right.z*m;
            }
        }
    }
    int sky(double x,double y,double z,int px,int py){
        return skyBase(y,x*sun.x+y*sun.y+z*sun.z);
    }
    int skyBase(double y,double alignment){
        double a=1/(1+max(0,y)*4.8);
        int c=high(lerp(R(upper),R(horizon),a)*skyGain,lerp(G(upper),G(horizon),a)*skyGain,lerp(B(upper),B(horizon),a)*skyGain);
        if(!wantsSun)return c;
        double d2=max(0,2-2*alignment),p=.004/(d2+.005)+sunGlare/(d2*14+1);
        if(d2<sunCore*sunCore*1.15)p+=2.55*sm(1.15,.84,d2/(sunCore*sunCore));
        return add(c,sunshine,p*sunPower);
    }
    double fogAt(double z){
        double d=max(0,(z-hazeStart)/hazeFar);
        return min(1,d*(1.86-.87*min(1,d)));
    }
    void casts(V center,double radius,Runnable shapes){
        shadowZ=sun.neg();shadowX=(abs(sun.y)>.99?Z:Y).cross(shadowZ).unit();shadowY=shadowZ.cross(shadowX);
        shScale=(S-4)*.5/radius;shBias=2.0/shScale;shadowOrigin=center;
        Arrays.fill(shadow,Float.NEGATIVE_INFINITY);
        inLight=true;
        shapes.run();
        inLight=false;readLight=true;
        shapes.run();
        readLight=false;
    }
    /** A perspective point with camera depth, lit colour and optional light projection. */
    static final class P {
        float x,y,z,d,r,g,b,sx,sy,sz,occ=1;
        P(double x,double y,double z,double r,double g,double b){
            this.x=(float)x;this.y=(float)y;this.z=(float)z;d=(float)(1/z);
            this.r=(float)r;this.g=(float)g;this.b=(float)b;
        }
    }
    P raw(V a,double r,double g,double b){return proj(a,r,g,b,false);}
    P raw(V a,int c){return raw(a,R(c),G(c),B(c));}
    P lit(V a,double r,double g,double b){return proj(a,r,g,b,true);}
    P lit(V a,int c){return lit(a,R(c),G(c),B(c));}
    P glow(V a,int c,double q){return lit(a,R(c)*q,G(c)*q,B(c)*q);}
    P proj(V a,double r,double g,double b,boolean mist){
        if(inLight){
            V p=a.sub(shadowOrigin);
            return new P(p.dot(shadowX)*shScale+.5*S,p.dot(shadowY)*shScale+.5*S,p.dot(sun),0,0,0);
        }
        V to=a.sub(eye);double z=to.dot(forward);
        if(abs(z)<1e-7)z=1e-7;
        if(mist){
            double u=fogAt(z);
            r=lerp(r,R(fog),u);g=lerp(g,G(fog),u);b=lerp(b,B(fog),u);
        }
        P q=new P(.5*W+lens*to.dot(right)/z,.5*H-lens*to.dot(up)/z,z,r,g,b);
        if(readLight){
            V p=a.sub(shadowOrigin);
            q.sx=(float)(p.dot(shadowX)*shScale+.5*S);
            q.sy=(float)(p.dot(shadowY)*shScale+.5*S);
            q.sz=(float)(p.dot(sun)+shBias);
        }
        return q;
    }
    P point(V a,V n,int c,int material){
        if(inLight)return raw(a,0);
        if(material==EMIT)return glow(a,c,1.6);
        V e=eye.sub(a).unit();
        double v=n.dot(e),d=n.dot(sun),diff=max(0,d),sky=.52+.48*n.y;
        double direct=key*(.88*diff+.12*max(0,.5+d*.5)),indirect=fill*(.35+.65*sky),ground=bounce*(1-sky);
        double fres=1-abs(v);fres*=fres*fres;
        double spec=0,reflect=0;
        double h=max(0,2*d*v-sun.dot(e)),h2=h*h,h4=h2*h2,h8=h4*h4,h16=h8*h8,h32=h16*h16,h64=h32*h32,h128=h64*h64;
        switch(material){
            case PAINT -> {spec=.11*h8+.38*h64;reflect=.055+.27*fres;}
            case METAL -> {spec=.25*h16+.81*h64+1.6*h128;reflect=.29+.32*fres;}
            case CHROME -> {spec=.18*h16+.9*h128+1.7*h128*h128;reflect=.68+.22*fres;}
            case GLASS -> {spec=.16*h32+2.1*h128;reflect=.4+.52*fres;direct*=.20;indirect*=.68;}
            case SILK -> {spec=.22*h8;indirect*=1.16;direct+=key*.34*max(0,-d);}
            case VELVET -> {reflect=.1*fres;indirect+=.16*fres;}
            case ENAMEL -> {reflect=.16+.32*fres;spec=.14*h16+.31*h64+2*h128*h128;}
            case RUBBER -> {spec=.06*h16;reflect=fres*.08;}
        }
        reflect*=max(0,1-.07*(1-diff));
        if(d<0)spec=0;
        spec*=key;
        double r=R(c)*(indirect*R(skyLight)+direct*R(sunshine)+ground*R(earthLight))/255.;
        double g=G(c)*(indirect*G(skyLight)+direct*G(sunshine)+ground*G(earthLight))/255.;
        double b=B(c)*(indirect*B(skyLight)+direct*B(sunshine)+ground*B(earthLight))/255.;
        if(reflect>0){
            double yy=2*n.y*v-e.y;
            double aa=sat(yy*1.2),f=sm(-.095,.055,yy),groundVis=.29+.34*abs(yy);
            double vL=1.0+.64*sq(max(0,h));
            int base=material==GLASS?upper:horizon;
            r=lerp(r,lerp(R(earthLight)*groundVis,lerp(R(base),R(upper),aa)*vL,f),reflect);
            g=lerp(g,lerp(G(earthLight)*groundVis,lerp(G(base),G(upper),aa)*vL,f),reflect);
            b=lerp(b,lerp(B(earthLight)*groundVis,lerp(B(base),B(upper),aa)*vL,f),reflect);
        }
        P result=lit(a,r+spec*R(sunshine),g+spec*G(sunshine),b+spec*B(sunshine));
        result.occ=(float)sm(.06,.46,d);
        result.sz+=shBias*(float)(1-sat(d))*1.3f;
        return result;
    }

    void quad(P a,P b,P c,P d){tri(a,b,c);tri(a,c,d);}
    void tri(P a,P b,P c){
        if(inLight){sunTri(a,b,c);return;}
        if(a.z<near||b.z<near||c.z<near){
            if(a.z<near&&b.z<near&&c.z<near)return;
            if(a.z<near&&b.z<near)clip2(c,a,b);
            else if(b.z<near&&c.z<near)clip2(a,b,c);
            else if(a.z<near&&c.z<near)clip2(b,c,a);
            else if(a.z<near)clip1(a,b,c);
            else if(b.z<near)clip1(b,c,a);
            else clip1(c,a,b);
        } else raster(a,b,c);
    }
    P cut(P a,P b){
        double t=(near-a.z)/(b.z-a.z);
        P c=new P(lerp(a.x*a.z,b.x*b.z,t)/near,lerp(a.y*a.z,b.y*b.z,t)/near,near,
            lerp(a.r,b.r,t),lerp(a.g,b.g,t),lerp(a.b,b.b,t));
        c.sx=(float)lerp(a.sx,b.sx,t);c.sy=(float)lerp(a.sy,b.sy,t);c.sz=(float)lerp(a.sz,b.sz,t);
        return c;
    }
    void clip2(P a,P b,P c){raster(a,cut(a,b),cut(a,c));}
    void clip1(P a,P b,P c){P m=cut(a,b),n=cut(a,c);raster(m,b,c);raster(m,c,n);}

    void sunTri(P a,P b,P c){
        if(a.y>b.y){P p=a;a=b;b=p;}if(b.y>c.y){P p=b;b=c;c=p;}if(a.y>b.y){P p=a;a=b;b=p;}
        int y0=max(0,(int)ceil(a.y-.5)),y1=min(S,(int)ceil(c.y-.5));
        if(y0>=y1)return;
        float bx=b.x-a.x,cx=c.x-a.x,by=b.y-a.y,cy=c.y-a.y,det=bx*cy-cx*by;
        if(abs(det)<1e-6)return;
        float inv=1/det,dx=((b.z-a.z)*cy-(c.z-a.z)*by)*inv,dy=((c.z-a.z)*bx-(b.z-a.z)*cx)*inv;
        float k=cx/cy,m=by>0?bx/by:0,n=c.y>b.y?(c.x-b.x)/(c.y-b.y):0;
        for(int y=y0;y<y1;y++){
            float q=y+.5f-a.y,l=a.x+k*q,r=q<by?a.x+m*q:b.x+n*(q-by);
            int x0=max(0,(int)ceil(min(l,r)-.5)),x1=min(S,(int)ceil(max(l,r)-.5));
            float z=a.z+dx*(x0+.5f-a.x)+dy*q;
            for(int i=x0+y*S,end=x1+y*S;i<end;i++,z+=dx)if(z>shadow[i])shadow[i]=z;
        }
    }

    void raster(P a,P b,P c){
        if((a.x<0&&b.x<0&&c.x<0)||(a.x>=W&&b.x>=W&&c.x>=W))return;
        if(a.y>b.y){P p=a;a=b;b=p;}if(b.y>c.y){P p=b;b=c;c=p;}if(a.y>b.y){P p=a;a=b;b=p;}
        int y0=max(0,(int)ceil(a.y-.5)),y1=min(H,(int)ceil(c.y-.5));
        if(y0>=y1)return;
        float bx=b.x-a.x,cx=c.x-a.x,by=b.y-a.y,cy=c.y-a.y,det=bx*cy-cx*by;
        if(abs(det)<1e-6)return;
        float inv=1/det,ux=cy*inv,uy=-cx*inv,vx=-by*inv,vy=bx*inv;
        float k=cx/cy,m=by>0?bx/by:0,n=c.y>b.y?(c.x-b.x)/(c.y-b.y):0;
        float dd=(b.d-a.d)*ux+(c.d-a.d)*vx,dy=(b.d-a.d)*uy+(c.d-a.d)*vy;
        float dr=(b.r-a.r)*ux+(c.r-a.r)*vx,ry=(b.r-a.r)*uy+(c.r-a.r)*vy;
        float dg=(b.g-a.g)*ux+(c.g-a.g)*vx,gy=(b.g-a.g)*uy+(c.g-a.g)*vy;
        float db=(b.b-a.b)*ux+(c.b-a.b)*vx,hy=(b.b-a.b)*uy+(c.b-a.b)*vy;
        for(int y=y0;y<y1;y++){
            float q=y+.5f-a.y,l=a.x+k*q,r=q<by?a.x+m*q:b.x+n*(q-by);
            int x0=max(0,(int)ceil(min(l,r)-.5)),x1=min(W,(int)ceil(max(l,r)-.5));
            if(x0>=x1)continue;
            float p=x0+.5f-a.x;
            float d=a.d+dd*p+dy*q,red=a.r+dr*p+ry*q,green=a.g+dg*p+gy*q,blue=a.b+db*p+hy*q;
            int base=y*W;
            for(int x=x0;x<x1;x++,d+=dd,red+=dr,green+=dg,blue+=db){
                int i=base+x;
                if(d<=depth[i])continue;
                float shade=1;
                if(readLight){
                    float f=x+.5f-a.x;
                    float u=(ux*f+uy*q)*b.d,v=(vx*f+vy*q)*c.d,w=d-u-v;
                    float xx=(a.sx*w+b.sx*u+c.sx*v)/d-.5f,yy=(a.sy*w+b.sy*u+c.sy*v)/d-.5f;
                    int ix=(int)xx,iy=(int)yy;
                    if(ix>=0&&iy>=0&&ix<S-1&&iy<S-1){
                        float zz=(a.sz*w+b.sz*u+c.sz*v)/d;
                        int j=iy*S+ix;float a1=xx-ix,a2=yy-iy;
                        float f1=(shadow[j]>zz?1-a1:0)+(shadow[j+1]>zz?a1:0);
                        float f2=(shadow[j+S]>zz?1-a1:0)+(shadow[j+S+1]>zz?a1:0);
                        shade=1-shadowMix*(f1+(f2-f1)*a2)*(a.occ*w+b.occ*u+c.occ*v)/d;
                    }
                }
                if(opacity>=1&&!additive){
                    depth[i]=d;
                    col[i]=high(red*shade,green*shade,blue*shade);
                } else {
                    int old=col[i];double a0=additive?1:1-opacity;
                    col[i]=high(hi(old)*a0+red*opacity,md(old)*a0+green*opacity,lo(old)*a0+blue*opacity);
                }
            }
        }
    }
    // Elliptical depth-tested soft particles. Type 0 additive, 1 smoke, 2 defocused disc, 3 flare.
    static final class Speck {
        P p;int c,type,seed;
        float rx,ry,alpha;
        Speck(P a,double sx,double sy,int color,double strength,int style,int id){
            p=a;rx=(float)sx;ry=(float)sy;c=color;alpha=(float)strength;type=style;seed=id;
        }
        void paint(Optics o){
            int x0=max(0,(int)(p.x-rx)),x1=min(o.W,(int)ceil(p.x+rx)),
                y0=max(0,(int)(p.y-ry)),y1=min(o.H,(int)ceil(p.y+ry));
            if(x0>=x1||y0>=y1)return;
            float u=1/rx,v=1/ry;
            double mx=864*rnd(seed),my=723*rnd(seed+501);
            // For broad soft density fields one lighting sample at each native pixel is enough.
            if(type==1&&o.coarseCloud&&rx>12&&ry>12){
                x0&=~1;y0&=~1;int color=hdr(c,1);
                for(int y=y0;y<y1;y+=2){
                    float dy=(y+1f-p.y)*v,dd=dy*dy;
                    for(int x=x0;x<x1;x+=2){
                        int i=y*o.W+x;
                        if(o.depth[i]>p.d*1.001)continue;
                        float dx=(x+1f-p.x)*u,s=1-dd-dx*dx;
                        if(s<=0)continue;
                        double q=sat(s*1.24+1.5*fb(mx+dx*26,my+dy*26)-.92)*min(1,s*5)*alpha;
                        if(q<=0)continue;
                        o.col[i]=blend(o.col[i],color,q);
                        o.col[i+1]=blend(o.col[i+1],color,q);
                        o.col[i+o.W]=blend(o.col[i+o.W],color,q);
                        o.col[i+o.W+1]=blend(o.col[i+o.W+1],color,q);
                    }
                }
                return;
            }
            for(int y=y0;y<y1;y++){
                float dy=(y+.5f-p.y)*v,d=dy*dy;
                for(int x=x0;x<x1;x++){
                    int i=y*o.W+x;
                    if(o.depth[i]>p.d*1.001)continue;
                    float dx=(x+.5f-p.x)*u,s=1-d-dx*dx;
                    if(s<=0)continue;
                    int old=o.col[i];
                    if(type==0||type==3){
                        float q=type==0?s*s*s*s:s*s/(1+36*(1-s));
                        o.col[i]=add(old,c,alpha*q);
                    }else{
                        double q=type==1?sat(s*1.24+1.5*fb(mx+dx*26,my+dy*26)-.92)*min(1,s*5):min(1,s*7);
                        if(q>0)o.col[i]=blend(old,hdr(c,1),q*alpha);
                    }
                }
            }
        }
    }
    void sprite(V pos,double rx,double ry,int c,double power,int type,int seed){
        if(inLight)return;
        P p=raw(pos,c);
        if(p.z<=near||power<=0)return;
        double f=lens/p.z;
        if(p.x+rx*f<0||p.x-rx*f>W||p.y+ry*f<0||p.y-ry*f>H)return;
        fx.add(new Speck(p,rx*f,ry*f,c,power,type,seed));
    }
    void flash(V pos,double radius,int c,double power){
        sprite(pos,radius,radius,c,power,3,0);
        sprite(pos,.09*radius,.09*radius,c,power*1.82,0,0);
    }
    void flare(V pos,double radius,int c,double power){
        flash(pos,radius,c,power);
        sprite(pos,radius*3.5,.035*radius,c,power*.41,3,0);
    }
    void puff(V pos,double rx,double ry,int c,double density,int id){sprite(pos,rx,ry,c,density,1,id);}
    void screenDot(double x,double y,double rx,double ry,int c,double gl,int style){
        fx.add(new Speck(new P(x*W,y*H,near,0,0,0),rx*W,ry*W,c,gl,style,0));
    }
    void smooth(float[] in,float[] out,int k,int step,int len,int rows,int stride){
        float s=1f/(2*k+1);
        for(int line=0;line<rows;line++)for(int chan=0;chan<3;chan++){
            int o=line*stride+chan;
            float sum=0;
            for(int j=-k;j<=k;j++)sum+=in[o+min(len-1,max(0,j))*step];
            for(int i=0;i<len;i++){
                out[o+i*step]=sum*s;
                sum+=in[o+min(len-1,i+k+1)*step]-in[o+max(0,i-k)*step];
            }
        }
    }
    int tone(double c){
        double q=max(0,(c-96)*contrast+96+lift);
        if(q>205)q=205+50*(1-2500/(sq(q-180)+1875));
        return min(255,(int)q);
    }
    void post(){
        Arrays.fill(haze,0);
        int idx=0;
        for(int y=0;y<h;y++)for(int x=0;x<w;x++,idx++){
            int i=2*y*W+x*2,a=col[i],b=col[i+1],c=col[i+W],d=col[i+W+1];
            int r=(hi(a)+hi(b)+hi(c)+hi(d)+2)>>2;
            int g=(md(a)+md(b)+md(c)+md(d)+2)>>2;
            int u=(lo(a)+lo(b)+lo(c)+lo(d)+2)>>2;
            col[idx]=r<<20|g<<10|u;
            int j=3*((y/6)*bw+x/6);
            float l=max(0,min(1,(max(g,max(r,u))-166)*.008f))*(1f/36f);
            haze[j]+=l*r;haze[j+1]+=l*g;haze[j+2]+=l*u;
        }
        int k=max(1,w/310);
        smooth(haze,temp,k,3,bw,bh,bw*3);
        smooth(temp,blur,k,bw*3,bh,bw,3);
        smooth(blur,temp,k,3,bw,bh,bw*3);
        smooth(temp,blur,k,bw*3,bh,bw,3);
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            int c=col[y*w+x];
            double dx=x/(double)w-.5,dy=y/(double)h-.5;
            double g=exposure*(1-vignette*(dx*dx+dy*dy));
            double fx=max(0,(x-2.5)/6.),fy=max(0,(y-2.5)/6.);
            int sx=(int)fx,sy=(int)fy,i=(sy*bw+sx)*3,j=i+(sx+1<bw?3:0),s=sy+1<bh?bw*3:0;
            fx-=sx;fy-=sy;
            double r=hi(c),b=lo(c),m=md(c);
            r+=bloom*lerp(lerp(blur[i],blur[j],fx),lerp(blur[i+s],blur[j+s],fx),fy);i++;j++;
            m+=bloom*lerp(lerp(blur[i],blur[j],fx),lerp(blur[i+s],blur[j+s],fx),fy);i++;j++;
            b+=bloom*lerp(lerp(blur[i],blur[j],fx),lerp(blur[i+s],blur[j+s],fx),fy);
            double lum=g*(.24*r+.64*m+.12*b)*(1-chroma)+(rnd((x+y*w)*37+(int)(t*172190))-.5)*grain*2;
            int dest=(y*w+x)*4;rgb[dest+3]=(byte)255;
            rgb[dest]=(byte)tone(lum+g*chroma*r);rgb[dest+1]=(byte)tone(lum+g*chroma*m);rgb[dest+2]=(byte)tone(lum+g*chroma*b);
        }
    }
}
