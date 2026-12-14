-- THE ROSE COURT
-- A sunlit Moorish arcade and a dance on a shallow sheet of water.
local gold,bright,bronze=0xe9a53e,0xffeb91,0x9a4c22
local tile,shade,blue=0x176775,0x123044,0x1b5061
local stone,lime,ochre=0xead09b,0xffedbe,0xbc7846
local wine,red,darkrose,coral=0x890d27,0xce1525,0x450e26,0xf84838
local skinDark,skin,skinLight,skinSun=0x703029,0xc96845,0xec9a60,0xffc791
local hair=0x201423
local function flower(x,y,rad,tone,turn)
    save() translate(x,y) rotate(turn) scale(rad,rad)
    disk(0,0,.87,darkrose)
    for i=0,12 do
        local v=(13-i)/13
        local a=i*2.37
        local X,Y=cos(a)*v*.64,sin(a)*v*.64
        local c=tint(wine,tone,.55+.43*sin(6*a))
        ellipse(X,Y,.57*sqrt(v),.39*sqrt(v),c,1,a+1.76)
        edge({X-.21*v,Y,{X-.18*v,Y-.22*v,X+.11*v,Y-.23*v,X+.23*v,Y-.09*v}},.045,tint(c,0xffbd77,.34))
    end
    restore()
end

local function arch(cx,y,rx,ry,band,n,shadow)
    local function point(a,z)
        return cx+cos(a)*(rx+z*band),y-sin(a)*(ry+z*band)
    end
    for i=0,n-1 do
        local p,q=pi*i/n,pi*(i+1)/n
        local u=i/n
        local c=i%2==0 and 0xa44a37 or lime
        local light=.51+.46*abs(cos(1.16+pi*u))
        c=tint(pale(c,light),0x2a3442,shadow)
        local function wedge(f,F)
            M(point(p,f))
            for j=1,5 do L(point(mix(p,q,j/5),f)) end
            for j=5,0,-1 do L(point(mix(p,q,j/5),F)) end
            Z()
        end
        wedge(0,1)
        col(c) g.fill_preserve() pen(1.2,tint(c,0xead9a3,.23))
        wedge(-.39,0)
        fil(tint(c,0x231c28,.52))
    end
    for _,edge_ in ipairs({-.44,-.17,.012,.94,1.06,1.17}) do
        M(point(0,edge_))
        for i=1,88 do L(point(i/88*pi,edge_)) end
        pen(edge_==1.17 and 5 or 2.24,edge_<0 and 0x523336 or edge_<1 and ochre or stone)
    end
end
local function capital(x,y,z)
    save() translate(x,y) scale(z,z)
    linear(-38,0,36,0,0,ochre,1,.27,lime,1,.61,stone,1,1,0x7c4a39,1)
    shape({-45,0,45,0,39,19,34,33,24,39,-24,39,-34,33,-39,19})
    rect(-49,-5,98,9,0x80472d)
    rect(-49,-5,98,4,lime)
    for i=-3,3 do
        ellipse(i*10,17,4.5,8.73,tint(0x5c3b35,ochre,.24),.81,i*.073)
        ellipse(i*10-1,19,2.13,6.43,lime,.72,i*.073)
    end
    for i=1,3 do rect(-30,28+i*4,60,3,i==2 and ochre or stone) end
    restore()
end
local function column(x,y,foot,z)
    local w=z*24
    local h=foot-y
    g.rect(x-w,y,2*w,h)
    linear(x-w,0,x+w,0,0,0xad7454,1,.18,0xffe3a2,1,.38,0xffffd5,1,.78,0xca9464,1,1,0x674433,1)
    fil()
    for i=1,7 do line(x-w+i*w*.25,y+34*z,x-w+i*w*.25,foot-37*z,1.8*z,0x653d32,.25) end
    for i=0,5 do
        local d=(6-i)*5*z
        local a=w+z*(12-i*1.24)
        rect(x-a,foot-d,2*a,z*5.5,i%2==0 and ochre or stone)
    end
    capital(x,y,z)
end
local function mosaic(x,y,w,h,z)
    rect(x,y,w,h,shade)
    local d=28*z
    for i=1,floor(w/d) do
        for j=1,floor(h/d) do
            local xx=x+(i-.5)*d
            local yy=y+(j-.5)*d
            local f=d*.47
            local c=(i+j)%2==0 and 0x48928d or 0x2c7680
            shape({xx-f,yy,xx,yy-f,xx+f,yy,xx,yy+f},c)
            shape({xx-f*.54,yy-f*.54,xx+f*.54,yy-f*.54,xx+f*.54,yy+f*.54,xx-f*.54,yy+f*.54},(i+j)%2==0 and 0x194c5f or 0x1e545a)
            disk(xx,yy,2.5*z,0xf7b661)
        end
    end
end
local function lamp(x,y,z)
    save() translate(x,y) scale(z,z)
    line(0,-742,0,0,3,0x543324)
    halo(0,34,89,111,0xffc45c,.33)
    closefill({0,-9,-22,11,-18,66,0,84,18,66,22,11},0xc77739,1,5,0x402929)
    closefill({0,3,-13,16,-9,61,0,72,9,61,13,16},0xffde7b,1,3,0x754525)
    line(0,0,0,78,2,0x7e431a)
    for _,d in ipairs({13,27,58}) do line(-22,d,22,d,3,0x764322) end
    disk(0,86,5,0x463028)
    restore()
end
local function garden()
    linear(0,72,0,648,0,0xffdc91,1,.45,0xffefbc,1,1,0xf7b051,1)
    paint()
    local r=randoms(6724)
    for i=1,20 do
        local x=(i-.5)*103
        local h=r(71,379)
        local c=tint(0x15483c,0x9eba63,r())
        ellipse(x,610-h*.5,r(29,39),h*.53,c)
        for j=1,74 do
            local u=r()
            local xx=x+r(-36,32)*sin(pi*u)^.53
            ellipse(xx,606-h*u,r(4,17),r(8,27),tint(c,0xd6d360,r()*.73),.76)
        end
    end
    for i=1,213 do
        local x,y=r(0,1920),r(500,619)
        ellipse(x,y,53,39,tint(0x1b513e,0x9aa342,r()))
        for m=1,6 do disk(x+r(-45,37),y+r(-29,9),r(2,6),m%3==0 and 0xc53536 or 0xffdb79,.72) end
    end
    halo(837,267,492,420,lime,.74)
    rect(0,585,1920,35,0xb2774b)
    rect(0,582,1920,9,lime)
    for i=0,6 do
        local x=31+i*313
        arch(x,401,126,146,29,19,.18)
        column(x+156.5,401,603,.73)
        linear(0,72,0,225,0,0x8b6247,1,.37,0xdb9b61,1,1,0xffe4a4,1)
        rect(x-160,0,320,232)
        for j=1,13 do
            local u=x-162+23*j
            ellipse(u,176,7,27,0x6b473c,.69)
            ellipse(u+1,181,4,22,0x393344,.72)
        end
        rect(x-161,203,322,11,ochre)
        rect(x-161,211,322,6,lime)
    end
    halo(905,277,472,364,0xffdaa6,.24)
end
local function walls()
    linear(0,0,0,618,0,0xba7751,1,.23,0x8d4a3c,1,.72,0x633b36,1,1,0x392c2d,1)
    rect(0,0,1920,1080)
    local grove=g.blur(through(garden),2.36)
    for i=-1,1 do
        local x=960+702*i
        local exterior={x-261,630,x-261,343,{x-261,216,x-180,85,x,85},{x+180,85,x+261,216,x+261,343},x+261,630}
        save() path(exterior) g.clip()
        blend(grove)
        restore()
        arch(x,342,274,268,65,27,.066)
        for _,s in ipairs({-1,1}) do
            column(x+s*295,342,620,1.17)
            column(x+s*346,342,621,1.24)
        end
        rect(x-267,600,534,23,0xca824f)
        rect(x-267,598,534,6,stone)
        lamp(x-192,278,.67)
        lamp(x+192,278,.67)
    end
    rect(0,621,1920,18,0x85503d)
    rect(0,614,1920,9,lime)
    for _,s in ipairs({-1,1}) do
        save() translate(960,0) scale(s,1)
        local depths={342,492,725,1077}
        for i=1,#depths-1 do
            local x,X=depths[i],depths[i+1]
            local z=x/421
            local top=451-.378*x
            local foot=454+.482*x
            local mid=(x+X)*.5
            local radius=(X-x)*.43
            local rise=x*.42
            linear(x,0,X,0,0,0x452738,1,.54,0x563330,1,1,0x3d2731,1)
            rect(x-1,0,X-x+2,foot)
            local opening={mid-radius,foot,mid-radius,top,{mid-radius,top-rise*1.38,mid+radius,top-rise*1.38,mid+radius,top},mid+radius,foot}
            save() path(opening) g.clip()
            linear(mid-radius,0,mid+radius,0,0,shade,1,.66,0x185557,1,1,0x10323e,1)
            paint()
            for j=0,8 do line(x+(X-x)/8*j,top,x+(X-x)/8*j,foot,1.4,0x58a19a,.42) end
            mosaic(x,foot-x*.32,(X-x),x*.32,z*.71)
            lamp(mid,top+18,z*.84)
            restore()
            arch(mid,top,radius,rise,21*z,19,.19)
            column(x,top,foot,z*1.29)
            column(X,top,451+.482*X,z*1.62)
            line(x+32,foot,X,451+.482*X,13*z,0x6b4236)
            line(x+27,foot-3,X,448+.482*X,5*z,stone)
        end
        restore()
    end
end
local function vines(t)
    local r=randoms(7281)
    for side=-1,1,2 do
        save() translate(side==1 and 0 or 1920,0) scale(side,1)
        for j=1,23 do
            local x=r(-66,448)
            local length=r(78,489)*(1-x/665)
            local f=j*57
            local function point(u) return x-28*u+41*sin(u*3+f)+8*u*sin(2*t+j),u*length-33 end
            local prevX,prevY=point(0)
            for k=1,15 do
                local u=k/15
                local X,Y=point(u)
                line(prevX,prevY,X,Y,2.7,0x26312b)
                local a=r(-1.9,1.6)+.094*sin(3*t+j)
                local c=tint(0x092e26,0x627732,r())
                ellipse(X,Y,r(11,29),r(4,13),c,.95,a)
                line(X-7*cos(a),Y-7*sin(a),X+12*cos(a),Y+12*sin(a),1.27,0x96a657,.5)
                if r()>.876 then flower(X,Y,r(9,21),coral,r()*tau) end
                prevX,prevY=X,Y
            end
        end
        restore()
    end
end
local function courtyard(t)
    walls()
    vines(t)
    halo(659,120,651,624,0xffbd60,.18,.31)
    local above=g.copy()
    local function baseline(x)
        return max(630,456+.458*abs(x-960))
    end
    save()
    M(0,baseline(0)) L(583,630) L(1337,630) L(1920,baseline(1920))
    L(1920,1080) L(0,1080) Z() g.clip()
    linear(0,628,0,1080,0,0xe2b67b,1,.42,0xbcaa84,1,1,0x43767b,1)
    paint()
    local function px(i,y) return 960+i*(y-455)*.301 end
    for i=-21,21 do line(px(i,625),625,px(i,1090),1090,2.6,0x353f41,.78) end
    for j=1,20 do
        local y=455+157/(1-j*.056)
        local Y=455+157/(1-(j+1)*.056)
        if y>1092 then break end
        local mid=(y+Y)/2
        line(0,y,1920,y,3,0x39494a,.88)
        for i=-19,18 do
            local a,X,b=px(i,mid),px(i+.5,y),px(i+1,mid)
            local x=px(i+.5,Y)
            local q={a,mid,X,y,b,mid,x,Y}
            local c=(i+j)%2==0 and 0x155169 or 0x2d7672
            shape({px(i,y),px(i+1,y),px(i+1,Y),px(i,Y)},c,.58)
            closefill(q,0x29565d,.66,1.4,0x96ab84,.76)
            ellipse((a+b)*.5,mid,(b-a)*.078,(Y-y)*.092,0xdbad69,.72)
        end
    end
    shape({-10,745,1247,631,1799,741,7,1006},0xffcc6a,.26)
    local mirror=warped(above,0,625,1920,455,146,128,function(x,y)
        local z=y-baseline(x)
        local d=sin(y*.21+x*.037+1.93*t)+.54*cos(y*.43-x*.069+4.5*t)+.49*sin(y*.53+t*5.74+x*.018)
        return x+3*d,2*baseline(x)-y+7*d,.51+.14*clamp(abs(z)/330)
    end)
    blend(mirror,.91)
    halo(909,796,762,259,0xf7e3af,.29)
    for i=1,241 do
        local x,y=1920*hash(i),630+450*hash(i+64)
        local a=sin(4*t+i*31)*.5+.5
        line(x,y,x+9+hash(i+381)*47,y,1.6,lime,a*.52)
    end
    restore()
end

-- The supporting toe is the origin of the turning figure. Horizontal rings
-- in local space project as ellipses because the camera sees the tile plane.
local floorY=854
local pivotX=956
local elevation=.179
local function spin(t)
    local ramp=.38
    if t<=1.5 then return 0 elseif t>=4.5 then return 2*tau end
    local function integral(q)
        if q<ramp then
            local u=q/ramp
            return ramp*(u^3-.5*u^4)
        else return q-.5*ramp end
    end
    local a=t-1.5
    local dist=a<1.5 and integral(a) or 3-ramp-integral(3-a)
    return tau*2*dist/(3-ramp)
end
local function body(t)
    local turn=spin(t)
    local wind=smooth(1.45,1.99,t)*smooth(4.84,4.15,t)
    local raise=smooth(.62,1.53,t)*smooth(5.12,4.48,t)
    local flare=smooth(1.56,2.36,t)*smooth(5.36,4.38,t)
    local drop=max(0,t-4.87)
    local settle=sin(drop*15)*exp(-3.7*drop)
    local lean=mix(.115*cos(t*1.95),.036*cos(turn),raise)
    local x=pivotX+17*(1-raise)+13*cos(turn)*raise
    local y=445-18*raise-4.21*sin(t*2.78)+11*(1-raise)*bell((t-4.96)/.229)+5.2*cos(2*turn)*wind
    local upper=turn+.18*sin(turn*.5)*raise+.17*sin(1.96*t)*(1-raise)
    local head=turn-.56*sin(turn)+.27*sin(2.1*t-.82)*(1-raise)
    local shoulderX=x-157*lean
    local shoulderY=y-154
    local function project(X,Y,Z,angle)
        local a=angle or turn
        local d=Z*cos(a)-X*sin(a)
        return x+X*cos(a)+Z*sin(a),Y+d*elevation,d
    end
    return {t=t,turn=turn,wind=wind,raise=raise,flare=flare,settle=settle,
        lean=lean,x=x,y=y,upper=upper,head=head,sx=shoulderX,sy=shoulderY,P=project}
end

local function limb(x,y,X,Y,w,W,c0,c1,c2,roundness)
    local len=length(X-x,Y-y)
    if len<.01 then return end
    save() translate(x,y) rotate(atan(Y-y,X-x))
    local v=roundness or 1
    local f=(Y-y)/len>0 and 1 or -1
    linear(0,-w*f,0,w*f,0,c0,1,.43,c1,1,.91,c2,1,1,c1,1)
    shape({0,-w,{len*.31,-w*v,len*.73,-W*1.23,len,-W},
        {len+W*1.25,-W,len+W*1.25,W,len,W},
        {len*.66,W*1.25,len*.24,w*v,0,w},{-w*1.22,w,-w*1.22,-w,0,-w}})
    restore()
end
local function legs(B)
    local P,t,a=B.P,B.t,B.turn
    local raised=B.raise
    local function shoe(planted)
        local sign=planted and -1 or 1
        local hx,hy,hz=P(sign*34,B.y+53,0)
        local kx,ky,kz,ax,ay,az,tx,ty,tz
        if planted then
            kx,ky,kz=P(-14,636-14*raised,6+27*(1-raised))
            local u=-34+22*raised
            tx,ty,tz=pivotX,floorY,0
            ax=pivotX+sin(a-.28)*u-5*cos(a)
            az=cos(a-.28)*u
            ay=floorY-36-36*raised+elevation*az
        else
            kx,ky,kz=P(47+18*raised,638-32*raised,43*raised)
            ax,ay,az=P(87-53*raised,floorY-41-93*raised,-17-108*raised)
            tx,ty,tz=P(118-57*raised,floorY-4-71*raised,17-116*raised)
        end
        local depth=planted and 1 or .86+.09*cos(a)
        limb(hx,hy,kx,ky,32,21,pale(skinDark,depth),pale(skin,depth),pale(skinLight,depth),1.14)
        limb(kx,ky,ax,ay,21,11.4,pale(skinDark,depth),pale(skin,depth),pale(skinLight,depth),1.33)
        local shoeX=tx+(ax-tx)*.15
        local shoeY=ty-12
        limb(ax,ay,shoeX,shoeY,11,13,0x5d2521,0xc46542,0xedaf78,.92)
        -- Low velvet slippers tied over the instep.
        local v=length(tx-ax,ty-ay)
        save() translate(ax,ay) rotate(atan(ty-ay,tx-ax))
        linear(0,-14,0,14,0,0x4f1324,1,.37,0xd7222d,1,.83,0x790e2e,1,1,0x41162a,1)
        shape({4,-11,{v*.4,-6,v*.59,-14,v-13,-14},
            {v+5,-14,v+3,12,v-13,14},{v*.64,12,v*.3,10,0,10},
            {v*.54,5,v*.59,-6,4,-11}})
        edge({3,-10,{v*.45,-4,v*.57,-12,v-12,-12}},2.4,0x6d1024)
        edge({v*.41,-8,{v*.76,0,v*.66,9,v*.5,10}},1.84,bright)
        edge({1,-10,{v*.25,-7,v*.42,7,v*.56,10}},3.43,wine)
        edge({5,11,{v*.26,4,v*.31,-5,v*.46,-9}},3.07,wine)
        flower(v-15,0,6.8,coral,.52)
        restore()
        edge({ax-10,ay+4,{ax-4,ay+10,ax+5,ay+9,ax+11,ay+4}},3.71,wine)
        edge({ax-10,ay,{ax-4,ay+5,ax+5,ay+5,ax+11,ay}},2.61,gold)
        if planted and raised<.96 then
            line(ax-6,ay+8,ax-6,floorY+az*elevation-66*raised,7,0x45131e)
        end
        if not planted and raised<.96 then
            line(ax-2,ay+7,ax-2,ty-9-25*raised,6,0x5b1727)
        end
    end
    if sin(a)*89+cos(a)*105>0 then shoe(false) shoe(true) else shoe(true) shoe(false) end
end

local tiers={{0,.288},{.216,.483},{.413,.682},{.592,.861},{.774,1.025}}
local function skirt(B)
    local t,F=B.t,B.flare
    local tail=B.settle
    local function point(phi,v,hem,tier)
        local phase=phi-spin(t-.262*v*v)-.38*v*tail
        local a=phase+.143*sin(v*4.3+t*1.78)
        local q=sin(a*8-3*v+.29*sin(6*a))+.34*sin(a*13+6*v+.57*sin(t*3))
        local z=sin(11*a+5*v+t*.83)+.27*sin(17*a+3*t)
        local c=sin(a*3-2*v+1.38*t)
        local f=F*(1+.041*sin(phi*3-t*5.17-v*4.18))+.065*tail
        local radius=49+mix(148*v^1.43,407*v^.933,f)
        local foreshorten=.12+.88*cos(phi)^2
        radius=radius+8*hem+foreshorten*((5*v+9*v*v)*q+hem*8.3*z+11*v*f*c)
        local depth=radius*cos(phi)
        local lean=14*v*F*sin(t*4.7)+13*v*tail
        local x=B.x+radius*sin(phi)+lean
        local drop=mix(329*v,140*v^.85,f)+29*tail*v
        local fY=f*(8*q+18*c+9*sin(5*a+4*t)+5.1*cos(phi*7+v*17))*v
        local y=B.y+drop+fY+(5+7*v)*hem*z*(.56+.44*foreshorten)+depth*elevation
        local light=.44+.32*cos(8*a-3*v+.29*sin(6*a))+.093*sin(13*a+6*v)+.094*cos(11*a+5*v+t*.83)
        light=light+.17*cos(phi+.87)+.08*f*hem*z
        return x,y,depth,light,a
    end
    local function shade(q)
        if q<.23 then return tint(0x360a21,0x7c0b20,smooth(-.22,.23,q)) end
        if q<.7 then return tint(0x7c0b20,0xcd1022,smooth(.23,.7,q)) end
        return tint(0xcd1022,0xff5942,smooth(.7,1.27,q))
    end
    -- The back half, plus the dark inner lining behind the legs.
    local n=176
    local function hemPath(near,v)
        local p={}
        for j=0,n do
            local phi=(near and 0 or pi)+pi*(j/n-.5)
            local x,y=point(phi,v,1,5)
            p[#p+1]=x p[#p+1]=y
        end
        return p
    end
    local face=hemPath(true,1.025)
    local back=hemPath(false,1.025)
    local lining={}
    for _,p in ipairs({face,back}) do for _,a in ipairs(p) do lining[#lining+1]=a end end
    linear(B.x,B.y+43,B.x,B.y+329,0,0x430e25,1,.36,0x610b2e,1,1,0x270d20,1)
    polygon(lining) fil()
    stroke(back,7.2,0x8c3c25)
    stroke(back,2.34,gold)
    legs(B)
    -- An opaque base bridges the irregular gathers and overlapping tiers.
    M(B.x-48,B.y-8)
    L(B.x+48,B.y-8)
    for i=1,25 do L(point(pi/2,i*.04,0,1)) end
    for i=#face-1,1,-2 do L(face[i],face[i+1]) end
    for i=25,1,-1 do L(point(-pi/2,i*.04,0,1)) end
    fil(0x6f1126)
    local function panel(J)
        local lo,hi=tiers[J][1],tiers[J][2]
        local start,last={},{}
        for j=0,n do
            local u=pi*(j/n-.5)
            start[j]={point(u,lo,0,J)}
            last[j]={point(u,hi,1,J)}
        end
        local function section(j)
            local a,b,c,d=start[j-1],start[j],last[j],last[j-1]
            local bright1=(a[4]+b[4])*.5
            local bright2=(c[4]+d[4])*.5
            local low,high=shade(bright1),shade(bright2)
            local u=(a[1]+b[1])*.5
            local v=(a[2]+b[2])*.5
            local x=(c[1]+d[1])*.5
            local y=(c[2]+d[2])*.5
            linear(u,v,x,y,0,pale(low,J==1 and .72 or .36),1,.43,pale(low,.79),1,
                .77,high,1,.95,tint(high,coral,.19),1,1,pale(high,.73),1)
            M(a[1],a[2]) L(b[1],b[2]) L(c[1],c[2]) L(d[1],d[2]) Z()
            g.fill_preserve() pen(1.85)
        end
        for j=1,n/2 do section(j) section(n-j+1) end
        -- Satin lower edge, gold couching and minute bright seed stitches.
        for j=1,n do
            local a,b=last[j-1],last[j]
            local A,D=start[j-1],start[j]
            local light=(a[4]+b[4])*.5
            local gld=tint(0xb86528,0xffed86,clamp(light+.21))
            line(a[1],a[2]+1.4,b[1],b[2]+1.4,5.93,0x5a1222,.96)
            line(a[1],a[2],b[1],b[2],3.76,gld)
            line(a[1],a[2]-.72,b[1],b[2]-.72,1.04,0xffefb3,.9)
            line(mix(a[1],A[1],.112),mix(a[2],A[2],.112),mix(b[1],D[1],.112),mix(b[2],D[2],.112),1.3,gld,.94)
            local d=abs(sin(a[5]*28))
            if d<.46 then
                disk(mix(a[1],A[1],.207),mix(a[2],A[2],.207),1.34,gld,.86*(1-d))
            end
        end
    end
    for j=5,1,-1 do panel(j) end
end

local function torso(B)
    local t,a=B.t,B.upper
    local width=sqrt(cos(a)^2+.435*sin(a)^2)
    local front=.5+.5*cos(a)
    local dark=0x4d1521
    save() translate(B.x,B.y) rotate(-B.lean)
    -- Shoulder girdle and neck.
    save() scale(width,1)
    linear(-71,0,68,0,0,skinSun,1,.48,skinLight,1,.85,skin,1,1,skinDark,1)
    shape({-78,-133,{-84,-171,-25,-149,-18,-183},18,-183,
      {25,-150,81,-171,78,-133},56,-85,-56,-85})
    edge({-61,-151,{-39,-157,-22,-143,-6,-142}},2.1,0xffd397,.7)
    edge({61,-151,{39,-157,22,-143,6,-142}},2.1,0x873f33,.57)
    restore()
    linear(-21,-158,17,-169,0,skinSun,1,.47,skinLight,1,1,skin,1)
    shape({-26,-146,{-13,-168,-17,-190,-17,-220},18,-220,
        {16,-186,17,-165,26,-148},{18,-139,-14,-140,-26,-146}})
    halo(7,-183,29,27,0x6b2e22,.46)
    -- Fitted satin bodice with curved panels and gold braid.
    save() scale(width,1)
    local v=mix(-127,-102,front)
    local neckline={-77,-148,{-58,-137,-34,-148,0,v},{31,-149,56,-137,78,-148}}
    local bodice={-78,-148,{-54,-140,-32,-148,0,v},{33,-148,51,-140,78,-148},
        {92,-82,40,-67,50,-5},51,6,{-4,20,-48,11,-51,6},
        {-45,-64,-92,-84,-78,-148}}
    linear(-72,-63,72,-77,0,wine,1,.16,0xee4630,1,.42,red,1,.62,0xad0e26,1,.92,darkrose,1,1,0x79142b,1)
    shape(bodice)
    save() path(bodice) g.clip()
    for j=-4,4 do
        local x=j*16+19*sin(a)*cos(a)
        local d=sin(a+j*.49)
        edge({x*1.16,-153,{x+14*d,-109,x*.59-12*d,-73,x*.71,8}},8.5,j%2==0 and wine or coral,.27)
        edge({x*1.16,-153,{x+14*d,-109,x*.59-12*d,-73,x*.71,8}},1.53,j%2==0 and 0xffbd67 or red,.64)
    end
    halo(-26,-100,87,41,0xff8562,.21,-.29)
    restore()
    edge(neckline,7,0x7d1a20)
    edge(neckline,3.86,gold)
    edge(neckline,1.3,bright)
    for side=-1,1,2 do
        local u=side*73
        edge({u,-149,{u+13*side,-126,side*64,-81,side*57,-66}},4,darkrose)
        edge({u,-149,{u+13*side,-126,side*64,-81,side*57,-66}},1.39,gold)
    end
    restore()
    local face=cos(a)
    if face>0 then
        local x=36*sin(a)
        edge({-21,-159,{-16,-146,x-9,-139,x,-136},{x+13,-141,19,-146,21,-159}},2.9,gold,face)
        closefill({x,-142,x+5,-134,x,-122,x-5,-134},0x2d8c88,face,1.84,bright,face)
    else
        local x=-39*sin(a)
        local q=-face
        for j=0,6 do
            local y=-107+j*12
            line(x-12*q,y,x+12*q,y+10,1.91,gold,q)
            line(x+12*q,y,x-12*q,y+10,1.84,gold,q)
            disk(x-12*q,y,2.23,bright,q)
            disk(x+12*q,y,2.13,bright,q)
        end
    end
    -- Belt remains circular as it turns.
    local W=49*width+4
    linear(0,-15,0,14,0,0x85341d,1,.28,bright,1,.48,gold,1,.84,bronze,1,1,0xffd765,1)
    shape({-W,-12,{-W*.53,-7,W*.53,-7,W,-12},W,5,{W*.52,14,-W*.52,14,-W,5}})
    for j=1,19 do
        local angle=a+j*tau/19
        if cos(angle)>0 then
            disk(W*sin(angle),-4+cos(angle)*5,2.38,0xffed9a)
        end
    end
    if face>0 then
        local x=49*sin(a)
        flower(x,2,14,coral,a)
        disk(x,2,4,bright)
    end
    restore()
end

local function face(B)
    local a=B.head
    local sign=sin(a)>=0 and 1 or -1
    local c,s=cos(a),abs(sin(a))
    local angle=atan(s,c)
    local t=B.t
    local sx,sy=B.sx-91*B.lean,B.sy-88
    save() translate(sx,sy) rotate(.055*sin(t*2.1)-.039*cos(B.turn))
    -- The bun and pins belong to the back of the turning skull.
    local bx=-42*sin(a)
    local by=-13-12*cos(a)
    local function bun(alpha)
        radial(bx-14,by-10,4,bx,by,31,0,0x5d352a,alpha,.41,0x311b21,alpha,1,0x140f1d,alpha)
        ellipse(bx,by,28,26)
        for m=0,6 do
            ring(bx,by,9+2.31*m,12+2*m,1.29,m%2==0 and 0x7d4530 or hair,.61*alpha,.37*m)
        end
        edge({bx-27,by-9,{bx-21,by-35,bx+23,by-32,bx+26,by-12}},3,gold,alpha)
        for j=0,8 do
            local p=pi*.12+pi*.76*j/8
            line(bx+20*cos(p),by-17*sin(p),bx+31*cos(p),by-32*sin(p),1.83,gold,alpha)
            disk(bx+31*cos(p),by-32*sin(p),2.42,bright,alpha)
        end
    end
    bun(1)
    radial(-21,-33,3,-9,-16,61,0,0x6a3c2b,1,.28,0x391e1f,1,.73,hair,1,1,0x120f19,1)
    shape({-43,4,{-52,-77,45,-74,44,-6},{46,24,26,39,8,40},
        {-31,42,-42,28,-43,4}})
    for j=0,7 do
        local u=j/7
        edge({-39+u*13,-7-19*u,{-31+u*8,-64+7*u,30,-62+6*u,39,-9-11*u}},
            1.43,j%2==0 and 0x8c5235 or 0x160f18,.61)
    end
    -- In the face's own horizontal coordinates the visible cheek is the
    -- intersection of the illuminated face cap and front hemisphere.
    save() scale(sign,1)
    if angle<2.988 then
        local p,q={},{}
        for j=0,61 do
            local y=mix(-36,51,j/61)
            local ht=(y-1)/52
            local width=40*sqrt(max(0,1-ht*ht))
            width=width*(1-.08*smooth(4,28,y))
            local chin=14*smooth(21,48,y)*s
            local f=1.38-.78*smooth(-20,-36,y)
            local lo=clamp(angle-f,-pi*.5,pi*.5)
            local hi=clamp(angle+f,-pi*.5,pi*.5)
            local L=chin+width*sin(lo)
            local R=chin+width*sin(hi)
            p[#p+1]=L p[#p+1]=y
            q[#q+1]=R q[#q+1]=y
        end
        for j=#q-1,1,-2 do p[#p+1]=q[j] p[#p+1]=q[j+1] end
        linear(-38*sign,-13,36*sign,7,0,skinLight,1,.38,skinSun,1,.75,skinLight,1,1,0xad5038,1)
        polygon(p) fil()
        save() polygon(p) g.clip()
        halo(0,43,47,21,skinDark,.31)
        halo(26*s,9,34,33,0xffda91,.36)
        halo(-23+29*s,13,18,9,0xd6403d,.36,.24)
        halo(23+14*s,13,15,8,0xd6403d,.29,-.3)
        for side=-1,1,2 do
            local eyeAngle=angle+side*.43
            local k=cos(eyeAngle)
            if k>.01 then
                local x=40*sin(eyeAngle)
                save() translate(x,-2) scale(side*sqrt(k),1)
                edge({-10,-10,{-4,-14,3,-16,13,-10}},2.98,0x482326)
                edge({-10,-9,{-2,-15,6,-13,15,-7}},1.41,0x411e1e)
                local blink=max(bell((t-.91)/.071),bell((t-4.68)/.061))
                local f=1-.94*blink
                shape({-10,0,{-4,-5*f,2,-4*f,11,-2*f},{6,5*f,-6,5*f,-10,0}},0xffe9be)
                ellipse(.43,0,3.42,4*f,0x411d1a)
                ellipse(.3,0,2.3,3.06*f,0x17101c)
                disk(.3,-1.24,.93*f,0xffffff)
                edge({-10,0,{-2,-5*f,3,-5*f,11,-2*f},15,-5},2.14,0x31151b)
                edge({2,3*f,{6,3*f,9,2*f,12,-2}},1.15,0x692d29)
                restore()
            end
        end
        restore()
        if angle<1.93 then
            local z=clamp((1.93-angle)*3.5)
            local n=39*s
            shape({n-7,-6,{n-3,4,n-5,13,n-10,16},{n-8,20,n+3,21,n+9*s,15},
                {n+1,5,n+4,-4,n+1,-6}},0xb56442,z*.78)
            edge({n,-5,{n+2,5,n+4,8,n+8*s,14},{n+3,18,n-1,19,n-5,17}},
                1.73,skinSun,z)
            ellipse(n-5,16,2.75,1.43,0x7e392e,z)
            local x=37*s
            save() translate(x,26) scale(max(.27,c+.06),1)
            shape({-12,-.34,{-6,-1,-4,-5,0,-3},{5,-6,6,-1,12,0},
                {7,6,1,8,-4,5},{-7,4,-11,1,-12,0}},0xb52132,z)
            edge({-10,-.41,{-3,1,0,1,10,-.36}},1.36,0x641128,z)
            line(-4,3,2,4,1.42,0xff9e83,z)
            restore()
        end
    end
    restore()
    for side=-1,1,2 do
        local ear=a+side*1.48
        local k=cos(ear)
        if k>-.21 then
            local x=38*sin(ear)
            local q=smooth(-.21,.18,k)
            ellipse(x,10,6.7,11,skin,.93*q)
            ellipse(x,12,3,6,skinDark,.48*q)
            local swing=.18*sin(t*8.2+side)*B.wind-.071*sin(t*4)
            save() translate(x,17) rotate(swing)
            disk(0,0,4.1,gold,q)
            disk(-1,-1,1.93,bright,q)
            ring(0,11,6.45,10,2.7,gold,q)
            disk(0,20,4.7,0xf8da79,q)
            disk(-1,20,2.34,0xf5f9c7,q)
            restore()
        end
    end
    if c<0 then bun(smooth(0,-.58,c)) end
    local blossom=a-1.31
    if cos(blossom)>-.46 then
        local r=19*smooth(-.46,-.11,cos(blossom))
        if r>.5 then flower(42*sin(blossom),-16,r,coral,-.79) end
    end
    restore()
end
local armPoses={
    -- Upper arm, forearm and palm angles, then offsets in depth and finger spread.
    [-1]={
        {0,-51,-129,-91,9,42,.54},
        {.46,-18,-33,-18,20,34,.43},
        {.97,19,63,96,-7,20,.46},
        {1.47,53,127,161,5,23,.36},
        {2.26,38,84,103,16,51,.49},
        {3.02,59,134,158,-10,32,.43},
        {3.89,44,117,136,8,18,.54},
        {4.51,47,119,148,10,16,.32},
        {5.07,22,56,76,9,41,.37},
        {5.62,-4,11,31,19,19,.95},
        {6,-11,13,32,17,27,1}},
    [1]={
        {0,-53,-64,-54,13,28,.49},
        {.51,-9,19,7,21,43,.59},
        {1.06,30,86,93,16,32,.49},
        {1.51,54,126,147,9,31,.32},
        {2.25,61,142,164,13,-16,.51},
        {3.05,38,82,117,8,61,.36},
        {3.82,21,64,87,31,43,.51},
        {4.55,52,126,158,21,18,.32},
        {5.1,13,56,32,9,61,.31},
        {5.73,-6,11,48,17,27,.94},
        {6,-9,12,52,14,23,1}}
}
local function hand(x,y,dx,dy,scale_,side,spread,a)
    save() translate(x,y)
    local w=length(dx,dy)
    rotate(atan(dy,dx))
    scale(scale_*clamp(w,.59,1),side)
    linear(0,-12,0,11,0,skinSun,1,.56,skinLight,1,1,skin,1)
    shape({-6,-7,{3,-9,12,-13,23,-10},{31,-9,33,8,21,11},{12,12,2,8,-5,7}})
    for i=0,3 do
        local sy=(i-1.5)*5.4
        local len=({21,29,27,21})[i+1]
        local turn=(i-1.5)*.294*spread+.097*sin(a*5+i)
        local ex=22+len*cos(turn)
        local ey=sy+len*sin(turn)
        local c=tint(skinLight,skinSun,i%2==0 and .38 or .17)
        edge({21,sy,{32,sy+turn*9,ex-6,ey-(1-spread)*7,ex,ey+(1-spread)*4}},4.62,c)
        ellipse(ex,ey+(1-spread)*4,2.22,1.58,0xe68464,1,turn)
    end
    edge({6,-5,{14,-14,17,-13-spread*7,28,-13-10*spread}},5.81,skinLight)
    for i=0,3 do
        local u=-i*3.5
        line(u,-8,u-1,8,3.67,i%2==0 and gold or 0xa63023)
        line(u,-7,u,1,1.16,bright)
    end
    restore()
end
local function arm(B,side)
    local upper,fore,palm,z1,z2,open=keys(armPoses[side],B.t)
    local a=B.upper
    local function rad(d) return d*pi/180 end
    upper,fore,palm=rad(upper),rad(fore),rad(palm)
    local function vec(angle,z,l)
        local u=side*sqrt(max(.001,l*l-z*z))*cos(angle)
        local v=-sqrt(max(.001,l*l-z*z))*sin(angle)
        local Z=z*cos(a)-u*sin(a)
        return u*cos(a)+z*sin(a),v+elevation*Z,Z
    end
    local z=-side*68*sin(a)
    local x=B.sx+side*68*cos(a)
    local y=B.sy+5+elevation*z-68*B.lean*side
    local u,v,w=vec(upper,z1,119)
    local U,V,W=vec(fore,z2,111)
    local q,r=vec(palm,.06,1)
    local ex,ey=x+u,y+v
    local X,Y=ex+U,ey+V
    local dark=.93+.07*clamp((z+w+114)/201)
    local function draw()
        limb(x,y,ex,ey,17.7,12.4,pale(skinDark,dark),pale(skin,dark),pale(skinSun,dark),1.11)
        limb(ex,ey,X,Y,12.4,8.65,pale(skinDark,dark),pale(skinLight,dark),pale(skinSun,dark),1.15)
        halo(ex,ey,19.2,18.2,skinLight,.71)
        -- Small gathers at the shoulder.
        save() translate(x,y) rotate(atan(v,u))
        linear(0,-24,0,24,0,wine,1,.31,coral,1,.54,red,1,.91,wine,1,1,darkrose,1)
        shape({-6,-18,{6,-24,17,-19,27,-24},{35,-18,21,-13,29,-9},
            {35,-4,28,5,26,9},{33,13,32,24,22,24},
            {8,20,-17,23,-20,1},{-22,-13,-17,-19,-6,-18}})
        edge({25,-22,{35,-17,21,-16,28,-9},{35,-5,29,6,26,9},{33,14,31,23,23,23}},2.7,gold)
        edge({7,-19,{0,-7,7,14,6,20}},2.08,0x921225)
        edge({11,-21,{6,-7,13,12,10,21}},1.79,gold)
        restore()
        hand(X,Y,q,r,1,side,open,B.t)
    end
    return {z=z+.34*w+.15*W,draw=draw}
end

local function dancer(B)
    local arms={arm(B,-1),arm(B,1)}
    for _,a in ipairs(arms) do if a.z<0 then a.draw() end end
    skirt(B)
    torso(B)
    face(B)
    for _,a in ipairs(arms) do if a.z>=0 then a.draw() end end
end
-- Fallen rose petals are lifted by the dress. Their velocity decays on the way
-- back down and their final depth determines exactly where they touch water.
local function flowers(B)
    local r=randoms(4079)
    local t=B.t
    local pieces={}
    for i=1,135 do
        local lift=1.22+1.94*r()^1.6
        local stop=4.57+1.39*r()
        local peak=mix(lift,stop,.42+.19*r())
        local age=clamp((t-lift)/(stop-lift))
        local a=math.sqrt(smooth(lift,peak,t))*smooth(stop,peak,t)^.634
        local root=r(184,537)
        local high=r(151,737)
        local angle=tau*r()+r(1.02,1.87)*tau*(.29*age+.71*smooth(0,1,age))
        local radius=root+116*sin(age*2.57)+a*37*cos(2.54*t+i)
        local size=r(7,17)
        local spin=r(0,tau)+a*4*sin(t*1.63+i)+age*r(10,25)
        local tilt=r(0,tau)+age*r(26,47)
        local ink=tint(0xb30927,0xff6747,r())
        if i%6==0 then
            angle=tau*r() root=r(150,1000)
            high=0 a=0 radius=root
            spin=tilt
        end
        local x=pivotX+sin(angle)*radius
        local z=cos(angle)*radius
        local y=floorY+elevation*z-a*high+12*a*sin(4.8*t+i)
        if t>stop then
            local age=t-stop
            x=x+19*(1-exp(-1.94*age))*sin(angle+pi/2)
            y=y+sin(2*t+i)
        end
        local horizontal=.42*sin(tilt)
        local folded=spin+atan(sin(horizontal-spin),cos(horizontal-spin))*(1-min(1,a*4))
        local q={x=x,y=y,z=z,size=size*(.93+z*.00027),turn=folded,
            width=mix(.31,.29+.65*abs(sin(tilt)),clamp(a*4)),c=ink,k=a}
        pieces[#pieces+1]=q
    end
    table.sort(pieces,function(a,b) return a.z<b.z end)
    return pieces
end
local function petals(pieces,front)
    for _,p in ipairs(pieces) do
        if (p.z>0)==front then
            if p.k<.07 then
                ellipse(p.x,p.y+3,p.size*1.23,p.size*.34,0x501529,.38)
                line(p.x-8,p.y+4,p.x+10,p.y+4,1.51,0xffcca4,.73)
            end
            save() translate(p.x,p.y) rotate(p.turn) scale(p.size,p.size*p.width)
            linear(-1,0,.93,.31,0,0x790e28,1,.34,p.c,1,.78,p.c,1,1,0x9b1431,1)
            shape({-1,-.22,{-.94,-.96,-.37,-1.06,.06,-.68},{.41,-.83,.76,-.71,.93,-.26},
                {1.11,.54,.22,.85,-.25,.84},{-.57,.4,-.69,.25,-1,-.22}})
            edge({-1,-.25,{-.64,-.75,-.47,-.78,-.14,-.67},{.31,-.56,.51,-.91,.84,-.32}},.11,0xff9875,.68)
            edge({-.43,.62,{-.35,.16,.35,-.05,.43,-.64}},.09,0x940d2a,.53)
            restore()
        end
    end
end

local rhythms={-.48,.37,1.17,1.53,2.27,3,3.72,4.46,4.81,5.13}
local function ripples(B)
    local list={}
    for j,start in ipairs(rhythms) do
        local age=B.t-start
        if age>0 and age<2.39 then
            local alpha=smooth(0,.094,age)*(1-smooth(.39,2.39,age))
            local x=(j==3 or j==10) and 1081 or pivotX
            list[#list+1]={x=x,y=floorY+3,r=347*age^.78+4,a=alpha,age=age}
        end
    end
    return list
end
local function reflected(B,figure,waves)
    local t=B.t
    halo(pivotX+73,858,409+B.flare*168,84+B.flare*21,0x1e142b,.58)
    ellipse(pivotX,857,51,9,0x2f192a,.68)
    local motion=warped(figure,254,851,1424,229,196,83,function(x,y)
        local d=y-853
        local u=x+(4.7*sin(y*.56+.022*x+t*4.1)+2.42*sin(y*.87-.077*x-t*5.2))*smooth(0,95,d)
        local v=floorY-1.32*d+sin(.04*x+.33*y-t*3.1)*5.1*sin(d*.04)
        for _,w in ipairs(waves) do
            local dx=x-w.x
            local radius=length(dx,(y-w.y)/elevation)
            local delta=radius-w.r
            local pressure=bell(delta/51)*w.a
            v=v+19*pressure*sin(delta*.146)
            u=u+9*pressure*cos(delta*.193)
        end
        return u,v,.82-.3*d/229
    end)
    blend(motion)
    for _,w in ipairs(waves) do
        for n=0,2 do
            local R=max(4,w.r-16*n)
            local a=w.a*(1-.28*n)
            ring(w.x,w.y,R,R*elevation,3.5,0x194350,a*.63)
            ring(w.x,w.y-2,R,R*elevation,2.68,0xfff3d1,a*.81)
            for j=1,33 do
                local phase=j/33*tau
                local xx=w.x+R*cos(phase)
                local yy=w.y+R*elevation*sin(phase)
                line(xx-4,yy,xx+5,yy,.81,0xffffd4,a*.72)
            end
        end
    end
end

return function(t)
    local B=body(t)
    courtyard(t)
    local pieces=flowers(B)
    petals(pieces,false)
    local figure=through(dancer,B)
    reflected(B,figure,ripples(B))
    blend(figure)
    petals(pieces,true)
    return 3
end
