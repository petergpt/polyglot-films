// Multisample thin-lens exposure and halation on the linear negative.
#ifndef SAMPLES
#define SAMPLES 4
#endif
#ifndef HALATION
#define HALATION .06f
#endif
#ifndef VIGNETTE
#define VIGNETTE .065f
#endif
#ifndef SHUTTER
#define SHUTTER .3f
#endif
__kernel void expose(__global float4 *hdr,int frame,int total){
    int x=get_global_id(0),y=get_global_id(1),w=get_global_size(0),h=get_global_size(1);
    float f=frame,period=1.f/fmax((float)(total-1),1.f),pixel=2.f/h;
    v2 uv=(V(x+.5f-w*.5f,h*.5f-y-.5f))*pixel;
    v3 sum=C(0,0,0);
    float angle=h2(V(x,y))*TAU;
    for(int s=0;s<SAMPLES;s++){
        float u=(s+.5f)/(float)SAMPLES;
        v2 aa=V(u-.5f,frac(s*.618033989f+.375f)-.5f);
        if(SAMPLES==4) aa=V(u-.5f,frac(s*.75f+.375f)-.5f);
        if(SAMPLES==1) aa=(v2)(0.f);
        v2 iris=dir(2.39996323f*s+angle)*sqrt(u);
        float t=sat(f*period+(u-.5f)*SHUTTER/143.f);
        v3 radiance=art(uv+aa*pixel,t,pixel,iris);
        sum+=fmin(fmax(radiance,0.f),24.f);
    }
    hdr[y*w+x]=(float4)(sum/(float)SAMPLES,1.f);
}
inline v3 film(v3 x){
    // Soft shoulder with a little highlight colour retained.
    v3 mapped=sat((x*(2.51f*x+.03f))/(x*(2.43f*x+.59f)+.14f));
    return pow(mapped,(v3)(.45454545f));
}
__kernel void develop(__global const float4 *hdr,__global uchar *rgb){
    int x=get_global_id(0),y=get_global_id(1),w=get_global_size(0),h=get_global_size(1),i=y*w+x;
    v3 light=hdr[i].xyz,glow=0.f;
    v2 uv=V(x+.5f-w*.5f,h*.5f-y-.5f)*2.f/h;
    float seed=h2(V(x,y)+37.f);
    for(int j=0;j<32;j++){
        float t=(j+.5f)/32.f;
        v2 delta=dir(j*2.39996323f+seed*TAU)*((t*t)*.031f*h+.65f);
        int xx=clamp(x+(int)rint(delta.x),0,w-1),yy=clamp(y+(int)rint(delta.y),0,h-1);
        v3 a=hdr[yy*w+xx].xyz;
        glow+=fmin(a,4.f)*blur(.35f,1.25f,vmax(a));
    }
    light+=glow*(HALATION/32.f)*C(1.1f,.99f,.93f);
    light*=1.f/(1.f+VIGNETTE*dot(uv,uv));
    v3 out=film(light);
    out+=((seed-.5f)*.8f+(h2(V(x+73,y+57))-.5f)*.45f)*.009f;
    vstore3(convert_uchar3_sat_rte(out*255.f),i,rgb);
}
