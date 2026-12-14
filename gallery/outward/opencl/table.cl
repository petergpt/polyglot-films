// Airmail, garnishes and a weathered teak table.
inline v3 post(v2 q,float f){
    float grain=n2(q*477.f);
    v3 paper=C(1.136f,.894f,.575f)*(.836f+.153f*grain+.076f*fb(q*23.f));
    float flap=q.y+.104f-.671f*fabs(q.x);
    float lower=q.y-.045f+.65f*fabs(q.x);
    paper*=.82f+.141f*inv(-.032f,.02f,lower)+.15f*blur(-.013f,.017f,flap);
    paper*=1.f-.163f*expo(lower*160.f)*inv(-.05f,-.017f,flap);
    paper*=1.f-.36f*expo((flap+.01f)*53.f)+.34f*expo((flap-.002f)*197.f);
    float edge=sdBox2(q,V(.875f,.466f));
    float barber=fabs(frac((q.x+.761f*q.y)/.235f)-.5f);
    float stripes=blur(.281f,.302f,barber)+inv(.197f,.212f,barber);
    v3 ink=barber>.26f?C(.707f,.022f,.012f):C(.006f,.087f,.272f);
    paper=mix(paper,ink*(.79f+.327f*grain),stripes*blur(-.065f,-.061f,edge)*inv(-.018f,-.014f,edge));
    paper*=1.f-.32f*expo((edge+.005f)*240.f);
    v2 v=q-V(-.002f,-.057f);
    float r=length(v)+.0046f*sin(4.f*atan2(v.y,v.x))+.003f*n2(v*62.f);
    paper*=1.f-.53f*inv(.116f,.141f,length(v+V(.011f,.016f)));
    if(r<.114f){
        float roll=.357f*expo((r-.071f)*187.f)+expo((r-.093f)*62.f);
        v3 n=normalize((v3)(v*(3.1f+11.f*roll),1.f));
        v3 red=C(.612f,.007f,.012f)*(.56f+.076f*grain+.48f*roll+2.73f*(v.x+v.y));
        red+=C(.871f,.389f,.239f)*phong(n,normalize(C(.55f,.32f,1.f)),31.f);
        paper=red*(1.f-.33f*expo((r-.073f)*193.f));
    }
    return paper*(.696f+.003f*f)*(.73f+.24f*blur(-.87f,.26f,q.x));
}

inline float letter(v3 eye,v3 d,float f,v3 *col){
    v3 normal=normalize(C(-.142f,.751f,.642f)),right=normalize(C(.642f,0,.142f)),up=cross(normal,right);
    v3 rel=eye-C(1.88f,.31f,.719f);
    float t=-dot(rel,normal)/dot(d,normal);
    v3 v=rel+d*t;
    v2 p=V(dot(v,right),dot(v,up));
    if(t<=0.f||sdBox2(p,V(.875f,.466f))>0.f)return INF;
    *col=post(p,f);
    return t;
}
inline v3 teak(v2 q,float f){
    v2 pos=rot(q,.238f);
    float plank=floor(pos.y/.473f);
    float seam=fabs(frac(pos.y/.473f)-.5f);
    pos.x+=8.32f*h1((int)plank);
    float bond=n2(pos*V(1.46f,5.62f));
    float curl=fb(pos*V(1.11f,11.f)+V(0,bond));
    float grain=fb(pos*V(3.28f,137.f)+2.17f*curl);
    float strip=n2(pos*V(8.82f,343.f));
    float sun=blur(-1.7f,1.75f,q.x-.91f*q.y);
    v3 wood=mix(C(.302f,.081f,.021f),C(.899f,.399f,.141f),.49f*curl+.623f*grain);
    wood*=.71f+.263f*strip+.2f*h1((int)plank);
    wood*=.146f+.854f*inv(.47f,.493f,seam);
    wood+=C(.134f,.076f,.024f)*expo((seam-.454f)*59.f);
    float gloss=.26f*expo((q.x-2.39f-.18f*q.y)*1.871f);
    wood+=AIR*gloss*(.344f+grain*1.7f)*inv(.45f,.483f,seam);
    float fronds=sin(11.f*q.x-8.11f*q.y+1.7f*sin(f*.054f+q.x)+fb(q*3.f));
    wood*=.364f+.511f*sat(.428f+.471f*sun+.413f*fronds);
    // Colored light spilling through the fluted gold base.
    v2 shadow=V(q.x+.486f*q.y,q.y*.528f);
    float ring=length(shadow);
    float glint=.51f+.41f*sin(18.f*atan2(shadow.x,shadow.y)+.102f*f+2.65f*grain);
    wood*=1.f-.56f*inv(.622f,1.102f,ring);
    wood+=C(1.84f,.593f,.037f)*blur(0.f,.704f,q.y)*glint*expo((ring-.714f-.056f*sin(f*.13f))*6.47f);
    wood*=.17f+.83f*blur(.653f,.853f,length(q));
    float note=sdBox2(rot(q-V(1.723f,.89f),-.221f),V(.913f,.477f));
    float contact=sdBox2(rot(q-V(1.797f,1.067f),-.221f),V(.893f,.029f));
    wood*=.213f+.787f*blur(-.029f,.084f,contact);
    wood*=.218f+.782f*blur(-.072f,.146f,note);
    // Fine condensate beads and their lens highlights.
    v4 marks=cells(q*3.62f,.941f);
    float radius=.047f+.171f*pow4(marks.z);
    float wet=length(marks.xy)/radius;
    if(wet<1.f){
        v3 n=(v3)(marks.x/radius,sqrt(sat(1.f-wet*wet)),marks.y/radius);
        wood=wood*(.417f+.736f*wet)+room(refl(C(0,-.23f,-.972f),n),f)*.096f;
        wood+=C(1.f,.81f,.427f)*2.09f*phong(n,normalize(C(.31f,.63f,.21f)),78.f);
    }
    float flower=length((q-V(-1.854f,.647f))*V(1.f,1.041f));
    wood*=.093f+.907f*blur(.237f,.646f,flower);
    if(f>83.f&&length(q)<4.17f){
        // Solve each droplet's ballistic ground contact. A flat bead
        // spreads across the wood at that point and catches the sun.
        for(int i=0;i<68;i++){
            v3 r=h13(i+205),w=h13(i+51);
            float velocity=.102f+.076f*r.z;
            float flight=(velocity+sqrt(velocity*velocity+.040877f))/.01178f;
            float age=f-56.f-11.6f*w.x-flight;
            if(age<0.f)continue;
            float radius=.016f+.059f*pow4(w.z);
            float reach=.436f+.181f*w.x+(.019f+.044f*r.y)*flight;
            float angle=TAU*r.x+.012f*w.y*flight;
            v2 st=rot(q,-angle)-V(reach,0.f);
            st.x-=.9f*radius*blur(0.f,6.f,age);
            st/=radius*V(1.44f,1.277f)*(.672f+.735f*blur(0.f,3.f,age));
            float rim=length(st);
            if(rim>1.07f)continue;
            float foam=expo((rim-.882f)*13.31f);
            v3 puddle=wood*(.741f+.282f*st.x)+GOLD*foam*.261f;
            puddle+=AIR*(.414f*expo((rim-.79f)*14.12f)*sat(st.y)+1.99f*expo(length(st-V(.321f,.248f))*8.24f));
            wood=mix(wood,puddle,inv(.91f,1.027f,rim));
        }
    }
    return wood;
}
inline float garnish(v3 eye,v3 d,float f,v3 *col){
    // A real slab with a cut face, curled bands of zests and radial juice cells.
    float wet=blur(56.f,61.f,f);
    float tilt=-.419f+.148f*wet*sin((f-56.f)*.206f)*exp(-fmax(f-56.f,0.f)*.032f);
    v3 o=ry(rx(eye-C(.909f,1.959f,-.096f),.347f),tilt);
    v3 a=ry(rx(d,.347f),tilt);
    float t=(.096f-o.z)/a.z;
    if(t<0.f||t>50.f)return INF;
    v3 p=o+t*a;
    if(length(p.xy)>.571f){
        float A=dot(a.xy,a.xy),B=dot(a.xy,o.xy),G=dot(o.xy,o.xy)-.571f*.571f;
        float disc=B*B-A*G;
        if(disc<0.f)return INF;
        t=(-B-sqrt(disc))/A;p=o+t*a;
        if(t<0.f||fabs(p.z)>.096f)return INF;
    }
    v2 uv=p.xy/.571f;
    float r=length(uv);
    float angle=atan2(uv.y,uv.x)+.009f*sin(27.f*r)+.107f*sin(3.f*atan2(uv.y,uv.x));
    float u=angle*12.f/TAU;
    v2 k=rot(uv,-(floor(u)+.5f)*TAU/12.f);
    v4 cell=cells(k*V(16.f,31.f),.988f);
    float edge=r*.464f*fmin(frac(u),1.f-frac(u));
    float fibre=inv(.003f,.016f,edge);
    float white=fmax(inv(.035f,.099f,r),fmax(fibre,blur(.838f,.88f,r+cell.y*.013f)));
    float sacs=.63f+.44f*cell.z+.409f*blur(.013f,.255f,cell.w)+.284f*n2(uv*189.f);
    v3 juice=mix(C(1.371f,.058f,.002f),C(1.483f,.422f,.017f),blur(-1.f,1.f,uv.x-.31f*uv.y+cell.z*.37f));
    juice*=sacs*(.572f+.573f*fb(uv*24.f));
    juice=mix(juice,C(1.32f,.969f,.394f)*sacs,white);
    juice=mix(juice,C(1.624f,.441f,.008f)*(.34f+.52f*n2(p.xy*132.f)+.59f*uv.y),blur(.917f,.964f,r));
    juice+=AIR*2.1f*expo((length(cell.xy+V(.09f,.143f)))*11.1f)*pow4(cell.z);
    if(p.z<.095f)juice=GOLD*C(.857f,.484f,.012f)*(.24f+.484f*n3(p*118.f)+.591f*uv.y);
    *col=fmax(juice,0.f);
    return t;
}
inline float parasol(v3 o,v3 d,float f,v3 *col){
    float torque=.064f*sin(f*.067f)+.189f*sin((f-55.f)*.194f)*blur(56.f,64.f,f)*exp(-fmax(f-61.f,0.f)*.041f);
    v3 axis=normalize(C(-.584f+torque,.882f,.216f+.061f*sin(.092f*f)));
    v3 anchor=C(-.621f,1.156f,-.253f);
    v3 top=anchor+axis*1.851f;
    v3 rel=o-top;
    float dy=dot(d,axis),u=dot(rel,axis);
    v3 dr=d-dy*axis,ro=rel-u*axis;
    float a=dot(dr,dr),b=dot(ro,dr),c=dot(ro,ro);
    float cone=2.26f;
    float A=a-sq(cone*dy),B=b-cone*cone*u*dy,Cc=c-sq(cone*u);
    float disc=B*B-A*Cc,hit=INF;
    if(disc>=0.f){
        for(int side=-1;side<=1;side+=2){
            float t=(-B+side*sqrt(disc))/A;
            float h=-u-t*dy;
            if(h<0.f||h>.424f||t<0.f||t>hit)continue;
            v3 p=ro+t*dr;
            float phi=atan2(dot(p,normalize(cross(axis,C(1,0,0)))),dot(p,normalize(cross(C(0,0,1),axis))))+.171f+.0059f*f;
            float sectors=phi*16.f/TAU;
            float facet=frac(sectors),pleat=fabs(facet-.5f)*2.f;
            float r=length(p)/(.797f+.037f*pleat*pleat);
            if(r>1.f)continue;
            float ink=modf1(floor(sectors),4.f);
            v3 color=ink<.5f?C(1.648f,.046f,.112f):ink<1.5f?C(1.356f,.479f,.125f):ink<2.5f?C(.894f,.004f,.073f):C(1.39f,.213f,.084f);
            float motif=length(V((r-.698f)*1.48f,(facet-.5f)*.417f));
            float stripe=expo((r-.862f)*98.f)+expo((r-.919f)*118.f)
                 +.748f*expo((motif-.069f-.021f*sin(5.f*atan2(facet-.5f,2.31f*(r-.698f))))*123.f)
                 +.231f*expo((r-.473f)*37.f)+.472f*expo((pleat-.748f)*32.f);
            color=mix(color,C(1.67f,.971f,.57f),sat(stripe*.87f+blur(.88f,.993f,pleat)));
            color*=.482f+.214f*pleat+.25f*cos(phi-2.f)+.16f*n3(p*139.f);
            color+=C(.258f,.169f,.029f)*expo((r-.22f)*31.f);
            *col=color;hit=t;
        }
    }
    float rod=b*b-a*(c-.000517f);
    if(rod>0.f){
        float t=(-b-sqrt(rod))/a;
        float h=u+t*dy;
        if(t>0.f&&t<hit&&h>=-1.82f&&h<.087f){
            v3 n=normalize(ro+dr*t);
            *col=C(.862f,.473f,.197f)*(.263f+.727f*sat(dot(n,SUN)));
            hit=t;
        }
    }
    v2 bead=sphere(o-top-.06f*axis,d,.042f);
    if(bead.x>0.f&&bead.x<hit){hit=bead.x;*col=C(1.92f,.211f,.032f)*(.319f+.926f*sat(dot(normalize(o+bead.x*d-top-.06f*axis),SUN)));}
    return hit;
}

// A frangipani blossom on two wet leaves, tucked under the parasol.
// The petals share a throat but cup forward on separate skewed axes.
inline float blossom(v3 eye,v3 d,float f,v3 *col){
    v3 heart=C(-1.761f,.21f,.572f);
    v3 o=eye-heart;
    if(length(cross(o,d))>1.242f)return INF;
    v3 up=normalize(C(.09f,.739f,.704f));
    v3 right=normalize(cross(C(0,1,0),up));
    v3 forward=cross(up,right);
    float closest=INF;
    for(int j=0;j<3;j++){
        float a=1.879f+1.514f*j+.047f*sin(.082f*f+2.33f*j);
        v3 leaf=normalize(C(cos(a),.14f+.21f*sin(a),-sin(a)));
        v3 tangent=normalize(cross(leaf,C(.019f,.917f,.479f)));
        v3 n=cross(tangent,leaf);
        v3 q=o+C(0,.13f,.088f);
        float t=-dot(q,n)/dot(d,n);
        if(t>closest||t<=0.f)continue;
        v3 p=q+t*d;
        float x=dot(p,leaf)/(j==1?1.115f:.887f);
        float y=dot(p,tangent)+.057f*sin(4.7f*x+.136f*j);
        if(x<0.f||x>1.f)continue;
        float width=.207f*pow(sat(sin(PI*x)),.768f);
        if(fabs(y)>width)continue;
        n=normalize(n+.63f*y*tangent+.28f*leaf*sin(x*4.43f));
        float mid=expo(y*176.f);
        float u=frac(16.f*(x-fabs(y)*1.24f+.007f*sin(x*13.4f)))-.5f;
        float ribs=expo(u*9.42f);
        float noise=n3(p*172.f);
        v3 c=mix(C(.006f,.066f,.008f),C(.247f,.468f,.012f),sat(.29f+.27f*ribs+.429f*mid+.46f*noise));
        c*=.117f+1.25f*sat(dot(SUN,n));
        c+=GOLD*.836f*phong(refl(d,n),SUN,94.f);
        *col=c*blur(.019f,.611f,x);
        closest=t;
    }
    for(int j=0;j<5;j++){
        float angle=TAU*j/5.f+.358f;
        v3 radial=right*cos(angle)+forward*sin(angle);
        v3 edge=forward*cos(angle)-right*sin(angle);
        v3 ax=normalize(radial+.214f*up+.219f*edge);
        v3 az=normalize(cross(ax,edge+.623f*up));
        v3 ay=cross(az,ax);
        v3 origin=o-.24f*ax;
        v3 radii=C(.286f,.146f,.038f);
        v3 p=C(dot(origin,ax),dot(origin,ay),dot(origin,az))/radii;
        v3 v=C(dot(d,ax),dot(d,ay),dot(d,az))/radii;
        float len=length(v);
        v2 hit=sphere(p,v/len,1.f);
        if(hit.y<=0.f)continue;
        float t=hit.x/len;
        if(t>=closest||t<=0.f)continue;
        v3 point=p+t*v;
        v3 bend=normalize(point/C(.84f,.693f,.317f));
        v3 n=normalize(ax*bend.x+ay*bend.y+az*bend.z);
        float r=length(o+t*d);
        float vein=fb(V(point.x*1.76f,point.y*21.9f+2.34f*point.x*point.x));
        float luminous=.31f+.62f*sat(dot(n,SUN))+.36f*sat(dot(n,up))+.68f*sat(dot(-n,SUN));
        v3 petal=mix(C(1.496f,.353f,.006f),C(1.52f,1.042f,.792f),blur(.081f,.329f,r+.031f*vein));
        petal=mix(petal,C(1.04f,.054f,.131f),blur(.301f,.517f,r+.091f*point.y+.071f*vein));
        *col=petal*luminous*(.246f+.236f*vein+.47f*blur(.018f,.317f,r));
        *col+=GOLD*.43f*phong(refl(d,n),SUN,41.f);
        closest=t;
    }
    return closest;
}
