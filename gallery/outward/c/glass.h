/* The cornea is small, but occupies the whole negative for a moment.
   Work in its projected tangent plane to resolve individual iris fibres,
   the wet rim, reflected horizon, two glints, and moving palpebral slit. */
static inline V amber(float d,float angle,float x,float y,float pupil){
 float radial=noise(angle*40.f,d*7)-.5f;
 float wave=angle+.013f*radial+.022f*sinf(d*11+angle*3);
 float crypt=fbm(wave*31,d*8.92f-.657f);
 float spoke=noise(wave*94.f,4.1f*d);
 float shortbar=noise(171*wave,d*29);
 float varia=.137f*noise(angle*17,7*d)+.118f*shortbar;
 float iris=(.37f*spoke+.466f*crypt+varia)*(.95f-.38f*y-.17f*x);
 float ring=.641f+.494f*bell((d-pupil-.067f)/.058f);
 float fibril=pow4(spoke)*(.53f+.47f*cosf(wave*149-1.24f*d));
 V col=plus(mix(cl(0x2f150e),cl(0xc36f25),sat(iris*ring)),cl(0xffad59),fibril*.28f);
 float limbus=sm(.978f,.79f,d);
 col=mix(cl(0x100c0b),col,limbus);
 float blackness=sm(pupil-.014f,pupil+.011f,d+.0083f*radial);
 return mix(cl(0x05060a),col,blackness);
}
static inline V eyeColour(float x,float y,float d,float a,float pupil,float aperture){
 float root=sqrtf(sat(1-sq(d*.934f)));
 V col;
 if(d<pupil-.022f)col=cl(0x05060a);
 else if(d<.997f)col=amber(d,a,x,y,pupil);
 else col=cl(0x0c0a0a);
 float sea=sm(.041f,.18f,y-.185f*d*d+.06f*x);
 float upper=sm(.94f,.633f,d);
 float rim=pow4(1-root);
 float glint=.31f*sea*upper;
 V skylight=mix(cl(0xffb668),cl(0x7ab8dc),sm(.04f,.55f,y+.15f*x));
 float ridge=noise(21*x,23*y)*.062f;
 glint*=.54f+.46f*sm(.123f+ridge,.217f+ridge,y-.134f*d*d);
 col=plus(col,skylight,glint);
 if(F>41){
  float line=y-.105f-.183f*d*d+.048f*x;
  float glitter=noise(x*32+T*.353f,y*149);
  float lobe=bell((x+.418f)/.131f);
  col=plus(col,cl(0xffb55d),(.073f+.151f*glitter)*bell((line+.102f)/.166f)*lobe);
  col=mix(col,cl(0x192035),.412f*sm(.119f,.049f,line)*sm(-.017f,.061f,line)*sm(.048f,.383f,x));
 }
 col=plus(col,cl(0x9fd4ff),rim*.33f);
 float lower=sm(-.55f,-.94f,y)*sm(1,.85f,d);
 col=plus(col,cl(0xfc981f),.27f*lower);
 float fin=bell((y-.213f-.172f*d*d-.019f*sinf(x*5))/.017f);
 col=plus(col,cl(0xffeba5),fin*.286f*upper*sm(.1f,-.58f,x));
 float sx=x+.412f-.107f*look+.031f*sinf(T*5.1f),sy=y-.386f+.074f*look;
 float da=len(sx+.17f*sy,sy*.89f);
 float flash=bell((F-39.2f)/2.84f);
 float catchlight=sm(.155f,.113f,da)+.35f*bell(da/.251f);
 catchlight+=.804f*sm(.069f,.032f,len(sx-.181f,sy+.044f))+.53f*sm(.031f,.014f,len(sx-.275f,sy+.076f));
 catchlight+=flash*1.26f*bell((x-.7f*y+1.18f-.48f*(F-37))/.27f);
 col=plus(col,cl(0xfff2ce),catchlight);
 float dark=sm(1.037f,.959f,d);
 float surface=(.60f+.35f*sm(.009f,.32f,aperture));
 return mul(col,dark*surface);
}
static inline V orbital(float x,float y,float d,float a,float split,float edge){
 float skin=noise(65*x,65*y);
 float t=.52f+.16f*sinf(82*a+2*sinf(7*a)+11*d)+.25f*skin;
 float folds=.42f*noise(a*38,d*42)+.58f*noise(a*91,d*21);
 V ink=cl(0x191820);
 V lid=mix(cl(0x6e2f26),cl(0x30212a),sm(-.18f,.43f,y));
 lid=mul(lid,(.71f+.32f*t+.21f*folds)*(.49f+.56f*sm(.015f,.088f,fabsf(split))));
 lid=plus(lid,cl(0x919cb8),.17f*sm(.09f,.303f,split)*(.5f+folds));
 lid=plus(lid,cl(0xff9650),.17f*bell((fabsf(split)-.048f)/.034f));
 float height=.81f+.22f*sat(1-d*d)-.187f*x;
 float furrow=sin(59*(edge+.018f*noise(27*x,y*17)));
 lid=mul(lid,(.724f+.306f*sm(.97f,.423f,d))*height*(.958f+.059f*furrow));
 lid=plus(lid,cl(0xcfa488),.417f*bell((edge+.045f)/.019f)*(.302f+.698f*skin));
 d+=.012f*sinf(3*a+.2f)+.019f*sinf(5*a)+.004f*cosf(11*a);
 V ring=mix(cl(0x77211a),cl(0xe54319),sat(.43f-.17f*x+.099f*y+.542f*folds));
 ring=mul(ring,.583f+.38f*t+.17f*skin);
 float bevel=bell((d-1.128f-.014f*t)/.077f);
 ring=mul(ring,(.635f+.341f*bevel)*(.849f-.237f*x+.187f*y));
 float light=(.47f+.33f*wav(a*13)+.22f*folds)*(.74f-.52f*x+.21f*y);
 ring=plus(ring,cl(0xffb785),light*bell((d-1.131f-.026f*y-.017f*t)/.022f)*.307f);
 ring=plus(ring,cl(0xff8852),.218f*bevel);
 V band=mix(ink,ring,sm(1.00f,1.064f,d)*sm(1.29f,1.191f,d+.017f*t));
 band=plus(band,cl(0xffd388),bell((d-1.031f)/.018f)*.44f*sat(-y+.41f));
 return mix(lid,band,sm(.92f,1.f,d));
}
static void iris(void){
 Pt p=screen(centerEye,black);
 float r=EYER*projection(centerEye.z)*.5f*H;
 float aspect=.992f-.19f*look-.021f*key(50,60);
 float angle=atan2f(head.x.y,head.x.x);
 float c=cosf(angle),s=sinf(angle);
 float pupil=(PUPIL/EYER)*(1-.04f*pulse(53,6)+.085f*key(61,78)-.097f*key(90,99));
 int x0=max(0,(int)(p.x-r*1.52f-1)),x1=min(W-1,(int)(p.x+r*1.52f+1));
 int y0=max(0,(int)(p.y-r*1.52f-1)),y1=min(H-1,(int)(p.y+r*1.52f+1));
 float aa=max(.008f,.66f/r),solar=key(1,17);
 for(int j=y0;j<=y1;j++)for(int i=x0;i<=x1;i++){
  int k=j*W+i;
  float dx=(i+.5f-p.x)/r,dy=(p.y-.5f-j)/r;
  float x=(c*dx+s*dy)/aspect,y=-s*dx+c*dy;
  float d=len(x,y);
  if(d>1.422f)continue;
  float a=atan2f(y,x),split=y+.098f-.161f*x*x-.045f*x;
  float top=(1-blink)*(1.137f-.609f*x*x);
  float bot=(1-blink)*(.908f-.546f*x*x);
  float open=min(top-split,split+bot);
  float aperture=sm(-aa,aa,open)*sm(1+aa,.955f-aa,d)*(1-sm(.951f,1,blink));
  V col=black;
  if(aperture<1)col=orbital(x,y,d,a,split,open);
  if(aperture>0)col=mix(col,eyeColour(x,y,d,a,pupil,open),aperture);
  float mirror=0;
  if(frame<42){
   float edge=sm(pupil-.005f,pupil*.752f,d);
   float haze=solar*(.031f+.179f*sm(-.225f,.374f,y)+.21f*sm(.38f,.576f,d));
   float flare=bell(len(x+.408f,y-.372f)/.117f);
   float sweep=bell((F-39.2f)/2.84f)*bell((x-.7f*y+1.18f-.48f*(F-37))/.2f);
   mirror=edge*aperture*(1-sat(haze+solar*flare+.74f*sweep));
   mirror=lerp(1,mirror,key(0,5));
  }
  unsigned char *b=rgb+4*k;
  V old=v(b[0]/255.f,b[1]/255.f,b[2]/255.f);
  float cover=sm(1.371f,1.193f,d);
  col=mix(old,col,cover);
  float g=(hashf(k+4335)-.5f)*.018f;
  b[0]=byte(col.x+g); b[1]=byte(col.y+g); b[2]=byte(col.z+g);
  b[3]=byte(1-mirror);
 }
}
