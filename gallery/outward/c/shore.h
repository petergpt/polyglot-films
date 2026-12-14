/* The far sound and its basalt headlands. Angular coordinates drift
   more slowly than the foreground flowers. The last swell travels in
   from camera right, breaking in the entrance of the natural arch. */
static float scenery(void){return .93f+.223f*(lens.zoom-.72f)+.041f*cosf(.56f*T);}
static V sunset(float u,float w,float dist){
 float h=sm(.11f,1.091f,w+.026f*u);
 V c=mix(cl(0xf29b65),cl(0x46799e),h);
 c=mix(c,cl(0x8bafc6),sm(.94f,2.05f,u)*.19f);
 float under=fbm(1.321f*u+.018f*T,w*6.63f+.83f*noise(1.6f*u,w*6.1f));
 float streak=fbm(u*3.74f+T*.093f,23*w+u*1.84f+under);
 float n=.844f*under+.156f*streak;
 V lee=mix(cl(0x914b45),cl(0x545875),sm(.29f,.962f,w));
 V lip=mix(cl(0xffad6d),cl(0xe0bac2),sm(.242f,.938f,w));
 float cloud=sm(.448f,.651f,n);
 float height=sm(.472f,.653f,n-.027f*streak);
 c=mix(c,mix(lip,lee,height),cloud*.734f);
 c=plus(c,cl(0xffb36a),.161f*bell((n-.499f)/.067f)*sm(.121f,.532f,w));
 c=plus(c,cl(0xffbe65),.283f/(1+2.87f*dist));
 c=plus(c,cl(0xffd987),.463f/(1+48*dist));
 c=plus(c,cl(0xffebc4),1.74f*sm(.01214f,.01081f,dist));
 return c;
}
static V ocean(float u,float w){
 float z=.148f-w;
 float x=5.124f*u/(z+.32f),y=11.f/(z+.211f);
 float wave=noise(x+.236f*T+noise(x*2.27f,y*.576f),y-.693f*T);
 float ripple=noise(x*4.307f-T*.79f,y*3.942f+T*1.02f+.912f*wave);
 float brine=noise(x*8.582f+T*.81f,y*7.433f-T*.97f);
 float salt=.487f*wave+.347f*ripple+.166f*brine;
 V c=mix(cl(0x8f8291),cl(0x074255),sm(.002f,.71f,z));
 c=mix(c,cl(0x51a6ab),sm(.318f,.846f,salt)*.667f);
 c=mul(c,.858f+.211f*ripple);
 float sun=bell((u+1.074f+.035f*sinf(21.4f*w+T*.84f))/(.231f+.347f*z));
 c=mix(c,cl(0xd47847),sun*.437f+.16f*sm(.15f,-1.2f,u));
 c=plus(c,cl(0xffac4e),sun*(.032f+.389f*wave+1.49f*sm(.446f,.772f,salt)));
 c=plus(c,cl(0xffedbd),sm(.741f,.877f,salt)*(.46f+sun*.92f));
 c=plus(c,cl(0xffae71),.14f*bell((w-.126f)/.063f));
 return c;
}
static void headland(float center,float width,float foot,float rise,int id){
 float factor=scenery();
 float level=id==0?.64f:id==1?.39f:.19f;
 float sgn=center<0?-1:1;
 rep(i,W){
  float x=((i+.5f-W*.5f)*px)/factor+.15f*lens.view.x+.018f*T;
  float u=(x-center)/width;
  if(fabsf(u)>1.214f)continue;
  float root=noise(4*x,12.72f*id);
  float cap=foot+rise*(.832f+.366f*root+.102f*noise(16*x,id*13)+.044f*noise(66*x,id));
  float f=foot+.011f*noise(x*29,id+.863f)-.009f*wav(14*x);
  float slope=sgn<0?-.08f:-.013f;
  float swell=bell((F-82-4*id)/4.522f);
  int lo=max(0,H*.5f*(1-(cap+.013f)*factor));
  int hi=min(H,H*.5f*(1-(f-.115f)*factor));
  for(int j=lo;j<hi;j++){
   float w=(1-(j+.5f)*px)/factor;
   Pixel *p=film+j*W+i;
   if(w<f-.092f)continue;
   float cliff=fit(f,cap,w);
   float line=x+.061f*w+.012f*noise(x*10,w*12);
   float seam=fbm(line*21.2f,3*w+13*id);
   float shelf=sm(.56f,.596f,seam+.14f*noise(line*87,5*w));
   float cut=1-.173f*cliff+.13f*seam+.042f*noise(x*15,9*w)-fabsf(u+slope*cliff);
   float mask=sm(-.018f,.019f,cut)*sm(cap+.0034f,cap-.0034f,w);
   if(id==3){
    float gap=1-len((x-1.549f+.11f*w)/.173f,(max(0,w+.249f))/.264f);
    mask*=sm(.076f,-.122f,gap+.19f*seam+.05f*noise(x*17,w*19)-.117f);
   }
   float turf=sm(cap-.037f,cap-.014f,w+.014f*seam);
   float rock=.06f+.458f*seam+.243f*shelf+.186f*noise(86*line,3*w);
   float edge=bell((cut-.038f)/.074f);
   float strata=.76f+.27f*noise(13*x,74*w+9*x)+.058f*sinf(273*w+42*x);
   float lit=(x>0?1:.42f)*(.527f*edge+.874f*rock)*strata;
   V stone=mix(cl(0x18233c),cl(0x965939),sat(lit-.177f));
   stone=mul(stone,.61f+.532f*cliff);
   V moss=mix(cl(0x2d3632),cl(0xedaa37),sat(.74f*lit));
   stone=mix(stone,moss,turf);
   V mist=x<-.6f?cl(0xd58460):cl(0x9692b1);
   stone=mix(stone,mist,level);
   if(w>=f)p->col=mix(p->col,stone,mask);
   else p->col=mix(p->col,mul(stone,.91f),mask*sm(f-.112f,f,w)*.74f);
   float breakwater=noise(x*18+T,w*53-T*1.3f);
   float spray=(1+.781f*swell)*bell((w-f+.015f)/(.018f+.017f*breakwater));
   float foam=noise(x*48+T*1.5f,w*94-3*T);
   float blast=bell((x-(center-sgn*width))/.187f)*swell;
   spray+=blast*bell((w-f-.021f)/(.026f+.074f*breakwater));
   p->col=mix(p->col,cl(0xffedc4),sat(spray*(.137f+.75f*foam)*max(mask,.41f*edge))*.827f);
  }
 }
}
static void rookery(void){
 rep(i,17){
  float t=T*rr(i,5,.101f,.172f);
  float x=sran(i,59)*2.4f+t;
  float y=rr(i,3,.236f,.991f)+.083f*sinf(t*5+i);
  if(i==4){x+=1.12f;y+=.192f;}
  float z=rr(i,9,-2.12f,-1.32f);
  float size=rr(i,8,.034f,.113f);
  V p=v(x*1.3f,1.07f+y*1.46f,z);
  float beat=.714f*sinf(8*T+.404f*i)+.026f;
  float bank=.226f*sinf(3.1f*T+.301f*i);
  if(i==1){
   p=v(-1.64f+.982f*(T-3.02f),1.714f+.105f*sinf(3.2f*T),-1.889f);
   size=.132f;beat=.593f*sinf(T*7.726f)+.122f;
  }
  V colour=i%2?cl(0xeed6be):cl(0x54434a);
  for(int sign=-1;sign<=1;sign+=2){
   V elbow=add(p,v(sign*size*.533f,size*(.156f+beat*.434f+sign*bank*.441f),-.017f));
   V tip=add(p,v(sign*size*(1.02f-.134f*sq(beat)),size*(beat+sign*bank),.028f));
   V flex=add(elbow,v(.17f*sign*size,.026f*size,.01f));
   thread(p,elbow,size*.066f,size*.091f,colour,colour,.982f);
   hair(elbow,flex,tip,size*.091f,size*.003f,colour,cl(0x312d44),.988f,6);
  }
  V neck=add(p,v(size*.113f,size*.055f,0));
  thread(plus(p,Xaxis,-.204f*size),neck,size*.047f,size*.114f,cl(0x444253),colour,1);
 }
}
static void shore(void){
 float s=scenery();
 rep(j,H){
  float w=(1-(j+.5f)*px)/s;
  rep(i,W){
   float u=((i+.5f-W*.5f)*px)/s+.15f*lens.view.x+.018f*T;
   float dist=sq(u+1.07f)+sq(w-.462f);
   V c=w>.146f?sunset(u,w,dist):ocean(u,w);
   c=mix(c,cl(0xffbe88),.49f*bell((w-.151f)/.0136f));
   film[j*W+i]=(Pixel){c,-10};
  }
 }
 headland(1.97f,1.268f,.105f,.175f,0);
 headland(-2.212f,1.036f,.047f,.279f,1);
 headland(-1.582f,.148f,-.064f,.289f,2);
 headland(2.04f,1.001f,-.25f,.441f,3);
 headland(-2.251f,.793f,-.377f,.554f,2);
 rookery();
}
static float turf(float x,float z){
 return -.037f+.055f*(noise(3*x,2*z)-.31f)-.109f*z*z+.074f*x*x+.033f*sinf(6*x)*sinf(3.4f*z);
}
static void grass(void){
 Pt rows[2][123];
 rep(k,55){
  float z=-1.46f+.081f*k;
  Pt *row=rows[k&1];
  rep(i,123){
   float x=-3.05f+.05f*i;
   V p=v(x,turf(x,z)-.03f,z);
   V c=mix(cl(0x25322b),cl(0x968335),noise(5*x,z*7));
   row[i]=screen(p,c);
  }
  if(k)mesh(rows[1-(k&1)],row,122);
 }
 rep(i,20000){
  float x=rr(i,11,-2.66f,2.66f),z=rr(i,4,-1.48f,1.83f);
  V a=v(x,turf(x,z)-.056f,z);
  float wave=flurry*.041f*sinf(6*T+4*x+2*z)+.014f*cosf(11*T+x*.7f);
  float height=rr(i,21,.046f,.176f)+.077f*sq(ran(i,8));
  float small=1-.561f*bell(x/.486f)*bell(z/.382f);
  V b=add(a,v(.02f,height*.75f,.02f));
  V c=add(a,v(-.034f+wave+rr(i,3,-.094f,.094f),height*small,.055f));
  V low=mix(cl(0x152227),cl(0x6d612c),ran(i,5));
  V tip=mix(cl(0x446433),cl(0xc16d20),noise(4*x,z*.8f));
  tip=mix(tip,cl(0xecc366),.86f*sq(ran(i,6)));
  float shadow=1-.766f*bell((x-.04f)/.629f)*bell(z/.619f);
  hair(a,b,c,rr(i,12,.0038f,.014f),.0009f,mul(low,shadow),mul(tip,shadow),.941f,3);
 }
}
static void seaThrift(int id,float x,float z,float size){
 float h=rr(id,111,.167f,.469f);
 V root=v(x,turf(x,z)-.019f,z);
 float phase=3.72f*x+z;
 float sway=(flurry*.216f*sinf(T*6.58f+phase)+.073f*sinf(14*T+phase*1.3f));
 V peak=add(root,v(h*(sway-.139f+.273f*sran(id,72)),h*(1-.631f*sq(sway)),.052f));
 V elbow=plus(mix(root,peak,.61f),Xaxis,.052f);
 hair(root,elbow,peak,.005f,.0023f,cl(0x213526),cl(0xdee479),1,9);
 V base=mix(cl(0x931343),cl(0xd95069),ran(id,113));
 V light=mix(cl(0xff7e96),cl(0xffe6d9),ran(id,87));
 if(id%11==0){base=cl(0xf2ab4e);light=cl(0xfff8da);}
 orb(peak,size*.66f,base,.09f,6);
 rep(k,29){
  float u=(k+.33f)/29.f,phi=TAU*fract(k*.61803399f);
  V n=unit(v(sqrtf(u)*cosf(phi),1-u*1.156f,sqrtf(u)*sinf(phi)));
  V a=plus(peak,n,size*.761f);
  float dotlight=sat(.47f+.38f*n.y-.27f*n.x);
  V col=mix(base,light,dotlight*.721f+.36f*ran(id,k+19));
  rep(p,5){
   float angle=p*(TAU/5)+k;
   V d=v(cosf(angle),sinf(angle),-.128f);
   V b=plus(plus(a,d,size*.159f),n,size*.17f);
   thread(a,b,size*.046f,size*.072f,base,col,1);
  }
  disk(plus(a,Zaxis,.0034f),size*.042f,.00042f,cl(0xffdd94),1,false,true);
 }
}
static void garden(void){
 grass();
 rep(i,116){
  float x=rr(i,72,-2.22f,2.21f),z=rr(i,73,-1.29f,1.91f);
  if(fabsf(x)<.57f&&z>-.56f)continue;
  seaThrift(i,x,z,rr(i,55,.025f,.069f));
 }
}
/* Backlit spindrift breaks into beads of light on the gust. */
static void drift(void){
 float light=key(46,68)*(.39f+.611f*flurry);
 rep(i,193){
  float speed=rr(i,68,.314f,.769f);
  float z=rr(i,21,-.83f,.844f);
  float x=rr(i,8,-2.21f,3.81f)-speed*(T-2.508f);
  float y=rr(i,84,-.591f,.642f)+speed*.281f*(T-2.508f);
  y+=.073f*sinf(speed*T*2.55f+6.28f*ran(i,13));
  x+=.067f*cosf(T*4.f+2.4f*y+6.28f*ran(i,14));
  float size=rr(i,45,.0007f,.0041f);
  float gleam=pow4(wav(T*5+6.28f*ran(i,48)));
  float tone=.881f*gleam*light*sm(.121f,.526f,fabsf(x));
  disk(v(x,y,z),size,.0021f,cl(0xffe5aa),tone,true,false);
 }
}
