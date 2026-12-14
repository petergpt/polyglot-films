// Coordinates follow scanline order. Frame time is in seconds.
uniform float time;
uniform vec2 res;
uniform sampler2D buf0,buf1,buf2,buf3,buf4,buf5;
const float PI=3.141592653589793, TAU=6.283185307179586;
#define S smoothstep
#define sat(x) clamp(x,0.,1.)
float sq(float x){return x*x;}
float dot2(vec2 x){return dot(x,x);}
float dot2(vec3 x){return dot(x,x);}
float bell(float x){return exp(-x*x);}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
float ramp(float a,float b,float x){return S(0.,1.,(x-a)/(b-a));}
vec2 unit(float a){return vec2(cos(a),sin(a));}
float hash(vec2 p){
    uvec2 v=uvec2(ivec2(floor(p)));
    uint a=(v.x*0x9E3779B1u+v.y*0x85EBCA77u+0x23ADu);
    a^=a>>16; a*=0x7FEB352Du;a^=a>>15;a*=0x846CA68Bu;a^=a>>16;
    return float(a)*(1./4294967296.);
}
float h(float x){return hash(vec2(x,86));}
vec2 h2(vec2 p){return vec2(hash(p),hash(p+vec2(192,-553)));}
vec2 h2(float x){return h2(vec2(x,281));}
vec3 h3(float x){return vec3(h2(x),h(x));}
float noise(vec2 p){
    vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
    return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float fbm(vec2 p){
    float a=.54,sum=0.;
    for(int j=0;j<5;j++){sum+=a*noise(p);a*=.475;p=mat2(1.82,1.,-1.,1.82)*p+vec2(38,17);}
    return sum;
}
float seg(vec2 p, vec2 a,vec2 b){vec2 v=b-a;return length(p-a-v*sat(dot(p-a,v)/dot(v,v)));}
float box(vec2 p,vec2 b){vec2 q=abs(p)-b;return length(max(q,0.))+min(0.,max(q.x,q.y));}
vec2 corner(int id){
    int k=id%6;
    return vec2((k==1||k==2||k==4)?1.:0.,(k==2||k==4||k==5)?1.:0.);
}
#ifdef VERTEX
void canvas(){gl_Position=vec4(gl_VertexID==1?3.:-1.,gl_VertexID==2?3.:-1.,0.,1.);}
#else
layout(location=0) out vec4 frag;
#define UV (gl_FragCoord.xy/res)
#define POS (gl_FragCoord.xy/res.y)
#define PX (1./res.y)
#endif
