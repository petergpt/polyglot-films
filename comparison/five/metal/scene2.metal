// run avenue W H
// run splashes 384 48
// run monsoon W H

// Floor-level camera. All street and vehicle dimensions are in metres.
#define FOCAL 1.295f
#define HORIZON .061f
#define EYE .46f
#define VANISH -.247f
#define V(x,y) float2(x,y)
#define C(r,g,b) float3(r,g,b)
inline float2 proj(float3 p){return V(VANISH,HORIZON)+V(p.x,EYE-p.y)*FOCAL/max(.01f,p.z);}
inline float3 look(float2 uv){return C((uv.x-VANISH)/FOCAL,(HORIZON-uv.y)/FOCAL,1.f);}
inline float ant(float d,float px){return E(.64f*px,-.64f*px,d);}
inline void wash(thread float3& c,float d,float3 ink,float px){c=mix(c,ink,ant(d,px));}
inline float rnd(float2 p,float2 halfSize,float r){return rect(p,halfSize-r)-r;}
inline float loop(float x,float k){return (fract(x/k+.5f)-.5f)*k;}
inline float2 loop2(float2 x,float2 k){return (fract(x/k+.5f)-.5f)*k;}
constant float3 bulb=C(1.48f,.717f,.235f);
constant float3 pink=C(.74f,.167f,.116f);
constant float3 navy=C(.021f,.042f,.071f);
constant float3 teal=C(.05f,.269f,.304f);
constant float3 skyBlue=C(.28f,.54f,.66f);
float3 glow(float d,float size){
    float x=d/size;
    return C(2.1f,1.56f,.81f)*gauss(x*.91f)+bulb*.46f*exp(-x*.24f);
}
float3 skyline(float2 p, float t,float px){
    float3 c=mix(C(.086f,.176f,.297f),C(.332f,.594f,.68f),E(-.49f,.07f,p.y));
    c+=fb(p*V(3.8f,6.6f)+V(-.022f*t,0.f))*.066f;
    for(int i=0;i<3;i++){
        float2 a=p*V(12.f,40.f)+V(3.41f*i,0.f);
        float n=hash(V(floor(a.x),i+12.f));
        float top=-.223f+.06f*i+.137f*n;
        float2 w=loop2(a,V(.213f,.81f));
        float3 body=mix(C(.123f,.211f,.301f),C(.23f,.409f,.532f),1.f-.33f*i);
        body+=.35f*bulb*E(.75f,.99f,hash(floor(a*V(4.693f,1.235f))))*ant(rect(w,V(.055f,.132f)),.048f);
        c=mix(c,body,E(top-.007f,top+.007f,p.y));
    }
    // Canopies of palms and a tangle of tram wires above the lane.
    for(int i=0;i<4;i++){
        float k=float(i);
        float2 tree=V(-.455f+.129f*k,-.244f+.141f*fract(k*.59f));
        float2 q=p-tree;
        float d=abs(q.x+.06f*q.y+.011f*sin(16.f*q.y))-.005f;
        if(q.y>0.f)c=mix(c,navy,.71f*ant(d,px));
        if(length(q)<.19f){
            float a=atan2(q.y,q.x),l=length(q);
            float r=.061f+.035f*sin(a*7.f+1.9f*k+14.f*l)+.027f*noise(q*178.f);
            c=mix(c,navy,.78f*ant(l-r,px*1.6f));
        }
    }
    for(int j=0;j<8;j++){
        float a=float(j);
        float y=-.324f+.021f*a-.08f*p.x-.46f*SQ(p.x+.31f)+.072f*sin(.39f*a+p.x*1.51f);
        c=mix(c,navy,.8f*ant(abs(p.y-y)-(.00076f+.00034f*fmod(a,3.f)),px));
    }
    float veil=E(-.31f,.15f,p.y);
    c=mix(c,skyBlue,.55f*veil);
    return c;
}
float3 facade(float2 p,float px,float side){
    float2 id=floor(p/V(2.65f,2.93f));
    float2 q=loop2(p-V(1.325f,1.48f),V(2.65f,2.93f));
    float3 plaster=side<0.f?C(.212f,.28f,.316f):C(.165f,.314f,.36f);
    float3 c=plaster*(.79f+.3f*noise(p*1.43f)+.03f*noise(p*41.f));
    float w=hash(id+side);
    float2 x=q*V(1.35f,1.f);
    float window=rect(x,V(1.085f,.874f));
    wash(c,window-.093f,plaster*1.18f,px);
    wash(c,window,navy,px);
    float pane=max(window+.095f,max(.043f-abs(loop(x.x,.69f)),.029f-abs(x.y-.31f)));
    wash(c,pane,mix(C(.078f,.169f,.197f),C(.865f,.429f,.16f),E(.71f,.94f,w))*(.8f+.14f*x.y),px);
    wash(c,abs(q.y+1.07f)-.084f,navy,px);
    wash(c,abs(q.y+1.008f)-.036f,plaster*1.6f,px);
    wash(c,abs(abs(q.x)-1.234f)-.034f,plaster*1.24f,px);
    if(q.y<-.34f&&q.y>-1.15f){
        wash(c,abs(loop(q.x,.161f))-.021f,navy,px);
        wash(c,abs(q.y+.391f)-.041f,navy,px);
    }
    return c;
}
float3 market(float3 ray,float t,float3 c,float px,float side){
    float z=side*3.84f/ray.x;
    if(z<2.7f||z>47.f)return c;
    float2 p=V(z,EYE+z*ray.y);float aa=px*z/FOCAL;
    if(p.y<0.f)return c;
    float2 aw=V(side*2.84f/ray.x,EYE+side*2.84f/ray.x*ray.y);
    float3 wall=facade(p,aa,side);
    if(p.y<2.95f){
        float bay=loop(p.x,2.94f);
        float n=hash(V(floor(p.x/2.94f+.5f),side));
        wall=mix(navy,C(.227f,.138f,.119f),n);
        float2 slats=V(loop(p.x,.81f),loop(p.y,.72f));
        float metal=ant(rect(slats,V(.359f,.319f)),aa);
        wall+=metal*mix(teal*.55f,bulb*.35f,n);
        wall+=glow(length(V(loop(p.x,.97f),p.y-1.94f)),.039f);
        wash(wall,abs(bay)-.044f,navy*.6f,aa);
        if(p.y<1.23f&&p.y>.45f){
            float2 cell=V(p.x,p.y+.067f*sin(p.x*3.f));
            float2 a=loop2(cell,V(.177f,.148f));
            float seed=hash(floor(cell/V(.177f,.148f)+.5f));
            float3 fruit=mix(C(.73f,.228f,.081f),C(.68f,.57f,.13f),seed);
            if(cell.y<1.123f)wash(wall,length(a)-.073f,fruit*(1.f+3.f*a.y),aa);
        }
        wash(wall,rect(V(bay,p.y-.402f),V(1.19f,.283f)),C(.125f,.096f,.111f),aa);
        if(p.y<.154f)wall=navy*1.5f;
    }
    if(aw.x>4.f&&aw.y>1.66f&&aw.y<2.56f){
        float i=floor(aw.x/3.18f),x=loop(aw.x,.392f);
        float n=hash(V(i,side));
        float h=2.09f-.143f*cos(1.98f*aw.x)-.057f*cos(16.04f*aw.x);
        float3 fabric=mix(C(.588f,.102f,.095f),C(.011f,.36f,.373f),n);
        fabric*=.66f+.42f*E(-.127f,.137f,x);
        fabric=mix(fabric,C(.76f,.55f,.339f),.78f*E(.117f,.131f,abs(x)));
        wash(wall,max(h-aw.y,aw.y-(2.41f+.064f*sin(aw.x*3.01f))),fabric,aa);
        wash(wall,abs(aw.y-h)-.021f,bulb*.53f,aa);
        wall+=glow(length(V(loop(aw.x,.4f),aw.y-h+.13f)),.035f);
    }
    if(aw.y<2.09f)wash(wall,abs(loop(aw.x,2.96f))-.022f,navy,aa);
    return mix(wall,c,.91f*E(8.f,51.f,z));
}
float3 cinema(float3 ray,float t,float3 bg,float px){
    if(ray.x<.056f)return bg;
    float z=4.92f/ray.x;
    float2 p=V(z,EYE+z*ray.y);float aa=px*z/FOCAL;
    if(z>24.f||p.y<0.f)return bg;
    float3 c=bg;
    float dz=abs(z-12.1f);
    float cornice=6.34f+1.51f*E(4.73f,.26f,dz)+.59f*E(2.21f,1.96f,dz);
    if(p.y<cornice&&z>4.26f){
        float2 q=p-V(12.1f,0.f);
        float3 stucco=C(.402f,.358f,.293f);
        float grout=noise(p*42.f)+.53f*noise(p*5.f)-.78f;
        c=stucco*(.86f+grout*.092f+.22f*cos(2.14f*q.x));
        c*=.49f+.51f*E(2.6f,4.2f,p.y);
        float2 bay=V(loop(q.x,1.69f),p.y-5.17f);
        float panel=rnd(bay,V(.666f,1.054f),.122f);
        wash(c,panel-.086f,C(.752f,.624f,.436f),aa);
        wash(c,panel-.028f,navy*.74f,aa);
        wash(c,panel,mix(C(.059f,.179f,.25f),C(.97f,.461f,.162f),.52f+.45f*cos(3.f*q.x)),aa);
        if(panel<0.f){
            wash(c,abs(loop(q.x,.273f))-.035f,navy,aa);
            wash(c,abs(loop(p.y,.529f))-.039f,navy,aa);
        }
        wash(c,abs(p.y-cornice+.194f)-.056f,bulb*.85f,aa);
        wash(c,abs(p.y-cornice+.426f)-.094f,navy,aa);
        float cap=6.4f-dz*.27f;
        if(dz<1.55f&&p.y>3.f){
            float2 motif=V(loop(q.x,.328f),p.y-5.f);
            wash(c,max(abs(motif.x)-.145f,p.y-cap-1.79f),navy,aa);
            wash(c,max(abs(motif.x)-.067f,p.y-cap-1.47f),pink,aa);
            wash(c,max(abs(motif.x)-.021f,p.y-cap-1.34f),bulb,aa);
        }
        if(p.y<3.f){
            float2 u=V(loop(q.x,1.13f),p.y-1.37f);
            c=C(.172f,.075f,.062f)+.28f*bulb*gauss(abs(p.y-2.24f));
            float door=rnd(u,V(.477f,1.166f),.172f);
            wash(c,door-.041f,bulb*.63f,aa);
            wash(c,door-.011f,navy,aa);
            wash(c,door,bulb*(.16f+.58f*E(.69f,2.48f,p.y)+.26f*noise(p*4.f)),aa);
            wash(c,abs(u.x)-.024f,C(.112f,.059f,.039f),aa);
            wash(c,abs(u.y+.06f)-.022f,C(.112f,.061f,.047f),aa);
            wash(c,rect(V(abs(u.x)-.108f,u.y+.07f),V(.021f,.278f)),bulb*.68f,aa);
            float pilaster=loop(q.x+1.695f,3.39f);
            wash(c,abs(pilaster)-.239f,stucco*(1.05f+.39f*cos(13.f*pilaster)),aa);
            wash(c,abs(pilaster)-.062f,bulb*.51f,aa);
            if(p.y<.18f)c=C(.138f,.108f,.093f)+.12f*gauss((p.y-.15f)*36.f);
        }
    }
    // The projecting marquee has a rounded return, three banks of bulbs and a deep soffit.
    float frontX=3.03f, edgeZ=5.1f, endZ=17.2f;
    float zz=frontX/ray.x;
    if(zz>=edgeZ-.01f&&zz<endZ){
        float hx=EYE+ray.y*zz;
        float nearEdge=max(0.f,5.62f-zz);
        float corner=nearEdge*nearEdge;
        float2 marquee=V(zz,hx);
        float a=px*zz/FOCAL;
        float h=hx-2.983f;
        float height=.509f-.32f*corner;
        if(abs(h)<=height){
            c=C(.144f,.047f,.055f)+.122f*gauss(h*4.f);
            float place=zz-10.56f;
            float2 deco=V(loop(place,.89f),h);
            float diamond=abs(deco.x)*.57f+abs(deco.y);
            c+=.387f*bulb*gauss(h*3.4f);
            wash(c,abs(diamond-.219f)-.014f,bulb*.81f,a);
            wash(c,abs(diamond-.13f)-.017f,pink,a);
            c+=glow(length(deco),.046f)*(.74f+.26f*sin(t*7.f+floor(zz/.89f)*2.f));
            float bar=abs(abs(h)-.306f);
            wash(c,bar-.027f,bulb*1.2f,a);
            wash(c,abs(abs(h)-.487f)-.018f,bulb*.79f,a);
            float2 bead=V(loop(zz,.142f),abs(h)-.403f);
            float chase=.38f+.77f*pow(.5f+.5f*cos(1.17f*floor(zz/.142f+.5f)-8.74f*t*sign(h)),3.f);
            c+=glow(length(bead),.039f)*chase;
        }else if(h< -height&&ray.y>.001f){
            float depth=(2.474f-EYE)/ray.y;
            float x=ray.x*depth;
            if(x>frontX&&x<4.91f&&depth<endZ){
                c=C(.175f,.064f,.044f)+.09f*bulb;
                float2 lamps=loop2(V(depth,x),V(.34f,.267f));
                c+=glow(length(lamps),.049f);
                c+=.4f*bulb*gauss(loop(x,.267f)*25.f);
            }
        }
    }
    if(zz>16.1f&&zz<25.3f){
        float endY=EYE+endZ*ray.y,endX=endZ*ray.x;
        if(endX<frontX&&endX>2.39f&&endY>2.49f&&endY<3.44f){
            c=C(.36f,.099f,.072f);
            c+=glow(length(V(loop(endX,.151f),abs(endY-2.965f)-.348f)),.035f);
        }
    }
    return mix(c,bg,.59f*E(10.5f,31.f,z));
}
// Louvered stands, curbside umbrellas and reflections in the old box offices.
float3 sidewalk(float3 ray,float3 bg,float px){
    float3 c=bg;
    if(ray.x<-.046f){
        float z=-2.612f/ray.x;
        float2 p=V(z,EYE+ray.y*z);
        float w=px*z/FOCAL;
        if(z<32.f&&p.y>0.f){
            float f=floor((p.x+.81f)/4.21f);
            float h=hash(V(f,8.4f));
            float2 a=p-V(4.21f*f-.81f+1.60f+.41f*h,1.47f+.19f*h);
            a.x*=.72f;
            float3 ink=navy*(1.f+.3f*h);
            if(h>.114f){
                float2 b=a+V(.096f,.453f);
                if(a.y<0.f){
                    wash(c,abs(a.x)-.022f,ink*1.17f,w);
                    wash(c,rnd(b+V(.0f,.265f),V(.212f,.322f),.18f),ink,w);
                    wash(c,length(b*V(1.f,.89f))-.133f,ink,w);
                    wash(c,seg(b,V(.137f,-.126f),V(.201f,-.419f))-.067f,ink,w);
                    wash(c,seg(b,V(-.143f,-.189f),V(-.239f,-.505f))-.073f,ink,w);
                    wash(c,seg(b,V(.084f,-.475f),V(.148f,-1.42f))-.083f,ink,w);
                    wash(c,seg(b,V(-.071f,-.475f),V(-.124f,-1.42f))-.079f,ink,w);
                }
                float dome=length((a+V(.0f,.13f))*V(.94f,1.93f))-.851f;
                float edge=-.077f+.055f*cos(a.x*16.73f);
                float shape=max(dome,edge-a.y);
                float3 cloth=mix(C(.036f,.177f,.199f),C(.636f,.109f,.089f),.5f+.5f*cos(12.08f*h));
                float spoke=cos(14.84f*a.x/(1.08f-a.y));
                wash(c,shape,cloth*(.838f+.125f*spoke+1.27f*a.y),w);
                wash(c,abs(shape)-.009f,bulb*.39f,w);
                wash(c,rect(a-V(.0f,.336f),V(.021f,.047f)),ink,w);
            }
            c=mix(c,bg,.65f*E(5.f,29.f,z));
        }
    }else if(ray.x>.086f){
        float z=3.726f/ray.x, w=px*z/FOCAL;
        float2 p=V(z,EYE+ray.y*z);
        if(z>5.6f&&z<19.86f&&p.y>0.f&&p.y<2.491f){
            float2 q=V(loop(p.x-6.23f,3.66f),p.y);
            float k=.7f+.27f*cos(13.f*q.x);
            float3 tile=C(.475f,.249f,.139f)*k;
            float wing=max(0.f,2.051f-p.y);
            float radius=.148f+.08f*E(.39f,.34f,p.y)+.12f*E(2.08f,2.231f,p.y);
            float arch=abs(q.x)-radius-.22f*E(2.231f,2.474f,p.y);
            wash(c,arch,tile*(.914f+.084f*cos(q.x*64.f)),w);
            if(arch<0.f){
                wash(c,abs(p.y-.39f)-.045f,navy,w);
                wash(c,abs(p.y-2.12f)-.059f,bulb*.687f,w);
                wash(c,abs(p.y-.292f)-.025f,bulb*.53f,w);
                wash(c,abs(q.x)-.019f,bulb*.71f,w);
            }
            float2 lamp=V(loop(p.x-6.23f+1.83f,3.66f),p.y-1.78f);
            wash(c,seg(lamp,V(.0f,.148f),V(.0f,.772f))-.017f,navy,w);
            wash(c,rnd(lamp,V(.135f,.186f),.051f),navy,w);
            wash(c,rnd(lamp,V(.119f,.141f),.042f),bulb,w);
            c+=glow(length(lamp),.079f);
        }
    }
    return c;
}

struct Cab {float3 center;float3 across,back;float roll,z,bounce;};
Cab cabAt(float t){
    float z=3.74f+(4.f-t)*3.95f-.258f*SQ(max(0.f,4.f-t));
    float x=.557f+.59f*min(0.f,z-3.74f)+1.63f*(1.f-exp(-.363f*max(z-3.74f,0.f)));
    float yaw=.533f*exp(-.363f*max(0.f,z-3.74f));
    float b=.013f*sin(13.f*t)+.007f*sin(8.1f*t)-.066f*gauss((t-4.069f)*11.f)+.035f*gauss((t-4.21f)*11.f);
    return {C(x,0.f,z),C(cos(yaw),0.f,-sin(yaw)),C(sin(yaw),0.f,cos(yaw)),.017f*sin(4.f*t),z,b};
}
float3 place(Cab a,float3 q){return a.center+a.back*q.z+a.across*q.x+C(0.f,q.y,0.f);}
inline float3 local(Cab a,float3 q){return C(dot(q,a.across),q.y,dot(q,a.back));}
constant float3 tire=C(.009f,.015f,.022f);
constant float3 black=C(.011f,.023f,.029f);
constant float3 chrome=C(.523f,.635f,.715f);
constant float3 saffron=C(1.05f,.513f,.014f);
float3 cabSide(float2 p,float3 old,float a,float t){
    float2 q=p-V(.93f,.939f);
    
    float side=rnd(q,V(.971f,.703f),.094f);
    float3 c=old;
    wash(c,side,black+C(.043f,.072f,.098f)*gauss((q.y+.59f)*26.f),a);
    if(side<0.f){
        float2 door=p-V(.646f,.947f);
        float opening=rnd(door,V(.521f,.480f),.108f);
        wash(c,opening-.048f,chrome*.76f,a);
        wash(c,opening-.026f,tire,a);
        wash(c,opening,C(.031f,.051f,.052f)+.096f*old,a);
        wash(c,rnd(p-V(.343f,.717f),V(.196f,.283f),.14f),C(.083f,.057f,.046f),a);
        wash(c,seg(p,V(.441f,.861f),V(.39f,1.453f))-.073f,black*1.72f,a);
        wash(c,rect(p-V(.551f,.641f),V(.021f,.291f)),chrome*.48f,a);
        wash(c,rnd(p-V(1.061f,.719f),V(.167f,.25f),.039f),C(.15f,.057f,.037f),a);
        wash(c,rnd(p-V(1.412f,1.208f),V(.166f,.193f),.063f),C(.071f,.123f,.135f),a);
        wash(c,abs(q.y+.523f)-.026f,saffron,a);
        wash(c,abs(q.y+.577f)-.009f,chrome,a);
        wash(c,rect(p-V(1.56f,.839f),V(.234f,.028f)),saffron*.75f,a);
        if(p.x>1.15f)c+=.031f*noise(p*V(19.f,2.f));
        if(q.y>.527f)c=saffron*(.827f+.15f*cos(q.x*2.4f));
        wash(c,abs(q.y-.573f)-.012f,chrome,a);
    }
    wash(c,rnd(p-V(.939f,1.682f),V(.967f,.13f),.113f),black*1.5f,a);
    wash(c,abs(rnd(p-V(.939f,1.682f),V(.967f,.13f),.113f))-.012f,chrome*.6f,a);
    float2 wheel=p-V(1.485f,.254f);
    float dist=length(wheel);
    wash(c,dist-.261f,tire,a);
    wash(c,abs(dist-.19f)-.018f,C(.044f,.062f,.072f),a);
    wash(c,dist-.134f,chrome*(.48f+wheel.y),a);
    wash(c,dist-.106f,black,a);
    wash(c,abs(dist-.077f)-.024f,chrome*(.468f+.374f*sin(7.f*(atan2(wheel.y,wheel.x)-t*17.34f))),a);
    wash(c,dist-.036f,saffron*.7f,a);
    return c;
}
float3 cabFront(float2 p,float3 old,float a,float t){
    float3 c=old;
    float ox=abs(p.x);
    float window=rnd(V(ox+.084f*max(0.f,p.y-1.f),p.y-1.21f),V(.55f,.329f),.094f);
    float lower=rnd(V(ox+.13f*max(0.f,.69f-p.y),p.y-.701f),V(.585f,.36f),.182f);
    float mask=min(lower,window-.089f);
    float3 enamel=black+.014f*noise(p*14.f)+C(.062f,.14f,.19f)*gauss((p.x+.32f)*12.f);
    wash(c,rnd(p-V(0.f,.843f),V(.604f,.507f),.111f),black,a);
    wash(c,mask,enamel,a);
    if(mask<0.f){
        c+=C(.61f,.264f,.059f)*gauss((.535f-p.x)*31.f);
        c+=C(.11f,.25f,.267f)*gauss((p.x+.501f)*28.f);
        float3 yellow=saffron*(.89f-.23f*ox+.11f*p.y);
        if(p.y>.84f)c=yellow;
        wash(c,abs(p.y-.827f)-.016f,chrome,a);
        wash(c,abs(p.y-.462f)-.022f,yellow*.79f,a);
        wash(c,abs(p.y-.422f)-.008f,chrome,a);
        wash(c,window-.041f,chrome*.86f,a);
        wash(c,window-.029f,black,a);
        if(window<0.f){
            c=C(.042f,.108f,.122f)+.08f*old;
            float2 face=p-V(-.043f+.012f*sin(4.f*t),1.289f);
            float3 skin=C(.37f,.172f,.074f);
            wash(c,rnd(face+V(.0f,.314f),V(.211f,.174f),.109f),C(.241f,.189f,.123f),a);
            wash(c,seg(V(abs(face.x),face.y),V(.071f,-.126f),V(.018f,-.239f))-.026f,C(.387f,.286f,.154f),a);
            wash(c,seg(V(abs(face.x),face.y),V(.139f,-.209f),V(.213f,-.341f))-.063f,C(.119f,.096f,.075f),a);
            wash(c,length(face*V(1.27f,1.f))-.144f,black,a);
            wash(c,length((face+V(.0f,.019f))*V(1.39f,1.f))-.122f,skin*(.66f+3.1f*face.x),a);
            wash(c,length((face-V(.0f,.084f))*V(1.4f,2.9f))-.134f,black,a);
            wash(c,length((face+V(.0f,.083f))*V(1.14f,1.89f))-.067f,skin*.36f,a);
            wash(c,seg(V(abs(face.x),face.y),V(.0f,-.042f),V(.045f,-.057f))-.012f,black,a);
            wash(c,seg(V(abs(face.x),face.y),V(.017f,.038f),V(.065f,.032f))-.008f,black,a);
            wash(c,length((face-V(.015f,-.011f))*V(1.65f,1.f))-.021f,skin*1.05f,a);
            wash(c,seg(face,V(-.022f,-.073f),V(.026f,-.072f))-.004f,skin*.39f,a);
            wash(c,rnd(face-V(.0f,.108f),V(.107f,.039f),.031f),C(.104f,.057f,.044f),a);
            wash(c,seg(face,V(-.114f,.084f),V(.118f,.093f))-.008f,black,a);
            wash(c,length(V(abs(face.x)-.045f,face.y-.014f))-.009f,black,a);
            wash(c,seg(p,V(-.273f,1.39f),V(-.233f,1.132f))-.011f,bulb*.64f,a);
            for(int j=0;j<7;j++){
                wash(c,length(p-V(-.273f+.007f*j,1.36f-.032f*j))-.019f,(j%2==0?pink:saffron),a);
            }
            c=mix(c,skyBlue,.085f+.198f*E(.98f,1.506f,p.y));
            float x=p.x+.38f*p.y;
            c+=C(.068f,.147f,.18f)*gauss((x-.136f)*8.f);
            c+=C(.318f,.17f,.055f)*gauss((x-.823f)*17.f);
            float2 glass=V(p.x*49.f,p.y*7.f+t*1.4f);
            c+=.098f*pow(noise(glass),4.f);
            wash(c,seg(p,V(-.294f,.997f),V(.239f,.997f))-.022f,black,a);
            wash(c,seg(p,V(-.038f,.885f),V(-.038f,1.009f))-.026f,chrome*.42f,a);
            wash(c,length((V(abs(face.x),face.y)+V(-.195f,.293f))*V(.85f,1.21f))-.054f,skin*.81f,a);
            float2 hand=V(abs(face.x)-.195f,face.y+.293f);
            for(int k=0;k<4;k++){
                wash(c,seg(hand,V(-.036f+.02f*k,.009f),V(-.034f+.02f*k,-.026f))-.008f,skin*(.66f+.06f*k),a);
            }
            c+=C(.139f,.278f,.307f)*gauss((x-.311f)*11.f);
            float2 wiper=V(.149f,.932f);
            float2 end=wiper+rot(V(-.452f,.092f),-.51f-.43f*sin(t*8.6f));
            wash(c,seg(p,wiper,end)-.009f,black,a);
            wash(c,seg(p,mix(wiper,end,.46f),end)-.016f,black,a);
            wash(c,abs(window)-.014f,black,a);
        }
        float2 indicator=V(ox-.436f,p.y-.741f);
        wash(c,length(indicator)-.069f,chrome*.72f,a);
        wash(c,length(indicator)-.053f,bulb*.82f,a);
        c+=glow(length(indicator),.021f)*.46f;
        wash(c,rnd(V(ox-.381f,p.y-.577f),V(.085f,.033f),.008f),saffron*.87f,a);
    }
    float cover=rnd(V(p.x,p.y-1.68f+.109f*p.x*p.x),V(.628f,.142f),.125f);
    wash(c,cover,black+C(.046f,.072f,.088f)*gauss((p.y-1.783f)*23.f),a);
    wash(c,abs(cover)-.009f,chrome*.69f,a);
    wash(c,rnd(V(ox,p.y-1.583f),V(.605f,.087f),.036f),saffron,a);
    wash(c,seg(V(ox,p.y),V(.54f,1.099f),V(.698f,1.241f))-.011f,chrome,a);
    wash(c,rnd(V(ox-.705f,p.y-1.266f),V(.052f,.081f),.038f),chrome,a);
    wash(c,rnd(V(ox-.705f,p.y-1.266f),V(.042f,.069f),.031f),black*3.f,a);
    return c;
}
float3 vehicle(float3 ray,float3 bg,float px,float t){
    Cab a=cabAt(t);
    if(a.z< -2.65f)return bg;
    float3 o=local(a,C(0.f,EYE,0.f)-a.center),v=local(a,ray);
    float3 c=bg;
    // Wheels under the rear axle also have visible tread when viewed end on.
    for(int j=0;j<2;j++){
        float rear=(1.43f-o.z)/v.z;
        float2 q=o.xy+v.xy*rear-V(j==0?-.524f:.524f,.232f);
        float w=px*rear/FOCAL;
        if(rear>.04f)wash(c,rnd(q,V(.094f,.235f),.063f),tire*1.49f+C(.046f,.079f,.09f)*gauss((q.x-.054f)*67.f),w);
    }
    // Side, curved windscreen, then the front mudguard, lamp and tyre.
    float depth=(sign(o.x)*.602f-o.x)/v.x;
    float2 q=V(o.z+v.z*depth,o.y+v.y*depth-a.bounce);
    float w=px*depth/FOCAL;
    if(depth>.09f&&q.x>-.09f&&q.x<2.11f&&q.y<1.91f&&q.y>-.07f)c=cabSide(q,bg,w,t);
    depth=(-.041f-o.z)/v.z;
    if(depth>.09f){
        float2 p=o.xy+v.xy*depth;
        p.y-=a.bounce+a.roll*p.x;
        float2 window=p;
        if(p.y>.9f){
            float m=.135f*(p.y-.89f);
            window+=m*v.xy/v.z;
        }
        if(abs(p.x)<.954f&&p.y<1.88f&&p.y>.19f)c=cabFront(window,c,px*depth/FOCAL,t);
    }
    depth=(-.421f-o.z)/v.z;
    if(depth>.08f){
        float2 p=o.xy+v.xy*depth;w=px*depth/FOCAL;
        float2 tyre=p-V(.0f,.25f);
        float wheel=rnd(tyre,V(.099f,.251f),.065f);
        wash(c,wheel,tire*(1.38f+.49f*cos(107.f*p.x)),w);
        if(wheel<0.f)c+=.036f*E(.1f,.87f,sin(101.f*p.y-97.f*t+21.f*abs(p.x)));
        p.y-=a.bounce;
        float fender=rnd(p-V(0.f,.439f),V(.167f,.146f),.082f);
        wash(c,fender,black+C(.091f,.191f,.198f)*gauss((p.x+.086f)*28.f),w);
        wash(c,abs(fender)-.013f,chrome,w);
        wash(c,abs(rnd(p-V(.0f,.482f),V(.156f,.089f),.053f))-.011f,saffron,w);
        float head=length(p-V(.0f,.672f));
        wash(c,head-.163f,black,w);
        wash(c,head-.139f,chrome*(.91f+.38f*sin(p.y*84.f)),w);
        wash(c,head-.119f,black,w);
        wash(c,head-.104f,C(3.6f,2.8f,1.9f),w);
        c+=glow(head,.097f)*1.24f*E(.18f,.1f,head);
    }
    return mix(c,bg,.67f*E(2.5f,24.f,a.z));
}
kernel void avenue(ARGS){
    float2 p=pos(ij,s);float px=1.f/s.h,t=s.t;
    float3 r=look(p);
    float3 c=skyline(p,t,px);
    if(r.x<0.f)c=market(r,t,c,px,-1.f);
    else{
        c=market(r,t,c,px,1.f);
        c=cinema(r,t,c,px);
    }
    c=sidewalk(r,c,px);
    float3 before=c;
    c=vehicle(r,c,px,t);
    float mask=max(max(abs(c.x-before.x),abs(c.y-before.y)),abs(c.z-before.z));
    float mist=.045f*gauss((p.y-HORIZON)*13.f);
    A[ij.y*s.w+ij.x]=float4(c+mist*skyBlue,E(.0002f,.014f,mask));
    B[ij.y*s.w+ij.x]=0.f;
}
kernel void splashes(ARGS){
    float2 id=float2(ij);
    float2 r=hash2(id+8.31f);float q=hash(id-7.8f);
    float age=s.t-4.f-.237f*r.x;
    if(age<0.f||age>1.34f)return;
    float side=ij.y%2==0?1.f:-1.f;
    float angle=.316f+1.22f*r.y;
    float velocity=1.46f+2.45f*q+.41f*sin(14.f*r.y+4.f*r.x);
    float k=.45f+1.92f*hash(id*.71f+6.f);
    Cab a=cabAt(s.t-age);
    float3 base=place(a,C(side*(.043f+.061f*r.y),.018f,-.458f));
    float3 v=C(side*velocity*cos(angle)*1.45f-.7f,velocity*sin(angle),-k);
    float3 pt=base+v*age-C(0.f,4.91f*age*age,.0f);
    if(pt.y<=0.f||pt.z<.13f)return;
    float2 pos=proj(pt);
    float2 end=proj(pt+.009f*(v-C(.0f,9.82f*age,0.f)));
    float2 d=(end-pos)*s.h;
    float2 center=pos*s.h+.5f*V(s.w,s.h);
    int n=clamp(int(length(d))+1,1,18);
    float alpha=max(.001f,.061f+.49f*pow(q,6.f))*E(1.3f,.32f,age)*clamp(float(s.h)/880.f,.17f,1.f);
    device atomic_uint *ink=(device atomic_uint*)B;
    for(int j=0;j<n;j++){
        int2 xy=int2(center+d*((j+.5f)/float(n)));
        if(xy.x>0&&xy.x<s.w-1&&xy.y>0&&xy.y<s.h-1){
            int l=(xy.x+xy.y*s.w)*4;
            atomic_fetch_add_explicit(ink+l,uint(8192.f*alpha),memory_order_relaxed);
            if(q>.64f){
                atomic_fetch_add_explicit(ink+l+4,uint(2831.f*alpha),memory_order_relaxed);
                atomic_fetch_add_explicit(ink+l+4*s.w,uint(3398.f*alpha),memory_order_relaxed);
            }
        }
    }
}
float rain(float2 p,float t,float px){
    float sum=0.f;
    for(int j=0;j<4;j++){
        float k=j+1.f;
        float2 cell=V(.019f+.013f*j,.102f+.078f*j);
        float2 z=V(p.x-.112f*p.y,p.y-(1.33f+1.08f*j)*t)/cell;
        float2 id=floor(z);
        float2 v=(fract(z)-.5f)*cell;float2 r=hash2(id+39.39f*k);
        v.x-=(r.x-.5f)*cell.x*.89f;
        float fade=E(.49f,.0f,abs(v.y)/cell.y);
        float thickness=.00033f+.00016f*k;
        float streak=gauss(v.x/max(thickness,.55f*px))*fade;
        sum+=streak*.22f*min(1.f,thickness/px)*(.18f+.92f*r.y);
    }
    return sum;
}
float3 flooded(float2 p,float t,float px,device float4 *A,constant Shot& s){
    float z=FOCAL*EYE/max(.00001f,p.y-HORIZON);
    float x=z*(p.x-VANISH)/FOCAL;
    float2 world=V(x,z);
    float front=saturate(.8f/z);
    float2 offset=V(.0f,.79f*t);
    float n=fb(world*V(3.f,12.f)+offset);
    float l=noise(p*V(39.f,438.f)+V(1.14f*t,-3.1f*t));
    float rip=0.f,spec=0.f;
    for(int i=0;i<3;i++){
        float2 grid=world*(2.07f+i*.72f)+4.33f*i;
        float2 id=floor(grid);float2 r=hash2(id+5.6f*i);
        float age=fract(t*(1.23f+.18f*i)+hash(id+8.f));
        float2 dp=fract(grid)-(.23f+.54f*r);
        float radius=length(dp);
        float ring=radius-.248f*sqrt(age);
        float strength=gauss(ring*48.f)*(1.f-age)*E(.29f,.06f,radius);
        rip+=strength*sin(ring*174.f)*.063f;
        spec+=strength;
    }
    float2 delta=world-V(.352f,3.37f);
    float hit=t-4.f;float d=length(delta);
    float wake=gauss((d-2.43f*hit)*1.79f)*E(-.02f,.14f,hit);
    rip+=wake*sin(d*24.f-58.f*hit)*.065f;
    float2 mirror=V(p.x,2.f*HORIZON-p.y);
    mirror+=V((n-.5f)*.033f,(n-.5f)*.189f+(l-.5f)*.046f+rip)*E(.0f,.062f,p.y-HORIZON);
    float2 coord=mirror*s.h+.5f*V(s.w,s.h)-.5f;
    float3 ref=readAt(A,coord,s).rgb;
    ref+=readAt(A,coord+V((l-.5f)*.011f,.014f)*s.h,s).rgb*.27f;
    float3 c=C(.016f,.066f,.091f)+ref*(.326f+.329f*n+.125f*l);
    c+=spec*mix(C(.16f,.36f,.421f),bulb*.49f,E(.07f,.38f,p.x));
    c+=skyBlue*wake*(.22f+.46f*l);
    Cab a=cabAt(t);
    float3 lamp=place(a,C(0.f,.672f+a.bounce,-.421f));
    if(lamp.z>.06f){
        float2 lp=proj(lamp);
        float dx=p.x-lp.x;
        float rad=.088f+.052f*front;
        float ht=HORIZON+FOCAL*EYE/lamp.z;
        float vertical=E(ht-.063f,ht,p.y)*E(.64f,ht,p.y);
        float shine=gauss((dx+(n-.49f)*.096f)/rad);
        c+=C(1.41f,1.03f,.487f)*shine*vertical*(.66f+.67f*l+1.68f*spec)*(.93f-.44f*E(3.f,18.f,lamp.z));
    }
    if(z>6.f)c=mix(c,skyBlue*.53f,E(6.f,58.f,z));
    float2 tireMark=world-V(lamp.x,lamp.z);
    c*=1.f-.91f*exp(-sq(tireMark*V(2.75f,4.39f)));
    float3 localFloor=local(a,C(world.x,0.f,world.y)-a.center);
    float2 rear=V(abs(localFloor.x)-.557f,localFloor.z-1.46f);
    c*=1.f-.76f*exp(-sq(rear*V(2.7f,4.41f)));
    c*=1.f-.61f*exp(-sq(V(localFloor.x*1.59f,localFloor.z-.71f)));
    c+=C(.178f,.279f,.333f)*E(.16f,.02f,abs(tireMark.y))*gauss((abs(tireMark.x)-.152f)*19.f);
    return c;
}
kernel void monsoon(ARGS){
    int i=ij.x+ij.y*s.w;float2 p=pos(ij,s);float px=1.f/s.h,t=s.t;
    float4 image=A[i];
    float3 c=image.rgb;
    float2 focal=p-V(.014f,.013f);
    float haze=gauss(length(focal*V(2.91f,2.01f)));
    if(image.w<.11f){
        float3 soft=.0f;
        for(int j=0;j<7;j++){
            soft+=readAt(A,float2(ij)+rot(V(.0025f,0.f),TAU*j/7.f)*s.h,s).rgb;
        }
        c=mix(c,soft/7.f,.38f+.33f*haze);
    }
    if(p.y>HORIZON){
        float3 surface=flooded(p,t,px,A,s);
        float z=FOCAL*EYE/max(.0001f,p.y-HORIZON);
        float x=(p.x-VANISH)*z/FOCAL;
        float road=E(4.61f,4.33f,abs(x));
        road=mix(E(.18f,.083f,abs(p.x-VANISH)),road,E(.0f,.019f,p.y-HORIZON));
        c=mix(c,surface,(1.f-image.w)*road);
    }
    float spray=float(((device uint*)B)[4*i])/8192.f;
    float lit=E(.15f,.47f,p.x);
    float3 silver=mix(C(.63f,.886f,1.15f),C(1.33f,1.09f,.76f),lit);
    float3 lamp=place(cabAt(t),C(.0f,.676f,-.42f));
    if(lamp.z>.07f){
        float2 u=p-proj(lamp);
        float scale=lamp.z/FOCAL;
        float flare=gauss(length(u)*scale*2.64f);
        silver=mix(silver,C(2.f,1.79f,1.36f),.88f*flare);
        c+=bulb*(.23f*flare+.09f*gauss(u.y*scale*25.f)*gauss(u.x*scale*1.49f));
    }
    silver*=.74f+.51f*fb(p*51.f+V(-t,t)*3.f);
    silver+=max(.0f,c-.45f)*.51f;
    c=mix(c,silver,.94f*(1.f-exp(-spray)));
    if(t>4.32f&&t<5.12f){
        Cab cab=cabAt(t);
        float3 trace=place(cab,C(.6f,.022f,1.46f));
        if(trace.z>.11f){
            float2 u=(p-proj(trace))*trace.z/FOCAL;
            float plume=E(.0f,.093f,u.x)*E(.69f,.11f,u.x)*gauss((u.y+.05f)/(.06f+.16f*abs(u.x)));
            float mist=E(.33f,.84f,noise(u*V(48.f,121.f)-V(16.f*t,2.f*t)));
            c=mix(c,silver,.69f*plume*mist*E(4.32f,4.54f,t)*E(5.12f,4.94f,t));
        }
    }
    float drips=rain(p,t,px);
    c+=drips*(C(.725f,.981f,1.161f)+.6f*c);
    float3 bloom=0.f;
    float2 arm=V(.0f,1.f);
    for(int j=0;j<23;j++){
        float2 coord=float2(ij)+arm*(.002f+.0022f*j)*s.h;
        bloom+=max(.0f,readAt(A,coord,s).rgb-.81f);
        arm=rot(arm,2.39996f);
    }
    c+=.013f*bloom;
    c*=1.162f-.35f*sq(p);
    c=c/(.91f+c*.38f);
    c=pow(max(.0f,c),float3(.906f));
    c+=.018f*(hash(float2(ij))-.5f);
    writeRGB(rgb,i,c);
}
