import static java.lang.Math.*;

/** Ray-sphere worlds and an inertial star field. */
abstract class Orbit extends Weather {
    V worldCenter;
    double radius;
    int worldBlue=0x103b76,worldLand=0x589b84,worldIce=0xdce9fc,air=0x4abaff,night=0x08132e;
    double spin;
    double limb(double x,double y,double z){
        double p=x*worldCenter.x+y*worldCenter.y+z*worldCenter.z;
        return p>0?(radius*radius-worldCenter.len2()+p*p)/(radius*radius):-1;
    }
    int earth(double x,double y,double z,int bg){
        double q=limb(x,y,z);
        if(q<-.09)return bg;
        if(q<0)return add(bg,air,1.34*exp(q*115));
        double d=x*worldCenter.x+y*worldCenter.y+z*worldCenter.z-radius*sqrt(q);
        double nx=(x*d-worldCenter.x)/radius,ny=(y*d-worldCenter.y)/radius,nz=(z*d-worldCenter.z)/radius;
        double u=nx*296+nz*37+spin,v=ny*158+nz*257;
        double day=nx*sun.x+ny*sun.y+nz*sun.z;
        double continent=fb(u,v)+.19*fb(4*u,4*v);
        double clouds=fb(u*2.67+38*continent,v*2.61+17*continent)+.23*fb(12*u,19*v)+.132*fb(51*u,49*v);
        boolean desert=continent>.72;
        double a=sat(.58+day*3.3);
        int ground=mix(worldBlue,worldLand,sm(.65,.70,continent));
        if(desert)ground=mix(ground,0x98845c,sm(.72,.84,continent));
        ground=mix(ground,worldIce,sm(.55,.85,clouds));
        double diff=sat(day*1.5+.31);
        int out=blend(hdr(night,.65),hdr(ground,.13+1.08*diff),a);
        double h=pow(1-sqrt(q),4);
        out=add(out,air,(.12+.93*diff)*h);
        double sunSpot=max(0,-2*(x*nx+y*ny+z*nz)*day+x*sun.x+y*sun.y+z*sun.z);
        if(sunSpot>.92)out=add(out,sunshine,pow(sunSpot,70)*.65*sm(.69,.61,continent));
        if(day<.066&&continent>.59&&continent<.78&&fb(u*14,v*14)>.596){
            double city=.71*fb(u*116,v*109)+.43*noise(u*41,v*42);
            if(city>.604)out=add(out,0xffa742,(city-.604)*1.37*sm(.05,-.2,day));
        }
        return add(out,air,1.19*exp(-q*129));
    }
    int cosmos(double x,double y,double z){
        double f=fb(102*x+78*z,170*y-40*x);
        double g=fb(490*x-87*y,535*y+67*z);
        double neb=sm(.27,.82,f)*sm(.61,.0,abs(x*.27+y-.11+.097*g));
        int out=high(4+neb*(21+15*g),7+neb*(13+10*g),14+neb*(38+35*g));
        double k=1-min(1,x*sun.x+y*sun.y+z*sun.z);
        if(k<.33)out=add(out,sunshine,.00045/(k+.000072)+.018/(k*15+.16));
        return out;
    }
    void stars(int count){
        for(int i=0;i<count;i++){
            double x=1.85*rnd(i*11+25)-.925,y=1.36*rnd(i*13+31)-.68;
            V d=v(x,y,1).unit();
            if(limb(d.x,d.y,d.z)>0)continue;
            double u=rnd(1291+i),r=.00061+.0024*pow(u,12);
            V p=eye.ma(d,22000);
            int c=mix(0xadcfff,0xffe2ae,rnd(i+1418));
            sprite(p,r*22000,r*22000,c,.39+.82*u,0,i);
            if(u>.976)sprite(p,r*66000,r*66000,c,.68,3,i);
        }
    }
}
