// Shoulder, elbow and carpus carry overlapping coverts. The leading and
// trailing curves separate during the gust. Each primary has its own lag.
float wingSpread(float s,float lag){
    float dt=lag+(s>0.?.057:-.017);
    return lift(dt);
}
vec3 mantle(float x,float u,float s,float lag){
    float f=wingSpread(s,lag),w=time-lag;
    float arch=sin(PI*x),belly=sin(PI*u);
    vec3 a=vec3(.014-1.071*x,2.551+.186*x+.179*arch,.384+.037*arch);
    vec3 b=vec3(-.346-1.246*x,2.162+.165*x-.099*arch,.417-.098*x+.064*arch);
    vec3 shut=mix(a,b,u)+vec3(-.086*belly,-.041*belly,.153*belly);
    vec3 lead,trail;
    if(s>0.){
        lead=vec3(.008-1.18*x,2.568+.523*x+.176*arch,.383+.785*x);
        trail=vec3(-.847-1.09*x,2.27-.065*x-.048*arch,.464+.957*x);
    }else{
        lead=vec3(.018-.453*x,2.587+1.28*x+.168*arch,.366+1.004*x);
        trail=vec3(-.884-.498*x,2.472+1.088*x-.061*arch,.424+.995*x);
    }
    vec3 outPos=mix(lead,trail,u)+vec3(-.008*belly,.023*belly,.126*belly);
    vec3 p=mix(shut,outPos,f);
    float beat=s>0.?(-.45*exp(-sq((w-3.231)/.167))+.35*exp(-sq((w-3.77)/.196))-.526*exp(-sq((w-4.144)/.196))):(.37*exp(-sq((w-3.41)/.231))-.165*exp(-sq((w-3.856)/.18))+.29*exp(-sq((w-4.251)/.173)));
    p.y+=beat*(.128+x*.81)+.055*breeze()*x*sin(19.*w-4.*x);
    p.z*=s;
    return bodyPoint(p-vec3(-.692,2.362,0));
}
void feather(vec3 a,vec3 b,vec3 c,vec3 d,vec3 n,float width,float depth,vec3 col,int m){
    float u=uv.x,f=TAU*uv.y;
    vec3 t=normalize(tangent(a,b,c,d,u));
    vec3 span=normalize(cross(t,n)),up=normalize(cross(span,t));
    vec3 cen=bez(a,b,c,d,u);
    float h=.009+pow(max(.000001,sin(PI*pow(u,m==VANE?1.26:.99))),m==VANE?.625:.677);
    float edge=cos(f),bulge=sin(f);
    float camber=width*.18;
    float keel=.034*width*pow(max(0.,bulge),13.);
    vec3 q=span*width*edge*h+up*(bulge*depth-camber*edge*edge+keel)*h;
    vec3 norm=up*bulge+span*(edge*depth/width+.35*edge*abs(bulge))+(ease(.74,1.,u)*.67-.32*(1.-ease(.01,.24,u)))*t;
    local.z=.75+.25*ease(.0,.571,u)-.081*edge*edge;
    local.w=edge;
    ident=length(d-a);
    point(cen+q,norm,col,m);
}
void plume(vec3 a,vec3 b,vec3 n,float radius,float curl,vec3 col){
    feather(a,mix(a,b,.235)+n*curl,mix(a,b,.7)+n*curl,b,n,radius,radius*.48,col,DOWN);
}
void main(){
    start();float s=side,h=hash(float(id)*13.05+2.73);
    float k=float(id/2);
    vec3 n=Z*s;
    if(group==0){
        float x=k/8.,lag=.065+.088*(1.-x);
        float f=wingSpread(s,lag);
        vec3 a=mantle(.869+.082*(1.-x),.167+.722*x,s,.028);
        vec3 b=mantle(1.,.063+.924*x,s,.045);
        vec3 tip=vec3(-2.149+.561*x,2.518-.276*x+.028*sin(6.*x),.238+.125*x);
        vec3 spread;
        if(s>0.){
            float a=-.81+1.76*x;
            spread=vec3(-1.64-1.277*cos(a)+.299*x,2.747-1.145*sin(a),1.625+.079*x);
        }else{
            spread=vec3(.359-2.491*x,4.444-.924*x+.485*sin(PI*x),1.972-.299*x);
        }
        spread.xy+=vec2((h-.5)*.105,(h-.613)*.094);
        vec3 p=mix(tip,spread,f);p.z*=s;
        float wt=time-lag;
        float beat=s>0.?(-.674*exp(-sq((wt-3.231)/.167))+.416*exp(-sq((wt-3.77)/.196))-.677*exp(-sq((wt-4.144)/.196))):(.368*exp(-sq((wt-3.41)/.231))-.17*exp(-sq((wt-3.856)/.18))+.33*exp(-sq((wt-4.251)/.173)));
        p.y+=beat+.075*breeze()*sin(19.*wt-4.-2.*x)+.012*sin(8.*time+3.*x);
        p=bodyPoint(p-vec3(-.692,2.362,0));
        vec3 q=mix(b,p,.68)+vec3(-.01,.025+.07*f,.064*s);
        b+=.014*n;
        vec3 col=mix(vec3(.012,.026,.051),vec3(.055,.092,.133),.8*x+.21*h);
        feather(a,b,q,p,n,mix(.099,.119,f),.037,col,VANE);
    }else if(group==1||group==2||group==7||group==8){
        bool inner=group>6;int layer=inner?group-6:group;
        float row=layer==1?0.:k<17.?1.:2.;
        float x=(mod(k,17.)+.177+.168*h+.47*mod(row,2.))/(row==0.?13.157:16.67);
        float startU=row==0.?.144:row==1.?.028:.0;
        float endU=(row==0.?1.023:row==1.?.762:.465)+.071*h+.034*sin(6.*x+row);
        float lag=.019+.046*x;
        vec3 a=mantle(x,startU,s,.0),b=mantle(x,mix(startU,endU,.287),s,.012),c=mantle(x,mix(startU,endU,.738),s,lag),d=mantle(x,endU,s,lag+.019);
        if(inner){
            a-=.192*n;b-=.209*n;c-=.209*n;d-=.14*n;
            n=-n;
        }
        vec3 rise=n*(.021+.033*row);
        b+=rise+.019*n;c+=rise+.037*n;d+=rise;
        d.y+=.017*breeze()*sin(28.*time-24.*x+row);
        d.z+=.031*s*breeze()*(.62+.38*sin(41.*x-20.*time));
        vec3 col=mix(vec3(.585,.683,.709),white,.286+.28*row+.23*h);
        if(row==0.)col=mix(col,vec3(.215,.286,.343),.61*ease(.6,.96,x));
        feather(a,b,c,d,n,row==0.?.119:.091,row==0.?.045:.038,col,VANE);
    }else if(group==3){
        if(id<2){
            float u=uv.x;float v=TAU*uv.y;
            float y=.487-.471*cos(v),w=.12*sqrt(max(0.,sin(PI*u)));
            vec3 p=mantle(u,y,s,.0)+n*(w*sin(v)-.095);
            vec3 a=mantle(u+.001,y,s,.0)-mantle(u-.001,y,s,.0);
            vec3 b=mantle(u,y+.001,s,.0)-mantle(u,y-.001,s,.0);
            vec3 outN=normalize(cross(a,b))*s*sin(v)-cos(v)*.442*normalize(b);
            point(p,outN,white,FLUFF);return;
        }
        float x=(k-.76)/13.531;
        vec3 a=mantle(max(0.,x-.136),.046,s,0.);
        vec3 b=mantle(min(1.,x+.184),.176+.106*h,s,.01)+n*.136;
        plume(a+n*.036,b,n,.107,.054,mix(white,vec3(.879,.868,.799),h));
    }else if(group==4){
        float x=(float(id)-5.5)/5.5;
        vec3 a=bodyPoint(vec3(-.738,.07,.179*x));
        vec3 b=bodyPoint(vec3(-1.502+.178*x*x,.348+.072*(1.-x*x)+.036*sin(3.*x+crank()*2.)+.081*fright(),.204*x));
        plume(a,b,Y,.118,.016,mix(white,vec3(.747,.803,.868),h));
    }else if(group==5){
        float x=k/13.;
        float wind=breeze()*(.093+.083*sin(x*11.-time*22.4));
        vec3 a=headPoint(vec3(-.073-.081*x,.237-.342*x,(.062+.171*x)*s));
        vec3 b=headPoint(vec3(-.474-.097*x-.184*h-.022*sin(time*6.+x*3.),.302-.579*x+.181*h+.017*sin(time*8.+5.*x)+wind,(.035+.183*x+.046*wind)*s));
        vec3 axis=headDir(normalize(vec3(-.17,1.-x*1.49,.285*s+.497*s*x)));
        plume(a,b,axis,.059+.046*h,.069,mix(white,vec3(1.,.736,.365),.418*(1.-x)));
    }else if(group==6){
        float x=k/8.;
        vec3 a=bodyPoint(vec3(.561-.309*x,.198-.568*x,.248*s));
        vec3 b=bodyPoint(vec3(.064-.33*x,.127-.514*x+.034*h,(.421+.032*h)*s));
        plume(a,b,n,.104,.051,white);
    }else if(group==9){
        float u=uv.x,v=uv.y*TAU;
        vec3 p=mantle(u,.068,s,.0);
        vec3 t=normalize(mantle(u+.001,.068,s,.0)-mantle(u-.001,.068,s,.0));
        vec3 q=normalize(cross(t,n)),w=normalize(cross(q,t));
        float r=.124*(.742+.248*sin(PI*u))*(1.-.329*ease(.71,1.,u));
        vec3 radial=q*cos(v)+w*sin(v);
        point(p-.059*w+r*vec3(1.,1.,1.382)*radial,radial,white,FLUFF);
    }
}
