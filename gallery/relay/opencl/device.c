/* Compile the score, dispatch one work item per stereo sample, and copy PCM. */
#define CL_SILENCE_DEPRECATION
#include <OpenCL/opencl.h>
#include <stdlib.h>
#include <stdio.h>

#define REQUIRE(code) do {cl_int rc=(code); if(rc!=CL_SUCCESS) {fprintf(stderr,"OpenCL returned %d at %d\n",rc,__LINE__);return 1;}} while(0)

int main(int argc, char **argv) {
    if(argc!=2)return 1;
    const int mode=atoi(argv[1]);
    const size_t frames=384000, bytes=frames*sizeof(cl_short2);
    FILE *fp=fopen("pith.cl","rb");
    if(!fp){perror("pith.cl");return 1;}
    fseek(fp,0,SEEK_END);
    size_t n=ftell(fp);
    rewind(fp);
    char *buf=malloc(n);
    if(!buf||fread(buf,1,n,fp)!=n)return 1;
    fclose(fp);
    const char *src=buf;
    cl_platform_id platform;
    cl_device_id gpu;
    cl_int result;
    REQUIRE(clGetPlatformIDs(1,&platform,NULL));
    REQUIRE(clGetDeviceIDs(platform,CL_DEVICE_TYPE_GPU,1,&gpu,NULL));
    cl_context ctx=clCreateContext(NULL,1,&gpu,NULL,NULL,&result); REQUIRE(result);
    cl_command_queue q=clCreateCommandQueue(ctx,gpu,0,&result); REQUIRE(result);
    cl_program pgm=clCreateProgramWithSource(ctx,1,&src,&n,&result); REQUIRE(result);
    free(buf);
    result=clBuildProgram(pgm,1,&gpu,"-cl-std=CL1.2",NULL,NULL);
    if(result!=CL_SUCCESS) {
        char log[32768]={0};
        clGetProgramBuildInfo(pgm,gpu,CL_PROGRAM_BUILD_LOG,sizeof(log)-1,log,NULL);
        fputs(log,stderr);return 1;
    }
    cl_kernel k=clCreateKernel(pgm,"play",&result); REQUIRE(result);
    cl_kernel pass=clCreateKernel(pgm,"speaker",&result); REQUIRE(result);
    cl_mem signal=clCreateBuffer(ctx,CL_MEM_READ_WRITE,frames*sizeof(cl_float2),NULL,&result); REQUIRE(result);
    cl_mem out=clCreateBuffer(ctx,CL_MEM_WRITE_ONLY,bytes,NULL,&result); REQUIRE(result);
    REQUIRE(clSetKernelArg(k,0,sizeof(signal),&signal));
    REQUIRE(clSetKernelArg(k,1,sizeof(mode),&mode));
    REQUIRE(clEnqueueNDRangeKernel(q,k,1,NULL,&frames,NULL,0,NULL,NULL));
    REQUIRE(clSetKernelArg(pass,0,sizeof(signal),&signal));
    REQUIRE(clSetKernelArg(pass,1,sizeof(out),&out));
    REQUIRE(clEnqueueTask(q,pass,0,NULL,NULL));
    void *pcm=malloc(bytes);
    if(!pcm)return 1;
    REQUIRE(clEnqueueReadBuffer(q,out,CL_TRUE,0,bytes,pcm,0,NULL,NULL));
    if(fwrite(pcm,1,bytes,stdout)!=bytes)return 1;
    free(pcm);
    clReleaseMemObject(signal);clReleaseMemObject(out);
    clReleaseKernel(pass);clReleaseKernel(k);clReleaseProgram(pgm);
    clReleaseCommandQueue(q);clReleaseContext(ctx);
    return fflush(stdout)!=0;
}
