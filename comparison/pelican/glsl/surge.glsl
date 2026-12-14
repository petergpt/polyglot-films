// The swell travels towards the parapet. Sheets peel up at impact and
// shed droplets in a broad distribution of parabolic trajectories.
float relative(float t){return 4.77*t+.088*sin(2.45*t)-.17*ease(3.18,4.18,t)-travel();}
float surf(float x,float z){
    float d=relative(3.);
    float dx=x-2.267-d;
    float crest=gate(2.324,2.922,3.112,3.74,time);
    float center=-1.816+min(0.,time-3.)*11.37+.124*cos(dx*3.8)+.048*sin(dx*11.5+3.37*time);
    float dz=z-center;
    float height=(.944+.039*cos(dx*5.1)+.029*cos(dx*17.4))*exp(-sq(sq(dx/3.024)))+.434*exp(-sq((dx+3.42)/1.415));
    return -.388+crest*height*exp(-sq(dz/(dz>0.?.461:1.548)))*1.424+.073*cos(dx*4.32+dz*6.87);
}
vec3 fan(float seed,float u,float v,out float span,out vec3 velocity){
    float h1=hash(seed+14.64),h2=hash(seed+39.33),h3=hash(seed+52.48),h4=hash(seed+8.181);
    float h5=hash(seed+.399),h6=hash(seed+.927),h7=hash(seed+77.7);
    float w=seed<15.?-.936:seed>36.?3.144:2.361;
    float launch=2.894+.117*h5+.037*sq(u)+(seed>36.?.217:0.);
    float dt=time-launch,age=max(.0,dt);
    float velocityY=(7.634+3.464*h2)*(1.-.288*sq(u))*(seed<15.?.884:1.);
    float scale=age*(.894+.17*h7);
    vec3 startPos=vec3(w+relative(3.)+u*(seed<15.?1.13:1.598),.517+.28*h4,-2.622+.591*h1);
    velocity=vec3(3.397*u+1.947*h3,velocityY*(.178+.823*v),1.325*h6+.278);
    vec3 p=startPos+velocity*scale;
    p.y-=11.639*scale*scale;
    p.x+=scale*.223*sin(v*7.03+seed);
    p.z+=.081*sin(5.*u+11.*v+seed);
    velocity.y-=23.278*scale;
    span=gate(-.012,.057,.466,.803,dt);
    return p;
}
void main(){
    start();
    vec3 cam=eyeCam();float i=float(id);
    if(time<2.34||time>4.445)return;
    if(group==0){
        float x=1.+relative(3.)+12.968*(uv.x-.5),z=mix(-11.631,-1.891,uv.y);
        float y=surf(x,z);
        float dy=surf(x+.006,z),dy2=surf(x,z+.006);
        point(vec3(x,y,z),normalize(vec3(y-dy,.006,y-dy2)),vec3(1.),SEA);
        local.z=gate(2.433,2.95,3.08,3.69,time);
    }else if(group==1){
        vec3 speed;float amount;
        float t=(id<15?i/15.:(i-15.)/32.)*2.-1.;
        float u=t+(uv.x-.5)*.331;
        vec3 p=fan(i,u,uv.y,amount,speed);
        p.y+=.152*sin(uv.x*12.56+16.*t+i)*uv.y*amount+.031*cos(uv.x*40.+i)*amount;
        p.z+=.182*cos(uv.x*6.079+i);

        point(p,normalize(vec3(u,uv.y,1.)),vec3(hash(i)),FOAM);
        local.z=amount;local.w=u;
    }else{
        float h=hash(i+7.419),a=hash(i+35.227),b=hash(i*3.725+914.628);
        float c=hash(i+18.693),d=hash(i*5.77+164.854),e=hash(i*7.175+21.146);
        float f=hash(i*2.87+3.128),g=hash(i+997.16),j=hash(i*4.5+14.438);
        float k=hash(i+.014);
        float amount;vec3 velocity;
        float u=2.*a-1.;
        float seed=floor(h*47.);
        float v=.046+pow(b,.471)*1.257;
        vec3 p=fan(seed,u,v,amount,velocity);
        if(time<2.887)return;
        float age=time-2.994;
        if(group==4){
            age=time-3.044-.125*k;
            velocity=vec3(-2.955+a*6.59,6.56+6.276*b,4.081+1.061*d);
            p=vec3(1.445+relative(3.)+u*1.61,.525,-2.)+velocity*age;
            p.y-=11.691*age*age;
            velocity.y-=23.382*age;
            amount=gate(.0,.221,.796,1.113,age);
        }else {
            p.y+=age*(d-.317)*1.134;
            p.x+=age*(g-.46)*1.384;
            p.z+=age*(e-.5)*1.664;
            if(group==3)amount=max(amount,.522*gate(.27,.479,.746,.963,age));
        }
        if(amount<.001||p.y<.0)return;
        vec3 outward=normalize(cam-p);
        vec3 w=normalize(cross(outward,velocity+vec3(.003,.002,.0)));
        vec3 t=normalize(cross(w,outward));
        float scale=group==2?.021+.158*f:group==3?.0038+.0168*pow(f,3.):.007+.015*f*f;
        float drift=group==2?.0:.00162*length(velocity);
        if(group==4)drift*=1.236;
        vec2 q=uv*2.-1.;
        p+=q.x*scale*w+q.y*(scale+drift)*t;
        point(p,(w*q.x+t*q.y),vec3(k,e,j),group==2?DOWN:SPARK);
        local.z=amount;local.w=scale;
    }
}
