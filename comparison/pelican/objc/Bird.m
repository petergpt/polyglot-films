// Gulliver. All the geometry is rebuilt from joint coordinates at the
// requested time, including the slip of the vane tips in a crosswind.
static const V ivory={251,244,223},soft={236,231,210},pearl={255,249,235},ochre={246,144,38},pepper={39,37,50};
typedef struct {
    float t,beat,open,gasp,proud,startle,pitch,turn,wind,blink,crown;
    V hip,head;
} Pose;
static Pose act(float t){
    float p=cadence(t)-.78f;
    float startle=pulse(2.93f,3.27f,3.57f,4.32f,t);
    float gust=pulse(2.91f,3.37f,3.89f,4.94f,t);
    float proud=step(4.23f,5.18f,t);
    float blink=0;
    float blinks[]={.84f,2.31f,3.14f,4.62f,5.77f};
    F(i,5){
        float d=t-blinks[i];blink=MX(blink,pulse(-.058f,.007f,.023f,.111f,d));
    }
    float bob=.033f*S(p*2+.38f);
    float look=pulse(.32f,1.04f,1.34f,1.89f,t);
    Pose a={
        .t=t,.beat=p,.open=gust,.gasp=pulse(3.07f,3.36f,3.6f,4.02f,t),
        .proud=proud,.wind=pulse(2.93f,3.39f,3.95f,4.98f,t),.startle=startle,
        .pitch=.018f+.037f*S(2*p+.6f)-.068f*look-.146f*startle+.216f*proud+.054f*peak(t-5.14f,.26f),
        .turn=-.167f*look-.14f*startle+.015f*S(p),
        .blink=blink,
        .crown=.28f+.16f*S(10*t)+.52f*gust,
        .hip=v(.032f*S(p)+.071f*startle,bob*.48f+.062f*gust,.052f*C(p)+.13f*gust*S(9*t)),
        .head=v(.046f*C(p+.4f)-.06f*look-.216f*startle-.128f*proud,bob+.063f*look+.115f*proud-.145f*startle+.072f*gust*S(11*t-1),.052f*C(p+.6f)+.171f*gust*S(9*t-.65f))
    };
    return a;
}
static V head(Pose a,V p){
    V center=v(.41,3.943,0);
    return center+ry(rz(p-center,a.pitch),a.turn)+a.head;
}
static V neck(Pose a,V p){
    float s=step(2.91,3.97,p.y);
    V adjusted=p+a.hip*step(1.982,2.52,p.y);
    return mix(adjusted,head(a,p),s);
}
typedef struct {float x,y,a,b,w;} Profile;
static const Profile whiteShape[]={
    {-1.82,2.74, -1.82,2.735,.004},
    {-1.54,2.92, -1.615,2.526,.31},
    {-1.21,3.052,-1.322,2.23,.485},
    {-.829,3.115,-.89,2.069,.573},
    {-.57,3.122,-.527,2.044,.586},
    {-.387,3.151,-.20,2.071,.561},
    {-.287,3.21,.083,2.177,.498},
    {-.258,3.315,.334,2.4,.419},
    {-.269,3.464,.456,2.693,.351},
    {-.247,3.646,.441,3.009,.303},
    {-.189,3.827,.349,3.317,.279},
    {-.098,4.026,.367,3.571,.29},
    {.068,4.172,.439,3.704,.312},
    {.272,4.205,.48,3.767,.23},
    {.475,3.993,.484,3.819,.05}
};
static V bodyPoint(float u,float th,float offset){
    #define NF ((int)(sizeof(whiteShape)/sizeof(Profile)))
    float x=sat(u)*(NF-1);int i=MN(floorf(x),NF-2);
    Profile a=whiteShape[i?i-1:i],b=whiteShape[i],c=whiteShape[i+1],d=whiteShape[i<NF-2?i+2:i+1];
    V upper=cat(v(a.x,a.y,a.w),v(b.x,b.y,b.w),v(c.x,c.y,c.w),v(d.x,d.y,d.w),x-i);
    V lower=cat(v(a.a,a.b,a.w),v(b.a,b.b,b.w),v(c.a,c.b,c.w),v(d.a,d.b,d.w),x-i);
    V center=mix(upper,lower,.5f);float width=center.z;center.z=0;
    V e=(upper-lower)*.5f;
    return center+(e+unit(e)*offset)*C(th)+Z*((width+offset)*S(th));
}
static void keel(Sculpture *sc,Pose a){
    Grid g=[sc patch:64 by:72];
    F(i,65)F(j,73){
        float u=i/64.f,th=TAU*j/72;
        V p=bodyPoint(u,th,0);
        float belly=step(2.59f,2.11f,p.y);
        V col=mix(pearl,soft,belly*.7f);
        col=mix(col,v(209,210,204),step(3.15f,3.75f,p.y)*step(-.09f,.31f,p.x)*.87f);
        put(sc,g,i,j,neck(a,p),col,Down);
    }[sc finish:g closed:YES];
    V ex=ry(rz(X,a.pitch),a.turn),ey=ry(rz(Y,a.pitch),a.turn),ez=ry(Z,a.turn);
    oval(sc,head(a,v(.364,3.945,0)),ex*.546f,ey*.432f,ez*.402f,ivory,Down,38);
}
static void eye(Sculpture *sc,Pose a,int e){
    V basis=unit(v(.405,.067,.908*e)),right=unit(cross(Y,basis))*(float)e,up=unit(cross(basis,right))*(float)e;
    V ex=ry(rz(right,a.pitch),a.turn),ey=ry(rz(up,a.pitch),a.turn),ez=ry(rz(basis,a.pitch),a.turn);
    V center=head(a,v(.661,4.042,.313*e));
    V ocean=rgb(0x68aaa6),edge=rgb(0xb8542d);
    oval(sc,center-ez*.012f,ex*.176f,ey*.161f,ez*.069f,rgb(0xf6b857),Beak,16);
    oval(sc,center+ez*.008f,ex*.155f,ey*.147f,ez*.065f,ocean,Silk,16);
    V eyeball=center+ez*.026f;
    float radius=.127f;
    float look=-.28f*pulse(.44f,.82f,1.31f,1.55f,a.t)-.66f*pulse(3.05f,3.29f,3.53f,3.92f,a.t);
    V aim=unit(ez+ex*(.177f+look)+ey*(-.061f+.093f*S(a.t*4)-a.startle*.118f));
    V hor=unit(cross(ey,aim))*(float)e,ver=unit(cross(aim,hor))*(float)e;
    float iris=.755f+.044f*a.startle;
    Grid globe=[sc patch:97 by:108];
    F(i,98)F(j,109){
        float r=.0001f+i*2.23f/97,th=TAU*j/108,u=r/iris;
        V d=aim*C(r)+(hor*C(th)+ver*S(th))*S(r);
        V c=mix(rgb(0xe0f8e6),rgb(0xffeed0),step(-.9f,.7f,-dot(d,ey)));
        float value=.67f-.34f*S(th)+.18f*S(37*th+.4f)+.09f*S(25*th);
        V ring=mix(rgb(0x61331a),rgb(0xffb333),value);
        c=mix(c,v(26,30,37),step(1.091f,1.053f,u));
        c=mix(c,ring,step(.952f,.91f,u));
        c=mix(c,v(9,13,19),step(.729f,.7f,u));
        put(sc,globe,i,j,eyeball+radius*d,c,Eye);
    }[sc finish:globe closed:YES];
    float lid=1-a.blink;
    for(int side=-1;side<=1;side+=2){
        Grid skin=[sc patch:36 by:12];Stop edgePath[37];
        F(i,37){
            float x=-1.34f+i*(2.68f/36);
            float start=(side>0?(1.00f+.31f*a.startle-.17f*a.proud):(-.96f-.24f*a.startle+.076f*a.proud))*lid;
            start+=-.025f-.06f*S(x)*a.proud;
            F(j,13){
                float q=j/12.f,latitude=lin(start,side*1.77f,q);
                float r=radius+.008f-.011f*step(.27f,1,q);
                V p=eyeball+r*(ex*S(x)+(ey*S(latitude)+ez*C(latitude))*C(x));
                V c=mix(ocean,v(52,85,85),step(.39f,0,q));
                if(!j)edgePath[i]=(Stop){p,rgb(0x32282c),(.004f+.007f*C(x))*(side>0?1:.5f)};
                put(sc,skin,i,j,p,c,Silk);
            }
        }[sc finish:skin closed:NO];
        tube(sc,edgePath,37,6,ey,Leather);
    }
    F(i,2){
        V d=unit(aim+hor*(i?.24f:-.17f)+ver*(i?.07f:.31f));
        float r=i?.008f:.018f;
        if(a.blink<.55f)oval(sc,eyeball+d*(radius+.001f),hor*r,ver*r,d*r*.24f,rgb(0xfffcdf),Unlit,6);
    }
    // Short raised tuft over the orbital crescent.
    V brow=head(a,v(.635,4.205+.051*a.startle,.262*e));
    oval(sc,brow,ex*.146f+ey*(.045f*a.startle-.026f*a.proud),ey*.041f,ez*.077f,rgb(0xffedba),Down,12);
}
static float gape(Pose a,float x){return a.gasp*.124f*step(.75f,2.69f,x);}
static float lineY(float x){
    float u=(x-.58f)/2.02f;
    return 3.927f-.279f*u-.027f*S(PI*u)+.035f*peak(u-.011f,.064f)-.041f*step(.93f,1,u);
}
static float widthAt(float x){
    float u=sat((x-.57f)/2.05f);
    return (.27f-.159f*powf(u,.76f))*(1-.91f*step(.905f,1,u));
}
static void bill(Sculpture *sc,Pose a){
    // Flexible gular sac. Fibres bunch at the hinge and stretch to the tip.
    Grid pouch=[sc patch:70 by:48];
    F(i,71){
        float u=i/70.f,x=.171f+2.416f*u;
        float base=lineY(x)-.042f-.124f*step(.852f,.12f,x)-gape(a,x);
        float depth=.614f*powf(MX(.0001f,S(PI*powf(u,.777f))),.767f)*(1.12f-.47f*u);
        depth+=(a.gasp*.159f+.045f*S(2*a.beat-.77f)+.043f*S(25*a.t-6*u)*a.wind-.045f*a.proud)*S(PI*u);
        float w=widthAt(x)*(.64f+.36f*step(.16f,.66f,x));
        F(j,49){
            float m=j/48.f,phi=PI*m,s=S(phi),z=C(phi),side=A(z);
            float ridge=S(42*phi+1.9f*S(5*u))*S(PI*u);
            V q=v(x,base-depth*(s+.004f*ridge*s),w*z*(1+.34f*s+.008f*ridge+.18f*a.gasp*s));
            V col=mix(rgb(0xf57428),rgb(0xffb62e),step(.06f,.8f,s));
            col=mix(col,rgb(0xff7236),step(.76f,1,s)*.74f);
            col=mix(col,rgb(0xe16933),.64f*step(.83f,.24f,x));
            col+=v(9,12,6)*ridge;
            put(sc,pouch,i,j,head(a,q),col,Beak);
            sc->nodes[pouch.start+i*49+j].uv=v(u,m*279,-1);
        }
    }[sc finish:pouch closed:NO];
    Grid upper=[sc patch:74 by:36];
    F(i,75){
        float u=i/74.f,x=.559f+2.067f*u,w=widthAt(x);
        float top=(.186f-.108f*u+.055f*peak(u-.163f,.122f))*step(1,.944f,u);
        F(j,37){
            float phi=TAU*j/36,cs=C(phi),sn=S(phi);
            float y=lineY(x)+top*MX(0,sn)-.029f*MX(0,-sn)+.029f*peak(cs,.169f)*MX(0,sn);
            y-=.014f*step(.964f,1,u);
            V c=mix(rgb(0xfa8c28),rgb(0xffc946),step(.02f,.95f,sn));
            c=mix(c,rgb(0xec592e),step(.83f,.98f,u)+.19f*peak(u-.17f,.064f));
            if(sn<-.05f)c=mix(c,rgb(0x8e3524),.43f);
            put(sc,upper,i,j,head(a,v(x,y,w*cs)),c,Beak);
        }
    }[sc finish:upper closed:YES];
    for(int e=-1;e<=1;e+=2){
        Stop smile[65],lip[65],bone[65],golden[65];
        F(i,65){
            float u=i/64.f,x=.562f+2.032f*u;
            float y=lineY(x),w=widthAt(x);
            float r=step(-.02f,.04f,u)*step(1.04f,.93f,u);
            smile[i]=(Stop){head(a,v(x,y-.023f,w*e*.991f)),rgb(0x75231d),.023f*r};
            lip[i]=(Stop){head(a,v(x,y-.003f,w*e)),rgb(0xffb131),.011f*r};
            bone[i]=(Stop){head(a,v(x,y-.045f-gape(a,x),w*e)),rgb(0xffca53),.021f*r};
            golden[i]=(Stop){head(a,v(x,y+.018f,w*.997f*e)),rgb(0xffd56b),.004f*r};
        }
        tube(sc,smile,65,9,Y,Leather);
        tube(sc,lip,65,7,Y,Beak);
        tube(sc,bone,65,10,Y,Beak);
        tube(sc,golden,65,5,Y,Beak);
        // The small nostril is a tapered recess in the orange upper ramus.
        Stop nose[14];
        F(i,14){
            float u=i/13.f;
            V p=bez(v(.924,3.981,.197*e),v(.984,3.994,.189*e),v(1.04,3.974,.186*e),v(1.092,3.96,.177*e),u);
            nose[i]=(Stop){head(a,p),rgb(0x813b24),.015f*sqrtf(MX(.001f,S(PI*u)))*(1.27f-u)};
        }
        tube(sc,nose,14,8,Y,Beak);
    }
    Grid lining=[sc patch:56 by:6];
    F(i,57)F(j,7){
        float u=i/56.f,x=.579f+2.013f*u;
        put(sc,lining,i,j,head(a,v(x,lineY(x)-.031f-gape(a,x),widthAt(x)*(j/3.f-1))),rgb(0x842e25),Leather);
    }[sc finish:lining closed:NO];
    Stop hook[23];
    F(i,23){
        float u=i/22.f;
        V p=bez(v(2.477,3.664,0),v(2.564,3.724,0),v(2.683,3.624,0),v(2.607,3.504,0),u);
        float r=.005f+.049f*step(-.18f,.28f,u)*step(1.11f,.49f,u);
        hook[i]=(Stop){head(a,p),mix(rgb(0xfb8636),rgb(0xb82b1e),u),r};
    }tube(sc,hook,23,16,Z,Beak);
}
#import "Feathers.m"
#import "Legs.m"
@interface Gulliver:NSObject
-(void)ride:(Sculpture *)sc at:(float)t;
@end
@implementation Gulliver
-(void)ride:(Sculpture *)sc at:(float)t{
    Pose a=act(t);
    keel(sc,a);tail(sc,a);tuft(sc,a);
    bill(sc,a);
    for(int e=-1;e<=1;e+=2){mask(sc,a,e);eye(sc,a,e);leg(sc,a,e);wing(sc,a,e);ruff(sc,a,e);}
}
@end
