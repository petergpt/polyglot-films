#pragma once
#import "Enamel.h"

// A tiny perspective triangle painter. One invocation draws the direct figure
// and its counterpart below the tile plane with independent visibility buffers.
#define V(x,y,z) rgb((x),(y),(z))
#define FLOOR 841.f
#define DIST 2800.f
#define HORIZON 191.f
typedef struct {float depth;byte r,g,b,hit;} Texel;
typedef struct {C pos,col;} Node;
typedef struct {float x,y,z;C col;} View;
typedef struct {Texel *v;int w,h;float sx,sy;float first;} Layer;
static Layer real,mirror;
static C lamp;
finline Node node(C pt,C color){return (Node){pt,color};}
finline C spin(C a,float phi){
    float c=cosf(phi),s=sinf(phi);return V(c*a.x+s*a.z,a.y,-s*a.x+c*a.z);
}
finline C lean(C a,float phi){P q=rot(a.xy,dir(phi));return V(q.x,q.y,a.z);}
finline P project(C pos){return p(960,HORIZON)+p(pos.x,pos.y-HORIZON)*(DIST/(DIST-pos.z));}
finline View screenPoint(Node a,float scaleX,float scaleY){
    P q=project(a.pos);
    return (View){q.x*scaleX,q.y*scaleY,a.pos.z,a.col};
}
static Layer canvas(int w,int h,float scale,float start){
    Layer l={0};l.w=(int)ceilf(w*scale);l.h=(int)ceilf(h*scale*(1080-start)/1080);
    l.first=start;l.sx=l.w/1920.f;l.sy=l.h/(1080-start);
    l.v=calloc(l.w*l.h,sizeof(Texel));return l;
}
finline C texColor(Texel t){return V(t.r,t.g,t.b);}
finline void put(Texel *t,C c,float depth){
    t->depth=depth;t->r=channel(c.x);t->g=channel(c.y);t->b=channel(c.z);t->hit=255;
}
static void drawFace(Layer l,View a,View b,View c){
    int x0=maxi(0,(int)ceilf(fminf(a.x,fminf(b.x,c.x))-.5f));
    int x1=mini(l.w-1,(int)floorf(fmaxf(a.x,fmaxf(b.x,c.x))-.5f));
    int y0=maxi(0,(int)ceilf(fminf(a.y,fminf(b.y,c.y))-.5f));
    int y1=mini(l.h-1,(int)floorf(fmaxf(a.y,fmaxf(b.y,c.y))-.5f));
    if(x1<x0||y1<y0)return;
    float U=b.x-a.x,Vv=b.y-a.y,R=c.x-a.x,S=c.y-a.y;
    float det=U*S-Vv*R;
    if(fabsf(det)<.000001f)return;
    float inv=1.f/det;
    for(int y=y0;y<=y1;y++){
        float q=y+.5f-a.y;
        float v=((x0+.5f-a.x)*S-q*R)*inv;
        float w=(q*U-(x0+.5f-a.x)*Vv)*inv;
        for(int x=x0;x<=x1;x++,v+=S*inv,w-=Vv*inv){
            if(v<-.00017f||w<-.00017f||v+w>1.00017f)continue;
            Texel *pixel=l.v+y*l.w+x;
            float depth=a.z+(b.z-a.z)*v+(c.z-a.z)*w;
            if(pixel->hit&&pixel->depth>depth)continue;
            C value=a.col+(b.col-a.col)*v+(c.col-a.col)*w;
            put(pixel,value,depth);
        }
    }
}
finline View mirrored(Node a){
    a.pos.y=FLOOR+(FLOOR-a.pos.y)*.855f;
    View v=screenPoint(a,mirror.sx,mirror.sy);
    v.y-=mirror.first*mirror.sy;
    return v;
}
finline void triangle(Node a,Node b,Node c){
    drawFace(real,screenPoint(a,real.sx,real.sy),screenPoint(b,real.sx,real.sy),screenPoint(c,real.sx,real.sy));
    if(mirror.v&&fmaxf(fmaxf(a.pos.y,b.pos.y),c.pos.y)>326)drawFace(mirror,mirrored(a),mirrored(b),mirrored(c));
}
finline void four(Node a,Node b,Node c,Node d){triangle(a,b,c);triangle(a,c,d);}
static void stitch(Node *a,Node *b,int count){
    for(int i=0;i<count;i++)four(a[i],a[i+1],b[i+1],b[i]);
}
finline C gilt(C normal,float value){
    float l=dot3(normal,lamp);
    float a=ss(-.95,.91,l);
    float b=bell((l-.51)/.162f)+.71f*bell((normal.z-.93f)/.11f);
    return (mix(V(128,53,11),V(255,204,81),a)+V(68,74,91)*b)*value;
}
finline C silk(C normal,float value){
    float d=dot3(normal,lamp);
    float rim=ss(.52,.012,normal.z);
    float k=ss(-.53,1,d);
    C c=mix(V(59,0,22),V(238,17,35),k);
    c+=V(28,61,40)*bell((d-.91f)/.14f);
    c+=V(52,14,6)*rim;
    return c*value;
}
finline C skin(C normal,float v){
    float d=dot3(normal,lamp);
    C a=mix(V(132,57,47),V(232,146,91),ss(-.89,.56,d));
    C b=mix(a,V(255,208,141),ss(.53,1,d));
    return (b+V(32,20,15)*ss(.29,.025,fabsf(normal.z)))*v;
}
finline C hair(C normal,float v){
    float d=dot3(normal,lamp);
    return (mix(V(20,10,20),V(106,43,30),ss(.14,1,d))+V(13,9,10)*sq(normal.y))*v;
}
typedef enum {GOLD,SATIN,SKIN,HAIR,FLAT} Paint;
finline C material(Paint mat,C n,C colour){
    if(mat==GOLD)return gilt(n,colour.x);
    if(mat==SATIN)return silk(n,colour.x);
    if(mat==SKIN)return skin(n,colour.x);
    if(mat==HAIR)return hair(n,colour.x);
    return colour;
}
#define MAX_N 640
static void ellipsoid(C o,C radii,float yaw,Paint mat,C colour,int count){
    int m=count/2;
    Node edges[2][MAX_N+1];
    for(int j=0;j<=m;j++){
        float a=PI*(j/(float)m-.5);
        Node *next=edges[j&1];
        for(int i=0;i<=count;i++){
            float b=TAU*i/count;
            C n=V(sinf(b)*cosf(a),sinf(a),cosf(b)*cosf(a));
            C pt=o+spin(n*radii,yaw);
            C normal=spin(norm(n/radii),yaw);
            next[i]=node(pt,material(mat,normal,colour));
        }
        if(j)stitch(edges[1-(j&1)],next,count);
    }
}
finline void pearl(C o,float radius,Paint mat,float v){
    ellipsoid(o,(C)radius,0,mat,(C)v,10);
}
typedef struct {C pt;float r;} Knot;
finline Knot section(C pt,float r){return (Knot){pt,r};}
static void rope(Knot *kn,int n,Paint mat,C base,int count){
    Node edge[2][MAX_N+1];
    C up=V(0,0,1);
    if(fabsf(dot3(norm(kn[1].pt-kn[0].pt),up))>.87f)up=V(0,1,0);
    for(int j=0;j<n;j++){
        Knot a=kn[maxi(0,j-1)],b=kn[mini(n-1,j+1)];
        C axis=norm(b.pt-a.pt);
        C crosswise=norm(cross(up,axis));
        up=norm(cross(axis,crosswise));
        float slope=(a.r-b.r)/fmaxf(.001,mag(b.pt-a.pt));
        Node *next=edge[j&1];
        for(int i=0;i<=count;i++){
            float q=TAU*i/count;
            C d=up*cosf(q)+crosswise*sinf(q);
            C normal=norm(d+axis*slope);
            next[i]=node(kn[j].pt+d*kn[j].r,material(mat,normal,base));
        }
        if(j)stitch(edge[1-(j&1)],next,count);
    }
}
static void filament(C a,C b,float r,Paint mat,C color){
    Knot v[]={section(a,r),section(b,r)};
    rope(v,2,mat,color,7);
}
static void armlet(C a,C b,float offset,float radius,float w){
    C axis=norm(b-a),c=mix(a,b,offset);
    Knot v[]={section(c-axis*w,radius-.9f),section(c,radius),section(c+axis*w,radius-.5f)};
    rope(v,3,GOLD,(C)1,22);
}
