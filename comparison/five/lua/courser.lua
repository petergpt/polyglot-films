-- COURSER / a gallop woven from luminous copper filaments.
-- All dimensions refer to the camera plane at the near side of the horse.
local ember,peach,flash,rose=0xef622d,0xffb373,0xffffba,0xff3924
local function terrain(t,d)
    linear(0,0,0,850,0,0x050817,1,.45,0x0d1e38,1,.8,0x355072,1,1,0x282744,1)
    paint()
    halo(1490-d*.009,500,1170,576,0x6071a1,.37)
    for i=1,215 do
        local x=(1920*hash(i*2)-d*.006)%1920
        local y=hash(i*2+1)*551
        local a=hash(5*i+1123)*.42
        disk(x,y,.45+hash(i+726)*1.15,0xe8f1ff,a)
    end
    local blues={0x253958,0x182a49,0x101d34,0x0b1329,0x060e1b}
    for l=1,5 do
        local delta=d*(.016+l*l*.006)
        local start=floor(delta/6)
        local function profile(q)
            return 410+77*l-(noise(q/470,l*827)+noise(q/146,l*41)*.46+noise(q/45,l)*.19+noise(q/19,46)*.085-1)*200
        end
        M(-10,830)
        for i=start-1,start+322 do
            local y=profile(i*6)
            L(i*6-delta,y)
        end
        L(1930,830)
        linear(0,463+l*48,0,800,0,blues[l],1,1,tint(blues[l],0x59749d,.21*(5-l)/4),1)
        fil()
    end
    linear(0,785,0,1080,0,0x111c31,1,.13,0x162236,1,.27,0x060c1b,1,1,0x030811,1)
    rect(0,783,1920,300)
    for i=1,330 do
        local y=783+299*hash(i+380)
        local s=.15+.85*smooth(782,838,y)+.33*clamp((y-860)/205)
        local x=(2300*hash(i*37)-d*s)%2300-220
        local w=hash(i+843)*145+15
        linear(x,0,x+w,0,0,0x6888b5,0,.52,0x728eb8,.035+.19*hash(i+800),1,0x6784a8,0)
        line(x,y,x+w,y,.55+hash(i+1300)*1.96)
    end
end

local function integral(x,a,b)
    if x<a then return 0 elseif x>b then return x-(a+b)*.5 end
    local u=(x-a)/(b-a)
    return (b-a)*u^3*(1-u*.5)
end
local function phase(t) return 1.54*t+.218*integral(t,2.53,3.55) end
local function distance(p) return 1640*p+284*integral(p,3.92,5.53) end
local function camx(p) return sin(p*1.36)*16 end
local function speed(p) return smooth(3.92,5.53,p) end

-- Interpolate two cubic guides to comb the light along the anatomy.
local function thread(A,B,u,q)
    local d=sin(u*pi)*q
    M(mix(A[1],B[1],u),mix(A[2],B[2],u))
    C(mix(A[3],B[3],u)+d*.41,mix(A[4],B[4],u)+d,
      mix(A[5],B[5],u)-d*.6,mix(A[6],B[6],u)-d*.56,mix(A[7],B[7],u),mix(A[8],B[8],u))
end
local function loom(A,B,n,k,j,v)
    local r=randoms(n*246+57)
    for i=0,n do
        local u=(1-cos((i+r(-.36,.36))/n*pi))*.5
        local m=r()
        local c=m<.38 and 0xf6471d or m<.73 and 0xff8243 or m<.965 and 0xffb763 or 0xffeeb5
        local z=(.55+.45*sin((u*3+(v or 0))*pi)^2)*k
        thread(A,B,u,r(-j,j))
        pen(r(.48,2.05),c,z*r(.41,.99))
    end
end
local function fiber(p,w,k)
    edge(p,w*3.4,ember,k*.15)
    edge(p,w,peach,k)
    edge(p,w*.48,flash,k*.72)
end

local function barrel(t,p,pulse)
    local outline={606,411,{602,323,683,278,801,309},
       {939,346,1030,334,1127,302},{1195,283,1274,344,1268,447},
       {1268,499,1201,551,1146,557},{1024,610,916,534,807,553},
       {727,589,622,553,606,411}}
    radial(885,419,28,919,458,365,0,0x4c1d1b,.92,.74,0x30121a,.98,1,0x7a291a,.96)
    closefill(outline,nil,nil,3,ember,.94)
    save() path(outline) g.clip()
    -- barrel and rib cage
    loom({622,374,734,243,943,414,1215,276},{626,505,804,497,1052,671,1248,520},71,.65,22)
    loom({675,507,880,523,1133,367,1218,312},{679,375,821,270,981,454,1188,352},41,.53,16,.7)
    loom({694,495,806,535,982,541,1123,535},{611,416,808,664,1117,615,1217,489},30,.87,18)
    for i=1,38 do
        local u=i/38
        local x=763+u*378
        local y=289+sin(u*pi)*45
        edge({x,y,{x+93,405,x+34,545,x-61,582}},.65+i%5*.16,0xfe854e,.17+(i%6)/20)
    end
    loom({679,313,812,255,931,423,1198,258},{695,335,838,293,1048,435,1214,302},21,1.05,16)
    -- rotating shoulder blade
    local j=13*sin(p*tau+1.2)
    loom({1096,304,1111,386,978,488,1154+j,542},{1142,298,1213,313,1318,465,1212+j,518},43,.88,21)
    loom({1170,336,1143,421,1031,471,1188+j,551},{1211,298,1325,407,1210,528,1165+j,540},33,.66,10)
    -- pelvic fan
    loom({622,468,553,303,759,249,839,334},{731,529,886,514,869,388,759,317},50,.76,19)
    loom({700,535,580,429,606,321,755,311},{736,548,786,428,743,381,883,333},26,.76,21)
    restore()
    loom({605,410,614,526,674,598,817,542},{618,407,639,479,694,551,785,457},27,.76,18)
    fiber({606,414,{598,311,701,288,782,305},{876,322,929,348,1024,329}},2.5,.95)
    fiber({886,547,{998,554,1061,615,1206,530}},2.4,.87)
    fiber({728,535,{898,500,1016,585,1154,397}},1.37,.74)
    halo(905+145*cos(p*tau),386,420,170,ember,.095+pulse*.24)
end

local function neck(t,p,nod)
    local a=nod
    local silhouette={1046,326,{1144,294,1231,153+a,1366,193+a},
      {1407,198+a,1432,225+a,1421,282+a},{1333,307+a,1320,423,1241,503},
      {1210,535,1132,516,1093,479}}
    linear(1073,400,1368,285,0,0x6c231c,.08,.33,0x5a2019,.73,1,0x32121a,1)
    shape(silhouette)
    loom({1030,338,1155,302,1254,144+a,1385,199+a},{1137,501,1288,480,1277,295+a,1400,241+a},57,.86,18)
    loom({1170,509,1317,489,1306,331+a,1392,287+a},{1192,387,1234,319,1333,279+a,1420,261+a},30,.82,14)
    loom({1063,325,1195,252,1263,204+a,1410,222+a},{1092,413,1260,265,1345,321+a,1413,272+a},34,.79,13)
    loom({1302,264+a,1262,389,1249,447,1159,507},{1396,275+a,1303,422,1287,503,1177,529},21,.9,13)
    loom({842,329,1070,376,1138,290,1245,221+a},{889,396,1040,463,1151,316,1280,252+a},22,.69,17)
    loom({1079,343,1052,460,1092,504,1233,485},{1131,305,1105,414,1133,510,1219,517},19,.72,19)
    fiber({1061,320,{1174,265,1266,137+a,1389,203+a}},2.75,1)
    fiber({1396,286+a,{1317,331+a,1325,461,1223,518}},2.4,.88)
end

local function face(t,p,a,tilt)
    save() translate(1383,224+a) rotate(tilt) translate(-1383,-224)
    -- Two independently cocked ears, the near ear's inner hollow.
    for i=1,2 do
        save() translate(i==1 and 1416 or 1377,219) rotate((i==1 and .26 or -.07)+.071*sin(p*tau+i))
        closefill({-23,1,{-29,-40,-1,-100,9,-102},{17,-66,30,-31,3,0}},
            0x351015,1,2.1,0xff9250,1)
        loom({-22,1,-29,-40,-1,-100,9,-102},{4,0,24,-26,16,-73,9,-100},11,1,7)
        edge({-15,-18,{-16,-49,1,-85,7,-90}},2.3,peach,.92)
        restore()
    end
    local outline={1325,252,{1322,200,1369,172,1418,190},
        {1451,196,1474,226,1487,245},{1500,267,1495,273,1514,286},
        1585,347,{1603,352,1616,353,1621,369},{1637,408,1598,434,1568,421},
        {1544,414,1529,403,1519,387},1468,352,{1454,345,1446,329,1426,330},
        {1370,351,1314,302,1325,252}}
    radial(1424,253,15,1466,268,210,0,0x512016,1,.63,0x250e17,1,1,0x67251d,1)
    closefill(outline,nil,nil,3,ember,1)
    save() path(outline) g.clip()
    loom({1327,239,1373,109,1465,210,1502,269},{1340,304,1403,385,1487,255,1489,254},42,.9,9)
    loom({1367,215,1454,256,1406,344,1569,407},{1460,195,1514,308,1589,335,1638,382},37,.88,14)
    loom({1356,283,1372,352,1535,331,1579,429},{1417,313,1510,250,1561,396,1632,385},31,.8,10)
    loom({1334,251,1333,318,1414,360,1458,303},{1376,237,1457,217,1446,300,1408,323},33,.8,13)
    loom({1537,381,1554,447,1636,436,1629,371},{1549,366,1551,331,1641,354,1623,389},19,.81,8)
    restore()
    fiber({1369,192,{1415,176,1467,202,1488,248},{1499,273,1496,274,1515,286},1586,348},2.6,.97)
    edge({1525,390,{1552,398,1575,407,1604,406}},5,0x2c0f17,1)
    edge({1532,398,{1556,407,1575,413,1604,408}},1.6,0xffd78c,.96)
    closefill({1573,363,{1585,348,1613,368,1599,382},{1593,394,1578,383,1573,363}},
         0x281119,.94,2,peach,.94)
    fiber({1567,361,{1585,343,1618,363,1605,383}},1.6,.98)
    -- eye set high on the cheek
    edge({1418,251,{1419,235,1441,218,1460,246}},7,0x61221b,1)
    closefill({1423,245,{1433,230,1452,233,1457,248},{1449,260,1435,261,1423,245}},
        0x1c0913,1,2,peach,1)
    ellipse(1442,246,9,7,0xff7126,1)
    ellipse(1443,246,6,4,0x2b0d13)
    disk(1448,242,3.5,0xfff6bf)
    halo(1448,242,14,14,flash,.5)
    fiber({1417,233,{1437,218,1451,227,1457,238}},1.7,.9)
    for i=1,19 do
        local h=hash(i+131)
        edge({1385+i*2,196,{1431+h*9,158+h*31,1463+h*10,206-h*10,1491+h*18,206+h*27}},
            .63+h,peach,.6)
    end
    restore()
end

local function hair(t,p,a,isTail)
    local r=randoms(isTail and 512 or 8721)
    local n=isTail and 201 or 225
    local blast=bell((t-(isTail and 3.46 or 3.18))/.42)
    for i=1,n do
        local f=r()
        local u=r(-1,1)
        local width=r(.57,2.3)
        local len=(isTail and r(300,511) or r(155,365))*(1+.14*speed(p))
        local x=isTail and 668+13*u or 1373-235*f
        local y=isTail and 341+16*u or 193+a*(1-f)+100*f^1.9+8*u
        local z=(isTail and 95 or 71)*(r(.51,1.32))
        local softness=r(.27,.97)
        local delay=r(-.52,.52)
        local off=hash(i*66)*tau
        local function hairY(s)
            local drift=isTail and (174*s-69*sin(s*pi)) or (60*s-72*sin(pi*s))
            return y+drift+z*(u*s+.55*s*sin(p*tau-7*s+delay)+.24*s*sin(4*t-15*s+off)+.35*sin(s*pi)*sin(9*t-9*s+u))
        end
        local c=({0xff3d13,0xff7640,0xff6722,0xffa25e,0xffd38a})[i%5+1]
        c=tint(c,0xfff0a5,blast*.38)
        local A=min(1,softness*(.78+.16*blast))
        linear(x,y,x-len,y,0,c,A,.46,c,A,.86,c,A*.64,1,c,A*.03)
        M(x,y)
        local h0=y
        for j=1,4 do
            local s=j*.25
            local h1=hairY(s)
            local t0=(hairY(s-.24)-hairY(s-.26))/.24
            local t1=(hairY(s+.01)-hairY(s-.01))/.24
            C(x-len*(s-1/6),h0+t0,x-len*(s-1/12),h1-t1,x-len*s,h1)
            h0=h1
        end
        pen(width)
        local lead=(t-(isTail and 3.24 or 2.95))/.45
        if lead>-.23 and lead<1.22 then
            local u=clamp(lead+r(-.06,.06))
            local hi=bell((u-.5)/.5)*bell((u-lead)/.096)
            local p0,p1=clamp(u-.057),clamp(u+.071)
            stroke({x-len*p0,hairY(p0),x-len*u,hairY(u),x-len*p1,hairY(p1)},width*1.33,flash,.74*hi)
        else r() end
        if i%3==1 then
            local s=.3+.55*((t*1.05+f)%1)
            local light=bell((t-(isTail and 3.42 or 3.12)-s*.35)/.19)
            disk(x-len*s,hairY(s),.95+light*1.3,flash,(.35+light)*sin(s*pi))
        end
    end
end

-- Flexible tapered muscle and tendon. An axial offset rounds flexing bellies.
local function bundle(x,y,X,Y,r,R,bend,power,skin)
    local dx,dy=X-x,Y-y
    local l=length(dx,dy)
    save() translate(x,y) rotate(atan(dy,dx))
    local A={0,-r,l*.34,-r*1.16+bend,l*.66,-R*1.12+bend,l,-R}
    local B={0,r,l*.34,r*1.16+bend,l*.66,R*1.12+bend,l,R}
    local p={0,-r,{A[3],A[4],A[5],A[6],l,-R},
        {l+1.07*R,-R,l+1.07*R,R,l,R},{B[5],B[6],B[3],B[4],0,r},
        {-r*.7,r,-r*.7,-r,0,-r}}
    linear(0,-r,0,r,0,0x7d2816,skin,.44,0x351119,skin,1,0x8b2617,skin)
    shape(p)
    loom(A,B,floor(6+.32*(r+R)),power,5)
    thread(A,B,.02,0) pen(1.95,peach,.95*power)
    thread(A,B,.985,0) pen(1.8,peach,.77*power)
    restore()
end

local stance=.216
local function legpose(p,front,near)
    local start=(front and .292 or 0)+(near and .136 or 0)
    local q=(p-start)%1
    local s=speed(p)
    local ground=near and 856 or 839
    local x0=(front and 1351 or 865)+(near and 64 or 0)+s*35
    local x1=x0-(distance(p-q+stance)-distance(p-q))
    local hx,hy,rot,jx,jy
    local ext=s*(front and 68 or -68)
    if front then
        hx,hy,rot,jx,jy=keys({
          {0,x0,0,0,1206,526},
          {.11,x0-185,0,0,1155,541},
          {stance,x1,0,.07,1092,551},
          {.287,x1-81,80,.89,1083,554},
          {.406,976,190,1.49,1118,540},
          {.566,1128,247,1.36,1192,491},
          {.69,1359,243,.68,1273,470},
          {.798,1507+ext,201,-.34,1314,473},
          {.875,1510+ext,139,-.58,1292,490},
          {.963,x0+64,45,-.235,1230,512},
          {1,x0,0,0,1206,526}},q)
    else
        hx,hy,rot,jx,jy=keys({
          {0,x0,0,0,852,533},
          {.125,x0-200,0,0,764,548},
          {stance,x1,0,0,699,535},
          {.31,x1-147,68,.54,657,518},
          {.41,405+ext,153,.93,661,492},
          {.538,499+ext,210,1.28,710,487},
          {.68,709,224,1.39,810,511},
          {.79,911,154,.96,876,529},
          {.875,979,100,.39,894,530},
          {.96,x0+63,36,.06,869,521},
          {1,x0,0,0,852,533}},q)
    end
    if q<=stance then
        hx=x0-distance(p)+distance(p-q)
        hy=0
    end
    hx=hx+camx(p-q)+smooth(stance,1,q)*(camx(p)-camx(p-q))
    return q,hx,ground-hy,rot,jx,jy
end
local function leg(p,front,near,B)
    local q,x,y,a,j,k=legpose(p,front,near)
    local ax,ay=B(front and 1206 or 711,front and 428 or 401)
    j,k=B(j,k)
    local u=x-23*cos(a)+47*sin(a)
    local v=y-23*sin(a)-47*cos(a)
    local dx,dy=unit(u-j,v-k)
    local d=length(u-j,v-k)
    local len1,len2=front and 152 or 172,front and 138 or 142
    local ll=(d*d+len1*len1-len2*len2)/(max(4,d)*2)
    local pressure=len1^2-ll^2
    local flex=sqrt(.5*(pressure+sqrt(pressure*pressure+2300^2)))
    local bend=(front and -1 or 1)*flex
    local midx,midy=j+dx*ll-dy*bend,k+dy*ll+dx*bend
    local power=near and .87 or .54
    bundle(midx,midy,u,v,13.5,11.1,front and 3 or -2,power,.97)
    bundle(u,v,x-11*cos(a)+23*sin(a),y-11*sin(a)-23*cos(a),15,12,1,power,.96)
    bundle(j,k,midx,midy,front and 32 or 39,17,front and -4 or 5,power,.95)
    bundle(ax,ay,j,k,front and 57 or 76,front and 32 or 46,front and 4 or -17,power*.71,.53)
    local sign=front and 1 or -1
    -- Carry selected staples across the articulated joints as long unbroken skeins.
    -- Their rakes rotate in the local bisector of the bones.
    local ix,iy=unit(j-ax,k-ay)
    local ox,oy=unit(midx-j,midy-k)
    local tx,ty=unit(u-midx,v-midy)
    local jdx,jdy=unit(ix+ox,iy+oy)
    local kdx,kdy=unit(ox+tx,oy+ty)
    local num=near and 31 or 19
    for i=0,num do
        local z=cos(pi*i/num)
        local zz=z*(front and 54 or 73)
        local jz=z*(front and 32 or 42)
        local xa,ya=ax+zz*iy,ay-zz*ix
        local xj,yj=j+jdy*jz,k-jdx*jz
        local xk,yk=midx+kdy*16*z,midy-kdx*16*z
        local beginx,beginy
        if front then
            beginx,beginy=B(1128+z*28,322+27*z*z)
        else
            beginx,beginy=B(723+z*74,313+z*z*23)
        end
        M(beginx,beginy)
        C(beginx+61*sign+zz*.33,beginy+20,xa-ix*36,ya-iy*36,xa,ya)
        C(xa+33*ix,ya+33*iy,xj-38*jdx,yj-38*jdy,xj,yj)
        C(xj+jdx*34,yj+jdy*34,xk-kdx*23,yk-kdy*23,xk,yk)
        C(xk+22*kdx,yk+22*kdy,u+z*12*ty,v-20-z*12*tx,u+z*12,v)
        local cc=i%4==0 and peach or i%9==1 and flash or ember
        pen(.64+1.12*hash(i+553),cc,power*(.38+.29*abs(z)))
    end
    for i=1,8 do
        local f=(i-4.5)*2.35
        M(midx-26*ox+oy*f,midy-26*oy-ox*f)
        C(midx+6*ox+21*kdy*f/9,midy+6*oy-21*kdx*f/9,midx-6*tx+18*kdy*f/9,midy-6*ty-18*kdx*f/9,midx+tx*23+ty*f,midy+ty*23-tx*f)
        pen(1.44,peach,power*.6)
    end
    fiber({midx-sign*8,midy-4,{midx-10*sign,midy+32,u-11*sign,v-17,u,v+8}},1.34,power*.91)
    save() translate(x,y) rotate(a)
    local hoof={-22,-24,{-12,-32,3,-31,10,-27},28,-6,26,-1,-19,0,-26,-7}
    linear(-17,-25,4,3,0,0xe2562a,1,.39,0x6d2619,1,1,0xffb75d,1)
    closefill(hoof,nil,nil,2,peach,power)
    for i=1,9 do
        local xx=-23+i*3.6
        line(xx,-25,xx+4+i*.9,-3,1.2,flash,power*.59)
    end
    line(-19,-2,25,-3,2.8,flash,.89)
    restore()
end

local function impacts(p)
    for i=0,3 do
        local front,near=i>=2,i%2==1
        local start=(front and .292 or 0)+(near and .136 or 0)
        local age=(p-start)%1
        local ap=p-age
        local ground=near and 856 or 839
        local x=(front and 1351 or 865)+(near and 64 or 0)+35*speed(ap)+camx(ap)+distance(ap)-distance(p)
        local r=randoms(3124+floor(ap+.02)*130+i*37)
        local lum=bell((age-.032)/.103)
        halo(x,ground,154,43,ember,.89*lum)
        halo(x,ground,62,19,flash,lum)
        for k=1,67 do
            local v=r(49,484)
            local drift=r(-322,210)
            local a=age-r(0,.095)
            local dz=v*a-548*a*a
            local xx=x+r(-19,31)+a*drift
            local yy=ground-dz
            local rad=r(.72,3.34)
            if a>0 and dz>0 and xx>-40 then
                line(xx,yy,xx+(60+drift)*.024,yy+(v-1096*a)*.026,rad,
                    k%4==0 and flash or peach,clamp(1.3-a*2))
                if k%4==0 then halo(xx,yy,rad*4,rad*4,ember,.55) end
            end
        end
    end
end

local function reflection(src,t,d,p)
    local reflec=warped(src,0,817,1920,263,128,183,function(x,y,i,j)
        local z=y-850
        local u=(x+d)*.013
        local a,b=sin(j*.91+u+1.1*t),sin(j*.257-u*.58+t*.9)
        local w=hash(j+34)
        local jitter=(a*.5+b*.39+(w-.5)*1.46)
        local v=856-(y-855)*1.35+jitter*(7+z*.14)
        local alpha=.31+.35*(.5+.45*a+.54*(w-.5))
        return x+jitter*(11+.11*z),v,alpha*smooth(816,850,y)*mix(.87,.42,z/240)
    end)
    blend(reflec,1,add)
    blend(g.blur(reflec,8),.6,add)
end

return function(t)
    local p=phase(t)
    local d=distance(p)
    local a=p*tau
    local X,Y=camx(p),-9+36*cos(a-2.25)+6*sin(2*a-.55)
    local tilt=-.068*sin(a+.1)+.015*sin(2*a)
    local nod=12*sin(a+.53)
    local pulse=bell((t-3.01)/.34)
    local function B(x,y)
        return X+945+(x-945)*cos(tilt)-(y-431)*sin(tilt),
               Y+431+(x-945)*sin(tilt)+(y-431)*cos(tilt)
    end
    local function bodyspace()
        save() translate(X+945,Y+431) rotate(tilt) translate(-945,-431)
    end
    terrain(t,d)
    halo(937+X,842,720,37,0x000309,.74)
    g.push()
    bodyspace() hair(t,p,nod,true) restore()
    g.push()
    leg(p,false,false,B) leg(p,true,false,B)
    blend(g.pop(),.78)
    bodyspace()
    barrel(t,p,pulse)
    neck(t,p,nod)
    hair(t,p,nod,false)
    face(t,p,nod,.053*cos(a+1.4))
    restore()
    leg(p,false,true,B)
    leg(p,true,true,B)
    impacts(p)
    local horse=g.pop()
    reflection(horse,t,d,p)
    blend(g.blur(horse,38),.49+pulse*.22,add)
    blend(horse)
    blend(g.blur(horse,6.5),.49+pulse*.22,add)
    return 3
end
