// 07. Two induction trains pass at the top of the derelict furnace district.
const vec3 warm=vec3(1.,.219,.057);
const vec3 mint=vec3(.031,.821,1.);
const vec3 red=vec3(1.,.033,.009);
vec3 sun;
float head,away;
vec2 train(vec3 p) {
    // Leading coupler at the local origin. Four articulated cars behind.
    float segment=clamp(floor(-p.x/8.94),0.,3.);
    vec3 q=p+vec3(4.51+8.94*segment,0.,0.);
    q.y-=.041*sin(T*23.+segment*.73);
    float body=bevel(q,vec3(4.342,1.339,1.386),.285);
    if(segment==0.)body=max(body,(q.x+1.72*q.y-3.291)*.503);
    if(segment==3.)body=max(body,(-q.x+1.72*q.y-3.291)*.503);
    vec2 m=vec2(body,1.);
    m=nearer(m,vec2(bevel(p+vec3(17.9,.064,.0),vec3(15.43,.968,1.148),.172),2.));
    m=nearer(m,vec2(bevel(q-vec3(.0,1.335,.0),vec3(.972,.131,1.104),.104),2.));
    m=nearer(m,vec2(box(q-vec3(.0,1.471,.0),vec3(.779,.036,.842)),3.));
    vec3 b=vec3(q.x,q.y,abs(q.z));
    m=nearer(m,vec2(box(b-vec3(.0,-.994,1.388),vec3(4.236,.058,.053)),4.));
    vec3 v=vec3(p.x,p.y,abs(p.z));
    m=nearer(m,vec2(bevel(v-vec3(-.435,-.889,.884),vec3(.288,.114,.257),.057),5.));
    m=nearer(m,vec2(box(v-vec3(-.211,-.922,.01),vec3(.084,.037,.734)),5.));
    m=nearer(m,vec2(box(v-vec3(-35.566,-.91,.921),vec3(.125,.13,.238)),6.));
    vec3 gear=vec3(abs(q.x)-2.66,q.y,abs(q.z));
    m=nearer(m,vec2(bevel(gear-vec3(.0,-1.302,.902),vec3(.716,.189,.37),.091),2.));
    m=nearer(m,vec2(box(b-vec3(.0,1.281,.759),vec3(1.621,.063,.241)),3.));
    m=nearer(m,vec2(box(b-vec3(.0,-.664,1.386),vec3(.988,.111,.026)),3.));
    return m;
}
vec2 rail(vec3 p) {
    vec3 a=p;a.x=repeatS(a.x,14.58);
    float b=abs(a.z);
    vec2 m=vec2(max(b-1.77,abs(a.y+.16)-.31),7.);
    m=nearer(m,vec2(max(b-1.07,abs(a.y+.764)-.624),8.));
    m=nearer(m,vec2(max(abs(b-1.56)-.113,abs(a.y-.16)-.1),9.));
    m=nearer(m,vec2(box(a-vec3(.0,-1.45,.0),vec3(1.061,.517,1.251)),7.));
    m=nearer(m,vec2(box(a-vec3(.0,-81.,.0),vec3(.735,79.28,.83)),7.));
    vec3 q=vec3(abs(a.x),a.y,abs(a.z));
    m=nearer(m,vec2(rod(q,vec3(.21,-4.5,.621),vec3(4.49,-1.28,.621),.284),8.));
    vec3 c=vec3(repeatS(p.x,.889),p.y,abs(p.z));
    m=nearer(m,vec2(box(c-vec3(.0,.204,1.573),vec3(.111,.129,.161)),8.));
    m=nearer(m,vec2(max(abs(b-.941)-.093,abs(a.y-.171)-.093),8.));
    return m;
}
vec2 tower(vec3 p){
    float zstep=12.64,xstep=12.84;
    vec2 idx=vec2(floor(p.x/xstep+.5),max(0.,floor((p.z-22.)/zstep+.5)));
    vec3 q=p;
    q.x-=idx.x*xstep;q.z-=22.+idx.y*zstep;
    float a=h2(idx+11.45),b=h2(idx*7.23+.09);
    vec2 size=vec2(2.9+1.81*a,2.71+1.68*b);
    float top=-9.21+26.73*b+9.11*sq(a);
    float bound=max(abs(q.z)-4.91,q.y-top-5.1);
    float guard=max(max(2.1,8.53-max(abs(q.x),abs(q.z))),max(13.-p.z,p.y-36.));
    if(bound>4.)return vec2(min(bound,guard),10.);
    float d=max(box2(q.xz,size),q.y-top);
    d=min(d,max(box2(q.xz,size-.72),q.y-top-1.6));
    d=min(d,max(box2(q.xz-vec2(.47,-1.762),vec2(.37,.69)),q.y-top-3.21));
    d=min(d,max(box2(q.xz-vec2(.649,-1.91),vec2(.061)),q.y-top-5.4));
    vec2 m=vec2(min(d,guard),10.);
    m=nearer(m,vec2(max(box2(q.xz,size+.121),abs(q.y-top+.636)-.173),11.));
    m=nearer(m,vec2(max(box2(q.xz-size*vec2(-.91,-1.),vec2(.264,.45)),q.y-top-1.61),12.));
    float terrace=max(abs(q.z+.615)-1.07,abs(q.y+5.12)-.982);
    m=nearer(m,vec2(terrace,10.));
    return m;
}
vec2 field(vec3 p){
    vec2 m=train(p-vec3(head,1.962,0.));
    vec2 b=train(vec3(away-p.x,p.y-1.962,p.z-5.89));
    if(b.x<m.x)m=b+vec2(.0,20.);
    m=nearer(m,rail(p));
    m=nearer(m,rail(p-vec3(0.,0.,5.89)));
    m=nearer(m,tower(p));
    vec3 q=p;q.x=repeatS(q.x+4.62,21.91);q.z-=8.337;
    float mast=box(q-vec3(.0,-12.28,.0),vec3(.196,19.34,.187));
    mast=min(mast,box(q-vec3(.0,6.94,-1.21),vec3(.316,.237,1.84)));
    mast=min(mast,box(q-vec3(.0,6.37,-2.97),vec3(.386,.51,.226)));
    m=nearer(m,vec2(mast,7.));
    float wire=length(vec2(p.z-7.26,p.y-7.12+.61*(1.-sq(q.x/10.955))))-.027;
    m=nearer(m,vec2(wire,8.));
    return m;
}
vec3 sky(vec3 d){
    float a=sat(d.y+.13);
    vec3 c=mix(vec3(1.32,.493,.194),vec3(.358,.073,.152),ramp(.07,.51,a));
    c=mix(c,vec3(.039,.042,.139),ramp(.33,.94,a));
    float cloud=f5(vec3(d.xz/(a+.027)*vec2(.41,1.54)+T*.301,2.69));
    c*=.51+.96*ramp(.69,.273,cloud);
    float r=length(d-sun);
    c+=vec3(1.,.338,.14)*(.044/(.018+r*r)+5.7*ramp(.126,.121,r));
    if(d.y<.161){
        float f=f5(vec3(d.x*5.31-T*.47,d.y*6.31,d.z*4.81));
        vec3 distant=mix(vec3(.079,.045,.128),vec3(.64,.161,.114),sat(.47+3.42*d.y+f*.51));
        c=mix(c,distant,ramp(.167,-.012,d.y+.08*(f-.47)));
    }
    return c;
}
vec3 fog(vec3 d,float y){
    return mix(vec3(.096,.037,.143),vec3(.733,.186,.128),ramp(-19.,17.,y))*(.54+.61*pow(sat(dot(d,sun)),9.));
}
vec3 skin(vec3 p,vec3 n,vec3 d,float at,float id) {
    bool other=id>20.;
    if(other)id-=20.;
    vec3 u=other?vec3(away-p.x,p.y-1.962,p.z-5.89):p-vec3(head,1.962,0.);
    vec3 R=reflect(d,n);
    vec3 c=vec3(0.);
    float vis=visibility(p+n*.028,sun,.041,33.,18,10.);
    float nv=sat(-dot(n,d));
    float rim=pow(1.-nv,3.);
    float ao=occlusion(p,n,.084);
    vec2 v=planar(id<6.1?u:p,n);
    vec3 panel=cladding(v*.943,at/res.y);
    vec3 albedo=vec3(.148,.143,.181);
    float gloss=.081;
    if(id==1.){
        vec3 stripe=other?vec3(.861,.219,.017):vec3(.083,.267,.378);
        albedo=vec3(.642,.71,.747);
        float x=repeatS(u.x+4.51,8.94);
        if(u.y<-.524||abs(u.y+.263)<.057)albedo=stripe;
        float side=abs(n.z);
        float visor=0.;
        if(u.y>-.228&&u.y<.846&&side>.78){
            float arch=box2(vec2(repeatS(x,1.122),u.y-.34),vec2(.394,.342));
            float w=ramp(.134,.063,arch)*ramp(3.86,3.52,abs(x));
            float l=h2(vec2(floor(x/1.122+.5),floor(-u.x/8.94)+sign(u.z)*17.));
            vec2 pane=vec2(repeatS(x,1.122),u.y-.34);
            float seat=box2(vec2(abs(pane.x+d.x*.197)-.29,pane.y+.441),vec2(.083,.227));
            float surround=ramp(.054,.017,abs(arch-.051));
            float blind=step(.87,l)*ramp(.062,.202,pane.y);
            float glass=ramp(.021,.061,abs(pane.x))*.16+.84;
            float shadeL=ramp(-.44,.51,u.y);
            vec3 glow=mix(vec3(.04,.161,.239),vec3(.871,.477,.126),ramp(.146,.54,l));
            c+=glow*w*(.073+.96*shadeL)*glass*(.23+.77*ramp(-.023,.012,seat))*(1.-.74*blind);
            c+=vec3(1.,.754,.412)*w*ramp(.042,.012,abs(pane.y-.279))*.81;
            c+=vec3(.389,.392,.448)*surround*.38;
            c*=.19+.81*ramp(.084,.12,abs(abs(x)-2.81));
            visor=w;
            albedo=mix(albedo,vec3(.014,.021,.038),ramp(3.987,3.86,abs(x)));
            gloss=.36;
        }
        if(abs(n.x)>.44&&abs(n.z)<.81&&u.y>-.43&&u.y<.789) {
            albedo=vec3(.011,.037,.057);
            gloss=.533;
        }
        if(abs(n.z)>.86&&u.y<.93&&abs(x)>3.63)albedo*=.37;
        if(side>.78){
            float doorLine=min(abs(abs(x)-2.81),abs(abs(x)-3.68));
            float rim=abs(u.y-.931);
            float frame=ramp(.036,.016,doorLine)*pulse(-1.,-.94,.94,.997,u.y);
            float stripeRed=ramp(.026,.014,rim);
            albedo*=1.-.91*frame;
            c+=stripeRed*(other?warm:mint)*.18;
            if(abs(u.y+.347)<.023)albedo=vec3(.046,.052,.077);
            if(abs(u.y+.748)<.051&&abs(x)<3.57)albedo*=.57;
        }
        if(abs(n.x)>.29&&abs(n.z)<.63&&u.y>-.3&&u.y<.816){
            float glass=abs(u.z);
            c+=vec3(.024,.12,.17)*ramp(1.1,.73,glass);
            albedo*=.27;
            if(abs(u.z)<.04)albedo=vec3(.17,.266,.336);
        }
        albedo*=.87+.16*panel.x;
        if(n.y>.92){
            float seam=ramp(.031,.009,bar(u.x*.713));
            albedo*=1.-.49*seam;
            if(abs(abs(u.z)-.97)<.04)albedo=stripe;
        }
    }else if(id==2.||id==3.){
        albedo=vec3(.061,.077,.099)*panel.x;
        if(id==3.)albedo*=.21+.79*step(.38,bar(u.x*8.3));
    }
    else if(id==4.)c+=(other?red:mint)*3.78;
    else if(id==5.)c+=vec3(2.71,5.423,7.9);
    else if(id==6.)c+=red*3.;
    else if(id==7.||id==8.) {
        albedo=vec3(.107,.12,.174)*panel.x;
        if(id==8.)albedo*=.45;
        c+=red*panel.y*.451;
        c+=mint*exp(-abs(p.y-.211)*3.26)*ramp(-.8,.8,n.y)*.113;
        float marker=ramp(.146,.083,abs(repeatS(p.x,3.27)));
        if(abs(p.y+.176)<.094)c+=marker*warm*1.17;
    }else if(id==9.)c+=vec3(.084,.211,.267);
    else {
        albedo=vec3(.158,.112,.138)*panel.x;
        float lit=step(.27,h2(v*.416));
        vec2 grid=v*vec2(2.17,3.46);
        vec2 h=abs(fract(grid)-.5);
        float w=ramp(.427,.352,h.x)*ramp(.287,.17,h.y)*step(.39,h2(grid))*lit;
        vec3 colour=mix(vec3(1.,.43,.116),vec3(.073,.556,.826),step(.686,h2(v*.24)));
        c+=colour*w*ramp(.31,.118,at/res.y)*ramp(.61,.17,n.y)*.93;
        if(id==11.)c+=vec3(.997,.134,.053)*.38;
        if(id==12.)c+=colour*(.19+.71*step(.149,bar(p.y*.732)));
    }
    float facing=sat(dot(n,sun));
    c+=albedo*ao*(vec3(.139,.181,.337)*(.851+.61*n.y)+vec3(1.94,.759,.32)*vis*facing);
    c+=gloss*mix(vec3(.032,.116,.213),sky(R),sat(R.y+.16))*(rim+.167)*ao;
    c+=vec3(1.9,.863,.346)*vis*pow(sat(dot(R,sun)),76.)*gloss;
    return c;
}
vec3 flight(vec3 o,vec3 d,float t){
    vec3 c=vec3(0.);
    if(d.z<=.012)return c;
    for(int j=0;j<5;j++){
        float i=float(j);
        float z=9.18+i*1.84;
        float at=(z-o.z)/d.z;
        if(at>t)continue;
        vec3 p=o+at*d;
        float a=10.3+i*3.79;
        float dir=j%2==0?1.:-1.;
        vec2 v=vec2(repeatS(p.x-a*T*dir-3.74*i,a)*dir,p.y+2.93-2.71*i);
        float spark=exp(-19.*length(v));
        float trail=exp(-28.*abs(v.y)+min(.0,3.64*v.x))*step(v.x,.0);
        c+=(j%2==0?mint:warm)*(spark*3.51+trail*1.48);
    }
    return c;
}
void main(){
    head=-13.76+52.7*T;
    away=29.41-63.85*T;
    sun=normalize(vec3(-.486,.364,1.));
    float u=sin(PI*T);
    vec3 o=vec3(2.17+20.1*T,6.31-5.29*u+.97*T,-13.51+5.64*u+8.23*ramp(.682,1.08,T));
    vec3 d=aim(o,vec3(head-4.72,1.023+.471*T,1.51-1.42*ramp(.68,.99,T)),.851-.094*u,-.086+.169*T,uv());
    vec2 m=traceRay(o,d,.026,143.,194,.979,.00038);
    vec3 c;
    if(m.y<0.)c=sky(d);
    else {
        vec3 p=o+d*m.x;
        vec3 n=normalAt(p,.00153+.00031*m.x);
        c=skin(p,n,d,m.x,m.y);
        float depth=max(.0,m.x-6.);
        c=mix(c,fog(d,p.y),1.-exp(-.0184*depth-.00042*depth*depth));
    }
    if(m.y>=0.){
        vec3 p=o+d*m.x;
        if(p.y<.2){
            float z=f3(vec3(p.xz*.061-T*.47,p.y*.116));
            float veil=ramp(-5.1,-24.,p.y-8.*z);
            c=mix(c,vec3(.078,.038,.124)*(.76+z*.6),veil);
        }
    }
    if(m.y>=0.)c=mix(c,sky(d),ramp(52.,103.,m.x));
    c+=flight(o,d,m.x);
    printLight(c*.867);
}
