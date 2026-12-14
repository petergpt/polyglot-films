# frozen_string_literal: true
# A filigree horse. A common travel coordinate drives the footing, landscape,
# and the point on the track left behind by every struck spark.
class Film
  ROAD=822
  COPPER=[0x80332b,0xe55a25,0xff9434,0xffd075,0xfff0ba].freeze
  def compose(t)
    @rng=Random.new(7282)
    @surge=smooth(2.65,3.43,t)
    @laps=2.03*t+0.18*[t-3,0].max*smooth(3,3.35,t)+0.33
    @phase=mod(@laps)
    @span=1340+182*@surge
    @travel=travel(@laps)
    @angle=0.074*sin(TAU*(@phase-0.30))
    @rise=(27+5*@surge)*cos(TAU*(@phase-0.32))+6*sin(TAU*2*@phase)
    @pulse=bell((t-3.08)/0.24)
    night
    layer(1)
    tail
    legs(false)
    mane
    local(948,344+@rise,@angle) do
      local(-948,-344) do
        torso
        neck
      end
    end
    legs(true)
    embers
    layer(2)
    paste(1)
    blur(6)
    layer(3)
    paste(2)
    blur(24)
    layer(0,false)
    paste(1)
    paste(2,0.47+@pulse*0.29,ADD)
    paste(3,0.75+@pulse*0.37,ADD)
    wet
    @grain=1.12
  end
  def rnd ; @rng.rand ; end
  def travel(p)
    x=p-5.67
    z=sat(x/1.6)
    1340*p+182*(1.6*(z**3-0.5*z**4)+[x-1.6,0].max)
  end
  def body(x,y)
    s=sin(@angle);c=cos(@angle)
    [948+(x-948)*c-(y-344)*s,344+@rise+(y-344)*c+(x-948)*s]
  end
  def night
    screen(lg(0,0,0,810,0x050714,0x102738,0x327080))
    halo(1520,640,980,0x74a7ab,0.33)
    140.times do
      x=rnd*1920;y=rnd*437
      dot(x,y,0.2+rnd*1.05,0xd8f4ff,rnd*0.49)
    end
    [0x234356,0x142d41,0x0b192a,0x080f1e].each_with_index do |col,j|
      path=[-20,810]
      (-20..1940).step(6) do |x|
        u=x+@travel*(0.003+0.0027*j*j)
        y=502+68*j+fb(u/(324-j*31.0)+68*j)*151+fb(u/34.0+j*33)*15
        path.push(x,y)
      end
      trace(path.concat([1940,810]),col)
      rect(0,562+j*58,1920,250,lg(0,565+58*j,0,715+j*48,[0,0x5f96ab,0],[1,0x66aad1,0.21]))
    end
    260.times do
      x=(rnd*1940-@travel*0.065)%1940-10;y=659+rnd*60+13*sin(x*0.007)
      oval(x,y,rnd*3+0.6,0.5+1.35*rnd,rnd<0.72 ? 0x9bddf9 : 0xff986b,rnd*0.63)
    end
    rect(0,726,1920,354,lg(0,726,0,1080,0x193241,0x0b1824,0x020917))
    1340.times do |i|
      z=rnd**1.85; y=726+354*z
      x=(rnd*2320-@travel*(0.14+z*3.18))%2320-250
      oval(x,y,5+rnd*(55+140*z),0.35+rnd*(0.65+z*2),i%3==0 ? 0x02030b : 0x598ba6,rnd*0.21)
    end
  end
  def wet
    layer(4)
    paste(1)
    paste(2,0.78,ADD)
    blur(1.4,2)
    layer(0,false)
    warp(4,0,ROAD,1920,1080-ROAD,98,95) do |x,y|
      h=y-ROAD;d=h/257.0; u=(x+@travel*(1+0.4*d))*0.013
      wave=sin(0.74*h+sin(u)*2)+sin(h*0.15-0.68*u)+noise(h*0.19+u)
      b=hash1((h*10).round)
      [x+(0.5+17*d)*wave, ROAD-h*2.25+(2+24*d)*wave, (0.26+0.59*b)*(1-d*0.67)]
    end
    470.times do
      z=rnd
      x=(rnd*2050-@travel*(1+z*0.36))%2050-80
      y=ROAD+258*z
      oval(x,y,0.8+rnd*(25+z*40),0.4+rnd*1.6,0x010815,rnd*0.73)
    end
  end
  # A bundle of fine, individually curved wires spanning two cubic guides.
  def wires(a,b,n=22,strength=1,jitter=6,colors=COPPER)
    n.times do |i|
      f=(i+rnd)/n
      p=Array.new(8){|k|mix(a[k],b[k],f)+(rnd-0.5)*jitter*(k<2||k>5 ? 0.45 : 1)}
      g=rnd**1.6
      c=palette(colors,0.18+0.80*g)
      wide=0.55+1.05*rnd
      bez(*p,c,wide,strength*(0.23+g*0.54))
      if i%7==2
        q=cubic(p,rnd)
        dot(*q,0.7+rnd*1.5,0xffd67f,0.73*strength)
      end
    end
  end
  def trim(shape,w=2,a=1)
    path(shape,0xe34f13,w*2.8,a*0.52)
    path(shape,0xffb044,w,a)
    path(shape,0xffdf9c,w*0.42,a*0.93)
  end
  def torso
    shape=[602,347,[600,304,648,255,717,259],[834,256,901,308,1025,268],
      [1064,250,1111,242,1150,271],[1241,293,1225,435,1184,468],
      [1148,524,1081,496,1021,502],[900,531,819,484,773,480],[641,493,575,428,602,347]]
    path(shape,lg(0,259,0,504,0x61291d,0x281620,0x361717,0x120d1a,0x60221c))
    clip(shape) do
      wires([602,351,659,174,846,294,1043,261],[599,386,717,223,879,425,1134,290],38,1.0,31)
      wires([701,340,819,368,1023,435,1164,294],[700,435,833,511,1002,597,1169,434],55,0.88,20)
      wires([781,257,839,283,894,371,871,501],[1144,234,973,293,1134,447,993,517],23,0.68,40)
      wires([798,455,873,485,961,508,1042,484],[761,452,861,494,945,550,1082,489],15,0.94,7)
      wires([629,322,671,201,761,235,992,301],[628,332,694,206,761,257,822,295],8,1.0)
      wires([603,405,585,318,673,292,754,274],[649,442,579,316,661,280,779,264],14)
      wires([598,346,576,444,709,485,818,420],[623,370,580,434,655,532,819,450],22,0.92,11)
      wires([628,401,677,411,731,445,789,374],[636,465,688,485,771,470,805,418],11,0.72,24)
      wires([1031,381,1039,481,1075,521,1171,474],[1086,351,1094,456,1103,518,1199,431],16)
    end
    trim([602,352,[600,304,648,255,717,259],[834,256,901,308,1025,268]],2.7)
    trim([602,347,[580,449,651,484,726,480]],1.55)
    trim([786,477,[862,510,937,525,1021,502],[1081,496,1148,524,1184,468]],1.8)
  end
  def neck
    # Counter-move the poll while the withers roll under the neck.
    local(1087,298,-@angle*0.72+0.027*sin(@phase*TAU+0.9)-0.016*@surge) do
      local(-1087,-298) do
        bridge=[1028,271,[1122,253,1190,157,1333,161],[1378,159,1402,172,1435,198],1393,281,
          [1324,301,1272,312,1231,390],[1210,430,1204,455,1170,475],1072,423]
        path(bridge,lg(1170,236,1253,351,0x60261c,0x301421,0x110e1b,0x3e1614))
        wires([1011,278,1173,259,1205,121,1396,177],[1081,355,1168,298,1312,158,1399,213],39,1.12,16)
        wires([1033,366,1172,302,1334,194,1397,211],[1120,445,1212,418,1286,248,1391,266],34,0.86,22)
        wires([1159,449,1276,397,1207,255,1427,234],[1184,459,1241,415,1223,304,1394,277],13,1.0)
        wires([1239,212,1217,225,1195,292,1162,404],[1357,162,1263,199,1268,287,1160,396],11,0.80)
        trim([1038,268,[1122,253,1190,157,1333,161]],2.2)
        trim([1185,464,[1242,411,1216,309,1379,285]],2)
        # Near ear, far ear, jowl, nasal bone, muzzle, jaw.
        far=[1374,184,[1402,146,1433,136,1454,125],[1448,157,1428,186,1400,196]]
        path(far,0x371018);trim(far,1.5)
        wires([1374,184,1402,146,1433,136,1454,125],[1396,190,1417,173,1423,157,1454,126],6)
        face=[1354,172,[1390,164,1452,193,1469,223],[1480,238,1478,247,1493,257],
          [1516,276,1558,289,1587,314],[1610,333,1594,353,1580,361],
          [1572,379,1546,378,1523,368],[1509,364,1505,352,1493,350],
          [1455,341,1408,336,1364,319],[1309,293,1305,220,1354,172]]
        path(face,lg(1422,198,1375,327,0x642114,0x150e19,0x6c251c,0x180d13))
        clip(face) do
          wires([1327,180,1424,137,1469,215,1503,266],[1326,208,1421,168,1467,239,1506,276],16)
          wires([1459,224,1473,263,1545,267,1607,322],[1444,260,1481,298,1545,282,1598,343],18,1,9)
          wires([1345,279,1356,250,1406,236,1442,248],[1343,265,1343,297,1410,359,1429,272],22,0.8,11)
          wires([1442,246,1465,290,1510,333,1566,365],[1430,272,1434,316,1514,343,1550,370],17,0.93)
          wires([1440,239,1361,166,1284,268,1369,312],[1421,242,1390,214,1316,241,1369,311],18,0.92)
          wires([1367,309,1442,366,1461,265,1425,239],[1372,313,1471,311,1404,290,1415,232],14)
          wires([1353,315,1423,310,1470,311,1528,363],[1368,329,1413,326,1497,350,1524,364],12,0.91,5)
          wires([1588,315,1603,333,1573,382,1523,367],[1581,309,1586,354,1548,363,1534,370],9)
        end
        trim(face[0...11],2)
        trim([1521,368,[1502,343,1434,348,1362,319]],1.8)
        trim([1524,344,[1540,347,1571,365,1583,355]],1.3)
        path([1520,345,[1549,346,1563,361,1583,355]],0x31121d,2.3)
        nostril=[1548,322,[1551,303,1581,311,1578,329],[1568,341,1553,340,1548,322]]
        path(nostril,0x100c15);trim(nostril,1.6)
        wires([1467,250,1491,282,1562,315,1572,309],[1469,258,1491,297,1546,308,1562,318],7,0.79,3)
        trim([1423,228,[1432,220,1451,216,1460,231]],1.6)
        oval(1443,238,18,11,0x1b0e11,1,0.19)
        path([1427,235,[1436,227,1451,228,1456,241],[1445,248,1436,243,1427,235]],0xffbe6b,2.4)
        dot(1445,236,4,0xfffada);dot(1441,234,2,0xfffab2)
        halo(1445,236,15,0xffc744,0.48)
        ear=[1347,192,[1344,167,1322,144,1326,113],[1369,134,1385,161,1380,188]]
        path(ear,0x32141e)
        trim(ear,2)
        wires([1346,190,1349,170,1325,148,1326,113],[1376,179,1375,171,1348,128,1326,113],11)
        wires([1375,182,1416,148,1451,162,1496,207],[1396,182,1435,189,1466,211,1493,225],17,1,12)
        trim([1392,178,[1431,157,1468,193,1495,211]],1.1)
      end
    end
  end
  def tail
    x,y=body(636,314)
    178.times do |i|
      f=i/177.0; z=f-0.49
      length=336+151*rnd+35*@surge
      wind=TAU*(0.44*f+@laps*0.69)
      w=rnd; offset=rnd*22
      p=(0..9).map do |k|
        q=k/9.0
        xx=x-q*length+15*sin(q*9+wind)*q
        yy=y+z*33+18*q+z*q*190+127*q*q+sin(q*8+wind+0.6*w)*(q*56+8)+sin(q*14+wind*2.3)*q*15+q*offset-16*q
        [xx,yy]
      end
      surge=bell((@t-3.39-z*0.23)/0.21)
      v=rnd
      spline(p, palette(COPPER,0.06+v*v*0.87+0.33*surge),0.65+1.9*rnd**3,(0.35+0.56*rnd)*(0.72+0.28*surge))
      if i%5==0
        tip=p[-1]
        dot(*tip,rnd*2,0xffb94f,0.7)
        pos=sat((@t-3.16-0.08*z)/0.42)*8.99
        u=vec(p[pos.floor],p[pos.ceil],mod(pos))
        dot(*u,2.9*surge,0xfff4bf,surge)
        halo(*u,46,0xff933c,surge*0.16)
      end
    end
  end
  def mane
    148.times do |i|
      f=i/147.0
      x,y=body(1090+289*f,258-110*sin(f*1.42))
      angle=-@angle*0.72+0.027*sin(@phase*TAU+0.9)-0.016*@surge
      y+=angle*f*286+14
      len=(198+rnd*202)*(1.05-0.25*f)
      wave=@laps*TAU*0.8+f*3.0
      amp=24+rnd*37
      path=(0..7).map do |k|
        q=k/7.0
        [x-len*q,y+q*43-amp*sin(q*2.5)+q*37*sin(wave-8*q)+15*q*sin(11*q+wave*1.6)+q*28*(rnd-0.5)]
      end
      burst=bell((@t-3.04+0.14*f)/0.18)
      spline(path,palette(COPPER,0.16+rnd**2*0.79+burst*0.31),0.65+1.65*rnd**2,0.44+rnd*0.47)
      if i%4==3
        pos=sat((@t-2.80-0.12*(1-f))/0.39)*6.99
        u=vec(path[pos.floor],path[pos.ceil],mod(pos))
        dot(*u,2.6*burst,0xfff0c6,burst)
        halo(*u,40,0xff9b3d,burst*0.29)
      end
    end
  end
  # Contact interval is linear in world travel. The return stroke is a
  # periodic Hermite spline, with the same end derivatives as the ground.
  def leg_pose(front,near)
    p=mod(@laps-(front ? 0.316 : 0)-(near ? 0.122 : 0))
    span=travel(@laps-p+0.219)-travel(@laps-p)
    e=near ? 1 : -1
    leap=@surge
    base=front ? 1320+75*e+23*leap : 878+69*e+18*leap
    ex=base-span
    stem=front ? [
      [0,base,822,0,1137+e*29,496],
      [0.110,base-0.5*span,822,0,1099+e*33,496],
      [0.219,ex,822,0.05,1037+e*20,493],
      [0.315,932+e*42,718,0.91,1028,477],
      [0.464,940+e*26,608,1.43,1054,461],
      [0.604,1065+e*24,589,1.42,1094,475],
      [0.72,1232+e*45,614,0.75,1160,476],
      [0.844,1417+e*66+leap*36,666,-0.22,1186+e*35,478],
      [0.933,base+76,758,-0.27,1175+e*33,483],
      [1,base,822,0,1137+e*29,496],
      [1.110,base-span*0.5,822,0,1099+e*33,496]
    ] : [
      [0,base,822,0,821+e*30,487],
      [0.11,base-span*0.5,822,0,790+e*22,499],
      [0.219,ex,822,0.125,731+e*27,510],
      [0.32,407+e*57-leap*31,750,0.96,681+e*26,494],
      [0.426,362+e*45-leap*40,653,1.42,660+e*24,473],
      [0.548,451+e*33-leap*25,605,1.45,706+e*14,459],
      [0.685,651+e*25,626,1.12,774+e*14,467],
      [0.804,818+e*38,667,0.4,834+e*18,465],
      [0.927,base+42,755,-0.12,847+e*28,478],
      [1,base,822,0,821+e*30,487],
      [1.110,base-span*0.5,822,0,790+e*22,499]
    ]
    j=stem.index{|pt|pt[0]>p}
    a,b,c,d=stem[j==1 ? -3 : j-2],stem[j-1],stem[j],stem[j+1]
    z=(p-b[0])/(c[0]-b[0])
    x,y,rot,ox,oy=(1..5).map do |k|
      delta1=(c[k]-a[k])/(c[0]-a[0]+(j==1 ? 1 : 0))
      delta2=(d[k]-b[k])/(d[0]-b[0])
      if k==1
        delta1=-@span if b[0]==0.219
        delta2=-@span if c[0]==1
      end
      if k==2
        delta1=-235 if b[0]==0.219
        delta2=796 if c[0]==1
      end
      mix(b[k],c[k],z*z*(3-2*z))+(c[0]-b[0])*z*(1-z)*((1-z)*delta1-z*delta2)
    end
    if p<0.219
      x=base-@travel+travel(@laps-p)
      y=ROAD
      rot=0
    end
    fet=[x-17*cos(rot)+54*sin(rot),y-54*cos(rot)-17*sin(rot)]
    pivot=body(ox,oy)
    bend=vec(pivot,fet,front ? 0.54 : 0.51)
    reach=dist(pivot,fet)
    axis=atan2(fet[1]-pivot[1],fet[0]-pivot[0])
    force=front ? 0.15+0.85*bell((p-0.577)/0.204) : -0.78
    d=(front ? 143 : 155)
    off=sqrt([d*d-0.25*reach*reach,36].max)*force
    bend=at(bend,off*sin(axis),-off*cos(axis))
    [x,y,rot,fet,bend,pivot]
  end
  def tendon(a,b,wa,wb,near,bulge=1.0)
    d=atan2(b[1]-a[1],b[0]-a[0])
    ax=sin(d);ay=-cos(d)
    p=vec(a,b,0.38);q=vec(a,b,0.74)
    curves=[-1,1].map do |s|
      w=wa*s*bulge
      v=wb*s
      [*at(a,ax*wa*s,ay*wa*s),*at(p,ax*w,ay*w),*at(q,ax*v*0.83,ay*v*0.83),*at(b,ax*v,ay*v)]
    end
    l,r=curves
    path([*l[0,2],l[2..-1],*r[6,2],[r[4],r[5],r[2],r[3],r[0],r[1]]],near ? 0x36161b : 0x190e18)
    dot(*b,wb,near ? 0x3e1813 : 0x1e0c13)
    wires(l,r,8+(wa/4).to_i,near ? 1 : 0.56,wa*0.39,near ? COPPER : [0x8e3027,0xed6026,0xfdaa41])
    [l,r].each do |s|
      bez(*s,near ? 0xffb446 : 0xef6f32,near ? 2.25 : 1.6)
      bez(*s,near ? 0xffecb2 : 0xffb25a,0.8,0.91)
    end
    oval(*b,wb*0.91,wb*0.98,0xff972d,near ? 0.12 : 0.08,d,1.3)
  end
  def legs(near)
    [false,true].each do |front|
      x,y,rot,fet,bend,pivot=leg_pose(front,near)
      tendon(bend,fet,front ? 15 : 17,13,near,0.69)
      tendon(pivot,bend,front ? 29 : 33,front ? 16 : 18,near,1.26)
      upper=body(front ? 1126 : 718,front ? 364 : 353)
      tendon(upper,pivot,front ? 53 : 76,front ? 35 : 44,near,1.34)
      if near
        u,v=upper;m,n=pivot
        h=front ? 1 : -1
        shape=[u-h*56,v-49,[u+42*h,v-135,u+125*h,v+7,m+39*h,n],
         [m+9*h,n+42,m-41*h,n+16,m-43*h,n-6],[u-22*h,v+43,u-h*106,v+14,u-h*56,v-49]]
        path(shape,rg(u,v+9,145,0x351219,0x130f1a,0x742217))
        wires([u-57*h,v-44,u+44*h,v-130,u+123*h,v+9,m+39*h,n],
          [u-37*h,v-50,u+6*h,v-42,u+41*h,v+58,m+21*h,n+14],27,1.05,16)
        wires([u-64*h,v-28,u-71*h,v+56,m-34*h,n-27,m-24*h,n+10],
          [u-15*h,v-44,u+4*h,v+44,u+52*h,v+72,m+22*h,n+21],25,0.93,20)
        wires([u-64*h,v-39,u-124*h,v+56,m-48*h,n-23,m-39*h,n+7],
          [u-59*h,v-48,u-72*h,v+38,m-52*h,n-52,m-23*h,n+11],11,0.92,17)
        trim(shape[0,3],1.9)
        trim([u-57*h,v-40,[u-111*h,v+17,m-60*h,n-48,m-40*h,n+6]],1.3,0.7)
        # Continue the luminous tendons around the outside of each joint.
        qx,qy=bend
        wires([u+h*53,v+3,m+96*h,n+37,qx-13,qy-61,qx-11,qy+4],
              [u+h*29,v-31,m+17*h,n-43,qx+9,qy-42,qx+10,qy-3],9,0.82,11)
        wires([u-h*49,v+19,m-55*h,n-8,qx+51*h,qy-69,qx+8,qy],
              [u-h*71,v-15,m-29*h,n+18,qx+5*h,qy-62,qx-4,qy],6,0.78,12)
        unless front
          a,b=body(659,279)
          wires([a,b,a+37,b-34,u+69,v-86,m+33,n-25],
                [a-38,b+44,a+74,b-35,u+77,v-48,m+11,n-4],9,0.69,12)
        end
      end
      [ [pivot,bend,fet,12],[bend,fet,[x,y-18],9] ].each do |a,b,c,r|
        10.times do |i|
          u=vec(a,b,0.54);v=vec(c,b,0.57)
          q=(i-4.5)*r*0.21
          bez(u[0]+q,u[1],b[0]+q*1.3,b[1],b[0]+q,b[1],v[0]+q,v[1],
             i%3==0 ? 0xffcf86 : 0xf9702d,0.69+0.19*(i%3),near ? 0.78 : 0.37)
        end
      end
      local(x,y,rot) do
        tendon([-17,-54],[-3,-26],12,14,near)
        hoof=[-19,-32,6,-31,[16,-29,27,-11,32,-5],[29,-1,6,0,-25,-3],-19,-32]
        path(hoof,lg(-13,-30,8,0,0xa4401d,0x40131c,0x160c12))
        trim(hoof,1.9,near ? 1 : 0.78)
        wires([-20,-28,-16,-17,-21,-9,-24,-4],[8,-29,13,-22,18,-20,29,-5],7,near ? 0.96 : 0.47,4)
      end
    end
  end
  def embers
    [0,0.122,0.316,0.438].each_with_index do |offset,j|
      p=mod(@laps-offset)
      x=(j>1 ? 1320+75*(j.odd? ? 1 : -1)+23*@surge : 878+69*(j.odd? ? 1 : -1)+18*@surge)-@travel+travel(@laps-p)
      time=0.48*p
      r=Random.new(100+j*21+(@laps-offset).floor*8)
      halo(x,ROAD,90,0xff873b,0.89*exp(-time*18))
      oval(x-12,ROAD,110,3.3,0xffbd52,0.82*exp(-time*14))
      92.times do |i|
        life=0.12+r.rand*0.32
        vx=-900+r.rand*1190
        vy=r.rand*1130+50
        z=1-time/life
        dx=vx*time
        h=vy*time-1840*time*time
        px=x+dx+r.rand*33
        py=ROAD-h+r.rand*6
        c=r.rand<0.37 ? 0xfff4bf : 0xff8f23
        rr=0.57+r.rand*1.91
        next if h<0 || z<0
        line(px,py,px+6-vx*0.013,py+0.012*(vy-3680*time),c,rr*z,z)
        halo(px,py,rr*4,c,z*0.46)
      end
    end
  end
end
