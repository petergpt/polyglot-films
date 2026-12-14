// Photographic shoulder and small-scale depth-aware contact darkening.
vec3 printCurve(vec3 c){
    c=max(vec3(0.),c);
    vec3 y=c/(.716+.741*c);
    return pow(clamp(y,0.,1.),vec3(.512,.511,.49));
}
vec3 eyePosition(vec2 uv){
    float d=textureLod(zbuf,uv,0.).r;
    float depth=.15/max(.0001,1.-d);
    return vec3((2.*uv-1.-2.*sensor()/size)*vec2(size.x/size.y,1.)/lens(),-1.)*depth;
}
float screenShade(vec2 uv,vec3 pos){
    vec3 n=normalize(cross(dFdx(pos),dFdy(pos)));
    if(-pos.z>14.)return 1.;
    vec2 aspect=vec2(size.y/size.x,1.);
    float occ=0.;
    for(int i=0;i<23;i++){
        float x=(float(i)+.354)/23.;
        float a=2.39996*float(i)+1.384*float(phase);
        vec2 delta=vec2(cos(a),sin(a))*aspect;
        vec2 q=uv+delta*(1.2/size.y+.038*x*x);
        vec3 gap=eyePosition(q)-pos;
        float dist=length(gap);
        float angle=dot(n,gap)/max(.00081,dist);
        occ+=sat(angle-.111)*(1.-ease(.083,.52,dist))*ease(.002,.019,dist);
    }
    return 1.-sat(.048*occ);
}
void main(){
    vec2 uv=local.xy;
    vec3 pos=eyePosition(uv);
    float r=log2(size.y);
    float dof=-pos.z>14.?max(0.,r-9.819):.0;
    vec3 c=textureLod(film,uv,dof).rgb;
    c*=screenShade(uv,pos);
    vec3 small=textureLod(film,uv,r-7.5).rgb;
    vec3 middle=textureLod(film,uv,r-5.8).rgb;
    vec3 big=textureLod(film,uv,r-4.1).rgb;
    c+=.053*max(vec3(0.),small-.943)+.044*max(vec3(0.),middle-.896)+.038*max(vec3(0.),big-.743);
    c*=1.097-.181*dot(uv-.5,uv-.5)*2.;
    vec3 rgb=printCurve(c);
    rgb=mix(vec3(dot(rgb,vec3(.27,.61,.12))),rgb,1.123);
    rgb+=.007*(hash2(gl_FragCoord.xy)-.5);
    result=vec4(rgb,transmittance());
}
