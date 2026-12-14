#pragma once
#include "journey.hpp"
// The fingers and the thenar web form one skin. In wrist space a millimetre
// field blends the metacarpal arch and soft pads into the articulated bones.
// Vertices sit at the mean crossing of each pierced cell, with normals from
// the field. Keeping this grid in the moving hand avoids a swimming contour.
struct Carving {
    static constexpr float step=1.415f;
    static constexpr int nx=112,ny=172,nz=115,row=nx,plane=nx*ny,size=plane*nz;
    static constexpr V start={-72,-62,-62};
    vector<float> field=vector<float>(size,1000);
    vector<uint> id=vector<uint>(size,~0u);
    static float join(float a,float b,float radius){
        float t=max(radius-abs(a-b),0.f);
        return min(a,b)-t*t*(.25f/radius);
    }
    template<class Fn> void sweep(V low,V high,float blend,Fn distance){
        V lo=(low-start-V(6))/step,hi=(high-start+V(6))/step;
        for(int z=max(0,int(lo.z));z<min(nz,int(hi.z)+1);z++)
            for(int y=max(0,int(lo.y));y<min(ny,int(hi.y)+1);y++)
                for(int x=max(0,int(lo.x));x<min(nx,int(hi.x)+1);x++){
                    int k=x+y*row+z*plane;
                    V q=start+V(x,y,z)*step;
                    field[k]=join(field[k],distance(q),blend);
                }
    }
    void link(V a,V b,float ra,float rb,float blend){
        V d=b-a,along=d/len2(d),pad=V(max(ra,rb)+.54f*blend);
        sweep(vmin(a,b)-pad,vmax(a,b)+pad,blend,[=](V q){
            float t=clamp(dot(q-a,along));
            return len(q-a-d*t)-mix(ra,rb,t);
        });
    }
    void pad(V centre,V extent,float blend){
        V inv={1/extent.x,1/extent.y,1/extent.z};
        float scale=min(extent.x,min(extent.z,extent.y));
        sweep(centre-extent-V(blend),centre+extent+V(blend),blend,[=](V p){
            return (len((p-centre)*inv)-1)*scale;
        });
    }
    float sample(V p)const{
        V cell=(p-start)/step;
        int x=int(cell.x),y=int(cell.y),z=int(cell.z);
        if(x<0||x>=nx-1||y<0||y>=ny-1||z<0||z>=nz-1)return 1000;
        int k=x+y*row+z*plane;
        auto pair=[&](int n){return mix(field[n],field[n+1],cell.x-x);};
        auto layer=[&](int n){return mix(pair(n),pair(n+row),cell.y-y);};
        return mix(layer(k),layer(k+plane),cell.z-z);
    }
    template<class Fn> void mesh(Stage& g,Pose frame,M skin,Fn fn){
        constexpr int jump[]={1,row,plane};
        constexpr int corners[]={0,1,row,row+1,plane,plane+1,plane+row,plane+row+1};
        // At the saddle between two fingers a grid face can meet the
        // contour four times. Separate the two corners at the narrowest
        // contact to give every edge exactly two incident triangles.
        for(int pass=0;pass<3;pass++){
            bool changed=false;
            for(int k=1;k<size-plane-row-1;k++){
                if(abs(field[k])>step)continue;
                for(int j=0;j<3;j++){
                    int a=k+jump[j],b=k+jump[(j+1)%3],c=a+b-k;
                    bool negative=field[k]<0;
                    if((field[a]<0)==negative||(field[b]<0)==negative||(field[c]<0)!=negative)continue;
                    int p=negative?k:a,q=negative?c:b;
                    field[field[p]>field[q]?p:q]=.035f;
                    changed=true;
                }
            }
            if(!changed)break;
        }
        for(int z=1;z<nz-2;z++)for(int y=1;y<ny-2;y++)for(int x=1;x<nx-2;x++){
            int k=x+y*row+z*plane;
            bool inside=field[k]<0;
            if((field[k+1]<0)==inside&&(field[k+row]<0)==inside
                &&(field[k+plane]<0)==inside&&(field[k+row+1]<0)==inside
                &&(field[k+plane+1]<0)==inside&&(field[k+plane+row]<0)==inside
                &&(field[k+plane+row+1]<0)==inside)continue;
            V crossing,gradient;
            int count=0;
            for(int a=0;a<3;a++){
                int bit=1<<a;
                for(int j=0;j<8;j++)if(!(j&bit)){
                    int p=k+corners[j];
                    float v=field[p],w=field[p+jump[a]];
                    gradient[a]+=w-v;
                    if((v<0)==(w<0))continue;
                    V q(j&1,(j>>1)&1,(j>>2)&1);
                    q[a]=v/(v-w);crossing+=q;count++;
                }
            }
            if(!count)continue;
            V p=start+(V(x,y,z)+crossing/float(count))*step;
            V n=norm(gradient);
            // A little warmth on fingertips and in the palm crease.
            float pulse=smooth(92,146,p.y);
            float crease=expf(-sq((p.y-69+.006f*sq(p.x-7))/2.13f))*smooth(.14f,.79f,n.z)*arch(-27,26,p.x);
            V shade=skin.c*V(1+.046f*pulse,1-.097f*pulse,1-.031f*pulse)*(1-.084f*crease);
            fn(p,n,shade);
            id[k]=g.add(frame(p*.001f),frame.b*n,shade,p.x*.01f,p.y*.01f);
            for(int a=0;a<3;a++)if((field[k+jump[a]]<0)!=inside){
                int h=jump[(a+1)%3],v=jump[(a+2)%3];
                if(id[k-h]==~0u||id[k-v]==~0u||id[k-h-v]==~0u)continue;
                g.quad(id[k],id[k-h],id[k-h-v],id[k-v],skin.s);
            }
        }
    }
};
