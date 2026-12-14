// 01 | A segment catches the light
// A membrane lattice anchors radial pockets of juice. Pressure buckles the
// soft endocarp, slopes change in the key, and the torn rim throws a spray.
#define SHUTTER .45f
#define VIGNETTE .13f
#define HALATION .085f
#define SAMPLES 12
inline float squeeze(float t) {
    return blur(.17f,.43f,t)*inv(.43f,.72f,t);
}
inline v4 pulp(v2 p,float t) {
    float r=length(p),a=atan2(p.y,p.x);
    v2 s=dir(a);
    float force=squeeze(t);
    float ridge=n2(p*95.f),fine=n2(p*194.f);
    float warp=.11f*sin(3.f*a+1.4f)+.058f*sin(4.f*a)+.03f*sin(8.f*a)
             +.045f*(n2(s*7.f)-.5f)+.06f*(n2(p*4.f)-.5f)+.012f*force*sin(10.f*a+6.f*r);
    float da=(a+warp)*11.f/TAU;
    float div=fabs(frac(da)-.5f)*2.f;
    float edge=(1.f-div)*r*.2856f;
    float seam=inv(.002f,.008f,edge+.002f*(ridge-.5f));
    float wall=inv(.006f,.027f,edge);
    float ring=r+.015f*(n2(s*12.f)-.5f)+.01f*(n2(s*32.f)-.5f)+.009f*(ridge-.5f)+.003f*(fine-.5f);
    float pith=blur(.888f,.906f,ring+div*div*div*div*.023f+.0085f*(fine-.5f));
    float core=inv(.045f,.115f,ring-.023f*sin(5.f*a+1.f)-.024f*div);
    float white=fmax(fmax(core,pith),seam*(.66f+.29f*ridge));
    float peel=blur(.944f,.961f,ring);
    // Draw the sacs along the inward-facing rays of each segment.
    v2 q=rot(p,warp-(floor(da)+.5f)*TAU/11.f);
    q.y*=1.f+.3f*(1.f-q.x);
    q+=V(.02f,.009f)*(V(n2(p*17.f),n2(p*21.f+53.f))-.5f);
    q.y+=.12f*(q.x-.6f)*q.y+.012f*sin(q.x*9.f+sin(4.f*a))+force*.007f*sin(q.x*16.f);
    q*=V(16.2f,43.f);
    q.x+=.31f*sin(q.y*1.87f)+.10f*q.y;
    v4 cell=cells(q,.98f);
    float cushion=blur(.012f,.42f,cell.w);
    float skin=inv(.015f,.064f,cell.w);
    float sac=.52f+.48f*sat(1.f-dot(cell.xy,cell.xy)*2.3f);
    float bulge=.0053f*sqrt(fmax(0.f,cell.w))+.0025f*cushion*sac+.002f*cell.z;
    float h=.003f*n2(p*32.f)+.004f*n2(p*9.f)+.0006f*ridge;
    h+=mix(bulge-.010f*wall+.006f*seam,.0018f*ridge+.0006f*fine,white);
    h+=peel*(.0015f*ridge-.038f*blur(.93f,1.01f,r))*1.4f;
    h-=.007f*core+.008f*pith*(1.f-peel);
    return W(h,white,peel,(.40f+.79f*cell.z+.37f*cushion+.11f*ridge)*(.89f+.11f*sac)*(1.f-.59f*wall)*(1.f-.18f*skin));
}
inline v3 transform1(v3 p,float t) {
    p=ry(p,.58f-1.15f*t+.18f*squeeze(t));
    p=rx(p,-.43f+.55f*t);
    return rz(p,.82f*t-.45f);
}
inline v3 bg1(v2 p,float t,float px,v2 lens) {
    float r=length(p-V(.76f,.76f));
    float v=fb(p*1.2f-lens*.02f+t*.12f);
    v3 bg=C(.008f,.0018f,.0005f)+C(.89f,.093f,.014f)*(.41f*expo(r*.86f)+.12f*v);
    bg+=C(1.9f,.53f,.062f)*expo((r-.17f)*1.62f)*(.33f+.7f*t);
    // Suspended aerosol beyond the fruit, moving slowly through the light.
    for(int i=0;i<4;i++){
        v2 q=p*V(1,1.1f)*(2.f+3.f*i)+V(5.f*i-t*.5f,6.f*i-t*1.33f);
        v2 id=floor(q);
        v2 rnd=h22(id+6.72f*i);
        float a=h2(id+53.f*i),rad=.04f+.19f*a;
        float b=bokeh(f2(q)-.38f-.24f*rnd,rad,.065f+.07f*a);
        bg+=C(.97f,.46f,.08f)*b*(.047f+.56f*pow4(a))*(1.12f-v)*(.08f+.92f*blur(.29f,.94f,rnd.x));
    }
    return bg;
}
inline v3 fruit(v2 uv,float t,float px,v2 lens) {
    float f=squeeze(t),scale=1.24f+.39f*t+.62f*t*t;
    v2 center=V(-.38f-.4f*t,-.10f-.14f*t+.09f*sin(t*TAU));
    v3 o=transform1((v3)((uv-center)/scale,3.5f),t);
    v3 d=transform1(C(0,0,-1),t);
    v3 k=transform1(normalize(C(-.68f,.70f,.45f)),t);
    v3 rim=transform1(normalize(C(.55f,.5f,-.8f)),t);
    v2 force=V(1.f-.085f*f,1.f+.032f*f);
    o.xy/=force; d.xy/=force;
    float dist=-o.z/d.z;
    v2 p=o.xy+dist*d.xy;
    // Off-axis focal plane across the fruit.
    p+=lens*(.00037f+.008f*pow4(sat(length(p-V(.54f,.14f))*.81f)));
    float r=length(p);
    float edge=r+.006f*(n2(p*12.f)-.5f)+.002f*(n2(p*180.f)-.5f);
    if(edge>1.f){
        float a=dot(d.xy,d.xy),b=dot(o.xy,d.xy),c=dot(o.xy,o.xy)-1.f;
        float disc=b*b-a*c;
        if(disc>0.f){
            float depth=(-b-sqrt(disc))/a;
            v3 pos=o+d*depth;
            if(pos.z<0.f && pos.z>-.214f){
                float peel=n3(pos*82.f),pore=n3(pos*164.f);
                v3 n=normalize(C(pos.x,pos.y,0.f)+.28f*(C(peel,pore,n3(pos*66.f))-.5f));
                float diff=.16f+sat(dot(n,k));
                return C(1,.14f,.003f)*diff*(.56f+.58f*peel+.34f*pore)+
                    C(1.f,.4f,.04f)*.42f*pow4(1.f+dot(n,d))+.024f*boxes(refl(d,n),.11f);
            }
        }
        return bg1(uv,t,px,lens);
    }
    float stepd=fmax(.00105f,px*.36f/scale);
    v4 g=pulp(p,t);
    v2 slope=V(pulp(p+V(stepd,0),t).x-g.x,pulp(p+V(0,stepd),t).x-g.x)/stepd;
    v3 n=normalize((v3)(-slope,1.f));
    v3 reflected=refl(normalize(d),n);
    float facing=sat(-dot(n,d));
    float diffuse=sat(dot(n,k));
    float rind=g.z;
    float red=blur(.27f,.79f,fb(p*4.6f-1.f)+.16f*sin(7.f*atan2(p.y,p.x))+(.68f-r)*.29f+.095f*(n2(p*27.f)-.5f));
    float veins=fb(p*59.f);
    float illum=.21f+1.25f*expo(length(p-rot(V(.52f,.33f),t))*1.14f)
                 +.55f*expo((t-.47f)*6.4f);
    float trans=illum*g.w*(.48f+.85f*veins)*(.83f+.53f*diffuse);
    v3 juice=mix(C(1.30f,.285f,.004f),C(.76f,.011f,.0027f),red);
    juice*=trans*trans*.69f+.28f*trans;
    juice+=C(.09f,.009f,.0012f)*diffuse;
    juice+=C(1.f,.47f,.069f)*.9f*expo((trans-3.6f)*1.12f)*fb(p*38.f);
    v3 fibre=C(1.35f,.91f,.43f)*(.28f+.58f*diffuse+.31f*illum)*(.26f+veins+.4f*n2(p*280.f));
    fibre=mix(fibre,C(1.23f,.138f,.002f)*(.56f+.57f*diffuse+.65f*veins),rind);
    v3 color=mix(juice,fibre,g.y);
    float f0=.016f+.42f*fifth(1.f-facing);
    float shine=phong(reflected,k,108.f)*4.6f+phong(reflected,rim,81.f)*5.2f;
    color+=mix(1.f,.36f,g.y)*(f0*boxes(reflected,.13f)+C(1,.84f,.63f)*shine);
    // Round dew lenses on the pith and flesh, fixed to the cut surface.
    v4 dew=cells(p*17.f,1.f);
    float rad=.055f+.295f*pow4(dew.z);
    float dr=length(dew.xy)/rad;
    float cover=inv(.9f,1.02f,dr)*blur(.19f,.86f,dew.z);
    v3 dn=normalize((v3)(dew.xy/rad,sqrt(fmax(.001f,1.f-dr*dr))));
    v3 dray=refl(d,dn);
    color=mix(color,color*(.46f+1.7f*sat(dot(dn,-k)))+boxes(dray,.09f)*fres(-dot(dn,d),.055f)
              +phong(dray,k,72.f)*8.f,cover);
    color*=.88f+.23f*blur(.15f,.7f,r);
    return color;
}
inline v3 art(v2 uv,float t,float px,v2 lens) {
    float nearest=0.f,falloff=0.f,dropRadius=0.f;
    v2 surface=0.f;
    for(int i=0;i<115;i++){
        v3 rnd=h13(i+912),more=h13(i+120);
        float age=(t-.213f-.24f*more.x)*2.34f;
        if(age<0.f)continue;
        float rad=.006f+.042f*pow4(rnd.x)+.132f*pow4(pow4(rnd.x))*age;
        float theta=-.85f+1.92f*rnd.y;
        v2 loc=V(.33f,-.16f)+V(.28f,.88f)*dir(theta);
        v2 velocity=(.45f+1.41f*more.y)*dir(theta+.62f*(more.z-.3f));
        velocity.x+=.12f;
        v2 center=loc+age*velocity-V(0,.87f*age*age);
        float dof=.009f*sq(rnd.z*1.9f-.62f*age-.62f);
        v2 d=uv-center+dof*lens;
        float dist=dot(d,d);
        if(dist>rad*rad*4.f) continue;
        d=rot(d,-atan2(velocity.y-1.74f*age,velocity.x));
        d.x/=1.f+.9f*expo(age*5.f);
        float q=length(d)/rad;
        if(q<1.f && rnd.z>=nearest){
            nearest=rnd.z;falloff=blur(0,.09f,age);
            surface=rot(d/rad,atan2(velocity.y-1.74f*age,velocity.x));dropRadius=rad;
        }
    }
    v3 n=(v3)(surface,sqrt(fmax(.0001f,1.f-dot(surface,surface))));
    v2 offset=-surface*(.18f+dropRadius*3.f)*falloff;
    v3 color=fruit(uv+offset,t,px,lens);
    if(nearest>0.f){
        v3 r=refl(C(0,0,-1),n);
        v3 spec=boxes(r,.054f);
        float glint=phong(r,normalize(C(-.58f,.68f,.42f)),96.f);
        v3 c=color*C(1.f,.75f,.46f)*(.46f+1.28f*sat(dot(n,C(.53f,-.79f,.4f))));
        c+=spec*fres(n.z,.067f)+glint*C(9,8,6)+C(1,.56f,.11f)*expo((n.z-.17f)*15.f);
        color=mix(color,c,falloff);
    }
    return color*.76f;
}
