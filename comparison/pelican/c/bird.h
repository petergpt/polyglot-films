// Anatomical surfaces. State is local to the pelvis except at the pedals.
#define IVORY rgb(0xfffae6)
#define SNOW rgb(0xf5f5ed)
#define DOVE rgb(0xdadfe2)
#define SHADOW rgb(0xa6b2bb)
#define TANGERINE rgb(0xfc8121)
#define CITRUS rgb(0xffaf32)
#define CORAL rgb(0xee5031)
#define DARK rgb(0x391820)
#define FEATHERBLACK rgb(0x16213a)
static f bob,tilt,shock,fluff,blink,grin,tuck;
static P hip,head;
static Matrix neckPose,headPose;
static void quill(P,P,P,P,P,P,f,f,P,P,int,int);
static void foot(int s,P knee){
    P side=s*Z,o=pedal(s);
    f ang=foot_tilt(s);
    P ankle=o+rot(V(-.074,.118,0),Z,ang),axis=ankle-knee;
    f d=length(axis),r=.591f,h=.488f;
    f k=(d*d+r*r-h*h)/(2*d);
    P hock=knee+unit(axis)*k+unit(cross(axis,Z))*sqrtf(mx(.001,r*r-k*k));
    // The lower end of the feathered thigh follows the same solved
    // joint as the bare leg. A continuous bent loft keeps the kneecap round.
    P line=unit(hock-knee),elbow=unit(Y*line.x-X*line.y),front=unit(elbow+X);
    P leg=tint(rgb(0xc65a2a),TANGERINE,s>0?.90f:.36f);
    P light=tint(DOVE,IVORY,s>0?.94f:.44f);
    P root=knee+V(-.134,.337,-.028*s);
    Ring thigh[]={
        {root-X*.122f,X*.098f,Z*.102f,light},
        {root-Y*.039f,X*.182f,Z*.175f,light},
        {knee+V(-.026,.138,.008*s),X*.187f,Z*.163f,light},
        {knee+line*.044f,front*.146f,Z*.146f,light},
        {tint(knee,hock,.298f),elbow*.140f,Z*.128f,light},
        {tint(knee,hock,.501f),elbow*.106f,Z*.103f,light},
        {tint(knee,hock,.627f),elbow*.084f,Z*.084f,DOVE},
        {tint(knee,hock,.676f),elbow*.046f,Z*.062f,DOVE}
    };
    shell(thigh,LEN(thigh),4,32,PLUME);
    // Loose edges at the transition from the belly into the moving leg.
    loop(j,9){
        f a=.47f+j*.279f;
        f u=.595f+.207f*noise(j+12);
        f v=u+1.685f+.492f*rng(j+34);
        Ring r=segment(thigh,LEN(thigh),u),h=segment(thigh,LEN(thigh),v);
        P outward=unit(cosf(a)*r.a+s*sinf(a)*r.b);
        P az=unit(-sinf(a)*r.a+s*cosf(a)*r.b);
        P start=r.o+outward*.114f;
        P end=h.o+h.a*cosf(a)+h.b*(s*sinf(a))+outward*.006f;
        P mid=tint(start,end,.43f)+outward*.067f;
        quill(start,mid,tint(mid,end,.48f),end,az,outward,.040f,.015f,light,light,PLUME,9);
    }
    pipe3(tint(knee,hock,.42f),tint(knee,hock,.6f),hock-.06f*line,hock,.077,.051,leg,SKIN,10,13);
    ball(hock,.058f,leg,SKIN,18);
    P dir=unit(ankle-hock);
    pipe3(hock,hock+dir*.13f-X*.022f,ankle-dir*.15f,ankle,.044,.059,leg,SKIN,16,15);
    loop(i,14){
        f u=.13f+.058f*i;
        P mid=bez(hock,hock+dir*.13f-X*.022f,ankle-dir*.15f,ankle,u);
        P tangent=unit(bezdir(hock,hock+dir*.13f-X*.022f,ankle-dir*.15f,ankle,u));
        cone(mid-tangent*.002f,mid+tangent*.002f,.045f+u*.015f,.045f+u*.015f,leg*V(.92,.886,.78),SKIN,12,0);
    }
    Matrix m=model;model=pivot(model,o,Z,ang);
    P heel=o+V(-.093,.089,0);
    egg(heel,V(.081,.066,.091),TANGERINE,SKIN,24);
    // Three splayed toes and continuous elastic webs. Toe tips curl over pedal.
    P a[3],b[3],c[3],t[3];
    loop(j,3){
        f dz=j-1;
        a[j]=heel+.041f*side*dz;
        b[j]=o+V(-.015,.056-.018*dz*s,0)+side*(.123f*dz);
        c[j]=o+V(.152,.086-.029*dz*s,0)+side*(.148f*dz);
        t[j]=o+V(.206-.057*dz*dz,.021-.016*dz*s,0)+side*(.169f*dz);
        pipe3(a[j],b[j],c[j],t[j],.042,.015,CITRUS,SKIN,15,14);
        P tip=t[j]+V(.011,-.013,0);
        ball(t[j],.015,CITRUS,SKIN,10);cone(t[j],tip,.013,.006,rgb(0xb75f21),SKIN,10,1);
    }
    loop(j,2){
        int start=nv;
        loop(i,13)loop(l,7){
            f u=l/6.f,v=i/12.f,fold=4*u*(1-u);
            f m=v*(1-.134f*fold);
            P p=bez(a[j],b[j],c[j],t[j],m),q=bez(a[j+1],b[j+1],c[j+1],t[j+1],m);
            P pt=tint(p,q,u)+Y*(.021f-.0005f*fold*v);
            vertex(pt,Y,ramp(0xda6714,0xffc53f,.33f*v+.4f*(1-fold)),SKIN);
        }
        normals(start,7,13,0);sheet(start,7,13,0);
    }
    model=m;
}
// A curved sculpted plume. The side vector controls vane width, and the
// preferred outward normal controls camber and the exposed face.
static void quill(P a,P b,P c,P d,P side,P n,f width,f depth,P base,P tip,int mat,int res){
    int start=nv;
    int nlat=res>11?12:8;
    for(int i=0;i<=res;i++){
        f u=i/(f)res;
        P axis=unit(bezdir(a,b,c,d,u)),p=bez(a,b,c,d,u);
        P w=orth(side,axis),h=cross(axis,w);
        if(dot(h,n)<0)h=-h;
        f scale=.01f+sqrtf(sat(4*u*(1-u)))*(1.23f-.52f*u);
        loop(j,nlat){
            f t=TAU*j/nlat,x=cosf(t),y=sinf(t);
            P off=scale*(w*x*width+h*y*depth);
            P col=tint(base,tip,sat(1.22f*u));
            vertex(p+off,unit(off),col,mat);
        }
    }
    normals(start,nlat,res+1,1);sheet(start,nlat,res+1,1);
}
// Short overlapping contour feathers follow the longitudinal sections.
// Roots and tips follow the same moving skin as the thorax.
static P surfacePoint(Ring r,f angle){
    return r.o+r.a*cosf(angle)+r.b*sinf(angle);
}
static void downy(Ring *rs,int n,f u,f v,f delta,f angle,f width,f lift,int seed){
    P dir[4],pt[4];P side=O;
    loop(i,4){
        f t=i/3.f;Ring r=segment(rs,n,u+t*delta);
        f a=v+t*angle;
        dir[i]=unit(r.a*cosf(a)+r.b*sinf(a));
        side+=unit(r.b*cosf(a)-r.a*sinf(a));
        pt[i]=surfacePoint(r,a)+dir[i]*(i==0?-.025f:i==3?.01f+lift:.017f+lift);
    }
    quill(pt[0],pt[1],pt[2],pt[3],unit(side),dir[2],width,.0155f,DOVE,tint(SNOW,IVORY,rng(seed)),PLUME,7);
}
static void trunk(void){
    Ring rs[]={
        {V(-1.603,2.14,0),Y*.012f,Z*.022f,SHADOW},
        {V(-1.33,2.033,0),Y*.153f,Z*.189f,DOVE},
        {V(-1.08,1.973,0),Y*.284f,Z*.312f,IVORY},
        {V(-.807,1.951,0),Y*.423f,Z*.422f,IVORY},
        {V(-.473,1.951,0),Y*.506f,Z*.491f,SNOW},
        {V(-.152,1.967,0),Y*.526f,Z*.517f,IVORY},
        {V(.104,1.994,0),Y*.479f,Z*.463f,IVORY},
        {V(.342,2.03,0),Y*.363f,Z*.347f,SNOW},
        {V(.484,2.051,0),Y*.187f,Z*.192f,IVORY},
        {V(.526,2.061,0),Y*.004f,Z*.006f,DOVE}
    };
    shell(rs,LEN(rs),5,56,PLUME);
    for(int s=-1;s<=1;s+=2)loop(j,3)loop(i,16){
        int seed=197*i+j*21;
        f u=7.12f-.255f*j+.09f*noise(seed);
        f v=1.29f+.115f*i+.055f*noise(seed+12);
        downy(rs,LEN(rs),u,v*s,-.67f-.28f*rng(seed+16),.226f*s,.041f+.019f*rng(seed+7),-.012f,seed);
    }
    loop(j,13){
        f t=j/6.f-1;
        P r=V(-1.06,2.037,.23*t),tip=V(-1.82+.27*t*t,2.187+.113*(1-t*t)+.034*sinf(6*sec+j*.7)+.18*fluff,.38*t);
        quill(r,r+V(-.36,-.094,0),tip+V(.16,-.112,0),tip,Z,Y,.071f,.041f,DOVE,IVORY,PLUME,10);
    }
}
static void neck(void){
    P h=head;
    Ring rs[]={
        {V(.102,1.778,0),X*.258f,Z*.249f,DOVE},
        {V(.100,1.967,0),X*.402f,Z*.404f,SNOW},
        {V(.118,2.158,0),X*.402f,Z*.412f,IVORY},
        {V(.103,2.31,0),X*.343f,Z*.355f,IVORY},
        {tint(V(.091,2.459,0),h+V(-.365,-.398,0),.84),X*.285f,Z*.290f,IVORY},
        {h+V(-.300,-.245,0),X*.262f,Z*.279f,SNOW},
        {h+V(-.181,-.098,0),X*.282f,Z*.30f,IVORY},
        {h+V(-.091,.050,0),X*.294f,Z*.282f,IVORY},
        {h+V(-.059,.175,0),X*.158f,Z*.185f,IVORY}
    };
    shell(rs,LEN(rs),6,56,PLUME);
    for(int s=-1;s<=1;s+=2)loop(j,3)loop(i,13){
        int seed=i*31+j*193;
        f a=.22f+.207f*i+.072f*noise(seed);
        f y=4.92f-j*.72f+.154f*noise(243+seed);
        downy(rs,LEN(rs),y,a*s,-1.55f-.49f*rng(76+seed),.19f*s,.049f+.017f*rng(seed+72),-.01f,seed);
    }
    for(int s=-1;s<=1;s+=2){
        // Wind combs the nape.
        loop(i,9){
            f v=(i-4)/4.f;
            P r=h+V(-.313,-.026+.054*v,.175*s*(v*.5+.5));
            P d=tint(V(-.25,2.371,.214*s),h+V(-.525,-.339,.152*s),.68f);
            d+=V(.066*v-.108*fluff,.125*v+.14*fluff,.133*s*v);
            quill(r,r+V(-.192,-.121,0),d+V(.14,.053,.011*s),d,Z+.4f*Y,-X,.076,.034f,SNOW,IVORY,PLUME,9);
        }
    }
}
// Spherical cornea, limbus, iris, pupil, and independently swept lids.
static void eye(int s){
    P n=unit(V(.335,.087,s)),rightEye=orth(X,n),vert=unit(cross(n,rightEye))*s;
    P o=V(.137,.059,.303*s);
    ell(o-n*.036f,rightEye*.182f,vert*.155f,n*.093f,rgb(0xef812e),SKIN,38);
    ell(o-n*.019f,rightEye*.149f,vert*.137f,n*.098f,rgb(0xffc355),SKIN,36);
    f radius=.126f;
    ball(o,radius,rgb(0xfff7de),GLASS,46);
    f glance=.24f+.119f*sinf(3.2f*sec+.84f)+.145f*bump(sec,.91,1.055,1.449,1.55)-.61f*bump(sec,2.72,2.903,3.194,3.416);
    f looky=-.055f+.038f*sinf(5*sec)+.121f*shock-.11f*pride;
    P aim=unit(n+glance*rightEye+looky*vert);
    P ex=orth(rightEye,aim),ey=unit(cross(aim,ex))*s;
    f open=1-.077f*shock;
    int start=nv,N=60;
    f rings[]={.0f,.049f,.062f,.064f,.076f,.087f,.093f,.097f,.101f};
    loop(i,LEN(rings)){
        f r=rings[i]*open;
        loop(k,N){
            f th=TAU*k/N;
            P tangent=ex*cosf(th)+ey*sinf(th);
            P nr=unit(tangent*r+aim*sqrtf(sq(radius)-r*r));
            P col=ramp(0x0a141d,0x131b24,.5f-.5f*sinf(th));
            if(i>=3&&i<=6)col=ramp(0x174049,0x58d3b6,(.48f-.45f*sinf(th))*(i==5?1:.68))+noise(k+193)*8.f;
            if(i>=7)col=rgb(0x122630);
            vertex(o+nr*(radius+.0027f),nr,col,(i<=2||i>=7)?PUPIL:GLASS);
        }
    }
    sheet(start,N,LEN(rings),1);
    P shine=unit(aim+vert*.29f-rightEye*.265f);
    f irisglow=1-smooth(.42f,.72f,blink);
    if(irisglow>.001f){
        ball(o+shine*(radius+.003f),.0185f*irisglow,rgb(0xfffbf2),GLEAM,16);
        ball(o+unit(aim+vert*.16f-rightEye*.48f)*(radius+.003f),.008f*irisglow,IVORY,GLEAM,10);
    }
    for(int j=-1;j<=1;j+=2){
        int begin=nv;
        for(int i=0;i<=7;i++){
            f u=i/7.f;
            for(int a=0;a<=28;a++){
                f k=a/28.f,th=blend(-PI*.5f,PI*.5f,k);
                f lo=(j==1?.97f+shock*.367f-pride*.18f:.97f+shock*.28f);
                f aa=j*blend(blend(lo,.0f,blink),PI*.57f,u)+.011f*j*(-1);
                P sph=rightEye*sinf(th)+(vert*sinf(aa)+n*cosf(aa))*cosf(th);
                P c=i==0?rgb(0x492125):ramp(0xed8537,0xffe69a,u);
                vertex(o+sph*(radius+.008f+.011f*blink+.006f*u),sph,c,SKIN);
            }
        }
        sheet(begin,29,8,0);
    }
    P rimA=o-rightEye*.122f+vert*.039f+n*.046f;
    P rimB=o+rightEye*.126f+vert*.042f+n*.040f;
    pipe3(rimA,rimA+rightEye*.023f+vert*.104f,rimB-rightEye*.043f+vert*.121f,rimB,.006,.002,rgb(0x5b291e),HIDE,13,6);
    P back=o-rightEye*.148f+vert*(.115f+.04f*shock);
    P front=o+rightEye*.125f+vert*(.102f+.074f*shock-.02f*pride);
    quill(front,front-rightEye*.074f+vert*(.091f+.013f*shock)+n*.03f,
          back+rightEye*.074f+vert*(.035f+.016f*shock)+n*.035f,back-.083f*rightEye-.023f*vert,
          vert,n,.037,.033,rgb(0xffeac5),IVORY,PLUME,14);
}
static void bill(void){
    // Cross sections of the upper mandible including the hooked nail.
    struct Section {f x,y,r,h;int col;};
    struct Section sections[]={
        {.15f,-.048f,.190f,.045f,0xf57b33},
        {.26f,-.063f,.252f,.113f,0xf9912b},
        {.391f,-.082f,.237f,.155f,0xffa42a},
        {.52f,-.097f,.211f,.140f,0xffaa24},
        {.85f,-.116f,.166f,.105f,0xffb32e},
        {1.246f,-.140f,.119f,.078f,0xff9e1b},
        {1.498f,-.154f,.091f,.071f,0xff901c},
        {1.642f,-.170f,.063f,.069f,0xf97b1d},
        {1.711f,-.196f,.042f,.051f,0xef5824},
        {1.73f,-.237f,.002f,.006f,0xbd3229}
    };
    Ring rs[LEN(sections)];
    loop(i,LEN(sections)){
        struct Section k=sections[i];
        rs[i]=(Ring){V(k.x,k.y,0),Y*k.h,Z*k.r,rgb(k.col)};
    }
    int start=nv,div=32,l=(LEN(rs)-1)*5;
    for(int i=0;i<=l;i++){
        Ring k=segment(rs,LEN(rs),i/5.f);
        loop(j,div){
            f ph=TAU*j/div,t=cosf(ph),u=sinf(ph);
            P off=k.a*(t>0?t:.133f*t)+k.b*u;
            P color=tint(k.c,rgb(0xffda66),.63f*sq(sat(t)));
            color=tint(color,rgb(0xe6461d),.46f*sat(-t));
            vertex(k.o+off,unit(off),color,BEAK);
        }
    }
    normals(start,div,l+1,1);sheet(start,div,l+1,1);
    for(int s=-1;s<=1;s+=2){
        P z=Z*s;
        // Mouth seam and limpid golden cutting edge.
        for(int i=1;i<l;i++){
            Ring a=segment(rs,LEN(rs),(i-1)/5.f),b=segment(rs,LEN(rs),i/5.f);
            P a1=a.o+a.b*s,b1=b.o+b.b*s;
            cone(a1-Y*.007f,b1-Y*.007f,.009,.008,rgb(0x792126),HIDE,6,0);
            cone(a1+Y*.010f,b1+Y*.010f,.0065,.0065,rgb(0xffc13b),BEAK,6,0);
        }
        P smile=V(.171,-.061,.352*s);
        pipe3(smile,smile+V(.036,-.054,-.006*s),V(.288,-.086,.280*s),V(.386,-.089,.236*s),.009,.007,rgb(0x612023),HIDE,13,8);
        ball(smile,.009,rgb(0x6e2924),HIDE,10);
        // The warm lores sweep from the lower orbit into the jaw hinge.
        P center=V(.239,-.060,.273*s);
        P longitudinal=unit(V(.82,-.083,-.70*s));
        P lateral=unit(cross(V(.655,0,.75*s),longitudinal))*s;
        P normal=unit(cross(longitudinal,lateral))*s;
        ell(center,longitudinal*.163f,lateral*.062f,normal*.040f,rgb(0xf9972c),SKIN,40);
        P p=V(.419,.009,.191*s);
        almond(p-X*.031f,p+V(.067,-.019,-.006*s),Y,.013,.011,rgb(0xc1601d),HIDE,14);
        loop(k,7){
            f j=.02f*noise(k+5);
            P q=V(.392+k*.015,.015+j,.18*s)+z*(.005f-2*j*j);
            ball(q,.0039f+noise(k)*.0007f,rgb(0xca6322),SKIN,7);
        }
    }
    // Elastic throat skin is suspended from the entire lower rail, with
    // tension folds running back to the throat. The rail and pouch rotate
    // with the jaw whilst the attachment at the neck stays put.
    f sag=.024f*sinf(phase*2-.8f)+.075f*shock+.028f*sinf(28*sec)*excite;
    Ring sacs[]={
        {V(-.192,-.205,0),Y*.115f,Z*.169f,IVORY},
        {V(-.028,-.162,0),Y*.233f,Z*.249f,rgb(0xffbd72)},
        {V(.187,-.071,0),Y*(.392f+sag*.31f),Z*.274f,rgb(0xff9254)},
        {V(.336,-.075,0),Y*(.437f+sag*.64f),Z*.260f,rgb(0xff8046)},
        {V(.546,-.098,0),Y*(.398f+sag),Z*.216f,rgb(0xff8037)},
        {V(.817,-.115,0),Y*(.308f+sag*.93f),Z*.172f,rgb(0xff8730)},
        {V(1.181,-.135,0),Y*(.193f+sag*.6f),Z*.127f,rgb(0xff9025)},
        {V(1.443,-.151,0),Y*(.114f+sag*.36f),Z*.089f,rgb(0xff8822)},
        {V(1.602,-.166,0),Y*.065f,Z*.058f,rgb(0xff7722)},
        {V(1.684,-.191,0),Y*.014f,Z*.009f,rgb(0xff621f)}
    };
    start=nv;l=(LEN(sacs)-1)*6;div=140;
    for(int i=0;i<=l;i++){
        Ring k=segment(sacs,LEN(sacs),i/6.f);
        f x=i/(f)l,open=smooth(.08f,.46f,x)*grin;
        k.o.y-=.014f+open*(k.o.x-.042f);
        loop(j,div){
            f phi=TAU*j/div,y=cosf(phi),z=sinf(phi);
            P off=-k.a*(y>0?y:.016f*y)+k.b*z;
            P col=tint(k.c,rgb(0xffbb5c),.56f*sat(1-y));
            if(y>0){
                f wrinkles=(.5f+.5f*cosf(29.f*phi+2.7f*x+.71f*sinf(5.1f*x+phi)))*bump(x,.03f,.21f,.71f,.99f);
                off*=1+.012f*wrinkles;
                col=tint(col,rgb(0xd63f28),.29f*y*y+.135f*wrinkles);
                col=tint(col,rgb(0xffce6c),.44f*smooth(.795f,.984f,y));
            } else col=rgb(0x9c2f2b);
            vertex(k.o+off,unit(off),col,y>0?POUCH:HIDE);
        }
    }
    normals(start,div,l+1,1);sheet(start,div,l+1,1);
    for(int s=-1;s<=1;s+=2){
        P last=O;
        for(int i=12;i<=l;i++){
            Ring k=segment(sacs,LEN(sacs),i/6.f);f x=i/(f)l;
            P p=k.o+k.b*s-Y*(.028f+smooth(.08f,.46f,x)*grin*(k.o.x-.042f));
            if(i>12)cone(last,p,.012f*(1-.44f*x),.012f*(1-.44f*x),CITRUS,BEAK,7,0);
            last=p;
        }
    }
}
static void face(void){
    model=headPose;
    egg(O,V(.446,.373,.375),IVORY,PEARL,64);
    egg(V(-.067,-.085,0),V(.409,.310,.368),SNOW,PLUME,46);
    // Down tracing the lower cheek, tightest toward the beak.
    for(int s=-1;s<=1;s+=2)loop(i,8){
        f u=i/7.f;
        P a=V(.134-.128*u,-.082-.116*u,(.266-.065*u)*s);
        P d=V(-.207-.099*u,-.149-.162*u,(.268-.111*u)*s);
        if(i&1)d+=X*.069f;
        quill(a,a+V(-.096,.014,.096*s),d+V(.129,-.028,.061*s),d,Y,Z*s,.039,.021,SNOW,IVORY,PLUME,11);
    }
    // Silky, wind-blown crest. Successive tufts lag by a few frames.
    loop(i,20){
        f y=(i%5)/4.f,z=(i/5)/1.5f-1.f;
        f wind=.022f*sinf(phase*2-1.1f*y+i*.5f)+fluff*(.245f+.066f*noise(i+47));
        P r=V(.11-.088*y,.21-.085*y-.054*z*z,.165*z);
        P a=r+V(-.157,.20-.066*y,.080*z);
        P d=V(-.779+.151*z*z+.105*y+.069*noise(i),.218+.08*noise(i+16)-.31*y+wind,.207*z);
        P b=tint(a,d,.64)+V(-.11,.092+.046*wind,.033*z);
        quill(r,a,b,d,Z+.28f*Y*z,Y,.11f,.059f,DOVE,IVORY,PLUME,19);
    }
    for(int s=-1;s<=1;s+=2){
        loop(i,7){
            f w=i/6.f;
            P r=V(.111-.01*w,-.038-w*.134,(.300-.056*w)*s);
            P d=V(-.369-.081*w+.025*noise(i),-.031-.256*w+.056*fluff,(.235-.058*w)*s);
            quill(r,r+V(-.185,-.016,.096*s),d+V(.122,-.028,.072*s),d,Y,Z*s,.052,.026,SNOW,IVORY,PLUME,13);
        }
        eye(s);
    }
    bill();
}
