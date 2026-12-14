#include "coast.h"
int main(int argc,char**argv){
 if(argc!=7||std::atoi(argv[1])!=6)return 1;
 int w=std::atoi(argv[2]),h=std::atoi(argv[3]),first=std::atoi(argv[4]),count=std::atoi(argv[5]),total=std::atoi(argv[6]);
 if(w<1||h<1||first<0||count<0||first+count>total||!total)return 1;
 verts.reserve(240000);
 faces.reserve(480000);
 for(int i=first;i<first+count;++i){
  verts.clear();faces.clear();
  act.set(6.f*i/total,w,h);
  direct=unit({-.83,.49,-.60});fill=unit({.46,.633,.62});
  cycle::make();
  bird::make();
  int nv=verts.size(),nf=faces.size();
  interreflection(nv,nf);
  sun.build(1350,4.6f,direct,nv,nf);
  bounce.build(896,4.72f,fill,nv,nf);
  lean=0;coast();
  buf.setup(w,h);
  buf.draw();
  finish();
 }
 return std::ferror(stdout)?2:0;
}
