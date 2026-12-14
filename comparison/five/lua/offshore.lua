-- OFFSHORE WIND
-- A parametric rising face, concave barrel and falling lip. Surface tracks
-- share the same two cubic guide curves, including their overturning segment.
local white=0xf6fff4
local gold=0xffdf96
local azure=0x78ceed
local mint=0xc0fbdd
local deep=0x072c3d
local function H(t) return 528+10*sin(t*2.38)+4*sin(t*1.31) end
local sun=1598
local function heavens(t)
    local h=H(t)
    local sy=h-153
    linear(0,0,0,h,0,0x196085,1,.49,0x68a1b1,1,.79,0xf6bb8b,1,1,0xffdfae,1)
    paint()
    halo(sun,sy,919,694,0xffc264,.62)
    halo(sun,sy,552,390,0xffe69f,.78)
    halo(sun,sy,232,208,0xffefbe,.91)
    local r=randoms(2629)
    for i=1,73 do
        local x=r(-100,2091)-t*3
        local y=h-r(50,556)
        local w=r(41,247)
        local k=r(.15,.83)
        local c=y<h-285 and 0x31728f or 0xe5a187
        halo(x,y,w,r(5,42),c,.47*k,r(-.08,.023))
        for j=1,7 do
            local f=r(-.72,.72)
            halo(x+f*w,y+f*r(-13,0),r(26,163),r(3,15),0xffd7b3,.2*k,-.019)
        end
    end
    disk(sun,sy,78,0xfff9cf)
    halo(sun,sy,121,116,0xfff7c5,.83)
    disk(sun,sy,72,0xfffee4)
    halo(sun,sy+19,303,8,0xffeeb8,.65)
    for i=1,24 do
        local y=h-r(5,124)
        local a=r(-81,1839)
        line(a,y,a+r(171,550),y-r(-6,4),r(.5,2.33),gold,.18)
    end
end
local function chop(x,z,t,j)
    local amp=2+z*z*35
    local u=x/(20+68*z)+.65*sin(j*.9+x*.01+t)+.37*sin(j*1.71-x*.023+2.44*t)
    return amp*(.54*sin(u-2.35*t+.86*j)+.39*sin(u*1.813+3.62*t+.97*j)
        +.3*sin(u*.51+1.59*t+.17*j)+.127*cos(u*4.29-4.9*t+.53*j)+.091*sin(u*10.14+6.42*t+1.1*j))
end
local function sea(t,front)
    local h=H(t)
    local sunLine=1571
    for j=front and 48 or 0,front and 66 or 47 do
        local z=j/62
        local y=h-4+z^2*563+12*z*sin(.537*j+3*t)
        local a=.42+.58*sin(j*.25+1.82*t)^2
        local dark=tint(0x31728c,0x031827,min(1,z+.13*a))
        local lit=tint(0x84dbd1,0x075463,min(.86,z*.84))
        local s=tint(dark,lit,.43+.48*a)
        local pts={}
        for i=0,131 do
            local x=-18+15*i
            local yy=y+chop(x,z,t,j)
            pts[2*i+1],pts[2*i+2]=x,yy
        end
        linear(0,y-17*z,0,y+37*z+7,0,s,1,.31,tint(dark,s,.53),1,1,dark,1)
        spline(pts) L(1942,1143) L(-22,1143) fil()
        -- Narrow broken streaks near the low sun.
        for i=1,129 do
            local k=i*2+1
            local x,yy=pts[k],pts[k+1]
            local d=pts[k+3]-pts[k-1]
            local spec=bell((x-sunLine+46*sin(j+t*1.8))/(101+206*z))
            local sunPower=spec*smooth(-.31,.38,sin(i*.92+j*2.92+2.77*t)-.035*d)
            local lineLight=smooth(-.4,.68,cos(i*.45-j*.77-t*3.23)+.017*d)
            if sunPower>.015 or lineLight>.3 then
                local c=tint(0x74c3c2,0xffeaaa,sunPower)
                local w=1+1.6*z+sunPower*4.5
                line(x,yy,x+15,pts[k+3],w,c,.07+.32*lineLight+.55*sunPower)
                if sunPower>.41 then
                    line(x-4,yy+4,x+13,pts[k+3]+3,w*.55,0xffffcb,.89*sunPower)
                end
            end
        end
        if front then
            local r=randoms(j*863)
            for m=1,104 do
                local x=r(-87,2018)
                local w=r(5,95)
                local v=r(-4,27)
                local u=t*.63+r()
                local a=sin(t*3+r(0,7))*.5+.5
                local Y=y+chop(x,z,t,j)+v
                local X=x+w
                local yy=y+chop(X,z,t,j)+v
                local sunAmt=bell((x-sunLine)/277)*a
                edge({x,Y,{x+w*.29,Y+8*sin(u),x+w*.68,yy+8*sin(u),X,yy}},
                    r(.7,2.7),tint(0x8ce5d7,gold,sunAmt),a*.46)
            end
        end
    end
    if not front then
        linear(0,0,1920,0,0,0x031122,.83,.53,0x051f2e,.37,.82,gold,.18,1,0xffa157,.13)
        rect(0,h,1920,640)
        halo(sun,h+17,489,55,0xffd38e,.65)
    end
end

local motion={
    {-1,-185,493},{0,75,328},{.83,273,228},{1.9,539,107},
    {2.86,661,85},{3.75,779,128},{4.86,1057,184},{6.1,1299,263}}
local function crossSection(t)
    local x,y=keys(motion,t)
    y=y+H(t)-524
    local hook=smooth(.32,2.04,t)
    local fall=clamp((t-1.83)/1.92)^2
    local hit=822+11*sin(2.13*t)
    local dx=227+189*hook+32*sin(t*.81)
    local xlip=x+dx
    local ylip=mix(y+95+104*hook,hit,fall)
    local sy=y
    local ym=mix(y,hit,.56)
    local xt=x+mix(95,-139,hook)
    local a={
        -638,912, -636,749,-542,y+258,-296,y+185,
        -48,y+27,x-314,y+15,x,y,
        x+211,y-5,xlip+10,ylip-(82+238*fall),xlip,ylip}
    local b={
        x+756,864, x+442,hit-33,xt+119,ym+194,xt,ym,
        xt-99,ym-173,x-62,y+119,x+22,y+137,
        x+61+134*hook,y+117-15*hook,xlip-133,ylip-(6+37*hook+164*fall),xlip-136,ylip-6}
    return {a=a,b=b,x=x,y=sy,lip=xlip,base=hit,tip=ylip,fall=fall,hook=hook}
end
local function bez(a,b,c,d,u)
    local v=1-u
    return v*v*(v*a+3*u*b)+u*u*(u*d+3*v*c)
end
local function xyz(S,u,v)
    local j=v>=2/3 and 13 or v>=1/3 and 7 or 1
    local q=v*3-(j-1)/6
    local a,b=S.a,S.b
    local ax=bez(a[j],a[j+2],a[j+4],a[j+6],q)
    local ay=bez(a[j+1],a[j+3],a[j+5],a[j+7],q)
    local bx=bez(b[j],b[j+2],b[j+4],b[j+6],q)
    local by=bez(b[j+1],b[j+3],b[j+5],b[j+7],q)
    return mix(ax,bx,u),mix(ay,by,u)
end
local function ribbon(S,u,v,r)
    local a,b=S.a,S.b
    local p={}
    for i=1,20 do p[i]=mix(a[i],b[i],u) end
    M(p[1],p[2])
    C(table.unpack(p,3,8))
    C(table.unpack(p,9,14))
    C(table.unpack(p,15,20))
    if v then
        for i=1,20 do p[i]=mix(a[i],b[i],v) end
        L(p[19],p[20])
        C(p[17],p[18],p[15],p[16],p[13],p[14])
        C(p[11],p[12],p[9],p[10],p[7],p[8])
        C(p[5],p[6],p[3],p[4],p[1],p[2]) Z()
    end
end

local function wall(S,t)
    local h=H(t)
    local x,y,tip=S.x,S.y,S.tip
    -- Far wall falling into a receding swell beyond the hollow.
    local apex=x+67
    local dy=h-y-41
    local function back(u)
        local a=max(0,u-apex)
        return h-dy*exp(-a*a/421000)+11*sin(u*.015+2*t)*exp(-a*a/870000)+160*smooth(x-205,x-741,u)
    end
    S.back=back
    M(-22,929)
    for i=-1,163 do L(i*12,back(i*12)) end
    L(1942,908)
    linear(x,y,x,870,0,0x7ad692,1,.45,0x169682,1,.68,0x095065,1,1,0x07263a,1)
    fil()
    save()
    M(-27,935)
    for i=-1,163 do L(i*12,back(i*12)) end
    L(1942,905) Z() g.clip()
    halo(x+621,h-198,731,513,0xc9f889,.85)
    halo(x+382,h+119,721,256,0x0e867c,.84)
    halo(x+111,h-58,469,490,0x021321,.26+.66*S.hook)
    halo(x+121,h-57,334,308,0x010818,.21+.62*S.hook)
    halo(x+481,h-199,454,241,0xf6ffa1,.54)
    for i=0,223 do
        local p=i/223
        local x0=x+1278*p-242
        local y0=back(x0)
        local dst=x0+472+172*sin(p*3)
        local q=.58+.42*sin(i*t*.007+t*4+i*6)
        local c=p<.42 and 0x117469 or 0xcbe886
        edge({x0,y0,{x0-301,y0+207,x0-29,747,dst,790+97*p}},
            1.5+7*hash(i+299),c,.017+.058*q)
    end
    for i=1,130 do
        local u=(i/130+sin(.16*i+2.7*t)*.013)
        local x0=816+1218*hash(i)
        local y0=mix(back(x0),848,u)
        local z=hash(i+6372)
        edge({x0,y0,{x0+64,y0-19*z,x0+96,y0+7*z,x0+128,y0-4}},
            .9+u*2.3,0x9bf9c7,z*.21)
    end
    restore()
    local crest={}
    for i=0,81 do
        local u=i*24
        crest[#crest+1]=u crest[#crest+1]=back(u)
    end
    stroke(crest,4.8,0xd3fcce,.64)
end

local function curtain(S,t)
    local x,y,tip=S.x,S.y,S.tip
    local r=randoms(51920)
    -- Luminous belly of the arc and the dark, steep inside face.
    ribbon(S,0,1)
    linear(x,y-7,x,880,0,0xccfcca,1,.16,0x4fcba0,1,.38,0x057c74,1,.71,0x064459,1,1,0x041d2d,1)
    fil()
    save()
    ribbon(S,0,1) g.clip()
    halo(x-267,y+227,932,426,0x53eca2,.62,-.39)
    halo(x-286,y+58,792,171,0xdaf98e,.76,-.2)
    halo(x+193,tip-95,364,311,0xcafa99,.8)
    halo(x-264,652,725,381,deep,.75,.17)
    halo(x+221,536,713,325,0x010f20,.76,-.24)
    halo(x+462,tip-96,261,285,0xd3f2ac,.74)
    restore()
    for i=1,91 do
        local u=i/91
        local c=u>.67 and 0x041727 or 0x16a984
        ribbon(S,u,u-.021)
        fil(c,.09+.29*u^2)
    end
    for i=1,155 do
        local u=r()
        local bright=r()
        local color=bright>.72 and 0xb3f5ba or bright>.38 and 0x066b61 or 0x042a40
        local m=.56+.41*sin(t*2.39+u*90)
        ribbon(S,u,min(1,u+r(.001,.02)))
        linear(x,y,x,829,0,color,.13*m,.48,color,.21*m,1,0x118398,.08*m)
        fil()
    end
    -- Shorter individual current lines flow around the bend.
    for i=1,1251 do
        local u=r()
        local v=(r()+t*r(.164,.261))%1
        local l=r(.023,.188)
        local swell=r(0,.021)
        local p={}
        local a=sin(v*pi)^.47
        for j=0,6 do
            local w=j/6
            local offset=(sin(w*5.1+t*3.02+i)+.55*sin(w*10.1+i+t*2))*swell
            local X,Y=xyz(S,clamp(u+offset),clamp(v+l*(w-.5)))
            p[#p+1]=X p[#p+1]=Y
        end
        local c=({0xc7fecd,0x7ee8cf,0x06344e,0x299886})[i%4+1]
        local alpha=a*r(.045,.22)
        local w=r(.62,3.91)
        if p[1]>-407 then
            linear(p[1],p[2],p[#p-1],p[#p],0,c,0,.52,c,alpha,1,c,0)
            stroke(p,w)
        end
    end
    for i=1,72 do
        local u=1-(i/72)^1.74*.33
        ribbon(S,u)
        pen(r(.52,2.53),i%4==0 and 0x66d2b0 or 0x061b34,.09+.21*hash(i))
    end
end
-- Short broken foam tracks climb the face with the flowing water.
local function streaks(S,t)
    local r=randoms(9365)
    for i=1,212 do
        local size=r(.4,1.2)
        local width=r(.014,.051)
        local height=r(.041,.11)
        local u=r(.04,.853)
        local v=(r()+t*.236+.035*sin(u*16+t*2.3))%1
        local alpha=sin(v*pi)^.37
        local shade=tint(0x71c2ab,0xd2fff4,r())
        for k=1,4 do
            local a=r(.91,4.21)
            local path={}
            for j=0,14 do
                local s=(j/14-.5)*height
                local q=u+width*sin(5*s/height+a+t*2.36)*.53+width*(k-2)*.31
                local x,y=xyz(S,q,v+s)
                path[#path+1]=x path[#path+1]=y
                if j%3==0 then
                    local radius=r(1.1,3.52)*size
                    ellipse(x,y,radius*1.45,radius*.86,shade,alpha*r(.19,.59),r(-1.1,1.1))
                end
            end
            stroke(path,size*r(.52,2.3),shade,alpha*r(.13,.42))
        end
    end
end
local function cap(S,t)
    local r=randoms(34818)
    local function wash(u)
        local X,Y=xyz(S,.035,u)
        local scale=.76+.29*sin(u*58+3*t)+.24*sin(45*u+6*t)
        return X,Y,scale
    end
    -- A turbulent narrow collar on the exposed crest.
    for i=1,602 do
        local u=r(.3,1)
        local X,Y,z=wash(u)
        local w=r(6,43)*z
        local x=X+r(-19,12)
        local y=Y+z*r(-23,18)
        local whitecap=tint(0x75bdba,white,r())
        halo(x,y,w*1.8,w*.81,whitecap,.34,-.3)
        for j=1,4 do
            local q=r(1.65,7.3)*z
            ellipse(x+r(-23,19),y+r(-9,17),q*1.27,q,whitecap,r(.24,.65))
        end
    end
end
local function plume(S,t)
    local r=randoms(284924)
    local sections={}
    for j=0,32 do sections[j]=crossSection(t-j/32*.96) end
    for i=1,3928 do
        local u=r(.37,.947)
        local age=(t/.96+r())%1
        local j=min(31,floor(age*32))
        local a,b=xyz(sections[j],0,u)
        local c,d=xyz(sections[j+1],0,u)
        local strength=(.5+.5*sin(13*u+t)^2)*r(.35,1.26)
        local vx=-r(131,415)*strength
        local vy=r(139,362)*strength
        local x=mix(a,c,age*32-j)+vx*age
        local y=mix(b,d,age*32-j)-vy*age+177*age^2
        local rad=r(.7,3.7)
        local k=(1-age)^1.18
        local color=i%4==0 and 0xffffe4 or 0xbfece0
        if i%13==0 then
            halo(x,y,rad*31,rad*9,color,k*.27,.33)
        else
            line(x,y,x+vx*.026,y+(354*age-vy)*.026,rad,color,.85*k)
        end
    end
end
-- The near, falling edge peels away from successively later flashes of water
-- further along the crest.
local function falling(S,t)
    local r=randoms(18828)
    local function spill(u)
        local f=smooth(0,1,u)
        local x=S.lip-86+u*463
        local y0=S.back(x)
        local y=mix(S.tip,y0,f)-sin(u*pi)*(39+97*S.fall)
        local q=24*sin(53*u+6*t)+14*sin(117*u+7.69*t)+6*sin(218*u-2.75*t)
        return x,y+q*.58,1-u*.67
    end
    M(S.lip-97,S.tip)
    for i=0,54 do local x,y=spill(i/54) L(x,y) end
    for i=54,0,-1 do
        local x,y=spill(i/54)
        L(x,S.back(x)+10)
    end
    linear(S.lip-73,S.tip,S.lip+430,S.back(S.lip+430),0,0x76d5bd,1,.54,0x45bea3,.81,1,0xd3fccf,.8)
    fil()
    for i=1,145 do
        local u=r()
        local x,y,z=spill(u)
        local a=sin(5.3*t+u*26)
        edge({x,y,{x+16+34*a,y-69*z,x-106,S.back(x)+21,x-81,S.back(x)}},
            r(1,6),0xe7ffcd,r(.07,.43))
    end
    for j=1,551 do
        local u=j%3==0 and r()^3 or r()
        local x,y,z=spill(u)
        local a=r(-.87,.87)
        local w=r(11,43)*z
        local xx=x+r(-52,43)*z
        local yy=y+a*63*z
        halo(xx,yy,w*1.28,w,tint(0x5ca7a4,white,1-(a+.87)*.57),.55,.6)
        for k=1,4 do
            local rad=r(1.05,7.3)*z
            ellipse(xx+r(-27,29),yy+r(-13,17),rad,rad*.81,tint(0x8ac7be,white,(1-a)*.53),r(.23,.58),.78)
        end
    end
    -- A descending rain of blown foam and streamlets.
    for j=1,1538 do
        local u=r()^2
        local x,y,z=spill(u)
        local d=(t*r(1.51,2.7)+r())%1
        local speed=194+128*S.fall
        local xx=x+z*(r(-94,42)+d*r(-65,46))
        local yy=y+z*(speed*d*d+r(-25,28))
        local radius=r(.73,2.71)*z
        if yy<S.base+26 then
            line(xx,yy,xx+3*d,yy-33*d^2*z,radius,
                 j%3==0 and white or mint,.87*(1-d))
        end
    end
end

-- The collapse emits continuous successive breakers. A patch swells, turns
-- over, and spreads into a low sheet. Its small lobes share the same rotation.
local function aerated(x,y,r,depth,age,i,shade)
    if x+2*r<0 or x-2*r>1920 or r<2 then return end
    local a=clamp(age/.137)
    local random=randoms(i*5367+869)
    local w=r*(1.11+.95*smooth(.71,1.61,age))
    local h=r*(1.05-.44*smooth(.98,2.04,age))
    local skew=-.44*sin(i*5.1+age*2)
    local light=tint(0x7eb6b7,0xffffe7,shade)
    local centre=tint(0x467f8d,0xa5e4d5,.31+.38*shade)
    local dark=tint(0x0c3f54,0x4b96a0,.48*depth+.29*shade)
    local function lobe(u,d)
        local theta=tau*u+.24*age
        local rad=1+.094*sin(7*theta-4.31*age)+.106*sin(11*theta+i+4.7*age)+.058*sin(31*theta+.721*i-7*age)
        local X,Y=cos(theta)*d*w*rad,sin(theta)*d*h*rad
        return x+X+Y*skew,y+Y
    end
    local crown={}
    for j=0,88 do
        local xx,yy=lobe(j/88,1)
        crown[#crown+1]=xx crown[#crown+1]=yy
    end
    linear(x,y-h*1.1,x+w*.11,y+h,0,light,a,.24,centre,a,.69,dark,.92*a,1,0x174d5b,.5*a)
    polygon(crown) fil()
    for j=1,24 do
        local angle=random(.42,1.07)
        local xx,yy=lobe(angle,random(.62,1.03))
        local rad=random(.089,.378)*r
        local lit=clamp(.71+.35*(y-yy)/r)
        local color=tint(centre,light,lit)
        halo(xx,yy,rad*1.77,rad*1.65,color,a*.73)
        for m=1,3 do
            local qx=xx+random(-1.4,1.4)*rad
            local qy=yy+random(-1.5,1.7)*rad
            local rr=rad*random(.048,.25)
            ellipse(qx,qy,rr,rr*.85,color,random(.21,.8)*a,skew)
        end
    end
    -- Foam lace on the rolling front. Bright broken ridges over cooler shadow.
    for j=1,118 do
        local theta=random()*tau-2.37*age
        local f=random(.31,1.23)
        local xx=x+w*f*cos(theta)
        local yy=y+h*f*sin(theta)
        local rad=random(.41,3.84)
        line(xx,yy,xx+sin(theta)*2*rad,yy-cos(theta)*2*rad,rad,j%4==0 and dark or white,a*.47)
    end
    for j=1,16 do
        local phase=random()*tau
        local xo=x+sin(j*4+i)*.86*w
        local yo=y+cos(i+j)*.48*h
        local frac=random(.07,.43)*r
        local p={}
        local c=j%4==0 and dark or j%3==0 and white or mint
        for m=0,6 do
            local u=m/6
            local theta=phase+u*4.1+age*1.7
            local xx=xo+sin(theta)*frac+sin(i+3*m)+cos(3*theta)*frac*.31
            local yy=yo+cos(theta)*frac*.74+cos(4*theta+age*3)*frac*.22
            p[#p+1]=xx p[#p+1]=yy
        end
        stroke(p,random(.79,3.75),c,a*random(.14,.52))
    end
end
local function whiteWater(S,t)
    local time=t-3.75
    if time<=0 then return end
    local r=randoms(95174)
    local clouds={}
    for i=1,165 do
        local birth=2.27*((i-1)/165)^1.33
        local age=time-birth
        local depth=r()
        local v=r(-864,12)
        local rise=r(.17,1.17)*(1-.41*depth)
        local duration=r(1.02,1.74)
        local rad=r(74,144)
        local seed=r()
        local skew=r(-74,74)
        if age>0 then
            local here=crossSection(3.75+birth)
            local x=here.lip-95+age*v+skew
            local h=sin(pi*clamp(age/duration))
            local rolling=h*(406*rise+118)
            local z=clamp(age*.71)
            local y=here.base+z*(333*depth-31)-rolling+44*z*sin(5.3*age+19*seed)
            rad=rad*smooth(0,.51,age)^.57*(1+.23*sin(3*age+seed*24))
            if x+rad*2>-20 then
                clouds[#clouds+1]={x,y,rad,depth,age,i,.63+.37*seed}
            end
        end
    end
    table.sort(clouds,function(a,b) return a[4]<b[4] end)
    for _,q in ipairs(clouds) do aerated(table.unpack(q)) end
    -- Fine spray thrown clear of the lip follows ballistic arcs.
    local instances={}
    for k=0,56 do instances[k]=crossSection(3.75+2.3*k/56) end
    for i=1,4890 do
        local birth=2.28*r()^1.76
        local age=time-birth
        local source=instances[floor(56*birth/2.3)]
        local vx=r(-924,436)
        local vy=r(254,1256)
        local dx=r(-92,79)
        local dz=r(-26,25)
        local rad=r(.67,4.2)
        local hei=age*(vy-644*age)
        if age>0 and hei>0 then
            local xx=source.lip-71+dx+age*vx
            local yy=source.base+dz-hei
            local alpha=smooth(0,.115,age)*(1-smooth(.63,1.76,age))
            if i%8==0 then
                halo(xx,yy,rad*7,rad*5.2,mint,.27*alpha)
            else
                line(xx,yy,xx-vx*.013,yy+.013*(vy-1288*age),rad,i%3==0 and white or mint,.8*alpha)
            end
        end
    end
end

-- Scattered light is strongest in the thin wall between barrel and sun.
local function translucence(S,t)
    local r=randoms(5584)
    local x=S.lip+187
    local y=S.back(x)
    save()
    M(S.lip-27,S.back(S.lip-27))
    for j=1,80 do
        local u=S.lip-27+j*13
        L(u,S.back(u))
    end
    L(S.lip+1051,816) L(S.lip-39,816) Z() g.clip()
    halo(x+50,y+93,529,328,0xffdf8e,.31,.37)
    for i=1,94 do
        local X=x+r(-122,576)
        local Y=S.back(X)
        local w=r(3,39)
        local h=r(138,427)
        local d=sin(X*.036+t*2.13)
        local a=(.5+.5*sin(X*.083+1.91*t))*r(.04,.18)
        local c=i%3==0 and 0x0b7173 or 0xffffac
        linear(0,Y,0,Y+h,0,c,a,.36,c,a*.38,1,c,0)
        shape({X-w,Y,X+w,Y,{X-63,Y+49,X-103+58*d,Y+h*.71,X-273,Y+h}})
    end
    for i=1,287 do
        local X=x+r(-248,679)
        local Y=S.back(X)+r(24,253)+14*sin(4.3*t+i)
        local radius=r(.65,3.4)
        line(X,Y,X-1.67*radius,Y+1.78*radius,radius,0xfffdbb,r(.09,.42))
    end
    restore()
end
local function foamLines(S,t)
    local r=randoms(316)
    -- Small skims of dissolving bubble chains above the nearest wavelets.
    for n=1,84 do
        local j=48+floor(16*r())
        local z=j/62
        local y=H(t)-4+z^2*563+12*z*sin(.537*j+3*t)
        local x0=r(-64,1981)+16*sin(2.2*t+n)
        local amp=r(3,19)
        local spread=r(21,118)
        local f=sin(1.76*t+n)^2
        for i=1,26 do
            local q=i/26
            local x=x0+(q-.5)*spread+r(-3,3)
            local a=f*sin(q*pi)*r(.36,.92)
            local Y=y+chop(x,z,t,j)+amp*(.37+.71*sin(q*7+i*.26+t*3))+r(-4,4)
            local rad=r(.61,2.81)
            ellipse(x,Y,rad*1.75,rad,0xc9f5db,a)
        end
    end
end
local function backwash(S,t)
    local r=randoms(5827)
    if t<4.39 then return end
    for j=1,49 do
        local u=(j-1)/49
        local x0=1261*u
        local age=t-4.39-u*.94
        local offset=r(0,246)
        local z=sin(j*7+t*.72)
        local rad=r(92,184)
        local depth=r(.4,.84)
        if age>0 then
            local X=x0-93*age
            local y=S.y+263*(1-u)+offset+54*sin(2.77*age+j)
            local a=clamp(age/.61)
            local size=rad*a
            local Y=y+210*(1-a)+169*max(0,age-.81)
            aerated(X,Y,size,depth,age,460+j,.63+.26*z)
        end
    end
end
local function closeSpray(t)
    if t<3.74 then return end
    local r=randoms(6372)
    local age=t-3.75
    for i=1,2381 do
        local q=age-r(0,2.04)
        local x0=1083+r(-72,83)+(age-q)*234
        local vx=r(-1048,63)
        local vy=r(237,978)
        local rad=r(.58,3.7)
        if q>0 and q<1.7 then
            local xx=x0+vx*q
            local yy=843-vy*q+622*q*q
            local a=clamp(1-q/1.48)
            disk(xx,yy,rad,white,a*.73)
            if rad>3.43 then halo(xx,yy,rad*3,rad*3,mint,a*.52) end
        end
    end
end

local function turbulence(image,S,t)
    -- A moving displacement grid modulates the hand-drawn flow, with less
    -- vertical relief in the distance and extra short waves on the crest.
    local map=warped(image,0,0,1920,1080,248,155,function(x,y,i,j)
        local px=x+46*t
        local py=y+34*t
        local k=.67+smooth(623,1070,y)*.54+.63*smooth(3.75,4.61,t)*smooth(137,620,y)
        local f=sin(.019*px+.013*py+sin(.041*py-3*t))
        local a=sin(.064*px+sin(.057*py+t*1.41)*1.93)
        local b=sin(.082*py+sin(.027*px+3*t)*2.1)
        local jitter=1.52*sin(hash(j*693+i)*tau+3.2*t)
        return x+k*(8.42*f+3.16*a+2.1*b+jitter),y+k*(7.72*sin(.016*px+1.31*b-2.53*t)+3.28*a-jitter),1
    end)
    blend(map)
end
return function(t)
    local S=crossSection(t)
    heavens(t)
    sea(t,false)
    g.push()
    wall(S,t)
    translucence(S,t)
    curtain(S,t)
    streaks(S,t)
    cap(S,t)
    plume(S,t)
    falling(S,t)
    sea(t,true)
    foamLines(S,t)
    backwash(S,t)
    whiteWater(S,t)
    local before=g.pop()
    turbulence(before,S,t)
    closeSpray(t)
    return 3
end
