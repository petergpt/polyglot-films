// Metal I/O for a single continuous eight-second take.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

static void fail(NSString *reason) {
    fprintf(stderr, "%s\n", reason.UTF8String);
    exit(1);
}
int main(int argc,char **argv) {
 @autoreleasepool {
    if(argc!=2) fail(@"usage: ./play music|world|note");
    uint32_t channel;
    if(!strcmp(argv[1],"music")) channel=0;
    else if(!strcmp(argv[1],"world")) channel=1;
    else if(!strcmp(argv[1],"note")) channel=2;
    else fail(@"choose music, world or note");
    id<MTLDevice> device=MTLCreateSystemDefaultDevice();
    if(!device) fail(@"No Metal device. Run with Apple GPU access.");
    NSError *error=nil;
    NSString *code=[NSString stringWithContentsOfFile:@"Rim.metal" encoding:NSUTF8StringEncoding error:&error];
    if(!code) fail(error.localizedDescription);
    id<MTLLibrary> lib=[device newLibraryWithSource:code options:nil error:&error];
    if(!lib) fail(error.localizedDescription);
    id<MTLComputePipelineState> synth=[device newComputePipelineStateWithFunction:[lib newFunctionWithName:@"perform"] error:&error];
    if(!synth) fail(error.localizedDescription);
    const NSUInteger frames=384000, bytes=frames*4;
    id<MTLBuffer> pcm=[device newBufferWithLength:bytes options:MTLResourceStorageModeShared];
    id<MTLCommandQueue> q=[device newCommandQueue];
    if(!q||!pcm) fail(@"Metal buffer allocation failed");
    id<MTLCommandBuffer> cb=[q commandBuffer];
    id<MTLComputeCommandEncoder> e=[cb computeCommandEncoder];
    [e setComputePipelineState:synth];
    [e setBuffer:pcm offset:0 atIndex:0];
    [e setBytes:&channel length:sizeof channel atIndex:1];
    [e dispatchThreads:MTLSizeMake(frames,1,1) threadsPerThreadgroup:MTLSizeMake(128,1,1)];
    [e endEncoding];
    [cb commit];
    [cb waitUntilCompleted];
    if(cb.status!=MTLCommandBufferStatusCompleted) fail(cb.error.localizedDescription ?: @"GPU computation failed");
    if(fwrite(pcm.contents,1,bytes,stdout)!=bytes || fflush(stdout)) return 3;
    return 0;
 }
}
