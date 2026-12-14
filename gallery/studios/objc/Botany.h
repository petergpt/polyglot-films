#pragma once
#import "Studio.h"

// A narrow, folded lamina. The ridge and each half receive different irradiance.
INL void blade(Film*f,V root,V tip,V mid,V span,V base,V c,V light){
    V fold=unit(cross(tip-root,span));
    float pitch=dp(fold,f->sun);
    V highlight=light*(.36f+.68f*fabsf(pitch));
    Vertex a=vertex(f,root,base),b=vertex(f,mid-span,c*.44f+highlight*.12f);
    Vertex d=vertex(f,mid+span,c*.74f+highlight*.22f),e=vertex(f,tip,c+highlight*.35f);
    Vertex h=vertex(f,mid+fold*(.21f*len(span)),c+.38f*highlight);
    tri(f,a,b,h);tri(f,b,e,h);tri(f,a,h,d);tri(f,d,h,e);
}

static void broadLeaf(Film*f,V stem,V axis,V side,V up,V col,int rows,float crease){
    Vertex mesh[3*(rows+1)];
    for(int j=0;j<=rows;j++){
        float t=(float)j/rows;
        V mid=stem+axis*t+up*(.4f-.4f*sq(1-2*t));
        float w=powf(sat(sinf(Pi*t)),.83f);
        V spread=side*w;
        V color=col*(.52f+.67f*t);
        mesh[j*3]=vertex(f,mid-spread,color*.82f);
        mesh[j*3+1]=vertex(f,mid+up*crease*w,color*1.35f);
        mesh[j*3+2]=vertex(f,mid+spread,color*.56f);
    }
    grid(f,mesh,2,rows,NULL);
}

static void maple(Film*f,V centre,V dir,V aside,float size,V color,bool detailed){
    V N=unit(cross(dir,aside));
    float exposure=.29f+.63f*fabsf(dp(N,f->sun))+.42f*sat(dp(dir,f->sun));
    V base=color*exposure;
    V foot=centre-dir*(.31f*size);
    rod(f,foot-dir*(size*.52f),foot,size*.020f,size*.011f,base*.54f,base);
    int n=detailed?3:2;
    for(int i=-n;i<=n;i++){
        float a=i*.631f;
        V A=cosf(a)*dir+sinf(a)*aside;
        V S=cosf(a)*aside-sinf(a)*dir;
        V col=base*(1+.17f*sinf(3*a));
        float r=size*(1.f-.15f*abs(i));
        if(!detailed){
            blade(f,foot,foot+A*r,foot+A*r*.43f,S*(.26f*r),base*.31f,col,col*1.4f);
        }else{
            V p=foot;
            for(int j=0;j<4;j++){
                float s=(float)j/4,u=s+.25f;
                V tip=foot+A*(r*u)+N*(r*(.34f*sq(u)-.23f*u));
                V span=S*(.267f*r*(1-.18f*j));
                V ridge=p+A*.12f*r;
                blade(f,p,tip+A*.11f*r,ridge,span,base*.58f,col,col*1.5f);
                rod(f,p,tip,size*.014f*(1-s),size*.014f*(1-u),col*1.47f,col*1.96f);
                p=tip;
            }
        }
    }
}
static V driftAxis(float t,float phase,float wobble){
    return unit(v(cosf(t),sinf(phase+t*wobble),sinf(t)));
}
static V tangentTo(V a){
    return unit(cross(a,fabsf(a.y)<.97f?Y:Z));
}
