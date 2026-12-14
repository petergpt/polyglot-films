// The three long toes share a membrane. Everything below the hock is
// solved backwards from the pedal, including the pitch of the toes.
static V toePoint(float t,int e,float finger,float u){
    float end=.345f-.083f*A(finger)-.051f*finger-.042f*sq(S(PI*finger));
    float roll=step(.533f,1,u);
    float x=lin(-.105f,end,u);
    float y=.054f+.049f*step(.139f,0,u)-roll*(.104f+.077f*finger)-.018f*sq(S(PI*finger))+.004f*S(TAU*u);
    return pedalLocal(t,e,x,y,finger*(.048f+.135f*u));
}
static void foot(Sculpture *sc,Pose a,int e){
    Grid web=[sc patch:18 by:26];
    F(i,19)F(j,27){
        float finger=j/13.f-1,u=i/18.f;
        V c=mix(rgb(0xe94d22),rgb(0xffbf39),step(-.08f,1,u));
        c=mix(c,rgb(0xfa732a),sq(S(finger*PI)));
        put(sc,web,i,j,toePoint(a.t,e,finger,u),c,Beak);
    }[sc finish:web closed:NO];
    for(int j=-1;j<=1;j++){
        Stop toe[19];
        F(i,19){
            float u=i/18.f;
            toe[i]=(Stop){toePoint(a.t,e,j,u),mix(rgb(0xff9b2a),rgb(0xdf4d20),step(.58f,1,u)),lin(.038f,.017f,u)};
        }
        tube(sc,toe,19,9,Y,Beak);
        V tip=toe[18].p;
        egg(sc,tip,(V){.018,.019,.017},rgb(0xffb635),Beak,6);
        curve(sc,tip,tip+X*.027f,tip+v(.032,-.018,0),tip+v(.025,-.028,0),.012f,.002f,rgb(0x9b482a),Leather,6,6);
    }
    V ankle=pedalLocal(a.t,e,-.113f,.121f,0);
    oval(sc,ankle+v(.032,-.035,0),X*.105f,Y*.061f,Z*.094f,rgb(0xff8626),Beak,10);
    curve(sc,ankle,ankle+v(-.092,-.018,.033*e),ankle+v(-.131,-.089,.067*e),ankle+v(-.125,-.154,.077*e),.052,.012,rgb(0xff9527),Beak,13,9);
}
static void leg(Sculpture *sc,Pose a,int e){
    float x=C(a.beat)*e,y=-S(a.beat)*e;
    V hip=v(-.386,2.337,.326*e)+a.hip*.68f;
    V knee=v(.037+.216*x+.126*y,1.897+.124*y,.357*e)+a.hip*.41f;
    V ankle=pedalLocal(a.t,e,-.113f,.121f,0);
    V d=ankle-knee;float D=mag(d),tibia=.664f,tarsus=.696f;
    float k=(D*D+sq(tibia)-sq(tarsus))/(2*D);
    V backward=unit(cross(d,Z));
    V hock=knee+unit(d)*k+backward*sqrtf(MX(.00001f,sq(tibia)-k*k));
    hock.z+=.012f*e;
    V ex=unit(knee-hip),ey=unit(cross(Z,ex)),ez=cross(ex,ey);
    V crease=unit(hock-knee),leg=unit(ankle-hock);
    oval(sc,mix(hip,knee,.469f),ex*(mag(knee-hip)*.56f+.092f),ey*.214f,ez*.198f,soft,Down,18);
    oval(sc,mix(knee,hock,.177f),crease*.267f,unit(cross(crease,Z))*.143f,Z*.139f,ivory,Down,15);
    // The short trousers are feathered where they overlap the knee.
    F(i,18){
        float th=TAU*i/18;
        V d=ey*C(th)+ez*S(th),w=ey*S(th)-ez*C(th);
        float length=mag(knee-hip),r=h(i+319);
        V p=hip+ex*(length*.23f)+d*.163f;
        V b=hip+ex*(length*.50f)+d*(.237f+.024f*r);
        V c=hip+ex*(length*.72f)+d*.203f;
        V tip=hip+ex*(length*(.88f+.132f*r))+d*.151f;
        quill(sc,p,b,c,tip,w,w,.062f,.012f,mix(soft,ivory,r),Down,i+781,0);
    }
    Stop shin[]={
        {knee,ochre,.114f},{mix(knee,hock,.31),rgb(0xdd5a21),.088f},
        {mix(knee,hock,.62),ochre,.064f},{mix(knee,hock,.88),rgb(0xf58c23),.064f},
        {hock,rgb(0xf57b21),.074f},{mix(hock,ankle,.14),rgb(0xff992e),.062f},
        {mix(hock,ankle,.61),rgb(0xf89223),.049f},{mix(hock,ankle,.90),ochre,.058f},
        {ankle,ochre,.07f}
    };
    tube(sc,shin,9,16,Z,Beak);
    egg(sc,hock,(V){.081,.079,.074},rgb(0xff8725),Beak,11);
    egg(sc,ankle,(V){.073,.061,.072},ochre,Beak,10);
    F(i,8){
        float u=.094f+.109f*i;
        torus(sc,mix(hock,ankle,u),leg,.050f+.079f*sq(u-.55f),.0043f,rgb(0xe67926),Beak,12,5);
    }
    // Short overlapping scutes on the front of the shank.
    V outward=unit(cross(leg,Z));if(outward.x<0)outward=-outward;
    F(i,10){
        float u=.146f+.074f*i;
        float radius=.046f+.074f*sq(u-.55f);
        V p=mix(hock,ankle,u)+outward*(radius-.009f);
        oval(sc,p,leg*.034f,Z*(radius*.78f),outward*.016f,rgb(0xffa02e),Beak,6);
    }
    foot(sc,a,e);
}
