static inline f field(f x,f y);
// The breaker travels up the stone face and peels into aerated fingers.
// Time is absolute throughout, so fragments keep their identities across cuts.
static f impact(void){
    f t=3.f;
    return TAU*(t*.903f+.024f*sinf(t*2.8f)-.137f*smooth(2.86f,3.49f,t)+.081f)*(GEAR/COG)*WR-1.70f;
}
static P sheetpos(f u,f v){
    f t=sec-2.894f-.052f*fabsf(u)+.032f*sinf(5*u+.66f);
    f age=mx(0,t);
    f toe=bump(t,-.363f,-.071f,.369f,.844f);
    f lump=field(u*3.63f-age*1.8f,age*5.847f)-.42f;
    f foam=field(u*16.1f+age*3.62f,age*9.432f)-.5f;
    f shape=1/(1+q4(.567f*u));
    f lift=mx(0,9.7f*age-12.862f*age*age);
    f scallop=.91f+.324f*lump+.18f*foam+.12f*sinf(4.81f*u+1.156f);
    f rise=shape*(.812f*toe+lift*scallop);
    f lip=sinf(v*1.52f);
    f x=impact()-travel+u+v*(age*(1.736f+.68f*u)+lump*.156f);
    x+=lip*sq(v)*(.242f*sinf(4*u+3.4f*sec)+.153f*sinf(1.58f*u));
    f y=.012f+lip*(rise+.283f+.058f*foam);
    f z=-2.276f-1.216f*sq(.51f-v)*2.8f-.74f*sq(1.f-v)+.956f*q4(v);
    z+=.177f*foam*v+.072f*sinf(9.2f*u+.43f*v+8.79f*sec);
    z-=mx(0,-t)*5.0f;
    return V(x,y,z);
}
static void swell(void){
    if(sec<2.43f||sec>4.26f)return;
    int n=231,m=31,start=nv;
    loop(j,m+1)loop(i,n+1){
        f u=(i/(f)n-.5f)*7.331f,v=j/(f)m;
        P p=sheetpos(u,v);
        p.y-=.45f*smooth(2.71f,3.59f,fabsf(u));
        f fr=field(u*3.61f-.44f*v,v*4.812f+.79f*sec)+.37f*field(u*16.22f+v*1.18f,v*6.611f+sec);
        f streak=field(u*14.7f-v*.916f,v*3.1f-sec*1.18f);
        f lace=field(u*22.32f+fr,v*16.6f+1.63f*sec);
        f crest=field(u*3.16f+fr,v*3.3f+sec*1.35f);
        f curl=smooth(.513f,.819f,v+.193f*(fr-.58f)+.128f*(crest-.39f));
        curl+=.67f*sat(1-curl)*smooth(.71f,.895f,streak+.16f*lace-.08f*fr);
        curl+=.27f*sat(1-curl)*smooth(.52f,.87f,lace)*smooth(.11f,.44f,v);
        P water=tint(rgb(0x167383),rgb(0x5fd3bd),v+.36f*(fr-.76f)+.21f*(crest-.33f));
        water+=V(19,21,15)*(streak-.51f);
        P foam=tint(rgb(0xa4ece4),rgb(0xfff8d5),sat(.11f+v*.54f+fr*.34f));
        vertex(p,Z,tint(water,foam,curl),curl>.70f?FOAM:WATER);
    }
    normals(start,n+1,m+1,0);sheet(start,n+1,m+1,0);
    loop(i,620){
        int seed=i*158+23;
        f u=noise(seed)*2.73f,v=.59f+.45f*sqrtf(rng(seed+1));
        P p=sheetpos(u,v);
        p+=V(noise(seed+2)*.118f,noise(seed+3)*.126f,.092f*noise(seed+4));
        p.y-=.52f*smooth(2.f,2.73f,fabsf(u));
        f r=.016f+.066f*q4(rng(seed+5));
        P c=ramp(0xb8ebeb,0xfff5da,.24f+.693f*rng(seed+7));
        egg(p,r*V(1.163f,.863f,1),c,FOAM,9);
    }
    loop(i,92){
        int seed=339+i*734;
        f u=2.39f*noise(seed),r=.005f+.019f*sq(rng(seed+4));
        P a=sheetpos(u,.29f+.38f*rng(seed+5)),b=sheetpos(u+.036f,.5f),c=sheetpos(u-.046f,.65f),d=sheetpos(u,.827f);
        P z=Z*.047f;
        pipe3(a+z,b+z,c+z,d+z,r*.18f,r,V(195,245,232),FOAM,7,4);
    }
}
static P trajectory(int seed,f age){
    f u=1.936f*noise(seed+6);
    f h=(.49f+.516f*sat(1-.148f*u*u));
    f vy=(6.356f+6.611f*rng(seed+2))*h;
    f vx=1.62f+u*1.57f+noise(seed+3)*2.836f;
    f vz=.836f+5.725f*sq(rng(seed+4));
    return V(impact()-travel+u+vx*age,.715f+vy*age-13.918f*age*age,-2.19f+age*vz);
}
static void splash(void){
    if(sec<2.854f||sec>4.3f)return;
    loop(i,932){
        int seed=i*7523+72;
        f age=sec-2.863f-.187f*sq(rng(seed))-.019f*fabsf(noise(seed+6));
        if(age<=0)continue;
        P q=trajectory(seed,age),p=trajectory(seed,age-.002f);
        if(q.y<.021f||(q.z<-1.739f&&q.y<.823f))continue;
        P screenpt=project(q);if(screenpt.x<-.15f*W||screenpt.x>1.126f*W)continue;
        P d=unit(q-p),side=radial(d),crossd=cross(d,side);
        f r=(.0051f+.0204f*sq(rng(seed+5)))*smooth(.016f,.454f,q.y);
        if(q.z>.22f)r*=1.236f;
        f aspect=1.1f+.91f*sat(159.f*length(q-p));
        P color=ramp(0xb3e2e2,0xfff9dc,.24f+.764f*rng(seed+1));
        ell(q,d*(r*aspect),side*r,crossd*r,color,i%7||q.z>-.61f?DROPLET:GLEAM,7+(int)(r*242.f));
        if(i%4==1&&q.y>1.045f&&age<.436f){
            f l=.018f+.092f*sq(rng(seed+88));
            P from=trajectory(seed,mx(0,age-l)),ctrl1=trajectory(seed,mx(0,age-.667f*l)),ctrl2=trajectory(seed,mx(0,age-.333f*l));
            pipe3(from,ctrl1,ctrl2,q,.0031f,.85f*r,color,FOAM,7,5);
        }
        if(i%3==2&&r>.012f){
            P sparkle=q+V(-r*.3,r*.46,r*.80);
            ball(sparkle,.24f*r,SNOW,GLEAM,8);
        }
    }
}
