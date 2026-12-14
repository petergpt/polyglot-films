-- RAIN ON A BUTTERFLY
-- The structural colour travels across the relief of the wing. Each lamella
-- has its own scalloped edge, longitudinal ribs and fine transverse bars.
local night=0x061325
local function colour(h)
    if h<.25 then return tint(0x253492,0x0287d2,smooth(-.02,.25,h))
    elseif h<.46 then return tint(0x0184cd,0x07c7cc,smooth(.25,.46,h))
    elseif h<.72 then return tint(0x05cdd1,0x19ba82,smooth(.46,.72,h))
    elseif h<.84 then return tint(0x23bb7f,0x9ad256,smooth(.72,.84,h))
    else return tint(0xabd665,0xff9e33,smooth(.84,1.01,h)) end
end
local function lamella(x,y,angle,wide,long,base,light,hue,i,flash)
    save()
    translate(x,y) rotate(angle) scale(wide/140,long/244)
    local r=randoms(i*257)
    local tip=r(.6,1.22)
    local tips={r(-3,4),r(-1,5),r(-4,3),r(-2,5),r(-4,4)}
    local function edgePath()
        M(4,-219)
        C(-46,-209,-66,-96,-67,-48)
        C(-67,-20,-59,-3,-56,5)
        for j=0,4 do
            local X=-56+22*j
            local v=11-(j-2)^2*2.5+tips[j+1]
            C(X+4,v+11*tip,X+13,v+8*tip,X+17,v+6*tip)
            L(X+22,6)
        end
        C(65,-4,71,-40,62,-92)
        C(51,-155,42,-225,4,-219)
        Z()
    end
    save()
    translate(1,10)
    edgePath()
    fil(0x02081a,.64)
    restore()
    edgePath()
    local shadow=tint(night,base,.17)
    local mid=pale(base,.41+.24*light)
    local hot=tint(base,0xeeffe8,.05+.31*light)
    linear(-55,-50,73,-52,0,shadow,1,.24,mid,1,.43,pale(base,.82),1,.77,mid,1,1,shadow,1)
    g.fill_preserve()
    g.clip()
    local n=13+i%5
    local bend=r(-7,7)
    local function drawRibs(dx)
        for j=0,n do
            local X=(2*j/n-1)*68
            local q=bend+2*sin(i+j*.59)
            M(X*.78+q+dx,-119)
            C(X*.89+q+dx,-100,X*1.12+dx,-46,X*.96+dx,26)
        end
    end
    drawRibs(-1.3)
    pen(3.24,night,.59)
    drawRibs(1.12)
    linear(0,-141,0,20,0,mid,.14,.41,hot,.34*light,.77,hot,.74+.16*light,1,hot,.67)
    pen(2.12)
    for j=0,n do
        local x=(2*j/n-1)*64
        local y=r(-71,8)
        M(x*.997,y) L(x*.987,y+3.6)
        M(x-1.7,y-13) L(x-1.27,y-11)
    end
    pen(.83,0xfffbdd,.19+.61*flash)
    for j=0,25 do
        local y=-116+j*5.17
        M(-70,y+sin(i+j))
        C(-32,y+6,30,y+4.5,71,y)
    end
    pen(.83,0x05264a,.38)

    if flash>.04 then
        local dx=23*sin(i)
        linear(dx-27,-74,dx+29,-42,0,hot,0,.49,0xeaffe8,.41*flash,1,hot,0)
        paint()
    end
    linear(0,-134,0,20,0,night,.98,.36,night,.71,.7,hot,.12,1,night,.13)
    paint()
    restore() -- The clipping path belongs to this scale.
    save() translate(x,y) rotate(angle) scale(wide/140,long/244)
    edgePath()
    linear(0,-130,0,27,0,night,.44,.48,night,.7,.87,hot,.72,1,hot,.89)
    pen(1.79)
    restore()
end
local function wing(t,X,Y,theta)
    paint(night)
    local sn,cs=sin(theta),cos(theta)
    local lightWave=1.83*t
    for j=11,-13,-1 do
        for i=-15,15 do
            local seed=1153+(j+16)*100+i
            local u=(i+.5*(j%2))*116+(hash(seed)-.5)*16
            local v=j*103+(hash(seed+647)-.5)*24
            local a=u+.18*v
            local w=v-.23*u
            local phase=.0036*a+.0031*w+lightWave
            local tilt=sin(phase)
            local bend=.12+.88*smooth(10,390,abs(v))
            local x=X+(805+u)*cs-v*sn+29*tilt*bend
            local y=Y+(805+u)*sn+v*cs+32*cos(phase*.83+t*.42)*bend
            if x>-108 and y>-75 and x<2112 and y<1356 then
                local scale=1+.07*tilt+.055*cos(t*1.2+i*.38+j*.3)
                local orient=theta-.803+.116*sin(.002*w+.004*u)+.068*cos(phase)+.11*(hash(seed+345)-.5)
                local amber=bell((.69*u+.73*v-386+137*sin(w*.004))*.0053)
                local hue=.37+.21*sin(v*.0043+u*.0027+t*2.4)+.16*cos(.004*w-.007*u+t*.76)+.59*amber+.1*(hash(seed+555)-.5)
                local f=bell((cos(phase)-.61)*2.1)
                local lum=.44+.31*f+.31*hash(seed+1539)+.16*sin(w*.003-.003*u+.9*t)
                local spec=bell((sin(phase+hash(seed+1932)*.35)-.67)*5)
                local c=colour(hue+.027)
                c=tint(c,0xffb552,amber*.33)
                c=pale(c,lum+.27*spec)
                lamella(x,y,orient,155+31*hash(seed+626),255*scale,c,lum,hue,seed,spec)
            end
        end
    end
end

-- Travel is measured along the diagonal of the wing. A second coordinate
-- normal to it lets the lens and both halves of a forming neck share one frame.
local track={{0,0},{.82,165},{1.56,303},{2,402},{2.45,584},{3.5,797},{3.95,987},{4.88,1240},{6,1498}}
local mainR,small1,small2=155,103,114
local R1=(mainR^3+small1^3)^(1/3)
local function basis(t)
    local X=231+12*sin(1.57*t)+5*sin(3*t)
    local Y=204+13*cos(1.6*t)+7*sin(3.2*t)
    local angle=.432+.018*sin(1.47*t)
    local c,s=cos(angle),sin(angle)
    local function localToWing(u,v) return X+c*u-s*v,Y+s*u+c*v end
    local function wingToLocal(x,y) return (x-X)*c+(y-Y)*s,(y-Y)*c-(x-X)*s end
    return X,Y,angle,localToWing,wingToLocal
end

local function makeDrop(u,r,elongation,main,angle)
    return {u=u,r=r,a=r*elongation,b=r*.953/elongation,main=main,angle=angle}
end
local function oscillation(t)
    t=t-.253
    if t<0 then return 0 end
    return .127*sin(22*t)*exp(-4.8*t)
end
local function droplets(t)
    local u=keys(track,t)
    local click=1+.025*sin(t*2.4)+.019*sin(t*4.9)
    local grow=0
    local e=click+oscillation(t-2)+oscillation(t-3.5)
    local beads={}
    local contact={}
    for j,ev in ipairs({{2,small1,mainR},{3.5,small2,R1}}) do
        local impact,r,R=table.unpack(ev)
        local a=t-impact
        local centre=keys(track,impact)+R*(1+.025*sin(impact*2.4)+.019*sin(impact*4.9)+oscillation(impact-2))+r
        local progress=smooth(.025,.449,a)
        grow=grow+r^3*progress
        if a<.46 then
            local offset=mix(centre,u,smooth(.0,.425,a)*.77)
            local near=makeDrop(offset,r*max(.00001,1-progress)^.333333,1+.04*oscillation(a),false,0)
            if a>=0 then contact={near,4+101*smooth(0,.16,a)}
            else beads[#beads+1]={near} end
        end
    end
    local big=makeDrop(u,(mainR^3+grow)^(1/3),e,true,0)
    beads[#beads+1]={big,contact[1],contact[2]}
    return beads
end

-- Smooth union of two ellipse fields, with a growing neck weighting the two
-- surface normals. Outside contact each drop remains an independent lens.
local function field(A,B,k)
    local mn,mx=A.u-A.a,A.u+A.a
    if not B then
        return function(u,v)
            local d=sqrt(((u-A.u)/A.a)^2+(v/A.b)^2)
            return (d-1)*A.r,A.u,A.r,d
        end,mn,mx
    end
    mn,mx=min(mn,B.u-B.a),max(mx,B.u+B.a)
    return function(u,v)
        local da=sqrt(((u-A.u)/A.a)^2+(v/A.b)^2)
        local db=sqrt(((u-B.u)/B.a)^2+(v/B.b)^2)
        local la,lb=(da-1)*A.r,(db-1)*B.r
        local h=clamp(.5+(lb-la)*.5/k)
        local d=mix(lb,la,h)-k*h*(1-h)
        local r=mix(B.r,A.r,h)
        return d,mix(B.u,A.u,h),r,1+d/r
    end,mn,mx
end
local function contour(A,B,k,field,mn,mx,point)
    local p,other={},{}
    local n=B and 181 or 111
    for i=0,n do
        local u=mix(mn,mx,(1-cos(i/n*pi))*.5)
        local hi,lo=244,0
        if B then
            for _=1,12 do
                local mid=(hi+lo)*.5
                if field(u,mid)>0 then hi=mid else lo=mid end
            end
        else
            lo=A.b*sqrt(max(0,1-((u-A.u)/A.a)^2))
        end
        local idx=i*2+1
        p[idx],p[idx+1]=point(u,lo)
        other[idx],other[idx+1]=point(u,-lo)
    end
    for i=#other-3,3,-2 do p[#p+1]=other[i] p[#p+1]=other[i+1] end
    return p
end
local function shadow(beads,point)
    g.push()
    for _,bead in ipairs(beads) do
        local A,B,k=table.unpack(bead)
        local eval,mn,mx=field(A,B,k)
        bead.curve=contour(A,B,k,eval,mn,mx,point)
        save() translate(A.r*.147,A.r*.213)
        polygon(bead.curve)
        fil(0x000515,.78)
        restore()
    end
    local sh=g.pop()
    blend(g.blur(sh,21),.76)
    blend(g.blur(sh,8),.54)
    for _,bead in ipairs(beads) do
        local A=bead[1]
        local x,y=point(A.u,0)
        local r=A.r
        halo(x+.63*r,y+.83*r,1.43*r,.81*r,0x010728,.73,.51)
        halo(x+.46*r,y+.92*r,.62*r,.135*r,0x8ffff8,.48,-.43)
    end
end

local function specular(x,y,r,angle,alpha,t)
    save() translate(x,y) scale(r,r) rotate(angle-.427)
    local dx=.051*sin(t*2.41+.51*x/300)
    local dy=.048*cos(t*2.16)
    -- Broad reflected sky, a sharp softbox, and a dark break between them.
    halo(-.19,-.75,.77,.38,0xe0fbff,.42*alpha,-.37)
    halo(-.59+dx,-.53+dy,.52,.39,0xaaf5ff,.43*alpha,-.72)
    halo(-.46+dx,-.53+dy,.28,.22,0xffffed,.79*alpha)
    ellipse(-.46+dx,-.53+dy,.147,.077,0xfffff8,.96*alpha,-.58)
    ellipse(-.25+dx,-.65+dy,.046,.027,0xffffff,.97*alpha,-.3)
    ellipse(-.64+dx,-.39+dy,.025,.044,0xffffff,.94*alpha,.59)
    halo(-.45+dx,-.52+dy,.49,.041,0xdafcff,.34*alpha,-.36)
    halo(.31,.66,.62,.17,0xf1fff7,.33*alpha,-.53)
    edge({.04,.83,{.29,.84,.68,.62,.76,.39}},.028,0xf1ffff,.58*alpha)
    edge({.27,.78,{.44,.73,.58,.64,.67,.54}},.013,0xffffff,.83*alpha)
    disk(.58,.625,.017,0xfffae5,.89*alpha)
    restore()
end
local function lens(bead,point,inverse,theta,substrate,t)
    local A,B,k=table.unpack(bead)
    local eval,mn,mx=field(A,B,k)
    local x,y=point(A.u,0)
    local R=A.r
    local x0,y0=point(mn,0)
    local x1,y1=point(mx,0)
    local pad=R*.85
    local nx,ny=math.ceil((x1-x0+2*pad)/3.1),math.ceil((y1-y0+2*pad)/3.1)
    local refracted=warped(substrate,x0-pad,y0-pad,x1-x0+2*pad,y1-y0+2*pad,nx,ny,
        function(px,py)
            local u,v=inverse(px,py)
            local d,centre,r,rho=eval(u,v)
            if d>6 then return px,py,0 end
            local m=clamp(rho)
            local factor=.414+.188*m*m-.63*m^9
            local shift=.103*r*(1-m*m)
            local wx,wy=point(centre+(u-centre)*factor+shift,v*factor-.36*shift)
            return wx,wy,1.16-.7*m^8
        end)
    save() polygon(bead.curve) g.clip()
    paint(0x031329)
    blend(refracted)
    -- Reflected sky and below-water caustic, animated by the wing's angle.
    linear(x-R*.22,y-R,x+R*.34,y+R,0,0x031224,.8,.21,0x184660,.24,.53,0x052e45,.08,.77,0x1d7f9a,.16,1,0x010a1b,.58)
    paint()
    local function rim(rr,u,alpha,coverage)
        save()
        if coverage then
            local a,b=point(coverage,0)
            translate(a,b) rotate(theta)
            if u==A.u then g.rect(-600,-600,600,1200) else g.rect(0,-600,600,1200) end
            g.clip() rotate(-theta) translate(-a,-b)
        end
        local xx,yy=point(u,0)
        radial(xx,yy,rr*.41,xx,yy,rr*1.08,0,0x041932,0,.54,0x144467,.09*alpha,.77,0x082638,.30*alpha,.86,0xb2f2f6,.34*alpha,.9,0xffffff,.5*alpha,1,0xffffff,0)
        rect(xx-rr*1.16,yy-rr*1.16,2.32*rr,2.32*rr)
        restore()
        specular(xx,yy,rr,theta,alpha,t)
    end
    local joint=B and ((A.u+B.u)/2+(A.r^2-B.r^2)/(max(.1,B.u-A.u)*2)) or nil
    rim(R,A.u,1,(joint and joint<A.u+1.09*R) and joint or nil)
    if B then rim(B.r,B.u,smooth(.07,.44,B.r/R)*smooth(.65,1.37,(B.u-A.u)/R),joint) end
    restore()
    polygon(bead.curve) pen(4.3,0x031324,.75)
    polygon(bead.curve)
    linear(x-R*.71,y-R*.66,x+R*.59,y+R*.64,0,0xfffdfa,.93,.21,0x82d6e9,.63,.51,0xe4faff,.19,.91,0xb9ffff,.85,1,0xe7fcff,.98)
    pen(2)
end

return function(t)
    local X,Y,angle,point,inverse=basis(t)
    local beads=droplets(t)
    wing(t,X,Y,angle)
    local substrate=g.copy()
    local soft=g.blur(substrate,4.3)
    blend(warped(soft,0,0,1920,1080,28,19,function(x,y)
        local u,v=inverse(x,y)
        local a=smooth(163,669,abs(v)+.19*abs(u-keys(track,t)))
        return x,y,a
    end))
    shadow(beads,point)
    for _,bead in ipairs(beads) do lens(bead,point,inverse,angle,substrate,t) end
    return 3
end
