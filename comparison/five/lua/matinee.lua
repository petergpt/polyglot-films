-- MONSOON MATINEE
-- An Art Deco picture house, built outward from the vanishing point.
local gold,orange,lamp,cream,teal=0xffad54,0xf36c31,0xfff4ba,0xfcddad,0x38bea9
local function bulb(x,y,r,amount)
    halo(x,y,7*r,7*r,orange,.59*amount)
    halo(x,y,3*r,3*r,gold,.7*amount)
    disk(x,y,r*1.23,0xc34114,.97)
    disk(x,y,r,tint(0x7c341c,lamp,amount),1)
    if amount>.48 then disk(x,y,.56*r,0xffffe6,.96) end
end

local function wires(x,y,X,Y,fall,w,c,a)
    edge({x,y,{x+(X-x)*.33,y+fall,x+(X-x)*.66,Y+fall,X,Y}},w,c,a)
end
local function palm(x,y,k,tilt,ink)
    save() translate(x,y) scale(k,k)
    edge({0,0,{8,-164,68*tilt,-287,46*tilt,-409}},22,ink,1)
    translate(46*tilt,-409)
    for i=0,13 do
        save() rotate(-2.44+i*.38)
        local len=119+109*hash(i+33)
        local rise=73+58*hash(i+91)
        edge({0,0,{len*.29,-92,len*.78,-99,len,rise*.37}},3.6,ink)
        for m=1,31 do
            local u=m/32
            local a=len*u
            local b=-253*u*(1-u)+u*u*rise*.4
            local z=(.51+hash(i*24+m)*.62)*sin(u*pi)^.44
            shape({a,b,{a+8,b-5,a+19*z,b+28*z,a+32*z,b+84*z},a+6,b+1},ink,.93)
        end
        restore()
    end
    restore()
end
local function skyline(t)
    linear(0,0,0,679,0,0x152a4b,1,.45,0x28577e,1,.86,0x5c96ac,1,1,0xb4bac1,1)
    paint()
    local rng=randoms(385)
    for i=1,23 do
        local x=rng(290,1390)
        local w=rng(69,165)
        local y=rng(265,541)
        local color=tint(0x193249,0x34617c,rng())
        rect(x,y,w,680-y,color)
        rect(x-3,y,w+6,7,tint(color,0x9fc7bf,.28))
        rect(x+w*.4,y-23,w*.45,28,color)
        for k=1,5 do
            for j=1,6 do
                local u=rng()
                rect(x+k*w/6-8,y+j*29,14,11,u>.8 and 0xffbb66 or 0x081c31,u>.8 and .66 or .43)
            end
        end
    end
    for i=1,4 do palm(578+131*i,655,.6+.325*hash(i),-2+hash(i+7)*4,0x173b4d) end
    for i=0,2 do
        local x=856+55*i
        local y=502-i*62
        local z=.46+i*.22
        line(x,650,x,y,5*z,0x183445)
        edge({x,y+25,{x,y-52*z,x+28*z,y-54*z,x+65*z,y-54*z}},5*z,0x183445)
        halo(x+63*z,y-52*z,52*z,55*z,0xff8f59,.9)
        ellipse(x+63*z,y-53*z,11*z,4*z,lamp)
    end
    for i=0,8 do wires(124,-144+47*i,1121,360+i*9,295,1.2+(i%3)*.64,0x08182b,.72) end
    halo(815,593,533,358,0x738ea8,.47)
end

local function umbrella(x,y,z,c,t,shade)
    save() translate(x,y) scale(z,z)
    local shift=5*sin(t*1.7+x*.31)
    local ang=sin(x*2)*.114+sin(3*t+x)*.017
    ellipse(0,-102,15,19,0x120f19)
    shape({-10,0,-5,-64,3,-57,4,0},0x121321)
    shape({6,-2,1,-61,15,-73,15,-2},0x11111d)
    shape({-21,-85,{-15,-96,10,-95,18,-84},30,-28,-23,-28},shade)
    if cos(x)<0 then shape({-16,-74,16,-79,29,-7,-30,-7},shade) end
    edge({-11,-93,{-18,-88,-20,-72,-23,-60}},2,cream,.27)
    edge({18,-84,13,-64,19,-59},6,0x42313a)
    line(-3,-83,-3,-41,2,0x947267,.25)
    line(15,-57,15+shift,-151,2,0x352c32)
    translate(15+shift,-140) rotate(ang)
    local shell={-76,17,{-64,-51,59,-48,74,16},{56,6,42,8,30,16},
       {7,3,-14,10,-24,16},{-43,8,-60,7,-76,17}}
    linear(-32,-37,16,14,0,tint(c,cream,.49),1,.4,c,1,1,pale(c,.38),1)
    shape(shell)
    for _,u in ipairs({-76,-24,30,74}) do
        edge({0,-35,{u*.69,-32,u*.92,-5,u,14}},2,0xc6d3dc,.43)
    end
    restore()
end

local function market(t)
    local r=randoms(4281)
    for n=6,0,-1 do
        local z=.79^n
        local x=840-955*z
        local y=637+98*z
            save() translate(x,y) scale(z,z)
        local eave=-392
        local top=eave-192-r(61,304)
        linear(0,0,222,0,0,0x213d51,1,.82,0x112135,1,1,0x182a3d,1)
        rect(-7,top,244,-top)
        for i=0,6 do
            line(0,top+32+i*43,224,top+68+i*43,3,0x7793a5,.3)
            line(0,top+30+i*43,224,top+66+i*43,3,0x000810,.6)
        end
        for i=0,2 do
            local a=i*70+14
            rect(a,top+44+i*8,47,114,0x0b1624)
            rect(a+3,top+52+i*8,41,101,n%3==0 and 0x234360 or 0x954c26)
            for m=1,8 do line(a,top+51+i*8+m*11,a+47,top+51+i*8+m*11,4,0x091523,.69) end
        end
        line(-8,eave-99,236,eave-72,9,0x0b1824)
        for i=0,14 do
            local xx=16*i
            line(xx,eave-98+.11*xx,xx,eave-24+.11*xx,3,0x071525)
        end
        rect(-12,eave,247,-eave,0x081525)
        if n~=5 then
            linear(0,eave,0,0,0,0x372532,1,.53,0x945633,1,1,0x121b28,1)
            rect(11,eave+32,191,-eave-90)
            for i=1,53 do
                local xx=r(12,164)
                local yy=r(-164,-76)
                rect(xx,yy,r(14,63),r(12,34),0x30222b,.61)
                ellipse(xx+11,yy,r(8,18),8,i%4==2 and 0xe1b354 or 0xdc5831,.68)
            end
            rect(3,-81,211,67,0x0e1c29)
            for j=0,4 do line(5,-82+15*j,205,-82+15*j,3,0x382d2d) end
            for j=1,3 do bulb(39+62*(j-1),-222+r(-20,21),6,.88) end
            for j=1,9 do
                local a=18*r(0,11)
                local yy=r(-251,-185)
                line(a,-302,a,yy,2,0xff8a35,.87)
                disk(a,yy,5,0xff8e45)
            end
        end
        local color=({0x0e777f,0x9f3c35,0x146274,0x8d663a})[1+n%4]
        for k=0,10 do
            local a,b=k*21,(k+1)*21
            local function bottom(u) return eave+104+u*.106 end
            local c=k%2==0 and color or tint(color,0xddd3ad,.45)
            linear(0,eave,0,eave+155,0,pale(c,.54),1,.7,c,1,1,pale(c,.5),1)
            shape({a-1,eave+a*.11,b+1,eave+b*.11,b+54,bottom(b),a+52,bottom(a)})
            shape({a+52,bottom(a),b+54,bottom(b),b+54,bottom(b)+17,
                {b+49,bottom(b)+26,a+57,bottom(a)+25,a+52,bottom(a)+17}},pale(c,.58))
            line(a+53,bottom(a),b+53,bottom(b),2,0x90c9cb,.63)
        end
        for _,m in ipairs({10,216}) do
            line(m+30,eave+80,m+28,-4,7,0x0b1f2d)
            line(m+31,eave+80,m+29,-4,2,0x88b9cb,.5)
        end
        restore()
    end
    for i=1,10 do
        local u=(i+.62*hash(i+51))/11
        local x=238+541*u
        local z=(1-.69*u)*(.82+hash(i+9)*.29)
        umbrella(x,722-75*u,z,({0xb54534,0x172f40,0x275679,0x334759})[i%4+1],t,i%2==0 and 0x39202b or 0x0c2232)
    end
    for i=0,3 do wires(-82,90+61*i,678,328+21*i,126,2.5,0x061722,.93) end
    shape({-4,699,751,623,779,661,-4,766},0x101f2c)
    line(-25,759,769,654,17,0x0a1824)
    line(-25,744,769,649,3,0xc3d1c6,.68)
end

-- A foreshortened Deco facade. x increases from the distant corner to camera.
local function zAt(x) return .375+(x-991)/1072 end
local function proj(x,y) return 631+zAt(x)*y end
local function qline(x,X,y,w,c,a)
    shape({x,proj(x,y),X,proj(X,y),X,proj(X,y+w),x,proj(x,y+w)},c,a)
end
local function qrect(x,X,y,Y,c,a) qline(x,X,y,Y-y,c,a) end
local function pillar(x,w,top,bottom)
    linear(x,0,x+w,0,0,0x613e3d,1,.16,0xffcd87,1,.33,0xc08561,1,.78,0x593e3a,1,1,0x241d28,1)
    qrect(x,x+w,top,bottom)
    qrect(x+w*.72,x+w*.78,top,bottom,0xfbc983,.62)
    for i=0,2 do
        qline(x-4,x+w+4,top+9*i,4,0x412023)
        qline(x-4,x+w+4,top+9*i+4,3,0xffc680)
    end
end
local function bill(x,X,version)
    local z=zAt((x+X)*.5)
    local w=X-x
    qrect(x-5,X+5,-150,58,0x211626)
    qrect(x-1,X+1,-146,54,0xffb65e)
    qrect(x+3,X-3,-141,50,0x1f222b)
    save()
    local y=proj((x+X)*.5,-41)
    translate(x+w*.5,y) scale((w-12)/135,z)
    g.rect(-68,-94,136,180) g.clip()
    local c=version==1 and 0x9f3637 or 0x124758
    linear(0,-97,0,87,0,0xe7a75f,1,.48,c,1,1,0x34192d,1)
    paint()
    disk(24,-36,41,0xffca76)
    for i=1,13 do
        line(-17,-15,-17+cos(i*.35)*164,-15+sin(i*.35)*164,3,0xec9142,.7)
    end
    shape({-64,57,{-61,17,-8,24,-24,-6},{-50,-32,-30,-69,1,-65},
        {30,-64,19,-33,26,-32},30,-21,23,-19,19,-8,4,-6,7,10,
        {18,24,42,21,58,88},-76,88},0x2a1a25)
    disk(-1,-27,4,0xfbd9a6)
    line(-1,-22,-1,-12,1.8,gold)
    disk(-1,-9,4.3,gold)
    edge({-64,44,{-27,25,-11,46,6,22},{19,49,34,47,54,74}},6,0xc34c36)
    edge({-48,53,{-4,31,-9,69,17,34}},2,0xfed295)
    edge({-16,-60,{2,-75,22,-62,22,-39},29,-23,22,-18,17,-8,7,-7},2,0xffab56)
    restore()
end
local function theatre(t)
    qrect(975,2010,-1483,116,0x593334)
    for i=0,5 do
        local x=975+i*155
        local X=x+153
        local top=-1242-102*(i%3)
        linear(x,0,X,0,0,0x944e42,1,.06,0xba7860,1,.18,0x8d5c56,1,1,0x582f39,1)
        qrect(x,X,top,-243)
        qrect(x+30,X-29,top+44,-457,0x143348)
        for j=0,7 do qline(x+30,X-29,-488-j*74,7,0xd19d6c,.72) end
        for j=0,3 do qrect(x+35+j*27,x+39+j*27,top+41,-444,0xbd936d) end
        qrect(x+7,x+13,top+55,-431,0xff9361)
        qrect(x+14,x+17,top+55,-431,0xffcf7b)
        qrect(x+20,x+24,top+55,-431,0xa43231)
        qline(x,X,top,14,0xffc07b)
        if i%2==0 then
            qrect(x+35,X-32,-699,-628,0xe08646,.41)
        end
    end
    -- Finial, terrazzo lines and arch of the entrance tower.
    for j=0,5 do
        local x=1402+j*25
        local top=-894-32*(3-abs(j-3))
        pillar(x,26,top,-366)
        qrect(x+9,x+15,top+13,-404,teal)
        qrect(x+10,x+13,top+13,-404,0xa0ffdf)
        halo(x+11,proj(x,-550),28,288,teal,.44)
    end
    qrect(977,1980,-217,98,0x201622)
    local xs={984,1054,1142,1240,1363,1512,1690,1916}
    for j=1,#xs-1 do
        local x,X=xs[j],xs[j+1]
        local z=zAt(x)
        local width=25*z
        local u=x+width
        pillar(x,width,-213,99)
        if j==2 or j==5 or j==7 then
            bill(u+9,X-10,(j%2)+1)
        else
            for i=0,3 do
                local lo=mix(u,X,i/4)
                local hi=mix(u,X,(i+1)/4)
                linear(lo,0,hi,0,0,0x632f2b,1,.4,0x713d32,1,1,0xb88a56,1)
                qrect(lo,hi,-180,81)
                qrect(lo+2,hi-2,-163,44,i%2==0 and 0x351b25 or 0x2d2129)
                qrect(lo+3,hi-3,-150,-57,0xffaf65,.23)
                qline(lo,hi,-54,3,0xfdb660)
                qrect(hi-3,hi,-170,84,0xfcd07c)
            end
        end
        qline(u,X,-192,13,0xf29b5d)
        halo(x+width*.5,proj(x,-143),65*z,101*z,orange,.48)
        bulb(x+width*.5,proj(x,-128),5*z,1)
    end
    for i=0,5 do qline(974,1950,80+i*8,7,i%2==0 and 0x1a1a22 or 0xbd7950) end
    -- Curved projecting marquee, visible underside and chasing tungsten lamps.
    local function e(x) return 631-301*zAt(x)-57*bell((x-1316)/238) end
    local function roof(x) return e(x)-131*zAt(x) end
    local function strip(fn,F,c)
        M(971,fn(971))
        for x=971,1960,9 do L(x,fn(x)) end
        for x=1960,971,-9 do L(x,F(x)) end
        Z() fil(c)
    end
    linear(0,228,0,603,0,0x733a32,1,.47,0xd88747,1,1,0x5b3030,1)
    strip(e,function(x) return proj(x,-174) end)
    for j=1,5 do
        local u=j/6
        for i=1,41 do
            local x=968+(1.064^i-1)*86
            local z=zAt(x)
            local y=mix(e(x),proj(x,-186),u)
            if x<1948 then bulb(x,y,3.35*z,.82+.18*sin(i*.68-4*t+j*.91)) end
        end
    end
    linear(0,160,0,585,0,0x212335,1,.23,0x612931,1,.75,0x7b302b,1,1,0x242031,1)
    strip(roof,e)
    for _,offset in ipairs({0,9,33,92,119,128}) do
        local y=function(x) return roof(x)+offset*zAt(x) end
        local Y=function(x) return roof(x)+(offset+4)*zAt(x) end
        strip(y,Y,offset==33 and 0x48dcc3 or offset==92 and 0xff6145 or 0xffba69)
    end
    -- A fan of brass sunbursts in the position formerly reserved for signs.
    for i=0,12 do
        local x=996+41*i+3.5*i*i
        if x<1970 then
            save() translate(x,roof(x)+80*zAt(x)) scale(zAt(x)*.95,zAt(x))
            for n=0,10 do
                local a=pi*n/10
                line(0,7,44*cos(a),5-35*sin(a),n%2==0 and 3.4 or 1.65,0xffbd63,.91)
            end
            disk(0,7,12,0x9d312c)
            bulb(0,5,4.6,.9)
            restore()
        end
    end
    for i=0,72 do
        local x=968+5.8*i+.11*i*i
        local z=zAt(x)
        local y=roof(x)
        for j=1,2 do
            local pulse=.22+.78*smooth(-.43,.62,sin(i*.87-11*t+j*1.6))
            bulb(x,y+(j==1 and 22 or 108)*z,6.15*z,pulse)
        end
    end
    for j=1,7 do
        local x=1020+(j/7)^1.7*860
        umbrella(x,proj(x,113),1.1*zAt(x),j%3==0 and 0xa1392e or 0x162d3a,t,0x181626)
    end
end

-- Cast tyres, painted rims, and a glimpse of a brass hub through each spinning wheel.
local function wheel(x,y,rx,ry,spin,lit)
    save() translate(x,y)
    linear(-rx,0,rx,0,0,0x050813,1,.23,0x262b33,1,.35,0x0e121b,1,.77,0x090e14,1,1,0x3b3837,1)
    ellipse(0,0,rx,ry)
    ring(0,0,rx-2,ry-2,3,0x686359,.65)
    local w=rx*.45
    translate(rx*.23,0)
    ellipse(0,0,w*1.31,ry*.71,0x080910)
    ring(0,0,w*1.21,ry*.676,4.9,0x928274)
    ring(0,0,w,ry*.54,4.5,0x204252)
    save() scale(w,ry*.56) rotate(spin)
    for i=0,5 do
        rotate(pi/3)
        shape({-.18,.12,-.052,.98,.08,.91,.14,.08},0xa39985,.59)
    end
    restore()
    ellipse(0,0,w*.55,ry*.273,0x48413a)
    ellipse(1,0,w*.34,ry*.186,0xb99b75)
    if lit then
        edge({-rx*.77,-59,{-rx*.99,-25,-rx*.99,7,-rx*.75,33}},3,0x57809b,.74)
    end
    restore()
end
local function outlines(p,w,c0,c1)
    closefill(p,c0,1,w,c1,1)
end
local function glint(x,y,X,Y,width)
    line(x,y,X,Y,width+3,0x121b23)
    line(x,y,X,Y,width,0x818a88)
    line(x+.5,y-1,X+.5,Y-1,width*.3,0xe3dfc3,.9)
end
local function light(x,y,r,t)
    disk(x,y,r+7,0x0b141f)
    disk(x,y,r+3,0xe1d09f)
    radial(x-r*.2,y-r*.27,2,x,y,r,0,0xffffff,1,.58,0xfffec7,1,1,0xf6b050,1)
    disk(x,y,r)
    halo(x,y,r*3.82,r*3.82,0xffae45,.69)
    halo(x,y,r*2.16,r*1.62,0xffda73,.8)
    disk(x,y,r*.71,0xffffe2)
    halo(x,y,r*6.5,r*.245,0xffd669,.82)
end
local function cab(t,s)
    local spin=18*t+31*s
    wheel(61,-134,49,67,spin)
    wheel(350,-121,53,67,spin)
    wheel(-3,-86,48,86,spin,true)
    local bump=-4*bell((t-4.07)/.075)+3*sin(16*t)*bell((t-4.3)/.3)
    save() translate(0,1.2*sin(17*t)+bump) rotate(.008*sin(8*t)-.021*smooth(3.7,4.4,t))
    shape({-138,-236,418,-237,411,-162,240,-129,174,-101,65,-118,-79,-117},0x05080f)
    shape({97,-474,401,-468,416,-198,162,-157},0x11151c)
    -- Passenger seat, divider and open side.
    shape({273,-431,391,-434,398,-280,324,-272},0x2f4c54)
    shape({284,-321,395,-325,398,-266,307,-253},0x191721)
    outlines({306,-270,408,-285,401,-226,294,-210},3,0x4b2c27,0x14131c)
    for i=0,3 do line(317+i*22,-267,315+i*22,-228,2,0xc69876,.4) end
    shape({238,-448,300,-451,310,-184,252,-168},0x0d1016)
    glint(277,-445,280,-193,4)
    line(286,-223,393,-240,8,0xc8a26d)
    shape({372,-455,411,-477,422,-170,390,-176},0x10161e)
    line(400,-447,412,-189,5,0x505154)
    linear(160,-159,398,-197,0,0x232023,1,.66,0x0b1119,1,1,0x331b20,1)
    shape({152,-179,396,-219,422,-204,420,-167,404,-164,{372,-230,310,-217,285,-141},165,-120})
    edge({186,-163,298,-185,{341,-208,382,-214,416,-192}},6,gold,.91)
    glint(188,-125,287,-145,5)
    -- Steering and the driver under the canopy.
    shape({-153,-299,-96,-499,191,-488,242,-295},0x203546)
    ellipse(55,-396,32,43,0x492b27)
    ellipse(27,-400,17,26,0x976144)
    shape({22,-409,{5,-449,76,-468,88,-412},88,-380,74,-393,69,-416,53,-417},0x121522)
    shape({17,-413,41,-425,55,-409,46,-374,22,-372,11,-383,8,-389,14,-395},0x986144)
    shape({42,-415,56,-412,56,-389,42,-391},0x59372d)
    ellipse(50,-398,6,11,0xa4684b)
    edge({16,-407,23,-409,29,-406},3.3,0x2c1a1f)
    ellipse(21,-402,3.8,2.7,0x1c1b1f)
    disk(20,-403,1.15,cream)
    shape({13,-398,8,-388,18,-388},0xc39468)
    edge({15,-384,23,-387,33,-383},4.3,0x241e26)
    edge({21,-380,29,-379},1.3,0xffb272,.78)
    shape({9,-307,{-3,-374,52,-371,97,-366},{148,-359,126,-305,157,-275}},0x574643)
    shape({83,-350,133,-325,118,-296,39,-296},0x87654d)
    edge({75,-346,23,-309,-33,-315},19,0x925d3e)
    line(-79,-315,74,-317,9,0x0e1923)
    ellipse(-23,-319,14,8,0xad6d47)
    for i=0,14 do
        local y=-472+i*5
        local x=103+sin(y*.06+3*t)*1.5
        disk(x,y,2.7,i%3==1 and gold or 0xcd5122)
    end
    line(104,-402,103,-382,5,0xf7932a)
    -- Bronze mirror arms catch the cinema lights.
    for _,sign in ipairs({-1,1}) do
        local x=sign==-1 and -138 or 184
        local y=-350
        edge({x,y,x+48*sign,y-23,x+55*sign,y-61},5,0x0c1119)
        edge({x,y-1,x+48*sign,y-24,x+54*sign,y-61},1.7,cream,.67)
        ellipse(x+55*sign,y-72,21,31,0x090f18,nil,.1*sign)
        ellipse(x+57*sign,y-73,16,24,0x274256)
        edge({x+47*sign,y-96,{x+60*sign,y-103,x+66*sign,y-97,x+71*sign,y-84}},2.4,0xfdbb79,.8)
    end
    -- Curved windscreen, beads and a single mechanical wiper.
    local wind={-153,-303,{-152,-412,-123,-491,-97,-493},{-20,-510,126,-503,170,-486},
        {192,-442,201,-364,195,-303},{105,-286,-95,-290,-153,-303}}
    save() path(wind) g.clip()
    linear(3,-489,65,-285,0,0x87bbd0,.61,.35,0x245278,.21,1,0x161c28,.54)
    paint()
    shape({-201,-498,27,-503,-115,-265,-224,-387},0x8fc8d9,.31)
    for i=0,5 do
        line(67+i*22,-462,110+i*21,-331,3+i,0xffcb77,.24)
    end
    for i=1,102 do
        local x=-156+355*hash(i+803)
        local y=-504+((hash(i+13)+t*.12)%1)*221
        line(x,y,x-1,y+hash(i+668)*9,.53+hash(i+800)*1.69,0xebeede,.6)
    end
    local a=.18+1.04*sin(t*8.7)
    local x,y=30-132*sin(a),-304-132*cos(a)
    line(30,-304,x,y,5,0x0e141c)
    line(x-85*sin(a-.5),y-85*cos(a-.5),x+78*sin(a-.5),y+78*cos(a-.5),6,0x0b151d)
    restore()
    path(wind) Z() pen(15,0x0d1219)
    path(wind) Z() pen(2.8,0xb7aca0)
    edge({178,-475,{221,-444,236,-301,206,-168}},15,0x0a1218)
    edge({184,-466,{225,-401,232,-303,211,-217}},4,0xffae47,.69)
    -- Black canvas roof with golden brow and rolled edge.
    linear(-61,-563,-38,-471,0,0x517079,1,.16,0x192932,1,.71,0x101520,1,1,0x03060d,1)
    outlines({-143,-461,{-132,-555,-91,-568,-13,-568},{99,-569,268,-551,367,-518},
        {417,-501,429,-472,423,-419},382,-434,173,-470,99,-477,-83,-479},6,nil,0x0c0d14)
    linear(-86,-519,283,-474,0,0xfb921b,1,.5,0xffbd30,1,.73,0xcd670d,1,1,0xff9430,1)
    shape({-139,-508,{-84,-550,84,-536,166,-519},399,-478,421,-449,
        418,-410,178,-463,{68,-492,-87,-481,-146,-453}})
    edge({-137,-505,{-80,-545,52,-544,165,-518},401,-474},2.9,0xffdb73)
    edge({-140,-459,{-69,-485,81,-495,176,-467},418,-413},5,0x182532)
    for i=0,5 do
        line(211+i*36,-498+i*5.4,207+i*36,-483+i*8,2,0x5e351c,.45)
    end
    -- Curved pressed steel nose and grille.
    radial(-71,-320,12,-68,-263,232,0,0x36464c,1,.4,0x162633,1,.73,0x101318,1,1,0x33251f,1)
    outlines({-160,-302,{-109,-281,145,-288,201,-302},201,-174,{194,-120,102,-117,46,-119},
        -59,-125,{-153,-134,-180,-208,-160,-302}},5,nil,0x080c16)
    linear(-154,0,209,0,0,0xe98413,1,.38,0xffc736,1,.69,0xf5a917,1,1,0x9e4d12,1)
    shape({-164,-319,{-58,-298,109,-297,196,-317},208,-268,
        {120,-246,-89,-242,-166,-265}})
    edge({-163,-317,{-48,-300,110,-300,194,-315}},4,0xffdd89,.87)
    edge({-162,-265,{-46,-245,94,-245,208,-268}},3,0x0e1922)
    edge({-157,-244,{-76,-226,83,-228,195,-245}},3,0xb2c6c0,.44)
    for i=0,3 do
        edge({-122,-179+i*8,{-33,-156+i*8,103,-158+i*8,157,-181+i*8}},3,0x55616b,.87)
    end
    for _,side in ipairs({-1,1}) do
        local x=side==-1 and -128 or 158
        ellipse(x,-212,21,27,0x080e16)
        ellipse(x,-212,16,19,0xb85415)
        ellipse(x-2,-215,12,14,0xffb934)
        halo(x,-215,57,48,0xff8924,.42)
        for i=1,3 do line(x-13,-225+i*6,x+12,-225+i*6,2,0x7a491e,.65) end
    end
    -- Low chrome crash bar wrapping both cheeks.
    local bumper={-156,-192,{-171,-158,-135,-136,-69,-135},72,-135,{151,-135,182,-157,182,-197}}
    edge(bumper,12,0x080e17)
    edge(bumper,8,0x8c928e)
    edge(bumper,3,0xffdfa4)
    for _,x in ipairs({-51,43}) do glint(x,-161,x-4,-75,8) end
    radial(-19,-166,6,-9,-137,71,0,0xffca52,1,.64,0xe77c08,1,1,0x6c3016,1)
    outlines({-73,-98,{-69,-183,38,-203,68,-122},59,-86,{49,-156,-36,-164,-73,-98}},3,nil,0x181723)
    edge({-67,-116,{-30,-180,45,-163,66,-108}},3.2,0xfce09c)
    light(-8,-227,37,t)
    restore()
end

local function route(t)
    local x,s=keys({
        {0,822,.202},{1.24,842,.282},{2.54,818,.426},{3.33,766,.627},
        {3.76,702,.867},{4,610,1.08},{4.33,386,1.345},{4.7,8,1.725},
        {5,-509,2.17},{5.47,-1520,2.74},{6,-2980,3.74}},t)
    return x,631+163*s,s
end
local function vehicle(t,x,y,s)
    save() translate(x,y) scale(s,s)
    cab(t,s)
    restore()
end

local function streetLevel(x)
    return 638+max(0,x-797)*.12+max(0,822-x)*.155
end
local function mirror(city,t)
    local ref=warped(city,0,629,1920,451,125,175,function(x,y,i,j)
        local z=y-streetLevel(x)
        local u=x*.017+sin(x*.008-y*.029+t*.75)
        local d=sin(j*.36+t*2.1+u)+.49*sin(j*1.7-u*2.3-t*5.1)+.35*sin(j*.85+x*.11-t*3.1)
        local f=.76+.31*sin(j*.32-u*.62-t*2.29)+.16*sin(x*.028-y*.05+t*.91)
        return x+(4+.029*z)*d,y-2*z+(7+.103*z)*d,.17*clamp(f+.39)+.48*f*smooth(-4,35,z)
    end)
    -- Paint the reflected image only onto water.
    save()
    M(-1,streetLevel(-1)) L(809,streetLevel(809)) L(1922,streetLevel(1922)) L(1922,1081) L(-1,1081) Z() g.clip()
    linear(0,640,0,1080,0,0x37607b,1,.4,0x142d42,1,1,0x0b172a,1)
    paint()
    blend(ref,.83,screen)
    blend(g.blur(ref,6),.44,screen)
    restore()
    for i=1,537 do
        local x=hash(76+i)*1940-20
        local y=mix(streetLevel(x)+2,1094,hash(i+3152))
        local f=(y-617)/480
        local a=.63+.37*sin(i+t*4)
        local w=(7+hash(i+812)*59)*f
        local c=(x>1030 or x<547) and 0xfabc81 or 0x89c5d5
        line(x-w,y,x+w*a,y+.45,1+1.94*f,c,(.062+.29*hash(i+641))*a)
    end
end
local function motorRef(car,x,y,s,t)
    if x+475*s<-51 then return end
    local ref=warped(car,0,y-130*s,1920,1080-y+130*s,113,132,function(X,Y,i,j)
        local dx=(X-x)/s
        local dy=Y-y
        local f=sin(j*.43+X*.024+1.66*t)+.6*sin(j*1.69-t*5.1-X*.052)
        local skew=58*s*smooth(92,425,dx)
        local fz=dy+skew
        return X+f*(6+fz*.039),y-skew-fz*(1.014+f*.174)-f*7,.62*smooth(-20,12,fz)
    end)
    blend(ref,.78)
    halo(x+141*s,y-34*s,521*s,95*s,0x02070f,.92)
    halo(x+134*s,y-39*s,362*s,49*s,0x02060d,.97)
    for _,v in ipairs({{0,0},{61,-67},{350,-54}}) do
        local wx,wy=x+v[1]*s,y+v[2]*s
        halo(wx,wy,132*s,24*s,0x01040a,.98)
        ellipse(wx,wy-1,64*s,8*s,0x02050c,.81)
    end
    local start=y+189*s
    halo(x-8*s,start,131*s,195*s+90,0xffc360,.37)
    halo(x-8*s,start,57*s,165*s+112,0xffbd67,.47)
    for i=1,182 do
        local v=i/182
        local yy=y+v*(1082-y)
        local light=smooth(.01,.38,v)*(.3+.7*bell((yy-start)/163))
        local h=sin(i*1.14+t*2.47+x*.012)*.45+sin(i*.24-t*3.1)*.55
        local jitter=(13+v*34)*h
        local w=(9+29*s+32*v)*(.64+.36*sin(i*2.1+t*4.3))
        local xx=x-9*s+jitter
        line(xx-w,yy,xx+w,yy,1+2.45*hash(i+87),lamp,light*(.69+.2*h))
    end
end

local function shower(t,layer)
    local n=({1981,1375,128})[layer]
    local k=({.54,1,2.34})[layer]
    local r=randoms(12008+layer*1871)
    for i=1,n do
        local velocity=r(729,1368)*k
        local x=(r(0,2016)-t*velocity*.206)%2016-46
        local y=(r(0,1300)+t*velocity)%1300-82
        local w=r(.63,1.49)*k
        local h=velocity*.024
        local a=r(.11,.38)
        local c=x>1050 and 0xf4dcc8 or 0xc0e5f6
        line(x,y,x+h*.204,y-h,w,c,a)
    end
end
local function rainRings(t)
    local r=randoms(369)
    for i=1,1088 do
        local x=r(0,1920)
        local base=streetLevel(x)
        local y=r(base+4,1095)
        local z=(y-610)/460
        local f=(t*r(1.35,2.4)+r())%1
        local d=(5+24*z)*sqrt(f)
        local c=x>1079 and 0xffdfbb or 0xcbe9fc
        if f<.27 then
            local rise=sin(f/.27*pi)*z*13
            line(x-1,y,x-2,y-rise,1.5,c,.64*(1-f/.27))
            line(x+1,y,x+3,y-rise*.88,1,c,.64*(1-f/.27))
        end
        ring(x,y,d*1.32,d*.167,.7+z*.63,c,(1-f)*.43)
    end
end

-- Bands of neighbouring water parcels leave the tyre with correlated speed.
-- The top of each band is free, then separates into individual falling drops.
local function spray(t,x,y,z,facing,seed,magnitude)
    if t<=0 or t>1.36 then return end
    local r=randoms(seed)
    local function launch(u)
        local crest=.43+.55*sin(pi*u)^.7
        local h=crest*(.71+.14*sin(23*u+seed)^4+.06*sin(76*u)^8+.12*noise(u*17,seed))
        local dx=(276+669*u)*facing
        local v=(508+557*h)*magnitude
        local lag=(1-u)*.087
        return dx,v,lag
    end
    local function parcel(u,a)
        local vx,v,lag=launch(u)
        local age=max(0,t-lag)
        local up=(v*age-1031*age^2)*a
        local spread=age*vx
        local xx=x+z*(spread*(.14+.86*a^.68)+facing*(9+u*31)*smooth(0,.13,age))
        local yy=y+z*(u*38*smooth(0,.21,age)+spread*facing*.087-max(0,up))
        return xx,yy,up
    end
    local alpha=smooth(0,.15,t)*(1-smooth(.29,1.02,t))
    local cap={}
    for i=0,116 do
        local u=i/116
        local xx,yy=parcel(u,1)
        cap[#cap+1]=xx cap[#cap+1]=yy
    end
    local tint= facing>0 and 0xffd5a3 or 0xa5e0f7
    linear(x,y-241*z,x,y+130*z,0,tint,.77*alpha,.31,0xb6d3dd,.41*alpha,.83,0x578298,.45*alpha,1,0x294759,.13*alpha)
    spline(cap)
    for i=116,0,-1 do local xx,yy=parcel(i/116,0) L(xx,yy) end
    fil()
    stroke(cap,3*z,0xe5f8f9,.56*alpha)
    -- Sea-glass edges and mist around the rising fan.
    for i=1,381 do
        local u=r()
        local a=r(.17,1)
        local xx,yy=parcel(u,a)
        local c=i%2==0 and 0xb5d6df or 0xffefdc
        local rad=z*r(1.7,14.1)*smooth(0,.115,t-(1-u)*.087)
        if rad>.1 then halo(xx,yy,rad*1.27,rad,c,.37*alpha) end
        if i%3==0 then disk(xx,yy,rad*.113,c,.93*alpha) end
    end
    for i=1,64 do
        local u=r()
        local p0,p1=parcel(u,.11)
        local mx,my=parcel(u,.74)
        local px,py=parcel(u,1)
        stroke({p0,p1,mx+2*facing,my,px,py},z*r(.5,3.55),tint,r(.06,.29)*alpha)
    end
    for i=1,498 do
        local u=r()
        local vx,v,lag=launch(u)
        local age=t-lag-r(-.058,.167)
        vx=vx*r(.72,1.28)
        v=v*r(.32,1.46)
        local up=v*age-1031*age^2
        local rad=r(.45,2.71)*z
        local xx=x+z*(age*vx+facing*r(3,89))
        local yy=y+z*(r(-8,59)+abs(age*vx)*.126-up)
        if age>0 and up>0 then
            line(xx,yy,xx-vx*.007*z,yy+(v-2062*age)*.007*z,rad,tint,.84*alpha)
        end
    end
end
local function wake(t)
    local age=t-4
    if age<0 then return end
    for i=0,17 do
        local q=age-i*.031
        if q>0 then
            local x=606-i*23
            local y=812+i*3.71
            local r=59+410*sqrt(q)+27*sin(i)
            local a=(1-smooth(.2,2.55,q))*smooth(0,.24,q)
            for n=1,73 do
                local u=(n/73)*tau
                local d=5*sin(i*1.8+u*8+t*4)+8*cos(u*4+i*3)
                local xx=x+cos(u)*(r+d)
                local yy=y+sin(u)*(.201*r+d)
                if n==1 then M(xx,yy) else L(xx,yy) end
            end
            Z() pen(2.15,0xbce2f1,a*.35)
            for n=1,25 do
                local u=hash(i*21+n)*tau
                local d=sin(n+i)
                line(x+cos(u)*(r+d)-18,y+sin(u)*(.201*r+d),x+cos(u)*(r+d)+22,y+sin(u)*(.201*r+d),2.47,0xf3f2da,a*.33)
            end
        end
    end
end
local function tyreFoam(x,y,s,t,seed)
    if x+300*s<0 then return end
    local r=randoms(seed)
    halo(x+26*s,y+3*s,141*s,24*s,0x82b0c4,.53)
    for j=1,133 do
        local side=j%3==1 and -1 or 1
        local f=(t*r(1.8,3)+r())%1
        local xx=x+s*(side*(20+f*r(18,148))+31*f)
        local yy=y+s*(r(-6,11)-f*(1-f)*r(32,141))
        local c=j%3==0 and 0xf2d3a1 or 0xbbe1ed
        line(xx,yy,xx+side*s*r(0,5),yy+s*(1-2*f)*r(1,4),r(.91,2.41)*s,c,(1-f)*.87)
        if j%4==0 then halo(xx,yy,s*19,s*8,c,.3*(1-f)) end
    end
    for j=-3,3 do
        edge({x-49*s,y+3*j*s,{x-32*s,y+4*s+j,x+54*s,y+16*s+j,x+136*s,y-15*s*j}},1.53*s,0xc2e2e8,.45)
    end
end

return function(t)
    skyline(t)
    blend(g.blur(g.copy(),2.55))
    market(t)
    theatre(t)
    shower(t,1)
    halo(798,563,555,269,0x6e93b3,.18)
    local city=g.copy()
    mirror(city,t)
    rainRings(t)
    wake(t)
    local x,y,s=route(t)
    if t<5.5 then
        local car=through(vehicle,t,x,y,s)
        motorRef(car,x,y,s,t)
        blend(car)
        tyreFoam(x-3*s,y-2*s,s,t,827)
        tyreFoam(x+350*s,y-54*s,s*.81,t,319)
        halo(x-7*s,y-223*s,232*s,217*s,0xffc452,.21)
        for side=-1,1,2 do
            spray(t-4,610,805,1.16,side,245+side,1.08+side*.045)
            if t>4.09 then
                local xx,yy,ss=route(4.21)
                spray(t-4.19,xx,yy,ss*.91,side,348+side,.83-side*.09)
            end
        end
    end
    -- Continuous thin runoff from the edge of the left awnings.
    for j=1,16 do
        local x=13+j*31+8*hash(j)
        local y=326+x*.34
        for i=1,9 do
            local u=(i*43+51*hash(j)+1046*t)%353
            line(x-u*.055,y+u,x-u*.055-1.15,y+u+21,1.24,0xb8d7e9,.48*(1-u/353))
        end
    end
    shower(t,2)
    shower(t,3)
    return 5
end
