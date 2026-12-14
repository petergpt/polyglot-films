// Generic CGL host. The draw list, all transforms, geometry, timing, lighting
// and grading are specified in the GLSL files, re-read on every launch.
#define GL_SILENCE_DEPRECATION
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl3.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {char name[90]; GLuint id;} Program;
typedef struct {GLuint array,program; int x,y,count,group,kind;} Batch;
static Batch batches[256];
static Program shaders[48];
static int nprograms=0,nbatches=0,exposures=1;
static char *common;
static char *readfile(const char *name){
    FILE *f=fopen(name,"rb");
    if(!f){perror(name);exit(1);}
    fseek(f,0,SEEK_END);long size=ftell(f);rewind(f);
    char *text=calloc(size+2,1);
    if(!text||fread(text,1,size,f)!=(size_t)size){perror(name);exit(1);}
    text[size]='\n';
    fclose(f);return text;
}
static void check(const char *where){
    int e=glGetError();
    if(e){fprintf(stderr,"GL error %x at %s\n",e,where);exit(2);}
}
static GLuint compile(const char *name,int stage){
    char path[128];snprintf(path,sizeof path,"%s.glsl",name);
    char *code=readfile(path);
    const char *parts[]={"#version 410 core\n",stage==GL_VERTEX_SHADER?"#define VERTEX\n":"#define FRAGMENT\n",common,"\n#line 1 1\n",code};
    GLuint o=glCreateShader(stage);glShaderSource(o,5,parts,NULL);glCompileShader(o);free(code);
    GLint ok;glGetShaderiv(o,GL_COMPILE_STATUS,&ok);
    if(!ok){
        char log[4096]={0};glGetShaderInfoLog(o,sizeof log,NULL,log);
        fprintf(stderr,"%s (0 = shared, 1 = local)\n%s\n",path,log);exit(2);
    }
    return o;
}
static GLuint program(const char *vert,const char *frag){
    char key[90]; snprintf(key,sizeof key,"%s/%s",vert,frag);
    for(int i=0;i<nprograms;i++) if(!strcmp(shaders[i].name,key))return shaders[i].id;
    GLuint id=glCreateProgram();
    GLuint v=compile(vert,GL_VERTEX_SHADER),f=compile(frag,GL_FRAGMENT_SHADER);
    glAttachShader(id,v);glAttachShader(id,f);glLinkProgram(id);
    glDeleteShader(v);glDeleteShader(f);
    GLint ok;glGetProgramiv(id,GL_LINK_STATUS,&ok);
    if(!ok){
        char log[4096]={0};glGetProgramInfoLog(id,sizeof log,NULL,log);
        fprintf(stderr,"link %s\n%s\n",key,log);exit(2);
    }
    strcpy(shaders[nprograms].name,key);shaders[nprograms++].id=id;
    return id;
}
// An integer UV grid, reused by all instances of a batch.
static GLuint grid(int x,int y){
    for(int i=0;i<nbatches;i++) if(batches[i].x==x&&batches[i].y==y)return batches[i].array;
    GLuint vao,ibo;glGenVertexArrays(1,&vao);glBindVertexArray(vao);
    glGenBuffers(1,&ibo);glBindBuffer(GL_ELEMENT_ARRAY_BUFFER,ibo);
    unsigned *v=malloc(sizeof(*v)*6*x*y), *p=v;
    for(int i=0;i<y;i++)for(int j=0;j<x;j++){
        unsigned a=i*(x+1)+j,b=a+x+1;
        *p++=a;*p++=a+1;*p++=b;*p++=b;*p++=a+1;*p++=b+1;
    }
    glBufferData(GL_ELEMENT_ARRAY_BUFFER,sizeof(*v)*6*x*y,v,GL_STATIC_DRAW);
    free(v);return vao;
}
static void readscene(void){
    common=readfile("rider.glsl");
    const char *line=common;
    const char *count=strstr(common,"// @exposures ");
    if(count)sscanf(count,"// @exposures %d",&exposures);
    while((line=strstr(line,"// @mesh "))){
        line+=9;char v[36],f[36],mode[10];Batch b={0};
        if(sscanf(line,"%35s %35s %d %d %d %d %9s",v,f,&b.group,&b.x,&b.y,&b.count,mode)!=7){fprintf(stderr,"invalid grid specification\n");exit(2);}
        b.kind=!strcmp(mode,"shadow")?0:!strcmp(mode,"solid")?1:!strcmp(mode,"glass")?2:3;
        b.program=program(v,f);b.array=grid(b.x,b.y);
        batches[nbatches++]=b;
    }
}
static GLuint texture(int w,int h,int depth,int hdr,int compare){
    GLuint id;glGenTextures(1,&id);glBindTexture(GL_TEXTURE_2D,id);
    glTexImage2D(GL_TEXTURE_2D,0,depth?GL_DEPTH_COMPONENT24:(hdr?GL_RGBA16F:GL_RGBA8),w,h,0,depth?GL_DEPTH_COMPONENT:GL_RGBA,depth?GL_UNSIGNED_INT:GL_FLOAT,NULL);
    GLint filter=(depth&&!compare)?GL_NEAREST:GL_LINEAR;
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,filter);glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,filter);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
    if(compare){
        glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_COMPARE_MODE,GL_COMPARE_REF_TO_TEXTURE);
        glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_COMPARE_FUNC,GL_LEQUAL);
    }
    return id;
}
static GLuint frame(GLuint color,GLuint depth){
    GLuint id;glGenFramebuffers(1,&id);glBindFramebuffer(GL_FRAMEBUFFER,id);
    if(color)glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,color,0);
    else{glDrawBuffer(GL_NONE);glReadBuffer(GL_NONE);}
    if(depth)glFramebufferTexture2D(GL_FRAMEBUFFER,GL_DEPTH_ATTACHMENT,GL_TEXTURE_2D,depth,0);
    if(glCheckFramebufferStatus(GL_FRAMEBUFFER)!=GL_FRAMEBUFFER_COMPLETE){fprintf(stderr,"incomplete render target\n");exit(3);}
    return id;
}
static GLuint multisample(int w,int h,int n){
    GLuint id,b[2];glGenFramebuffers(1,&id);glBindFramebuffer(GL_FRAMEBUFFER,id);
    glGenRenderbuffers(2,b);
    for(int k=0;k<2;k++){
        glBindRenderbuffer(GL_RENDERBUFFER,b[k]);
        glRenderbufferStorageMultisample(GL_RENDERBUFFER,n,k?GL_DEPTH_COMPONENT24:GL_RGBA16F,w,h);
        glFramebufferRenderbuffer(GL_FRAMEBUFFER,k?GL_DEPTH_ATTACHMENT:GL_COLOR_ATTACHMENT0,GL_RENDERBUFFER,b[k]);
    }
    if(glCheckFramebufferStatus(GL_FRAMEBUFFER)!=GL_FRAMEBUFFER_COMPLETE){fprintf(stderr,"unsupported multisampling\n");exit(3);}
    return id;
}
static void bind(int unit,GLuint tex){glActiveTexture(GL_TEXTURE0+unit);glBindTexture(GL_TEXTURE_2D,tex);}
static void draw(int pass,int w,int h,float t,int phase){
    glEnable(GL_DEPTH_TEST);glDepthMask(GL_TRUE);glDepthFunc(GL_LEQUAL);
    glDisable(GL_BLEND);if(pass!=2||phase==0)glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT);
    GLuint previous=0;int kind=-1;
    for(int k=0;k<nbatches;k++){
        Batch b=batches[k];
        if((pass==1&&b.kind!=0)||((pass==2)!=(b.kind==3)))continue;
        if(kind!=b.kind){
            if(b.kind>=2){glEnable(GL_BLEND);glDepthMask(GL_FALSE);}
            else {glDisable(GL_BLEND);glDepthMask(GL_TRUE);}
            kind=b.kind;
        }
        GLuint id=b.program;
        if(previous!=id){
            glUseProgram(id);
            glUniform1f(glGetUniformLocation(id,"clockTime"),t);
            glUniform1i(glGetUniformLocation(id,"phase"),phase);
            glUniform2f(glGetUniformLocation(id,"size"),w,h);
            glUniform1i(glGetUniformLocation(id,"pass"),pass);
            glUniform1i(glGetUniformLocation(id,"shade"),0);
            glUniform1i(glGetUniformLocation(id,"film"),1);
            glUniform1i(glGetUniformLocation(id,"zbuf"),2);
            previous=id;
        }
        glUniform1i(glGetUniformLocation(id,"group"),b.group);
        glUniform2i(glGetUniformLocation(id,"cells"),b.x,b.y);
        glBindVertexArray(b.array);
        glDrawElementsInstanced(GL_TRIANGLES,6*b.x*b.y,GL_UNSIGNED_INT,0,b.count);
    }
    glDepthMask(GL_TRUE);check("drawing grids");
}
int main(int argc,char **argv){
    if(argc!=7||atoi(argv[1])!=6){fprintf(stderr,"usage: ./render 6 WIDTH HEIGHT FIRST COUNT TOTAL\n");return 1;}
    int w=atoi(argv[2]),h=atoi(argv[3]),start=atoi(argv[4]),n=atoi(argv[5]),total=atoi(argv[6]);
    if(w<=0||h<=0||start<0||n<0||total<1||start+n>total)return 1;
    CGLPixelFormatAttribute a[]={kCGLPFAOpenGLProfile,(CGLPixelFormatAttribute)kCGLOGLPVersion_GL4_Core,kCGLPFAAccelerated,(CGLPixelFormatAttribute)0};
    CGLPixelFormatObj p;GLint count;CGLContextObj c;
    CGLError e=CGLChoosePixelFormat(a,&p,&count);
    if(e||!count){fprintf(stderr,"GPU context unavailable (%s). Requires normal Core Graphics access.\n",CGLErrorString(e));return 1;}
    e=CGLCreateContext(p,NULL,&c);CGLReleasePixelFormat(p);
    if(e){fprintf(stderr,"%s\n",CGLErrorString(e));return 1;}
    CGLSetCurrentContext(c);
    readscene();
    const int side=w>=1920?3072:1536;
    GLuint shadow=texture(side,side,1,0,1),light=frame(0,shadow);
    GLuint empty=texture(1,1,1,0,1);
    GLuint color=texture(w,h,0,1,0),depth=texture(w,h,1,0,0),resolve=frame(color,depth);
    GLuint ms=multisample(w,h,4),target=frame(texture(w,h,0,0,0),0);
    glBlendFunc(GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA);glEnable(GL_MULTISAMPLE);
    glDisable(GL_DITHER);glPixelStorei(GL_PACK_ALIGNMENT,1);
    check("setup");
    unsigned char *buf=malloc(4*w*h), *row=malloc(w*3);
    for(int i=start;i<start+n;i++){
        float t=6.f*i/total;
        // Let the driver resolve lazy shader variants and target layouts before
        // exposing any pixels. This first sample never enters the output.
        for(int sample=(i==start?-1:0);sample<exposures;sample++){
        int phase=sample<0?0:sample;
        bind(0,empty);bind(1,0);bind(2,0);
        glViewport(0,0,side,side);glBindFramebuffer(GL_FRAMEBUFFER,light);
        glEnable(GL_POLYGON_OFFSET_FILL);glPolygonOffset(1.2f,1.8f);
        draw(1,w,h,t,phase);glDisable(GL_POLYGON_OFFSET_FILL);
        glViewport(0,0,w,h);glBindFramebuffer(GL_FRAMEBUFFER,ms);
        bind(0,shadow);draw(0,w,h,t,phase);
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER,resolve);
        glBlitFramebuffer(0,0,w,h,0,0,w,h,GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT,GL_NEAREST);
        glBindFramebuffer(GL_FRAMEBUFFER,target);
        bind(1,color);glGenerateMipmap(GL_TEXTURE_2D);
        glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR_MIPMAP_LINEAR);
        bind(2,depth);draw(2,w,h,t,phase);
        if(sample<0)glFinish();
        }
        glReadPixels(0,0,w,h,GL_RGBA,GL_UNSIGNED_BYTE,buf);check("frame readback");
        for(int y=h-1;y>=0;y--){
            const unsigned char *src=buf+4*w*y;
            for(int j=0;j<w;j++){row[3*j]=src[4*j];row[3*j+1]=src[4*j+1];row[3*j+2]=src[4*j+2];}
            if(fwrite(row,1,w*3,stdout)!=(size_t)w*3)return 1;
        }
        fflush(stdout);
    }
    free(buf);free(row);free(common);
    CGLSetCurrentContext(NULL);CGLReleaseContext(c);return 0;
}
