// 11. Wind sweeps a field in the valley of the abandoned air harvesters.
const vec3 sun=vec3(-.709,.569,-.421);
const vec3 haze=vec3(.249,.546,.821);
const vec3 straw=vec3(1.17,.807,.237);
const vec3 scarlet=vec3(.861,.024,.016);
float breeze;
float terrain(vec2 v) {
    float q=.653*sin(.241*v.x+.121*v.y)+.32*sin(v.y*.718-v.x*.12);
    float b=f3(vec3(v*.128,.19));
    float m=ramp(17.,68.,length(v-vec2(.0,.0)));
    float ridge=f5(vec3(v*.053,.17));
    return q+.83*b-.67+12.37*m*ridge;
}
vec2 rotor(vec3 p, float a) {
    vec3 q=p;
    q.xy=spokes(rot(a)*q.xy,3.);
    float u=sat((q.x-.51)/5.72);
    float width=.128+.39*pow(1.-u,1.22)+.095*sin(u*PI);
    q.y+=.27-.538*sin(u*3.43);
    q.z-=.46*u*u;
    q.yz=rot(-.639+.74*u)*q.yz;
    float blade=box(q-vec3(3.39,.0,.0),vec3(2.91,width,.086));
    blade=max(blade,(abs(q.y)+1.96*abs(q.z)-width-.116)*.451);
    vec2 m=vec2(blade*.776,u>.844&&u<.933?5.:3.);
    float hub=cylinder(p.xzy,.672,.782);
    m=nearer(m,vec2(hub,4.));
    m=nearer(m,vec2(length(p+vec3(0.,0.,.73))-.511,5.));
    m=nearer(m,vec2(length(vec2(length(p.xy)-1.391,p.z+.132))-.072,4.));
    m=nearer(m,vec2(length(vec2(length(p.xy)-.516,p.z+.816))-.084,4.));
    return m;
}
vec2 mill(vec3 p,float phase) {
    float bound=box(p-vec3(.0,8.5,.0),vec3(7.1,10.4,4.43));
    if(bound>.61)return vec2(bound,2.);
    float h=11.756;
    float tower=length(p.xz)-.342-.627*sat(1.-p.y/h);
    vec2 m=vec2(max(tower,p.y-h),2.);
    vec3 b=p-vec3(.0,h,.0);
    b.xz=rot(.284+phase*.17)*b.xz;
    m=nearer(m,vec2(bevel(b,vec3(.814,.882,1.957),.361),2.));
    m=nearer(m,vec2(box(b-vec3(.0,.871,.451),vec3(.456,.142,.856)),4.));
    m=nearer(m,vec2(cylinder(p-Y*1.28,1.126,.177),4.));
    m=nearer(m,vec2(box(b-vec3(.0,.573,-1.472),vec3(.716,.143,.294)),4.));
    m=nearer(m,vec2(box(b-vec3(.0,.018,-1.837),vec3(.747,.216,.223)),4.));
    m=nearer(m,vec2(cylinder(p-Y*8.855,.619,.076),5.));
    m=nearer(m,vec2(cylinder(p-Y*4.083,.836,.086),4.));
    m=nearer(m,vec2(cylinder(p-Y*2.,.943,.211),5.));
    m=nearer(m,vec2(cylinder(p-Y*9.96,.667,.182),4.));
    m=nearer(m,vec2(cylinder(p-Y*10.28,.864,.071),4.));
    m=nearer(m,rotor(b+Z*2.018,phase+T*4.391+.611*breeze));
    return m;
}
vec2 field(vec3 p) {
    vec2 m=mill(p-vec3(5.72,.0,9.11),1.24);
    vec2 a=mill(p-vec3(-11.63,.1,16.2),.73);
    m=nearer(m,a);
    vec3 v=p-vec3(2.83,1.8,36.15);
    float idx=clamp(floor(v.x/17.77+.5),-5.,4.);
    v.x-=idx*17.77;
    m=nearer(m,mill(v,idx*.723));
    float dist=p.y-terrain(p.xz);
    return nearer(m,vec2(.635*dist,1.));
}
vec3 sky(vec3 d) {
    float h=sat(d.y);
    vec3 c=mix(haze*1.46,vec3(.032,.216,.612),ramp(.05,.536,h));
    vec3 p=vec3(d.xz/(.151+h)*2.07+vec2(-.77,.11)*T,7.16);
    float f=f5(p+nV(p*.532));
    float high=f5(p*2.8+1.91*f);
    float w=ramp(.484,.749,f+.191*(high-.51));
    c=mix(c,vec3(1.39,1.423,1.33)*(.637+.84*high),w);
    return c;
}
float wind(vec2 p) {
    return sin(.83*p.x+.49*p.y-7.68*T+.47*sin(.82*p.y))*.46+.51;
}
float turbulence(vec2 v){
    return f3(vec3(v*.31-vec2(.56,.17)*T,1.191));
}
vec3 green(vec3 p,vec3 n) {
    float f=f3(p*.673);
    float grain=n3(p*9.367);
    float w=wind(p.xz);
    float d=length(p.xz);
    float ferns=ramp(18.,55.,d);
    vec3 grass=mix(vec3(.023,.087,.013),vec3(.239,.357,.039),sat(.94*f+.421*(grain-.42)));
    grass=mix(grass,vec3(.061,.176,.073)*(.417+1.341*grain),ferns);
    grass*=.632+.517*w;
    float bloom=step(.721,n3(p*3.81))*ramp(.495,.784,f);
    return mix(grass,scarlet,bloom*(1.-ferns));
}
vec3 scene(vec3 o,vec3 d,vec2 hit){
    if(hit.y<.0)return sky(d);
    vec3 p=o+d*hit.x;
    vec3 n=normalAt(p,.00161+.00051*hit.x);
    float visibilitySun=.34+.74*visibility(p+n*.037,sun,.043,28.,21,11.);
    float facing=sat(dot(n,sun));
    float ao=occlusion(p,n,.106);
    vec3 col;
    if(hit.y==1.) {
        col=green(p,n);
    }else if(hit.y==2.) {
        vec2 u=planar(p,n);
        col=vec3(.717,.747,.717)*(.73+.42*n3(vec3(u*vec2(3.22,.41),.7)));
        col*=1.-.19*ramp(.008,.0,bar(u.y*.814));
    }else if(hit.y==3.){
        col=vec3(.829,.807,.69);
        if(p.y<-.9)col*=.53;
    }else if(hit.y==4.)col=vec3(.027,.089,.123);
    else col=vec3(.761,.164,.039);
    vec3 c=col*(vec3(.27,.36,.51)*ao+vec3(1.47,1.266,.859)*facing*visibilitySun);
    c+=vec3(.534,.521,.371)*pow(sat(dot(reflect(d,n),sun)),37.)*.283;
    float cloud=.54+.46*ramp(.37,.63,turbulence(p.xz*.326));
    c*=mix(.731,1.,cloud);
    float depth=1.-exp(-.0037*max(.0,hit.x-3.43)-.000113*sq(hit.x));
    return mix(c,haze,depth);
}
// Blades and poppies occupy staggered depth planes. Their roots stay fixed while
// an advancing pressure wave displaces stems, heads and the small cast shadows.
vec3 meadow(vec3 o,vec3 d,float at,vec3 c) {
    if(d.z<.13)return c;
    float t=.016;
    for(int i=0;i<52;i++){
        vec3 p=o+t*d;
        float s=p.y-terrain(p.xz)-1.282;
        if(s<.044)break;
        t+=max(.25,.806*s);
        if(t>min(at,37.))return c;
    }
    float stepZ=.121;
    float first=floor((o.z+t*d.z)/stepZ);
    for(int i=0;i<173;i++){
        float j=first+float(i);
        float z=j*stepZ;
        float depth=(z-o.z)/d.z;
        if(depth<.11)continue;
        if(depth>=min(at,35.))break;
        vec3 p=o+d*depth;
        float y=p.y-terrain(p.xz);
        if(y<.0||y>1.31)continue;
        float windX=wind(p.xz);
        float bias=.047+.121*sin(p.z*1.41+T*4.31);
        float lean=.23*(windX+.39)*y*y+bias*y;
        float u=(p.x-lean)/.121+hash(j);
        float id=floor(u);
        float r=h2(vec2(j,id));
        float x=(fract(u)-.451-.098*r)*.121;
        float h=.182+.522*h2(vec2(id,j+71.91));
        float m=h2(vec2(j+131.1,id));
        bool blossom=m>.863;
        if(blossom)h+=.371;
        if(!blossom)x=(fract(u)-.177-.632*r)*.121;
        float breadth=blossom?.0036+.0028*(1.-sat(y/h)):.0114*(1.-sq(sat(y/h)));
        float body=abs(x)-breadth;
        bool blade=body<.0&&y<h;
        vec2 delta=vec2(x,y-h);
        float phi=atan(delta.y,delta.x);
        float k=sin(phi*5.+3.64*r);
        float cap=length(delta*vec2(.876,1.22))-(.032+.0091*k);
        bool petal=blossom&&cap<.0;
        if(blade||petal) {
            float top=sat(y/h);
            vec3 albedo=mix(vec3(.013,.057,.009),vec3(.269,.447,.059),top)*(.247+.876*r);
            albedo*=.68+.41*ramp(-.92,.4,x/max(.0001,breadth));
            albedo*=.743+.417*windX;
            if(m<.316)albedo=mix(albedo,straw*.41,ramp(.81,.982,top));
            if(petal){
                albedo=mix(scarlet,vec3(.941,.237,.009),.68*r+.13*sin(phi*15.)+.11*k);
                albedo*=.52+.347*ramp(.008,.031,length(delta))+.21*sin(phi);
                if(length(delta)<.011)albedo=vec3(.047,.017,.009)*(.72+.36*sin(phi*14.));
                if(abs(length(delta)-.011)<.0015&&sin(phi*11.)>.238)albedo=straw;
            }
            float brightness=.274+1.07*turbulence(p.xz);
            vec3 bladeCol=albedo*brightness;
            bladeCol=mix(bladeCol,haze,ramp(5.,31.,depth)*.21);
            return mix(bladeCol,c,ramp(22.,35.,depth));
        }
    }
    return c;
}
vec3 seedDrift(vec3 o,vec3 d,float t){
    vec3 c=vec3(0.);
    for(int i=0;i<8;i++){
        float layer=float(i);
        float z=layer*2.73-14.71;
        float at=(z-o.z)/d.z;
        if(at<.71||at>t)continue;
        vec2 p=o.xy+at*d.xy;
        vec2 f=p-vec2(T*(4.11+.461*layer),.41*sin(T*5.7+.81*p.x));
        vec2 q=f*.724;
        float r=h2(q+layer*28.);
        vec2 delta=fract(q)-.227-.516*vec2(r,h2(q+17.));
        float l=length(delta);
        float seedR=exp(-l*(39.+61.*r))*step(.847,r)*ramp(.24,.076,l);
        c+=straw*seedR*1.47*ramp(6.,1.6,p.y);
    }
    return c;
}
vec3 onTheWind(vec3 o,vec3 d,float stop,vec3 c) {
    for(int i=0;i<7;i++){
        float k=float(i);
        float z=6.23-1.861*k;
        float at=(z-o.z)/d.z;
        if(at<.751||at>stop)continue;
        vec2 p=o.xy+at*d.xy;
        float s=ramp(.179,.869,T);
        vec2 delta=vec2(16.73*T+sin(T*5.8+z),1.31+6.16*s+.52*sin(k+7.15*T));
        vec2 q=(p-delta)*.341;
        float h=h2(q+k*2.78);
        if(h<.631)continue;
        vec2 v=fract(q)-.31-.38*vec2(h,h2(q+91.17*k));
        v=rot(h*6.41+T*10.51)*v;
        v.y/=.187+.811*abs(sin(h*23.11+T*15.71));
        float r=length(v*vec2(.72,1.41));
        float a=ramp(.023,.018,r)*pulse(.171,.36,.77,.958,T)*ramp(4.41,1.51,abs(p.y-delta.y));
        c=mix(c,mix(scarlet,straw,2.8*(h-.63))*(.83+.34*sin(11.47*T+k)),a);
    }
    return c;
}
void main(){
    breeze=ramp(.151,.922,T);
    vec3 o=vec3(-6.671+10.82*T,1.474+.516*T+2.45*breeze,-16.3+11.1*T);
    vec3 d=aim(o,vec3(.99,5.82+T*2.16,9.0),.806-.126*T,-.048+.09*T,uv());
    vec2 hit=traceRay(o,d,.051,101.,177,.917,.000422);
    vec3 c=scene(o,d,hit);
    c=meadow(o,d,hit.x,c);
    c+=seedDrift(o,d,hit.x);
    c=onTheWind(o,d,hit.x,c);
    printLight(c*.901);
}
