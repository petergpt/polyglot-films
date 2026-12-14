// Two-colour fill, direct sun, forward scattering and polished edges.
float shine(vec3 n,vec3 h,float power){return pow(max(0.,dot(n,h)),power);}
vec3 harbour(vec3 r){
    vec3 c=mix(vec3(.184,.209,.264),vec3(.97,.728,.433),ease(-.63,-.08,r.y));
    c=mix(c,vec3(.067,.254,.292),ease(-.118,-.048,r.y));
    c=mix(c,vec3(1.511,1.671,1.667),ease(-.012,.063,r.y));
    c=mix(c,vec3(.155,.488,.898),ease(.06,.867,r.y));
    c+=vec3(2.73,1.51,.52)*pow(max(.0,dot(r,sun())),15.);
    return c;
}
void main(){
    if(pass==1){result=vec4(1);return;}
    int m=surface;vec2 uv=clamp(local.xy,vec2(.0),vec2(1.));
    vec3 E=normalize(eyeCam()-world),N=normalize(normal),L=sun(),albedo=tint;
    if(dot(E,N)<0.)N=-N;
    vec3 R=reflect(-E,N);
    float ne=sat(dot(N,E)),nl=dot(N,L),edge=1.-ne;
    vec3 warm=vec3(1.,.702,.391),cool=vec3(.498,.728,1.);
    float sh=shadow(world+.0029*N,1.78);
    float hemi=N.y*.5+.5;
    float fill=max(.0,dot(N,normalize(vec3(.824,.563,.613))));
    float sky=sat(.53+.37*N.y+.1*N.z);
    float spec=.127,gloss=66.,through=0.,ao=local.z,fresnel=.09;
    if(m==FLUFF||m==VANE||m==DOWN||m==SILK){
        spec=.03;gloss=18.;through=.447;fresnel=.064;
        if(m==VANE||m==DOWN){
            float s=sat(abs(local.w));
            float ridge=(1.-ease(.014,.046,s))*(1.-ease(.716,.997,uv.x));
            float veins=sin((uv.x-.184*pow(s,1.31))*TAU*(m==VANE?49.:25.));
            float detail=ease(103.,226.,ident*lens()*size.y*.5/length(eyeCam()-world));
            albedo*=1.+.049*veins*detail+.184*ridge-.078*s*s;
            albedo+=ridge*vec3(.024,.021,.018);
            float barb=smoothstep(.77,.97,sin((uv.x-.168*s+.008*sin(s*9.3))*TAU*77.));
            albedo+=vec3(.036,.043,.05)*barb*detail*sat(s+.31);
            if(m==VANE&&tint.x<.129){
                albedo+=.013*vec3(.936,1.21,1.376)*sq(s)+.0063*barb*detail;
                albedo+=.091*pow(s,14.)*vec3(.919,.874,.685);
                albedo*=1.-.323*ease(.841,.993,uv.x);
            }
            albedo*=1.+.014*sin(uv.x*359.+s*33.4);
            through*=sat(tint.r*3.);
        }else if(m!=SILK){
            float grain=fbm(uv*vec2(57.,347.))-.5;
            albedo*=1.+.052*grain;
        }
    }else if(m==ENAMEL){
        spec=1.297;gloss=136.;fresnel=.387;
        albedo*=.65+.55*hemi;
        albedo+=.036*harbour(R)*(.16+.77*hemi);
    }else if(m==GOLD||m==CHROME){
        spec=2.13;gloss=182.;fresnel=.527;
    }else if(m==LEATHER){
        albedo*=.94+.12*noise(uv*175.);spec=.23;gloss=42.;
        albedo+=.092*vec3(1.,.67,.26)*gate(.424,.435,.463,.479,uv.y)*ease(.3,.51,fract(uv.x*53.));
    }else if(m==RUBBER){
        float t=sin(TAU*uv.x*83.)*sin(TAU*uv.y*21.);
        albedo*=1.+.16*t;spec=.031;gloss=38.;fresnel=.06;
    }else if(m==GLASS){
        spec=.87;gloss=153.;fresnel=.166;
    }else if(m==KERATIN||m==POUCH||m==WEB){
        through=.329;gloss=75.;spec=m==POUCH?.022:.219;fresnel=m==POUCH?.029:.105;
        albedo*=1.+.069*(noise(uv*vec2(14.,38.))-.5);
        if(m==POUCH){
            float f=uv.y*TAU*28.+.89*sin(uv.x*4.8)+1.06*uv.x;
            albedo*=1.+.078*sin(f)+.032*sin(f*1.93)-.139*pow(.5+.5*cos(f),7.);
            albedo*=mix(vec3(1.05,.714,.532),vec3(1.153,1.179,1.087),sat(-cos(uv.y*TAU)));
            albedo=mix(albedo,vec3(1.,.208,.043),.35*ease(.11,.75,uv.x));
        }
        if(m==WEB)albedo*=1.-.107*pow(.5+.5*cos(uv.x*TAU*21.),8.);
        if(m==KERATIN&&group==1&&ident==0.){
            float q=abs(sin(TAU*uv.y));
            float nd=length(vec2((uv.x-.247)*36.,(q-.749)*14.));
            albedo*=1.+.037*sin(67.*q+5.4*uv.x)+.028*noise(uv*vec2(13.,2.3));
            float speckle=pow(sat(noise(uv*vec2(106.,146.))),9.)*(1.-ease(.126,.658,uv.x));
            albedo*=1.-.297*speckle;
            albedo=mix(albedo,vec3(.321,.046,.007),1.-ease(.544,1.24,nd));
            albedo=mix(albedo,vec3(.051,.006,.003),1.-ease(.339,.685,nd));
        }
    }else if(m==IRIS){
        vec3 irisPoint=vec3(cos(uv.x*TAU)*cos((uv.y-.5)*PI),sin((uv.y-.5)*PI),sin(uv.x*TAU)*cos((uv.y-.5)*PI));
        float angleIris=atan(irisPoint.x,irisPoint.y);
        albedo*=.88+.157*sin(angleIris*73.)+.096*sin(angleIris*125.31)+.28*sin(angleIris*5.);
        albedo*=.23+1.21*ease(.0,.339,abs(irisPoint.z));
        albedo+=vec3(.021,.132,.114)*sat(-irisPoint.y);
        gloss=111.;spec=.24;
    }
    vec3 ambient=mix(vec3(.304,.163,.113),vec3(.314,.588,1.02),sky);
    ambient+=vec3(.708,.418,.218)*fill*fill;
    ambient*=.682+.318*sh;
    float soft=sat(.136+.864*nl);
    vec3 diffuse=albedo*(ambient+warm*2.591*soft*sh);
    if(m==CHROME||m==GOLD)diffuse=albedo*(.19*ambient+.861*harbour(R))*(.54+.46*sh);
    vec3 ray=normalize(L+E),skyKey=normalize(normalize(vec3(.439,.77,.45))+E);
    vec3 shineCol=warm*4.81*shine(N,ray,gloss)*sh+vec3(.75,.858,1.)*.698*shine(N,skyKey,gloss*.68);
    vec3 c=diffuse+spec*shineCol;
    c+=fresnel*pow(edge,3.6)*harbour(R);
    c+=through*sh*warm*(.28+1.89*edge*edge)*(.33+.77*soft);
    c+=albedo*warm*.861*sh*pow(edge,4.)*sat(.5+nl);
    if(m==FLUFF||m==VANE||m==DOWN||m==SILK||m==KERATIN||m==WEB||m==POUCH){
        float rim=sat(dot(N,normalize(vec3(-.791,.625,.203))));
        float orangeGlow=pow(edge,1.73)*rim*rim*sh;
        c+=vec3(2.795,1.639,.471)*orangeGlow;
        if(m==VANE||m==DOWN||m==SILK||m==FLUFF){
            c+=vec3(.98,1.001,1.199)*pow(sat(N.y*.834+N.x*.396),2.)*.247;
            c*=mix(vec3(.85,.936,1.127),vec3(1.24,1.143,1.01),sky*.682+.306*fill);
        }else c+=albedo*vec3(.512,.429,.189)*(.671+.329*edge);
    }
    c*=ao;
    if(m==SHINE)c=vec3(2.14,2.20,2.43);
    if(m==BEAM)c=albedo*vec3(2.36,2.13,1.28)+vec3(.23);
    result=vec4(clamp(c,vec3(0),vec3(14)),1);
}
