// Native bridge only. The scene, animation, optics, mesh and shading live
// in the OpenCL program. A blocking read returns exactly one RGB frame.
#define CL_SILENCE_DEPRECATION
#include <OpenCL/opencl.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>

#include <stdarg.h>
#include <time.h>
#define OK(x) do { cl_int e_ = (x); if (e_) { fprintf(stderr,"OpenCL %d on line %d\n",e_,__LINE__); exit(1); } } while (0)
static cl_context ctx;
static cl_command_queue queue;
static cl_program prog;
static int profiling;
static double seconds(void){ struct timespec ts; clock_gettime(CLOCK_MONOTONIC,&ts); return ts.tv_sec + ts.tv_nsec / 1.e9; }
static cl_mem allocate(size_t bytes) {
    cl_int err;
    cl_mem m=clCreateBuffer(ctx,CL_MEM_READ_WRITE,bytes,0,&err);
    OK(err);
    return m;
}
static void pass(const char *name,size_t items,size_t group,const char *fmt,...) {
    double start=seconds();
    cl_int err;
    cl_kernel k=clCreateKernel(prog,name,&err);
    OK(err);
    va_list args;
    va_start(args,fmt);
    for(int i=0;fmt[i];++i) {
        if(fmt[i]=='i') { int v=va_arg(args,int); OK(clSetKernelArg(k,i,sizeof(v),&v)); }
        else { cl_mem m=va_arg(args,cl_mem); OK(clSetKernelArg(k,i,sizeof(m),&m)); }
    }
    va_end(args);
    items=((items+group-1)/group)*group;
    OK(clEnqueueNDRangeKernel(queue,k,1,0,&items,&group,0,0,0));
    clReleaseKernel(k);
    if(profiling){OK(clFinish(queue));fprintf(stderr," %s %.2fms",name,1000.*(seconds()-start));}
}
static char *file(const char *name){
    FILE *fp=fopen(name,"rb");
    if(!fp){perror(name);exit(1);}
    fseek(fp,0,SEEK_END);size_t n=ftell(fp);rewind(fp);
    char *src=malloc(n+2);
    if(!src||fread(src,1,n,fp)!=n)exit(1);
    fclose(fp);src[n]='\n';src[n+1]=0;return src;
}
int main(int argc,char **argv){
    if(argc!=7){fprintf(stderr,"Usage: ./render 6 WIDTH HEIGHT FIRST COUNT TOTAL\n");return 2;}
    int shot=atoi(argv[1]),w=atoi(argv[2]),h=atoi(argv[3]),start=atoi(argv[4]),n=atoi(argv[5]),total=atoi(argv[6]);
    if(shot!=6||w<1||h<1||start<0||n<1||total<start+n)return 2;
    size_t pixels=(size_t)w*h;
    profiling=getenv("CL_PROFILE")!=NULL;
    double before=seconds();
    cl_device_id dev;cl_int err;
    err=clGetDeviceIDs(NULL,CL_DEVICE_TYPE_GPU,1,&dev,NULL);
    if(err){fprintf(stderr,"No OpenCL GPU (error %d). Use a session with Metal access.\n",err);return 1;}
    ctx=clCreateContext(NULL,1,&dev,0,0,&err);OK(err);
    queue=clCreateCommandQueue(ctx,dev,0,&err);OK(err);
    const char *src[]={file("base.cl"),file("rider.cl"),file("mesh.cl"),file("coast.cl"),file("light.cl")};
    prog=clCreateProgramWithSource(ctx,sizeof(src)/sizeof(*src),src,0,&err);OK(err);
    for(size_t i=0;i<sizeof(src)/sizeof(*src);++i)free((void *)src[i]);
    err=clBuildProgram(prog,1,&dev,"-cl-std=CL1.2 -cl-fast-relaxed-math",NULL,NULL);
    if(err){
        char log[12001]={0};
        size_t len=0;
        clGetProgramBuildInfo(prog,dev,CL_PROGRAM_BUILD_LOG,0,0,&len);
        char *msg=calloc(len+1,1);
        if(msg)clGetProgramBuildInfo(prog,dev,CL_PROGRAM_BUILD_LOG,len,msg,NULL);
        fprintf(stderr,"%.*s\n",12000,msg?msg:log);
        return 1;
    }
    if(profiling)fprintf(stderr,"compile %.2fms\n",(seconds()-before)*1000.);
    const int surfaces=6144,vertices=475000,faces=850000;
    const int sm=w>1920?3072:2048;
    cl_mem meta=allocate(4096),surf=allocate(surfaces*256),vert=allocate(vertices*64),face=allocate(faces*16);
    cl_mem shadow=allocate(sm*sm*4),depth=allocate(16*pixels),index=allocate(16*pixels);
    cl_mem film=allocate(16*pixels),rgb=allocate(3*pixels);
    unsigned char *out=malloc(3*pixels);
    if(!out){perror("RGB allocation");return 1;}
    for(int f=start;f<start+n;++f){
        double t=seconds();
        pass("model",1,1,"mmiiiii",meta,surf,w,h,f,total,sm);
        int size[8];
        OK(clEnqueueReadBuffer(queue,meta,CL_TRUE,0,sizeof(size),size,0,NULL,NULL));
        if(profiling)fprintf(stderr," (%ds %dv %df) %dx%d",size[0],size[1],size[2], size[4],size[5]);
        if(size[0]>surfaces||size[1]>vertices||size[2]>faces||size[0]<=0){fprintf(stderr,"Exceeded model budget: %d %d %d\n",size[0],size[1],size[2]);return 1;}
        size_t groups=(size_t)size[0]*64;
        pass("shape",groups,64,"mmmm",meta,surf,vert,face);
        pass("normals",groups,64,"mmm",meta,surf,vert);
        pass("wipe",pixels>(size_t)sm*sm?pixels:(size_t)sm*sm,128,"mmmmii",shadow,depth,index,film,(int)pixels,sm*sm);
        for(int phase=0;phase<3;phase++)
            pass("raster",size[2],64,"mmmmmmi",meta,vert,face,shadow,depth,index,phase);
        pass("surge",32768,64,"mm",meta,film);
        pass("beauty",pixels,64,"mmmmmmmm",meta,surf,vert,face,shadow,depth,index,film);
        pass("print",pixels,64,"mmm",meta,film,rgb);
        OK(clEnqueueReadBuffer(queue,rgb,CL_TRUE,0,3*pixels,out,0,0,0));
        if(profiling)fprintf(stderr,"  %.3fs\n",seconds()-t);
        if(fwrite(out,1,3*pixels,stdout)!=3*pixels)return 1;
    }
    free(out);
    cl_mem buffers[]={meta,surf,vert,face,shadow,depth,index,film,rgb};
    for(size_t i=0;i<sizeof(buffers)/sizeof(*buffers);i++)clReleaseMemObject(buffers[i]);
    clReleaseProgram(prog);
    clReleaseCommandQueue(queue);
    clReleaseContext(ctx);
    return fflush(stdout)!=0;
}
