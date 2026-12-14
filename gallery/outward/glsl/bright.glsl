uniform sampler2D plate;
uniform vec2 res;
out vec4 frag;
void main(){
    vec2 p=gl_FragCoord.xy/res;
    vec2 v=.25/res;
    vec3 c=(texture(plate,p+v).rgb+texture(plate,p-v).rgb+texture(plate,p+vec2(v.x,-v.y)).rgb+texture(plate,p+vec2(-v.x,v.y)).rgb)*.25;
    float l=max(max(c.r,c.g),c.b);
    frag=vec4(c*smoothstep(.22,1.5,l),1.);
}
