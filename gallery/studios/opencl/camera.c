/* Host for the OpenCL food studio. All image synthesis happens on device. */
#define CL_SILENCE_DEPRECATION
#include <OpenCL/opencl.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <errno.h>
#include <string.h>
#define CHECK(v) do { cl_int status_=(v); if(status_!=CL_SUCCESS) {fprintf(stderr,"OpenCL error %d, %s at %d\n",status_,#v,__LINE__);exit(1);} } while(0)

static char *readsrc(const char *path) {
    FILE *fp=fopen(path,"rb");
    if(!fp){perror(path);exit(1);}
    fseek(fp,0,SEEK_END);
    long len=ftell(fp);
    rewind(fp);
    char *src=malloc(len+2);
    if(!src || fread(src,1,len,fp)!=(size_t)len){fprintf(stderr,"Cannot read %s\n",path);exit(1);}
    fclose(fp);
    src[len]='\n'; src[len+1]=0;
    return src;
}
static double seconds(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC,&t);
    return t.tv_sec+t.tv_nsec*1e-9;
}

int main(int argc,char **argv) {
    if(argc!=7){fprintf(stderr,"usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL\n");return 1;}
    int id=atoi(argv[1]),width=atoi(argv[2]),height=atoi(argv[3]),first=atoi(argv[4]),count=atoi(argv[5]),total=atoi(argv[6]);
    if(id<1 || id>15 || width<1 || height<1 || width>16384 || height>16384 || first<0 || count<1 || total<1 || first>total-count){
        fprintf(stderr,"Invalid dimensions, frame interval or film ID\n");return 1;
    }
    char filename[24];
    snprintf(filename,sizeof(filename),"shot%02d.cl",id);
    const char *src[]={readsrc("lens.cl"),readsrc(filename),readsrc("print.cl")};
    double start=seconds();
    cl_platform_id platform;
    cl_device_id dev;
    CHECK(clGetPlatformIDs(1,&platform,0));
    if(clGetDeviceIDs(platform,CL_DEVICE_TYPE_GPU,1,&dev,0)!=CL_SUCCESS) {
        fprintf(stderr,"No Apple OpenCL GPU visible. Run outside a graphics-restricted sandbox.\n");
        return 1;
    }
    cl_int err;
    cl_context ctx=clCreateContext(NULL,1,&dev,NULL,NULL,&err);CHECK(err);
    cl_command_queue queue=clCreateCommandQueue(ctx,dev,0,&err);CHECK(err);
    cl_program program=clCreateProgramWithSource(ctx,3,src,NULL,&err);CHECK(err);
    err=clBuildProgram(program,1,&dev,"-cl-std=CL1.2 -cl-fast-relaxed-math",NULL,NULL);
    if(err!=CL_SUCCESS) {
        char log[32768];
        clGetProgramBuildInfo(program,dev,CL_PROGRAM_BUILD_LOG,sizeof(log),log,0);
        fprintf(stderr,"Build failed for %s\n%s\n",filename,log);
        return 1;
    }
    for(int i=0;i<3;i++) free((void*)src[i]);
    cl_kernel render=clCreateKernel(program,"expose",&err);CHECK(err);
    cl_kernel develop=clCreateKernel(program,"develop",&err);CHECK(err);
    size_t xy[2]={width,height}, nbytes=(size_t)width*(size_t)height*3;
    cl_mem hdr=clCreateBuffer(ctx,CL_MEM_READ_WRITE,xy[0]*xy[1]*4*sizeof(cl_float),NULL,&err);CHECK(err);
    cl_mem out=clCreateBuffer(ctx,CL_MEM_WRITE_ONLY,nbytes,NULL,&err);CHECK(err);
    unsigned char *frame=malloc(nbytes); if(!frame) return 1;
    CHECK(clSetKernelArg(render,0,sizeof(cl_mem),&hdr));
    CHECK(clSetKernelArg(render,2,sizeof(int),&total));
    CHECK(clSetKernelArg(develop,0,sizeof(cl_mem),&hdr));
    CHECK(clSetKernelArg(develop,1,sizeof(cl_mem),&out));
    int timed = getenv("POLY_TIMING")!=NULL;
    double last=seconds();
    if(timed) fprintf(stderr,"Startup %.3fs\n",last-start);
    for(int f=first;f<first+count;f++){
        CHECK(clSetKernelArg(render,1,sizeof(int),&f));
        CHECK(clEnqueueNDRangeKernel(queue,render,2,NULL,xy,NULL,0,NULL,NULL));
        CHECK(clEnqueueNDRangeKernel(queue,develop,2,NULL,xy,NULL,0,NULL,NULL));
        CHECK(clEnqueueReadBuffer(queue,out,CL_TRUE,0,nbytes,frame,0,NULL,NULL));
        double now=seconds();
        if(timed) fprintf(stderr,"Frame %d GPU %.3fs\n",f,now-last);
        if(fwrite(frame,1,nbytes,stdout)!=nbytes) return 1;
        last=seconds();
    }
    free(frame);
    clReleaseMemObject(hdr); clReleaseMemObject(out);
    clReleaseKernel(render); clReleaseKernel(develop);
    clReleaseProgram(program); clReleaseCommandQueue(queue); clReleaseContext(ctx);
    return fflush(stdout)!=0;
}
