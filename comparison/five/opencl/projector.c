// Minimal serial OpenCL 1.2 host. All image and time calculations live in the kernels.
#define CL_SILENCE_DEPRECATION
#include <OpenCL/opencl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define TRY(op) do { cl_int ec=(op); if(ec!=CL_SUCCESS){ fprintf(stderr,"%s: OpenCL error %d\n",#op,(int)ec);exit(2);} }while(0)
static const char* read_text(const char* name){
    FILE* f=fopen(name,"rb"); if(!f){perror(name); exit(2);}
    fseek(f,0,SEEK_END); long len=ftell(f); rewind(f);
    char* text=malloc(len+1); if(len<1||!text||fread(text,1,len,f)!=(size_t)len) exit(2);
    fclose(f);text[len]=0;return text;
}
typedef struct { cl_kernel kernel; size_t size[2]; } Pass;
int main(int argc,char **argv){
    if(argc!=7){fprintf(stderr,"usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL\n");return 2;}
    int id=atoi(argv[1]),w=atoi(argv[2]),h=atoi(argv[3]),start=atoi(argv[4]),count=atoi(argv[5]),total=atoi(argv[6]);
    if(id<1||id>5||w<1||h<1||start<0||count<1||start+count>total) return 2;
    const char* files[]={"","courser.cl","matinee.cl","butterfly.cl","offshore.cl","rose.cl"};
    const char* src[]={read_text("common.cl"),read_text(files[id])};
    cl_device_id device;
    TRY(clGetDeviceIDs(NULL,CL_DEVICE_TYPE_DEFAULT,1,&device,NULL));
    cl_int err;
    cl_context ctx=clCreateContext(NULL,1,&device,NULL,NULL,&err); TRY(err);
    cl_command_queue q=clCreateCommandQueue(ctx,device,0,&err); TRY(err);
    cl_program prog=clCreateProgramWithSource(ctx,2,src,NULL,&err); TRY(err);
    err=clBuildProgram(prog,1,&device,"-cl-std=CL1.2 -cl-fast-relaxed-math",NULL,NULL);
    if(err){
        size_t sz=0;clGetProgramBuildInfo(prog,device,CL_PROGRAM_BUILD_LOG,0,NULL,&sz);
        char* log=calloc(1,sz+1);clGetProgramBuildInfo(prog,device,CL_PROGRAM_BUILD_LOG,sz,log,NULL);fprintf(stderr,"%s\n",log); TRY(err);
    }
    size_t n=(size_t)w*h;
    unsigned char* output=malloc(n*3);
    cl_mem bufs[4]; size_t sizes[]={n*3,n*16,n*16,16*1024*1024};
    for(int j=0;j<4;j++){bufs[j]=clCreateBuffer(ctx,CL_MEM_READ_WRITE,sizes[j],NULL,&err); TRY(err);}
    Pass passes[20];int num=0;
    const char* lp=src[1];
    while((lp=strstr(lp,"// dispatch "))){
        char name[80]; int x,y;
        lp+=12;
        if(sscanf(lp,"%79s %d %d",name,&x,&y)!=3||num>=20) return 2;
        Pass* pass=&passes[num++];pass->size[0]=x?x:w;pass->size[1]=y?y:h;
        cl_kernel k=pass->kernel=clCreateKernel(prog,name,&err); TRY(err);
        for(int j=0;j<4;j++) TRY(clSetKernelArg(k,j,sizeof(cl_mem),&bufs[j]));
        TRY(clSetKernelArg(k,4,sizeof(w),&w));TRY(clSetKernelArg(k,5,sizeof(h),&h));
    }
    if(!num) return 2;
    for(int frame=start;frame<start+count;frame++){
        float t=6.f*(float)frame/(float)total;
        for(int i=0;i<num;i++){
            Pass* p=&passes[i];
            TRY(clSetKernelArg(p->kernel,6,sizeof(t),&t));
            TRY(clEnqueueNDRangeKernel(q,p->kernel,2,NULL,p->size,NULL,0,NULL,NULL));
        }
        TRY(clEnqueueReadBuffer(q,bufs[0],CL_TRUE,0,n*3,output,0,NULL,NULL));
        if(fwrite(output,1,n*3,stdout)!=n*3)return 2;
    }
    for(int i=0;i<num;i++)clReleaseKernel(passes[i].kernel);
    for(int i=0;i<4;i++)clReleaseMemObject(bufs[i]);
    clReleaseProgram(prog);clReleaseCommandQueue(q);clReleaseContext(ctx);
    free(output);free((void*)src[0]);free((void*)src[1]);
    return 0;
}
