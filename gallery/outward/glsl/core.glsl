// All values remain in scene radiance until the final lens pass.
uniform sampler3D seed;
uniform vec2 res;
uniform float T;
uniform vec2 optics;
uniform int frame;
out vec4 frag;
const float PI = 3.141592654;
const float TAU = 6.283185307;
const vec3 X = vec3(1,0,0), Y = vec3(0,1,0), Z = vec3(0,0,1);
float sat(float x){return clamp(x,0.,1.);}
vec3 sat(vec3 x){return clamp(x,0.,1.);}
float sq(float x){return x*x;}
float lum(vec3 v){return dot(v,vec3(.2126,.7152,.0722));}
float ramp(float a,float b,float x){return smoothstep(0.,1.,sat((x-a)/(b-a)));}
float pulse(float a,float b,float c,float d,float x){return ramp(a,b,x)*ramp(d,c,x);}
float max3(vec3 a){return max(max(a.x,a.y),a.z);}
float smin(float a, float b, float k){float h=sat(.5+.5*(b-a)/k);return mix(b,a,h)-k*h*(1.-h);}
float smax(float a, float b, float k){return -smin(-a,-b,k);}
vec2 nearer(vec2 a,vec2 b){return a.x<b.x?a:b;}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
vec2 uv(){return (gl_FragCoord.xy-.5*res)/res.y;}
vec3 aim(vec3 eye, vec3 look, float focal, float roll, vec2 screen){
    vec3 f=normalize(look-eye),r=normalize(cross(Y,f)),u=cross(f,r); 
    vec2 v=rot(roll)*screen;
    return normalize(f*focal+r*v.x+u*v.y);
}
float hash(float n){
    uint a=uint(int(n));a=(a^(a>>16u))*0x7feb352du;a=(a^(a>>15u))*0x846ca68bu;
    return float(a^(a>>16u))*(1./4294967296.);
}
float h2(vec2 p){return hash(floor(p.x)*313.+floor(p.y)*10009.);}
float h3(vec3 p){return hash(dot(floor(p),vec3(373.,113.,3631.)));}
float n3(vec3 p){vec3 f=fract(p);return textureLod(seed,(floor(p)+f*f*(3.-2.*f)+.5)/64.,0.).r;}
vec3 nV(vec3 p){vec3 f=fract(p);return textureLod(seed,(floor(p)+f*f*(3.-2.*f)+.5)/64.,0.).rgb;}
float quick(vec3 p){return textureLod(seed,p/64.,0.).g;}
float n2(vec2 p){return n3(vec3(p,.0));}
const mat3 basis = mat3(.00,.80,.60,-.80,.36,-.48,-.60,-.48,.64);
float f3(vec3 p) {
    float a=.56*n3(p); p=basis*p*2.03+7.3;
    a+=.27*n3(p); p=basis*p*2.08+1.2;
    return a+.17*n3(p);
}
float f5(vec3 p) {
    float a=.51*n3(p); p=basis*p*2.03+17.7;
    a+=.26*n3(p);p=basis*p*2.01+3.8;
    a+=.13*n3(p);p=basis*p*2.17+2.1;
    a+=.065*n3(p);p=basis*p*2.12+4.4;
    return a+.035*n3(p);
}
float edge2(vec2 v){vec2 q=abs(fract(v)-.5);return .5-max(q.x,q.y);}
float bar(float v){return abs(fract(v)-.5);}
float box2(vec2 p,vec2 b){vec2 q=abs(p)-b;return length(max(q,0.))+min(0.,max(q.x,q.y));}
float box(vec3 p,vec3 b){vec3 q=abs(p)-b;return length(max(q,0.))+min(0.,max3(q));}
float bevel(vec3 p,vec3 b,float k){return box(p,b-k)-k;}
float slab(float x,float y){return length(max(vec2(x,y),0.))+min(0.,max(x,y));}
float cylinder(vec3 p,float radius,float halfH){return slab(length(p.xz)-radius,abs(p.y)-halfH);}
float ring(vec3 p,float radius,float halfR,float halfH){return box2(vec2(length(p.xy)-radius,p.z),vec2(halfR,halfH));}
float torus(vec3 p,float r,float w){return length(vec2(length(p.xy)-r,p.z))-w;}
float rod(vec3 p,vec3 a,vec3 b,float r){vec3 v=p-a,d=b-a;return length(v-d*sat(dot(v,d)/dot(d,d)))-r;}
float plane(vec3 ro,vec3 rd,float h){return (h-ro.y)/rd.y;}
float repeatS(float x,float period){return x-period*floor(x/period+.5);}
float repeatN(float x,float period,float n){return x-period*clamp(floor(x/period+.5),-n,n);}
vec2 spokes(vec2 q, float num){
    float a=TAU/num;
    float off=floor(atan(q.y,q.x)/a+.5);
    return rot(-off*a)*q;
}
// A tiny satellite in the light. Centre is a unit direction on the sky.
vec3 moonBody(vec3 ray,vec3 centre,float size,vec3 sun,vec3 colour,vec3 bg) {
    vec3 off=(ray-centre)/size;
    float r=dot(off,off); if(r>=1.)return bg;
    vec3 norm=normalize(off-centre*sqrt(1.-r));
    float phase=sat(dot(norm,sun));
    float relief=f5(norm*5.6);
    return mix(bg,bg*.38+colour*(.045+phase*(.38+.8*relief)),ramp(1.,.98,r));
}
// Normal-dominant UV selection for blockwork; no screen-space projection.
vec2 planar(vec3 p,vec3 n){
    vec3 a=abs(n);
    return a.x>max(a.y,a.z)?p.zy:(a.y>a.z?p.xz:p.xy);
}
// Mill-finish plates. Returns albedo multiplier, hot pits, recesses.
vec3 cladding(vec2 v, float footprint){
    vec2 a=v*vec2(.88,1.36);
    a.x+=floor(a.y)*.348;
    float id=h2(a);vec2 b=a*vec2(5.,4.)+id*9.;
    float panel=1.-ramp(.0,max(.018,footprint),edge2(a));
    float ribs=1.-ramp(0.,max(.08,4.*footprint),edge2(b));
    float med=ramp(.08,.01,footprint); float fine=ramp(.032,.003,footprint);
    float grain=n3(vec3(v*vec2(12.,1.1),7.3));
    float base=.65+.50*id+.15*grain+.21*(h2(b)-.5)*med;
    float pits=ramp(.974,.982,h2(b))*ramp(.1,.22,edge2(b))*ramp(.2,.55,id)*med;
    float seams=panel*med+.6*ribs*fine*step(.42,id);
    return vec3(base*(1.-.64*seams),pits,seams);
}
void printLight(vec3 c){frag=vec4(clamp(c,vec3(0.),vec3(64.)),1.);}

// Signed or conservative distance and a local material number per plate.
vec2 field(vec3 p);
vec2 traceRay(vec3 o,vec3 d,float a,float b,int steps,float pace,float foot){
    float at=a;
    for(int i=0;i<steps;i++){
        if(at>=b)break;
        vec2 f=field(o+d*at);
        if(f.x<=max(.000048,at*foot))return vec2(at,f.y);
        at+=f.x*pace;
    }
    return vec2(b,-1.);
}
vec3 normalAt(vec3 p,float eps){
    vec2 e=vec2(1.,-1.)*eps;
    return normalize(e.xyy*field(p+e.xyy).x+e.yyx*field(p+e.yyx).x+e.yxy*field(p+e.yxy).x+e.xxx*field(p+e.xxx).x);
}
float visibility(vec3 o,vec3 d,float initial,float endDist,int steps,float slope){
    float t=initial,vis=1.;
    for(int i=0;i<steps;++i){
        float h=field(o+d*t).x;
        if(h<.00015)return 0.;
        vis=min(vis,slope*h/t);
        t+=max(h,.003);
        if(t>=endDist)break;
    }
    return sat(vis);
}
float occlusion(vec3 p,vec3 n,float scale){
    float occ=0.,w=.45;
    for(int i=1;i<=4;i++){
        float a=scale*float(i*i);
        occ+=sat(1.-field(p+a*n).x/a)*w;
        w*=.79;
    }
    return 1.-.85*sat(occ);
}
