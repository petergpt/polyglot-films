#import "Studio.h"
@implementation Greenhouse
-(instancetype)initWidth:(int)width height:(int)height{
    self=[super init];
    F.w=width;F.h=height;
    F.image=calloc(width*height,sizeof(Q));
    F.scratch=calloc(width*height,sizeof(Q));
    output=calloc(width*height,3);
    if(!F.image||!F.scratch||!output)abort();
    return self;
}
-(void)dealloc{free(F.image);free(F.scratch);free(output);}
-(void)picture:(int)scene at:(float)t{
    F.time=t;
    F.bloom=.105f;F.exposure=1;F.vignette=.72f;F.grain=2.7f;F.saturation=1.07f;
    F.maxBlur=.052f*F.h;F.gain=W;
    F.sun=unit(v(-.5f,.55f,-1.f));
    aim(&F,v(0,2,5),B,40,0,.055f);
}
-(void)optical{}
-(void)develop{
    antialias(&F);
    lens(&F);
    for(int i=0;i<F.w*F.h;i++)F.image[i].w=F.scratch[i].w;
    [self optical];
    scan(&F,output);
    if(fwrite(output,3,F.w*F.h,stdout)!=(size_t)F.w*F.h)exit(3);
}
@end



int main(int argc,char**argv){
    if(argc!=7){fprintf(stderr,"usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL\n");return 1;}
    int id=atoi(argv[1]),w=atoi(argv[2]),h=atoi(argv[3]),first=atoi(argv[4]),count=atoi(argv[5]),total=atoi(argv[6]);
    if(id<1||id>15||w<16||h<9||w>16384||h>16384||first<0||count<0||total<1||first+count>total)return 2;
    @autoreleasepool{
        NSArray *classes=@[@"Lotus",@"Wishes",@"Pearl",@"Redwoods",@"Barley",@"Fiddlehead",@"Orchard",@"Monsoon",@"Mycelium",@"Helios",@"Thaw",@"Canopy",@"Trap",@"Cactus",@"Stream"];
        if(id>classes.count)return 2;
        Greenhouse* shoot=[[NSClassFromString(classes[id-1]) alloc] initWidth:w height:h];
        if(!shoot)return 2;
        for(int i=first;i<first+count;i++)@autoreleasepool{
            [shoot picture:id at:(total>1?(float)i/(total-1):0)];
            [shoot develop];
        }
    }
    return 0;
}
