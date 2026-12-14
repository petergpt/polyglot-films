// Emulsion, optical diffusion, gentle anamorphic flare and shoulder.
uniform sampler2D plate;
uniform sampler2D halation;
uniform vec2 res;
uniform int frame;
out vec4 frag;
float light(vec3 rgb){return sqrt(dot(rgb,vec3(.26,.58,.16)));}
vec3 filterPlate(vec2 uv){
    vec2 s=1./vec2(textureSize(plate,0));
    vec3 c=texture(plate,uv).rgb;
    vec3 a=texture(plate,uv-.5*s).rgb,b=texture(plate,uv+.5*s).rgb;
    vec3 d=texture(plate,uv+.5*vec2(s.x,-s.y)).rgb,e=texture(plate,uv+.5*vec2(-s.x,s.y)).rgb;
    float ca=light(a),cb=light(b),cd=light(d),ce=light(e);
    vec2 dir=vec2(ca+cd-ce-cb,cd+cb-ca-ce);
    float contrast=length(dir);
    dir*=s*1.15/(.001+contrast);
    vec3 aa=.39*c+.305*(texture(plate,uv+dir*.5).rgb+texture(plate,uv-dir*.5).rgb);
    if(res.x<.95*float(textureSize(plate,0).x))aa=mix(aa,.25*(a+b+d+e),.47);
    return mix(c,aa,smoothstep(.03,.2,contrast));
}
vec3 soft(vec2 p,float level){
    vec2 v=.54*exp2(level)/vec2(textureSize(halation,0));
    return .25*(textureLod(halation,p+v,level).rgb+textureLod(halation,p-v,level).rgb+
    textureLod(halation,p+vec2(-v.x,v.y),level).rgb+textureLod(halation,p+vec2(v.x,-v.y),level).rgb);
}
vec3 lens(vec2 p){
    float k=log2(max(res.y/1080.,.125));
    vec3 g=soft(p,max(0.,1.3+k))*.041+soft(p,max(0.,3.+k))*.055+soft(p,max(0.,4.7+k))*.078+soft(p,max(0.,6.35+k))*.066;
    vec3 line=vec3(0.);
    for(int i=0;i<7;i++){
        float r=float(i);
        vec2 a=vec2(.002*exp2(.78*r),0.);
        line+=(textureLod(halation,p+a,max(0.,k+1.1+.28*r)).rgb+textureLod(halation,p-a,max(0.,k+1.1+.28*r)).rgb)*(.0024-.00029*r);
    }
    return g+line*vec3(.69,.94,1.22);
}
vec3 curve(vec3 x){
    // Lower-toe and highlights have a shared chromatic response.
    vec3 v=(x*(2.51*x+.03))/(x*(2.43*x+.59)+.14);
    float peak=max(max(x.r,x.g),x.b);
    v=mix(v,vec3(1.),.13*smoothstep(1.0,9.0,peak));
    return clamp(v,0.,1.);
}
void main(){
    vec2 p=gl_FragCoord.xy/res;
    p.y=1.-p.y;
    vec2 q=p-.5;
    if(frame==0){frag=vec4(0.); return;}
    vec4 base=texture(plate,p);
    float alpha=frame>=47?1.:base.a;
    if(alpha<.001){frag=vec4(0.);return;}
    vec3 c=alpha<.999?base.rgb/alpha:filterPlate(p);
    c+=lens(p);
    c*=1.035-.72*dot(q,q);
    c=pow(curve(c),vec3(1./2.2));
    float grain=fract(52.982*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))+float(frame)*.7131))-.5;
    frag=vec4(c+(.014-.004*c.g)*grain,alpha);
}
