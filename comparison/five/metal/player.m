// Generic host for a list of Metal compute passes. No drawing on the CPU.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <stdint.h>
#include <stdio.h>

typedef struct { int width, height, frame, total; float seconds; } Shot;
static void require(BOOL yes, NSString *message) {
    if (!yes) { fprintf(stderr, "%s\n", (message ?: @"Metal operation failed").UTF8String); exit(1); }
}
static NSString *readText(NSString *file) {
    NSError *err = nil;
    NSString *text = [NSString stringWithContentsOfFile:file encoding:NSUTF8StringEncoding error:&err];
    require(text!=nil, err.description);
    return text;
}
int main(int argc, char **argv) {
 @autoreleasepool {
    require(argc==7, @"Usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL");
    int scene=atoi(argv[1]), w=atoi(argv[2]), h=atoi(argv[3]), first=atoi(argv[4]), n=atoi(argv[5]), total=atoi(argv[6]);
    require(w>0&&h>0&&first>=0&&n>=0&&total>0&&first+n<=total, @"Invalid render interval");
    NSString *name=[NSString stringWithFormat:@"scene%d.metal",scene];
    NSString *text=readText(name);
    NSString *msl=[NSString stringWithFormat:@"%@\n#line 1 \"%@\"\n%@",readText(@"common.metal"), name,text];
    id<MTLDevice> gpu=MTLCreateSystemDefaultDevice();
    require(gpu!=nil, @"No available Metal device");
    id<MTLCommandQueue> queue=[gpu newCommandQueue];
    NSError *err=nil;
    MTLCompileOptions *opts=[MTLCompileOptions new];
    id<MTLLibrary> lib=[gpu newLibraryWithSource:msl options:opts error:&err];
    require(lib!=nil,err.description);
    NSMutableArray<id<MTLComputePipelineState>> *pipelines=[NSMutableArray array];
    MTLSize grids[64]; NSUInteger scratch=4096;
    for(NSString *line in [text componentsSeparatedByString:@"\n"]){
        if([line hasPrefix:@"// scratch "]) { scratch=(NSUInteger)[[line componentsSeparatedByString:@" "].lastObject integerValue]; continue; }
        if(![line hasPrefix:@"// run "]) continue;
        NSArray<NSString *> *words=[line componentsSeparatedByString:@" "];
        require(words.count==5&&pipelines.count<64,@"Bad run declaration");
        id<MTLFunction> fn=[lib newFunctionWithName:words[2]];
        require(fn!=nil,line);
        id<MTLComputePipelineState> p=[gpu newComputePipelineStateWithFunction:fn error:&err];
        require(p!=nil,err.description);
        NSUInteger gx=[words[3] isEqualToString:@"W"]?w:words[3].integerValue;
        NSUInteger gy=[words[4] isEqualToString:@"H"]?h:words[4].integerValue;
        grids[pipelines.count]=MTLSizeMake(gx,gy,1); [pipelines addObject:p];
    }
    require(pipelines.count>0,@"No compute passes");
    NSUInteger pixels=(NSUInteger)w*h;
    id<MTLBuffer> out=[gpu newBufferWithLength:3*pixels options:MTLResourceStorageModeShared];
    id<MTLBuffer> layerA=[gpu newBufferWithLength:16*pixels options:MTLResourceStorageModePrivate];
    id<MTLBuffer> layerB=[gpu newBufferWithLength:16*pixels options:MTLResourceStorageModePrivate];
    id<MTLBuffer> data=[gpu newBufferWithLength:scratch options:MTLResourceStorageModePrivate];
    require(out&&layerA&&layerB&&data,@"Insufficient Metal buffer space");
    for(int frame=first; frame<first+n; ++frame) @autoreleasepool {
        Shot shot={w,h,frame,total,6.0f*frame/total};
        id<MTLCommandBuffer> cmd=[queue commandBuffer];
        id<MTLComputeCommandEncoder> enc=[cmd computeCommandEncoder];
        [enc setBytes:&shot length:sizeof(shot) atIndex:0];
        [enc setBuffer:out offset:0 atIndex:1];
        [enc setBuffer:layerA offset:0 atIndex:2];
        [enc setBuffer:layerB offset:0 atIndex:3];
        [enc setBuffer:data offset:0 atIndex:4];
        for(NSUInteger i=0;i<pipelines.count;i++){
            id<MTLComputePipelineState> p=pipelines[i]; [enc setComputePipelineState:p];
            NSUInteger tx=MIN(grids[i].width, p.threadExecutionWidth);
            NSUInteger ty=MIN(grids[i].height, MIN((NSUInteger)8,p.maxTotalThreadsPerThreadgroup/tx));
            [enc dispatchThreads:grids[i] threadsPerThreadgroup:MTLSizeMake(tx,ty,1)];
            if(i+1<pipelines.count) [enc memoryBarrierWithScope:MTLBarrierScopeBuffers];
        }
        [enc endEncoding]; [cmd commit]; [cmd waitUntilCompleted]; require(cmd.status==MTLCommandBufferStatusCompleted,cmd.error.description);
        if(fwrite(out.contents,1,3*pixels,stdout)!=3*pixels) return 1;
    }
 }
 return 0;
}
