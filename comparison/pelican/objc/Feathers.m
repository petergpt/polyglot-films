// A vane follows a cubic rachis. A varying transverse plane gives the
// feather its twist, a second radius gives it a gently ridged section.
static void quill(Sculpture *sc,V base,V b,V c,V tip,V w0,V w1,float radius,float depth,V colour,int mat,int seed,int level){
    int n=level==2?25:level==1?16:9,m=level==2?18:level==1?12:8;
    Grid strip=[sc patch:n by:m];Stop shaft[n+1];
    float asym=.82f+.21f*h(seed+18);
    float length=mag(tip-base);
    V prev={0,0,0};
    F(i,n+1){
        float u=.5f-.5f*C(PI*i/(float)n);
        V p=bez(base,b,c,tip,u);
        V axis=unit(bez(base,b,c,tip,u+.003f)-bez(base,b,c,tip,u-.003f));
        V w=mix(w0,w1,u);w=unit(w-axis*dot(w,axis));
        if(i>0&&dot(w,prev)<0)w=-w;prev=w;
        V normal=unit(cross(w,axis));
        if(dot(normal,Z)<0)normal=-normal;
        float shape=powf(MX(.0002f,S(PI*(u*.84f+.16f))),level==2?.415f:.304f)*(1+.10f*S(PI*(u-.47f)));
        float width=radius*shape*sqrtf(step(-.008f,.316f,u));
        float thick=depth*shape*sqrtf(step(-.016f,.18f,u));
        V color=colour*(.84f+.165f*step(.012f,.56f,u));
        if(mat==Flight)color=mix(rgb(0x3c3f50),colour,step(.01f,.73f,u));
        F(j,m+1){
            float th=TAU*j/m,cs=C(th),sn=S(th);
            float nick=level==2?.033f*step(.38f,.92f,u)*sq(S(u*61+seed+.3f*cs)):0;
            float edge=cs*(cs>0?asym:1)*(1-nick);
            float bend=(sn+.34f*pow4(1-A(cs))-.21f*sq(cs));
            V q=p+w*(edge*width)+normal*(thick*bend);
            float lit=.968f+.051f*(1-A(cs))+.021f*S(12*u+cs*5+seed);
            V tint=color*lit;
            if(mat==Flight)tint+=v(25,26,27)*peak(cs,.08f)*step(.95f,.42f,u)+v(9,15,23)*pow4(A(cs));
            put(sc,strip,i,j,q,tint,mat);
            sc->nodes[strip.start+i*(m+1)+j].uv=v(u*length*64.f+h(seed)*11,cs,radius*85.f);
        }
        shaft[i]=(Stop){p+normal*thick*1.34f,mat==Flight?rgb(0x82766e):rgb(0xfff6da),(.0009f+.0029f*(1-u))*shape};
    }
    [sc finish:strip closed:YES];
    if(level==2)tube(sc,shaft,n,5,Y,mat==Flight?Leather:Silk);
}
typedef struct{Pose a;int e;float fan;} Wing;
static V wingPoint(Wing wing,float u,float q,float height){
    Pose a=wing.a;int e=wing.e;
    float t=a.t,wind=a.wind;
    // At rest the wrist doubles back and the entire arm cups the flank.
    V foldTop[]={{.137,2.801,.299},{-.164,3.043,.413},{-.526,3.132,.413},{-.973,3.09,.392},{-1.469,2.949,.305}};
    V foldBottom[]={{.04,2.561,.385},{-.37,2.347,.493},{-.926,2.307,.443},{-1.384,2.362,.374},{-1.723,2.52,.285},{-2.011,2.7,.221},{-2.169,2.88,.147}};
    V folded=mix(path(foldTop,u),path(foldBottom,u),q);
    folded+=v(-.037f,-.04f,.163f+.087f*S(PI*u))*S(PI*q);
    folded.y+=.068f*S(2*a.beat+.74f)*u*u+.03f*S(16*t-6*u)*pow4(u);
    V nearTop[]={{.12,2.838,.305},{-.055,3.154,.906},{-.488,3.519,1.595},{-.828,3.666,2.081},{-1.133,3.75,2.384}};
    V nearBottom[]={{-.848,2.379,.534},{-1.324,2.428,.929},{-1.958,2.534,1.343},{-2.344,2.646,1.716},{-2.575,2.73,2.097},{-2.688,3.08,2.492},{-2.573,3.569,2.823},{-2.146,4.014,3.096},{-1.53,4.188,3.235}};
    V farTop[]={{.12,2.821,.301},{-.087,3.356,.812},{-.249,3.926,1.284},{-.391,4.317,1.651},{-.502,4.506,1.881}};
    V farBottom[]={{-.819,2.647,.741},{-1.275,2.934,.994},{-1.734,3.472,1.219},{-1.97,3.89,1.492},{-2.087,4.263,1.726},{-2.125,4.77,1.874},{-1.905,5.235,2.119},{-1.368,5.485,2.416},{-.475,5.533,2.69}};
    V leading=e>0?path(nearTop,u):path(farTop,u);
    V trailing=e>0?path(nearBottom,u):path(farBottom,u);
    V open=mix(leading,trailing,q)+v(-.031,.022,.157)*S(PI*q);
    float curl=S(11.1f*t-2.1f*u-1.76f*q);
    float sway=e>0?(.037f+.127f*S(7.65f*(t-3.5f)-.6f*u)):(.074f-.047f*S(7.65f*(t-3.5f)-.7f*u));
    V root=v(.12,2.821,.301);
    open=root+around(open-root,X,sway);
    open.y+=.043f*q*curl*(.28f+u);
    open.x+=.060f*q*wind*S(11*t-4*u);
    // Tips are the last to open and the last to tuck in.
    float clock=t-(e>0?.053f:-.029f)-u*.057f-q*.063f;
    float s=pulse(2.973f,3.421f,3.927f,4.71f,clock);
    V p=mix(folded,open,s);
    p.y+=.26f*S(s*PI)*u;
    p.z+=.12f*S(s*PI)*u;
    p.z+=height;
    p.z*=e;
    return p+a.hip;
}
static void wing(Sculpture *sc,Pose a,int e){
    Wing w={a,e,a.open};Grid bone=[sc patch:38 by:28];
    // Round, substantial upper arm; membrane disappears beneath the vanes.
    F(i,39)F(j,29){
        float u=1.f*i/38,th=TAU*j/28,q=.307f*(1-C(th));
        float thick=.087f*powf(MX(.0001f,S(PI*u)),.4f);
        V p=wingPoint(w,u,q,S(th)*thick);
        put(sc,bone,i,j,p,mix(ivory,soft,step(.03f,.47f,q)),Down);
    }[sc finish:bone closed:YES];
    // Sweep of the scapular margin.
    Stop leading[35];
    F(i,35){
        float k=i/34.f;float r=.011f+.069f*sqrtf(S(PI*k*.994f));
        leading[i]=(Stop){wingPoint(w,k,.093f,0),ivory,r};
    }
    tube(sc,leading,35,12,Z,Down);
    F(row,4){
        int n=(int[]){24,20,17,13}[row];
        F(i,n){
            int seed=317*row+34*i+343;
            float u=i/(float)(n-1);
            if(!row)u=i<13?.552f*i/13:.552f+.448f*(i-13)/10;
            float begin=(float[]){.042,.065,.017,.016}[row];
            float end=(float[]){.993,.687,.483,.318}[row];
            end+=.043f*(h(seed)-.5f);
            float su=MN(.948f,u*.827f+.102f),eu=u;
            if(row){su=u*.897f+.057f;eu=.014f+u*.964f;}
            BOOL primary=!row&&i>=13;
            if(primary)begin=.181f;
            float phase=h(seed+4)*6.282f;
            float bend=(.01f+.027f*a.wind)*S(a.t*23-u*11+phase*.38f);
            float offset=(.032f*row+.044f)*(e<0?-.94f:1.f);
            float depth=primary?.019f:row?.028f:.029f;
            float r=primary?lin(.100f,.133f,w.fan):row?.113f-.009f*row:.104f;
            r*=.918f+.17f*h(seed+53);
            float sign=e>0?1:-1;
            V root=wingPoint(w,su,begin,offset*.075f);
            V b=wingPoint(w,lin(su,eu,.28f),lin(begin,end,.34f),offset+(e>0?.064f:-.082f));
            V c=wingPoint(w,lin(su,eu,.65f),lin(begin,end,.67f),offset+(e>0?.058f:-.078f));
            V tip=wingPoint(w,eu,end,offset*.88f+.012f*h(seed+5));
            b.y+=w.fan*.072f*S(u*3.3f); c.y+=w.fan*(.093f+.021f*S(8*a.t+3*u));
            tip.y+=bend;tip.z+=e*bend;
            V x0=unit(wingPoint(w,su+.009f,begin,0)-wingPoint(w,su-.009f,begin,0));
            V x1=unit(wingPoint(w,eu+.009f,end,0)-wingPoint(w,eu-.009f,end,0));
            V base=mix(v(216,220,218),pearl,.58f+.36f*h(seed+8));
            if(row==1&&i>n-6)base=mix(rgb(0xd9d9cf),rgb(0xffeed5),h(seed+6));
            if(primary)base=mix(rgb(0x16192b),rgb(0x323648),h(seed+12));
            if(primary){
                // Extra separation and an upturned outer finger.
                tip.x+=w.fan*.057f*S(i*1.77f);
                tip.y+=w.fan*(.042f*S(i*2.64f)+.026f*sq(u));
            }
            quill(sc,root,b,c,tip,x0,x1,r,depth,base,primary?Flight:Down,seed,primary?2:1);
        }
    }
    // Small leading-edge coverts overlap the wrist from the inside out.
    F(i,24){
        float s=i/24.f;
        float k=.07f+.88f*s;
        float shift=(e>0?1:-1);
        V p=wingPoint(w,k-.041f,.093f,0);
        V b=wingPoint(w,k-.017f,.012f,.083f*shift);
        V c=wingPoint(w,k+.018f,.083f,.186f*shift);
        V q=wingPoint(w,k+.026f,.176f+.044f*h(i+73),.115f*shift);
        V transverse=unit(wingPoint(w,k+.017f,.12f,0)-wingPoint(w,k-.017f,.12f,0));
        quill(sc,p,b,c,q,transverse,transverse,.080f,.035f,mix(cream,pearl,.77f+.23f*h(i+114)),Down,i+211,1);
    }
}
static void tail(Sculpture *sc,Pose a){
    F(i,14){
        float k=i/6.5f-1;
        float wave=.049f*S(2*a.beat-.5f)+a.wind*.094f*S(22*a.t+4*k);
        V p=v(-1.168,2.745,.211*k)+a.hip;
        V tip=v(-2.204+.21*k*k,2.905+wave-.113*k*k+.165*a.wind,.345*k)+a.hip;
        quill(sc,p,mix(p,tip,.4f)-Y*.12f,mix(p,tip,.73f)-Y*.081f,tip,Z,Z+Y*k*.2f,.087f,.049f,ivory,Down,91+i,1);
    }
}

// A flush of colour connecting the orbital skin with the upper mandible.
static V cheek(float x,float y,float e,float extra){
    float z=.402f*sqrtf(MX(.0001f,1-sq((x-.364f)/.546f)-sq((y-3.945f)/.432f)));
    return v(x,y,(z+extra)*e);
}
static void mask(Sculpture *sc,Pose a,int e){
    Grid patch=[sc patch:34 by:22];
    F(i,35)F(j,23){
        float u=i/34.f,k=j/22.f;
        float x=lin(.478f,.869f,u)-.059f*S(PI*k)*S(PI*u);
        float bottom=lin(3.956f,3.639f,step(.012f,.64f,u));
        float top=lin(3.953f,4.121f,step(0,.69f,u));
        float y=lin(bottom,top,k);
        V p=cheek(x,y,e,.011f);
        V color=mix(rgb(0xfa9a35),rgb(0xffcd58),k);
        color=mix(v(242,219,176),color,step(.08f,.29f,u));
        put(sc,patch,i,j,head(a,p),color,Beak);
    }[sc finish:patch closed:NO];
    Stop cheekline[28],lip[28];
    F(i,28){
        float u=i/27.f,x=.593f+.342f*u;
        float y=lineY(x)-.024f-.031f*peak(u-.174f,.196f);
        float r=.003f+.016f*step(.07f,.669f,u);
        V p=cheek(x,y,e,.011f);
        p.z=e*MX(A(p.z),widthAt(x)*.989f);
        cheekline[i]=(Stop){head(a,p),rgb(0x8d3624),r};
        V q=cheek(x,y-.021,e,.013f);
        q.z=e*MX(A(q.z),widthAt(x)*.985f);
        lip[i]=(Stop){head(a,q),rgb(0xffbe42),r*.77f};
    }
    tube(sc,cheekline,28,7,Y,Leather);tube(sc,lip,28,7,Y,Beak);
    for(int j=0;j<4;j++){
        float x=.596f+.038f*j,y=3.905f-.046f*j;
        V p=head(a,cheek(x,y,e,.012f));
        egg(sc,p,(V){.011,.009,.008},rgb(0xa84727),Beak,4);
    }
}
static void tuft(Sculpture *sc,Pose a){
    F(i,19){
        float k=(i-9)*.111f,j=h(i+356),sway=.018f*S(8*a.t+3*k)+.043f*a.wind*S(27*a.t+4*k);
        V root=v(.512,4.187-.119*k*k,.21*k);
        V p=v(.382,4.459-.123*k*k,.238*k),b=v(.109,4.443-.121*k*k+.045*a.crown,.323*k);
        V tip=v(-.167-.227*j-.105*a.wind,4.234+.175*j-.262*k*k+.158*a.crown+sway,.302*k+.039*(j-.5));
        quill(sc,head(a,root),head(a,p),head(a,b),head(a,tip),ry(Z,a.turn),ry(Z-k*.55f*Y,a.turn),.073f,.033f,mix(rgb(0xf2b758),ivory,.47f+j*.45f),Down,i,1);
    }
    F(i,7){
        float j=h(i+827),k=h(i+241)*2-1;
        V p=v(.415,4.266,.115*k);
        V b=v(.224,4.429+.11*j,.144*k);
        V c=v(.015,4.492+.032*j,.189*k);
        V tip=v(-.126-.327*j,4.407+.109*a.wind+.041*S(16*a.t+i*.7f),.21*k);
        quill(sc,head(a,p),head(a,b),head(a,c),head(a,tip),Z,Z,.039f,.016f,mix(cream,ivory,j),Silk,i+48,1);
    }
}
static void ruff(Sculpture *sc,Pose a,int e){
    // Auricular feathers grow back from below the eye, breaking up the
    // silhouette where the head meets the curve of the nape.
    F(row,2)F(i,14){
        int seed=193+i+row*137;
        float k=i/13.f,f=h(seed),z=h(seed+511);
        float x=.484f-.171f*row+.122f*S(PI*k)+.046f*(z-.5f),y=3.659f+.652f*k;
        V root=cheek(x,y,e,-.054f),b=cheek(x-.123f,y-.039f,e,.061f-row*.035f);
        V c=cheek(x-.271f,y-.129f*(1-k),e,.016f-row*.015f);
        V tip=v(.145f-.192f*k-.214f*row-.103f*f,3.537f+.742f*k-.093f*S(k*PI)+.034f*z,(.296f-.157f*sq(2*k-1)-.046f*row)*e);
        tip.y+=.025f*a.wind*S(a.t*25+4*k);
        V shade=mix(ivory,pearl,f);
        if(k>.78)shade=mix(shade,rgb(0xffda8c),(k-.78f)*2.5f);
        quill(sc,head(a,root),head(a,b),head(a,c),head(a,tip),Y,Y+.24f*X,.047f+.014f*f,.018f,shade,Down,seed,1);
    }
    // Round the edge of the cheek with a short fan of fine contour feathers.
    F(i,19){
        float k=i/18.f,q=h(917+i),j=h(78+i);
        float x=.544f+.057f*S(PI*k),y=3.764f+.554f*k;
        V r=cheek(x,y,e,-.018f);
        V b=cheek(x-.047f,y-.012f,e,.029f);
        V c=cheek(x-.112f,y-.032f,e,.042f);
        V end=cheek(x-.199f-.071f*q,y-.06f+.055f*j,e,.028f);
        quill(sc,head(a,r),head(a,b),head(a,c),head(a,end),Y,Y,.035f,.012f,mix(v(249,230,190),pearl,j),Down,729+i,0);
    }
    F(i,23){
        float k=i/22.f,j=h(i+178),r=h(21*i+526);
        float u=.541f+.286f*k;
        V p=bodyPoint(u,.51f*e,-.017f);
        V q=bodyPoint(u+.019f,.283f*e,.014f);
        V b=bodyPoint(u-.01f,.106f*e,.019f);
        V end=b+v(-.038-.065*j-.094*a.wind,-.053+.058*r+.06*a.wind*S(19*a.t+8*k),.034*r*e);
        quill(sc,neck(a,p),neck(a,q),neck(a,b),neck(a,end),Y,Y,.043f,.018f,mix(soft,ivory,r),Down,78+i,0);
    }
    // Short contour plumage on the breast and under the tail.
    F(row,7)F(i,22){
        int seed=row*137+i+927;float k=(i+h(seed)*.7f)/22.f;
        float u=.323f+.071f*row+.018f*h(seed+955);
        float angle=e*(.36f+.15f*(h(seed+51)-.5f)+2.78f*k);
        V p=bodyPoint(u,angle,-.023f),b=bodyPoint(u-.035f,angle+.05f*e,.015f);
        V q=bodyPoint(u-.065f,angle+.055f*e,.004f);
        V tip=bodyPoint(u-.099f,angle+.021f*e,.005f+.018f*a.wind*h(seed+53));
        V w0=unit(bodyPoint(u,angle+.08f,.0f)-bodyPoint(u,angle-.08f,.0f));
        V w1=unit(bodyPoint(u-.097f,angle+.08f,0)-bodyPoint(u-.097f,angle-.08f,0));
        quill(sc,neck(a,p),neck(a,b),neck(a,q),neck(a,tip),w0,w1,.066f+.018f*h(seed+34),.008f,mix(rgb(0xeae5d6),pearl,h(seed+945)),Down,seed,0);
    }
}
