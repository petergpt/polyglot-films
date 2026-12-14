#pragma once
#import <Foundation/Foundation.h>
#import "Optics.h"

// Each study has its own choreography, timed across six seconds.
// The lens pass splits world-space drawing from optional optical accents.
@interface Greenhouse : NSObject {
@public
    Film F;
    uint8_t *output;
}
-(instancetype)initWidth:(int)width height:(int)height;
-(void)picture:(int)scene at:(float)t;
-(void)optical;
-(void)develop;
@end
