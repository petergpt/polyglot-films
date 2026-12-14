// Offscreen OpenGL 4.1 on macOS.
// Straight RGBA8. The reveal track is also passed to the shader.
#define GL_SILENCE_DEPRECATION
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl3.h>
#include <stdint.h>
#include <stdio.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>

static void fail(const char *s) { fprintf(stderr,"GLSL: %s\n",s); exit(1); }
static void ck(const char *where) {
    GLenum err=glGetError();
    if(err) {fprintf(stderr,"GL error %x after %s\n", err, where);exit(1);}
}

static char *readText(const char *path) {
    FILE *f=fopen(path,"rb"); if(!f){perror(path);exit(1);}
    fseek(f,0,SEEK_END); long n=ftell(f); rewind(f);
    if(n<1||n>2000000) fail("empty or invalid shader");
    char *p=malloc(n+2);
    if(!p||fread(p,1,n,f)!=(size_t)n) fail("failed to read shader");
    p[n]='\n'; p[n+1]=0; fclose(f); return p;
}

static GLuint shader(GLenum kind, const char *a, const char *b){
    GLuint s=glCreateShader(kind);
    const GLchar *codes[]={"#version 410 core\n",a,"\n#line 1\n",b};
    glShaderSource(s,b?4:2,codes,NULL); glCompileShader(s);
    GLint ok=0; glGetShaderiv(s,GL_COMPILE_STATUS,&ok);
    if(!ok){
        char buf[8192]; glGetShaderInfoLog(s,sizeof(buf),NULL,buf);
        fprintf(stderr,"compile log\n%s\n",buf); exit(1);
    }
    return s;
}

static GLuint program(const char *common, const char *name) {
    const char *verts="void main(){gl_Position=vec4((gl_VertexID==1)?3.:-1.,(gl_VertexID==2)?3.:-1.,0.,1.);}";
    char *source=readText(name);
    GLuint v=shader(GL_VERTEX_SHADER,verts,NULL),f=shader(GL_FRAGMENT_SHADER,common,source); free(source);
    GLuint p=glCreateProgram(); glAttachShader(p,v); glAttachShader(p,f);
    glLinkProgram(p);
    GLint ok=0; glGetProgramiv(p,GL_LINK_STATUS,&ok);
    if(!ok){
        char buf[8192];glGetProgramInfoLog(p,sizeof(buf),NULL,buf);
        fprintf(stderr,"link log for %s\n%s\n", name,buf); exit(1);
    }
    glDeleteShader(v); glDeleteShader(f);
    glUseProgram(p);
    glUniform1i(glGetUniformLocation(p,"seed"),0);
    glUniform1i(glGetUniformLocation(p,"plate"),1);
    glUniform1i(glGetUniformLocation(p,"halation"),2);
    return p;
}

static GLuint target(GLuint fbo, int unit, int w, int h, GLint format) {
    GLuint tex; glGenTextures(1,&tex);
    glActiveTexture(GL_TEXTURE0+unit); glBindTexture(GL_TEXTURE_2D,tex);
    glTexImage2D(GL_TEXTURE_2D,0,format,w,h,0,GL_RGBA,GL_UNSIGNED_BYTE,NULL);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,unit==2?GL_LINEAR_MIPMAP_LINEAR:GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
    glBindFramebuffer(GL_FRAMEBUFFER,fbo);
    glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,tex,0);
    if(glCheckFramebufferStatus(GL_FRAMEBUFFER)!=GL_FRAMEBUFFER_COMPLETE) fail("framebuffer incomplete");
    ck("target");
    return tex;
}

// Fixed, uncorrelated byte noise, like four independent rolls of a 256-sided die.
static void noiseTable(void) {
    enum {N=64};
    uint8_t *p=malloc(4*N*N*N); if(!p) fail("noise allocation");
    uint32_t a=74224631u;
    for(int i=0;i<4*N*N*N;i++){a^=a<<13; a^=a>>17; a^=a<<5; p[i]=a>>24;}
    GLuint tex; glGenTextures(1,&tex); glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_3D,tex);
    glTexImage3D(GL_TEXTURE_3D,0,GL_RGBA8,N,N,N,0,GL_RGBA,GL_UNSIGNED_BYTE,p); free(p);
    glTexParameteri(GL_TEXTURE_3D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
    glTexParameteri(GL_TEXTURE_3D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
    ck("noise table");
}

static double smooth(double a,double b,double x){
    double t=fmax(0.,fmin(1.,(x-a)/(b-a)));
    return t*t*(3.-2.*t);
}
static double angle(int f){
    return 0.164*smooth(11.,25.,f)*(1.-smooth(26.,45.,f));
}
static double scaleFor(int f){
    double u=fmax(0.,f-11.);
    return exp(-.088*u*u/(u+1.7));
}
// Lens carrier is a single off-axis pendulum. The mirrored sail follows
// the centre of the moving aperture while the gimbal turns edge-on.
typedef struct {double x, y, roll, tilt, distance, scale;} Pose;
static Pose lens(int i){
    const double u=pow(smooth(19.,48.,i),1.58);
    const double theta=-1.067*u;
    const double x=-1.72+1.72*cos(theta)+4.70*sin(theta);
    const double y=4.70+1.72*sin(theta)-4.70*cos(theta);
    const double roll=-.137*smooth(12.,24.,i)-.343*smooth(24.,41.,i);
    const double tilt=-1.642*smooth(23.,44.,i);
    const double f=fmax(0.,(i-40.)/7.);
    // Hermite join to the untouched camera and its velocity at frame 47.
    const double d=.407+.054*i+(0.2408216712+0.1062543763*f)*f*f;
    double scale=1.;
    if(i>12){
        double u=fmax(0.,i-12.);
        scale=1.085/(1.085+.054*u*u/(u+1.17))+.081*smooth(22.,34.,i);
        // Bounds are evaluated on the two polished arcs after projection.
        // An inset margin keeps bilinear samples inside the incoming frame.
        for(int j=0;i<34&&j<=100;j++){
            double a=.999*(j/50.-1.);
            double r=sqrt(fmax(0.,1.113*1.113-a*a))-.583;
            if(r<0.)continue;
            double px=a*cos(tilt), dz=a*sin(tilt);
            double shiftX=(x*cos(roll)+y*sin(roll))*dz/d;
            double shiftY=(y*cos(roll)-x*sin(roll))*dz/d;
            double extent=fmax(fabs(px-shiftX)*.5625,r+fabs(shiftY));
            scale=fmax(scale,1.91*extent/(d+dz));
        }
    }
    return (Pose){x,y,roll,tilt,d,scale};
}
static void track(void){
    for(int i=0;i<48;i++){
        if(i<=12){puts("0.5 0.5 1 0");continue;}
        Pose s=lens(i);
        double x=.5+.925*.5625*s.x/s.distance, y=.5-.925*s.y/s.distance;
        // Once edge-on there are no remaining samples of the sail.
        if(i>33){
            Pose last=lens(33);
            x=(.5+.925*.5625*last.x/last.distance)*exp(-.527*(i-33.));
            y=.5-.925*last.y/last.distance;
        }
        printf("%.17g %.17g %.17g %.17g\n",x,y,s.scale,-s.roll*57.29577951308232);
    }
}
static GLuint entranceProgram(const char *core){
    char *original=readText("orrery.glsl");
    char *together=malloc(strlen(core)+strlen(original)+128);
    if(!together)fail("Shader source allocation failed");
    sprintf(together,"%s\n#define main originalMain\n%s\n#undef main\n",core,original);
    GLuint result=program(together,"survey.glsl");
    free(together);free(original);
    return result;
}
static void draw(GLuint fbo, GLuint p, int w,int h,float t,int frame) {
    glBindFramebuffer(GL_FRAMEBUFFER,fbo); glViewport(0,0,w,h);
    glUseProgram(p);
    glUniform2f(glGetUniformLocation(p,"res"), (float)w,(float)h);
    glUniform1f(glGetUniformLocation(p,"T"),t);
    glUniform1i(glGetUniformLocation(p,"frame"),frame);
    glUniform2f(glGetUniformLocation(p,"optics"),(float)scaleFor(frame),(float)angle(frame));
    if(frame<47){
        Pose pose=lens(frame);
        glUniform4f(glGetUniformLocation(p,"lensPose"),pose.x,pose.y,pose.roll,pose.tilt);
        glUniform1f(glGetUniformLocation(p,"dolly"),pose.distance);
    }
    glDrawArrays(GL_TRIANGLES,0,3);
    ck("draw");
}

int main(int argc,char **argv){
    if(argc==2&&strcmp(argv[1],"track")==0){track(); return 0;}
    if(argc!=5)fail("usage: ./render WIDTH HEIGHT FIRST COUNT");
    int w=atoi(argv[1]),h=atoi(argv[2]),first=atoi(argv[3]),count=atoi(argv[4]),total=144;
    if(w<1||h<1||w>16384||h>16384||first<0||count<1||total<1||first>total-count) fail("invalid render arguments");
    CGLPixelFormatAttribute attrs[]={kCGLPFAOpenGLProfile,(CGLPixelFormatAttribute)kCGLOGLPVersion_GL4_Core,kCGLPFAAllowOfflineRenderers,kCGLPFAAccelerated,0};
    CGLPixelFormatObj pf; GLint n=0; CGLContextObj ctx;
    if(CGLChoosePixelFormat(attrs,&pf,&n)||!n)fail("offscreen OpenGL 4.1 unavailable. Run on a Mac with GPU access.");
    if(CGLCreateContext(pf,NULL,&ctx)||CGLSetCurrentContext(ctx))fail("cannot open offscreen context");
    CGLDestroyPixelFormat(pf);
    if(getenv("LENS_DEBUG")) fprintf(stderr,"%s | %s\n",glGetString(GL_RENDERER), glGetString(GL_VERSION));
    glDisable(GL_DITHER);glDisable(GL_DEPTH_TEST);glDisable(GL_BLEND);glPixelStorei(GL_PACK_ALIGNMENT,1);
    GLuint vao; glGenVertexArrays(1,&vao);glBindVertexArray(vao);
    const char *file="orrery.glsl";
    char *common=readText("core.glsl");
    GLuint scene=first+count>47?program(common,file):0;
    GLuint entrance=first<47?entranceProgram(common):0;
    free(common);
    GLuint bright=program("","bright.glsl"), grade=program("","grade.glsl");
    GLuint fbo[3];glGenFramebuffers(3,fbo);
    noiseTable();
    int sw=w,sh=h;
    const char *scale=getenv("LENS_SCALE");
    if(scale) {
        float s=atof(scale); if(s>=1.f&&s<=3.f){sw=w*s+.5f; sh=h*s+.5f;}
    }
    int bw=(w+1)/2,bh=(h+1)/2;
    target(fbo[0],1,sw,sh,GL_RGBA16F);
    target(fbo[1],2,bw,bh,GL_RGBA16F);
    target(fbo[2],3,w,h,GL_RGBA8);
    size_t bytes=(size_t)w*h*4;
    uint8_t *pixels=malloc(bytes);if(!pixels)fail("capture buffer allocation");
    for(int i=first;i<first+count;++i){
        float t=total>1?(float)i/(total-1):0.f;
        draw(fbo[0],i<47?entrance:scene,sw,sh,t,i);
        draw(fbo[1],bright,bw,bh,t,i);
        glBindFramebuffer(GL_FRAMEBUFFER,fbo[2]);
        glActiveTexture(GL_TEXTURE2);glGenerateMipmap(GL_TEXTURE_2D);
        draw(fbo[2],grade,w,h,t,i);
        glReadPixels(0,0,w,h,GL_RGBA,GL_UNSIGNED_BYTE,pixels); ck("RGBA read");
        if(fwrite(pixels,1,bytes,stdout)!=bytes) fail("output pipe closed");
    }
    free(pixels); fflush(stdout);
    CGLSetCurrentContext(NULL); CGLDestroyContext(ctx);return 0;
}
