/**
 * Rain on a Butterfly. A shingled field of individually serrated scales, a
 * moving interference colour response, and a refracting implicit water surface.
 */
final class Wing extends Film {
    int[] pigment;
    int[][] mip=new int[5][];
    int[] mw=new int[5], mh=new int[5];
    int tw,th;
    double quality;
    // Per-texel structure of the wing, kept in wing coordinates.
    float[] tilt,amount,light,flank;
    static final class Scale {
        double n,m,theta,shift,x,y,width,length,curl,ribs;
        Scale(int i,int j){
            int key=i*59747+j*7919;
            n=rnd(key); m=rnd(key+123);
            theta=T*rnd(key+87);
            shift=rnd(key+3);
            x=(i+.5*(j&1))*101+11*n-5;
            y=j*83+18*m-9;
            width=57+4*rnd(key+444);
            length=160+29*rnd(key+2);
            curl=13*(rnd(key+17)-.5);
            ribs=17+(int)(8*rnd(key+5));
        }
    }
    Scale[][] bed=new Scale[64][64];
    int[] iridescence={0x130e27,0x230d39,0x2c1953,0x172887,0x104eb0,0x067fea,0x00c0ef,0x38e7ed,
            0x04d7be,0x00b792,0x08cb78,0x7dcd56,0xe7d355,0xffb133,0xee7314,0xa63309,0x420d19,0x1d0c27};
    int[] spectral=new int[4096];
    void setup() {
        quality=Math.min(1,sx);
        for (int i=0;i<64;i++)for(int j=0;j<64;j++)bed[i][j]=new Scale(i-16,j-24);
        tw=(int)(w*1.14+4); th=(int)(h*1.21+4);
        tilt=new float[tw*th]; amount=new float[tw*th]; light=new float[tw*th]; flank=new float[tw*th];
        for(int i=0;i<spectral.length;i++){
            double a=i*(iridescence.length-1.)/spectral.length;int j=(int)a;
            spectral[i]=blend(iridescence[j],iridescence[j+1],a-j);
        }
        for(int i=0;i<mip.length;i++){
            mw[i]=Math.max(2,tw>>i);mh[i]=Math.max(2,th>>i);
            mip[i]=new int[mw[i]*mh[i]];
        }
        pigment=mip[0];
        for(int j=0;j<th;j++) for(int i=0;i<tw;i++) structure(i+j*tw,(i-tw*.5)/sx+960,(j-th*.5)/sy+540);
    }
    void structure(int index,double x,double y) {
        double u=x*.852+y*.523+33*sin(y*.0041+x*.0017)+80*sin(x*.0031);
        double v=y*.852-x*.523+52*sin(x*.0035-y*.002);
        int row=(int)Math.floor((v-192)/83);
        double shade=1;
        for(int j=row;j<=row+4;j++){
            int i=(int)Math.floor(u/101+.5-.5*(j&1));
            Scale m=bed[i+16][j+24];
            double f=(v-m.y)/m.length;
            double span=m.width*(1-.37*sq(1-f)-.037*sin(T*f+m.theta));
            double dx=(u-m.x-m.curl*(f-.6))/span;
            double a=Math.abs(dx);
            double rib=(.5+.5*dx)*m.ribs;
            double end=m.length-(v-m.y)-17*a*a*a-(3.3+1.7*m.n)*cos(T*(dx*(2.2+m.shift)+m.m))-
                1.5*cos(rib*T)-5*sin(dx*4+m.theta);
            double distance=Math.min(end,(1-a)*span);
            if(distance<0){
                shade*=.32+.68*s(0,15,-distance);
                continue;
            }
            double ridges=T*(rib+.025*sin(.29*v+dx*5+m.theta)+.018*sin(.67*u-.24*v));
            double b=cos(ridges),b2=sin(ridges);
            double bridge=sin(v*2.29+1.8*sin(.7*u+m.theta)+m.theta);
            double micro=noise(u*.37,v*.18);
            double gross=noise(u*.13,v*.014);
            double ribs=1+s(.17,.77,quality)*(.34*b+.22*b2+.19*sq(b2)-.115+.14*bridge*(.5-.5*b));
            ribs*=.86+.25*micro+.15*gross;
            double lip=s(2.4,0,distance), glint=s(1.5,0,Math.abs(distance-2.5));
            double occlusion=.33+.76*s(-.3,20,distance);
            double brightness=(.72+.32*m.n)*(.69+.36*s(.46,.93,f))*(1-.41*a*a);
            double streak=cos(ridges*.26+m.theta);
            brightness*=.9+.084*streak+.15*noise(.033*u,.042*v);
            // A broad amber band meanders through turquoise and indigo.
            double arc=355+220*sin(.0028*x+.73)-.32*(x-960);
            double pos=y-arc;
            double amber=s(230,45,Math.abs(pos+26*sin(.014*x)));
            double hue=.386+.09*sin(.0056*x-.004*y+1.4)+.058*sin(.006*y+.002*u);
            hue=mix(hue,.827+.025*sin(.01*x),amber);
            hue+=.068*(m.n-.5)+.101*(m.m-.5)+.038*dx+.027*streak+.019*(gross-.5)+.04*(f-.7);
            double wingDark=s(0,1,(pos+290)/420);
            tilt[index]=(float)(hue+.028*wingDark);
            amount[index]=(float)(.5*dx+.32*(m.m-.5)+.62*f);
            light[index]=(float)(brightness*shade*occlusion*ribs*(1-.5*lip));
            flank[index]=(float)((glint*.62+lip*.16+(.095+.052*streak)*s(.8,1.2,b2)+.46*s(.79,.99,micro)*s(.77,.97,b2))*shade*(.7+.3*m.m));
            return;
        }
    }
    double cx,cy,r,subx,suby,subr,angle,stretch,knee;
    double wingX(double x,double y){
        return x+24*sin(.0034*y+.0022*x-t*1.67)+12*sin(t*2.14+y*.0058)+10*cos(x*.003-t*1.25);
    }
    double wingY(double x,double y){
        return y+21*sin(.0021*x-.0032*y-t*1.45)+12*sin(t*1.37+x*.0033);
    }
    double mainX(double tm){return 298+212*tm+22*sin(2.3*tm+.14)-15*cos(1.56*tm);}
    double mainY(double tm){return 201+106*tm+33*sin(tm*1.13+.7)-13*cos(tm*2.34);}
    double ax1,ay1,ax2,ay2;
    void motion(){
        double f1=s(2.035,2.53,t),f2=s(3.52,4.04,t);
        cx=mainX(t); cy=mainY(t);
        // The smaller beads are pinned to the cuticle until surface contact.
        double ox=t-.0;
        t=2; ax1=wingX(mainX(t)+194,mainY(t)+110); ay1=wingY(mainX(t)+194,mainY(t)+110);
        t=3.5; ax2=wingX(mainX(t)+173,mainY(t)+167); ay2=wingY(mainX(t)+173,mainY(t)+167);
        t=ox;
        for(int n=0;n<4;n++){
            double x=ax1,y=ay1,u=ax2,v=ay2;
            if(n==0){ x1=x; y1=y; x2=u;y2=v;}
            double a=x1,b=y1,c=x2,d=y2;
            x1+=x-wingX(a,b); y1+=y-wingY(a,b); x2+=u-wingX(c,d); y2+=v-wingY(c,d);
        }
        double p1=shiver(t-2.21),p2=shiver(t-3.71);
        double bob=p1+p2;
        r=142+8.2*f1+13*f2+1.8*sin(t*3.1);
        stretch=1.03+.021*cos(t*4.13)+.198*bob+.055*sin(PI*f1)+.07*sin(PI*f2);
        angle=.52+.23*sin(t*3.14)+.44*bob;
        cx+=3.6*bob;cy-=5.3*bob;
        if(t<2.75){subx=mix(x1,cx,f1);suby=mix(y1,cy,f1);subr=80*Math.sqrt(1-f1);}
        else {subx=mix(x2,cx,f2);suby=mix(y2,cy,f2);subr=96*Math.sqrt(1-f2);}
        knee=t<2.75?mix(4,101,s(1.978,2.27,t)):mix(3,118,s(3.47,3.82,t));
    }
    double x1,y1,x2,y2;
    double shiver(double dt){return dt<0?0:Math.exp(-dt*3.35)*sin(dt*21);}
    void shade(){
        int p=0;
        for(int y=0;y<th;y++){
            double a=(y-th*.5)/sy+540;
            for(int x=0;x<tw;x++,p++){
                double b=(x-tw*.5)/sx+960;
                double incidence=.064*sin(a*.004-b*.0033+1.7*t)+.082*cos(a*.0051+b*.0021-2*t+amount[p]*1.8);
                double hue=tilt[p]+incidence;
                int c=spectral[(int)(4095*sat(hue))];
                double q=sin(b*.0087+a*.006-3.3*t+amount[p]*1.2);
                double v=.82+.21*q+.21*sq(q)+.195*sq(s(.41,.58,hue)*s(.88,.63,hue));
                double sheen=flank[p]*(.43+.66*s(-.85,1,q));
                c=add(mult(c,v*light[p]),0xe2f8ff,sheen);
                pigment[p]=add(c,0x382642,.125);
            }
        }
        for(int k=1;k<mip.length;k++){
            int[] prev=mip[k-1],out=mip[k];
            int len=mw[k-1];
            if(len<4||mh[k-1]<4)break;
            for(int y=0,p2=0;y<mh[k];y++){
                for(int j=y*2*len;j<y*2*len+2*mw[k];j+=2) {
                    out[p2++]=blend(blend(prev[j],prev[j+1],.5),blend(prev[j+len],prev[j+len+1],.5),.5);
                }
            }
        }
    }
    int under(double x,double y,double blur){
        double u=(wingX(x,y)-960)*sx+.5*tw;
        double v=(wingY(x,y)-540)*sy+.5*th;
        double focus=Math.min(3.96,Math.max(0,blur*Math.sqrt(quality)));
        int k=(int)focus;
        double m=1./(1<<k), a=(u+.5)*m-.5, b=(v+.5)*m-.5;
        int c=sample(mip[k],mw[k],mh[k],a,b);
        if(focus-k<.03)return c;
        return blend(c,sample(mip[k+1],mw[k+1],mh[k+1],a*.5-.25,b*.5-.25),focus-k);
    }
    int glass(int base,double x,double y,double nx,double ny,double radial,double radius,double distance,double blur,double neck){
        double a=nx, b=ny, d=sat(radial);
        double f=Math.sqrt(Math.max(0,1-d*d));
        // Refraction through a convex cap and the reverse reflection at its rim.
        double refract=.326+.34*(1-f)+.17*sq(1-f);
        int c=under(x-a*radius*refract,y-b*radius*refract,blur*.21+neck+.55*sq(s(.82,.98,d)));
        double facing=(a*.51+b*.86);
        double fresnel=s(.7,1,d);
        double shadow=.49*s(.48,.99,d)+.54*sq(s(.26,.93,d))*sat(-facing+.15);
        double halo=s(.55,.93,d)*s(1,.914,d)*s(-.31,.93,facing);
        c=mult(c,1.13-shadow+1.08*halo);
        c=add(c,0x79dfff,halo*.36);
        int refl=under(x-a*radius*1.26,y-b*radius*1.26,1.5);
        c=blend(c,mult(refl,.8),s(.91,.987,d));
        c=mult(c,1-.74*s(.95,.985,d));
        double shape=(1-d)*radius;
        double hair=s(2.1,0,Math.abs(shape-3.3));
        c=add(c,0xc2e3ff,hair*(.18+.46*sq(facing)));
        // Reflections of a bright sky behind the leaves.
        double incidence=.586+.088*sin(.0023*x-.003*y+t*1.71)+.07*sin(.009*y+.007*x+.0041*radius);
        double ia=cos(incidence),ib=sin(incidence);
        double u=ia*a+ib*b, v=ia*b-ib*a;
        double strip=len((u+.43)*1.51,(v+.11)*.83);
        double sb=s(.325,.28,strip)*s(.19,.245,strip)*s(-.4,-.48,u);
        double box=s(-.20,-.47,u)*s(.5,.36,Math.abs(v+.086))*s(-.84,-.64,u);
        double line=s(.047,.007,Math.abs(d-.747))*s(-.3,-.79,u)*s(.61,.32,Math.abs(v+.25));
        double pin=s(.101,.058,len(u+.52,v-.32));
        double spark=s(.065,.032,len(u+.37,v-.478));
        double spot=s(.208,.02,len(u+.3,(v+.21)*1.58));
        double env=.25*box+.68*sb+.16*spot+.44*line+.95*pin+.72*spark+.28*fresnel*sq(facing);
        c=blend(c,0xdaeeff,.28*box+.17*s(.5,-.62,u));
        c=add(c,0xedfaff,env);
        double caustic=s(.084,.008,Math.abs(d-.85))*s(.5,.85,u)*s(.54,.01,Math.abs(v-.28));
        c=add(c,0xfff8db,caustic*.79);
        return blend(base,c,s(.4,-1.22/quality,distance));
    }
    int bead(int base,double x,double y,double blur,double bx,double by,double rad,boolean combine) {
        double px=x-bx,py=y-by;
        double dist=len(px,py);
        double ax=px,ay=py,n=dist, amplitude=0;
        if(combine) {
            double ct=cos(angle),st=sin(angle);
            double a=(px*ct+py*st)/stretch, b=(py*ct-px*st)*stretch;
            ax=a*ct-b*st; ay=a*st+b*ct; n=len(ax,ay);
            amplitude=1.6*sin(.019*ax+.011*ay+2.33*t)*sin(.017*ay-1.6*t);
        }
        double sd=n-rad+amplitude, k=1,sec=0, sx2=x-subx,sy2=y-suby;
        if(combine&&subr>.01){
            sec=len(sx2,sy2)-subr;
            k=sat(.5+.5*(sec-sd)/knee);
            sd=mix(sec,sd,k)-knee*k*(1-k);
        }
        double side=sat(.45+.55*(px*.66+py*.77)/Math.max(dist,.01));
        if(k<1)side=mix(sat(.45+.55*(sx2*.66+sy2*.77)/Math.max(.01,sec+subr)),side,k);
        double radius=mix(subr,rad,k);
        if(sd>radius*.36)return base;
        double edge=sd/radius;
        if(sd>-2./quality){
            double dark=s(.09+.27*side,0,edge)*(.36+.57*side);
            base=mult(base,1-dark);
            double spot=s(.15,.015,Math.abs(edge-.145))*sq(side)*sq(side);
            base=add(base,0xffe99d,.39*spot);
            if(sd>.4)return base;
        }
        double nx=ax/rad, ny=ay/rad;
        if(k<1){
            nx=mix(sx2/subr,nx,smooth(k)); ny=mix(sy2/subr,ny,smooth(k));
        }
        double d=len(nx,ny);
        if(k>.01&&k<.99){
            double a=sat(1+edge); double smoothness=.86*4*k*(1-k);
            double amt=mix(a,Math.min(a,d),smoothness);
            double q=amt/Math.max(.05,d);
            nx*=q; ny*=q;d=amt;
        }
        return glass(base,x,y,nx,ny,d,radius,sd,blur,3.6*sq(4*k*(1-k))*s(124,13,knee));
    }
    void paint(){
        motion(); shade();
        for(int j=0,p=0;j<h;j++){
            double y=(j+.5)/sy;
            for(int i=0;i<w;i++,p++){
                double x=(i+.5)/sx;
                double u=(x-960)/1030,v=(y-540)/675;
                double tilt=(y-cy)-.42*(x-cx)+66*sin(.004*x+.6*t);
                double blur=3.5*s(113,940,Math.abs(tilt))+.34*s(.26,.77,Math.abs(u));
                int c=under(x,y,blur);
                if(t<2.75&&Math.abs(x-x2)<139&&Math.abs(y-y2)<139)c=bead(c,x,y,blur,x2,y2,96,false);
                if(x>cx-296&&x<Math.max(cx+296,subx+160)&&y>cy-265&&y<Math.max(cy+271,suby+166))c=bead(c,x,y,blur,cx,cy,r,true);
                double vignette=1-.33*u*u-.32*v*v;
                data[p]=add(mult(c,vignette+.048),0x717792,.026+.036*rnd(p));
            }
        }
        for(int i=0;i<93;i++){
            double tx=rnd(153491+i)*2020-50,ty=rnd(654173+i)*1150-28;
            double r0=3.3+24*Math.pow(rnd(5913+i),3);
            if(Math.abs(ty-.5*tx-40)<178) continue;
            double x=tx,y=ty;
            for(int z=0;z<4;z++){double b=wingX(x,y),c=wingY(x,y);x+=tx-b;y+=ty-c;}
            for(int j=Math.max(0,(int)((y-1.4*r0)*sy));j<Math.min(h,(y+1.4*r0)*sy);j++)
                for(int l=Math.max(0,(int)((x-1.4*r0)*sx));l<Math.min(w,(x+1.4*r0)*sx);l++){
                    int p=j*w+l;
                    double blur=3.5*s(114,940,Math.abs((y-cy)-.42*(x-cx)));
                    int old=data[p];
                    data[p]=blend(old,bead(old,(l+.5)/sx,(j+.5)/sy,blur,x,y,r0,false),.86-.55*sat(blur/2.5));
                }
        }
    }
}
