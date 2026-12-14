// Polyglot, C++ production studio. All imagery is generated here on the CPU.
#include "stage.hpp"
namespace lantern {void film(Stage&);}
namespace summit {void film(Stage&);}
namespace encore {void film(Stage&);}
namespace forge {void film(Stage&);}
namespace rosa {void film(Stage&);}
namespace floe {void film(Stage&);}
namespace lido {void film(Stage&);}
namespace carp {void film(Stage&);}
namespace turnpike {void film(Stage&);}
namespace orient {void film(Stage&);}
namespace caravan {void film(Stage&);}
namespace abyss {void film(Stage&);}
namespace orbit {void film(Stage&);}
namespace swath {void film(Stage&);}
namespace wheel {void film(Stage&);}
int main(int argc,char **argv){
    if(argc!=7){std::fprintf(stderr,"Usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL\n");return 2;}
    int id=std::atoi(argv[1]),w=std::atoi(argv[2]),h=std::atoi(argv[3]),first=std::atoi(argv[4]),count=std::atoi(argv[5]),total=std::atoi(argv[6]);
    if(id<1||id>15||w<4||h<4||first<0||count<1||first+count>total)return 2;
    initNoise(); Stage g(w,h);
    for(int i=first;i<first+count;i++){
        float t=float(i)/max(1,total-1);
        g.begin(t,id);
        switch(id){
            case 1:lantern::film(g);break;
            case 2:summit::film(g);break;
            case 3:encore::film(g);break;
            case 4:forge::film(g);break;
            case 5:rosa::film(g);break;
            case 6:floe::film(g);break;
            case 7:lido::film(g);break;
            case 8:carp::film(g);break;
            case 9:turnpike::film(g);break;
            case 10:orient::film(g);break;
            case 11:caravan::film(g);break;
            case 12:abyss::film(g);break;
            case 13:orbit::film(g);break;
            case 14:swath::film(g);break;
            case 15:wheel::film(g);break;
            default:return 3;
        }
        if(!g.expose())return 4;
    }
    return 0;
}
