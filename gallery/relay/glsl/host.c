// One texel is one stereo frame. No mixer or audio processing in this file.
#define GL_SILENCE_DEPRECATION
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl3.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>

enum { W = 768, H = 500, N = W * H * 2 };
static float samples[N];
static unsigned char bytes[N*2];
static void fail(const char *s){ fprintf(stderr, "%s\n", s); exit(1); }
static GLuint compile(GLenum type, const char *text){
    GLuint id=glCreateShader(type);
    glShaderSource(id,1,&text,NULL);
    glCompileShader(id);
    GLint ok; glGetShaderiv(id,GL_COMPILE_STATUS,&ok);
    if(!ok){
        char log[8192]; glGetShaderInfoLog(id,sizeof log,NULL,log); fail(log);
    }
    return id;
}
int main(int argc,char **argv){
    if(argc!=2)fail("Missing stem selector");
    FILE *f=fopen("synthesis.glsl","rb");
    if(!f)fail("Cannot open synthesis.glsl");
    fseek(f,0,SEEK_END);long length=ftell(f);rewind(f);
    if(length<=0||length>1000000)fail("Invalid shader length");
    char *text=malloc(length+1);
    if(!text||fread(text,1,length,f)!=(size_t)length)fail("Cannot read shader");
    text[length]=0;fclose(f);
    CGLPixelFormatAttribute a[]={kCGLPFAOpenGLProfile,(CGLPixelFormatAttribute)kCGLOGLPVersion_GL4_Core,kCGLPFAAllowOfflineRenderers,kCGLPFAAccelerated,0};
    CGLPixelFormatObj pf; GLint formats=0; CGLContextObj context;
    if(CGLChoosePixelFormat(a,&pf,&formats)||!formats)fail("Offscreen OpenGL 4.1 needs GPU access");
    if(CGLCreateContext(pf,NULL,&context)||CGLSetCurrentContext(context))fail("Cannot create CGL context");
    CGLDestroyPixelFormat(pf);
    GLuint program=glCreateProgram();
    glAttachShader(program,compile(GL_VERTEX_SHADER,
        "#version 410 core\nvoid main(){gl_Position=vec4(gl_VertexID==1?3.:-1.,gl_VertexID==2?3.:-1.,0.,1.);}\n"));
    glAttachShader(program,compile(GL_FRAGMENT_SHADER,text));
    free(text);glLinkProgram(program);
    GLint ok;glGetProgramiv(program,GL_LINK_STATUS,&ok);
    if(!ok){char log[8192];glGetProgramInfoLog(program,sizeof log,NULL,log);fail(log);}
    glUseProgram(program);
    glUniform1i(glGetUniformLocation(program,"stem"),!strcmp(argv[1],"note")?2:!strcmp(argv[1],"world")?1:0);
    GLuint vao,tex,fbo;
    glGenVertexArrays(1,&vao);glBindVertexArray(vao);
    glGenTextures(1,&tex);glBindTexture(GL_TEXTURE_2D,tex);
    glTexImage2D(GL_TEXTURE_2D,0,GL_RG32F,W,H,0,GL_RG,GL_FLOAT,NULL);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_NEAREST);
    glGenFramebuffers(1,&fbo);glBindFramebuffer(GL_FRAMEBUFFER,fbo);
    glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,tex,0);
    if(glCheckFramebufferStatus(GL_FRAMEBUFFER)!=GL_FRAMEBUFFER_COMPLETE)fail("Incomplete sample framebuffer");
    glViewport(0,0,W,H);glDisable(GL_DITHER);
    glDrawArrays(GL_TRIANGLES,0,3);
    glReadPixels(0,0,W,H,GL_RG,GL_FLOAT,samples);
    if(glGetError()!=GL_NO_ERROR)fail("GPU synthesis failed");
    CGLSetCurrentContext(NULL);CGLDestroyContext(context);
    for(int i=0;i<N;i++){
        float x=samples[i];
        if(!isfinite(x)||fabsf(x)>=1.f)fail("Non-finite or out-of-range sample");
        uint16_t y=(uint16_t)(int16_t)lrintf(x*32767.f);
        bytes[2*i]=(unsigned char)y;bytes[2*i+1]=(unsigned char)(y>>8);
    }
    if(fwrite(bytes,1,sizeof bytes,stdout)!=sizeof bytes)fail("PCM stream closed early");
    return 0;
}
