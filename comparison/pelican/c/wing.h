// A continuum from the leading edge of the arm to independent flight tips.
// Chord order runs from the longest primary to the innermost secondary.
static P spline(const P *p,int n,f u){
    f z=sat(u)*(n-1);int i=(int)z;
    if(i==n-1)return p[i];
    return cat(p[i?i-1:i],p[i],p[i+1],p[mini(i+2,n-1)],z-i);
}
static f sweep(int s,f u,f v){
    f t=sec-(s>0?.029f:-.011f)-.094f*(1.f-u)*v;
    return bump(t,2.958f,3.544f,3.904f+.042f*u,4.687f);
}
static P edge_of_wing(int s,f u,f v){
    P folded[]={
        V(-1.700,2.211,.288),V(-1.663,2.115,.338),V(-1.586,2.014,.390),V(-1.445,1.913,.438),
        V(-1.266,1.832,.482),V(-1.064,1.779,.503),V(-.871,1.731,.541),V(-.641,1.729,.509),V(-.436,1.772,.464),V(-.245,1.873,.476)};
    P out[]={
        V(-1.426,2.977,2.318),V(-1.853,2.837,2.218),V(-2.049,2.595,1.958),V(-2.117,2.262,1.755),
        V(-2.050,1.942,1.516),V(-1.855,1.752,1.328),V(-1.568,1.618,1.195),V(-1.205,1.578,.991),V(-.754,1.615,.82),V(-.328,1.763,.603)};
    P raised[]={
        V(.131,4.122,2.016),V(-.345,4.15,1.944),V(-.877,4.026,1.822),V(-1.276,3.825,1.663),
        V(-1.522,3.566,1.572),V(-1.636,3.199,1.358),V(-1.559,2.815,1.223),V(-1.279,2.431,1.103),V(-.933,2.133,.891),V(-.472,1.959,.671)};
    f w=sweep(s,u,v);
    P f0=spline(folded,LEN(folded),u),f1=spline(s==1?out:raised,LEN(out),u),d=tint(f0,f1,w);
    d.y+=w*(1-.51f*u)*(.15f*sinf(10*sec-.7f*s-3.4f*u)+.048f*sinf(25*sec-6*u));
    d.x+=w*sq(1-u)*(.14f*cosf(10*sec-.7f*s-3*u));
    d.z+=.034f*sinf(phase+3*u)+.082f*w*sinf(7*sec+5*u);
    return d*V(1,1,s);
}
static P leading(int s,f u){
    P f0[]={V(-.711,2.263,.48),V(-.493,2.35,.421),V(-.25,2.361,.396),V(-.004,2.294,.373),V(.146,2.127,.364)};
    P n[]={V(-.895,2.637,1.558),V(-.666,2.553,1.265),V(-.493,2.396,.955),V(-.191,2.315,.644),V(.145,2.101,.346)};
    P f1[]={V(-.362,3.242,1.605),V(-.432,2.985,1.248),V(-.487,2.605,.921),V(-.236,2.369,.675),V(.143,2.143,.35)};
    f w=sweep(s,u,0);
    P d=tint(spline(f0,LEN(f0),u),spline(s==1?n:f1,LEN(n),u),w);
    d.y+=w*(1-u)*.064f*sinf(10*sec-.7f*s);
    return d*V(1,1,s);
}
static P vane_normal(int s,f w){
    return unit(tint(V(-.045,.03,s),s>0?V(.46,.12,1):V(.12,-.42,-1),w));
}
static P wingpoint(int s,f u,f v){
    P a=leading(s,u),b=edge_of_wing(s,u,v);
    f w=sweep(s,u,v),arch=sinf(PI*v);
    return tint(a,b,v)+arch*(vane_normal(s,w)*(.105f-.024f*u)+Y*(.031f+.028f*w));
}
// Flexible volumetric vanes with a convex rachis, asymmetric tips and
// overlapping edges. The fine surface lines are locked to individual vanes.
static void vane(P a,P b,P c,P d,P side,P face,f width,f thickness,int kind,int seed,f strength){
    int root=nv;
    int nl=kind==0?37:kind==1?24:12,nc=kind<2?24:12;
    int dark=kind==0;
    P base=dark?rgb(0x677383):kind==1?rgb(0xb5bece):rgb(0xd4d7d7);
    P tip=dark?ramp(0x142038,0x30405b,rng(seed)):ramp(0xf6f6ed,0xfffae4,rng(seed));
    for(int i=0;i<=nl;i++){
        f u=smooth(0,1,i/(f)nl);
        P p=bez(a,b,c,d,u),t=unit(bezdir(a,b,c,d,u)),w=orth(side,t),h=cross(t,w);
        if(dot(h,face)<0)h=-h;
        f shape=.004f+sqrtf(sat(4*u*(1-u)))*(.78f+.47f*u);
        if(dark)shape*=1.f+.13f*(1-strength)-.535f*strength*smooth(.52f,.883f,u);
        loop(j,nc){
            f th=TAU*j/nc,x=cosf(th),y=sinf(th);
            f ridge=q8(sat(fabsf(y))),twist=.22f*(u-.45f);
            f split=.661f+.202f*rng(seed+83);
            f part=1.f-.153f*sq(sat(1-53*fabsf(u-split)))*sq(x)*sat(1+x*noise(seed));
            f ww=width*shape*(1+.125f*x)*part;
            P off=w*(x*ww)+h*(thickness*shape*(y+.32f*ridge+.33f*x)+twist*ww*x);
            P col=tint(base,tip,smooth(.08f,.74f,u));
            f grainline=sinf(154.f*u-5.41f*fabsf(x)+seed*.231f);
            col*=1.f-.146f*sq(x)+.023f*ridge+.013f*grainline;
            if(kind<2)col+=V(6,5,3)*q8(ridge)*smooth(1,.72f,u);
            if(dark){
                col+=V(2,5,8)*(y*y)+V(34,30,24)*q8(ridge)*smooth(1.f,.65f,u);
                col=tint(col,rgb(0x484a57),.27f*smooth(.8f,1.f,u));
            }
            P v=p+off+t*(sq(x)*width*shape*.134f);
            vertex(v,unit(off),col,PLUME);
        }
    }
    normals(root,nc,nl+1,1);sheet(root,nc,nl+1,1);
}
static void wing(int s){
    f w=sweep(s,.41f,.5);
    P root=leading(s,1),elbow=leading(s,.57);
    P normal=vane_normal(s,w);
    // A thick leading cuff and arch of the arm.
    Ring ridge[13];
    loop(i,13){
        f u=sat((i-1)*.1f);
        P center=leading(s,u);
        P t=unit(leading(s,sat(u+.021f))-leading(s,sat(u-.021f)));
        P outer=orth(normal,t),side=unit(cross(t,outer));
        f radius=.116f+.046f*sinf(.94f*PI*u);
        if(i==0){center-=t*.137f;radius=.012f;}
        if(i==12){center+=t*.05f;radius=.026f;}
        P skin=tint(SNOW,IVORY,.46f+.43f*u);
        ridge[i]=(Ring){center+normal*.011f,side*(radius*.80f),outer*(radius*.763f),skin};
    }
    shell(ridge,LEN(ridge),3,22,PLUME);
    int start=nv;
    loop(i,18)loop(j,35){
        f chord=(i/17.f)*.671f,along=j/34.f;
        P p=wingpoint(s,along,chord)-.016f*normal;
        vertex(p,normal,tint(IVORY,DOVE,chord),PLUME);
    }
    normals(start,35,18,0);sheet(start,35,18,0);
    // Primaries first. Several tiers of shortening coverts roll over them.
    int counts[5]={20,18,16,14,10};
    f end[5]={1,.698,.49,.309,.19};
    f radius[5]={.080,.082,.081,.082,.068};
    loop(layer,5){
        int n=counts[layer];
        loop(i,n){
            int seed=207+67*i+500*layer+s*13;
            f u=sat((i+.34f*(layer%2))/(f)(n-1));
            f ext=end[layer]+noise(seed)*.024f;
            f opening=sweep(s,u,ext);
            int dark=!layer&&i<9;
            if(dark)ext+=opening*(.041f*noise(seed+41)+.033f*(i%2));
            if(layer==1)ext-=(.074f+.113f*opening)*(1-u);
            P outward=vane_normal(s,opening);
            if(s<0)outward=-outward;
            f raised=layer*.024f;
            P a=leading(s,u)+outward*raised;
            P tip=wingpoint(s,u,ext)+outward*raised;
            tip+=Y*(.016f*noise(seed+281)+.028f*opening*sinf(23*sec-.612f*i-layer*.42f));
            tip+=outward*(.008f*noise(seed+2051));
            P b=wingpoint(s,u,ext*.346f)+outward*(raised+.016f);
            P c=wingpoint(s,u,ext*.694f)+outward*(raised+.016f);
            P side=wingpoint(s,sat(u+.035f),ext)-wingpoint(s,sat(u-.035f),ext);
            P axis=unit(tip-a);
            P pad=unit(cross(outward,axis));
            if(dot(side,pad)<0)pad=-pad;
            side=unit(orth(side,axis)+pad*1.36f);
            f width=radius[layer]*(.91f+rng(seed+107)*.154f)*(1.f+opening*(layer==0?.69f:layer==1?.49f:.26f));
            if(layer==4)a+=axis*(-.065f);
            vane(a,b,c,tip,side,outward,width,(layer<2?.025f:.032f),dark?0:layer==0?1:2,seed,opening);
        }
    }
    // Shingled shoulder cape, pulled taut over the humerus.
    loop(j,14){
        f u=j/13.f;
        P seed=tint(root,elbow,u);
        P a=seed+Y*(.015f+.098f*sinf(3.14f*u))+normal*.097f;
        P d=wingpoint(s,sat(1.f-u*.52f-.064f),.295f+.041f*noise(j))+normal*.106f;
        P mid=tint(a,d,.45f)+normal*(.063f+.016f*rng(j+72));
        P b=tint(a,mid,.761f)+Y*.026f,c=tint(mid,d,.39f);
        quill(a,b,c,d,Y+.104f*X,normal,.072f,.032f,SNOW,IVORY,PLUME,9);
    }
}
static void wings(void){wing(-1);wing(1);}
