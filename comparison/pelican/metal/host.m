// General-purpose Metal surface projector. Scene decisions live in the shader.
#import <Metal/Metal.h>
#import <Foundation/Foundation.h>

typedef struct { float width, height, time, dt; int tap, samples; } Params;
typedef id<MTLDevice> Device;
typedef id<MTLLibrary> Library;
typedef id<MTLTexture> Target;
static void die(NSString *msg) { fprintf(stderr, "%s\n",msg.UTF8String); exit(1); }
static id<MTLComputePipelineState> compute(Device gpu, Library lib, NSString *name){
    NSError *err = nil;
    id p = [gpu newComputePipelineStateWithFunction:[lib newFunctionWithName:name] error:&err];
    if(!p)die(err.localizedDescription);
    return p;
}
static id<MTLRenderPipelineState> raster(Device gpu, Library lib, NSString *vert, NSString *frag, NSUInteger samples){
    MTLRenderPipelineDescriptor *d = [MTLRenderPipelineDescriptor new];
    d.rasterSampleCount=samples;
    d.vertexFunction = [lib newFunctionWithName:vert];
    if (frag){
        d.fragmentFunction = [lib newFunctionWithName:frag];
        d.colorAttachments[0].pixelFormat = MTLPixelFormatRGBA16Float;
    }
    d.depthAttachmentPixelFormat=MTLPixelFormatDepth32Float;
    NSError *err=nil;
    id p = [gpu newRenderPipelineStateWithDescriptor:d error:&err];
    if(!p)die(err.localizedDescription);
    return p;
}
static Target target(Device gpu, int w,int h,BOOL depth,NSUInteger samples,BOOL mips){
    MTLTextureDescriptor *t=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:depth?MTLPixelFormatDepth32Float:MTLPixelFormatRGBA16Float width:w height:h mipmapped:mips];
    t.sampleCount=samples;
    if(samples>1)t.textureType=MTLTextureType2DMultisample;
    t.storageMode=(samples>1?MTLStorageModeMemoryless:MTLStorageModePrivate);
    t.usage=MTLTextureUsageRenderTarget | (samples>1?0:MTLTextureUsageShaderRead);
    id r=[gpu newTextureWithDescriptor:t];
    if(!r)die(@"Could not allocate render target.");
    return r;
}
static MTLRenderPassDescriptor* pass(Target depth, Target color, Target resolved){
    MTLRenderPassDescriptor *p=[MTLRenderPassDescriptor renderPassDescriptor];
    p.depthAttachment.texture=depth;
    p.depthAttachment.clearDepth=1.;
    p.depthAttachment.loadAction=MTLLoadActionClear;
    p.depthAttachment.storeAction=color?MTLStoreActionDontCare:MTLStoreActionStore;
    if(color){
        p.colorAttachments[0].texture=color;
        p.colorAttachments[0].resolveTexture=resolved;
        p.colorAttachments[0].loadAction=MTLLoadActionDontCare;
        p.colorAttachments[0].storeAction=MTLStoreActionMultisampleResolve;
    }
    return p;
}
int main(int argc,char **argv){ @autoreleasepool {
    if(argc!=7)return 2;
    const int w=atoi(argv[2]),h=atoi(argv[3]),first=atoi(argv[4]),count=atoi(argv[5]),total=atoi(argv[6]);
    if(w<=0||h<=0||first<0||count<0||total<1||first+count>total)return 2;
    Device gpu=MTLCreateSystemDefaultDevice(); if(!gpu)die(@"No Metal device. Use a GPU-enabled context.");
    NSError *err=nil;
    NSString *msl=[NSString stringWithContentsOfFile:@"rider.metal" encoding:NSUTF8StringEncoding error:&err];
    if(!msl) die(err.localizedDescription);
    Library lib=[gpu newLibraryWithSource:msl options:nil error:&err]; if(!lib)die(err.localizedDescription);
    if (err && getenv("VERBOSE")) fprintf(stderr,"%s\n",err.localizedDescription.UTF8String);
    id queue=[gpu newCommandQueue];
    id plan=compute(gpu,lib,@"arrange"), mesh=compute(gpu,lib,@"tessellate"), post=compute(gpu,lib,@"grade");
    id shade=raster(gpu,lib,@"project",@"surface",4), back=raster(gpu,lib,@"fullscreen",@"horizon",4), cast=raster(gpu,lib,@"cast",nil,1);
    MTLDepthStencilDescriptor *ds=[MTLDepthStencilDescriptor new];
    ds.depthCompareFunction=MTLCompareFunctionLessEqual; ds.depthWriteEnabled=YES;
    id ztest=[gpu newDepthStencilStateWithDescriptor:ds];
    Target shadow=target(gpu,4096,4096,YES,1,NO), z=target(gpu,w,h,YES,4,NO), c=target(gpu,w,h,NO,4,NO), img=target(gpu,w,h,NO,1,YES);
    const int MiB=1<<20;
    id specs=[gpu newBufferWithLength:6*MiB options:MTLResourceStorageModePrivate];
    id verts=[gpu newBufferWithLength:96*MiB options:MTLResourceStorageModePrivate];
    id inds=[gpu newBufferWithLength:40*MiB options:MTLResourceStorageModePrivate];
    id<MTLBuffer> indirect=[gpu newBufferWithLength:256 options:MTLResourceStorageModeShared];
    id exposure=[gpu newBufferWithLength:w*h*8 options:MTLResourceStorageModePrivate];
    id<MTLBuffer> pixels=[gpu newBufferWithLength:w*h*3 options:MTLResourceStorageModeShared];
    for(int f=first;f<first+count;f++) @autoreleasepool {
        Params p={w,h,(6.f*f)/total,6.f/total,0,7};
        id<MTLCommandBuffer> cb=[queue commandBuffer];
        for (int tap=0;tap<p.samples;tap++){
            p.tap=tap;
            id<MTLComputeCommandEncoder> a=[cb computeCommandEncoder];
            [a setBytes:&p length:sizeof(p) atIndex:0];
            [a setBuffer:specs offset:0 atIndex:1]; [a setBuffer:indirect offset:0 atIndex:2];
            [a setComputePipelineState:plan];
            [a dispatchThreadgroups:MTLSizeMake(1,1,1) threadsPerThreadgroup:MTLSizeMake(1,1,1)];
            [a setBuffer:verts offset:0 atIndex:3]; [a setBuffer:inds offset:0 atIndex:4];
            [a setComputePipelineState:mesh];
            [a dispatchThreadgroupsWithIndirectBuffer:indirect indirectBufferOffset:32 threadsPerThreadgroup:MTLSizeMake(64,1,1)];
            [a endEncoding];
            for(int k=0;k<2;k++){
                id<MTLRenderCommandEncoder> b=[cb renderCommandEncoderWithDescriptor:k?pass(z,c,img):pass(shadow,nil,nil)];
                [b setDepthStencilState:ztest]; [b setRenderPipelineState:k?shade:cast];
                [b setVertexBytes:&p length:sizeof(p) atIndex:0];[b setVertexBuffer:verts offset:0 atIndex:1];
                if(k){[b setFragmentBytes:&p length:sizeof(p) atIndex:0];[b setFragmentTexture:shadow atIndex:0];}
                [b drawIndexedPrimitives:MTLPrimitiveTypeTriangle indexType:MTLIndexTypeUInt32 indexBuffer:inds indexBufferOffset:0 indirectBuffer:indirect indirectBufferOffset:0];
                if(k){[b setRenderPipelineState:back];[b drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];}
                [b endEncoding];
            }
            id<MTLBlitCommandEncoder> bl=[cb blitCommandEncoder];[bl generateMipmapsForTexture:img];[bl endEncoding];
            id<MTLComputeCommandEncoder> g=[cb computeCommandEncoder];
            [g setComputePipelineState:post];[g setBytes:&p length:sizeof(p) atIndex:0];
            [g setBuffer:exposure offset:0 atIndex:2];
            [g setBuffer:pixels offset:0 atIndex:1];[g setTexture:img atIndex:0];
            [g dispatchThreads:MTLSizeMake(w,h,1) threadsPerThreadgroup:MTLSizeMake(16,16,1)];
            [g endEncoding];
        }
        [cb commit]; [cb waitUntilCompleted];
        if(cb.status!=MTLCommandBufferStatusCompleted)die(cb.error.localizedDescription);
        uint32_t *stats=indirect.contents;
        if(stats[11]) die(@"Mesh storage exceeded.");
        if(getenv("VERBOSE")) fprintf(stderr,"%d : %u patches, %u vertices, %u triangles, %.1f ms\n",f,stats[8],stats[12],stats[0]/3,(cb.GPUEndTime-cb.GPUStartTime)*1000.);
        if(fwrite(pixels.contents,1,w*h*3,stdout)!=(size_t)(w*h*3))return 1;
    }
    return 0;
}}
