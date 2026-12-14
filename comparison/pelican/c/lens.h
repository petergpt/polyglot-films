// A compact, single-threaded forward renderer. Directional depth atlases
// supply broad occlusion and key shadows. Scan bands bound AA working memory.
static int W,H;
static f sec,phase,travel,reach,gust,pride,excite,wince,dip;
static P camera,right,up,forward,sun,key;
static f focal,yaw;
static Pixel *image;
static U *out;
static inline Pixel pack(P c){
    I k=__builtin_convertvector(__builtin_elementwise_min(__builtin_elementwise_max(c+.5f,O),V(255,255,255)),I);
    return k.x|(k.y<<8)|(k.z<<16);
}
static inline P unpack(Pixel p){return V(p&255,(p>>8)&255,(p>>16)&255);}
static inline P project(P a){
    P d=a-camera;
    f z=1.f/mx(dot(d,forward),.05f),k=z*focal;
    return V(.5f*W+dot(d,right)*k,.5f*H-dot(d,up)*k,z);
}
static P ray(f x,f y){return forward+((x-.5f*W)*right+(.5f*H-y)*up)/focal;}
typedef struct {P col,p;} Point;
static Point *screen;
static int size_screen;
static void room(void){
    if(size_screen<cv){size_screen=cv;screen=realloc(screen,sizeof(*screen)*cv);if(!screen)abort();}
}
typedef struct {P a,b,c,o; f scale; int n;} Atlas;
static Atlas atlas;
static f *depth;
static inline P lightcoord(P p){
    P q=p-atlas.o;
    return V(dot(q,atlas.a)+.5f*atlas.n,dot(q,atlas.b)+.5f*atlas.n,dot(q,atlas.c));
}
static inline int maxi(int x,int y){return x<y?y:x;}
static inline int mini(int x,int y){return x<y?x:y;}
static void depth_tri(P a,P b,P c){
    int n=atlas.n;
    int x0=maxi(0,(int)ceilf(mn(a.x,mn(b.x,c.x)))),x1=mini(n-1,(int)floorf(mx(a.x,mx(b.x,c.x))));
    int y0=maxi(0,(int)ceilf(mn(a.y,mn(b.y,c.y)))),y1=mini(n-1,(int)floorf(mx(a.y,mx(b.y,c.y))));
    if(x1<x0||y1<y0)return;
    b-=a;c-=a;
    f det=b.x*c.y-b.y*c.x;if(fabsf(det)<1.e-8f)return;
    f ux=c.y/det,uy=-c.x/det,vx=-b.y/det,vy=b.x/det;
    for(int y=y0;y<=y1;y++){
        f u=ux*(x0-a.x)+uy*(y-a.y),v=vx*(x0-a.x)+vy*(y-a.y);
        f *dst=depth+y*n;
        for(int x=x0;x<=x1;x++,u+=ux,v+=vx){
            if(u>=0&&v>=0&&u+v<=1.f)dst[x]=mx(dst[x],a.z+u*b.z+v*c.z);
        }
    }
}
static void depthmap(P dir,int n,f width){
    room();if(!depth)depth=malloc(1536*1536*sizeof(f));
    dir=unit(dir);P h=unit(cross(Y,dir)),v=cross(dir,h);
    atlas=(Atlas){h*(n/width),v*(n/width),dir,V(0,1.48,0),n/width,n};
    loop(i,n*n)depth[i]=-30;
    loop(i,nv)screen[i].p=lightcoord(verts[i].p);
    loop(i,nt){Tri q=tris[i];depth_tri(screen[q.a].p,screen[q.b].p,screen[q.c].p);}
}
static f shadow(P p,f spread,f bias,int taps){
    int n=atlas.n;
    if(p.x<spread+2||p.x>=n-2-spread||p.y<spread+2||p.y>=n-2-spread)return 0;
    static const f sx[16]={.15f,-.46f,.29f,-.16f,.68f,-.69f,.08f,-.28f,.90f,-.86f,.58f,.18f,-.43f,.78f,-.94f,-.11f};
    static const f sy[16]={.12f,-.21f,-.65f,.72f,.44f,.37f,-.26f,-.89f,-.36f,-.49f,-.07f,.96f,.49f,.61f,.05f,-.54f};
    f k=0;
    loop(i,taps){
        int x=(int)(p.x+.5f+sx[i]*spread),y=(int)(p.y+.5f+sy[i]*spread);
        f d=depth[y*n+x]-p.z;
        k+=sat((d-bias)*85.f);
    }
    return k/taps;
}
static void light_rider(void){
    P dirs[]={V(.6,.94,.9),V(-.8,.78,.87),V(.05,.13,1),V(.92,.55,-.9)};
    loop(k,LEN(dirs)){
        depthmap(dirs[k],432,5.85f);
        loop(i,nv){
            Vertex *v=verts+i; f co=dot(v->n,atlas.c);
            if(co<-.14f)continue;
            P a=lightcoord(v->p+v->n*.021f);int x=(int)(a.x+.5f),y=(int)(a.y+.5f);
            if(x<2||y<2||x>429||y>429)continue;
            f *base=depth+y*432+x,w=0;
            int off[]={1,-1,432,-432,0};
            loop(j,5){
                f d=base[off[j]]-a.z;
                w+=sat((d-.002f)*38.f)*sat(1.19f-1.8f*d);
            }
            v->ao+=w*(co+.16f)*.095f;
        }
    }
    depthmap(key,1320,6.2f);
    loop(i,nv){
        Vertex *v=verts+i;f co=dot(v->n,atlas.c);
        if(co>-.24f)v->light=1-shadow(lightcoord(v->p+.012f*v->n),3.6f,.013f,12);
    }
    // Smooth once within each connected surface, never across material joins.
    // This stabilises small contact shadows on the moving vanes.
    loop(i,nv)screen[i].p=V(verts[i].ao,verts[i].light,1)*5.f;
    loop(i,nt){
        Tri q=tris[i];
        P w=V(verts[q.a].ao+verts[q.b].ao+verts[q.c].ao,
              verts[q.a].light+verts[q.b].light+verts[q.c].light,3);
        screen[q.a].p+=w;screen[q.b].p+=w;screen[q.c].p+=w;
    }
    loop(i,nv){
        P a=screen[i].p;
        verts[i].ao=a.x/a.z;verts[i].light=a.y/a.z;
    }
}
static P glaze(P x){
    // Warm, gently compressed colour at the bright end.
    P e=__builtin_elementwise_max(x-228.f,O);
    return x-e+(e*30.f)/(e+30.f);
}
static P shade(const Vertex *v){
    P n=v->n,c=v->c;
    int m=v->m;
    if(m==UNLIT)return c;
    if(m==GLEAM)return V(255,254,226);
    P eye=unit(camera-v->p);
    if(dot(eye,n)<-.06f)n=-n;
    f facing=sat(dot(n,eye)),ed=1-facing;
    f lit=dot(n,key),sunlight=sat(.22f+.78f*lit)*v->light;
    f top=n.y*.5f+.5f;
    f fill=sat(dot(n,V(.54,.55,.62)));
    f occ=sat(v->ao);
    f edge=q4(ed);
    f highlight=sat(dot(n,unit(eye+key))),spec=q8(highlight);
    f soft=sat(dot(n,unit(eye+V(.44,.68,.63))));
    P reflection=2*dot(n,eye)*n-eye;
    P specWarm=V(1,.78,.43),specCool=V(.72,.91,1);
    P sky=V(.537,.526,.606)+V(.185,.274,.303)*top+V(.142,.103,.062)*fill;
    P warm=V(.46,.31,.122)*sunlight;
    P shad=V(1,1,1)-V(.43,.41,.34)*occ;
    P light=sky+warm;
    P ci;
    switch(m){
        case PLUME:case PEARL:{
            f rim=ed*ed*ed*sat(-.76f*n.x+.83f*n.y+.162f);
            f velvet=(.15+sat(lit+.24f)*v->light)*edge;
            f sunlit=sat(.40f+.72f*lit)*v->light;
            light=V(.47,.492,.607)+top*V(.252,.304,.309)+fill*V(.143,.11,.057)+sunlit*V(.51,.327,.118);
            ci=(c*light+V(7,4,1)+specWarm*(velvet*68.f+spec*28.f*v->light)+specCool*(edge*12.f+q8(soft)*5.f))*shad;
            ci+=V(162,99,33)*rim*(.21f+.79f*v->light)+V(22,8,3)*sat(n.y)*sat(-n.x);
            ci+=V(25,9,6)*sq(sat(-n.y))*(1.f-occ*.6f);
            if(m==PEARL)ci+=V(10,6,2)*fill;
            break;
        }
        case BEAK: case POUCH:case SKIN:{
            f sheen=m==BEAK?1.22f:m==SKIN?.46f:.37f;
            ci=c*(light+V(.119,.077,.014)+V(.069,.040,.009)*ed)*shad+
                specWarm*((25.f*spec+103.f*q4(spec))*v->light*sheen+edge*(48.f+55.f*sunlight))+
                specCool*((38*q8(q8(soft))+7*sq(soft))*sheen);
            break;
        }
        case GLASS:case PUPIL:{
            f gloss=smooth(-.09f,.14f,reflection.y);
            ci=c*(light+V(.13,.15,.15))*shad+gloss*V(14,23,36)+q8(ed)*V(38,63,80)+q8(q8(soft))*V(50,61,62);
            if(m==PUPIL) ci-=V(1,3,4);
            break;
        }
        case GILT:case PAINT:case STEEL:{
            f y=reflection.y;
            f horizon=smooth(-.19f,.06f,y);
            P refl=tint(V(114,70,45)+sat(-y)*V(82,59,47),V(249,246,208)-V(135,68,14)*sat(2*y),horizon);
            refl*=1-.56f*bump(y,-.22f,-.11f,-.06f,.012f);
            f gloss=q4(sat(dot(reflection,unit(V(.34,.76,.55)))));
            f hot=q8(spec);
            if(m==PAINT)ci=c*(light+V(.195f,.012,.013))*shad+refl*(.034f+.42f*edge+.09f*gloss)+V(199,213,224)*q4(gloss);
            else ci=(refl*c*(1.f/228.f)+c*(.115f+.13f*fill))*shad+V(128,146,157)*sq(gloss);
            ci+=specWarm*((300.f*hot+55.f*sq(spec))*v->light+50*edge);
            break;
        }
        case RUBBER:
            ci=c*light*shad+V(14,19,26)*(edge+.35f*top)+V(50,39,30)*spec*v->light;
            break;
        case HIDE:
            ci=c*light*shad+V(18,13,9)*q8(soft)+specWarm*(48*spec*v->light+26.f*edge);
            break;
        case ROCK:
            ci=c*light;break;
        case WATER:
            ci=c+V(38,34,24)*sq(ed)+V(132,104,69)*spec;break;
        case DROPLET:{
            f lower=sat(-n.y);
            f hot=q8(sat(dot(n,unit(V(-.42f,.634f,.73f)))));
            f facet=smooth(-.20f,.35f,reflection.y);
            ci=tint(V(116,178,196),V(222,241,235),facet);
            ci+=V(49,28,12)*smooth(1.f,2.751f,v->p.y);
            ci+=V(115,79,47)*sq(lower)+V(104,94,67)*sq(ed)+V(195,165,123)*sq(hot);
            break;
        }
        case FOAM:
            ci=c*(V(.78,.815,.916)+V(.318,.214,.105)*sat(.46f+.61f*lit))+specWarm*(28*edge+75*spec);
            ci+=V(32,17,5)*smooth(1.01f,2.88f,v->p.y);break;
        default: ci=c*light*shad;
    }
    return glaze(ci);
}
#define BAND 24
static int *bands,*links,*heads;
static int caplinks;
static void paint(int samples){
    if(!nt)return;
    room();
    int bw=W*samples,bh=H*samples,nb=(H+BAND-1)/BAND;
    if(!heads)heads=malloc(nb*sizeof(*heads));
    loop(i,nb)heads[i]=-1;
    loop(i,nv){
        P p=project(verts[i].p);
        screen[i]=(Point){shade(verts+i),V(p.x*samples-.5f,p.y*samples-.5f,p.z)};
    }
    int used=0;
    loop(i,nt){
        Tri q=tris[i];P a=screen[q.a].p,b=screen[q.b].p,c=screen[q.c].p;
        f lo=mn(a.y,mn(b.y,c.y)),hi=mx(a.y,mx(b.y,c.y));
        if(lo>bh-1||hi<0||mn(a.x,mn(b.x,c.x))>bw-1||mx(a.x,mx(b.x,c.x))<0)continue;
        int y0=(int)(mx(0,lo)/(samples*BAND)),y1=mini(nb-1,(int)(hi/(samples*BAND)));
        for(int j=y0;j<=y1;j++){
            if(used>=caplinks){caplinks=caplinks?caplinks*2:262144;
                bands=realloc(bands,caplinks*sizeof(*bands));links=realloc(links,caplinks*sizeof(*links));}
            links[used]=heads[j];heads[j]=used;bands[used++]=i;
        }
    }
    int pixels=bw*BAND*samples;f *zbuf=malloc(pixels*sizeof(f));
    Pixel *colors=malloc(pixels*sizeof(Pixel));
    loop(bi,nb){
        if(heads[bi]<0)continue;
        int y0=bi*BAND*samples,y1=mini(bh,y0+BAND*samples);
        memset(zbuf,0,(y1-y0)*bw*sizeof(f));
        for(int i=heads[bi];i>=0;i=links[i]){
            Tri q=tris[bands[i]];
            Point *s=&screen[q.a],*t=&screen[q.b],*r=&screen[q.c];
            P a=s->p,b=t->p,c=r->p;
            int xl=maxi(0,(int)ceilf(mn(a.x,mn(b.x,c.x)))),xh=mini(bw-1,(int)floorf(mx(a.x,mx(b.x,c.x))));
            int yl=maxi(y0,(int)ceilf(mn(a.y,mn(b.y,c.y)))),yh=mini(y1-1,(int)floorf(mx(a.y,mx(b.y,c.y))));
            if(xh<xl||yh<yl)continue;
            b-=a;c-=a;
            f det=b.x*c.y-b.y*c.x;if(fabsf(det)<1.e-8f)continue;
            f ux=c.y/det,uy=-c.x/det,vx=-b.y/det,vy=b.x/det;
            P base=s->col,cu=t->col-base,cvv=r->col-base;
            for(int y=yl;y<=yh;y++){
                f u=ux*(xl-a.x)+uy*(y-a.y),v=vx*(xl-a.x)+vy*(y-a.y);
                int off=(y-y0)*bw;
                for(int x=xl;x<=xh;x++,u+=ux,v+=vx){
                    if(u>=-1.e-5f&&v>=-1.e-5f&&u+v<=1.00001f){
                        f z=a.z+u*b.z+v*c.z;int j=off+x;
                        if(z>zbuf[j]){zbuf[j]=z;colors[j]=pack(base+cu*u+cvv*v);}
                    }
                }
            }
        }
        for(int y=y0/samples;y<y1/samples;y++)loop(x,W){
            Pixel *dest=image+y*W+x;int start=(y*samples-y0)*bw+x*samples;
            uint32_t rb=0,g=0;
            loop(j,samples)loop(k,samples){
                int z=start+j*bw+k;Pixel p=zbuf[z]>0?colors[z]:*dest;
                rb+=p&0xff00ff;g+=p&0xff00;
            }
            int d=samples*samples;
            *dest=(((rb&65535)+d/2)/d)|((((g>>8)+d/2)/d)<<8)|((((rb>>16)+d/2)/d)<<16);
        }
    }
    free(zbuf);free(colors);nv=nt=0;
}
