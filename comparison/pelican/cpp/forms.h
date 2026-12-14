// Cross sections and surface patches. Radius is measured in metres.
#pragma once
#include "light.h"
void strip(int first,int rows,int cols,bool loop){
 for(int i=0;i<rows;++i)
 for(int j=0;j<cols-(loop?0:1);++j){
  int a=first+i*cols+j,b=j+1<cols?a+1:a+1-cols;
  quad(a,b,b+cols,a+cols);
 }
}
void surface(int start,int rows,int cols,bool loop){
 auto pos=[](int index){return verts[index].p;};
 for(int i=0;i<=rows;++i)for(int j=0;j<cols;++j){
  int idx=start+i*cols+j;
  V dx=pos(idx+(i==rows?0:cols))-pos(idx-(i==0?0:cols));
  V dy=pos(j==cols-1?idx-(loop?cols-1:0):idx+1)-pos(j==0?idx+(loop?cols-1:0):idx-1);
  verts[idx].n=unit(cross(dx,dy));
 }
 strip(start,rows,cols,loop);
}
void ball(V p,V rr,V c,int mat,int m=22,int n=13,float tilt=0,float turn=0){
 int o=verts.size();
 auto rot=[&](V d){return rotY(rotZ(d,tilt),turn);};
 V inv(1/rr.x,1/rr.y,1/rr.z);
 for(int i=0;i<=n;++i){
  float a=(i/(float)n-.5f)*pi;
  for(int j=0;j<m;++j){
   float b=j*(tau/m);
   V q={cos(b)*cos(a),sin(a),sin(b)*cos(a)};
   vert(p+rot(q*rr),rot(unit(q*inv)),c,mat);
  }
 }
 strip(o,n,m,true);
}
void bead(V p,float r,V c,int mat,int m=14){ball(p,V(r,r,r),c,mat,m,m*2/3);}
V perp(V axis){return unit(cross(axis,abs(axis.z)>.68f?Y:Z));}
void rod(V a,V b,float r,V c,int mat,int m=16,float end=-1,bool caps=true){
 if(end<0)end=r;
 V t=unit(b-a),u=perp(t),v=cross(u,t);
 int o=verts.size();
 for(int i=0;i<2;++i)for(int j=0;j<m;++j){
  float e=j*(tau/m);
  V q=u*cos(e)+v*sin(e);
  vert((i?b:a)+q*(i?end:r),q,c,mat);
 }
 strip(o,1,m,true);
 if(caps){
  int base=vert(a,-t,c,mat),top=vert(b,t,c,mat);
  for(int j=0;j<m;++j){
   int k=(j+1)%m;tri(base,o+j,o+k);tri(top,o+j+m,o+k+m);
  }
 }
}
template<class Path,class Width,class Tint>void hose(Path path,Width radius,Tint tint,int mat,int n=24,int m=13,V roll=Z){
 int o=verts.size();
 for(int i=0;i<=n;++i){
  float u=i/(float)n;
  V p=path(u),axis=unit(path(u+.0003f)-path(u-.0003f));
  if(abs(dot(roll,axis))>.998f)roll=perp(axis);
  V a=unit(cross(roll,axis)),b=cross(axis,a);
  roll=b;
  for(int j=0;j<m;++j){
   float t=j*(tau/m);V q=a*cos(t)+b*sin(t);
   vert(p+q*radius(u),q,tint(u),mat);
  }
 }
 surface(o,n,m,true);
}
void arc(V a,V b,V c,V d,float r,V color,int mat,int n=20,int m=12,float end=-1){
 if(end<0)end=r;
 hose([=](float t){return bez(a,b,c,d,t);},[=](float t){return mix(r,end,sstep(0,1,t));},[=](float){return color;},mat,n,m);
}
void hoop(V p,V u,V v,float r,float width,V color,int mat,int n=112,int m=12,float start=0,float end=tau){
 V side=unit(cross(u,v));int base=verts.size();
 for(int i=0;i<=n;++i){
  float a=mix(start,end,i/(float)n);V q=u*cos(a)+v*sin(a);
  for(int j=0;j<m;++j){
   float e=j*(tau/m);
   V N=q*cos(e)+side*sin(e);
   vert(p+q*r+N*width,N,color,mat);
  }
 }
 strip(base,n,m,true);
}
void ring(V p,float r,float width,V c,int mat,int n=144,int m=14){hoop(p,X,Y,r,width,c,mat,n,m);}
void box(V p,V a,V b,V c,V tint,int mat){
 auto side=[&](V x,V y,V z){
  V n=unit(z);int off=verts.size();
  vert(p+z-x-y,n,tint,mat);vert(p+z+x-y,n,tint,mat);vert(p+z+x+y,n,tint,mat);vert(p+z-x+y,n,tint,mat);
  quad(off,off+1,off+2,off+3);
 };
 side(a,b,c);side(a,b,-c);side(a,c,b);side(a,c,-b);side(b,c,a);side(b,c,-a);
}
template<class Rail>void longForm(Rail rail,int mat,int n=30,int m=24){
 int o=verts.size();
 for(int i=0;i<=n;++i)for(int j=0;j<m;++j){
  auto t=rail(i/(float)n,j*(tau/m));
  vert(t.first,{},t.second,mat);
 }
 surface(o,n,m,true);
}
using PV=std::pair<V,V>;
