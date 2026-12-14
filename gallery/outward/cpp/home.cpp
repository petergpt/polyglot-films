#include "journey.hpp"
#include "room.hpp"
#include "paper.hpp"
#include "hand.hpp"
#include "harbour.hpp"
#include <string_view>
void Shot::light(){
    RNG dust(64125);
    for(int i=0;i<550;i++){
        V p={dust.f(-.36f,.32f),dust.f(.028f,.465f),dust.f(-.19f,.174f)};
        p+=V(.011f*sinf(.037f*f+i*.81f),.00021f*f,.008f*cosf(.09f*f+i));
        float gain=gauss((p.x+.154f)/.096f)*gauss((p.y-.19f)/.18f);
        gain+=answer*gauss(p.x/.081f)*gauss((p.y-.099f)/.075f);
        if(gain>.045f)g.glow(p,dust.f(.00024f,.0012f),shine(gain*dust.f(.168f,1.123f)));
    }
    // The final rays from the window cross the desk as the letter falls.
    float flare=gauss((f-24.f)/2.1f);
    if(flare>.001f)g.glow(port+Z*.002f,.111f,shine(2.4f*flare));
}
bool printFrame(Stage& g,int f,int outW,int outH,vector<unsigned char>& bytes,vector<unsigned char>& result){
    if(!f){
        std::fill(result.begin(),result.end(),0);
        return std::fwrite(result.data(),1,result.size(),stdout)==result.size();
    }
    g.begin(f/143.f,f);
    Shot s(g,f);
    s.perform();
    g.expose();
    int w=g.w,h=g.h;
    for(int j=0;j<h;j++)for(int i=0;i<w;i++){
        int k=j*w+i;
        int alpha=255;
        if(f<44&&!g.buf[k].iz){
            V dir=g.cam.ray(i+.5f,j+.5f);
            V q=g.cam.eye+dir*((port.z-g.cam.eye.z)/dir.z)-port;
            float r=len(q)/hole;
            if(r<1.023f){
                float D=gauss((f-24)/2.7f)*gauss(r/.783f);
                float rim=smooth(.805f,.99f,r)*.363f*smooth(0,11,f);
                alpha=int(255*clamp(D+rim));
            }
        }
        bytes[k*4]=g.print[k*3];bytes[k*4+1]=g.print[k*3+1];bytes[k*4+2]=g.print[k*3+2];bytes[k*4+3]=alpha;
    }
    if(w==outW)return std::fwrite(bytes.data(),1,bytes.size(),stdout)==bytes.size();
    // A three-to-two sensor resolves the fine brass edges and foils.
    // Average with premultiplied coverage, then return to straight RGBA.
    for(int j=0;j<outH;j++)for(int i=0;i<outW;i++){
        int x=i*3/2,y=j*3/2;
        int left=2-(i&1),up=2-(j&1);
        int weights[]={left*up,(3-left)*up,left*(3-up),(3-left)*(3-up)};
        int base=(y*w+x)*4,index=(j*outW+i)*4;
        const unsigned char* points[]={&bytes[base],&bytes[base+4],&bytes[base+4*w],&bytes[base+4*w+4]};
        int a=0;
        for(int n=0;n<4;n++){
            weights[n]*=points[n][3];
            a+=weights[n];
        }
        result[index+3]=(a+4)/9;
        for(int c=0;c<3;c++){
            int value=0;
            for(int n=0;n<4;n++)value+=weights[n]*points[n][c];
            result[index+c]=a?(value+a/2)/a:0;
        }
    }
    return std::fwrite(result.data(),1,result.size(),stdout)==result.size();
}
int main(int argc,char** argv){
    if(argc==2&&std::string_view(argv[1])=="track"){
        for(int f=0;f<48;f++){
            Track t(f);
            std::printf("%.10g %.10g %.10g 0\n",t.x,t.y,t.s);
        }
        return 0;
    }
    if(argc!=5)return 2;
    int w=std::atoi(argv[1]),h=std::atoi(argv[2]),first=std::atoi(argv[3]),n=std::atoi(argv[4]);
    if(w<8||h<8||first<0||n<0||first+n>144)return 2;
    initNoise();
    int ratio=w<=1920&&w%2==0&&h%2==0?3:2;
    Stage g(w*ratio/2,h*ratio/2);
    vector<unsigned char> rgba(g.w*g.h*4),result(w*h*4);
    for(int i=first;i<first+n;i++)if(!printFrame(g,i,w,h,rgba,result))return 1;
    return 0;
}
