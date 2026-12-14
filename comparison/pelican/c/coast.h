// World-space matte, sea, and promenade. The painterly details are attached
// to the road, sea surface or celestial sphere rather than the screen.
static inline f grain2(int x,int y){
    return (hash32((uint32_t)x*0x2c1b3c6du+(uint32_t)y*0x297a2d39u)>>8)*0x1p-24f;
}
static inline f field(f x,f y){
    int i=(int)floorf(x),j=(int)floorf(y);
    f v=x-i,w=y-j;v*=v*(3-2*v);w*=w*(3-2*w);
    f a=grain2(i,j),b=grain2(i+1,j),c=grain2(i,j+1),d=grain2(i+1,j+1);
    return (a+(b-a)*v)*(1-w)+(c+(d-c)*v)*w;
}
static inline f invbell(f a){return 1/(1+a*a);}
static inline f hist(P p){return dot(p,V(.242,.655,.103));}
static P firmament(P raydir){
    f k=-1/raydir.z,u=raydir.x*k,v=raydir.y*k;
    f ax=(u+.313f)*.92f,ay=v-.099f;
    f sunr=sqrtf(ax*ax+ay*ay);
    f tau=.025f/(sunr+.025f);
    f warm=1/(1+13.f*(ax*ax+ay*ay));
    f h=sat(v*3.8f);
    P c=ramp(0xffdbab,0x468da5,smooth(-.017f,.327f,v));
    c=tint(c,rgb(0x79bec1),bump(v,.09f,.213f,.229f,.348f)*.458f);
    c=tint(c,rgb(0xffba86),warm*.716f);
    // Long banks of lit cumulus with small high, dissolving edges.
    f x=u*4.1f+.011f*sec,y=v*17.f;
    f layer=field(x+2.3f,y+23.f)*.65f+field(x*2.71f,y*1.97f)*.24f+
            field(7.79f*x,4.91f*y+2.1f)*.082f+field(15.14f*x,8.31f*y)*.028f;
    layer+=.16f*bump(v,.012f,.031f,.053f,.119f);
    f puff=smooth(.56f,.62f,layer);
    P cloud=ramp(0xffdeb3,0xe09380,smooth(.59f,.81f,layer));
    cloud=tint(cloud,rgb(0xc9857f),h*.31f);
    c=tint(c,cloud,puff*.69f);
    c=tint(c,rgb(0xffe5b5),.24f*smooth(.48f,.62f,layer));
    // Hazy hills. Each profile is fixed at its own distant plane.
    f hillx=u+travel*.0023f;
    f hill=.016f+.010f*field(51*hillx,21)+.024f*field(8.65f*hillx+.52f,2)+.007f*field(99*hillx,1);
    hill*=1.f+.9f*smooth(.12f,.46f,fabsf(hillx+.17f));
    f valley=smooth(.05f,.19f,fabsf(hillx+.236f));
    c=tint(c,ramp(0xa99193,0xe59b7a,warm),smooth(hill+.003f,hill-.002f,v)*(.42f+.33f*valley));
    f hu=u+(travel+camera.x)/142.f;
    f nearhill=(.026f+.016f*field(hu*36.f,13)+.052f*field(hu*12,9)+.006f*field(hu*109,0));
    nearhill*=smooth(.076f,.379f,fabsf(hu+.142f));
    c=tint(c,ramp(0x657f8e,0xf9b387,warm),.69f*smooth(nearhill+.0015f,nearhill-.0015f,v));
    c=tint(c,rgb(0xffd398),sat(.30f*warm+1.3f*tau));
    c+=V(37,38,17)*sq(warm)+V(104,91,49)*tau;
    c=tint(c,rgb(0xfffdeb),smooth(.0245f,.0226f,sunr));
    return c;
}
static P ocean(P d){
    f depth=mn(1.e4f,-(camera.y+.32f)/d.y);
    f x=travel+camera.x+d.x*depth,z=camera.z+d.z*depth;
    f distance=sat(-d.y*6);
    f fog=smooth(.006f,0,-d.y);
    f u=-d.x/d.z,v=d.y/d.z;
    f azimuth=u+.313f;
    f hot=invbell(azimuth*9.5f);
    // Perspective band-limiting on far ripples.
    f dx=mx(1,depth*.05f),du=(x+.19f*sec),dv=(z-.496f*sec);
    f low=field(du*.64f,dv*2.45f);
    f mid=field(du*1.39f+13.f,dv*6.72f+.53f*low+.097f*sec);
    f micro=field(du*3.306f,dv*10.91f+low+.18f*sec);
    f w=(.515f*low+.318f*mid+.167f*micro)-.50f;
    f amt=mn(1.f,2.f/dx+.087f);
    P c=ramp(0x79afb6,0x188da0,smooth(0,.074f,v));
    c=tint(c,rgb(0x136a7d),distance*.7f);
    c+=V(75,106,92)*w*amt;
    f glaze=smooth(.075f,.194f,w)*amt;
    c+=V(88,83,62)*glaze;
    c+=V(17,49,38)*field(x*.281f,z*.253f+.11f*sec)*distance;
    f sheen=hot*(.51f+.4f*sat(1.f-5.f*v));
    c=tint(c,rgb(0xffb868),sheen*(.87f+.44f*w));
    f shiver=smooth(.067f,.179f,w+.045f*hot)*amt;
    c+=V(188,162,122)*shiver*sq(sat(hot+.036f));
    c+=V(75,54,27)*hot*sq(hot);
    c=tint(c,rgb(0xffd6a6),(.06f+.50f*hot)*fog);
    return c;
}
// The coastline is built in global coordinates. Shallow atmospheric values
// separate these distant little boats and villas from the rider.
static void lateen(f x,f z,f r,int seed){
    P o=V(x,-.13+.05*sinf(sec*2.3f+seed),z);
    f sway=.076f*sinf(sec*1.3f+seed);
    P mast=unit(Y+X*sway);
    P haze=ramp(0xffd9af,0x96a2aa,.29);
    P hull=ramp(0x305369,0x667e85,rng(seed));
    P s1=tint(haze,rgb(0xfff4de),.6f);
    P s2=seed%3==0?rgb(0xd9724a):rgb(0xffd8a4);
    P A=o-.47f*r*X,B=o+.54f*r*X,J=o+mast*r*1.82f;
    ell(o,.59f*r*X,.097f*r*Y,.147f*r*Z,hull,UNLIT,12);
    cone(o,J,.012f*r,.006f*r,hull,UNLIT,5,0);
    loop(j,2){
        P a=j?A:B,b=j?J:J-.31f*r*mast;
        P c=o+(j?-.057f:.063f)*r*X+.141f*r*Y;
        int start=nv;
        loop(i,9)loop(k,5){
            f u=k*.25f,v=i*.125f;
            P p=tint(tint(a+Y*.223f*r,c,u),b,v)+.085f*Z*sinf(PI*u)*r*(1-v);
            vertex(p,Z,tint(j?s1:s2,haze,.27f*u),UNLIT);
        }sheet(start,5,9,0);
    }
    loop(i,6){
        P p=o+V(.5*noise(i+seed)*r,-.237,-.40+.32*i*r);
        cone(p,p+V(.27*r,0,0),.015f*r,.005f*r,s1,UNLIT,4,0);
    }
}
static void cypress(P p,f h,int k){
    P col=ramp(0x305969,0x688d89,rng(k)*.68f);
    egg(p+Y*.49f*h,V(.126, .54,.125)*h,col,UNLIT,9);
    cone(p+.86f*h*Y,p+1.124f*h*Y,.081f*h,.014f*h,col,UNLIT,7,0);
}
static void villa(P o,f w,f h,int k){
    P wall=ramp(0xe79763,0xffebbd,rng(k*17+29)),roof=ramp(0xa25541,0xd66c4d,rng(k*81+37));
    P light=tint(wall,rgb(0xffebb8),.64);
    P shadow=tint(wall,rgb(0x4a6480),.49);
    P p=o+h*Y;
    box(o+Y*h*.5f,w*X,Y*h*.5f,Z*(w*.73f),shadow,UNLIT);
    box(o+Y*h*.5f-X*w*.41f,w*X*.61f,Y*h*.5f,Z*(w*.74f),light,UNLIT);
    int start=nv;
    for(int s=-1;s<=1;s+=2){
        vertex(p-X*w*1.124f+Z*(w*.851f*s),Z,roof,UNLIT);
        vertex(p+X*w*1.124f+Z*(w*.851f*s),Z,roof,UNLIT);
    }
    vertex(p+.54f*w*Y,Z,tint(roof,wall,.22f),UNLIT);
    tri(start,start+2,start+4);tri(start+2,start+3,start+4);
    tri(start+3,start+1,start+4);tri(start+1,start,start+4);
    loop(j,2)loop(i,3){
        P q=o+Y*(h*(.29f+j*.42f))+X*(w*.56f*(i-1))+Z*(w*.75f);
        box(q,w*.088f*X,Y*.105f*h,Z*.011f,rgb(0x596671),UNLIT);
    }
}
static f elevation(f x,f scale){return .278f+scale*(5.4f*field(x*.054f,79)+.88f*field(x*.462f,22));}
static void town(f ox,f oz,f extent,int slope,int seed){
    int n=40;
    int start=nv;
    for(int i=0;i<=n;i++){
        f u=i/(f)n,x=ox+u*extent*slope,h=elevation(x,smooth(0,.63f,u));
        P base=V(x,-0.35,oz+2*field(x*.38f,53));
        P k=ramp(0x4b7b84,0x987e6d,rng(seed+i));
        vertex(base,Z,k*.87f,UNLIT);
        vertex(base+Y*h*.76f,Z,tint(k,rgb(0xd6a274),.31f),UNLIT);
        vertex(base+Y*h,Z,tint(k,rgb(0x47756e),.48f),UNLIT);
    }
    sheet(start,3,n+1,0);
    loop(i,134){
        int k=seed+521*i;
        f x=ox+extent*rng(k+44)*slope;
        P o=V(x,-.16f+rng(k+9)*.12f,oz+1.968f+.69f*rng(k+5));
        f w=.155f+rng(k+3)*.56f;
        egg(o,V(1.332f,.52f,1.037f)*w,ramp(0x486672,0x7a9188,rng(k+235)),UNLIT,8);
    }
    loop(i,105){
        int k=seed+75*i;
        f u=.083f+.911f*rng(k+1),x=ox+u*extent*slope,offset=noise(k+4);
        f h=elevation(x,smooth(0,.63f,u));
        P p=V(x,mx(-.272f,h-.685f-.14f*offset),oz-.74f+offset*.59f);
        if(i%3==0)cypress(p,1.59f+rng(k+11)*2.57f,k+33);
        else villa(p,.39f+.52f*rng(k+2),1.07f+1.54f*rng(k+3),k);
    }
}
static void lighthouse(P p){
    P c=rgb(0xffebc1),d=rgb(0xad5c4d),trim=rgb(0x546777);
    egg(p,V(2.46,.62,1.54),rgb(0x526f7a),UNLIT,15);
    loop(i,44){
        f x=noise(i+92);
        P o=p+V(x*2.79,.014f+.25*sq(1-fabsf(x)),1.84*noise(i+83));
        f w=.174f+.297f*rng(i+843);
        P col=ramp(0x445965,0x7f948b,rng(i+71));
        egg(o,V(1.38f,.74f,1.31f)*w,col,UNLIT,8);
    }
    loop(i,26){
        P o=p+V(2.77*noise(i+962),-.208,1.71+16.1*rng(i+322));
        f w=rng(i+612);
        box(o,X*(.22f+.51f*w),Y*.007f,Z*(.026f+.33f*w),ramp(0x77acb2,0xb9d4c6,rng(122+i)),UNLIT);
    }
    cone(p,p+Y*3.06f,.56,.341,c,UNLIT,14,0);
    cone(p+Y*1.98f,p+Y*2.36f,.43,.402,d,UNLIT,14,0);
    rod(p+Y*3.01f,p+Y*3.157f,.506,trim,UNLIT,13);
    rod(p+Y*3.157f,p+Y*3.676f,.295,c,UNLIT,9);
    cone(p+Y*3.67f,p+Y*4.086f,.476,.028,d,UNLIT,12,0);
    loop(i,6){
        P a=p+.313f*V(cosf(i*PI/3),0,sinf(i*PI/3));
        cone(a+Y*3.16f,a+Y*3.69f,.038,.038,trim,UNLIT,4,0);
    }
    villa(p+V(1,.31,.21),.763f,.738f,3);
}
static void shearwater(P o,f span,int k){
    f t=sec*(4.1f+rng(k)*1.72f)+k;
    P slate=ramp(0x567484,0xdaa076,.27f*rng(198+k));
    o.x-=sec*(1.75f+.236f*noise(k));o.y+=.52f*sinf(t*.316f);
    egg(o,span*V(.382f,.084f,.072f),slate,UNLIT,8);
    for(int s=-1;s<=1;s+=2){
        P wing=span*V(.61f*s,.42f+.43f*sinf(t),.18f*s);
        P tip=span*V(1.206f*s,.40f+.752f*sinf(t-.73f),.236f*s);
        pipe3(o,o+wing*.69f,o+wing,o+tip,.089f*span,.009f*span,slate,UNLIT,7,4);
    }
}
static void distant(void){
    model=shift(ID,-travel*X);
    town(-28,-39,39,-1,2169);
    town(44,-44,41,1,6732);
    lighthouse(V(4,-.11,-52));
    shearwater(V(-41.1,11.8,-55),1.01f,28);
    shearwater(V(-43.64,10.9,-56),.79f,15);
    shearwater(V(77.5,14.5,-73),.88f,41);
    shearwater(V(82.2,13.6,-76),.78f,54);
    shearwater(V(80.8,12.0,-77),.69f,29);
    lateen(-10+.22f*sec,-29,1.27f,81);
    lateen(12+.29f*sec,-31,1.95f,59);
    lateen(17-.28f*sec,-42,1.26f,516);
    lateen(30+.39f*sec,-25,1.43f,91);
    lateen(46-.25f*sec,-39,1.02f,37);
    model=ID;
}
static void blur(Pixel *src,Pixel *dst,int width,int height,int along,int radius){
    int step=along?1:width,n=along?width:height,stride=along?width:1,nlines=along?height:width;
    int size=2*radius+1;
    loop(i,nlines){
        Pixel *s=src+i*stride,*d=dst+i*stride;
        int rb=0,g=0;
        for(int j=-radius;j<=radius;j++){
            Pixel p=s[mini(n-1,maxi(0,j))*step];
            rb+=p&0xff00ff;g+=p&0xff00;
        }
        loop(j,n){
            d[j*step]=((rb&65535)/size)|((((g>>8)/size)&255)<<8)|(((rb>>16)/size)<<16);
            Pixel a=s[maxi(0,j-radius)*step],b=s[mini(n-1,j+radius+1)*step];
            rb+=(b&0xff00ff)-(a&0xff00ff);g+=(b&0xff00)-(a&0xff00);
        }
    }
}
static void sky(void){
    loop(y,H)loop(x,W){
        P d=ray(x+.5f,y+.5f);
        image[y*W+x]=pack(d.y>0?firmament(d):d.y<-.15f?V(104,154,166):ocean(d));
    }
    distant();swell();
    paint(1);
    int radius=maxi(1,(int)(.00115f*W));
    Pixel *aux=malloc(W*H*sizeof(Pixel));
    blur(image,aux,W,H,1,radius);blur(aux,image,W,H,0,radius);
    free(aux);
}
static f roadshadow(P p){
    P a=lightcoord(p);int x=(int)a.x,y=(int)a.y,n=atlas.n;
    if(x<16||y<16||x>=n-16||y>=n-16)return 0;
    f h=mx(depth[y*n+x]-a.z,0);
    return shadow(a,3.8f+mn(10.f,5*h),.007f,12);
}
static inline f seam(f t,f r){return smooth(r,0,fabsf(frac(t+.5f)-.5f));}
static inline P travertine(f x,f y,P col){
    f t=field(x*5.1f,y*16.7f)+.43f*field(x*21.4f,y*36.4f);
    return col+(t-.71f)*13.f;
}
static P seawall(P d){
    // Travertine coping, inset glazed turquoise tiles, return and floor.
    f ht=.822f,inner=-1.72f,outer=-2.21f;
    f t=-d.y<1.e-8f?1.e7f:(ht-camera.y)/d.y;
    P top=camera+t*d;
    f az=-d.x/d.z+.313f;
    f glow=invbell(az*6.6f);
    if(top.z<outer)return O;
    if(top.z<inner){
        f x=travel+top.x,y=top.z;
        P c=ramp(0xf4cea0,0xffedbd,glow*.96f+.06f*field(x,y));
        c=travertine(x,y,c);
        c-=V(30,35,31)*seam(x*.683f,.009);
        return c;
    }
    P p=camera+((inner-camera.z)/d.z)*d;
    f x=p.x+travel,y=p.y;
    if(y<-.002f)return O;
    P c;
    if(y>.679f){
        c=ramp(0xd08f69,0xe6a076,smooth(.68f,.806f,y));
        c+=V(52,63,53)*smooth(.791f,.824f,y);
        c-=V(32,28,25)*seam(x*.683f,.009);
    }else if(y>.517f){
        c=ramp(0x1c5668,0x357b81,grain2((int)floorf(x*3.94f),46));
        c+=V(41,48,51)*seam(x*3.94f,.032f);
        c*=.555f+.445f*smooth(.684f,.575f,y);
        c+=V(23,27,31)*bump(y,.527f,.533f,.549f,.559f);
    }else if(y>.474f){
        c=ramp(0xdb9370,0xf6c488,smooth(.49f,.51f,y));
    }else{
        c=ramp(0xae8072,0xcc9c7d,grain2((int)floorf(x*1.17f+.37f),57));
        c-=V(22,17,12)*seam(x*1.17f+.37f,.012f);
        c*=.87f+.13f*smooth(.486f,.356f,y);
        c*=.6f+.4f*smooth(0,.141f,y);
        c-=V(34,26,19)*smooth(.073f,.065f,y);
    }
    return travertine(x,y,c)+glow*V(43,23,16);
}
static P paving(P p,P d){
    f x=p.x+travel,z=p.z;
    f zi=z+.067f,yi=zi/.83f,sector=floorf(yi);
    f xi=(x+.68f*sector)/1.612f;
    f tone=grain2((int)sector,(int)floorf(xi));
    f warmth=invbell((-d.x/d.z+.313f)*7);
    f fleck=field(x*7.143f,z*12.61f)-.5f;
    f grit=field(x*28.3f,z*52.411f);
    P c=ramp(0xb67763,0xd29974,.26f+.51f*tone);
    c=tint(c,rgb(0xfbc37f),.37f*smooth(-1.7f,.7f,z));
    c=travertine(x,z,c);
    c+=13.f*fleck+7*(grit-.50f);
    f seamx=seam(xi,.0058f),seamz=seam(yi,.016f);
    c-=V(49,38,25)*mx(seamx,seamz);
    c+=V(25,23,20)*mx(seam(xi-.006f,.004f),seam(yi-.012f,.012f));
    f sunstripe=.41f+.39f*warmth+.17f*grit+.29f*fleck;
    c+=V(73,70,41)*warmth*sunstripe;
    f wet=field(x*1.34f,z*3.849f)+.156f*fleck;
    c=tint(c,V(252,212,144),smooth(.65f,.86f,wet)*.34f);
    f occl=roadshadow(p);
    f touch=invbell(9.51f*z)*invbell(4.41f*(fabsf(p.x)-1.064f));
    f touchEdge=invbell(21.f*z)*invbell(8.f*(fabsf(p.x)-1.064f));
    c=tint(c,c*V(.44,.529,.641),occl*.83f);
    c*=1-.507f*touch-.307f*touchEdge;
    c*=.84f+.16f*smooth(-1.73f,-1.27f,z);
    return c;
}
static void street(void){
    for(int y=(int)(H*.52f);y<H;y++)loop(x,W){
        P d=ray(x+.5f,y+.5f);
        if(d.y>=0)continue;
        P p=camera-d*(camera.y/d.y),c;
        if(p.z>=-1.72f)c=paving(p,d);
        else{c=seawall(d);if(c.x<.01f)continue;}
        image[y*W+x]=pack(c);
    }
    // Small horizontal exposure on the close masonry. The wheels and
    // rider are composed later, so engraved parts stay optically sharp.
    int y0=(int)(H*.582f),h=H-y0,r=maxi(1,(int)(W*.0019f));
    Pixel *aux=malloc(W*h*sizeof(Pixel));
    blur(image+y0*W,aux,W,h,1,r);
    for(int y=y0;y<H;y++)loop(x,W){
        int idx=y*W+x,src=idx-y0*W;
        P q=unpack(aux[src]);
        P prev=unpack(aux[y==y0?src:src-W]);
        P next=unpack(aux[y==H-1?src:src+W]);
        f blendAmt=bump(y/(f)H,.58f,.627f,.75f,.975f);
        P soft=q+.227f*(prev+next-2*q)*blendAmt;
        image[idx]=pack(tint(unpack(image[idx]),soft,.946f));
    }
    free(aux);
}
