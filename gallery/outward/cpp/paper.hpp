#pragma once
#include "journey.hpp"
inline void edgeSlashes(Stage& g,V p,V edge,V across,int count){
    V e=edge/count;
    for(int j=0;j<count;j++){
        V q=p+e*(j+.15f);
        g.quad(q,q+e*.54f,q+e*.86f+across,q+e*.32f+across,j%2?ink:coral);
    }
}
void Shot::envelope(){
    int from=g.at();
    uint firstFace=g.faces.size();
    float x=.5f*cardWidth,z=.5f*cardDepth;
    M card(0xffefd6,PAPER),shaded(0xdfbc8e,PAPER),seam(0xc9a373,PAPER);
    g.box(-Y*.0005f,{2*x,.002f,2*z},shaded);
    g.panel(Y*.00059f,X*x,Z*z,cream);
    V tl(-x,.00089f,-z),tr(x,.00089f,-z),bl(-x,.00089f,z),br(x,.00089f,z);
    for(int side:{-1,1}){
        V a=side==1?tr:tl,b=side==1?br:bl;
        V c(side*.005f,.00088f,0);
        g.tri(a,b,c,M(0xf1dab6,PAPER));
        g.rod(a,c,.00028f,seam,5);
        g.rod(c,b,.00028f,seam,5);
        edgeSlashes(g,b-X*(.0014f*side)+Y*.00059f-Z*.005f,-Z*(2*z-.01f),-X*(.0046f*side),10);
    }
    V crown(0,.00122f,-.009f);
    g.tri(bl+Y*.00035f,br+Y*.00035f,crown,card);
    g.rod(bl+Y*.00035f,crown,.00027f,seam,6);
    g.rod(br+Y*.00035f,crown,.00027f,seam,6);
    edgeSlashes(g,bl+V(.002f,.00062f,-.0014f),X*(2*x-.004f),-Z*.0046f,18);
    // The seal and four bevels move with the triangular flap.
    int lid=g.at();
    V tip(0,.00182f,.0121f),a(-x,.00182f,-z),b(x,.00182f,-z);
    g.tri(a,b,tip,cream);
    for(auto d:{a,b}){
        g.rod(d,tip,.00056f,M(0xc59a6d,PAPER),8);
        g.rod(d+Y*.00033f,tip+Y*.00033f,.00038f,cream,7);
    }
    edgeSlashes(g,a+V(.003f,.00025f,.0016f),X*(2*x-.006f),Z*.00475f,18);
    V seal={0,.0021f,.0085f};
    M wax(0xc61320,WAX),edge(0xf22926,WAX);
    g.patch(74,11,wax,[&](float u,float v,V& col){
        float theta=tau*u,r=.0127f*(1+.048f*sinf(5*theta+.5f)+.037f*sinf(9*theta+.28f)+.014f*cosf(14*theta));
        float tuck=smooth(.65f,1,v);
        float height=.00194f*v+.00029f*sinf(pi*v)+.00018f*cosf(5*theta);
        col*=.71f+.33f*v;
        return seal+Y*height+polar(theta,r*(1-.07f*tuck));
    },true);
    g.patch(74,7,wax,[&](float u,float v,V& col){
        float theta=tau*u,r=.011811f*(1+.048f*sinf(5*theta+.5f)+.037f*sinf(9*theta+.28f)+.014f*cosf(14*theta));
        float h=.00194f+.00018f*cosf(5*theta)*v+.00056f*sin(pi*v);
        return seal+Y*h+polar(theta,r*v);
    },true);
    g.ring(seal+Y*.00248f,Y,.00932f,.00082f,edge,52,9);
    g.ring(seal+Y*.00246f,Y,.00791f,.00035f,M(0x921521,WAX),52,7);
    for(int i=0;i<31;i++){
        V p=seal+Y*.00251f+polar(tau*i/31,.01082f);
        g.orb(p,.00038f,edge,6);
    }
    Basis opening=rx(-letter.flap);
    for(int i=lid;i<int(g.at());i++){
        auto& v=g.ver[i];
        v.p=letter.hingePoint(v.p);v.n=opening*v.n;
    }
    float curl=.0064f*arch(24,53,f)*sinf(.42f*f+.2f);
    if(f<53||letter.contact>0){
        // Split the long edges of the stock as well as the painted marks.
        // Their creases must stay together as the paper flexes.
        vector<Tri> source(g.faces.begin()+firstFace,g.faces.end());
        g.faces.resize(firstFace);
        auto split=[&](auto&& self,uint a,uint b,uint c,Surface m)->void{
            float ab=len2(g.ver[a].p-g.ver[b].p),bc=len2(g.ver[b].p-g.ver[c].p);
            float ca=len2(g.ver[c].p-g.ver[a].p);
            if(max(ab,max(bc,ca))<sq(.009f)){g.tri(a,b,c,m);return;}
            if(bc>ab&&bc>=ca)std::swap(a,c);
            else if(ca>ab)std::swap(b,c);
            Vertex u=g.ver[a],v=g.ver[b];
            uint mid=g.add((u.p+v.p)*.5f,(u.n+v.n)*.5f,(u.c+v.c)*.5f,
                           (u.u+v.u)*.5f,(u.v+v.v)*.5f);
            self(self,a,mid,c,m);
            self(self,mid,b,c,m);
        };
        for(auto t:source)split(split,t.a,t.b,t.c,t.m);
    }
    for(int i=from;i<int(g.at());i++){
        auto& v=g.ver[i];
        float k=v.p.x/x;
        v.p.y+=curl*k*k;
        if(letter.contact>0){
            float dist=(sq(v.p.x)+sq(v.p.z-.0085f))/sq(.021f);
            float d=.00056f*letter.contact*expf(-dist)*smooth(-.00148f,0,v.p.y);
            v.p.y-=d;
            v.n-=V(v.p.x,0,v.p.z-.0085f)*(v.n.y*2*d/sq(.021f));
        }
        v.n.x-=2*curl*k/x*v.n.y;
        v.p=letter.deck(v.p*letter.scale);
        v.n=letter.deck.b*norm(v.n);
    }
}
