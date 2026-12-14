// The distant coast uses angular coordinates. Small objects receive
// translation parallax at their own distances beyond the sea wall.
float featherPx(){return 1.57/(size.y*lens());}
float above(float y,float level){
    float p=featherPx();
    return ease(level-p,level+p,y);
}
float stripe(float x,float width){return 1.-above(abs(x),width);}
float headlands(float az,float seed){
    float u=az*5.71+seed*6.371;
    float hills=.037+.033*sin(u*1.536)+.029*sin(3.324*u+seed)+.076*(fbm(vec2(u*2.71+seed,1.892*seed))-.452);
    float cliffs=.0145*noise(vec2(az*61.33,seed))+.0061*noise(vec2(az*151.72,seed));
    return hills+cliffs;
}
vec3 mainland(vec3 c,float az,float h,float glare){
    if(h>.19)return c;
    float t=travel()-.321*time;
    vec3 haze=vec3(1.213,.637,.304);
    for(int k=0;k<3;k++){
        float n=float(k),a=az+t/(1377.-n*424.);
        float height=headlands(a,2.792+n*1.388);
        height*=.681+.469*ease(.08,.381,az);
        height+=.016-.018*n;
        if(k==2)height*=.216+.817*ease(.113,.419,a)+.427*(1.-ease(-.511,-.263,a));
        float fog=exp(-max(.0,h)*22.32);
        float crags=fbm(vec2((a+h*.297)*35.46,h*44.71+n));
        float folds=fbm(vec2((a+h*.474)*99.3,h*85.66+n));
        vec3 farTone=mix(vec3(.632,.407,.406),vec3(.138,.218,.277),n*.5);
        farTone+=vec3(.174,.198,.224)*fog+.129*haze*glare+.058*(crags-.5)+.031*(folds-.5);
        farTone+=vec3(.071,.042,.019)*ease(.47,.829,crags+.209*(folds-.5))*ease(.003,.036,h);
        c=mix(c,farTone,(.752+.096*n)*(1.-above(h,height)));
    }
    return c;
}
vec3 pointOfLand(vec3 sky,float az,float h){
    float x=az-.379+(travel()-15.)/247.;
    if(x<-.121||h>.136)return sky;
    float ridges=fbm(vec2(52.*x,1.173));
    float edge=.016+.019*ease(-.096,-.005,x)+.012*sin(x*47.)+.068*ease(.011,.159,x)+.013*ridges;
    edge*=ease(-.113,-.046,x);
    float cliff=fbm(vec2(x*251.+h*73.6,h*94.1));
    edge+=.0031*cliff-.007;
    float seaLine=-.0097+.0011*cliff;
    vec3 stone=mix(vec3(.073,.165,.189),vec3(.258,.242,.203),ridges);
    stone+=.126*vec3(1.,.658,.355)*ease(.375,.81,cliff);
    float cover=(1.-above(h,edge))*above(h,seaLine)*ease(-.101,-.088,x);
    if(x>-.101&&h<edge+.004){
        sky=mix(sky,stone,cover);
        sky=mix(sky,vec3(.077,.213,.179),.737*above(h,edge-.004)*(1.-above(h,edge)));
        sky+=.296*stripe(h-seaLine,.0007)*ease(-.092,-.047,x);
    }
    // Sunlit stucco, shallow red roofs and dark cypresses up on the cape.
    if(x>-.065&&x<.173){
        float index=floor((x+.004)*81.);
        float r=hash(71.+index),u=fract((x+.004)*81.)-.5;
        float level=.0+.021*ease(-.071,.081,x)+.0068*r;
        float y=h-level;
        if(r>.204&&y>0.&&y<.016){
            float wall=(1.-above(abs(u)/81.,.00478))*above(y,.0)*(1.-above(y,.006));
            vec3 plaster=mix(vec3(.456,.334,.234),vec3(1.174,.773,.398),1.-ease(-.081,.28,u));
            float window=stripe((abs(u)-.174)/81.,.000761)*stripe(y-.0035,.00096);
            plaster=mix(plaster,vec3(.169,.216,.238),.731*window);
            sky=mix(sky,plaster,wall);
            float roof=(1.-above(abs(u)/81.,.00529))*above(y,.0055)*(1.-above(y+.00586*abs(u),.00878));
            sky=mix(sky,vec3(.613,.133,.042),roof);
            float treeHeight=.009+.005*r;
            float trunk=stripe((u+.433)/81.,.00114*sqrt(sat(1.-sq(y/treeHeight))))*(1.-above(y,treeHeight));
            sky=mix(sky,vec3(.043,.128,.103),trunk);
        }
    }
    // Tapered lighthouse with a glazed lantern and an iron balcony.
    float y=h-.031;
    if(abs(x)<.023&&y>-.019&&y<.089){
        float r=.0087-.047*y;
        float tower=stripe(x,r)*above(y,-.011)*(1.-above(y,.044));
        float side=ease(-.007,.004,x);
        float band=above(y,.016)*(1.-above(y,.025));
        vec3 paint=mix(vec3(1.487,1.255,.869),vec3(.402,.523,.584),side);
        paint=mix(paint,mix(vec3(.947,.163,.037),vec3(.381,.042,.018),side),band);
        paint*=1.-.622*stripe(x+.002,.00104)*stripe(y-.032,.00217);
        paint*=1.-.738*stripe(x+.003,.00189)*stripe(y+.002,.00428);
        sky=mix(sky,paint,tower);
        sky=mix(sky,vec3(.081,.137,.163),stripe(x,.00878)*stripe(y-.044,.00138));
        sky=mix(sky,vec3(.941,.611,.254),stripe(x,.0046)*stripe(y-.0487,.0042));
        sky=mix(sky,vec3(.184,.168,.14),stripe(abs(x)-.00419,.00066)*stripe(y-.0486,.0042));
        float cap=stripe(x,.0073)*above(y,.052)*(1.-above(y+.636*abs(x),.057));
        sky=mix(sky,vec3(.708,.081,.026),cap);
        sky+=vec3(.944,.651,.229)*exp(-sq(x/.003)-sq((y-.049)/.003))*(.76+.24*cos(time*5.11));
    }
    return sky;
}
vec3 barque(vec3 sky,vec2 p,float scale,float phase){
    vec2 a=p/scale;
    if(abs(a.x)>.71||a.y<-.38||a.y>1.28)return sky;
    a.y+=.014*sin(3.116*time+phase)+.063*a.x*sin(2.37*time+phase);
    float x=a.x*scale,y=a.y*scale;
    float mast=stripe(x,.0097*scale)*above(y,.021*scale)*(1.-above(y,scale));
    vec3 cream=vec3(1.937,1.518,.916),navy=vec3(.069,.138,.177);
    sky=mix(sky,navy,mast);
    float b=.592*max(.0,.977-a.y);
    float bow=above(x,.027*scale)*(1.-above(x,b*scale))*above(y,(.172+.137*a.x)*scale);
    float port=above(-x,.016*scale)*(1.-above(-x,.436*(1.-a.y)*scale))*above(y,(.111-.091*a.x)*scale);
    sky=mix(sky,mix(cream,vec3(.707,.711,.619),sat(a.x*2.1)),bow);
    sky=mix(sky,mix(cream,vec3(1.221,.424,.142),a.y*.469),port);
    float yn=y-.003*scale-.12*sq(a.x-.044)*scale;
    float hull=above(yn,.0)*(1.-above(yn,.074*scale))*stripe(x-.066*scale,(.338+1.461*a.y)*scale);
    sky=mix(sky,navy,hull);
    sky+=vec3(.487,.314,.197)*stripe(yn-.057*scale,.012*scale)*stripe(x,.393*scale);
    float flicker=noise(vec2(x*136.,y*597.+time*1.16));
    sky+=vec3(.563,.581,.507)*stripe(y+.028*scale*flicker,.016*scale)*stripe(x,.642*scale)*flicker;
    float ripple=ease(.337,.694,flicker)*stripe(x+(flicker-.535)*.63*scale,.292*scale);
    sky+=vec3(.526,.333,.131)*ripple*(1.-above(y,0.))*ease(-.366,-.018,a.y);
    return sky;
}
vec3 petrels(vec3 sky,float az,float h){
    for(int i=0;i<5;i++){
        float k=float(i);
        float u=az+(i<2?.903:-.526)+k*.031+time*.0045+travel()*.00112;
        float v=h-.198+.019*sin(k*8.31)-.0045*sin(time*2.69+k);
        float wing=.0151+.0043*sin(k*3.16);
        if(abs(u)<wing&&abs(v)<.019){
            float x=abs(u/wing);
            float y=v-.00371*sin(x*2.576)-.0059*x*sin(5.11*time+k*2.464)-u*.106;
            float a=stripe(y,.00129*(1.-x*x));
            sky=mix(sky,vec3(.109,.177,.219),.763*a);
        }
    }
    return sky;
}
vec3 lagoon(vec3 dir,vec3 cam,float glare,vec3 sunDir){
    float t=(-.357-cam.y)/min(-.0001,dir.y);
    vec2 x=cam.xz+t*dir.xz+vec2(travel(),time*.67);
    float density=t*t*featherPx()/(cam.y+.357);
    float horizon=ease(.001,.044,-dir.y);
    float chopA=noise(x*vec2(.581,2.99)+vec2(.012*time,.224*sin(x.y-time)));
    float chopB=noise(x*vec2(1.954,7.56)+vec2(time*.077,.424*sin(x.x+time*.559)));
    float chopC=noise(x*vec2(4.271,14.547)+.282*sin(x.y*1.931+time*.734));
    float a=1.-ease(.267,1.881,density);
    float b=1.-ease(.102,.596,density);
    float c=1.-ease(.055,.319,density);
    float chop=.5+.608*a*(chopA-.5)+.289*b*(chopB-.5)+.127*c*(chopC-.5);
    float clear=exp(-.029*t);
    float longwave=noise(x*vec2(.419,1.11)+vec2(time*.171,.448));
    float lowpass=1.-ease(1.65,3.41,density);
    chop+=.212*lowpass*(longwave-.5);
    vec3 sea=mix(vec3(.021,.144,.227),vec3(.021,.511,.503),clear);
    sea=mix(sea,vec3(.087,.315,.381),.62*(1.-a));
    sea*=.341+1.173*chop;
    sea+=vec3(.329,.49,.535)*ease(.604,.89,chop);
    float halfAngle=abs(dir.x-sunDir.x);
    float ray=exp(-sq(halfAngle/(.078+.277*(-dir.y))));
    float breaklight=chop+.084*(c*(chopC-.5)+b*(chopB-.5))+.204*ray;
    float glint=ease(.721-.101*ray,.846,breaklight);
    sea+=vec3(1.018,.537,.147)*glare*(.231+.424*chop);
    sea+=vec3(1.891,1.157,.451)*ray*(.184+.671*sat(1.-a)+.181*b*chopB);
    sea+=vec3(4.479,2.721,.997)*glint*(ray+.056);
    sea+=vec3(.437,.731,.963)*ease(.718,.873,chop+.089*(chopB-.5))*b;
    float sliver=noise(vec2((dir.x)*181.,dir.y*714.+time*.614));
    sea+=vec3(.131,.167,.207)*(.17+.83*sat(density*1.391))*sliver;
    sea+=vec3(1.92,1.323,.593)*ease(.557,.867,sliver)*ray*sat(density*1.927);
    sea+=vec3(.111,.181,.262)*ease(.416,.941,sliver)*lowpass;
    return mix(vec3(.523,.511,.499)+glare*vec3(.621,.284,.092),sea,.523+.477*horizon);
}
vec3 skyAndSea(vec3 dir,vec3 cam){
    float az=atan(dir.x,-dir.z),h=dir.y;
    vec3 sunDir=normalize(vec3(-.408,.136,-1.));
    float d=length(dir-sunDir);
    float glare=1./(1.+d*d*37.);
    vec3 haze=vec3(1.141,.563,.268);
    vec3 sky=mix(haze,vec3(.135,.503,.735),ease(.015,.193,h));
    sky=mix(sky,vec3(.021,.167,.409),ease(.121,.343,h));
    sky+=vec3(1.578,.868,.307)*glare;
    vec2 p=vec2(az*5.917-time*.024,h*34.11);
    float wind=fbm(vec2(az*11.71,h*18.9));
    p+=vec2(.636,1.351)*wind+.11*sin(p.yx);
    float cirrus=fbm(p+.821*noise(p*.824));
    float cloud=ease(.491,.782,cirrus+.043*sin(49.*h))*ease(.036,.141,h);
    sky=mix(sky,vec3(1.253,.736,.433)+glare*vec3(.431,.397,.31),cloud*.395);
    sky+=vec3(.596,.361,.207)*ease(.534,.714,wind+.087*cirrus)*.24;
    sky+=vec3(7.159,4.112,1.284)*(1.-ease(.026,.0273,d));
    sky+=vec3(2.083,.961,.204)*exp(-d*14.);
    sky=mainland(sky,az,h,glare);
    if(h<.0)sky=mix(sky,lagoon(dir,cam,glare,sunDir),above(-h,.00038));
    if(h>.131)sky=petrels(sky,az,h);
    sky=pointOfLand(sky,az,h);
    if(h<.068){
        sky=barque(sky,vec2(az+.739+travel()/88.,h+.026),.051,1.1);
        sky=barque(sky,vec2(az-.396+travel()/103.-.0027*time,h+.021),.043,3.234);
        sky=barque(sky,vec2(az+.194+travel()/153.,h+.014),.027,5.75);
    }
    return sky;
}
float contact(vec2 p,vec2 r){return exp(-dot(p/r,p/r));}
vec3 road(vec3 p,bool top,bool wall){
    vec2 q=vec2(p.x+travel(),wall?p.y:p.z);
    vec2 tile=top?vec2(1.347,1.):wall?vec2(1.346,.428):vec2(2.016,.686);
    vec2 coord=q/tile;
    if(!top&&!wall)coord.x+=.5*floor(coord.y);
    vec2 edge=min(fract(coord),1.-fract(coord))*tile;
    float dist=top?edge.x:min(edge.x,edge.y);
    float mortar=1.-ease(.002,.011,dist);
    float pale=hash2(floor(coord))-.5;
    float n=fbm(q*2.916)+.227*noise(q*27.3)+.148*noise(q*74.121);
    vec3 base=top?vec3(.972,.672,.429):wall?vec3(.336,.387,.407):vec3(.623,.436,.313);
    base*=.917+pale*.194+.314*(n-.6)-.368*mortar;
    if(wall){
        float y=p.y;
        base*=.43+.483*ease(.0,.31,y);
        base*=1.-.662*ease(.409,.509,y);
        base+=vec3(.189,.187,.176)*ease(.503,.517,y);
        base+=vec3(.827,.429,.151)*ease(.562,.585,y);
        float high=ease(.374,.382,y)*(1.-ease(.443,.451,y));
        float knot=hash(floor(q.x*15.41));
        float grout=ease(.018,.1,fract(q.x*15.41));
        vec3 tile=mix(vec3(.046,.103,.144),vec3(.037,.262,.247),knot)*(.426+.574*grout);
        base=mix(base,tile,high*.853);
        base+=.103*gate(.359,.365,.371,.381,y);
        base+=.089*gate(.477,.482,.486,.494,y);
    }else{
        float sh=shadow(p,5.);
        vec3 contactColor=vec3(1.);
        if(!top){
            float seat=contact(p.xz-vec2(-.14,.08),vec2(1.37,.39));
            float tires=0.;
            for(int k=0;k<2;k++){
                vec2 q=p.xz-vec2(k==0?rear:front,.0);
                tires+=.85*contact(q,vec2(.231,.063))+.28*contact(q,vec2(.466,.151));
            }
            contactColor*=max(.02,(1.-seat*.317)*(1.-tires));
            contactColor*=.621+.379*ease(-1.43,-1.03,p.z);
            vec3 viewdir=normalize(eyeCam()-p);
            float flare=exp(-sq((viewdir.x-.329)/.297));
            float polish=.121+.244*ease(.521,.913,n);
            base+=flare*polish*vec3(1.416,.883,.512);
        }
        base*=contactColor*(vec3(.371,.448,.664)+sh*vec3(.992,.649,.341));
    }
    return base;
}
void main(){
    vec2 uv=local.xy*2.-1.;
    vec3 cam=eyeCam(),ray=sight(uv);
    vec3 c;
    float frontFace=(-1.389-cam.z)/ray.z;
    float topFace=(.585-cam.y)/ray.y;
    float ground=-cam.y/ray.y;
    vec3 nearWall=cam+ray*frontFace;
    gl_FragDepth=.999998;
    if(ray.y<0.&&ground<=frontFace){
        vec3 p=cam+ray*ground;
        c=road(p,false,false);
        gl_FragDepth=1.-.15/(-dot(p-cam,viewCam()[2]));
    }else if(nearWall.y<=.585){
        c=road(nearWall,false,true);
        gl_FragDepth=1.-.15/(-dot(nearWall-cam,viewCam()[2]));
    }else if(ray.y<0.&&cam.z+ray.z*topFace>-1.89){
        vec3 p=cam+ray*topFace;
        c=road(p,true,false);
        gl_FragDepth=1.-.15/(-dot(p-cam,viewCam()[2]));
    }else c=skyAndSea(ray,cam);
    result=vec4(c,1);
}
