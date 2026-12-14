// Disk-free Metal print engine. Every surface, light, pixel and motion is in the .metal files.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

enum { kDepth=7, kTile=128 };
typedef struct {uint32_t w,h,frame,total;float phase,dt,pixelScale,jitter;} Time;

static void fail(NSString *why){
    fprintf(stderr,"Metal: %s\n",why.UTF8String);
    exit(2);
}
static NSString *readMSL(NSString *file){
    NSError *err=nil;
    NSString *s=[NSString stringWithContentsOfFile:file encoding:NSUTF8StringEncoding error:&err];
    if(!s)fail(err.localizedDescription);
    return [NSString stringWithFormat:@"\n#line 1 \"%@\"\n%@\n",file,s];
}
static id<MTLComputePipelineState> pass(id<MTLDevice> device,id<MTLLibrary> library,NSString *name,BOOL optional) {
    id<MTLFunction> f=[library newFunctionWithName:name];
    if(!f){if(optional)return nil;fail([NSString stringWithFormat:@"Missing kernel %@",name]);}
    NSError *err=nil;
    id<MTLComputePipelineState> pipe=[device newComputePipelineStateWithFunction:f error:&err];
    if(!pipe)fail(err.localizedDescription);
    return pipe;
}
static id<MTLTexture> image(id<MTLDevice> d,int w,int h,MTLPixelFormat fmt){
    MTLTextureDescriptor *desc=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:fmt width:w height:h mipmapped:NO];
    desc.storageMode=MTLStorageModePrivate;
    desc.usage=MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite;
    id<MTLTexture> tex=[d newTextureWithDescriptor:desc];
    if(!tex)fail(@"Cannot allocate image");
    return tex;
}
static id<MTLTexture> volume(id<MTLDevice> d){
    MTLTextureDescriptor *desc=[[MTLTextureDescriptor alloc]init];
    desc.textureType=MTLTextureType3D;
    desc.pixelFormat=MTLPixelFormatRGBA8Unorm;
    desc.width=desc.height=desc.depth=kTile;
    desc.storageMode=MTLStorageModePrivate;
    desc.usage=MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite;
    id<MTLTexture> tex=[d newTextureWithDescriptor:desc];
    if(!tex)fail(@"Cannot allocate noise lattice");
    return tex;
}
static void submit(id<MTLCommandBuffer> cb){
    [cb commit];
    [cb waitUntilCompleted];
    if(cb.status!=MTLCommandBufferStatusCompleted) fail(cb.error.description ?: @"Render error");
}
static void dispatch(id<MTLComputeCommandEncoder> enc,id<MTLComputePipelineState> p,int w,int h){
    [enc setComputePipelineState:p];
    [enc dispatchThreads:MTLSizeMake(w,h,1) threadsPerThreadgroup:MTLSizeMake(16,8,1)];
}
int main(int argc,char **argv) {
 @autoreleasepool {
    if(argc!=7)fail(@"usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL");
    int shot=atoi(argv[1]), w=atoi(argv[2]), h=atoi(argv[3]), start=atoi(argv[4]), n=atoi(argv[5]), total=atoi(argv[6]);
    if(shot<1||shot>15||w<2||h<2||w>8192||h>8192||start<0||n<1||total<1||start+n>total) fail(@"Invalid range");
    id<MTLDevice> gpu=MTLCreateSystemDefaultDevice();
    if(!gpu) {fprintf(stderr,"Metal device unavailable. Run with GPU access.\n");return 78;}
    id<MTLCommandQueue> queue=[gpu newCommandQueue];
    NSString *shotname=[NSString stringWithFormat:@"shot%02d.metal",shot];
    NSString *source=[@[readMSL(@"sky.metal"),readMSL(shotname),readMSL(@"print.metal")] componentsJoinedByString:@"\n"];
    NSError *err=nil;
    MTLCompileOptions *options=[[MTLCompileOptions alloc]init];
    id<MTLLibrary> library=[gpu newLibraryWithSource:source options:options error:&err];
    if(!library) fail(err.localizedDescription);
    if(err && getenv("PRINT_WARNINGS")) fprintf(stderr,"%s\n",[[err description] UTF8String]);
    id<MTLComputePipelineState> fill=pass(gpu,library,@"makeNoise",NO);
    id<MTLComputePipelineState> table=pass(gpu,library,@"prime",YES);
    id<MTLComputePipelineState> frame=pass(gpu,library,@"steps",YES);
    id<MTLComputePipelineState> histogram=pass(gpu,library,@"particles",YES);
    id<MTLComputePipelineState> camera=pass(gpu,library,@"camera",NO);
    id<MTLComputePipelineState> down=pass(gpu,library,@"down",NO);
    id<MTLComputePipelineState> up=pass(gpu,library,@"up",NO);
    id<MTLComputePipelineState> print=pass(gpu,library,@"expose",NO);
    id<MTLTexture> noise=volume(gpu);
    id<MTLTexture> map=image(gpu,(table||frame)?2048:1,(table||frame)?1024:1,MTLPixelFormatRGBA32Float);
    id<MTLTexture> pyramid[kDepth],bloom[kDepth];
    for (int i=0;i<kDepth;i++) {
        int iw=(w+(1<<i)-1)>>i,ih=(h+(1<<i)-1)>>i;
        pyramid[i]=image(gpu,iw,ih,MTLPixelFormatRGBA16Float);
        if(i>0&&i<kDepth-1)bloom[i]=image(gpu,iw,ih,MTLPixelFormatRGBA16Float);
    }
    bloom[kDepth-1]=pyramid[kDepth-1];
    const size_t bytes=(size_t)w*h*3;
    id<MTLBuffer> rgb=[gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
    if(!rgb)fail(@"Cannot allocate RGB output");
    // Optional per-pixel accumulator for stellar light. Integer addition makes
    // the result independent of GPU thread order, even at the two bright cores.
    id<MTLBuffer> bins=nil;
    if(histogram){
        bins=[gpu newBufferWithLength:(size_t)w*h*16 options:MTLResourceStorageModePrivate];
        if(!bins)fail(@"Cannot allocate light bins");
    }
    @autoreleasepool {
        id<MTLCommandBuffer> cb=[queue commandBuffer];
        id<MTLComputeCommandEncoder> enc=[cb computeCommandEncoder];
        [enc setComputePipelineState:fill];
        [enc setTexture:noise atIndex:0];
        [enc dispatchThreads:MTLSizeMake(kTile,kTile,kTile) threadsPerThreadgroup:MTLSizeMake(8,8,2)];
        if(table){
            [enc setTexture:noise atIndex:0];[enc setTexture:map atIndex:1];
            dispatch(enc,table,(int)map.width,(int)map.height);
        }
        [enc endEncoding];submit(cb);
    }
    double gpusec=0;
    for(int f=start;f<start+n;f++)@autoreleasepool {
        Time t={(uint32_t)w,(uint32_t)h,(uint32_t)f,(uint32_t)total,(float)f/MAX(total-1,1),1.f/MAX(total-1,1),1.f/h,0.f};
        id<MTLCommandBuffer> cb=[queue commandBuffer];
        if(bins){
            id<MTLBlitCommandEncoder> clear=[cb blitCommandEncoder];
            [clear fillBuffer:bins range:NSMakeRange(0,bins.length) value:0];
            [clear endEncoding];
        }
        id<MTLComputeCommandEncoder> enc=[cb computeCommandEncoder];
        [enc setBytes:&t length:sizeof(t) atIndex:0];
        [enc setTexture:noise atIndex:0];[enc setTexture:map atIndex:1];
        if(frame)dispatch(enc,frame,(int)map.width,(int)map.height);
        if(histogram){
            [enc setBuffer:bins offset:0 atIndex:2];
            dispatch(enc,histogram,4096,2048);
        }
        [enc setTexture:pyramid[0] atIndex:2];
        dispatch(enc,camera,w,h);
        for(int i=1;i<kDepth;i++){
            [enc setTexture:pyramid[i-1] atIndex:0];
            [enc setTexture:pyramid[i] atIndex:1];
            dispatch(enc,down,(int)pyramid[i].width,(int)pyramid[i].height);
        }
        for(int i=kDepth-2;i>0;i--){
            [enc setTexture:pyramid[i] atIndex:0];
            [enc setTexture:bloom[i+1] atIndex:1];
            [enc setTexture:bloom[i] atIndex:2];
            dispatch(enc,up,(int)bloom[i].width,(int)bloom[i].height);
        }
        [enc setTexture:pyramid[0] atIndex:0];
        [enc setTexture:bloom[1] atIndex:1];
        [enc setBuffer:rgb offset:0 atIndex:1];
        dispatch(enc,print,w,h);
        [enc endEncoding];
        submit(cb);
        gpusec+=cb.GPUEndTime-cb.GPUStartTime;
        if(fwrite(rgb.contents,1,bytes,stdout)!=bytes){perror("stdout");return 3;}
    }
    if(getenv("PRINT_TIME"))fprintf(stderr,"GPU %.3fs/frame, %d frame(s), %s\n",gpusec/n,n,gpu.name.UTF8String);
    if(fflush(stdout)) return 3;
    return 0;
 }
}
