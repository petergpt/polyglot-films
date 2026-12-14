// Conductors | A geomagnetic storm over a winter coastline.
#define GLOW .189f
#define EDGE .253f
#define EXPOSURE 1.12f
#define COLOR 1.13f
constant float R6=6.37f;
inline float3 coastline(Lattice tex,float2 p){
    float3 a=float3(p,.123f);
    float broad=smoothF(tex,a*1.341f+11.f,6,.61f);
    float2 warped=p+.041f*vectorF(tex,a*22.f,4,.719f).xy;
    float relief=fbm(tex,float3(warped*7.42f,3.171f),7,.65f);
    float elevation=.219f+broad*.58f+relief*.256f-.372f*p.x-.276f*sin(4.f*p.y);
    return float3(elevation,relief,broad);
}
inline float3 gridLights(Lattice tex,float2 p,float h){
    float2 q=p+.0092f*vectorF(tex,float3(p*28.f,3.84f),4,.665f).xy;
    float2 cell=q*5.36f,base=floor(cell),v=fract(cell);
    float d1=10.f,d2=10.f,bright=0.f,temp=.5f;
    float2 local=0.f;
    for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){
        float2 o=float2(i,j);
        float4 a=rand4(seed2(int2(base+o))^23171u);
        float2 r=o+.131f+.73f*a.xy-v;
        float d=dot(r,r);
        if(d<d1){d2=d1;d1=d;bright=a.z;temp=a.w;local=r;}
        else d2=min(d2,d);
    }
    float dist=sqrt(d1);
    float edge=sqrt(d2)-dist;
    float radius=.074f+.146f*bright;
    float2 streets=turn(local,temp*PI);
    float x=abs(sin(119.f*streets.x));
    float y=abs(sin(107.f*streets.y));
    float bulb=noise(tex,float3(p*1093.f,3.17f));
    float city=powr(bright,2.81f)*gauss(dist/radius);
    float lamps=ramp(.363f,.714f,bulb);
    float vein=exp(-8.11f*min(x,y))*(.013f+sq(bulb));
    float district=ramp(-.402f,.614f,fbm(tex,float3(q*119.f,47.77f),4,.648f));
    float lights=city*(.026f+2.21f*sq(lamps)+1.83f*vein)*(.18f+1.44f*district);
    float highway=(.21f*exp(-edge*93.f)+.23f*sq(bulb)*exp(-edge*26.f));
    float village=powr(saturate(noise(tex,float3(p*142.f,13.f))),9.f)*lamps;
    lights+=(highway+2.91f*village)*(.32f+1.4f*city);
    lights*=.13f+2.16f*exp(-max(.0f,h)*4.6f);
    float3 tint=mix(float3(1.f,.356f,.067f),float3(.991f,.827f,.522f),temp*temp);
    return tint*lights;
}
inline float3 land6(Lattice tex,float3 o,float3 d,float hit,float t){
    float3 p=o+hit*d;
    float2 here=p.xz;
    float3 top=coastline(tex,here);
    float h=top.x;
    float continents=ramp(-.012f,.016f,h);
    float3 sea=float3(.0012f,.0037f,.0097f);
    float snow=ramp(.424f,.87f,top.y+.31f*top.z);
    float3 land=mix(float3(.005f,.0091f,.014f),float3(.029f,.044f,.072f),snow);
    float3 city=gridLights(tex,here,h)*continents;
    float3 ground=mix(sea,land,continents)+city;
    float2 trace=sphere(o,d,R6+.017f);
    float3 q=o+trace.x*d;
    float3 eddy=vectorF(tex,q*6.147f,4,.656f);
    float3 v=rotY(q,.26f)*float3(3.7f,6.71f,8.2f)+.661f*eddy;
    float cloud=fbm(tex,v,7,.662f);
    float shadow=ramp(.061f,.98f,.17f*eddy.y+cloud);
    float storm=bell(t,.283f,.017f)+.39f*bell(t,.318f,.013f);
    float storm2=bell(t,.759f,.023f)+.41f*bell(t,.79f,.019f);
    float flash=storm*gauss(length(q.xz-float2(-.443f,-1.49f))/.262f)+storm2*gauss(length(q.xz-float2(.491f,-2.131f))/.219f);
    float3 lit=float3(.019f,.041f,.077f)*(.61f+cloud)+flash*float3(.891f,1.42f,2.83f);
    ground=mix(ground,lit+.152f*city,shadow*.961f);
    float horizon=powr(saturate(1.f+dot(d,p/R6)),4.f);
    return ground*(1.f-.643f*horizon)+float3(.012f,.046f,.103f)*horizon;
}
inline float3 auroral(Lattice tex,float3 p,float h,float t){
    float2 a=(p.xz*R6/(R6+h))+.297f*(h-.104f)*float2(.37f,.62f);
    float x=a.x,z=a.y;
    float3 uv=float3(x*2.43f,z*2.73f,.821f*t);
    float2 swirl=softN(tex,uv+4.81f).xy-.5f;
    float phase=x*4.73f+.54f*z-2.1f*t;
    float2 q=a+.257f*swirl;
    float sheet=q.y+2.123f+.242f*q.x+.293f*sin(phase)+.146f*sin(9.f*q.x+3.1f*t);
    sheet+=.066f*sin(18.f*q.x+4.33f*q.y-3.174f*t);
    float curl=.13f*smoothN(tex,float3(8.73f*q.x-3.141f*t,6.f*q.y,36.f));
    sheet+=curl-.072f;
    float parallel=sheet-.587f+.178f*sin(3.61f*x-2.8f*t);
    float far=sheet+.712f-.22f*sin(9.1f*x-1.61f*t);
    float nearest=min(abs(sheet),min(abs(parallel),abs(far)));
    if(nearest>.283f)return 0.f;
    float folds=bell(sheet,0.f,.027f)+.619f*bell(parallel,0.f,.018f)+.59f*bell(far,0.f,.043f);
    folds+=.091f*bell(sheet,0.f,.081f)+.092f*bell(far,0.f,.103f);
    float3 uv2=float3(q*float2(68.f,42.f),t*3.14f);
    float stripe=fbm(tex,uv2,4,.652f);
    float silk=max(0.f,.673f+.713f*stripe);
    float rise=bell(x-.32f*z,-1.079f+3.46f*t,.44f);
    float rate=.681f+.44f*sin(phase*1.462f-1.26f*t)+1.12f*rise;
    float bottom=.098f+.0053f*sin(3.7f*phase)+.008f*swirl.x;
    float altitude=h-bottom;
    float cutoff=ramp(-.018f,.004f,altitude);
    float green=cutoff*exp(-max(0.f,altitude)*(18.1f-4.42f*rise));
    float blue=bell(altitude,.021f,.025f)*(.217f+.238f*rise);
    float red=bell(altitude,.14f,.104f)*(.092f+.129f*rise);
    float3 emission=green*float3(.009f,1.f,.318f)+blue*float3(.043f,.352f,.643f)+red*float3(.784f,.081f,.865f);
    emission+=bell(altitude,-.007f,.0061f)*float3(.149f,.056f,.081f);
    return folds*rate*silk*emission*ramp(.406f,.231f,h);
}
inline float3 aurora6(Lattice tex,float3 o,float3 d,float t,float jitter,float hit){
    float2 where=sphere(o,d,R6+.477f);
    float start=max(.0f,where.x),end=min(where.y,hit);
    if(end<=start)return .0f;
    float3 glow=.0f;
    const int k=398;
    float step=(end-start)/k;
    for(int i=0;i<k;i++){
        float3 q=o+(start+(i+jitter)*step)*d;
        float h=length(q)-R6;
        if(h<.074f || h>.429f)continue;
        glow+=auroral(tex,q,h,t)*step;
    }
    return 8.837f*glow;
}
inline float3 groundAir(Lattice tex,float3 o,float3 d,float t,float px,float hit){
    float h=length(cross(o,d))-R6;
    float3 air=float3(.014f,.071f,.171f)*exp(-max(.0f,h)*37.f);
    float line=gauss((h-.032f)*89.f);
    air+=line*float3(.031f,.178f,.253f);
    float3 space=backdrop(tex,d,px)*.316f;
    float3 c=hit<BIG ? land6(tex,o,d,hit,t) : space+air;
    float3 sunDir=normalize(float3(.612f,-.548f,-1.f));
    float radius=length(sunDir-d);
    float light=ramp(.17f,.982f,t)*exp(-radius*7.89f);
    float3 dawn=float3(.747f,.183f,.041f)*light;
    c+=dawn*(.17f+2.f*exp(-abs(h)*22.f));
    if(h>0.f)c+=light*float3(.0016f,.00123f,.00071f)/(sq(radius)+.000011f);
    return c;
}
SHOT{
    float t=u.phase;
    
    float3 c=0.f;
    for(int i=0;i<10;i++){
    float v=(float(i)+.5f)/10.f;
    float st=saturate(t+.161f*(v-.5f)*min(.007f,u.dt));
    float3 o=rotX(float3(0,R6+.512f,0),-.192f*st);
    float2 sub=float2(fract(v*7.f)-.5f,fract(1.43f+float(i)*.61803f)-.5f);
    float3 d=normalize(float3(turn(film(float2(xy)+sub,u),-.127f+.263f*st),-1.186f));
    d=rotX(rotY(d,.093f-.164f*st),-.511f-.194f*st);
    float hit=sphere(o,d,R6).x;
    c+=groundAir(tex,o,d,st,u.pixelScale/1.186f,hit);
    if(i==2 || i==7)c+=5.f*aurora6(tex,o,d,st,fract(.5f*i+rand1(seed2(int2(xy)))),hit);
    }
    hdr.write(float4(c/10.f,1.f),xy);
}
