/* A continuous skin runs from belly to crown. The broad pale auricular
   shields are broken by the edge of the nap and a dark swept eye line. */
static V mantle(V p,float variation){
 float x=p.x-.061f,y=p.y-1.381f;
 float auricle=1-sq((x+.008f)/(x<0?.294f:.301f))-sq((y-.17f*x)/(y>0?.182f:.199f));
 auricle+=.051f*sinf(x*25-.24f)+.085f*variation;
 float dent=.088f*bell((x+.19f)/.083f);
 float shield=sm(-.054f,.051f,auricle-dent)*sm(.073f,.142f,fabsf(p.z));
 float breast=sm(.93f,1.031f,p.y+.448f*(.034f-p.x)+.045f*variation);
 breast=1-breast;
 breast*=sm(-.214f,-.082f,p.x+.068f*variation-.057f*cosf(4*p.y));
 if(p.y<.42f)breast=max(breast,sm(.44f,.215f,p.y)*sm(-.589f,-.32f,p.x));
 float stripe=1-sq((y-.184f*x-.014f*bell((x+.12f)/.103f))/(.01f+.044f*sm(-.232f,.008f,x)));
 float triangle=1-sq((x-.195f*y+.005f)/(.109f-.338f*min(.252f,fabsf(y))))-sq(y/.148f);
 float cap=sm(-.034f,.019f,triangle+.145f*variation);
 float flick=sm(-.019f,.007f,stripe*.024f)*sm(-.244f,-.145f,x)*sm(.077f,.01f,x);
 float line=max(flick,cap);
 V charcoal=mix(cl(0x10101d),cl(0x2f435a),sm(.13f,1.65f,p.y)*.60f+.218f*variation);
 V pale=mix(cl(0xc9ced7),cl(0xfff8e5),sm(1.136f,1.463f,p.y+.231f*p.x));
 V feather=mix(charcoal,cl(0xf7f1de),breast);
 feather=mix(feather,pale,shield);
 V spectacle=mix(cl(0x11111b),cl(0x38435e),sm(.041f,.144f,fabsf(y)));
 feather=mix(feather,spectacle,line*shield);
 float groove=bell((y+.072f-.8f*x*x+.08f*x)/.021f)*sm(.012f,-.032f,x)*sm(-.245f,-.108f,x);
 return mul(feather,(1-.15f*groove)*(.969f+.113f*variation));
}
static V plumage(V pigment,V n,V p,float filament){
 float lit=dot(n,lens.key);
 V env=plus(lens.ambient,lens.keycol,sm(-.71f,.932f,lit));
 float pale=sm(.16f,.59f,pigment.x);
 float gloss=pow8(sat(dot(n,unit(v(-.24f,.843f,.45f)))));
 V colour=dotc(pigment,env);
 colour=plus(colour,cl(0x536997),(.07f+.37f*gloss)*(1-pale));
 colour=add(colour,mul(hairlight(n,0),.78f+.76f*filament));
 float rim=pow8(sat(dot(n,lens.rim)+.14f));
 colour=plus(colour,cl(0xffb56e),rim*(.29f+.13f*pale+.22f*filament));
 float shadow=sm(1.113f,.98f,p.y)*sm(.789f,1.03f,p.y);
 return mul(colour,1-.252f*shadow);
}
static void coat(void){
 Pt rows[2][297];
 int nu=188,na=296;
 for(int i=0;i<=nu;i++){
  Pt *row=rows[i&1];float u=(LAST-.0004f)*i/nu+.0002f;
  for(int j=0;j<=na;j++){
   float a=TAU*j/na;
   V l=rest(u,a);Surface q=skin(u,a);
   V pigment=mantle(l,sran(i,j)*.34f);
   row[j]=screen(q.p,plumage(pigment,q.n,l,.12f));
  }
  if(i)mesh(rows[1-(i&1)],row,na);
 }
 int count=157000;
 rep(i,count){
  float u=rr(i,12,.25f,15.967f),a=rr(i,3,-2.34f,1.83f);
  V l=rest(u,a);
  V p=flesh(l);
  Pt projected=screen(p,black);
  float f=H*.5f*projection(p.z);
  if(projected.x<-.104f*f||projected.x>W+.104f*f||projected.y<-.104f*f||projected.y>H+.104f*f)continue;
  Surface q=skin(u,a);
  if(q.n.z<-.267f)continue;
  float face=sm(1.135f,1.253f,l.y)*sm(1.638f,1.519f,l.y);
  float crown=sm(1.539f,1.663f,l.y);
  float nape=sm(-.119f,-.314f,l.x)*sm(.917f,1.261f,l.y);
  float ripple=sinf(l.x*34+l.y*16+T*12)+.35f*sinf(l.z*49-T*16);
  float d=rr(i,9,.017f,.039f)*(1-.391f*face+.301f*nape+.154f*crown);
  float eye=sm(.066f,.168f,len(l.x-.061f,l.y-1.381f));
  d*=.442f+.558f*eye;
  float slope=sm(.762f,1.338f,l.y);
  V flow=dir(head,v(-.34f-.69f*slope,-1.31f+1.32f*slope+.224f*crown,.023f));
  flow=plus(flow,head.y,(l.y-1.39f)*2.4f*face+.044f*ripple+.079f*sran(i,21)-.42f*nape);
  V tangent=unit(plus(flow,q.n,-dot(flow,q.n)));
  float lift=d*(.147f+.294f*ran(i,14)+.411f*(nape+crown)*flurry*(.64f+.27f*ripple));
  float wind=(nape+.73f*crown)*(.6f+.4f*sm(.02f,.66f,l.z));
  lift+=.009f*wind*flurry*sq(ran(i,266))*sat(.57f+.42f*ripple);
  d+=.017f*wind*(.347f+.651f*flurry)*ran(i,833);
  V b=plus(plus(p,tangent,d*.46f),q.n,lift);
  V end=plus(plus(p,tangent,d),q.n,lift*.75f);
  p=plus(p,q.n,-.0005f);
  float fleck=ran(i,6)-.418f;
  V root=mantle(l,fleck);
  V col=plumage(root,unit(plus(q.n,q.t,fleck*.158f)),l,ran(i,8));
  V ca=mul(col,.694f+.214f*ran(i,18));
  V cb=plus(mul(col,.933f+.33f*fleck),white,.137f*ran(i,23)*(.52f+.48f*root.x));
  float width=rr(i,16,.00069f,.00214f)*(1-.427f*face);
  hair(p,b,end,width,.000105f,ca,cb,.809f,2);
  if(face>.12f&&F<52){
   V across=unit(cross(q.n,tangent));
   for(int j=0;j<7;j++){
    float diff=(j-3)*.607f*width;
    float strand=.114f*ran(i,j+130)*key(52,42);
    V barb=mul(across,diff);
    V tip=plus(cb,white,strand-.024f);
    V end2=plus(add(end,barb),tangent,-d*.154f*ran(i,j+311));
    V root=plus(add(p,barb),q.n,.0018f);
    V arc=plus(plus(add(b,barb),q.n,.0008f),across,.002f*sran(i,j+520));
    hair(root,arc,end2,.000215f,.000046f,ca,tip,.658f*key(52,42),3);
   }
  }
 }
}

/* Each plate is a loft. The arched base of the upper plate wraps
   around the cheeks. The lower plate pivots at two gape rosettes. */
static V shellBill(float u,float phi,int jaw){
 float h=powf(max(0,sinf(phi)),.824f),w=copysignf(powf(fabsf(cosf(phi)),.628f),cosf(phi));
 float crest=powf(1-u,.547f)*(1+.206f*u);
 float seam=1.252f-.157f*u*u+.021f*sinf(u*PI);
 float x=.154f+.544f*u;
 float width=.286f*powf(1-u,.833f)*(1-.157f*u)+.0023f;
 width*=.738f+.262f*sm(0,.136f,u);
 float y;
 if(jaw==1){
  x+=(.091f+.014f*sinf(u*TAU))*h*h*(1-u);
  y=seam+.268f*h*crest-.018f*u*u*u;
  width*=1-.062f*h;
 }else{
  x+=.061f*h*(1-u);
  y=seam+.002f-.104f*h*powf(1-u,.579f)-.019f*u*u*u;
  width*=.979f-.051f*h;
 }
 V p=v(x,y,width*w);
 if(jaw<0){
  V joint=v(.163f,1.257f,0);
  p=add(joint,rz(sub(p,joint),-parting));
 }
 return place(head,p);
}
static V horn(float u,float phi,int jaw){
 float h=sinf(phi);
 float line=u+.107f*h-.029f*h*h;
 float erode=.018f*(noise(159*u,phi*28)-.5f)+.005f*sinf(41*u-3*phi);
 float mark=line+erode;
 V cerulean=mix(cl(0x172237),cl(0x536478),sm(.074f,.519f,h)+.125f*sinf(11*phi));
 V orange=mix(cl(0xb72912),cl(0xff6220),.71f+.25f*h+.17f*sinf(4.31f*u));
 V horn=mix(cerulean,orange,sm(.464f,.483f,mark));
 V gold=mix(cl(0xfd8a0f),cl(0xffdb6d),sm(.089f,.569f,h));
 horn=mix(horn,gold,sm(.177f,.118f,mark+.049f*h-.038f*sq(h)));
 horn=mix(horn,cl(0xffc22f),sm(.303f,.222f,mark)*sm(.044f,.091f,h)*sm(.621f,.834f,h));
 float grooves[]={.474f,.596f,.713f};
 for(int i=0;i<3;i++){
  float shift=grooves[i]+.041f*sq(h-.43f)-.045f*h;
  float gap=line-shift;
  horn=mul(horn,1-(i?.281f:.42f)*bell((gap+.011f)/.014f));
  horn=mix(horn,i?cl(0xff9f33):cl(0xffc139),bell(gap/(i?.011f:.022f))*(i?.91f:1));
  horn=plus(horn,cl(0xffeb99),.28f*bell((gap-.016f)/.009f));
 }
 horn=mul(horn,.876f+.149f*noise(83*u,45*phi)+.043f*sinf(195*phi-39*u));
 if(jaw==1){
  float na=len((u-.317f)/.068f,(h-.531f+1.082f*(u-.317f))/.034f);
  horn=mix(horn,cl(0xa2976f),sm(1.79f,1.10f,na)*.52f);
  horn=mix(horn,cl(0x170f14),sm(1.066f,.73f,na));
 }else horn=mul(horn,.929f);
 horn=mix(horn,cl(0xffad46),.445f*bell((h-.085f)/.016f));
 return mix(cl(0x461616),horn,sm(.015f,.068f,h));
}
/* The yellow cere follows the actual intersection of the two skins.
   Bracket the crossing for each meridian rather than tracing an ellipse. */
static V facialPoint(V global){
 V d=sub(global,head.o);
 return v(dot(d,head.x),dot(d,head.y),dot(d,head.z));
}
static float distanceBill(float u,float phi,int jaw){
 V p=facialPoint(shellBill(u,phi,jaw));
 int i=7;
 while(i<15&&profile[i+1].y<p.y)i++;
 Rib q=rib(i+fit(profile[i].y,profile[i+1].y,p.y));
 return sq((p.x-q.x)/q.a)+sq(p.z/q.b);
}
static void billBase(int jaw){
 enum{RIM=256,ROWS=20};
 V points[RIM+1];
 Pt strip[2][ROWS+1];
 for(int j=0;j<=RIM;j++){
  float phi=PI*(j+.01f)/(RIM+.02f);
  float l=0,h=.621f;
  rep(i,14){
   float t=(l+h)*.5f;
   if(distanceBill(t,phi,jaw)<1.054f)l=t;else h=t;
  }
  points[j]=shellBill(h,phi,jaw);
 }
 for(int j=0;j<=RIM;j++){
  float angle=j*PI/RIM;
  V tangent=unit(sub(points[j==RIM?j:j+1],points[j?j-1:j]));
  V in=unit(cross(tangent,head.x)),a=cross(in,tangent);
  float thickness=(jaw>0?.0086f:.0046f)*(.967f+.058f*sinf(23*angle))*(.891f+.271f*sq(sinf(angle)));
  Pt *row=strip[j&1];
  rep(k,ROWS+1){
   float q=k*TAU/ROWS;
   V n=plus(mul(in,sinf(q)),a,cosf(q));
   V p=plus(points[j],n,thickness);
   V c=mix(cl(0xe27706),cl(0xffd154),.5f+.288f*sinf(q)+.226f*noise(j*.34f,k*.17f));
   row[k]=vertex(p,n,c,.236f,.462f);
  }
  if(j)mesh(strip[1-(j&1)],row,ROWS);
 }
}

static void mandibles(void){
 Pt strip[2][429];
 int nx=184+2*(int)(88*key(55,40));
 int ny=144+2*(int)(142*key(55,40));
 for(int jaw=-1;jaw<=1;jaw+=2){
  for(int i=0;i<=nx;i++){
   float u=.99996f*i/nx;
   Pt *row=strip[i&1];
   for(int j=0;j<=ny;j++){
    float phi=PI*(.0003f+.9994f*j/ny);
    V p=shellBill(u,phi,jaw);
    V du=sub(shellBill(min(.99999f,u+.002f),phi,jaw),shellBill(max(0,u-.002f),phi,jaw));
    V dv=sub(shellBill(u,min(PI,phi+.0016f),jaw),shellBill(u,max(0,phi-.0016f),jaw));
    V n=unit(mul(cross(du,dv),jaw));
    V c=horn(u,phi,jaw);
    V lit=shade(c,n,.244f,.33f);
    lit=plus(lit,c,.119f+.096f*u);
    row[j]=screen(p,lit);
   }
   if(i)mesh(strip[1-(i&1)],row,ny);
   Pt p1=row[0],p2=row[ny];p1.c=p2.c=cl(0x331321);
   if(i){Pt q1=strip[1-(i&1)][0],q2=strip[1-(i&1)][ny];q1.c=q2.c=cl(0x57131a);quad(p1,p2,q1,q2);}
  }
 }
 billBase(1);billBase(-1);
 for(int s=-1;s<=1;s+=2){
  Basis b=shift(head,.198f,1.253f,.266f*s);
  Pt rosette[2][81];
  for(int i=0;i<=56;i++){
   float a=.5f*PI*i/56;
   Pt *row=rosette[i&1];
   for(int j=0;j<=80;j++){
    float az=TAU*j/80;
    float radius=sinf(a)*(1+.055f*sinf(5*az+2*a)+.029f*cosf(8*az-a));
    float roll=sin(3*az-.77f)*sq(sinf(2*a));
    float wrinkle=sin(11*a+roll*1.8f);
    float x=radius*cosf(az),y=radius*sinf(az);
    float z=cosf(a)+.097f*wrinkle-.099f*roll;
    V p=pos(b,.073f*x+.037f*y*y,.04f*y+.009f*x,s*(.043f*z-.037f*sm(1.31f,1.56f,a)));
    V n=unit(dir(b,v(.721f*x,1.36f*y+.156f*wrinkle,s*z)));
    V c=mix(cl(0xc94b09),cl(0xffc01d),sat(.96f-.473f*radius+.18f*wrinkle+.163f*y));
    row[j]=vertex(p,n,c,.203f,.37f);
   }
   if(i)mesh(rosette[1-(i&1)],row,80);
  }
 }
 if(parting>.008f){
  V tongue=pos(head,.365f,1.249f,0);
  Basis mid=turn(head,-.156f-parting*.61f,0,0);mid.o=tongue;
  ellipsoid(mid,.162f,.023f,.131f,cl(0xba3a39),.11f,20);
 }
}
/* A curved wing carrying the long primaries, shorter secondaries,
   and shingled contour feathers around the shoulder. */
static Basis wing;
static Surface mantleShell(float x,float u,float z){
 float a=x/(x>0?.469f:.732f);
 float cap=sqrtf(sat(1-a*a));
 float width=.253f*cap*(1-.493f*sm(.01f,-.727f,x));
 float mid=-.026f*bell((x+.22f)/.27f)+.027f*pow4(sat(-x/.73f));
 float b=sqrtf(sat(1-u*u));
 V p=pos(wing,x,mid+u*width,-.024f+.202f*cap*b+z);
 V n=unit(dir(wing,v(.453f*a,sat(.91f-.21f*x)*u,.15f+.85f*b*cap)));
 return (Surface){p,n,wing.x,wing.y};
}
static V slate(V n,float u,float x,float lev){
 float highlight=pow4(sat(dot(n,unit(v(-.33f,.54f,.811f)))));
 float top=sat(.681f*x+.456f+.237f*u);
 V feather=mix(cl(0x0c0d19),cl(0x222a39),top);
 feather=plus(feather,cl(0x354966),(.176f+.412f*top)*highlight);
 feather=plus(feather,cl(0xffc283),.591f*pow8(sat(dot(n,lens.rim)+.213f)));
 return mul(feather,lev);
}
typedef struct {float start,stop,u,v,width,level,seed;} Remex;
static V quill(Remex f,float t,float a,V *normal){
 float x=lerp(f.start,f.stop,t);
 float width=sm(.01f,.38f,t)*sqrtf(sat(1-sq(sat((t-.647f)/.353f))));
 float u=lerp(f.u,f.v,t)+sinf(PI*t)*(.019f+.038f*cosf(f.seed*31))+a*f.width*width;
 float curve=(.0057f*(1-a*a)+.0012f*(1-fabsf(a)));
 float depth=(-.012f+.019f*sm(.057f,.653f,t)+curve+.004f*f.level)*sm(1.04f,.78f,fabsf(u))*sm(-.764f,-.541f,x);
 Surface q=mantleShell(x,u,depth);
 *normal=unit(plus(q.n,wing.y,.159f*a));
 return q.p;
}
static void feather(Remex f){
 Pt strip[2][11];
 V normal;
 for(int j=0;j<=23;j++){
  float t=j/23.f;
  Pt *row=strip[j&1]; 
  for(int k=0;k<=10;k++){
   float a=k*.2f-1;
   V p=quill(f,t,a,&normal);
   float amount=(.827f+.188f*f.seed)*(.872f+.176f*t);
   V pigment=slate(normal,f.u,lerp(f.start,f.stop,t),amount);
   pigment=mul(pigment,.82f+.24f*sm(.17f,.69f,t)+.058f*noise(t*11,f.seed*54));
   pigment=plus(pigment,cl(0x536176),.105f*sm(.836f,.974f,t)*(.421f+.579f*f.seed));
   row[k]=screen(p,pigment);
  }
  if(j)mesh(strip[1-(j&1)],row,10);
 }
 for(int j=0;j<19;j++){
  float t=.287f+j*.035f;
  V q=quill(f,t,0,&normal);
  V c=slate(normal,f.u,lerp(f.start,f.stop,t),1.12f);
  q=plus(q,wing.z,.00065f);
  for(int side=-1;side<=1;side+=2){
   V b=plus(quill(f,t+.012f,side*.49f,&normal),wing.z,.0011f);
   V end=plus(quill(f,t+.061f,side*.916f,&normal),wing.z,.0004f);
   hair(q,b,end,.00063f,.00019f,c,mul(c,.79f),.72f,2);
  }
  V end=plus(quill(f,t+.037f,0,&normal),wing.z,.00067f);
  thread(q,end,.0009f,.00065f,mul(c,.79f),mul(c,.75f),.77f);
 }
}
static void flight(void){
 Basis tail=turn(shift(base,-.632f,.319f,0),.181f,0,0);
 ellipsoid(tail,.368f,.071f,.148f,cl(0x141828),.032f,32);
 for(int j=0;j<12;j++){
  float z=.147f-.027f*j;
  V a=pos(tail,.17f,.043f,z),b=pos(tail,-.204f,.09f,z);
  V c=pos(tail,-.389f+.044f*ran(j,113),.006f+.009f*j,z);
  vane(a,b,c,tail.z,tail.y,.029f,.142f,cl(0x0f131c),cl(0x202234),.07f,cl(0x343445),13,1);
 }
 wing=turn(shift(base,-.335f,.647f,.259f),.637f+.024f*breath,.012f*sinf(T*7),0);
 Pt rows[2][121];
 for(int i=0;i<=110;i++){
  float x=lerp(-.732f,.469f,i/110.f);Pt *row=rows[i&1];
  for(int j=0;j<=120;j++){
   float u=j/60.f-1;
   Surface q=mantleShell(x,u,0);
   row[j]=screen(q.p,slate(q.n,u,x,.83f));
  }
  if(i)mesh(rows[1-(i&1)],row,120);
 }
 for(int i=0;i<=5;i++){
  int m=i?10+i:10;
  for(int j=0;j<m;j++){
   float u=(j+.534f+.238f*sran(i,j))*2.f/m-1;
   float r=ran(i+13,j);
   float x0=i?.013f+.076f*i:.089f;
   float x1=i?-.436f+.139f*i:-.674f+.049f*u;
   x0-=.059f*sq(u);
   x1+=.088f*u+.062f*sq(u)+.06f*sran(i*29+17,j);
   if(i>2)x1-=.092f*u*u;
   float shift=.081f*sran(i*5,j)-.057f;
   feather((Remex){x0,max(-.723f,x1),u*.946f,u+shift,1.496f/m,i*.15f,r});
  }
 }
 /* Softer scapulars bridge the contour feathers and mantle. */
 rep(i,15300){
  float x=rr(i,24,.089f,.466f),u=rr(i,25,-.984f,.998f);
  float l=rr(i,28,.022f,.073f)*sm(.471f,.34f,x);
  Surface q=mantleShell(x,u,.002f);
  Surface b=mantleShell(x-l*.51f,u-.021f,.016f);
  Surface e=mantleShell(x-l,u+.046f*sran(i,22),.012f);
  V col=slate(q.n,u,x,.836f+.313f*ran(i,31));
  hair(q.p,b.p,e.p,.00223f,.00028f,col,plus(col,cl(0x485678),.272f*ran(i,734)),.76f*sm(.111f,.243f,x),2);
 }
}
static V footcolour(float u,float j){
 float wrinkle=cosf(72*u+1.3f*sinf(j)+.62f*sinf(17*j));
 V colour=mix(cl(0xb5350d),cl(0xf98823),sm(.044f,.291f,u)*sm(1.38f,.67f,u));
 return mul(colour,.869f+.084f*wrinkle+.189f*noise(u*41,j*11));
}
static void slippers(void){
 for(int j=-1;j<=1;j+=2){
  float s=j*.141f;
  float x=j==1?-.271f:-.071f;
  V joint=v(x,.052f,s);
  V top=v(x+.012f,.353f,s*.826f);
  V knee=add(joint,v(-.038f,.012f,0));
  Pt rows[2][37];
  for(int i=0;i<=62;i++){
   float u=i/62.f;
   Pt *row=rows[i&1];
   V c=bez(top,knee,joint,u);
   V tangent=unit(sub(mix(knee,joint,u),mix(top,knee,u)));
   V w=unit(cross(tangent,Zaxis));
   float r=.032f+.011f*sm(.73f,.16f,u)+.006f*sm(.74f,.95f,u)+.0012f*sinf(72*u);
   for(int k=0;k<=36;k++){
    float q=k*TAU/36;
    V n=plus(mul(w,cosf(q)),Zaxis,sinf(q));
    V col=footcolour(u,q);
    col=mul(col,.395f+.604f*sm(.161f,.533f,u));
    float cuff=sm(.362f,.175f,u+.021f*noise(12*q,2*u));
    col=mix(col,cl(0x787171),cuff);
    row[k]=vertex(plus(c,n,r),n,col,.079f,.13f);
   }
   if(i)mesh(rows[1-(i&1)],row,36);
  }
  ellipsoid(at(joint),.042f,.037f,.036f,cl(0xe35914),.097f,14);
  /* Short barred down falls across the top edge of each tarsus. */
  rep(k,950){
   float a=TAU*ran(j*123+k,12);
   float u=rr(k,1,.169f,.352f);
   V n=v(cosf(a),.034f,sinf(a));
   V root=plus(bez(top,knee,joint,u),n,.042f);
   V b=plus(plus(root,n,.0081f),Yaxis,-.017f);
   V tip=plus(plus(root,n,.0052f),Yaxis,-rr(k,16,.011f,.036f));
   V col=mul(cl(0x8b8682),rr(k,19,.72f,.967f));
   hair(root,b,tip,.00176f,.00031f,col,mul(col,.821f),.884f,3);
  }
  V web[3];
  for(int i=-1;i<=1;i++){
   V a=v(x+.332f-.061f*abs(i),.003f,s+i*.125f+j*.072f);
   V b=mix(joint,a,.536f);b.y=.017f;
   tube(joint,b,a,.024f,.012f,cl(0xff931b),cl(0xf84a09),.178f,12,12);
   for(int k=0;k<16;k++){
    float u=.125f+.052f*k; V p=bez(joint,b,a,u);
    p.y+=.022f-.012f*u;
    V l=plus(p,Zaxis,-.008f),r=plus(p,Zaxis,.008f);
    hair(l,plus(p,Yaxis,.003f),r,.0017f,.00093f,cl(0x952808),cl(0xffba5a),.787f,3);
   }
   tube(a,add(a,v(.015f,.012f,0)),add(a,v(.032f,-.011f,0)),.011f,.001f,cl(0x5c3522),cl(0x261a19),.13f,9,7);
   web[i+1]=mix(joint,a,.912f);web[i+1].y=.006f;
  }
  rep(k,2){
   V mid=plus(mix(web[k],web[k+1],.5f),Xaxis,-.051f);
   Pt base=screen(joint,cl(0xeb570e)),tip=screen(mid,cl(0xb2390c));
   tri(base,screen(web[k],cl(0xf96516)),tip);
   tri(base,screen(web[k+1],cl(0xfd8b24)),tip);
  }
 }
}
static void bird(void){
 if(frame>37){slippers();flight();}
 coat();mandibles();
}
