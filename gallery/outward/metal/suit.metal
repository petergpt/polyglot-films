// A pressure sphere under a stepped visor retainer. The outer gasket,
// instrument pods and the neck can all occlude the reflective surface.
inline float bevel(float d,float e,float r){
    float h=max(r-abs(d-e),0.f);
    return max(d,e)+h*h*.25f/r;
}
inline float cylinder(float2 p,float2 size,float r){
    float2 q=p-size+r;
    return min(max(q.x,q.y),0.f)+length(max(q,0.f))-r;
}
inline float aperture(float3 n){
    float2 q=(n.xy-float2(0,.024f))/float2(.866f,.633f);
    float2 k=q*q;
    float a=sqrt(max(.0f,k.x+k.y-.446f*k.x*k.y));
    return max(a,1.31f-n.z);
}
inline float2 close(float2 a,float d,float id){return d<a.x?float2(d,id):a;}
inline float2 helmet(float3 p){
    float r=length(p);
    float3 n=p/max(.0001f,r);
    float a=aperture(n);
    float2 h=float2(r-R,1.f);
    h=close(h,bevel(r-1.062f,(.953f-a)*.53f,.014f),2.f);
    h=close(h,bevel(r-1.084f,(.984f-a)*.53f,.008f),3.f);
    h=close(h,bevel(r-1.091f,(1.014f-a)*.53f,.009f),2.f);
    h=close(h,bevel(r-1.133f,(1.078f-a)*.53f,.039f),4.f);
    h=close(h,bevel(r-1.153f,(1.184f-a)*.53f,.027f),5.f);
    // Independent pivot, cap and reinforced bail on either temple.
    float3 ear=float3(abs(p.x),p.yz)-float3(1.079f,.084f,.052f);
    float hub=length(ear.yz);
    h=close(h,cylinder(float2(hub,abs(ear.x)),float2(.347f,.103f),.037f),6.f);
    h=close(h,cylinder(float2(hub,abs(ear.x-.093f)),float2(.319f,.069f),.031f),7.f);
    h=close(h,cylinder(float2(hub,abs(ear.x-.128f)),float2(.239f,.054f),.016f),8.f);
    h=close(h,cylinder(float2(hub,abs(ear.x-.158f)),float2(.177f,.047f),.021f),9.f);
    h=close(h,cylinder(float2(hub,abs(ear.x-.198f)),float2(.092f,.027f),.008f),10.f);
    float3 arm=float3(abs(p.x),p.yz)-float3(1.023f,.365f,-.059f);
    arm.yz=turn(arm.yz,.36f);
    h=close(h,box(arm,float3(.082f,.367f,.111f),.041f),11.f);
    // Temple lamp in a shallow cast cowling.
    float3 lamp=rotY(rotZ(float3(abs(p.x),p.yz)-float3(.863f,.635f,.347f),.527f),-.446f);
    h=close(h,box(lamp,float3(.207f,.119f,.253f),.049f),12.f);
    h=close(h,box(lamp-float3(0,0,.239f),float3(.181f,.091f,.034f),.024f),13.f);
    return h;
}
inline float3 elbow(float3 p){
    float3 v=(float3(abs(p.x),p.yz)-float3(1.391f,-1.652f,-.173f));
    v.xy=turn(v.xy,-.371f);
    return v;
}
inline float inflation(float3 q){
    float u=atan2(q.x,q.z);
    float y=q.y;
    float f=cos(7.f*u+6.31f*y+1.31f*sin(3.f*u+23.f*y));
    float t=sin(13.f*u-7.f*y+1.39f*cos(11.f*u-13.f*y));
    float swell=.0077f*f+.0031f*t;
    swell+=.0041f*pow4(cos(13.f*y+1.31f*f+.47f*t));
    swell-=.011f*bell(.57f-y+.051f*f,0.f,.037f);
    swell+=.012f*stripe(y,.337f,.101f,.034f);
    swell+=.0087f*stripe(y,.494f,.019f,.02f);
    return swell;
}
inline float3 conduit(float3 p){
    float3 v=p-float3(-.986f,-1.391f,.379f);
    return rotX(rotY(v,.997f),-.381f);
}
inline float2 torso(float3 p){
    float2 s=float2(BIG,0);
    // Textile air bladder and deltoids, viewed over a rigid collar.
    float3 v=(p-float3(0,-1.976f,-.143f))/float3(1.558f,1.151f,.948f);
    s=close(s,(length(v)-1.f)*.931f,24.f);
    float3 shoulder=elbow(p);
    v=shoulder/float3(.711f,.819f,.704f);
    float joint=(length(v)-1.f)*.686f;
    if(joint<.19f)joint-=inflation(shoulder);
    s=close(s,joint,25.f);
    float3 strap=p-float3(.943f,-1.763f,.149f);
    strap.xy=turn(strap.xy,-.229f);
    float web=length(strap.yz)-.833f;
    s=close(s,cylinder(float2(abs(strap.x),abs(web)),float2(.149f,.053f),.027f),31.f);
    float3 hose=conduit(p);
    float radius=length(hose.xy);
    float rib=cos(79.f*atan2(hose.x,hose.y));
    float tube=length(float2(radius-.523f,hose.z))-.09f;
    if(tube<.084f)tube+=.0081f*rib;
    s=close(s,tube,32.f);
    float3 connector=hose-float3(.43f,-.097f,.0f);
    connector.xy=turn(connector.xy,-.181f);
    s=close(s,cylinder(float2(length(connector.xz),abs(connector.y)),float2(.15f,.101f),.013f),33.f);
    float u=length(p.xz);
    float theta=atan2(p.x,p.z);
    float bellows=.005f*sin(p.y*163.f);
    s=close(s,cylinder(float2(u,abs(p.y+.939f)),float2(.773f+bellows,.189f),.041f),16.f);
    s=close(s,cylinder(float2(u,abs(p.y+.862f)),float2(.887f,.046f),.009f),17.f);
    s=close(s,cylinder(float2(u,abs(p.y+.917f)),float2(.901f,.018f),.006f),20.f);
    s=close(s,cylinder(float2(u,abs(p.y+.976f)),float2(.914f,.041f),.009f),18.f);
    s=close(s,cylinder(float2(u,abs(p.y+1.062f)),float2(.951f+.007f*sin(133.f*theta),.044f),.011f),19.f);
    s=close(s,cylinder(float2(u,abs(p.y+1.124f)),float2(.955f,.018f),.011f),18.f);
    s=close(s,cylinder(float2(u,abs(p.y+1.151f)),float2(.949f,.02f),.006f),20.f);
    float3 clip=p-float3(.0f,-.998f,.891f);
    s=close(s,box(clip,float3(.178f,.136f,.077f),.026f),21.f);
    s=close(s,box(clip-float3(.0f,.0f,.063f),float3(.094f,.099f,.038f),.013f),22.f);
    float phi=wrap(theta-.527f,1.04719755f);
    float2 align=turn(p.xz,theta-phi);
    s=close(s,box(float3(align.x,p.y+.971f,align.y-.854f),float3(.071f,.098f,.093f),.014f),23.f);
    // Rectangular oxygen pack and folded white thermal cover.
    float3 pack=p-float3(-.076f,-.974f,-1.183f);
    s=close(s,box(pack,float3(1.317f,1.218f,.529f),.109f),26.f);
    s=close(s,box(pack-float3(0.f,1.016f,0.f),float3(1.369f,.353f,.611f),.107f),27.f);
    s=close(s,box(pack-float3(-1.12f,.3f,.526f),float3(.096f,.831f,.099f),.033f),28.f);
    float3 mast=pack-float3(-1.077f,1.513f,-.247f);
    s=close(s,cylinder(float2(length(mast.xz),abs(mast.y)),float2(.062f,.181f),.007f),29.f);
    s=close(s,cylinder(float2(length(mast.xz),abs(mast.y-.316f)),float2(.019f,.291f),.009f),30.f);
    return s;
}
inline float2 suit(Flight m,float3 p){
    float2 a=helmet(transpose(m.turnHead)*(p-m.head));
    if(p.y>.586f && p.z>-.317f)return a;
    float2 b=torso(transpose(m.turnBody)*(p-m.body));
    return a.x<b.x?a:b;
}
inline float2 trace(Flight m,float3 o,float3 d,float aa){
    float2 clip=slab(o,d,float3(2.49f,3.68f,1.998f));
    float t=max(.001f,clip.x);
    for(int i=0;i<101;i++){
        if(t>clip.y)break;
        float3 p=o+t*d;
        float2 hit=suit(m,p);
        if(hit.x<max(.00012f,.173f*aa*t))return float2(t,hit.y);
        t+=hit.x*.893f;
    }
    return float2(BIG,0.f);
}
inline float3 normalOf(Flight m,float3 p,float e){
    float2 k=float2(e,0.f);
    float3 g=float3(suit(m,p+k.xyy).x-suit(m,p-k.xyy).x,
                    suit(m,p+k.yxy).x-suit(m,p-k.yxy).x,
                    suit(m,p+k.yyx).x-suit(m,p-k.yyx).x);
    return normalize(g);
}
inline float shade(Flight m,float3 p,float3 n){
    float shadow=1.f;
    float3 o=p+n*.0051f;
    float t=.004f;
    for(int i=0;i<19;i++){
        float r=suit(m,o+key*t).x;
        shadow=min(shadow,31.f*r/t);
        if(shadow<.001f||t>2.73f)break;
        t+=max(.002f,.941f*r);
    }
    return saturate(shadow);
}
inline float3 fabric(Lattice tex,float3 p,float3 n,float aa,thread float3 &albedo,thread float &ao){
    float3 warp=vectorF(tex,p*5.1f+41.f,3,.56f);
    float3 fold=p*float3(12.f,31.f,14.f)+.81f*warp;
    float w=.37f*fbm(tex,fold,3,.59f);
    float3 grad=vectorF(tex,fold,3,.617f);
    float weave=.039f*(cos(1381.f*p.y+warp.x)+cos(1237.f*(p.x+.241f*p.z)+warp.z))*ramp(.0029f,.0003f,aa);
    float fray=fbm(tex,p*137.f,3,.577f);
    ao*=1.f-.219f*bell(w,-.177f,.135f);
    albedo*=.937f+weave+.073f*fray;
    return normalize(n+.143f*grad+.137f*bell(w,-.17f,.137f)*warp+.061f*curl3(tex,p*293.f));
}
inline float proximity(Flight m,float3 p,float3 n){
    float occ=0.f;
    for(int i=0;i<5;i++){
        float r=.007f*exp2(1.431f*float(i));
        float h=suit(m,p+r*n).x;
        occ+=saturate(1.f-h/r);
    }
    return exp(-.671f*occ);
}
inline float3 illuminate(Lattice tex,Flight m,float3 p,float3 d,float3 n,int id,float aa){
    float3 v=id<15?transpose(m.turnHead)*(p-m.head):transpose(m.turnBody)*(p-m.body);
    float3 base=ivory;
    float metal=.13f,rough=.367f,ao=1.f;
    float3 glow=0.f;
    float a=aperture(normalize(v));
    float3 local=float3(abs(v.x),v.yz);
    float3 ear=local-float3(1.079f,.084f,.052f);
    float hub=length(ear.yz);
    float angle=atan2(ear.y,ear.z);
    float wear=fbm(tex,v*39.f+47.91f,3,.583f);
    float polar=atan2(v.y-.028f,v.x);
    float stud=length(float2(wrap(polar,.26179939f)*.779f,(a-1.046f)*.575f));
    if(id==2){
        base=tire*.611f;rough=.333f;metal=.23f;ao=.63f;
        base*=.761f+.239f*cos(a*611.f);
        base=mix(base,steel*.61f,ramp(.014f+aa,.009f-aa,stud));
        base*=1.f-.91f*stripe(stud,.004f,.0017f,aa);
    }
    if(id==3){
        base=brass*.849f;rough=.179f;metal=.951f;
        float groove=stripe(a,.998f,.0031f,aa);
        base*=1.f-.451f*groove;
        base*=.79f+.201f*abs(cos(polar*3.f));
    }
    if(id==4){
        base=enamel;
        float edge=stripe(a,1.147f,.003f,.0015f+aa);
        base*=1.f-.891f*edge;
        rough=.19f;metal=.331f;
        float d1=length(float2(wrap(polar,.34906585f)*.717f,(a-1.121f)*.517f));
        base=mix(base,steel,ramp(.011f+aa,.0081f-aa,d1));
        base*=1.f-.91f*ramp(.0067f+aa,.0031f-aa,d1);
        float slot=box(float2(wrap(polar,.78539816f)*.717f,(a-1.108f)*.517f),float2(.047f,.007f),.004f);
        base=mix(base,tire,ramp(aa,-aa,slot));
    }
    if(id==5){
        base=ivory;
        float joint=stripe(v.z,-.08f,.011f,.001f+aa);
        float tape=stripe(v.z,.03f,.053f,.001f+aa);
        base=mix(base,vermilion,tape);
        base*=1.f-.817f*joint;
        base*=1.f-.347f*stripe(a,1.218f,.0031f,.001f+aa);
        rough=.31f;
    }
    if(id>=6&&id<=11){
        if(id==6){base=tire;metal=.14f;}
        if(id==7){base=enamel;metal=.33f;rough=.243f;}
        if(id==8){base=steel;metal=.823f;rough=.221f;}
        if(id==9){base=ivory;metal=.37f;rough=.179f;}
        if(id==10){base=brass;metal=.884f;rough=.277f;}
        if(id==11){base=steel;metal=.771f;rough=.28f;}
        float interval=wrap(angle,.52359877f);
        float screw=length(float2(interval*hub,hub-.272f));
        base*=1.f-.871f*ramp(.018f+aa,.012f-aa,screw);
        base+=.233f*ramp(.009f+aa,.006f-aa,screw);
        base*=1.f-.847f*stripe(hub,.149f,.006f,.0003f+aa);
        base*=1.f-.633f*stripe(hub,.217f,.003f,.0003f+aa);
        base*=1.f-.749f*stripe(hub,.074f,.003f,.0003f+aa);
        base*=1.f-.51f*stripe(hub,.039f,.005f,.0003f+aa);
        if(id==8)base*=.81f+.19f*sin(angle*79.f);
        if(id==10)base*=.64f+.36f*abs(sin(angle*3.f));
    }
    if(id==12||id==13){
        float3 k=rotY(rotZ(local-float3(.863f,.635f,.347f),.527f),-.446f);
        if(id==12){
            base=enamel;metal=.33f;
            float slot=stripe(wrap(k.z,.033f),0.f,.009f,aa);
            base*=1.f-.83f*slot*stripe(k.z,-.071f,.126f,aa)*stripe(k.y,0.f,.064f,aa);
        }else{
            base=tire*.617f;metal=.693f;rough=.161f;
            float2 cell=float2(abs(k.x)-.082f,k.y);
            float dial=length(cell);
            float seal=box(k.xy,float2(.163f,.078f),.024f);
            base=mix(base,steel,stripe(seal,0.f,.004f,aa));
            base=mix(base,steel,stripe(dial,.061f,.007f,aa));
            base*=1.f-.713f*stripe(dial,.063f,.0011f,aa);
            if(v.x<0.f){
                float3 source=k.x>0.f?float3(.081f,.227f,.357f):float3(.369f,.293f,.173f);
                float optic=bell(dial,.03f,.009f);
                base=mix(base,source*(.173f+.681f*optic),ramp(.051f,.046f,dial));
                glow+=source*bell(dial,.039f,.0027f)*.537f;
                glow+=float3(.711f,.871f,1.f)*bell(length(cell-float2(.021f,.017f)),0.f,.0081f);
                glow+=float3(.151f,.28f,.547f)*bell(length(cell+float2(.013f,.019f)),0.f,.021f);
            }else{
                float bead=length(fract(cell*51.f)-.5f);
                float flux=ramp(.048f,.041f,dial);
                base=mix(base,brass*.711f,flux);
                glow+=float3(1.f,.819f,.464f)*flux*(.513f+1.139f*ramp(.391f,.317f,bead));
                glow+=float3(.431f,.789f,1.371f)*bell(dial,.053f,.0031f);
            }
        }
    }
    if(id>=16&&id<=23){
        float u=atan2(v.x,v.z);
        base=id==16||id==20?tire:steel;
        if(id==17){
            base=brass*.747f;
            base*=1.f-.517f*stripe(v.y,-.861f,.004f,aa);
            base*=1.f-.547f*stripe(v.y,-.881f,.002f,aa);
        }
        if(id==18){
            base=enamel*.767f;
            float2 q=float2(.911f*wrap(u,.261799387f),v.y+.974f);
            base=mix(base,tire,ramp(.021f,.013f,length(q)));
            base+=.183f*ramp(.011f,.006f,length(q));
            base*=1.f-.737f*stripe(v.y,-.945f,.003f,aa);
        }
        if(id==19)base=mix(tire,steel,ramp(.11f,.37f,sin(133.f*u)));
        rough=.179f;metal=.817f;
        if(id==21||id==22){
            base=id==21?steel:vermilion;
            float screw=length(abs(float2(v.x,v.y+.998f))-float2(.137f,.071f));
            base=mix(base,tire,ramp(.021f,.016f,screw));
            base+=.211f*bell(screw,.017f,.004f);
            base+=.131f*bell(screw,.007f,.003f);
            if(id==22){
                float2 cut=float2(v.x,v.y+.998f);
                float c=box(cut,float2(.061f,.061f),.011f);
                base*=1.f-.83f*stripe(c,0.f,.0041f,aa);
                base*=1.f-.79f*stripe(wrap(v.y,.0241f),0.f,.005f,aa)*ramp(.0f,-.003f,c);
                metal=.341f;rough=.33f;
            }
        }
        if(id==23){
            base=tire;
            base=mix(base,enamel,ramp(.023f,.014f,abs(v.y+.97f)));
            base=mix(base,steel,ramp(.019f,.013f,abs(v.y+.887f)));
        }
        ao=.817f;
    }
    if(id>=24&&id<=28){
        base=ivory;
        if(id==25){
            float3 w=elbow(v);
            float u=atan2(w.x,w.z);
            base=mix(base,vermilion,stripe(w.y,.337f,.093f,aa));
            float seam=stripe(abs(w.y-.337f),.113f,.009f,aa);
            base*=1.f-.73f*seam;
            base*=1.f-.431f*stripe(abs(w.y-.337f),.081f,.0021f,aa);
            float threadMark=stripe(abs(w.y-.337f),.086f,.0027f,aa)*stripe(wrap(u,.029f),0.f,.009f,aa);
            base+=.389f*threadMark;
            base*=1.f-.817f*stripe(u,-.343f,.0043f,aa);
            base*=1.f-.391f*stripe(abs(w.y-.494f),.021f,.004f,aa);
        }
        if(id==27){
            float seam=stripe(v.y,.269f,.011f,aa);
            base*=1.f-.371f*seam;
            base=mix(base,tire,stripe(v.x,-1.107f,.037f,aa));
        }
        if(id==24){
            float2 w=float2(v.x,v.y+1.335f+.134f*sq(v.x));
            float cut=stripe(w.y,0.f,.019f,aa);
            base*=1.f-.321f*cut;
            base+=.074f*stripe(w.y,.011f,.013f,aa);
            float stitch=stripe(wrap(v.x,.016f),0.f,.004f,aa);
            base*=1.f-.369f*stripe(w.y,-.026f,.003f,aa)*stitch;
        }
        if(id==28)base=steel;
        n=fabric(tex,v,n,aa,base,ao);metal=.031f;rough=.61f;
    }
    if(id>=29){base=id==29?tire:steel;metal=.81f;rough=.218f;}
    if(id==31){
        float3 strap=rotZ(v-float3(.943f,-1.763f,.149f),-.229f);
        float u=atan2(strap.y,strap.z);
        base=float3(.341f,.379f,.401f);
        float seam=stripe(abs(strap.x),.109f,.007f,aa)*stripe(wrap(u,.024f),0.f,.0087f,aa);
        base*=.67f+.093f*cos(strap.x*911.f)+.41f*seam;
        base=mix(base,enamel*.64f,stripe(abs(strap.x),.051f,.009f,aa));
        metal=.177f;rough=.413f;
    }
    if(id==32){
        float3 k=conduit(v);
        float u=atan2(k.x,k.y);
        float ribs=cos(79.f*u);
        base=mix(tire*.611f,steel,ramp(.097f,-.871f,ribs));
        base=mix(base,brass,stripe(wrap(u,.5567f),0.f,.0661f,aa));
        metal=.671f;rough=.291f;
    }
    base*=.971f+.044f*wear;
    n=normalize(n+curl3(tex,p*317.f)*.023f);
    ao*=proximity(m,p,n);
    float c=saturate(dot(n,key));
    float visibility=c<=0.f?0.f:shade(m,p,n);
    float2 sheet;
    if(visibility>0.f&&paperHit(m,p,key,sheet)<BIG)visibility*=.171f;
    float3 halfV=normalize(key-d);
    float nh=saturate(dot(n,halfV));
    float fres=pow4(1.f-saturate(-dot(n,d)));
    float3 reflection=reflect(d,n);
    float3 bounce=float3(.037f,.073f,.143f)*(.71f+.53f*n.x)+float3(.197f,.161f,.141f)*saturate(-n.y);
    float3 sky=mix(float3(.369f,.384f,.411f),float3(.021f,.046f,.081f),ramp(-.031f,.011f,reflection.y));
    sky*=.61f+.371f*ramp(.891f,-.91f,reflection.x);
    sky+=float3(.517f,.641f,.974f)*bell(reflection.y,-.017f,.067f)*.637f;
    sky+=float3(.833f,.787f,.643f)*shin(dot(reflection,normalize(float3(-.381f,.236f,.91f))),17.f);
    float3 light=float3(1.433f,1.263f,1.103f)*c*visibility;
    float3 spec=.053f+metal*base;
    float3 specular=visibility*(.069f*shin(nh,27.f)+.094f*shin(nh,9.f/sq(rough))/sq(rough));
    float3 color=base*(light+bounce*ao)*(1.f-.43f*metal)+spec*(specular+sky*ao*metal);
    color+=(id==24||id==25?.143f:1.f)*(float3(.043f,.091f,.197f)*fres*ao+fres*sky*.37f*ao);
    color*=.591f+.409f*ao;
    float rim=shin(dot(n,normalize(float3(.711f,.361f,-.534f))),7.f);
    color+=float3(.199f,.327f,.583f)*rim*ao;
    color+=glow;
    return color;
}
