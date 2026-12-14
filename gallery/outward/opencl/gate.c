#define CL_SILENCE_DEPRECATION
#include <OpenCL/opencl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "move.h"

#define CALL(e) do { cl_int code=(e);if(code){fprintf(stderr,"%s at %d returned %d\n",#e,__LINE__,code);exit(1);}}while(0)
static const char *source(const char *name){
    FILE *fp=fopen(name,"rb");
    if(!fp){perror(name);exit(1);}
    fseek(fp,0,SEEK_END);
    long n=ftell(fp);
    rewind(fp);
    char *s=malloc(n+2);
    if(!s||fread(s,1,n,fp)!=(size_t)n)exit(1);
    fclose(fp);
    s[n]='\n';s[n+1]=0;
    return s;
}
static double now(void){
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC,&t);
    return t.tv_sec+t.tv_nsec*1e-9;
}
int main(int argc,char **argv){
    if(argc==2&&!strcmp(argv[1],"track")){
        for(int f=0;f<48;f++){
            Pose p=pose(f);
            printf("%.10g %.10g %.10g %.10g\n",p.tx,p.ty,p.scale,p.degrees);
        }
        return 0;
    }
    if(argc!=5){fputs("./render WIDTH HEIGHT FIRST COUNT\n",stderr);return 1;}
    int w=atoi(argv[1]),h=atoi(argv[2]),first=atoi(argv[3]),count=atoi(argv[4]);
    if(w<1||h<1||w>16384||h>16384||first<0||count<1||first>144-count)return 1;
    cl_platform_id platform;
    cl_device_id gpu;
    cl_int err;
    CALL(clGetPlatformIDs(1,&platform,NULL));
    CALL(clGetDeviceIDs(platform,CL_DEVICE_TYPE_GPU,1,&gpu,NULL));
    cl_context ctx=clCreateContext(NULL,1,&gpu,NULL,NULL,&err);CALL(err);
    cl_command_queue queue=clCreateCommandQueue(ctx,gpu,0,&err);CALL(err);
    const char *sources[]={source("move.h"),source("optics.cl"),source("island.cl"),source("table.cl"),
                          source("crystal.cl"),source("punch.cl"),source("souvenir.cl")};
    int files=sizeof(sources)/sizeof(*sources);
    cl_program program=clCreateProgramWithSource(ctx,files,sources,NULL,&err);CALL(err);
    for(int i=0;i<files;i++)free((void*)sources[i]);
    err=clBuildProgram(program,1,&gpu,"-cl-std=CL1.2 -cl-fast-relaxed-math",NULL,NULL);
    if(err!=CL_SUCCESS){
        char log[32768]={0};
        clGetProgramBuildInfo(program,gpu,CL_PROGRAM_BUILD_LOG,sizeof(log)-1,log,NULL);
        fprintf(stderr,"%s\n",log);return 1;
    }
    cl_kernel expose=clCreateKernel(program,"expose",&err);CALL(err);
    cl_kernel develop=clCreateKernel(program,"develop",&err);CALL(err);
    size_t shape[2]={w,h},bytes=(size_t)w*h*4;
    unsigned char *pixels=malloc(bytes);
    if(!pixels)return 1;
    cl_mem hdr=clCreateBuffer(ctx,CL_MEM_READ_WRITE,bytes*sizeof(float),NULL,&err);CALL(err);
    cl_mem out=clCreateBuffer(ctx,CL_MEM_WRITE_ONLY,bytes,NULL,&err);CALL(err);
    CALL(clSetKernelArg(expose,0,sizeof(hdr),&hdr));
    CALL(clSetKernelArg(develop,0,sizeof(hdr),&hdr));
    CALL(clSetKernelArg(develop,1,sizeof(out),&out));
    for(int i=first;i<first+count;i++){
        double then=now();
        CALL(clSetKernelArg(expose,1,sizeof(i),&i));
        CALL(clSetKernelArg(develop,2,sizeof(i),&i));
        if(i==0) memset(pixels,0,bytes);
        else{
            CALL(clEnqueueNDRangeKernel(queue,expose,2,NULL,shape,NULL,0,NULL,NULL));
            CALL(clEnqueueNDRangeKernel(queue,develop,2,NULL,shape,NULL,0,NULL,NULL));
            CALL(clEnqueueReadBuffer(queue,out,CL_TRUE,0,bytes,pixels,0,NULL,NULL));
        }
        if(getenv("POLY_TIMING"))fprintf(stderr,"Frame %d %.3fs\n",i,now()-then);
        if(fwrite(pixels,1,bytes,stdout)!=bytes)return 1;
    }
    free(pixels);
    clReleaseMemObject(hdr);clReleaseMemObject(out);
    clReleaseKernel(expose);clReleaseKernel(develop);clReleaseProgram(program);
    clReleaseCommandQueue(queue);clReleaseContext(ctx);
    return fflush(stdout)!=0;
}
