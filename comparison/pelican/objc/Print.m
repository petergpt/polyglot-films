// A restrained print pass. Keep specular fringes optically soft and
// retain the fine barbules by resolving the four shutter samples first.
static void resolve(Buffer hi,int w,int ht){
    F(y,ht)F(x,w){
        int i=y*hi.w*2+x*2;
        Pixel a=hi.pix[i],b=hi.pix[i+1],c=hi.pix[i+hi.w],d=hi.pix[i+hi.w+1];
        float z=MN(MN(a.z,b.z),MN(c.z,d.z));
        V rgb=(unpack(a.pix)+unpack(b.pix)+unpack(c.pix)+unpack(d.pix))*.25f;
        u32 tag=(a.pix|b.pix|c.pix|d.pix)&0x01000000u;
        hi.pix[y*w+x]=(Pixel){z,pack(rgb+.5f)|tag};
    }
}
static inline float depthShade(float a,float b,float z){
    float fore=MX(0,z-MN(a,b)),back=MX(0,MX(a,b)-z);
    float d=fore-MN(back,fore)*.76f;
    return sat((d-.013f)*13.f)*sat((.35f-fore)*4.71f);
}
static inline float occlusion(Pixel *p,int width,int radius){
    float s=0;int d=radius*width;
    s+=depthShade(p[d].z,p[-d].z,p->z);
    s+=depthShade(p[radius].z,p[-radius].z,p->z);
    s+=depthShade(p[d-radius].z,p[radius-d].z,p->z);
    s+=depthShade(p[d+radius].z,p[-radius-d].z,p->z);
    int r=MX(1,radius/3);
    s+=depthShade(p[width*r].z,p[-width*r].z,p->z);
    s+=depthShade(p[r].z,p[-r].z,p->z);
    return s;
}
static inline V softColour(Pixel *p,V c,int w,int r,float softness){
    V total=c*3.f;float weights=3;
    int d=r*w;
    int offs[]={r,-r,d,-d,d+r,d-r,-d+r,-d-r};
    F(i,8){
        u32 near=p[offs[i]].pix;
        float k=(near>>24)?0:i<4?1:.654f;
        weights+=k;total+=unpack(near)*k;
    }
    return mix(c,total/weights,softness);
}
static float *bloom(Buffer buf,int nx,int ny,int pixelScale){
    float *g=calloc(nx*ny,sizeof(float)),*v=calloc(nx*ny,sizeof(float));
    for(int y=0;y<buf.h;y+=2)for(int x=0;x<buf.w;x+=2){
        V c=unpack(buf.pix[y*buf.w+x].pix);
        float l=dot(c,(V){.31f,.56f,.13f});
        g[x/pixelScale+(y/pixelScale)*nx]+=sq(sat((l-186.f)*.01449f))*(4.f/(pixelScale*pixelScale));
    }
    F(j,3){
        F(y,ny)F(x,nx){
            float sum=0;
            for(int i=-4;i<=4;i++)sum+=g[(int)MN(nx-1,MX(0,x+i))+y*nx];
            v[x+y*nx]=sum/9;
        }
        F(y,ny)F(x,nx){
            float sum=0;
            for(int i=-4;i<=4;i++)sum+=v[x+(int)MN(ny-1,MX(0,y+i))*nx];
            g[x+y*nx]=sum/9;
        }
    }
    free(v);return g;
}
static void printFrame(Buffer buf,u8 *pixels){
    int w=buf.w,ht=buf.h;
    int radius=MX(2,roundf(.0037f*w));
    int blur=MX(1,roundf(.00061f*w));
    int scale=MX(2,2*ceilf(w/700.f)),nx=(w+scale-1)/scale,ny=(ht+scale-1)/scale;
    float *glow=bloom(buf,nx,ny,scale);
    F(y,ht)F(x,w){
        Pixel *p=buf.pix+y*w+x;
        V c=unpack(p->pix);
        if((p->pix>>24)!=0){
            if(x>=radius&&x<w-radius&&y>=radius&&y<ht-radius){
                float ao=occlusion(p,w,radius);
                c*=1.f-v(.049f,.045f,.038f)*ao;
            }
        }else if(x>=blur&&x<w-blur&&y>=blur&&y<ht-blur){
            float factor=step(12.4f,19.f,p->z);
            c=softColour(p,c,w,blur,.122f+.781f*factor);
        }
        float sx=(x+.5f)/scale-.5f,sy=(y+.5f)/scale-.5f;
        int gx=MX(0,floorf(sx)),gy=MX(0,floorf(sy));
        int rx=MN(nx-1,gx+1),ry=MN(ny-1,gy+1);
        float halo=lin(lin(glow[gy*nx+gx],glow[gy*nx+rx],sat(sx-gx)),lin(glow[ry*nx+gx],glow[ry*nx+rx],sat(sx-gx)),sat(sy-gy));
        float x0=(x+.5f)/w-.5f,y0=(y+.5f)/ht-.5f;
        float vignette=sq((x0*x0*.97f+y0*y0*.84f)*1.91f);
        V graded=(c-v(112,119,128))*v(1.045,1.051,1.035)+v(114,120,129);
        graded+=v(21,16,8)*halo;
        graded*=1.f-v(.117,.123,.096)*vignette;
        float grain=(h(x+y*w)-.5f)*2.36f;
        F(k,3){
            float val=graded[k];
            if(val>244)val=244+12*(val-244)/(val-234);
            pixels[(y*w+x)*3+k]=(u8)MN(255,MX(0,val+.5f+grain));
        }
    }
    free(glow);
}
