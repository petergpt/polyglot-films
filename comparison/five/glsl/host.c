// Generic offline GLSL host for Core OpenGL. Each pass header in the scene
// specifies a target, triangle vertex count, instance count and blend mode.
#define GL_SILENCE_DEPRECATION 1
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl3.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
enum { NBUF=7, LAST=6, MAXPASS=32 };
typedef struct { int dst, nv, ni; char mode[24]; GLuint prog; } Pass;
static Pass pass[MAXPASS];
static GLuint fbo[NBUF], tex[NBUF], depth;
static int W,H;
static void fail(const char *s){ fprintf(stderr,"Render error: %s\n",s);exit(1); }
static void chk(void){ GLenum er=glGetError(); if(er){ fprintf(stderr,"GL error %d\n",er);exit(2); } }
static void init(void){
    CGLPixelFormatAttribute attrs[]={kCGLPFAOpenGLProfile,(CGLPixelFormatAttribute)kCGLOGLPVersion_GL4_Core,kCGLPFAAllowOfflineRenderers,0};
    CGLPixelFormatObj p; GLint count; CGLContextObj ctx;
    CGLError err=CGLChoosePixelFormat(attrs,&p,&count);
    if(err||!count)fail(CGLErrorString(err));
    err=CGLCreateContext(p,NULL,&ctx); if(err)fail(CGLErrorString(err));
    CGLSetCurrentContext(ctx);
    CGLReleasePixelFormat(p);
    GLuint vao; glGenVertexArrays(1,&vao); glBindVertexArray(vao);
    glGenRenderbuffers(1,&depth); glBindRenderbuffer(GL_RENDERBUFFER,depth);
    glRenderbufferStorage(GL_RENDERBUFFER,GL_DEPTH_COMPONENT24,W,H);
    glDisable(GL_DITHER);glDisable(GL_CULL_FACE);glDepthFunc(GL_LEQUAL);
    glViewport(0,0,W,H); glPixelStorei(GL_PACK_ALIGNMENT,1);
    chk();
}
static void allocTarget(int i){
    if(fbo[i])return;
    glGenFramebuffers(1,&fbo[i]);
    glBindFramebuffer(GL_FRAMEBUFFER,fbo[i]);
    glGenTextures(1,&tex[i]);glBindTexture(GL_TEXTURE_2D,tex[i]);
    glTexImage2D(GL_TEXTURE_2D,0,i==LAST?GL_RGBA8:GL_RGBA16F,W,H,0,GL_RGBA,GL_FLOAT,NULL);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
    glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,tex[i],0);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER,GL_DEPTH_ATTACHMENT,GL_RENDERBUFFER,depth);
    if(glCheckFramebufferStatus(GL_FRAMEBUFFER)!=GL_FRAMEBUFFER_COMPLETE)fail("framebuffer");
    chk();
}
static char *readfile(const char *name){
    FILE *f=fopen(name,"rb"); if(!f)fail(name); fseek(f,0,SEEK_END);long n=ftell(f);rewind(f);
    char *s=calloc(1,n+2); if(!s || fread(s,1,n,f)!=(size_t)n)fail(name);fclose(f);
    s[n]='\n';return s;
}
static GLuint shader(int k, GLenum type, const char *lib,const char *src){
    char header[160], log[16384]; GLint ok;
    snprintf(header,sizeof header,"#version 410 core\n#define PASS %d\n#define %s 1\n",k,type==GL_VERTEX_SHADER?"VERTEX":"FRAGMENT");
    const char *strings[]={header,lib,"\n#line 1\n",src};
    GLuint sh=glCreateShader(type);glShaderSource(sh,4,strings,NULL);glCompileShader(sh);
    glGetShaderiv(sh,GL_COMPILE_STATUS,&ok);if(!ok){glGetShaderInfoLog(sh,sizeof log,NULL,log);fprintf(stderr,"%s%s\n",header,log);exit(3);}return sh;
}
static void compile(Pass *p,int k,const char *lib,const char *src){
    GLuint vs=shader(k,GL_VERTEX_SHADER,lib,src),fs=shader(k,GL_FRAGMENT_SHADER,lib,src);
    GLuint pr=p->prog=glCreateProgram(); glAttachShader(pr,vs);glAttachShader(pr,fs);glLinkProgram(pr);
    GLint ok;glGetProgramiv(pr,GL_LINK_STATUS,&ok);if(!ok){char log[16384];glGetProgramInfoLog(pr,sizeof log,NULL,log);fail(log);}
    glDeleteShader(vs);glDeleteShader(fs);
    glUseProgram(pr);
    glUniform2f(glGetUniformLocation(pr,"res"),W,H);
    for(int j=0;j<LAST;j++){char un[16];snprintf(un,sizeof un,"buf%d",j);glUniform1i(glGetUniformLocation(pr,un),j);}
    chk();
}
static void draw(int n,float t){
    int old=-1;
    for(int k=0;k<n;k++){
        Pass *p=&pass[k]; int d=p->dst;
        glBindFramebuffer(GL_FRAMEBUFFER,fbo[d]);
        for(int j=0;j<LAST;j++){glActiveTexture(GL_TEXTURE0+j);glBindTexture(GL_TEXTURE_2D,j==d?0:tex[j]);}
        glDepthMask(GL_TRUE);
        if(old!=d){glClearColor(0,0,0,0);glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT);old=d;}
        if(strstr(p->mode,"depth"))glEnable(GL_DEPTH_TEST);else glDisable(GL_DEPTH_TEST);
        if(strstr(p->mode,"read"))glDepthMask(GL_FALSE);
        glEnable(GL_BLEND);
        if(strstr(p->mode,"add"))glBlendFunc(GL_ONE,GL_ONE);
        else if(strstr(p->mode,"over"))glBlendFunc(GL_ONE,GL_ONE_MINUS_SRC_ALPHA);
        else if(strstr(p->mode,"alpha"))glBlendFuncSeparate(GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA,GL_ONE,GL_ONE_MINUS_SRC_ALPHA);
        else glDisable(GL_BLEND);
        glUseProgram(p->prog);glUniform1f(glGetUniformLocation(p->prog,"time"),t);
        glDrawArraysInstanced(GL_TRIANGLES,0,p->nv,p->ni);
        chk();
    }
}
int main(int argc,char **argv){
    if(argc!=7)fail("film width height first count total");
    W=atoi(argv[2]);H=atoi(argv[3]);int start=atoi(argv[4]),count=atoi(argv[5]),total=atoi(argv[6]);
    if(W<=0||H<=0||start<0||count<0||total<1||start+count>total)fail("range");
    const char *src=readfile(argv[1]),*lib=readfile("lib.glsl");
    init();
    int n=0;
    for(const char *s=src;(s=strstr(s,"//! "));s+=4){
        if(n>=MAXPASS)fail("too many passes");
        Pass *p=&pass[n];
        if(sscanf(s+4,"%d %d %d %23s",&p->dst,&p->nv,&p->ni,p->mode)!=4||p->dst<0||p->dst>=NBUF)fail("pass description");
        allocTarget(p->dst);compile(p,n,lib,src);n++;
    }
    if(!n || pass[n-1].dst!=LAST)fail("final target");
    size_t bytes=(size_t)W*H*3;unsigned char *rgb=malloc(bytes);if(!rgb)fail("allocation");
    for(int i=start;i<start+count;i++){
        draw(n,(float)i*6.0f/(float)total);
        glReadPixels(0,0,W,H,GL_RGB,GL_UNSIGNED_BYTE,rgb);chk();
        if(fwrite(rgb,1,bytes,stdout)!=bytes)return 4;
    }
    return 0;
}
