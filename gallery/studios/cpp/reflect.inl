#pragma once
#include "world.hpp"
// Mirror real geometry through the horizontal plane. Distort only rays
// which reach that surface, respecting every closer foreground silhouette.
inline void reflectWorld(Stage& g,uint firstVert=0,uint firstTri=0){
    uint N=g.ver.size(),T=g.faces.size();
    g.ver.reserve(N*2-firstVert);
    g.faces.reserve(T*2-firstTri);
    for(uint i=firstVert;i<N;i++){
        Vertex v=g.ver[i];v.p.y*=-1;v.n.y*=-1;
        g.ver.push_back(v);
    }
    for(uint i=firstTri;i<T;i++){
        Tri f=g.faces[i];
        if(min(f.a,min(f.b,f.c))<firstVert)continue;
        g.tri(f.a+N-firstVert,f.b+N-firstVert,f.c+N-firstVert,f.m);
    }
}
template<class Water> inline void waterPlane(Stage& g,Water shade){
    vector<V> copy(g.hdr);
    for(int y=0;y<g.h;y++){
        V ray0=g.cam.ray(.5f,y+.5f),inc=g.cam.b.x/g.cam.focal;
        for(int x=0;x<g.w;x++){
            V ray=ray0+inc*x;int k=y*g.w+x;
            float iz=-ray.y/g.cam.eye.y;
            if(iz<=0||g.buf[k].iz>iz+.0001f)continue;
            V point=g.cam.eye+ray/iz;
            auto offset=[&](float dx,float dy){
                int u=int(x+.5f+dx*g.pixelScale()),v=int(y+.5f+dy*g.pixelScale());
                int i=max(0,min(g.w-1,u))+g.w*max(0,min(g.h-1,v));
                return g.buf[i].iz>iz+.004f?copy[k]:copy[i];
            };
            g.hdr[k]=shade(point,ray,offset);
        }
    }
}
