/* Reusable solids. Parameter conventions for bodies use the local X
 * direction from tail to nose. Theta wraps from back through +Z. */
typedef struct {Basis frame;V radii;} Hull;
typedef struct {V p,n,t,b;} Surface;
static inline Hull hull(Basis basis,float length,float width,float height){return (Hull){basis,v(length,width,height)};}
static inline Surface pearl(Hull h,float a,float b){
 float sa=sinf(a),ca=cosf(a),sb=sinf(b),cb=cosf(b);
 V u=v(sa,ca*cb,ca*sb);
 V p=place(h.frame,dotc(h.radii,u));
 V n=unit(dir(h.frame,v(u.x/h.radii.x,u.y/h.radii.y,u.z/h.radii.z)));
 V bitan=unit(dir(h.frame,v(0,-h.radii.y*sb,h.radii.z*cb)));
 V tan=cross(n,bitan);
 return (Surface){p,n,tan,bitan};
}
static inline void solid(Hull h,V c,float shine,float transmission,int detail){
 int rows=max(4,min(90,detail)),cols=rows*2;
 Pt strip[2][184];
 float ss[184],cc[184];
 for(int j=0;j<=cols;j++){ss[j]=sinf(TAU*j/cols);cc[j]=cosf(TAU*j/cols);}
 for(int i=0;i<=rows;i++){
  Pt *row=strip[i&1];
  float a=PI*(i/(float)rows-.5f),x=sinf(a),r=max(0,cosf(a));
  for(int j=0;j<=cols;j++){
    V u=v(x,r*cc[j],r*ss[j]);V p=place(h.frame,dotc(h.radii,u));
    V n=unit(dir(h.frame,v(u.x/h.radii.x,u.y/h.radii.y,u.z/h.radii.z)));
    row[j]=vertex(p,n,c,shine,transmission);
  }
  if(i)mesh(strip[1-(i&1)],row,cols);
 }
}
static inline void ellipsoid(Basis basis,float length,float height,float depth,V c,float shine,int detail){
 solid(hull(basis,length,height,depth),c,shine,.019f,detail);
}
static inline void orb(V p,float r,V c,float shine,int detail){ellipsoid(at(p),r,r,r,c,shine,detail);}
static inline void bead(V p,float r,V c){orb(p,r,c,.52f,8);}
static inline Basis segment(V a,V b){
 V u=unit(sub(b,a)),up=fabsf(u.y)>.8f?Zaxis:Yaxis;
 return along(a,b,up);
}
static inline void link3(V a,V b,float r0,float r1,V c0,V c1,float shine,int cols){
 Basis axis=segment(a,b);
 Pt past[2]={0};
 cols=min(88,max(cols,4));
 for(int j=0;j<=cols;j++){
  float t=TAU*j/cols;
  V m=plus(mul(axis.y,cosf(t)),axis.z,sinf(t));
  V n=unit(plus(m,axis.x,(r0-r1)/max(.0001f,norm(sub(b,a)))));
  Pt left=vertex(plus(a,m,r0),n,c0,shine,0),right=vertex(plus(b,m,r1),n,c1,shine,0);
  if(j)quad(past[0],past[1],left,right);
  past[0]=left;past[1]=right;
 }
}
static inline void link2(V a,V b,float r0,float r1,V c){link3(a,b,r0,r1,c,c,.21f,10);}
static inline void tube4(V a,V b,V c,V d,float r0,float r1,V c0,V c1,float shine,int rows,int cols){
 Pt strip[2][65];
 cols=min(64,max(4,cols));
 V z=segment(a,b).z;
 for(int j=0;j<=rows;j++){
  float u=(float)j/rows;
  V t=unit(sub(bez(b,c,d,u),bez(a,b,c,u)));
  V y=unit(cross(z,t));z=cross(t,y);
  V p=cubic(a,b,c,d,u),pigment=mix(c0,c1,u);
  float r=lerp(r0,r1,u);
  Pt *row=strip[j&1];
  for(int i=0;i<=cols;i++){
   float phase=TAU*i/cols;
   V n=plus(mul(y,cosf(phase)),z,sinf(phase));
   row[i]=vertex(plus(p,n,r),n,pigment,shine,.042f);
  }
  if(j)mesh(strip[1-(j&1)],row,cols);
 }
}
static inline void tube(V a,V b,V c,float r0,float r1,V c0,V c1,float shine,int rows,int cols){
 tube4(a,mix(a,b,.66666667f),mix(c,b,.66666667f),c,r0,r1,c0,c1,shine,rows,cols);
}
static inline void corneal(V center,float r,V edge,V iris,float aimX,float aimY,float size,float life){
 orb(center,r,edge,.23f,20);
 V f=unit(v(aimX,aimY,1));
 V up=unit(sub(Yaxis,mul(f,f.y))),right=cross(up,f);
 Pt strip[2][81];
 for(int a=0;a<=24;a++){
  float phi=a/24.f*1.44f;
  Pt *row=strip[a&1];
  for(int j=0;j<=80;j++){
   float t=TAU*j/80;
   V q=plus(mul(up,cosf(t)),right,sinf(t)),N=plus(mul(f,cosf(phi)),q,sinf(phi));
   V p=plus(center,N,r*1.011f);
   float luma=.76f+.26f*sinf(t*27+phi*2)+.17f*sinf(t*18-3*phi);
   V col=mul(iris,(.53f-.29f*q.y+.06f*luma)*luma);
   col=mix(cl(0x040307),col,sm(size-.05f,size+.019f,phi)*sm(1.42f,1.03f,phi));
   float env=sm(.004f,.48f,N.y)*(.35f+.65f*sm(.95f,.2f,fabsf(N.x)));
   col=plus(col,cl(0x9ad5f9),env*life*.51f);
   col=plus(col,cl(0x79bebe),pow4(1-sat(N.z))*.31f);
   col=plus(col,cl(0xf6e7c8),.84f*sm(.20f,.037f,len(N.x+.30f,N.y-.4f))*life);
   row[j]=screen(p,col);
  }
  if(a)mesh(strip[1-(a&1)],row,80);
 }
 shine(add(center,mul(unit(v(-.36f,.44f,.89f)),r*1.052f)),r*.77f,cl(0xffffee),life);
 shine(add(center,mul(unit(v(-.12f,.34f,.93f)),r*1.053f)),r*.29f,cl(0xe2faff),.79f*life);
}
/* A folded feather. Centre ridge and curved barbs have independent
 * normals. Parameter tip can be positive for a contrasting end spot. */
static inline V vaneP(V a,V b,V c,V span,V normal,float width,float bend,float t,float u){
 float w=width*sqrtf(sat(1-sq((t-.43f)*1.748f)))*sm(0,.12f,t);
 V p=bez(a,b,c,t);
 p=plus(p,span,w*u);
 p=plus(p,normal,w*(bend-.18f*fabsf(u)-.19f*u*u));
 return p;
}
static void vane(V a,V b,V c,V span,V n,float width,float bend,V root,V tip,float mark,V end,int detail,float level){
 V travel=unit(sub(c,a));
 span=unit(span);n=unit(n);
 Pt rows[2][9];
 int count=detail>24?22:15;
 for(int i=0;i<=count;i++){
  Pt *row=rows[i&1];float t=(float)i/count;
  for(int j=0;j<=8;j++){
   float u=j*.25f-1;
   V p=vaneP(a,b,c,span,n,width,bend,t,u);
   V dirN=unit(plus(n,span,.26f*u+.16f*(u>0?1:-1)));
   V color=mix(root,tip,sm(.06f,.84f,t));
   color=mix(color,end,sm(1-mark-.035f,1-mark,t+.008f*u));
   color=mul(color,(.81f+.18f*(1-fabsf(u)))*level);
   row[j]=vertex(p,dirN,color,.16f,.22f);
  }
  if(i)mesh(rows[1-(i&1)],row,8);
 }
 V spineColor=tint(mix(root,tip,.44f),.26f);
 hair(plus(a,n,.001f),plus(b,n,(bend+.04f)*width),plus(c,n,.001f),width*.042f,width*.008f,spineColor,tip,.82f,11);
 for(int i=0;i<detail;i++){
  float t=.08f+.90f*(i+.3f)/detail,jit=ran(27,i);
  for(int side=-1;side<=1;side+=2){
   float da=min(.99f-t,.28f*width/max(.005f,norm(sub(c,a)))+.048f);
   V start=vaneP(a,b,c,span,n,width,bend,t,.045f*side);
   V middle=vaneP(a,b,c,span,n,width,bend,t+.42f*da,.51f*side);
   V edge=vaneP(a,b,c,span,n,width,bend,t+da,side*(1.01f+.014f*jit));
   V col=mix(root,tip,t);
   if(t+da>1-mark)col=end;
   col=mul(col,level);
   col=jit>.43f?tint(col,.28f):mul(col,.42f);
   hair(plus(start,n,.0008f),plus(middle,n,.0024f),plus(edge,n,.0006f),.00057f,.0002f,col,col,.52f,2);
  }
 }
}
/* Veined leaf blade between three points, transverse curvature and veins. */
static void blade(V root,V elbow,V tip,V width,V pigment,V accent,float bend,float ripples,int detail){
 V n=unit(cross(sub(tip,root),width));
 if(n.z<0)n=mul(n,-1);
 Pt rows[2][33];
 int cols=20;
 for(int i=0;i<=detail;i++){
  float t=(float)i/detail;
  Pt *row=rows[i&1];
  V center=bez(root,elbow,tip,t);
  float half=sinf(PI*t)*(.68f+.35f*t),rh=norm(width);
  for(int j=0;j<=cols;j++){
   float u=2.f*j/cols-1;
   float vein=pow8(wav((t-fabsf(u)*.211f)*64));
   V p=plus(center,width,half*u*(1+.053f*sinf(t*42+4*u)*ripples));
   p=plus(p,n,rh*half*(bend*u*u+.093f*fabsf(u)+.069f*ripples*sinf(t*19+2*u)*u));
   V nn=unit(plus(n,width,(-2*bend*u-.099f*copysignf(1,u))/max(.001f,rh)));
   V color=mix(pigment,accent,sat(.46f*t+.28f*vein+.2f*fabsf(u)));
   row[j]=vertex(p,nn,color,.10f,.42f);
  }
  if(i)mesh(rows[1-(i&1)],row,cols);
 }
 hair(root,elbow,tip,.017f*norm(width),.0002f,accent,pigment,.78f,detail/2);
}
