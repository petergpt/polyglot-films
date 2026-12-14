void main(){
    if(surface==SEA){
        if(world.y<-.268)discard;
        vec2 p=vec2(world.x+travel(),world.z-time*4.5);
        float n=fbm(p*vec2(13.,21.));
        float y=world.y+.581*(n-.5);
        vec3 col=mix(vec3(.029,.348,.404),vec3(.103,.781,.733),ease(-.389,.625,y));
        col=mix(col,vec3(.913,1.435,1.69),ease(.368,.75,y));
        col+=vec3(1.,.805,.44)*.72*ease(.583,.837,n);
        result=vec4(col,1.);
        return;
    }
    vec2 uv=local.xy;float op=local.z;
    vec3 col=vec3(0.);
    if(surface==FOAM){
        if(world.y<.561)discard;
        float x=2.*uv.x-1.,y=uv.y;
        vec2 p=vec2(x*4.01,y*8.188)+ident*4.74;
        float n=fbm(p+vec2(3.119,.582)*noise(p*.837));
        float streak=noise(vec2(x*18.,y*2.828)+ident*4.);
        float m=n+.22*streak-.38*x*x-.32*ease(.781,1.,y);
        float rim=ease(.461,.972,y);
        float a=ease(.373,.577,m+.079*(1.-y));
        op*=a*mix(.681,.571,rim)*ease(.56,.671,world.y);
        vec3 sea=vec3(.031,.282,.393);
        vec3 foam=mix(vec3(.173,.539,.786),vec3(1.823,1.577,1.098),sat(.63*rim+.41*n+.124*(1.-x)));
        col=mix(sea,foam,ease(.464,.904,n+.271*y+.203*streak));
        col*=.932+.21*streak+.168*n;
    }else{
        vec2 q=uv*2.-1.;
        float r=length(q);
        if(r>1.)discard;
        float gleam=exp(-39.2*dot(q+vec2(.364,-.383),q+vec2(.364,-.383)));
        if(surface==DOWN){
            op*=.386*sq(1.-r);
            col=mix(vec3(.369,.813,1.115),vec3(1.694,1.405,1.054),tint.y);
        }else{
            float frame=ease(.6,.991,r);
            col=mix(vec3(.254,.618,.718),vec3(1.818,1.725,1.439),.128+.79*tint.x);
            col+=vec3(2.193,1.59,.805)*(gleam+.335*frame+.521*tint.z);
            op*=mix(.621,1.,tint.y)*(1.-ease(.646,1.02,r));
        }
    }
    result=vec4(col,op);
}
