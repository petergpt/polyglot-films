// A second draw pass keeps the distant, haze-coloured objects out of
// the close-up shadow map. The promenade depth stops the sea at the wall.
static void distant(Sculpture *sc,Lens cam,Buffer buf){
    Shaded *sv=sc->projected;
    F(i,sc->count){Vertex a=sc->nodes[i];sv[i]=(Shaded){project(cam,a.p),a.col};}
    F(i,sc->nfaces){
        Face k=sc->indices[i];drawFace(buf,sv[k.a],sv[k.b],sv[k.c]);
    }

}
static void lighthouse(Sculpture *sc,float t){
    V p=v(-2.05f-travel(t),coastHeight(-2.05f,0)-.089f,-36.27f);
    V stone=rgb(0xf6ddba),shade=rgb(0x927f81),coral=rgb(0xcf5136),iron=rgb(0x4c4b5b);
    float levels[]={-.41f,.082f,.122f,1.25f,1.268f,1.888f,1.895f,2.462f,2.51f,2.583f,2.62f};
    float radii[]={.516f,.501f,.428f,.339f,.341f,.296f,.295f,.246f,.284f,.333f,.333f};
    Grid g=[sc patch:10 by:20];
    F(i,11)F(j,21){
        float k=TAU*j/20;
        V c=mix(shade,stone,step(-.55f,.765f,C(k)));
        if(i==4||i==5)c=mix(rgb(0x794657),coral,step(-.45f,.65f,C(k)));
        put(sc,g,i,j,p+v(C(k)*radii[i],levels[i],S(k)*radii[i]),c,Unlit);
    }[sc finish:g closed:YES];
    V top=p+Y*2.68f;
    rod(sc,top-Y*.06f,top,.42f,iron,Unlit,20);
    rod(sc,top,top+Y*.403f,.213f,rgb(0xffe08b),Unlit,16);
    F(i,8){
        V d=v(C(TAU*i/8),0,S(TAU*i/8));
        wire(sc,top+d*.215f,top+d*.215f+Y*.425f,.021f,iron,Unlit,5);
        wire(sc,top+d*.392f,top+d*.392f+Y*.18f,.018f,iron,Unlit,5);
    }
    torus(sc,top+Y*.177f,Y,.391f,.021f,iron,Unlit,24,6);
    egg(sc,top+Y*.445f,(V){.282,.158,.282},coral,Unlit,12);
    rod(sc,top+Y*.591f,top+Y*.747f,.034f,iron,Unlit,7);
    F(i,3){
        V w=p+v(.025,.496+i*.82,.416-.068*i);
        box(sc,w,X*.051f,Y*.132f,Z*.05f,iron,Unlit);
    }
    V lodge=p-X*.771f;
    box(sc,lodge,X*.527f,Y*.416f,Z*.271f,rgb(0xdbb895),Unlit);
    box(sc,lodge+Y*.433f,X*.571f,Y*.073f,Z*.328f,coral,Unlit);
    F(i,5){
        V tree=p+v(.557f+.158f*i,.06f,.089f);
        egg(sc,tree,v(.134,.348f+.439f*h(54+i),.135),rgb(0x4d6059),Unlit,9);
    }
}
static void boat(Sculpture *sc,float t,V p,float size,int seed){
    V hull=rgb(0x875955),sail=rgb(0xffe8bc),mast=rgb(0x665464);
    float bob=.059f*S(t*3+seed);
    p.x+=t*.216f-travel(t);p.y+=bob;
    V up=unit(Y+(bob*.727f)*X);
    V base=p+Y*(.151f*size);
    egg(sc,p,v(.969*size,.191*size,.28*size),hull,Unlit,9);
    rod(sc,p,base+up*(2.31f*size),.017f*size,mast,Unlit,6);
    for(int e=-1;e<=1;e+=2){
        Grid g=[sc patch:10 by:4];
        F(i,11)F(j,5){
            float u=i/10.f,q=j/4.f,len=e>0?.955f:.664f;
            V point=base+size*(up*(.049f+u*(e>0?2.147f:1.774f)+.041f*q)+X*(e*(.048f+(1-u)*len*q))+Z*(.17f*S(PI*q)*(1-u)));
            V c=mix(sail,e>0?rgb(0xe1ab73):rgb(0xe4cbaf),.38f*q);
            put(sc,g,i,j,point,c,Unlit);
        }[sc finish:g closed:NO];
    }
    curve(sc,base+up*(2.27f*size),base+up*(2.33f*size)-X*.171f,base+up*(2.17f*size)-X*.231f,base+up*(2.24f*size)-X*.335f,.057f*size,.011f*size,rgb(0xbd493e),Unlit,6,5);
    F(i,10){
        V rp=p+v(.169*S(i+t),-bob+.021,-.02+.131*i);
        wire(sc,rp-X*(.059f+.189f*h(i+8)),rp+X*(.063f+.216f*h(i+76)),.018f,mix(rgb(0xffd790),rgb(0x79baba),h(100+i)),Unlit,4);
    }
}
static void birds(Sculpture *sc,float t){
    F(i,9){
        float k=h(i*477+1);
        V p=v(-31.77+4.03*i+1.65*t-travel(t),6.1+k*3.72+.41*S(1.28*t+i),-19.61-11.95*k);
        if(i>=5)p=v(43.1+2.59*i-.62*t-travel(t),7.7+4.7*k,-39.8);
        float scale=.321f+.193f*h(i+61),beat=S(4.9f*t+i*1.63f)*.34f;
        for(int e=-1;e<=1;e+=2){
            V wing=scale*(X*(float)e+Y*(.22f+beat));
            curve(sc,p,p+wing*.51f+Y*.133f,p+wing*.64f+Y*.092f,p+wing,.037f,.002f,rgb(0x685965),Unlit,8,5);
        }
    }
}
static void harbour(Buffer buf,Lens cam,float t,Sculpture *sc){
    [sc clear];lighthouse(sc,t);birds(sc,t);
    boat(sc,t,v(-12.65,tide,-17.3),.613f,41);
    boat(sc,t,v(35.8,tide,-31.4),.772f,16);
    boat(sc,t,v(41.6,tide,-28.1),.537f,22);
    distant(sc,cam,buf);
}
