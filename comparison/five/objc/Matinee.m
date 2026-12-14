// Monsoon Matinee. Wet enamel, hammered brass and a hundred metres of bulbs.
#import "Enamel.h"

static float t;
static const float roadH=546;
static const float F=1210;
static const float eyeHeight=.431f;
static float groundAt(float x){
    return 579+19*ss(839,965,x)+145*ss(821,1940,x)+112*ss(697,85,x)+27*ss(661,449,x);
}
static void lattice(float x,float y,float w,float h,int c){
    for(float z=-h;z<w;z+=14){
        float start0=fmaxf(0,-z),end0=fminf(h,w-z);
        segment(p(x+z+start0,y+start0),p(x+z+end0,y+end0),c,1.1);
        segment(p(x+z+start0,y+h-start0),p(x+z+end0,y+h-end0),c,1.1);
    }
}
static void arch(float x,float y,float w,float h){
    start(p(x,y));add(p(x,y-h+w*.5));
    bend(p(x,y-h-w*.17),p(x+w,y-h-w*.17),p(x+w,y-h+w*.5));
    add(p(x+w,y));join();
}
static void palm(float x,float y,float h,float wind,int color){
    cairo_save(g);cairo_translate(g,x,y);cairo_scale(g,h/420.f,h/420.f);
    P crown=p(wind,-420);
    start(p(-10,0));bend(p(-3,-104),p(wind-58,-270),crown-p(6,0));
    add(crown+p(5,3));bend(p(wind-39,-247),p(13,-120),p(11,0));join();fill(color);
    for(int j=0;j<11;j++){
        float a=(j*.53f)-PI;
        float v=122+79*rnd(j+62);
        P tangent=p(cosf(a),sinf(a)*.77f);
        P b=crown+tangent*v*.63f+p(18,-62);
        P c=crown+tangent*v+p(5,44+51*rnd(j+52));
        start(crown);bend(b,b,c);line(color,4.4);
        for(int k=0;k<33;k++){
            float u=k/33.f;
            P s=bez(crown,b,b,c,u);
            P target=s+p(tangent.x*(28+15*rnd(k)),32+49*rnd(k*113+j))*(1-u*.72f);
            start(s-p(2,0));bend(s+p(12*tangent.x,4),target-p(8,27),target);add(s+p(5,-1));fill(color);
        }
    }
    cairo_restore(g);
}
static void skyline(){
    rect(0,0,1920,1080);blend3(p(0,0),p(0,777),0x142948,0x6597b4,0x8877a1,.59f);
    gloss(p(802,423),535,0xaccad8,.48);
    for(int i=0;i<17;i++){
        uint32_t k=41*i+3542;
        float x=366+i*61,y=215+211*rnd(k),w=35+99*rnd(k+1);
        C wall=mix(rgb(36,68,98),rgb(89,127,158),rnd(k+2));
        rect(x,y,w,660-y);fillC(wall,.86);
        rect(x+7,y-23,w*.57,23);fillC(wall,.74);
        trace(p(x+25,y+1),p(x+25,y-53),wall,2,1);
        for(int j=0;j<10;j++)for(int l=0;l<4;l++){
            rect(x+6+l*w*.237,y+8+j*21,w*.135,12);
            if(rnd(k+j*14+l+691)>.815)wash(0xffd493,.87);
            else wash(0x0f2648,.37);
        }
    }
    palm(670,585,301,41,0x2a506a);palm(922,569,385,30,0x244560);
    rect(0,208,1250,423);
    cairo_pattern_t *haze=cairo_pattern_create_linear(0,234,0,629);
    stop(haze,0,rgb(136,171,199),0);stop(haze,1,rgb(136,179,201),.86);
    cairo_set_source(g,haze);cairo_fill(g);cairo_pattern_destroy(haze);
    for(int i=0;i<11;i++){
        float x=500+i*51;
        float y=433+33*rnd(41+i);
        box(x,y,54,175,0x35546c);
        for(int j=0;j<3;j++){
            float Y=y+11+41*j;
            rect(x+6,Y,18,30);shade(p(x,Y),p(x,Y+30),0x193851,0x60809a);
            rect(x+29,Y,14,30);shade(p(x,Y),p(x,Y+30),0xfeb169,0x81424c);
            gloss(p(x+37,Y),15,0xf9a767,.57);
        }
        box(x-2,y-2,54,5,0x263f59);
    }
    gloss(p(795,549),257,0x9cc6db,.66f);
}
static void powerlines(){
    for(int i=0;i<9;i++){
        float y=-31+i*21;
        start(p(-40,y));
        bend(p(270,y+45),p(526,286+4*i),p(624,293+5*i));
        bend(p(779,301+9*i),p(867,207+9*i),p(1200,114+9*i));
        rim(0x091726,i%3?1.15:3.8,.83);
    }
    for(int i=0;i<4;i++){
        start(p(32,-80+i*18));
        bend(p(623,411+i*11),p(847,287+i*11),p(1296,-125+i*9));
        rim(0x142239,i?1.8:5.7,.95);
    }
    segment(p(607,205),p(617,618),0x12263a,11);
    for(int j=0;j<3;j++){
        box(557,259+j*23,110,7,0x122131);
        for(int l=0;l<5;l++){
            box(563+l*21,246+j*23,5,17,0x202838);
            bead(p(565+l*21,251+j*23),6,3,0x364858);
        }
    }
}
static void vendor(float x,float y,float s,int coat,int umbrella){
    int pose=(int)(x*.77f)%5;
    cairo_save(g);cairo_translate(g,x,y);cairo_scale(g,s,s);
    int face=0x6e4334;
    segment(p(-7,-40),p(-9,-4),0x191928,9);
    segment(p(8,-41),p(10,-3),0x201828,8);
    bead(p(-12,-2),9,2.7,0x171621);bead(p(8,-2),8,2.7,0x171621);
    float sway=1.9f*sinf(1.78*t+x*.61f);
    cairo_translate(g,sway*.48,0);
    cairo_rotate(g,.016*sinf(t*2.15+x));
    if(pose<2){
        start(p(-7,-84));bend(p(-16,-68),p(-12,-53),p(-25,-9));add(p(18,-7));add(p(17,-45));
        add(p(7,-82));join();shade(p(-21,-55),p(12,-55),coat,0x121326);
        start(p(-15,-23));bend(p(-8,-59),p(7,-66),p(11,-75));rim(0xeda765,2,.54);
    }
    start(p(-14,-77));bend(p(-7,-86),p(12,-85),p(16,-71));add(p(20,-28));add(p(-18,-30));join();
    shade(p(-18,-55),p(17,-54),coat,0x14152a);
    oval(p(-1,-91),9,12);fill(face);
    start(p(-10,-88));bend(p(-19,-103),p(6,-113),p(9,-89));bend(p(5,-94),p(0,-100),p(-10,-88));fill(0x0b1321);
    segment(p(-15,-74),p(-21,-53),coat,8);segment(p(-21,-53),p(-8,-64),face,5);
    trace(p(13,-76),p(17,-49),hex(coat),8,1);
    segment(p(17,-50),p(15,-39),face,5);
    if(umbrella){
        segment(p(-4,-61),p(-4,-122),0x352330,2);
        start(p(-50,-102));bend(p(-36,-142),p(29,-145),p(44,-110));
        for(int j=4;j>=1;j--){
            P v=p(-50+23.5*j,-102-2*j);
            bend(v+p(-11,-8),v+p(-16,-8),v+p(-23.5,2));
        }
        shade(p(-38,-120),p(18,-111),umbrella,0x111526);
        for(int j=0;j<4;j++){
            start(p(-4,-133));bend(p(6*j-27,-130),p(-50+23*j,-118),p(-50+23*j,-102-2*j));
            rim(0xffccaa,.96,.53);
        }
        start(p(-50,-102));bend(p(-36,-142),p(29,-145),p(44,-110));rim(0xb3dbec,1.7,.77);
    }
    cairo_restore(g);
}
static void market(){
    for(int j=4;j>=0;j--){
        float x=j*123;
        float y=28+73*j+31*rnd(302+j);
        C wall=mix(hex(0x102137),hex(0x36506e),j*.23f);
        rect(x-11,y,167,651-y);fillC(wall,1);
        for(int i=0;i<4;i++){
            float Y=y+i*83;
            box(x-17,Y,157,8,0x102034);
            for(int k=0;k<3;k++){
                float X=x+44*k;
                arch(X,Y+73,34,56);fill(0x0f2135);
                arch(X+3,Y+73,28,51);
                if(rnd(j*545+i*48+k)>.68)shade(p(X,Y+32),p(X,Y+63),0xffd288,0x7c3834);
                else shade(p(X,Y+21),p(X,Y+66),0x314a65,0x182839);
                for(int z=0;z<3;z++)box(X+5+9*z,Y+37,2.5,38,0x142135);
            }
            for(int l=0;l<21;l++)box(x-7+l*7,Y+58,2,21,0x0a1b2d);
            box(x-16,Y+56,156,4,0x182538);
            box(x-20,Y+77,154,7,0x0e192c);
        }
        start(p(x-22,y));add(p(x+69,y-23));add(p(x+148,y));line(0x0d1926,11);
        box(x+37,y-47,63,27,0x172337);
        bead(p(x+68,y-48),31,7,0x24354a);
        segment(p(x+119,y-85),p(x+119,y+5),0x182336,2.4);
        segment(p(x+83,y-80),p(x+143,y-80),0x182336,2.1);
    }
    palm(468,601,493,-53,0x0d2033);
    for(int j=0;j<4;j++){
        float X=548-j*175,s=.5+j*.26;
        float Y=576+18*j;
        int hue[]={0x148090,0xe79941,0x8e3044,0x087381};
        int tone[]={0x194259,0x763644,0x4a2237,0x103948};
        cairo_save(g);
        cairo_translate(g,X,Y);cairo_scale(g,s,s);
        rect(-138,-187,255,223);shade(p(0,-184),p(0,25),0x56222f,0x0f1323);
        for(int k=0;k<19;k++){
            float x=-132+k*14;
            start(p(x,-156));add(p(x+7,-60));rim(0x1b1821,2,.8);
            for(int m=0;m<8;m++){
                P v=p(x+5*rnd(k*451+m),-163+12*m+8*rnd(k*151+m));
                spot(v,6.1f,((m+k)%4)?0xd88419:0xce3c24);
                spot(v-p(1,1),3.3,0xfccc3f);
            }
        }
        for(int i=0;i<3;i++){
            float x=-105+88*i;
            segment(p(x,-172),p(x,-108),0x382430,1.6);
            spot(p(x,-102),7,0xffefac);gloss(p(x,-101),66,0xffa13d,.76);spot(p(x,-103),4.8,0xfff7d9);
        }
        vendor(-22,-1,1.31,0x885237,0);
        box(-147,-47,268,77,0x242032);
        box(-145,-46,265,5,0xc1683e);
        for(int m=0;m<4;m++){
            float u=-114+65*m;
            for(int z=0;z<45;z++){
                float v=(rnd(4312+32*m+z)-.5)*54;
                P pos=p(u+v,-45-rnd(z+513*m)*(25-fabsf(v)*.59));
                spot(pos,5.5,m%2?0x9c4f0d:0x84700f);
                spot(pos-p(1,1),4,m%2?0xffa829:0xbbb932);
                spot(pos-p(2,2),1.6,0xffdd7d);
            }
            for(int z=0;z<3;z++)box(u-31,-43+12*z,60,10,0x59332d);
            box(u-31,-44,5,42,0x86523a);box(u+22,-44,6,41,0x6d453b);
        }
        segment(p(-139,30),p(-147,-236),0x181729,6);
        segment(p(118,29),p(124,-176),0x151527,6);
        for(int k=0;k<15;k++){
            P a=p(-180+k*20,-244+k*1.1f),b=a+p(20,1.1f);
            P c=p(-172+k*22,-163+11*sinf(k*.25f));
            P d=p(c.x+22,-163+11*sinf((k+1)*.25f));
            int primary=k%3?hue[j]:0xc87c68,sub=k%3?tone[j]:0x593848;
            corners(a,b,d,c);shade(a,c,sub,primary);
            start(c);add(d);bend(d+p(0,29),c+p(0,28),c);shade(c,c+p(0,20),primary,sub);
            trace(c,d,hex(0xffdda1),1.6,.57);
            trace(a,c,hex(0xc9c7ae),1.53,.26);
        }
        cairo_restore(g);
    }

}

static void streetlamp(P base,float scale){
    cairo_save(g);cairo_translate(g,base.x,base.y);cairo_scale(g,scale,scale);
    rect(-9,-352,18,355);shade(p(-9,-221),p(8,-220),0x1d2431,0x060c18);
    for(int j=0;j<4;j++)box(-17-j*2,-51+14*j,34+j*4,13,0x111729);
    start(p(0,-286));bend(p(31,-279),p(33,-354),p(93,-343));line(0x111928,5);
    start(p(-8,-348));bend(p(19,-347),p(70,-370),p(96,-344));line(0x101523,8);
    start(p(63,-341));bend(p(73,-331),p(94,-357),p(110,-344));line(0x161921,6);
    bead(p(93,-335),36,9,0x121928);
    bead(p(93,-329),25,5,0xffce83);
    gloss(p(93,-328),94,0xffad59,.83);
    bead(p(93,-329),16,3.8,0xfff5db);
    cairo_restore(g);
}
static void decoMotif(P center,float r){
    cairo_save(g);cairo_translate(g,center.x,center.y);cairo_scale(g,r,r);
    circle(p(0,0),1);shade(p(-.35,-1),p(.6,.9),0xf4b552,0x682641);
    spot(p(0,0),.896,0x401830);
    for(int i=0;i<21;i++){
        cairo_save(g);cairo_rotate(g,TAU*i/21);
        start(p(-.05,-.21));add(p(-.091,-.66));add(p(0,-.86));add(p(.091,-.66));add(p(.04,-.21));
        fill(i%2?0xc26138:0xfab94f);
        circle(p(0,-.65),.035);fill(0xffdb80);
        cairo_restore(g);
    }
    circle(p(0,0),.306);fill(0x1c686a);
    circle(p(0,0),.237);line(0xf8bd5b,.036);
    spot(p(0,0),.146,0xffe68b);
    cairo_restore(g);
}
static void screenprint(float x,float y,float w,float h,int flip){
    rect(x-6,y-6,w+12,h+12);fill(0x351e2d);
    rect(x,y,w,h);blend3(p(x,y),p(x+w,y+h),0xffae44,0xb53337,0x232243,.58);
    cairo_save(g);rect(x,y,w,h);cairo_clip(g);
    cairo_translate(g,x+(flip?w:0),y);cairo_scale(g,(flip?-1:1)*w/100.f,h/160.f);
    for(int i=0;i<21;i++){
        start(p(60,60));add(p(60,60)+dir(i*TAU/21)*141);add(p(60,60)+dir((i+.34f)*TAU/21)*141);wash(0xffbc41,.31);
    }
    spot(p(52,52),29,0xffd980);spot(p(56,53),22,0x782435);
    spot(p(41,66),9,0x121c34);
    start(p(42,71));bend(p(12,82),p(59,106),p(4,140));add(p(95,151));bend(p(15,96),p(62,80),p(42,71));fill(0x212137);
    start(p(34,79));bend(p(16,65),p(15,51),p(37,41));line(0x142538,5);
    start(p(46,76));bend(p(66,69),p(72,51),p(76,41));line(0x142538,4);
    start(p(7,120));bend(p(66,89),p(35,86),p(106,67));line(0x077b78,9);
    cairo_restore(g);
    rect(x,y,w,h);line(0xfeb469,3.2);
}
static void palace(){
    corners(p(995,127),p(1920,-85),p(1920,718),p(995,605));shade(p(1130,0),p(1402,706),0x17425c,0x592d3e);
    for(int j=0;j<14;j++){
        float x=996+j*72;
        float h=135-.27*(x-996);
        rect(x,h,62,558-h);shade(p(x,h),p(x+62,h),0x9e6852,0x193451);
        for(int k=0;k<3;k++){
            box(x+9+k*18,h+9,9,287,0x172437);
            box(x+10+k*18,h+10,2.4,275,0xce7250);
        }
    }
    for(int i=0;i<4;i++){
        segment(p(997,125+13*i),p(1960,-105+13*i),0xb97453,6);
        segment(p(997,128+13*i),p(1960,-102+13*i),0x2e2538,2);
    }
    // A pair of stepped Art Deco fins and the backlit fan above the doors.
    for(int i=0;i<2;i++){
        float x=1084+697*i,y=73-136*i,s=.76+.4*i;
        cairo_save(g);cairo_translate(g,x,y);cairo_scale(g,s,s);
        for(int j=0;j<4;j++){
            float extent=105-j*22;
            rect(-extent,-j*44,2*extent,389+44*j);blend3(p(-extent,0),p(extent,0),0x824033,0xe9a561,0x372538,.31);
            segment(p(-extent,-j*44),p(-extent,286),0xf18b51,2.6);
            segment(p(extent,-j*44),p(extent,307),0x56293a,4.2);
        }
        for(int j=-2;j<=2;j++){
            rect(j*13-4,-142+18*abs(j),8,409);fill(0x601e32);
            box(j*13-1,-135+18*abs(j),3.6,401,0xff9a4f);
        }
        gloss(p(0,113),161,0xff733a,.36);
        decoMotif(p(-2,164),45);
        cairo_restore(g);
    }
    arch(1210,342,443,524);shade(p(1210,45),p(1653,260),0xf5ae64,0x6b2c38);
    arch(1233,328,399,477);fill(0x113745);
    lattice(1249,12,362,267,0x78523d);
    for(int i=0;i<17;i++){
        float a=i*PI/16+PI;
        P o=p(1430,197);
        segment(o,o+dir(a)*191,0xe89553,7);
    }
    for(int j=0;j<4;j++){
        circle(p(1430,197),135+j*14);rim(0xffb655,3,.91);
    }
    decoMotif(p(1430,167),112);
    gloss(p(1426,169),188,0xffb356,.29);
    corners(p(978,438),p(1927,336),p(1927,703),p(978,599));shade(p(1176,402),p(1283,687),0xa65438,0x46192d);
    for(int j=0;j<11;j++){
        float x=1017+j*55+j*j*3;
        float h=603+.104*(x-1017);
        float w=45+j*6;
        float top=430-.044*(x-1017);
        if(j==2||j==6||j==9){
            screenprint(x+2,top+30,w-3,h-top-54,j%2);continue;
        }
        rect(x,top,w,h-top);blend3(p(x,top),p(x+w,h),0xffd580,0xbe602e,0x551e2a,.61);
        for(int z=0;z<4;z++)box(x+z*w*.32,top,2,h-top,0x5d2d27);
        for(int z=0;z<5;z++)box(x,top+z*16,w,2.5,0x532123);
        box(x,top+72,w,5,0xe29650);
        box(x,h-31,w,4,0xca8042);
        box(x+w*.43,h-71,3,21,0xfbc66f);box(x+w*.56,h-71,3,21,0xfbc66f);
        float d=w*.192f;
        rect(x-d,top-15,d,h-top+17);blend3(p(x-d,top),p(x,top),0x471c2d,0xb55d37,0x481b26,.48);
        blurOval(p(x+w*.5,top+18),w*1.25,114,0xffb634,.52);
    }
    for(int j=0;j<4;j++){
        float s=j*8;
        corners(p(962-s,592+s*.65),p(1946,686+s),p(1946,698+s),p(962-s,598+s*.71));fill(0x482234);
        segment(p(962-s,592+s*.65),p(1946,686+s),0xa76545,2);
    }

}
finline P fascia(float u,float d){
    float z=sinf(PI*sat(u)*.84f);
    float x=948+1053*u-103*z;
    float y=318-166*u+33*cosf(PI*sat(u))+(105+91*u)*d;
    return p(x,y);
}
static void marquee(){
    // Recessed ceiling panels converge behind a scalloped projecting marquee.
    corners(p(941,446),p(1990,307),p(1984,398),p(1052,497));shade(p(1317,337),p(1366,494),0x39162a,0x992e2f);
    for(int j=0;j<4;j++){
        segment(p(972+j*23,457+j*10),p(1946,315+j*24),0x211825,10);
        for(int i=0;i<21;i++){
            float x=1010+j*19+i*54;
            float y=449-.145*(x-1010)+17*j;
            bead(p(x,y),6+j,3+j,0xffcb74);gloss(p(x,y),24,0xfba340,.56);
        }
    }
    P a=fascia(-.01,-.02),b=fascia(1,-.02),c=fascia(1,1),d=fascia(-.01,1);
    start(a);for(int i=0;i<=40;i++)add(fascia(i*.025,-.04));
    add(c);for(int i=40;i>=0;i--)add(fascia(i*.025,1.013));add(d);join();
    blend3(a,b,0x38172c,0x9c262a,0x43182a,.51);
    for(int i=0;i<3;i++){
        float q=.31f+.19f*i;
        start(fascia(0,q));
        for(int j=1;j<=75;j++)add(fascia(j/75.f,q));
        line(i==1?0x5c1b29:0x9b432d,18);
    }
    for(int j=0;j<78;j++){
        P a=fascia(j/78.f,.202),b=fascia((j+.65)/78.f,.249),c=fascia(j/78.f,.764);
        start(a);add(b);add(c);add(a+p(-4,12));join();wash(j%2?0x783127:0x591e2c,.82);
    }
    for(int j=0;j<7;j++){
        float offs[]={-.062,-.011,.177,.242,.719,.82,1.006};
        int col[]={0xffb161,0xff634c,0xff4336,0xc78043,0xf39d46,0xe74b32,0xf69541};
        start(fascia(0,offs[j]));
        for(int i=1;i<=60;i++)add(fascia(i/60.f,offs[j]));
        line(col[j],j%2?5.2:3.2);
    }
    for(int j=0;j<2;j++){
        start(fascia(0,.391+.16*j));
        for(int i=1;i<=60;i++)add(fascia(i/60.f,.391+.16*j));
        line(j?0xffae42:0xe66e3a,3.2);
    }
    decoMotif(fascia(.58,.488),81);
    for(int i=0;i<2;i++){
        float u=i?.818:.265;
        P c=fascia(u,.467);
        float r=i?39:27;
        decoMotif(c,r);
        for(int k=0;k<3;k++){
            segment(c+p(r+6,-7+5*k),c+p(76-9*k,-22+6*k),0xfbc366,2.4);
            segment(c+p(-r-6,-3+5*k),c+p(-79+8*k,6+6*k),0xfbc366,2.4);
        }
    }
}
static void bystanders(){
    vendor(392,650,1.21,0x8b233e,0xae3536);
    vendor(531,630,.97,0x213c54,0x1d4368);
    vendor(79,676,1.51,0x743c29,0x543358);
    float xs[]={1013,1056,1183,1252,1330,1373,1409,1653,1703,1849};
    for(int i=0;i<10;i++){
        float x=xs[i];
        float y=599+(x-1017)*.106;
        int coats[]={0x372c40,0x234359,0x7e2131,0x8e5144,0x31716e};
        vendor(x,y,(.74+(x-1067)*.00084)*(.84+.23*rnd(i+513)),coats[i%5],i%4?0:0x342438);
    }
    vendor(1527,672,1.31,0x155561,0x194963);
    vendor(1785,706,1.58,0xbe3e28,0x7f2433);
    for(int j=0;j<11;j++){
        float x=561+34*j+11*rnd(521+j);
        float h=581+9*rnd(301+j);
        vendor(x,h,.42+(.36f*rnd(184+j)),j%2?0x254156:0x202437,j%2?0x374458:0);
    }
    gloss(p(741,558),156,0x7199bb,.66);
}
static void chasing(){
    for(int j=0;j<2;j++){
        for(int i=0;i<62;i++){
            float u=i/61.f;
            P a=fascia(u,j?.915:.074);
            float r=3.5+2.9*u;
            float q=cosf(TAU*(i*.087f-t*1.17f+j*.53f));
            float bright=.17+.83*ss(-.22,.68,q);
            circle(a,r+2);fill(0x4c2125);
            circle(a,r);fillC(mix(rgb(196,72,22),rgb(255,247,161),bright),1);
            circle(a,r*.53);wash(0xfff8dc,bright);
            gloss(a,r*6.4,0xff9329,bright*.61);
            if(q>.6)spot(a,r*.41,0xffffdf);
        }
    }
    for(int i=0;i<24;i++){
        float a=TAU*i/24.f;
        P c=fascia(.58,.488)+dir(a)*74.2f;
        spot(c,2.9,0xffc35e);gloss(c,12,0xff9534,.58);
    }
}
static Painting street;
static void scenery(Frame f){
    if(street.data)return;
    float firstTime=t;t=0;
    street=blank(f);begin(street);
    skyline();
    corners(p(0,578),p(701,596),p(513,690),p(0,748));
    shade(p(0,574),p(0,713),0x121925,0x37475c);
    corners(p(885,575),p(1921,565),p(1921,781),p(994,651));fill(0x242334);
    for(int i=0;i<29;i++){
        float x=i*69;
        float h=groundAt(x);
        trace(p(x,h),p(x+(892-x)*.19,h-49),hex(0x849bb0),1.7,.51);
    }
    market();powerlines();
    palace();marquee();streetlamp(p(508,665),1.14);streetlamp(p(897,600),.72);
    for(int i=0;i<6;i++){
        float x=551+i*84;
        int c=i%2?0xdf5333:0xfbb957;
        spot(p(x,565-i%2*14),4.5,c);gloss(p(x,565-i%2*14),16,c,.87);
    }
    for(int j=0;j<2;j++){
        float delta=23*j;
        start(p(-7,161-delta));bend(p(234,358-delta),p(522,308-delta),p(595,267-delta));
        rim(0x0d1323,3,.95);
        for(int i=0;i<20;i++){
            P c=bez(p(-7,161-delta),p(234,358-delta),p(522,308-delta),p(595,267-delta),i/20.f);
            segment(c,c+p(0,9),0x141727,2);
            bead(c+p(0,11),4,6,0xffdf99);
            gloss(c+p(0,11),31,0xff972c,.75);
            spot(c+p(0,9),2.9,0xffffc9);
        }
    }
    end(street);t=firstTime;
}
typedef struct {P origin,axis;} Pose;
static Pose camera;
static float reflected,axleBob;
static P lamp;
static float scaleAtHood;
static float steering(float time){return .023f+1.383f*ss(3.54,5.33,time);}
static Pose rickshawAt(float time){
    P at=p(-.674,3.66);
    float dt=(time-4)/56.f;
    for(int i=0;i<56;i++){
        P s=dir(steering(4+dt*(i+.5f)));
        at-=p(s.y,s.x)*3.081f*dt;
    }
    return (Pose){at,dir(steering(time))};
}
finline P world(float x,float h,float z){
    return p(817,roadH)+p(x,eyeHeight-reflected*h)*(F/fmaxf(.42,z));
}
finline P carPt(float u,float y,float z){
    P r=camera.axis,base=camera.origin;
    return world(base.x+u*r.x+z*r.y,y+axleBob*ss(.2f,.71f,y),base.y-u*r.y+z*r.x);
}
#define A(u,h,z) carPt((u),(h),(z))
#define B(u,h,z) start(A(u,h,z))
#define L(u,h,z) add(A(u,h,z))
#define K(a,b,c,d,e,f,x,y,z) bend(A(a,b,c),A(d,e,f),A(x,y,z))
#define PANEL(u,h,z,x,y,v,w,s,q,j,k,l) corners(A(u,h,z),A(x,y,v),A(w,s,q),A(j,k,l))
static void tire(float u,float z,float width){
    float s=F/(camera.origin.y+camera.axis.x*z-camera.axis.y*u);
    P center=A(u,.241,z);
    // Project the sidewall and the crown separately, with rotating tread cuts.
    for(int side=-1;side<=1;side+=2){
        float x=u+side*width;
        start(A(x,.241,z-.241));
        for(int j=1;j<=48;j++){
            float angle=j*TAU/48;
            add(A(x,.241+.241*sinf(angle),z-.241*cosf(angle)));
        }
        shade(center-p(.095,.137)*s,center+p(.136,.045)*s,0x374257,0x040811);
        if(side<0){
            for(int i=0;i<23;i++){
                float a=-PI*.5+PI*i/23,b=-PI*.5+PI*(i+1)/23;
                float y1=.241+.241*sinf(a),z1=z-.241*cosf(a);
                float y2=.241+.241*sinf(b),z2=z-.241*cosf(b);
                PANEL(u-width,y1,z1,u+width,y1,z1,u+width,y2,z2,u-width,y2,z2);
                fillC(mix(rgb(6,10,17),rgb(47,57,72),.21f+.39*sq(sinf(a))),1);
            }
            for(int i=0;i<26;i++){
                float a=-PI*.5f+PI*fract(i/26.f-t*3.9f);
                float h=.241+.241*sinf(a),k=z-.241*cosf(a);
                P m=A(u,h+.014f,k);
                start(A(u-width,h,k));add(m);add(A(u+width,h,k));rim(0x020711,s*.009,.89);
            }
        }
    }
    float right=u+width+.004;
    for(int j=0;j<4;j++){
        float R=.138-.024*j;
        start(A(right,.241,z-R));
        for(int i=1;i<=32;i++){
            float a=TAU*i/32;
            add(A(right,.241+R*sinf(a),z-R*cosf(a)));
        }
        int c[]={0x100f19,0x8f8c7a,0x2f3745,0xc2ab78};
        fill(c[j]);
    }
    for(int j=0;j<6;j++){
        float a=TAU*j/6-t*12.78;
        segment(A(right,.241+.028*sinf(a),z+.028*cosf(a)),A(right,.241+.10*sinf(a),z+.10*cosf(a)),0x0c1726,s*.014);
    }
    spot(A(right,.241,z),.022*s,0xb9a770);
}
static void driver(float s){
    P c=A(-.035,1.324,.659);
    B(-.38,.94,.64);K(-.37,1.155,.62,-.19,1.201,.67,-.108,1.199,.68);
    L(.075,1.21,.68);K(.256,1.19,.67,.319,1.095,.65,.321,.934,.64);
    shade(c-p(.24,0)*s,c+p(.26,0)*s,0x54372d,0xb08b55);
    PANEL(-.145,1.203,.665,-.06,1.201,.631,-.028,1.059,.623,-.194,1.151,.64);fill(0xc6a371);
    PANEL(.082,1.204,.66,.118,1.189,.675,.003,1.069,.652,-.021,1.10,.662);fill(0xb79056);
    B(-.101,1.312,.652);L(-.087,1.178,.64);L(-.035,1.128,.615);L(.045,1.206,.662);L(.063,1.34,.659);
    fill(0x693925);
    oval(c,.107*s,.129*s);shade(c-p(.096,.03)*s,c+p(.124,.02)*s,0x482539,0xb1683c);
    B(-.139,1.285,.653);
    K(-.23,1.439,.696,-.081,1.536,.641,-.023,1.485,.641);
    K(.083,1.476,.633,.11,1.423,.655,.056,1.319,.659);
    K(-.015,1.461,.641,-.039,1.359,.622,-.115,1.389,.623);
    L(-.139,1.285,.653);fill(0x111321);
    for(int j=-1;j<=1;j+=2){
        P q=A(-.04+j*.047,1.343,.65);
        trace(q-p(.022,.005)*s,q+p(.019,.001)*s,hex(0x271721),.009*s,1);
        spot(A(-.04+j*.045,1.324,.65),.006*s,0x11131d);
    }
    B(-.10,1.275,.65);K(-.074,1.299,.63,-.015,1.294,.631,.019,1.267,.65);K(-.02,1.274,.649,-.046,1.273,.644,-.10,1.275,.65);fill(0x271922);
    for(int j=-1;j<=1;j+=2){
        P b=A(.263*j,1.077,.63),a=A(.237*j,.997,.31);
        segment(a,b,0x835236,s*.059);
        spot(a,s*.042,0x89502c);
    }
    segment(A(-.328,.986,.317),A(.332,.986,.317),0x101520,s*.028);
}
static void vehicle(BOOL mirror){
    camera=rickshawAt(t);reflected=mirror?-1:1;
    float after=t-4;
    axleBob=.004*sinf(14*t)+.006*cosf(24*t);
    if(after>0)axleBob-=.052*sinf(16*after)*expf(-3.1f*after);
    float s=F/camera.origin.y;
    if(t>=5.52)return;
    tire(-.506,1.92,.084);

    PANEL(-.57,.38,.32,.57,.38,.32,.62,.26,2.18,-.63,.26,2.18);fill(0x060915);
    B(.555,.34,.215);L(.633,.356,.35);L(.642,.39,2.32);L(.653,1.558,2.27);L(.608,1.769,.4);join();
    shade(A(.56,1.5,1.1),A(.568,.32,1.14),0x1b2632,0x050919);
    PANEL(.609,1.56,.455,.653,1.482,1.669,.653,.574,1.661,.634,.585,.45);
    shade(A(.606,.564,.568),A(.634,1.52,1.48),0x371d25,0x0b111e);
    B(.494,.681,.498);L(.544,1.107,.585);
    K(.551,1.148,.64,.54,1.087,.831,.538,.916,.837);
    L(.543,.64,.884);join();shade(A(.549,.972,.599),A(.551,.631,.761),0x685033,0x1a1722);
    B(.543,1.089,.638);K(.534,.991,.414,.546,.941,.511,.563,.951,.281);
    rim(0x49352b,.056*s,.86);
    B(.61,.65,1.17);L(.61,.654,1.51);L(.61,1.09,1.52);K(.61,1.13,1.43,.61,1.11,1.32,.61,.824,1.31);L(.61,.764,1.12);fill(0x6b3030);
    B(.63,.69,1.116);L(.634,.783,1.248);L(.644,1.13,1.41);line(0xb85838,.009*s);
    PANEL(.632,.615,.66,.644,.596,1.68,.644,.426,1.71,.619,.437,.629);
    shade(A(.63,.59,1),A(.633,.423,1),0x493337,0x13131c);
    segment(A(.642,.507,.39),A(.664,.488,2.22),0x946028,.016*s);
    segment(A(.642,.483,.39),A(.664,.466,2.22),0x214251,.01*s);
    for(int i=0;i<3;i++){
        float z=i==0?.483:(i==1?1.058:1.74);
        segment(A(.642,.616,z),A(.633,1.566,z+.043),0x917554,s*.026);
        segment(A(.651,.622,z),A(.646,1.56,z+.043),0xe8c58f,s*.005);
    }
    B(.619,1.696,1.613);K(.689,1.683,2.01,.626,1.638,2.338,.648,1.58,2.356);
    L(.645,.64,2.363);L(.657,.653,1.655);K(.644,.99,1.708,.688,1.38,1.623,.619,1.696,1.613);
    shade(A(.62,1.4,1.72),A(.65,1.27,2.36),0x30354a,0x080e19);
    PANEL(.657,.739,1.66,.656,.764,2.37,.654,.625,2.36,.645,.626,1.65);fill(0xef9c13);
    for(int i=0;i<11;i++){
        float z=1.65+.064*i;
        P a=A(.642,.797,z),b=A(.642,1.556,z+.037);
        trace(a,b,hex(0x6b7799),.003*s,.31);
    }
    tire(.506,1.92,.084);
    for(int j=0;j<3;j++){
        float h=.899+j*.14;
        P u=A(.676,h,1.742),v=A(.676,h+.041f,2.22);
        trace(u,v,hex(0x788d9b),s*.009,.37);
    }
    segment(A(.65,.655,.47),A(.64,.665,1.673),0x836e53,s*.019f);
    for(int j=0;j<43;j++){
        float z=1.684+.651*rnd(485+j);
        float h=.69+.61*rnd(119+j);
        trace(A(.659,h,z),A(.666,h+.022+.073*rnd(874+j),z+.013),hex(0x8697b4),s*.002,.48);
    }
    B(.651,.288,1.581);K(.655,.678,1.681,.652,.649,2.224,.649,.298,2.256);
    rim(0xd69840,.029*s,.88);
    segment(A(.665,.365,.682),A(.665,.35,1.442),0xb8bbc5,.022*s);
    B(-.577,1.246,.308);L(-.484,1.619,.406);L(.503,1.628,.402);L(.591,1.224,.308);
    L(.622,.568,.24);L(-.612,.562,.24);
    shade(A(-.55,1.25,.309),A(.612,1.12,.249),0x151d2c,0x080f1e);
    // Painted roof and stitched waterproof valance.
    B(-.568,1.402,.26);K(-.685,1.624,.358,-.597,1.771,.42,-.398,1.79,.469);
    L(.421,1.792,.472);K(.603,1.789,.42,.643,1.61,.371,.616,1.448,.293);
    L(.594,1.304,.299);L(-.562,1.292,.247);join();
    shade(A(-.597,1.64,.328),A(.589,1.416,.341),0xcf7912,0xffce24);
    B(.52,1.684,.37);K(.654,1.726,.827,.683,1.786,2.16,.64,1.521,2.357);
    L(.662,1.412,2.36);L(.667,1.44,.519);L(.573,1.378,.313);join();
    blend3(A(.607,1.588,.458),A(.656,1.603,2.31),0xe5960d,0xfbc519,0xad5c13,.53f);
    B(-.585,1.565,.31);K(-.566,1.755,.286,-.49,1.817,.435,-.329,1.82,.52);
    L(.379,1.815,.49);K(.613,1.815,.583,.695,1.827,2.256,.637,1.615,2.329);
    K(.626,1.732,1.83,.588,1.723,.558,.515,1.625,.318);
    K(.31,1.682,.302,-.294,1.692,.287,-.585,1.565,.31);
    shade(A(.2,1.81,.38),A(.18,1.572,.47),0x30415a,0x080f20);
    B(-.579,1.597,.311);K(-.238,1.701,.279,.238,1.702,.279,.515,1.628,.315);line(0xffd84a,s*.009);
    B(.526,1.609,.33);K(.64,1.75,.721,.62,1.73,1.913,.611,1.604,2.316);rim(0x9ecbe8,s*.01,.72);
    // The windscreen is a second, translucent pane over the driver.
    B(-.53,.949,.157);L(-.491,1.355,.24);K(-.48,1.529,.245,-.458,1.523,.25,-.31,1.544,.259);
    K(-.148,1.562,.27,.174,1.559,.27,.355,1.54,.261);
    K(.52,1.529,.268,.531,1.368,.21,.541,.971,.158);join();
    repeatPath(hex(0x142739),1);line(0x0b1421,s*.036);
    cairo_save(g);
    B(-.53,.949,.157);L(-.491,1.355,.24);K(-.48,1.529,.245,-.458,1.523,.25,-.31,1.544,.259);
    K(-.148,1.562,.27,.174,1.559,.27,.355,1.54,.261);
    K(.52,1.529,.268,.531,1.368,.21,.541,.971,.158);join();
    cairo_clip(g);driver(s);cairo_restore(g);
    B(-.53,.949,.157);L(-.491,1.355,.24);K(-.48,1.529,.245,-.458,1.523,.25,-.31,1.544,.259);
    K(-.148,1.562,.27,.174,1.559,.27,.355,1.54,.261);
    K(.52,1.529,.268,.531,1.368,.21,.541,.971,.158);join();
    repeatPath(hex(0x497b98),.255);line(0x8e8863,s*.014);
    PANEL(-.445,1.491,.255,-.336,1.517,.263,-.054,.99,.159,-.19,.979,.153);wash(0xaabed2,.107);
    PANEL(.219,1.511,.253,.36,1.499,.254,.46,.994,.158,.40,.997,.164);wash(0xf0b372,.167);
    for(int i=0;i<133;i++){
        float u=.979*rnd(i+205)-.488,h=.998+.48*rnd(i+1551);
        P q=A(u,h,.16+(h-1)*.18);
        trace(q,q+p(-.001,.008)*s,hex(0xb7d5e4),s*.003,.52);
    }
    float swipe=.56f+.49f*sinf(7.21f*t);
    P wiper=A(.045,1.006,.137),arm=A(-.381+.733*swipe,1.291+.136*sinf(PI*swipe),.192);
    segment(wiper,arm,0x080c15,.012*s);
    P direction=unit(arm-wiper);
    segment(arm-direction*.12f*s,arm+direction*.08f*s,0x111725,.019*s);
    B(-.548,1.384,.211);K(-.484,1.517,.227,-.477,1.544,.241,-.394,1.566,.254);
    K(-.164,1.596,.267,.164,1.596,.267,.423,1.559,.251);K(.486,1.55,.22,.517,1.482,.204,.532,1.387,.193);
    line(0xf4991c,.031*s);
    for(int j=0;j<25;j++){
        float u=j/24.f;
        P a=A(-.442+.87*u,1.539-.045*sinf(u*PI),.192);
        spot(a,s*.014,j%2?0xe67e12:0xeaaf3e);
        if(j%3==1)spot(a+p(0,s*.016),s*.007,0xffd550);
    }
    for(int j=-1;j<=1;j+=2){
        P a=A(.573*j,1.021,.207),b=A(.743*j,1.213,.03);
        start(a);add(A(.704*j,1.038,.065));add(b);line(0x030c16,.019*s);
        bead(b,.052*s,.083*s,0x111622);
        oval(b,.038*s,.068*s);shade(b-p(.03,.07)*s,b+p(.04,.08)*s,0xaac9dd,0x24213a);
    }
    // Nose, apron, banding, forks, mudguard and central lamp.
    B(-.606,1.031,.207);K(-.3,.941,-.013,.312,.934,-.012,.609,1.033,.213);
    L(.623,.411,.223);K(.341,.321,.017,-.316,.315,.015,-.615,.409,.211);join();
    blend3(A(-.58,.74,.208),A(.56,.68,.197),0x101622,0x263547,0x0e101c,.53f);
    B(-.612,1.061,.21);K(-.339,.972,-.048,.319,.965,-.048,.617,1.056,.217);
    L(.62,.877,.201);K(.368,.807,-.026,-.331,.807,-.026,-.608,.881,.201);join();
    blend3(A(-.59,.96,.203),A(.587,.974,.19),0xd5810c,0xffdf37,0xe78814,.57);
    B(-.604,.817,.209);K(-.352,.745,-.022,.368,.748,-.021,.603,.816,.2);line(0xe68b12,s*.016);
    B(-.595,.453,.207);K(-.331,.368,.031,.338,.362,.031,.599,.45,.21);line(0xb6aca0,s*.016);
    B(-.601,.424,.21);K(-.33,.337,.048,.33,.333,.038,.607,.418,.21);line(0x685249,s*.009);
    tire(0,0,.081);
    for(int j=-1;j<=1;j+=2){
        segment(A(.107*j,.235,0),A(.103*j,.629,.024),0x9b958a,.026*s);
        segment(A(.103*j,.225,-.017),A(.103*j,.483,-.017),0x374255,.018*s);
        P a=A(.479*j,.726,.093);
        bead(a,.076*s,.06*s,0x0b0f1c);bead(a,.056*s,.039*s,0xeb7822);bead(a,.032*s,.019*s,0xffcd56);
        gloss(a,s*.179,0xff7b24,.54);
    }
    B(-.149,.358,-.173);K(-.185,.517,-.164,-.095,.565,-.115,0,.562,-.09);
    K(.105,.568,-.096,.193,.526,-.161,.148,.358,-.178);
    K(.087,.411,-.237,-.072,.419,-.244,-.149,.358,-.173);
    blend3(A(-.147,.445,-.176),A(.144,.476,-.186),0x070c1b,0x435164,0x0e1522,.41);
    B(-.149,.358,-.173);K(-.067,.421,-.231,.08,.416,-.233,.149,.356,-.181);line(0xc6ad77,s*.014);
    P hub=A(0,.691,-.062);
    if(!mirror){lamp=hub;scaleAtHood=s;}
    spot(hub,.142*s,0x070c18);circle(hub,.122*s);line(0xdcbc80,.016*s);
    spot(hub,.107*s,0xffecb4);spot(hub,.086*s,0xffffe2);
    gloss(hub,.48*s,0xffc97c,.84);gloss(hub,.84*s,0xffbd54,.26);
    spot(hub,.061*s,0xfffffa);
    blurOval(hub,.91*s,.023*s,0xffebad,.65);
}
finline P movement(float x,float y){
    float elapsed=t-4.0f;
    float flow=t*1.39f;
    float skinny=noise(x*.012f-flow,y*.167f+flow*2.1f);
    float fat=noise(x*.004f+flow*.32f,y*.062f-flow);
    float k=noise(x*.048f+t*.93f,y*.49f+flow*.94f);
    P shake=p(15*(skinny-.5)+29*(fat-.5)+10*(k-.5),55*(skinny-.5)+104*(fat-.5)+42*(k-.5));
    if(elapsed>0){
        float r=len(p(x-583,(y-682)*2.76));
        float strength=ss(.0,.27,elapsed)*(1-ss(1.31,2.49,elapsed));
        float pulse=bell((r-517*elapsed)/187);
        float wake=sinf(.058f*r-24*t)*pulse;
        float churn=noise(x*.014f+t*3.22f,y*.089f+t*2.54f);
        shake+=p(44,105)*strength*(wake+.94*(churn-.5));
    }
    return shake;
}
static void flood(Painting frame,Painting scenery,Painting mirror,Frame f){
    P loc=camera.origin;
    float gx=817+F*loc.x/loc.y;
    float gy=roadH+F*eyeHeight/loc.y;
    float scale=F/loc.y;
    for(int y=maxi(0,578/f.sy);y<f.h;y++)for(int x=0;x<f.w;x++){
        float X=(x+.5f)*f.sx,Y=(y+.5f)*f.sy;
        float floor=groundAt(X);
        if(Y<floor)continue;
        float d=ss(floor-14,1070,Y);
        float a=noise(X*.011,Y*.186+1.34*t);
        float b=noise(X*.054-t*.37,Y*.41+t);
        P shake=movement(X,Y)*(.51f+.86f*d);
        int U=mini(f.w-1,maxi(0,(X+shake.x)/f.sx));
        int V=mini(f.h-1,maxi(0,(2*floor-Y+shake.y)/f.sy));
        C c=readRGB(scenery,U,V);
        float l=ss(.05,.93,a);
        C road=c*rgb(.56,.625,.71)+rgb(3,13,29);
        road+=rgb(19,29,36)*(sq(l)-.21f);
        if(t<5.52&&X<gx+2.15f*scale+133){
            int V0=mini(f.h-1,maxi(0,(Y+shake.y*.55)/f.sy));
            float opacity=readA(mirror,U,V0);
            road=road*(1-opacity*.81f)+(readRGB(mirror,U,V0)*rgb(.582,.608,.693));
            float dist=(X-gx+.86*shake.x)/scale;
            float horizontal=bell(dist/1.063f);
            float shade=horizontal*bell((Y-gy)/(.164*scale));
            road*=1-.71*shade;
            float beam=bell(dist/(.147+.077*d))*ss(gy-6,gy+39,Y)*(.42+.83*b);
            road+=rgb(208,164,83)*beam+rgb(159,91,51)*horizontal*bell((Y-gy-91)/286)*(.25+.35*a);
            road+=rgb(66,43,29)*horizontal*bell((Y-gy-33)/173);
        }
        float glint=ss(.68,.94,b)*ss(.37,.82,a);
        road+=rgb(84,108,139)*glint;
        float curb=ss(14,0,Y-floor);
        road=mix(road,rgb(33,36,51)+rgb(74,84,107)*a*.63f,curb*.82f);
        pixelRGB(frame,x,y,road);
    }
    cairo_surface_mark_dirty(frame.surface);
}

static void drips(){
    for(int i=0;i<1502;i++){
        uint32_t k=i*1543u+351;
        float x=1920*rnd(k),h=groundAt(x);
        float y=h+(1087-h)*rnd(k+1);
        float age=fract(t*(1.64+1.77*rnd(k+2))+rnd(k+8));
        float r=(6+24*rnd(k+3))*age*(.41+.74*ss(601,995,y));
        float g=ss(.82,.08,age)*(.069+.56*rnd(k+4));
        oval(p(x,y),r,r*.158f);rim(i%3?0x99c8ef:0xffce89,.69+.72*rnd(k+5),g);
        if(age<.35){
            trace(p(x,y),p(x-1,y-17*age-2),hex(0xc0ddf8),.79,g);
            trace(p(x,y),p(x+8*age,y-13*age),hex(0xeaf7ff),.83,g);
        }
    }
    if(t>4){
        for(int i=0;i<11;i++){
            float age=t-4-.105*i;
            if(age<0)continue;
            float r=365*powf(age,.78f);
            for(int j=0;j<8;j++){
                float a=j*.786f+.214*age;
                P at=p(575,691);
                start(at+dir(a)*p(r,r*.271));
                for(int k=1;k<32;k++){
                    float v=a+.022f*k;
                    float q=r+11*sinf(19*v+t*9)+17*noise(v*13,6+t*2);
                    add(at+dir(v)*p(q,q*.27f));
                }
                rim((j+i)%2?0xffb45d:0x87d8fb,2.17f,.39*(1-ss(.73f,2.1f,age)));
            }
        }
    }
    for(int j=0;j<21;j++){
        float X=13+26.2f*j+9*rnd(704+j);
        float Y=339+59*ss(0,510,X)+44*noise(X*.018,7);
        for(int k=0;k<11;k++){
            float age=fract(k/11.f+t*(1.52+.51*rnd(j)));
            P at=p(X-9*age,Y+294*age*age);
            trace(at,at+p(-.5,2+31*age),hex(0xa9d0df),.67+.73*rnd(k),.46*(1-age));
        }
    }
}
static void downpour(){
    for(int pass=0;pass<3;pass++){
        int n=pass==0?4122:pass==1?1632:207;
        for(int i=0;i<n;i++){
            uint32_t k=i*7951+1171*pass;
            float v=rnd(k+2);
            float speed=(912+481*pass)*(1+.73*v);
            float q=rnd(k+3);
            float wind=.11+.042*q+.063*pass;
            float y=fract(rnd(k+1)+t*speed/1341)*1341-218;
            float x=fract(rnd(k)-t*wind*speed/2177)*2177-91;
            float h=groundAt(x);
            if(pass==0&&y>h+164*q)continue;
            float r=8+16*v+pass*pass*21;
            P a=p(x,y),b=a+p(-wind*r,r);
            float strength=.172f+.154f*rnd(k+4);
            float w=.59+pass*.42+v*.49;
            if(pass==2)strength*=.64f;
            trace(a,b,hex(i%13==3?0xffddbc:0xb9ddf1),w,strength);
            if(pass==2)trace(a,b,hex(0xadc6e0),w*2.6,.043f);
        }
    }
}

static void splashWheel(float event,float side,float Z,float strength){
    float elapsed=t-event;
    if(elapsed<=0||elapsed>1.16f)return;
    for(int j=-1;j<=1;j+=2){
        P prior={0},water={0};BOOL drawn=NO;
        for(int i=0;i<80;i++){
            float u=i/79.f;
            float birth=event+(1-u)*.28;
            float s=t-birth;
            if(s<0)continue;
            Pose scene=rickshawAt(birth);
            float origin=scene.origin.x+side*scene.axis.x+Z*scene.axis.y;
            float z=scene.origin.y-side*scene.axis.y+Z*scene.axis.x;
            float speed=(1.71+2.42*u)*strength;
            float dx=origin+j*(.10+speed*s);
            float dy=(3.72*strength*(.71+.36*cosf(3.3*u))+.74*noise(u*14,3+j))*s-4.905*s*s;
            float dz=z-(1.74+1.22*(1-u))*s;
            if(dy<=0||dz<.62){drawn=NO;continue;}
            P q=world(dx,dy,dz);
            P foot=world(mix(dx,origin,.43),0,dz+.12);
            if(drawn){
                corners(foot,q,prior,water);
                C shadeColor=mix(rgb(109,173,205),rgb(246,209,156),noise(u*13,j+1));
                fillC(shadeColor,(.051+.077*rnd(i+193))*ss(1.0,.52,elapsed));
                trace(q,prior,hex(j<0?0xffd797:0xb2dcf7),1.12,.54);
            }
            prior=q;water=foot;drawn=YES;
        }
        for(int i=0;i<1680;i++){
            uint32_t k=i*1151+191*j+(int)(Z*533);
            float u=rnd(k+2);
            float birth=event+u*.326*strength;
            float a=t-birth;
            if(a<=0)continue;
            Pose car=rickshawAt(birth);
            float x=car.origin.x+side*car.axis.x+Z*car.axis.y;
            float z=car.origin.y-side*car.axis.y+Z*car.axis.x;
            float launch=1.12f+3.16*sq(rnd(k+4));
            P motion=p(j*(1.48+2.63*rnd(k+7))-car.axis.y*.91f,launch+.95f*u);
            motion*=strength;
            float h=a*(motion.y-4.905*a);
            if(h<0)continue;
            float depth=z-a*(1.04+2.38*rnd(k+9));
            if(depth<.57)continue;
            P pos=world(x+.094*j+a*motion.x,h,depth);
            float size=(.46+2.4*sq(sq(rnd(k+17))))*3.18f/depth;
            float light=rnd(k+8);
            C tint=mix(rgb(117,183,236),rgb(255,222,173),light);
            P velocity=p(motion.x,9.81f*a-motion.y);
            float glint=ss(0,.046,h)*(.33+.65*rnd(k+11));
            trace(pos,pos-velocity*size*1.04f,tint,size,glint);
            if(i%4==0){
                circle(pos,size*1.64);fillC(tint,.59*glint);
                circle(pos-p(.17,.5)*size,size*.73);wash(0xffffff,glint);
            }
        }
    }
}
static void puddle(){
    splashWheel(4,0,0,1);
    splashWheel(4.402f,.51,1.84,.62);
    if(t>5.38)return;
    for(int i=0;i<212;i++){
        float v=fract(t*4.62f+rnd(717+i));
        float dx=(rnd(i*112+1)-.5f)*(.47f+1.97f*v);
        float height=.24f*4*v*(1-v)*rnd(913+i);
        P pos=A(dx,height,.062f+.51f*v);
        float s=F/camera.origin.y;
        P streak=pos-p(dx*s*.076,.034f*s*(2*v-1));
        trace(pos,streak,hex(0xbad9ed),.005*s,.49*(1-v));
    }
}

// Ballistic packets emitted at the tyre contact, in world metres.
// The wet sheet and its broken edge share the particle trajectories.
static void sprayVolume(Painting v,Frame f){
    if(t<=4||t>5.72)return;
    float *layer=calloc(f.w*f.h,sizeof(float));
    float sx=1/f.sx,sy=1/f.sy;
    for(int batch=0;batch<2;batch++){
        float onset=batch?4.48f:4;
        if(t<onset)continue;
        for(int j=-1;j<=1;j+=2){
            for(int i=0;i<442;i++){
                uint32_t key=1171*i+2609*j+673*batch;
                float u=(i+rnd(key))/442;
                float born=onset+(batch?.18:.335)*u;
                float age=t-born;
                if(age<0||age>1.23f)continue;
                Pose car=rickshawAt(born);
                float X=car.origin.x+(batch?.57f*car.axis.x+1.92f*car.axis.y:0);
                float Z=car.origin.y+(batch?1.92f*car.axis.x-.57f*car.axis.y:0);
                float volume=ss(0,.071f,age)*ss(1.12,.65,age);
                float strength=batch?.64f:1.f;
                float gain=.72+1.01*noise(u*18,j+2);
                float h=(2.37f+1.69*bell((u-.57)/.34f)+.91*noise(u*10,2))*strength;
                float outward=(1.78+2.89*(1-u)+.73*noise(u*9,5))*strength;
                float velocityZ=-.92-1.57*noise(u*11,1)-.63*u;
                for(int k=0;k<49;k++){
                    uint32_t n=key+k*911;
                    float q=rnd(n+17);
                    float sample=1-.93*sq(q);
                    float fan=1.79f*sq(sq(rnd(n+20)))+.27;
                    float z=Z+age*(velocityZ+fan*(rnd(n+7)-.5f));
                    float x=X+.083f*j+j*(outward+fan*(rnd(n+6)-.5f))*age;
                    float height=(h+fan*1.56f*(rnd(n+5)-.39f)-4.905*age)*age;
                    if(z<.55||height<.005)continue;
                    x=mix(x,X,(1-sample)*.39f+.034f*(rnd(n+23)-.5f));
                    P at=world(x,height*sample,z);
                    float R=.86+1.73*sq(rnd(n+12))+.62f*(1-q);
                    R*=2.94f*sqrtf(1/z);
                    float r=R*sx;
                    float a=volume*gain*(.3f+.54f*rnd(n+13))*ss(0,.031,height);
                    float cx=at.x*sx-.5,cy=at.y*sy-.5;
                    if(r<1.43f){a*=sq(r/1.43f);r=1.43;}
                    float inv=1.f/(r*r);
                    int y0=maxi(0,(int)(cy-r)),y1=mini(v.h-1,(int)(cy+r+1));
                    int x0=maxi(0,(int)(cx-r)),x1=mini(v.w-1,(int)(cx+r+1));
                    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
                        float d=1-inv*(sq(x-cx)+sq(y-cy));
                        if(d>0)layer[x+y*v.w]+=d*d*a;
                    }
                }
            }
        }
    }
    for(int y=0;y<v.h;y++)for(int x=0;x<v.w;x++){
        float a=layer[x+y*v.w];
        if(a<.001)continue;
        float X=(x+.5f)*f.sx,Y=(y+.5f)*f.sy;
        float l=noise(X*.037-t*14,Y*.035f+t*11.6f);
        float grain=noise(X*.41-t*29,Y*.49f+t*36);
        float hue=ss(.22,.77,l*.57+grain*.43);
        float gleam=ss(.69,.91,grain);
        float back=bell((X-427)/231)*bell((Y-581)/143);
        float core=ss(.74,4.6,a);
        C color=mix(rgb(49,107,155),rgb(181,221,239),hue)+rgb(117,86,58)*gleam;
        color+=rgb(58,27,-19)*back+rgb(36,24,5)*ss(.64,.89,l);
        color*=1-.26*core;
        float op=.85f*(1-expf(-.681f*a));
        C c=readRGB(v,x,y);
        c=mix(c,color,op)+rgb(31,25,21)*op+rgb(63,44,28)*gleam*op;
        pixelRGB(v,x,y,c);
    }
    free(layer);
    cairo_surface_mark_dirty(v.surface);
}

// Low-frequency light scattered through the rainy air.
static void finish(Frame f,Painting image){
    int step=maxi(1,f.w/236);
    int w=(f.w+step-1)/step,h=(f.h+step-1)/step;
    C *halo=calloc(w*h,sizeof(C)),*blur=calloc(w*h,sizeof(C));
    for(int y=0;y<f.h;y++)for(int x=0;x<f.w;x++){
        C c=readRGB(image,x,y);
        float threshold=ss(119,228,.62*c.r+.27*c.g+.11*c.b);
        halo[(x/step)+(y/step)*w]+=threshold*c/(float)(step*step);
    }
    for(int pass=0;pass<3;pass++){
        int r=pass+1;
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            int x0=maxi(0,x-r),x1=mini(w-1,x+r);
            C sum=0;
            for(int j=x0;j<=x1;j++)sum+=halo[y*w+j];
            blur[y*w+x]=sum/(float)(x1+1-x0);
        }
        for(int y=0;y<h;y++)for(int x=0;x<w;x++){
            int y0=maxi(0,y-r),y1=mini(h-1,y+r);
            C sum=0;
            for(int j=y0;j<=y1;j++)sum+=blur[j*w+x];
            halo[y*w+x]=sum/(float)(y1+1-y0);
        }
    }
    for(int y=0;y<f.h;y++)for(int x=0;x<f.w;x++){
        P at=p((x+.5f)*f.sx,(y+.5f)*f.sy);
        C c=readRGB(image,x,y);
        float u=(x+.5f)/step-.5f,v=(y+.5f)/step-.5f;
        int x0=maxi(0,(int)u),y0=maxi(0,(int)v),x1=mini(w-1,x0+1),y1=mini(h-1,y0+1);
        C hi=mix(halo[x0+y0*w],halo[x1+y0*w],sat(u-x0));
        C lo=mix(halo[x0+y1*w],halo[x1+y1*w],sat(u-x0));
        C bloom=mix(hi,lo,sat(v-y0));
        float vig=1.053-.28*sq((at.x-960)/1025)-.171*sq((at.y-526)/540);
        c=(c*rgb(.965,.966,1.024)+bloom*rgb(.54,.394,.28))*vig;
        float haze=bell((at.x-743)/405)*bell((at.y-439)/193);
        c=mix(c,rgb(114,155,181),.124*haze);
        c+=(rnd(x+8111u*y)-.5f)*5;
        expose(f.pixels+3*(x+y*f.w),c);
    }
    free(halo);free(blur);
}

@implementation Picture
+ (void)paint:(Frame)f{
    t=f.t;scenery(f);
    Painting bg=blank(f),frame=blank(f),reflection=blank(f);
    begin(bg);copyPainting(street);chasing();bystanders();end(bg);
    begin(reflection);vehicle(YES);end(reflection);
    begin(frame);copyPainting(bg);end(frame);
    flood(frame,bg,reflection,f);
    begin(frame);drips();
    camera=rickshawAt(t);reflected=1;
    if(t<5.46f){
        P contact=A(0,0,0);
        float scale=F/camera.origin.y;
        blurOval(contact,.531*scale,.052*scale,0x080d15,.96);
        blurOval(A(.51,0,1.92),.37*scale,.056*scale,0x090c18,.96);
    }
    vehicle(NO);puddle();end(frame);
    sprayVolume(frame,f);
    begin(frame);downpour();end(frame);
    finish(f,frame);
    dispose(frame);dispose(bg);dispose(reflection);
}
@end
