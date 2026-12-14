#pragma once
#include "costume.hpp"
// Hand mixed light. Sky functions return linear radiance, never an image.
inline V atmosphere(V direction,V horizon,V zenith,V sun,V sunlight,float height,float clouds,float drift,float stars=0,float radius=.017f){
    float y=max(.0f,direction.y);
    V sky=mix(horizon,zenith,smooth(-.12f,height,y));
    float dotLight=clamp(dot(direction,sun));
    V difference=direction-sun;
    float angle=len2(difference);
    if(clouds>0){
        float x=direction.x*3.7f/(.22f+y)+drift;
        float z=direction.z*4.1f/(.22f+y);
        float mass=fbm(x,z*1.6f,5);
        float level=smooth(.41f,.68f,mass)*clouds;
        sky=mix(sky,mix(horizon*.87f,(horizon+zenith)*.8f,smooth(.38f,.71f,mass)),level);
    }
    if(radius>0){
        sky+=sunlight*(smooth(sq(radius*1.035f),sq(radius),angle)+.03f*sq(radius*4)/(angle+sq(radius*3)));
    }
    sky+=sunlight*(.031f*p5(dotLight)*p4(dotLight)+.041f*expf(-angle*57));
    if(stars>0){
        float sx=direction.x*330,sz=direction.y*330;
        uint star=hash(uint(int(floorf(sx)))^hash(uint(int(floorf(sz)))));
        if((star&63)<3){
            float dx=frac(sx)-(.23f+.54f*rnd(star+3)),dy=frac(sz)-(.23f+.54f*rnd(star+5));
            sky+=V(stars*powf(rnd(star+1),3.f)*smooth(.025f,.001f,dx*dx+dy*dy));
        }
    }
    return sky;
}
// Receding ranges. A near row hides the base of its neighbour.
inline void hills(Stage& g,V origin,float width,float depth,float height,V crest,V base,int seed,float crag=.5f,int n=160){
    g.patch(n,6,M(crest,STAR),[&](float u,float v,V& col){
        float x=seed+u*11;
        float k=fbm(x,.713f,6);
        float y=height*(.41f+.87f*k+.43f*crag*ridge(x*.6f,15.7f,6));
        float f=1-v;
        col=mix(crest,base,smooth(.02f,.67f,f));
        col*=.92f+.14f*noise(x*3,37.7f+v*4);
        return origin+V((u-.5f)*width,y-height*1.76f*f,depth*(.6f*k+sq(f)));
    });
}
inline void wetWood(Stage& g,V p,float width,float depth,int boards,M material,uint seed=162){
    RNG rng(seed);float w=width/boards;
    for(int i=0;i<boards;i++){
        V mid=p+X*((i+.5f)*w-width*.5f);
        g.box(mid-Y*.027f,{w*.985f,.054f,depth},material*rng.f(.82f,1.09f));
        for(float z:{-.45f,.45f})g.rod(mid+Z*(depth*z),mid+Z*(depth*z)+Y*.003f,.008f,M(0x553e31,BRASS),7);
    }
}
