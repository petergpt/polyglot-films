// Halation in linear light, then optical compression and a faint, fine-grained print.
#ifndef GLOW
#define GLOW .082f
#endif
#ifndef EXPOSURE
#define EXPOSURE 1.f
#endif
#ifndef EDGE
#define EDGE .22f
#endif
#ifndef GRAIN
#define GRAIN 1.f
#endif
#ifndef COLOR
#define COLOR 1.f
#endif
#ifndef SHOULDER
#define SHOULDER .95f
#endif
kernel void down(Table src [[texture(0)]], Output dst [[texture(1)]], uint2 xy [[thread_position_in_grid]]) {
    float2 p=(float2(xy)+.5f)/float2(dst.get_width(),dst.get_height());
    float2 dr=.77f/float2(src.get_width(),src.get_height());
    float3 v=src.sample(linearClamp,p).rgb*4.f;
    v+=src.sample(linearClamp,p+dr).rgb+src.sample(linearClamp,p-dr).rgb;
    dr.x=-dr.x;
    v+=src.sample(linearClamp,p+dr).rgb+src.sample(linearClamp,p-dr).rgb;
    dst.write(float4(min(v*.125f,float3(600.f)),1.f),xy);
}
kernel void up(Table a [[texture(0)]], Table b [[texture(1)]], Output dst [[texture(2)]], uint2 xy [[thread_position_in_grid]]) {
    float2 p=(float2(xy)+.5f)/float2(dst.get_width(),dst.get_height());
    float2 dr=.58f/float2(b.get_width(),b.get_height());
    float3 v=b.sample(linearClamp,p+dr).rgb+b.sample(linearClamp,p-dr).rgb;
    dr.x=-dr.x;
    v+=b.sample(linearClamp,p+dr).rgb+b.sample(linearClamp,p-dr).rgb;
    dst.write(float4(mix(a.read(xy).rgb,v*.25f,.792f),1.f),xy);
}
inline float3 curve(float3 c){
    // Gentle toe, long warm highlights with restrained hue shift.
    float3 x=max(float3(0.f),c);
    float3 filmic=(x*(2.35f*x+.045f))/(x*(2.31f*x+.75f)+.155f);
    float peak=max(.001f,max3(x));
    float hue=(peak*(2.35f*peak+.045f))/(peak*(2.31f*peak+.75f)+.155f);
    return mix(hue*x/peak,filmic,SHOULDER);
}
kernel void expose(constant Time& u [[buffer(0)]],Table src [[texture(0)]],Table bleed [[texture(1)]],device uchar4* out [[buffer(1)]],uint2 xy [[thread_position_in_grid]]) {
    float2 uv=frameUV(xy,u), p=2.f*uv-1.f;
    float4 film=src.read(xy);
    float alpha=u.frame==0?0.f:(u.frame>=47?1.f:film.a);
    float3 v=max(float3(0.f),film.rgb/max(.00001f,film.a))+GLOW*bleed.sample(linearClamp,uv).rgb;
    float3 c=curve(v*EXPOSURE/(1.f+EDGE*dot(p,p)));
    c=mix(float3(lum(c)),c,COLOR);
    c=select(c*12.92f,1.055f*powr(max(float3(0.f),c),float3(.41666667f))-.055f,c>.0031308f);
    float grain=rand1(seed2(int2(xy))^(u.frame*1197749u))-.5f;
    c+=grain*(.0046f+.0072f*saturate(1.f-abs(2.f*lum(c)-1.f)))*GRAIN;
    out[xy.x+u.w*xy.y]=uchar4(255.f*saturate(float4(c,alpha))+.5f);
}
