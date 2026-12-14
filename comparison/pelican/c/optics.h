// Photochemical finish. Bright paint, foam, and the solar disc spread light
// with two diffusion radii. All geometry and surface texture stay native.
static inline P diffuse(Pixel *buf,int w,int h,f x,f y){
    x=mn(w-1.001f,mx(0,x));y=mn(h-1.001f,mx(0,y));
    int ix=maxi(0,(int)x),iy=maxi(0,(int)y);
    Pixel *s=buf+iy*w+ix;
    P a=tint(unpack(s[0]),unpack(s[1]),x-ix);
    P b=tint(unpack(s[w]),unpack(s[w+1]),x-ix);
    return tint(a,b,y-iy);
}
static void finish(void){
    int step=6,w=maxi(2,(W+step-1)/step),h=maxi(2,(H+step-1)/step);
    Pixel *a=calloc(3*w*h,sizeof(Pixel)),*b=a+w*h,*c=b+w*h;
    for(int y=0;y<H;y+=step)for(int x=0;x<W;x+=step){
        P sum=O;int count=0;
        for(int i=y;i<mini(H,y+step);i+=2)for(int j=x;j<mini(W,x+step);j+=2){
            P color=unpack(image[i*W+j]);
            f lum=hist(color),bright=sq(sat((lum-181.f)/70.f));
            sum+=color*bright;count++;
        }
        a[(y/step)*w+x/step]=pack(sum*(1.f/count));
    }
    int small=maxi(1,w*.0051f),wide=maxi(1,w*.0214f);
    blur(a,b,w,h,0,small);blur(b,c,w,h,1,small);
    blur(c,a,w,h,1,wide);blur(a,b,w,h,0,wide);
    blur(b,a,w,h,1,wide);blur(a,b,w,h,0,wide);
    loop(y,H)loop(x,W){
        int idx=y*W+x;
        f sx=(x+.5f)/step-.5f,sy=(y+.5f)/step-.5f;
        P halation=diffuse(c,w,h,sx,sy)*V(.116,.079,.047)+diffuse(b,w,h,sx,sy)*V(.137,.117,.072);
        P color=unpack(image[idx]);
        f dx=((x+.5f)/W-.5f),dy=((y+.5f)/H-.5f);
        f vin=sq(dx*dx*1.61f+dy*dy*1.21f);
        P mapped=(color-125.f)*V(1.082,1.074,1.072)+V(125.5,126.5,128);
        f low=sq(sat(1-hist(color)/118));
        mapped+=V(5.62,10.84,13.21)*low;
        mapped+=halation*(1.031f-color/291.f);
        mapped-=V(21,12,5)*vin+mapped*(.297f*vin);
        f d=noise(idx*41+7523)*.93f;
        Pixel q=pack(mapped+d);
        out[3*idx]=q;out[3*idx+1]=q>>8;out[3*idx+2]=q>>16;
    }
    free(a);
}
