// Pelican Express · Le grand départ
// @exposures 5
// Every draw in this file is a two-dimensional parametric grid. Columns:
// vertex shader / fragment shader / group / u,v subdivisions / copies / mode.
// @mesh quad coast 0 1 1 1 solid
// @mesh coach light 0 160 32 2 shadow
// @mesh coach light 1 128 12 20 shadow
// @mesh coach light 2 1 7 36 shadow
// @mesh coach light 3 64 18 8 shadow
// @mesh coach light 4 4 32 24 shadow
// @mesh coach light 5 36 22 28 shadow
// @mesh coach light 6 56 26 14 shadow
// @mesh coach light 7 96 14 6 shadow
// @mesh coach light 8 1 9 224 shadow
// @mesh coach light 9 8 13 36 shadow
// @mesh coach light 10 32 22 16 shadow
// @mesh coach light 11 24 12 12 shadow
// @mesh captain light 0 124 82 2 shadow
// @mesh captain light 1 96 60 5 shadow
// @mesh captain light 2 64 46 18 shadow
// @mesh captain light 3 36 26 14 shadow
// @mesh captain light 4 28 24 18 shadow
// @mesh captain light 5 35 12 2 shadow
// @mesh captain light 6 24 12 32 shadow
// @mesh plumes light 0 44 20 18 shadow
// @mesh plumes light 1 36 16 28 shadow
// @mesh plumes light 2 28 16 68 shadow
// @mesh plumes light 3 28 14 30 shadow
// @mesh plumes light 4 32 16 12 shadow
// @mesh plumes light 5 28 16 28 shadow
// @mesh plumes light 6 32 16 18 shadow
// @mesh plumes light 7 36 16 28 shadow
// @mesh plumes light 8 28 16 68 shadow
// @mesh plumes light 9 55 26 2 shadow
// @mesh fleece light 0 5 3 7180 solid
// @mesh fleece light 1 5 3 2694 solid
// @mesh fleece light 2 15 5 460 shadow
// @mesh fleece light 3 9 5 186 shadow
// @mesh fleece light 4 17 8 28 shadow
// @mesh surge pearl 0 232 94 1 solid
// @mesh surge pearl 1 49 17 47 glass
// @mesh surge pearl 2 1 1 1660 glass
// @mesh surge pearl 3 1 1 8324 glass
// @mesh surge pearl 4 1 1 164 glass
// @mesh quad grade 0 1 1 1 post

uniform int phase;
uniform float clockTime;
#define time (clockTime+.001327*(float(phase)-2.))
float transmittance(){
    if(phase==0)return 1.;
    if(phase==1)return 2./3.;
    if(phase==2)return 2./5.;
    return phase==3?2./7.:1./8.;
}
vec2 sensor(){
    vec2 jitter[5]=vec2[5](vec2(.31,-.19),vec2(-.19,-.308),vec2(.0),vec2(.19,.308),vec2(-.31,.19));
    return jitter[phase];
}
uniform int pass,group;
uniform ivec2 cells;
uniform vec2 size;
const float PI=3.14159265359,TAU=6.28318530718;
const vec3 X=vec3(1,0,0),Y=vec3(0,1,0),Z=vec3(0,0,1);
float sat(float x){return clamp(x,0.,1.);}
float sq(float x){return x*x;}
float ease(float a,float b,float x){return smoothstep(a,b,x);}
float gate(float a,float b,float c,float d,float x){return ease(a,b,x)*(1.-ease(c,d,x));}
float pulse(float center,float scale){return exp(-sq((time-center)/scale));}
float hash(float p){p=fract(.1031*p);p*=p+33.33;return fract((p+p)*p);}
float hash2(vec2 p){vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){
    vec2 f=fract(p),i=floor(p);f=f*f*(3.-2.*f);
    return mix(mix(hash2(i),hash2(i+X.xy),f.x),mix(hash2(i+Y.xy),hash2(i+vec2(1)),f.x),f.y);
}
float fbm(vec2 p){return .55*noise(p)+.27*noise(2.05*p+1.6)+.12*noise(4.07*p+3.8)+.06*noise(8.31*p);}
vec2 turn(vec2 p,float a){float c=cos(a),s=sin(a);return vec2(c*p.x-s*p.y,s*p.x+c*p.y);}
vec3 spin(vec3 p,float a){p.xy=turn(p.xy,a);return p;}
vec3 roll(vec3 p,float a){p.yz=turn(p.yz,a);return p;}
vec3 swivel(vec3 p,float a){p.xz=turn(p.xz,a);return p;}
vec3 bez(vec3 a,vec3 b,vec3 c,vec3 d,float u){float v=1.-u;return v*v*v*a+3.*u*v*(v*b+u*c)+u*u*u*d;}
vec3 tangent(vec3 a,vec3 b,vec3 c,vec3 d,float u){float v=1.-u;return 3.*(v*v*(b-a)+2.*u*v*(c-b)+u*u*(d-c));}

// The two sprockets use a common chain pitch. The cranks, road, wheels
// and chain all derive from one odometer in metres.
const float radius=.67, front=1.295,rear=-1.28;
const vec3 drive=vec3(-.216,.685,0);
const float ring=.2425,cog=.1649;
float travel(){return 4.77*time+.088*sin(2.45*time)-.17*ease(3.18,4.18,time);}
float wheel(){return -.26-travel()/radius;}
float crank(){return 2.913-travel()/radius*cog/ring;}
vec3 pedal(float s){return drive+vec3(.316*s*cos(crank()),.316*s*sin(crank()),s*.324);}
float pitchFoot(float s){return -.095+.18*sin(crank()-.7)*s+.08*pulse(3.43,.219);}
float fright(){return pulse(3.34,.255);}
float boast(){return ease(4.23,5.32,time);}
float lift(float delay){return gate(3.035,3.54,3.855,4.875,time-delay);}
float breeze(){return gate(2.975,3.255,3.87,4.76,time);}
float lean(){return .037*cos(crank())-.125*fright()+.086*pulse(3.87,.22)-.048*pulse(4.34,.19);}
float bounce(){return .023*sin(2.*crank()+1.)-.073*fright()+.059*pulse(3.67,.15);}
vec3 breast(){return vec3(-.692+.025*cos(crank()),2.362+bounce()*.57,0);}
vec3 bodyPoint(vec3 p){return breast()+roll(spin(p,.035+.03*sin(crank()*2.)-.08*fright()+.045*boast()),lean());}
float nod(){return -.113+.036*sin(crank()*2.-1.16)+.094*pulse(1.12,.33)-.215*fright()+.152*pulse(3.8,.265)+.218*boast();}
vec3 skull(){
    return vec3(.425+.037*sin(crank()-.52)-.198*fright()-.067*boast()+.028*breeze(),3.405+bounce()-.18*fright()+.104*boast()+.043*pulse(1.05,.22),1.11*lean());
}
float glance(){return .06+.135*gate(.42,.85,1.13,1.7,time)+.124*pulse(3.21,.23);}
vec3 headDir(vec3 p){return roll(swivel(spin(p,nod()),glance()),lean()*.56);}
vec3 headPoint(vec3 p){return skull()+headDir(p);}
float openBill(){return .015+.007*sin(2.*crank())+.113*pulse(3.415,.21)+.035*pulse(4.04,.115)+.019*pulse(1.29,.115);}
float eyeOpen(){return 1.-.963*max(max(pulse(.632,.061),pulse(2.185,.046)),max(pulse(3.263,.078),pulse(4.536,.063)));}

// One continuous volume from the keel of the chest through the S of
// the neck. Opposite sides of a rib can rise at different rates.
vec3 rib(int i,float f){
    vec3 b,a;float w;
    if(i<=0){b=vec3(-.601,1.816,0);a=b;w=.011;}
    else if(i==1){b=vec3(-1.133,1.925,0);a=vec3(-.075,1.939,0);w=.321;}
    else if(i==2){b=vec3(-1.634,2.24,0);a=vec3(.298,2.232,0);w=.512;}
    else if(i==3){b=vec3(-1.811,2.534,0);a=vec3(.409,2.516,0);w=.562;}
    else if(i==4){b=vec3(-1.576,2.774,0);a=vec3(.349,2.739,0);w=.495;}
    else if(i==5){b=vec3(-.887,2.905,0);a=vec3(.209,2.925,0);w=.371;}
    else if(i==6){b=vec3(-.454,2.925,0);a=vec3(.129,3.051,0);w=.251;}
    else if(i==7){b=vec3(-.393,3.128,0);a=vec3(.159,3.164,0);w=.235;}
    else if(i==8){b=vec3(-.237,3.343,0);a=vec3(.365,3.228,0);w=.252;}
    else {b=vec3(.175,3.522,0);a=vec3(.566,3.397,0);w=.222;}
    float c=cos(f*TAU),s=sin(f*TAU);
    vec3 p=mix(b,a,.5+.5*c)+Z*w*s;
    vec3 torso=bodyPoint(p-vec3(-.692,2.362,0.));
    if(i<=5)return torso;
    vec3 neck=skull()+roll(spin(p-vec3(.425,3.405,0.),nod()*.245),lean());
    return mix(torso,neck,ease(5.,9.,float(i)));
}
vec3 torso(float u,float v){
    float t=u*9.;int k=int(floor(t));t=fract(t);
    vec3 p=rib(k-1,v),a=rib(k,v),b=rib(k+1,v),q=rib(k+2,v);
    return bez(a,a+(b-p)/6.,b-(q-a)/6.,b,t);
}
// The push-in eases out as the camera arcs to the rider's right.
float sweep(){return .511*(1.-ease(-.13,2.82,time))+.074*gate(2.97,3.79,3.92,5.99,time)+.012;}
float pull(){return gate(2.56,3.64,3.96,5.28,time);}
float distanceCam(){return 7.52-.62*(1.-ease(0.,2.7,time))+.99*pull();}
vec3 focus(){return vec3(.054-.18*pull()+.113*(1.-ease(0.,2.3,time)),1.895+.242*pull()+.073*boast(),0.);}
vec3 eyeCam(){return focus()+vec3(sin(sweep())*distanceCam(),.158+.32*pull()-.376*(1.-ease(0.,2.327,time)),cos(sweep())*distanceCam());}
mat3 viewCam(){
    vec3 back=normalize(eyeCam()-focus()),right=normalize(cross(Y,back)),up=cross(back,right);
    float trem=.014*fright()-.008*pulse(3.75,.185);
    return mat3(right*cos(trem)+up*sin(trem),up*cos(trem)-right*sin(trem),back);
}
float lens(){return 3.39-.405*(1.-ease(-.1,2.67,time))-.105*pull()-.04*boast();}
vec4 camera(vec3 p){
    vec3 q=(p-eyeCam())*viewCam();
    return vec4(q.xy*lens()*vec2(size.y/size.x,1)-q.z*sensor()*2./size,-q.z-.3,-q.z);
}
vec3 sight(vec2 coord){return normalize(viewCam()*vec3((coord-2.*sensor()/size)*vec2(size.x/size.y,1),-lens()));}
vec3 sun(){return normalize(vec3(-.76,.584,-.525));}
vec3 lightPos(vec3 p){
    vec3 z=sun(),x=normalize(cross(Y,z)),y=cross(z,x);
    return ((p-vec3(0,2,0))*mat3(x,y,z))/vec3(3.6,3.6,-7.);
}

const int ENAMEL=1,CHROME=2,GOLD=3,RUBBER=4,LEATHER=5,IVORY=6,FLUFF=7,VANE=8,
          KERATIN=9,POUCH=10,GLASS=11,IRIS=12,WEB=13,FOAM=14,SHINE=15,DOWN=16,
          INK=17,SPARK=18,SEA=19,BEAM=20,SILK=21;
const vec3 red=vec3(.765,.021,.023),red2=vec3(.39,.008,.013),chrome=vec3(.75,.807,.842),gold=vec3(.927,.52,.116),
          tyre=vec3(.021,.032,.052), hide=vec3(.281,.068,.018), white=vec3(.933,.909,.827),
          black=vec3(.023,.045,.082),charcoal=vec3(.012,.017,.031),orange=vec3(1.,.28,.034);
#ifdef VERTEX
centroid out vec3 world,normal,tint;
centroid out vec4 local;
flat out int surface;
flat out float ident;
vec2 uv;
int id;
float side;
void start(){
    uv=vec2(gl_VertexID%(cells.x+1),gl_VertexID/(cells.x+1))/vec2(cells);
    id=gl_InstanceID;side=id%2==0?1.:-1.;ident=float(id);
    local=vec4(uv,1.,1.);surface=0;tint=vec3(1);normal=Y;world=vec3(0.);
    gl_Position=vec4(-4,-4,-4,1);
}
void point(vec3 p,vec3 n,vec3 col,int mat){
    world=p;normal=n;tint=col;surface=mat;
    gl_Position=pass==1?vec4(lightPos(p),1.):camera(p);
}
vec3 sphere(){
    float a=TAU*uv.x,b=PI*(uv.y-.5);
    return vec3(cos(a)*cos(b),sin(b),sin(a)*cos(b));
}
void oval(vec3 p,vec3 r,float a,vec3 col,int mat){
    vec3 d=sphere();point(p+spin(d*r,a),spin(d/r,a),col,mat);
}
void lineTube(vec3 a,vec3 b,vec3 axis,float r1,float r2,vec3 col,int mat){
    vec3 tangent=normalize(b-a),n=normalize(cross(tangent,axis)),o=cross(tangent,n);
    vec3 dir=cos(TAU*uv.y)*n+sin(TAU*uv.y)*o;
    point(mix(a,b,uv.x)+dir*mix(r1,r2,uv.x),normalize(dir+tangent*(r1-r2)/length(b-a)),col,mat);
}
void rod(vec3 a,vec3 b,float r,vec3 col,int mat){lineTube(a,b,abs(b.z-a.z)<length(b-a)*.95?Z:Y,r,r,col,mat);}
void arch(vec3 a,vec3 b,vec3 c,vec3 d,vec3 axis,vec2 r,vec3 col,int mat){
    vec3 t=normalize(tangent(a,b,c,d,uv.x)),n=normalize(cross(t,axis)),o=cross(t,n);
    float f=TAU*uv.y;
    point(bez(a,b,c,d,uv.x)+n*cos(f)*r.x+o*sin(f)*r.y,normalize(n*cos(f)/r.x+o*sin(f)/r.y),col,mat);
}
void arc(vec3 p,float r,vec2 thickness,float a,float b,vec3 col,int mat){
    float f=mix(a,b,uv.x),g=uv.y*TAU;
    vec3 d=vec3(cos(f),sin(f),0.);
    point(p+d*(r+thickness.x*cos(g))+Z*thickness.y*sin(g),normalize(d*cos(g)/thickness.x+Z*sin(g)/thickness.y),col,mat);
}
#else
centroid in vec3 world,normal,tint;
centroid in vec4 local;
flat in int surface;
flat in float ident;
uniform sampler2DShadow shade;
uniform sampler2D film,zbuf;
out vec4 result;
float shadow(vec3 p,float radiusPx){
    vec3 pos=lightPos(p)*.5+.5;
    if(max(abs(pos.x-.5),abs(pos.y-.5))>.498)return 1.;
    float radius=radiusPx/float(textureSize(shade,0).x);
    float sum=0.;
    for(int i=0;i<8;i++){
        float a=2.39996*float(i)+.627*float(phase),r=radius*sqrt((float(i)+.6)/8.);
        sum+=texture(shade,pos+vec3(cos(a)*r,sin(a)*r,-.00022));
    }
    return sum*.125;
}
#endif
