// Seeded contour and down feathers. Roots live on the moving volume,
// avoiding screen-space grain in the cheek, crest, throat and breast.
void main(){
    start();
    float i=ident;
    float u=hash(i*.9741+17.937),v=hash(i*1.523+93.367);
    float h=hash(i*1.914+27.037),j=hash(i*1.2713+3.88),k=hash(i*1.184+217.139);
    float f=uv.x,q=2.*uv.y-1.;
    vec3 p,n,dir;
    float width,len,depth;
    float gust=breeze();
    float flutter=sin(22.*time+j*6.+u*13.432);
    vec3 color=mix(vec3(.854,.863,.831),vec3(1.006,.966,.869),k);
    if(group==0||group==2){
        u=.071+.887*u;
        p=torso(u,v);
        vec3 a=torso(u+.002,v)-torso(u-.002,v);
        vec3 b=torso(u,v+.002)-torso(u,v-.002);
        n=normalize(cross(a,b));
        dir=vec3(-.807-.191*j,-.788-.743*h,.446*(j-.5));
        if(group==0){
            width=.0014+.0031*h;
            len=.027+.056*j;
            depth=.0021+.0034*k;
        }else{
            width=.017+.024*h;
            len=.081+.088*j;
            depth=.013+.012*k;
            dir.y+=.246*gust*flutter;
        }
        if(u>.614)color=mix(color,vec3(1.,.861,.558),.161);
    }else if(group==1){
        float t=TAU*v,theta=PI*(u-.5);
        vec3 d=vec3(sin(theta),cos(theta)*cos(t),cos(theta)*sin(t));
        vec3 r=vec3(.439,.363,.338);
        vec3 q=r*d;q.y+=.017*q.x-.026*q.x*q.x;
        p=headPoint(q);n=headDir(normalize(d/r));
        dir=headDir(vec3(-1.013,.757*(.136-u)+j*.298,.49*(h-.5)));
        width=.0013+.0028*h;
        len=.026+.035*j;
        depth=.0018+.0028*k;
        color=mix(color,vec3(1.,.814,.481),.24*max(.0,n.y));
    }else if(group==3){
        float s=side;
        vec3 center=bodyPoint(vec3(.353,-.145,.295*s));
        float t=TAU*v,w=u*1.48;
        vec3 r=vec3(.204,.263,.155);
        vec3 d=vec3(cos(t)*cos(w),-sin(w),sin(t)*cos(w));
        p=center+r*d;
        n=normalize(d/r);
        dir=vec3(-.358,-1.,s*.084);
        width=.014+.027*h;
        len=.072+.082*j;
        depth=.017+.023*k;
    }else{
        float s=side;
        float t=(float(id/2)+h*.41)/14.;
        p=headPoint(vec3(-.128-.131*t,.241-.293*t,(.131+.129*t)*s));
        n=headDir(normalize(vec3(-.3,.96-t,.556*s+.32*t*s)));
        dir=headDir(vec3(-1.19,.393-.833*t+.101*j,.026*s));
        width=.021+.032*h;len=.314+.179*j;depth=.027+.034*k;
        color=mix(color,vec3(1.,.722,.314),.18);
    }
    vec3 across=normalize(cross(n,dir));
    vec3 t=normalize(cross(across,n));
    if(group==4)t=normalize(dir);
    float wave=gust*flutter;
    float taper=pow(max(.0003,sin(PI*pow(f,.739))),.751);
    float breezeLift=depth*(wave*.814+gust*1.17);
    float a=depth*(.92*sin(f*2.561)-.27-q*q*.34)+breezeLift*f*f;
    if(group==4)a+=.046*sin(PI*f)+.021*f;
    p+=len*f*t+across*q*width*taper+n*a;
    float variance=group==0||group==1?.026:.155;
    n=normalize(n+variance*(across*q+t*(f-.42)+t*wave*.23));
    local.z=1.-variance*.64*abs(q);
    point(p,n,color,SILK);
}
