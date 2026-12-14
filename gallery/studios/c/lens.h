/* A small software camera. Units are half the image height at the focus
 * plane. In world space Y is up and Z points toward the viewer. */
#define Xaxis v(1,0,0)
#define Yaxis v(0,1,0)
#define Zaxis v(0,0,1)
typedef struct {V o,x,y,z;} Basis;
static inline Basis at(V point){return (Basis){point,Xaxis,Yaxis,Zaxis};}
static inline V dir(Basis b,V t){return plus(plus(mul(b.x,t.x),b.y,t.y),b.z,t.z);}
static inline V place(Basis b,V t){return add(b.o,dir(b,t));}
static inline V pos(Basis b,float x,float y,float z){return place(b,v(x,y,z));}
static inline Basis axes(V origin,V x,V y,V z){return (Basis){origin,x,y,z};}
static inline Basis nested(Basis b,V origin,V x,V y,V z){return axes(place(b,origin),dir(b,x),dir(b,y),dir(b,z));}
static inline Basis along(V start,V end,V up){
 V a=unit(sub(end,start)),c=unit(cross(a,up)),b=cross(c,a);
 return axes(start,a,b,c);
}
static inline Basis turn(Basis b,float z,float y,float x){
 return nested(b,black,rz(ry(rx(Xaxis,x),y),z),rz(ry(rx(Yaxis,x),y),z),rz(ry(rx(Zaxis,x),y),z));
}
static inline Basis shift(Basis b,float x,float y,float z){b.o=pos(b,x,y,z);return b;}
static inline Basis scale3(Basis b,float x,float y,float z){b.x=mul(b.x,x);b.y=mul(b.y,y);b.z=mul(b.z,z);return b;}
typedef struct {
 V key,halfway,rim,keycol,ambient,rimcol;
 float keypower,wrap,focal,zoom,focus,dof,ao,grain,fade,contrast,vignette;
 V view;
} Camera;
static Camera lens;
typedef struct {float x,y,z; V c;} Pt;
static inline float projection(float z){return lens.zoom*lens.focal/max(.1f,lens.focal+lens.view.z-z);}
static inline Pt screen(V p,V c){
 float f=projection(p.z)*(.5f*H);
 return (Pt){W*.5f+(p.x-lens.view.x)*f,H*.5f-(p.y-lens.view.y)*f,p.z,c};
}
static inline Pt flatpoint(float x,float y,float z,V c){return (Pt){(W+x*H)*.5f,H*.5f*(1-y),z,c};}
static inline V eyeDir(V p){return unit(sub(add(lens.view,v(0,0,lens.focal)),p));}
static inline V world(Pt p){
 float q=px/projection(p.z);
 return v((p.x-W*.5f)*q+lens.view.x,(H*.5f-p.y)*q+lens.view.y,p.z);
}
static inline void setLight(V key,V power,V ambient,V rim,V tint){
 lens.key=unit(key);lens.rim=unit(rim);
 lens.halfway=unit(add(lens.key,Zaxis));
 lens.keycol=power;lens.ambient=ambient;lens.rimcol=tint;
}
static inline void initCamera(float focal,float zoom,float focus,float dof){
 lens=(Camera){.keypower=1,.wrap=.24f,.focal=focal,.zoom=zoom,.focus=focus,.dof=dof,.ao=.24f,.grain=.019f,.vignette=.19f,.contrast=1.035f};
 setLight(v(-.62f,.79f,.66f),v(.83f,.77f,.63f),v(.26f,.32f,.38f),v(.65f,.45f,-.51f),v(.74f,.77f,.56f));
}
static inline V tint(V a,float z){return mix(a,white,z);}
static inline V shade(V c,V n,float shine,float trans){
 float k=dot(n,lens.key);
 float lam=sat((k+lens.wrap)/(1+lens.wrap));
 V light=plus(lens.ambient,lens.keycol,lam+trans*sat(-k));
 float edge=sat(dot(n,lens.rim));
 V lit=dotc(c,light);
 lit=plus(lit,dotc(tint(c,.32f),lens.rimcol),edge*edge*(1+trans));
 if (shine>0){
  float h=sat(dot(n,lens.halfway));
  float spec=pow8(h);spec*=spec;
  lit=plus(lit,lens.keycol,shine*spec*(.29f+1.16f*pow4(spec)));
  lit=plus(lit,lens.rimcol,shine*.68f*pow4(edge));
 }
 return lit;
}
static inline Pt vertex(V p,V n,V colour,float shine,float trans){return screen(p,shade(colour,n,shine,trans));}
static inline void paint(int k,float z,V c){
 if(z>film[k].z){film[k].col=c;film[k].z=z;}
}
static inline void wash(int k,float z,V c,float a){
 if(z>=film[k].z){
  film[k].col=mix(film[k].col,c,a);
  if(a>.33f)film[k].z=z;
 }
}
/* A stamp supplies highlights, glitter, drifting spores, defocused points,
 * and soft-edged shadows. Radius and feather are measured in pixels. */
static inline void stamp(Pt p,float radius,float feather,float opacity,bool glow,bool writeZ){
 float reach=radius+feather+.5f;
 int lx=max(0,floorf(p.x-reach)),rx=min(W-1,p.x+reach),ly=max(0,floorf(p.y-reach)),ry=min(H-1,p.y+reach);
 float r=max(.22f,feather),outer=sq(radius+r),inner=sq(max(0,radius-r));
 float q=1/(outer-inner);
 for(int y=ly;y<=ry;y++)for(int x=lx;x<=rx;x++){
  int k=y*W+x;
  if(p.z<film[k].z)continue;
  float d=sq(x+.5f-p.x)+sq(y+.5f-p.y);
  if(d>=outer) continue;
  float a=opacity*s3(sat((outer-d)*q));
  film[k].col=glow?plus(film[k].col,p.c,a):mix(film[k].col,p.c,a);
  if(writeZ&&a>.42f)film[k].z=p.z;
 }
}
static inline void disk(V p,float r,float feather,V c,float a,bool glow,bool writeZ){
 float f=projection(p.z)*.5f*H;
 stamp(screen(p,c),r*f,max(.55f,feather*f),a,glow,writeZ);
}
static inline void soft(float x,float y,float r,float feather,V c,float alpha,bool add){
 stamp(flatpoint(x,y,100,c),.5f*H*r,max(.5f,.5f*H*feather),alpha,add,false);
}
static inline void shine(V p,float radius,V c,float intensity){
 disk(p,radius*.14f,.001f,c,intensity,true,false);
 disk(p,radius*.37f,radius*.38f,c,intensity*.38f,true,false);
 disk(p,radius,radius,c,intensity*.088f,true,false);
}
static inline void sky(V low,V high,V side,V glow,float bx,float by){
 rep(j,H){
  float y=1-(j+.5f)*px;V a=mix(low,high,sm(-1.25f,1.09f,y));
  rep(i,W){
   float x=(i+.5f-W*.5f)*px;
   V c=mix(a,side,sm(-.4f,1.85f,x+.14f*y)*.75f);
   c=plus(c,glow,1.f/(1+1.16f*(sq(x-bx)+sq(y-by))));
   film[j*W+i]=(Pixel){c,-1000};
  }
 }
}
static inline float ran(int seed,int index){return hashf(pair(seed,index));}
static inline float rr(int seed,int index,float a,float b){return lerp(a,b,ran(seed,index));}
static inline float sran(int seed,int i){return rr(seed,i,-1,1);}
static inline void bokeh(int seed,int count,V c,V d,float radius,float alpha,float flow,float flicker){
 rep(i,count){
  int k=i+seed;
  float speed=rr(k,3,.6f,2.2f),f=flow*T*speed;
  float x=sran(k,0)*2.4f+f*.28f+.051f*sinf(2*f+k);
  float y=sran(k,1)*1.44f+f*.25f;
  float r=radius*(.12f+.87f*sq(ran(k,2))),s=rr(k,7,.07f,.88f);
  float level=alpha*(1-flicker*wav(rr(k,13,1,10)*T+k))*(.26f+.74f*ran(k,4));
  V tint=mix(c,d,ran(k,5));
  soft(x,y,r,r*s,tint,level,true);
 }
}
/* Scattered dust or pollen with size determined by depth. */
static inline void pollen(int seed,int count,V c,float drift,float lift,float brightness,float radius){
 rep(i,count){
  int j=seed+i;
  float z=rr(j,2,-1.22f,1.97f),y=sran(j,3)*1.48f,x=sran(j,4)*2.47f;
  float f=T*rr(j,1,.5f,1.3f);
  y+=lift*f+.033f*sinf(f*9+j*.213f);
  x+=drift*f+.054f*sinf(f*4+j);
  float size=radius*rr(j,5,.22f,1.21f),def=.007f*sq(z-lens.focus);
  float a=brightness*rr(j,6,.25f,.98f)*(.45f+.55f*wav(j+f*8))/(1+def/(size+.001f));
  disk(v(x,y,z),size+def,.23f*size+.68f*def,c,a,true,false);
 }
}
/* Triangles are clipped in scanlines. Subpixel mesh vertices interpolate
 * their own pigment, illumination and depth in camera space. */
static inline void tri(Pt a,Pt b,Pt c){
 if(a.y>b.y){Pt t=a;a=b;b=t;}
 if(c.y<b.y){Pt t=b;b=c;c=t;}
 if(a.y>b.y){Pt t=a;a=b;b=t;}
 if(a.y>=H||c.y<=0||mn(a.x,b.x,c.x)>=W||mx(a.x,b.x,c.x)<0)return;
 float x1=b.x-a.x,y1=b.y-a.y,x2=c.x-a.x,y2=c.y-a.y;
 float det=x1*y2-y1*x2;
 if(fabsf(det)<.0001f)return;
 float inv=1/det,dyU=-x2*inv,dyV=x1*inv,dxU=y2*inv,dxV=-y1*inv;
 V ab=sub(b.c,a.c),ac=sub(c.c,a.c);
 float dz1=b.z-a.z,dz2=c.z-a.z;
 float slac=x2/y2,slab=x1/max(y1,.00001f),slbc=(c.x-b.x)/max(c.y-b.y,.00001f);
 int low=max(0,ceilf(a.y-.5f)),high=min(H,ceilf(c.y-.5f));
 for(int j=low;j<high;j++){
  float y=j+.5f,yy=y-a.y;
  float A=a.x+slac*yy,B=y<b.y?a.x+slab*yy:b.x+slbc*(y-b.y);
  int lx=max(0,ceilf(min(A,B)-.5f)),rx=min(W,ceilf(max(A,B)-.5f));
  float u0=dyU*yy,v0=dyV*yy;
  for(int i=lx;i<rx;i++){
    float x=i+.5f-a.x;
    float u=u0+x*dxU,w=v0+x*dxV;
    float z=a.z+dz1*u+dz2*w;
    int index=j*W+i;
    if(z>film[index].z){film[index].z=z;film[index].col=plus(plus(a.c,ab,u),ac,w);}
  }
 }
}
static inline void quad(Pt a,Pt b,Pt c,Pt d){tri(a,b,c);tri(b,d,c);}
static inline void mesh(Pt *prev,Pt *cur,int n){rep(i,n)quad(prev[i],prev[i+1],cur[i],cur[i+1]);}
/* Thin fibres and filaments are tapered in 3D, then integrated across a
 * camera pixel. Stroke width is a radius in world units. */
static inline void fibre(Pt a,Pt b,float ra,float rb,float opacity){
 float dx=b.x-a.x,dy=b.y-a.y,d2=dx*dx+dy*dy;
 float limit=max(ra,rb)+1;
 if(max(a.x,b.x)+limit<0||min(a.x,b.x)-limit>=W||max(a.y,b.y)+limit<0||min(a.y,b.y)-limit>=H)return;
 if(d2<.36f){stamp(a,max(.25f,ra),.47f,opacity,false,true);return;}
 float q=1/d2;
 int jmin=max(0,floorf(min(a.y,b.y)-limit)),jmax=min(H-1,max(a.y,b.y)+limit);
 float slope=dx/(dy+(dy<0?-.00001f:.00001f));
 for(int j=jmin;j<=jmax;j++){
  float y=j+.5f-a.y;
  float ex=a.x+slope*y;
  float spread=limit*(fabsf(slope)+1);
  int imin=max(0,floorf(max(min(a.x,b.x)-limit,ex-spread))),imax=min(W-1,min(max(a.x,b.x)+limit,ex+spread));
  for(int i=imin;i<=imax;i++){
   float x=i+.5f-a.x;
   float t=sat((x*dx+y*dy)*q);
   float z=lerp(a.z,b.z,t);
   int k=j*W+i;
   if(z<film[k].z)continue;
   float d=(x-t*dx)*(x-t*dx)+(y-t*dy)*(y-t*dy);
   float r=lerp(ra,rb,t);
   if(d>sq(r+.59f))continue;
   float w=sat((r+.59f-sqrtf(d))*.96f)*min(1,2.45f*r+.07f);
   wash(k,z,mix(a.c,b.c,t),w*opacity);
  }
 }
}
static inline void thread(V a,V b,float ra,float rb,V ca,V cb,float op){
 fibre(screen(a,ca),screen(b,cb),ra*projection(a.z)*.5f*H,rb*projection(b.z)*.5f*H,op);
}
static inline void hair(V a,V b,V c,float ra,float rc,V ca,V cc,float op,int steps){
 Pt last=screen(a,ca);float r=ra*projection(a.z)*.5f*H;
 for(int j=1;j<=steps;j++){
  float t=(float)j/steps;
  V p=bez(a,b,c,t);
  Pt next=screen(p,mix(ca,cc,t));float r2=lerp(ra,rc,t)*projection(p.z)*.5f*H;
  fibre(last,next,r,r2,op);last=next;r=r2;
 }
}
static inline V filmAt(int i,int j){return film[(int)max(0,min(H-1,j))*W+(int)max(0,min(W-1,i))].col;}
static const float sampleXY[16][2]={{.12f,.31f},{-.65f,-.38f},{-.12f,.7f},{.23f,-.68f},{-.43f,.36f},{.68f,.14f},{-.24f,-.19f},{.61f,-.48f},{.43f,.66f},{-.83f,.15f},{-.43f,-.85f},{.36f,-.25f},{-.01f,-.94f},{.95f,-.16f},{-.63f,.71f},{.11f,.98f}};
static inline float lumin(V c){return c.x*.28f+c.y*.57f+c.z*.15f;}
static inline V optical(int i,int j){
 int idx=j*W+i;
 float z=film[idx].z;
 V c=film[idx].col;
 bool fg=z>-99;
 float radius=fg?min(28.f,lens.dof*sq(z-lens.focus))*H/1080.f:0;
 if(fg&&radius>.49f){
  V sum=black;float weight=0;
  rep(k,16){
   int dx=roundf(radius*sampleXY[k][0]),dy=roundf(radius*sampleXY[k][1]);
   int x=max(0,min(W-1,i+dx)),y=max(0,min(H-1,j+dy));
   Pixel tap=film[y*W+x];
   float w=tap.z-z>.24f?0.f:1.f;
   sum=plus(sum,tap.col,w);weight+=w;
  }
  c=mix(c,mul(sum,1/max(1,weight)),.96f*sm(.49f,1.2f,radius)*min(1,weight));
 }
 if(i>0&&j>0&&i<W-1&&j<H-1){
  V e=film[idx+1].col,w=film[idx-1].col,n=film[idx-W].col,s=film[idx+W].col;
  V diff=mul(add(add(n,s),add(e,w)),.25f);
  float a=fabsf(lumin(sub(diff,c)));
  float f=sm(.04f,.23f,a);
  float b=fabsf(lumin(sub(e,w))),d=fabsf(lumin(sub(n,s)));
  V correction=mix(mul(add(e,w),.5f),mul(add(n,s),.5f),sm(-.17f,.17f,b-d));
  c=mix(c,mix(diff,correction,.55f),.51f*f*sm(1.4f,.6f,radius));
 }
 if (fg&&lens.ao>0&&radius<2.9f){
  float occ=0;
  int spacing=max(1,H*.00454f);
  rep(k,8){
   int x=max(0,min(W-1,i+(int)(sampleXY[k][0]*spacing*(k<4?2:4))));
   int y=max(0,min(H-1,j+(int)(sampleXY[k][1]*spacing*(k<4?2:4))));
   float dz=film[y*W+x].z-z;
   occ+=sm(.006f,.035f,dz)*sm(.41f,.064f,dz);
  }
  c=mul(c,1-lens.ao*occ*.124f);
 }
 return c;
}
static void expose(void){
 rep(j,H){
  float y=(j+.5f-H*.5f)*px;
  rep(i,W){
   int index=j*W+i;
   float x=(i+.5f-W*.5f)*px;
   V c=optical(i,j);
   float vign=1-lens.vignette*(.22f*x*x+.45f*y*y);
   c=plus(mul(c,vign*lens.contrast),white,lens.fade+(1-lens.contrast)*.28f);
   storepixel(index,c,lens.grain*(hashf(index+9285)-.5f));
  }
 }
}
/* Exact separable box passes on distant objects. Flatten their depth
 * only after optical integration, before drawing the foreground. */
static void veil(int rounds,float width,float depth){
 int rad=max(1,roundf(width*H*.5f));
 Pixel *scratch=malloc((size_t)W*H*sizeof(Pixel)); if(!scratch)return;
 rep(s,rounds){
  rep(j,H){
   Pixel *in=film+j*W,*out=scratch+j*W;
   V sum=mul(in[0].col,rad+1);
   for(int x=1;x<=rad;x++)sum=add(sum,in[(int)min(W-1,x)].col);
   rep(i,W){
    out[i].col=mul(sum,1.f/(2*rad+1));
    sum=add(sub(sum,in[(int)max(0,i-rad)].col),in[(int)min(W-1,i+rad+1)].col);
   }
  }
  rep(i,W){
   V sum=mul(scratch[i].col,rad+1);
   for(int y=1;y<=rad;y++)sum=add(sum,scratch[(int)min(H-1,y)*W+i].col);
   rep(j,H){
    film[j*W+i]=(Pixel){mul(sum,1.f/(2*rad+1)),depth};
    sum=add(sub(sum,scratch[(int)max(0,j-rad)*W+i].col),scratch[(int)min(H-1,j+rad+1)*W+i].col);
   }
  }
 }
 free(scratch);
}
