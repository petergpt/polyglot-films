// Shared OpenCL C and C camera geometry. Coordinates are in tumbler radii.
// A clock unit is one frame. A second spans 24 clock units.
#ifdef __OPENCL_VERSION__
#define CL_INLINE inline
#else
#include <math.h>
#define CL_INLINE static inline
#define sin sinf
#define cos cosf
#define fmin fminf
#define fmax fmaxf
#define exp expf
#endif
typedef struct {
    float f,dist,tilt,lens;
    float aimX,aimY,cubeX,cubeY;
    float cubeZ,yaw,pitch,roll;
    float tx,ty,scale,degrees;
} Pose;
CL_INLINE float ramp(float a,float b,float f){
    float v=fmin(1.f,fmax(0.f,(f-a)/(b-a)));
    return v*v*(3.f-2.f*v);
}
CL_INLINE Pose pose(float f){
    Pose p;
    p.f=f;
    float settle=ramp(11.f,23.f,f);
    float glide=f*(.31f+.69f*ramp(0.f,26.f,f));
    float drift=fmax(0.f,f-31.f);
    float brake=fmin(drift,26.f);
    p.dist=1.029f+.16f*glide-.15f*(brake*brake/52.f+drift-brake);
    p.tilt=.129f+.024f*sin(.0314f*f)+.104f*ramp(68.f,144.f,f);
    p.lens=4.26f+.308f*ramp(56.f,143.f,f);
    float plunge=fmax(f-39.f,0.f);
    float bob=fmax(f-63.f,0.f);
    float y=3.34f-.59f*(f*f/2916.f)-1.35f*plunge*plunge/729.f;
    if(f>63.f)y=1.631f-exp(-bob*.055f)*(.161f*cos(bob*.171f)+.721f*sin(bob*.171f));
    p.cubeX=settle*(-.095f*sin(.065f*f)+.074f*sin(.126f*f));
    p.cubeY=y;
    p.cubeZ=.135f*settle*sin(f*.062f);
    p.aimX=p.cubeX*(1.f-ramp(13.f,44.f,f))+.219f*ramp(12.f,59.f,f)+.266f*ramp(57.f,144.f,f);
    p.aimY=y+(1.37f-y)*ramp(18.f,57.f,f)+.412f*ramp(15.f,39.f,f)*(1.f-ramp(39.f,56.f,f))-.19f*ramp(52.f,81.f,f)-.072f*ramp(85.f,140.f,f);
    float spin=fmin(f,63.f)+11.f*(1.f-exp(-bob*.079f));
    p.yaw=settle*(.0096f*(spin-10.f)+.041f*fmax(0.f,spin-18.f)+.566f*ramp(29.f,46.f,spin));
    p.pitch=settle*(.284f*sin(.056f*spin)-.37f*ramp(35.f,62.f,spin))-.34f*sin(bob*.193f)*exp(-bob*.039f);
    p.roll=settle*(.205f*sin(.085f*spin)+.21f*ramp(11.f,32.f,spin))+.474f*ramp(36.f,68.f,spin)+.16f*sin(bob*.13f);
    // Rotate and project the centre of the kelp-bearing facet onto the sensor.
    float x=p.cubeX-p.aimX;
    float up=cos(p.tilt)*(y-p.aimY)-sin(p.tilt)*p.cubeZ;
    float depth=p.dist-sin(p.tilt)*(y-p.aimY)-cos(p.tilt)*p.cubeZ;
    x-=.396f*sin(p.yaw);
    up+=.396f*cos(p.yaw)*sin(p.pitch);
    depth-=.396f*cos(p.yaw)*cos(p.pitch);
    p.tx=.5f+x*(.28125f*p.lens/depth);
    p.ty=.5f-up*(.5f*p.lens/depth);
    float radius=(.417f+.151f*ramp(11.f,27.f,f))*p.lens/(p.dist-.401f);
    float ease=fmax(0.f,1.f-5.f*fmax(1.f-radius,radius-1.f));
    p.scale=fmin(1.f,radius)-.05f*ease*ease;
    p.degrees=p.roll*57.2957795f;
    return p;
}
