# frozen_string_literal: true
# A lithograph in vermilion, verdigris and leaf gold.
class Atelier
  CUT='30192b'
  GO='dba74e'
  BROWN='832b1e'
  LIGHT='fff3be'
  TEAL='195550'
  def reserve
    noise(0,66,5,0.55,777)
    noise(1,4.9,3,0.6,550)
    layer(3) do
      paint(linear(0,0,1240,920,'082f43','257074','75a788','174b56'))
      rng=Random.new(741)
      230.times do |i|
        x,y=rng.rand*1600,rng.rand*900
        d=rng.rand*7
        disk(x,y,d,nil,alpha('d6c072',0.31),1.6)
        star(x,y,d*0.89,0.51,4,alpha('f2cb76',0.57)) if i%3==0
      end
      at(673,371) do
        disk(0,0,432,'813a28',GO,5)
        disk(0,0,425,'213e47',CUT,4)
        disk(0,0,371,'b88441',LIGHT,3)
        disk(0,0,359,radial(-137,-146,550,'fcdf88','d4964b','7f3324'),CUT,3)
        68.times do |i|
          at(0,0,TAU*i/68.0) do
            shape(i.even? ? 'a66739' : '709865',GO,2) do
              m(0,-376);c(-6,-386,-31,-381,0,-419)
              c(27,-391,13,-387,0,-376)
            end
            disk(0,-395,5,'fadd8f',CUT,1.5)
            segment(0,-354,0,-274,alpha(LIGHT,0.63),1.3)
          end
        end
        7.times{|j|disk(0,0,314-j*8,nil,alpha('763124',0.35),1.3)}
      end
    end
  end
  def lock(t,a,b,c0,d,width,seed,shade)
    rng=Random.new(seed)
    points=samples(58) do |u|
      x,y=bez(a,b,c0,d,u)
      k=u*u*(3-2*u)
      [x+k*(23*sin(t*6+seed*0.1)+21*cos(15*u+9*t)),y+k*(47*sin(9*u+t*7.2+seed*0.4)+21*cos(17*u-t*6.6))]
    end
    strand=lambda do |q|
      points.map.with_index do |(x,y),j|
        m=points[[j-1,0].max]
        n=points[[j+1,points.size-1].min]
        u=j.to_f/(points.size-1)
        r=q*width*(0.91+0.12*sin(u*13))*(1-0.42*u)*[1.0,sqrt(u*6.7)].min
        angle=atan2(n[1]-m[1],n[0]-m[0])
        [x-sin(angle)*r,y+cos(angle)*r]
      end
    end
    color=linear(*a,*d,'41142a',shade,'b54a27','5c1c25',shade)
    polygon(strand.call(1)+strand.call(-1).reverse,color,CUT,6)
    [-0.88,-0.71,-0.58,-0.47,-0.19,-0.04,0.29,0.61,0.8].each_with_index do |q,i|
      c=[GO,'f1a149','d87135','652134','622325',GO][i%6]
      path(strand.call(q),alpha(c,0.67+0.27*rng.rand),i%5==0 ? 3.2 : 1.7)
    end
  end
  def spiral(x,y,k,a,s,tone)
    at(x,y,a,k*s,k) do
      pts=samples(100){|u|coords(0,0,111*(1-u)+8,TAU*u*1.42)}
      inlet=samples(43){|u|bez([283,-64],[229,-45],[157,-118],pts.first,u)}
      pts=inlet+pts
      path(pts,CUT,39)
      path(pts,tone,31)
      path(pts,GO,3)
      disk(*pts.last,17,'e0aa4a',CUT,3)
      disk(*pts.last,8,'da621e')
    end
  end
  def flame_hair(t)
    shape(linear(474,0,1327,798,'4e1726','ad391d','4c1424'),CUT,7) do
      m(567,195)
      c(644,-51,962,-37,1111,151)
      c(1252,313,1412,178,1699,241)
      l(1700,1231);l(856,1013)
      c(798,778,670,629,627,442)
    end
    12.times do |i|
      x=690+28*i
      y=138+27*i
      a=[x,y]
      b=[828+28*i,47+35*i+39*sin(i+8*t)]
      c0=[1110+224*sin(i)+94*cos(t*4.6),-232+107*i+79*cos(i+t*6)]
      d=[1888,80+69*i]
      lock(t,a,b,c0,d,64+17*cos(i),42+i,%w[81331d b44325 6e2125 912c1c][i%4])
    end
    [[1138,168,0.68,-1],[1424,476,1.21,1],[1259,698,0.8,-1],[1003,597,0.65,-1],[1571,171,0.76,1]].each_with_index do |(x,y,k,s),j|
      spiral(x+23*sin(j+6*t),y+35*cos(j+5*t),k,0.35*sin(j+7*t),s,j.even? ? 'a03222' : '6b1c27')
    end
  end
  def iris(t,flutter)
    blink=1.0-[0.16,0.615].map{|u|0.99*exp(-((t-u)/0.022)**2)}.max
    open=blink*(0.62+0.38*sin(t*PI))
    xx=566-12*flutter
    yy=352+3*cos(t*5)+16*flutter
    curve(CUT,13,521,307,562,268,641,278,699,328)
    curve(BROWN,8,521,311,561,276,622,284,685,317)
    shape(linear(544,299,593,379,alpha('7e412d',0.37),alpha('7a2e31',0.72))) do
      m(518,358);c(554,262,664,299,701,340)
      c(651,369,573,400,518,358)
    end
    curve('e6a75e',3,535,325,563,302,620,304,673,335)
    upper=[[520,366],[570-13*open,394-92*open],[626-19*open,382-69*open],[660,356]]
    lower=[[660,356],[626,382],[570,394],[520,366]]
    at(0,0) do
      m(*upper.first)
      c(*upper.drop(1).flatten)
      c(*lower.drop(1).flatten)
      z
      fill('f9dfbc',true)
      clip
      disk(xx,yy,31,radial(xx,yy-19,51,'14222e','0a5955','9fb16c'),CUT,3)
      25.times do |i|
        a=TAU*i/25
        segment(*coords(xx,yy,14,a),*coords(xx,yy,26,a),alpha(GO,0.63),1.4)
      end
      disk(xx,yy,16.7,'120d1b')
      disk(xx-7,yy-10,7.4,'fffaca')
      disk(xx+8,yy-14,3.9,'ffffdd')
      paint(linear(546,319,566,377,alpha(CUT,0.47),alpha(CUT,0)))
    end
    curve(CUT,4,*lower.flatten)
    curve('f4be86',3.3,544,386,579,397,625,392,660,366)
    curve('412428',10.4,*upper.flatten)
    curve('271724',6.7,*upper.flatten)
    13.times do |j|
      a,b=bez(*upper,0.42+0.047*j)
      curve(CUT,2.4,a,b,a+7,b-2,a+19,b-6,a+23,b-18*sin(j*0.12)-3)
    end
    4.times{|i|disk(659+11*i,353+7*i,2.3,'905031')}
  end

  def profile(t,touch)
    smile=touch*9
    # A long transition from the brow through the bridge of the nose.
    skin=linear(523,243,843,683,'ffdca1','e5a16a','c87952','8a4239')
    shape(skin,CUT,5.4) do
      m(469,930)
      c(462,846,652,821,633,696)
      c(628,669,613,650,589,642)
      c(528,648,459,667,435,627)
      c(419,602,447,591,445,569)
      c(427,556,422,542,437,527)
      c(434,519,434,504,456,495)
      c(453,487,445,475,423,474)
      c(407,474,386,455,401,437)
      c(447,402,478,369,492,324)
      c(493,218,553,130,667,111)
      c(836,80,1002,190,1007,366)
      c(1011,524,882,517,850,678)
      c(830,754,929,814,1089,946)
      l(476,963)
    end
    shape(linear(572,672,792,840,'743438','b75f40','e59a63')) do
      m(594,640)
      c(710,624,745,540,817,481)
      c(751,574,674,803,535,836)
      c(676,762,643,660,594,640)
    end
    curve(BROWN,2.7,584,643,684,638,779,540,812,478)
    oval(658,453,133,106,radial(658,453,114,alpha('c74739',0.46),alpha('df773b',0)))
    oval(493,427,50,43,radial(479,423,45,alpha('ffe5a5',0.62),alpha('ffe4ba',0)))
    # Fine etched cheek tones and gold beauty marks.
    36.times do |j|
      x=575+4.6*j
      y=562-1.9*j-19*sin(j*0.39)
      segment(x,y,x+32+9*cos(j*6.7),y-39,alpha('703036',0.19),1.25)
    end
    curve('fcd799',4,487,342,468,392,417,428,408,443)
    shape('843035') do
      m(438,467)
      c(459,460,466,437,491,455)
      c(498,475,474,461,438,467)
    end
    curve(BROWN,2.3,485,430,515,440,516,477,476,477)
    curve('ffc98b',3,484,473,508,470,510,450,492,439)
    # Lip corners lift towards the moth.
    shape(linear(430,512,497,557,'a52b30','81242d','6e1a24'),CUT,2.7) do
      m(512,527-smile)
      c(494,529,476,479,449,502)
      c(443,505,414,512,427,523)
      c(443,532,473,535,512,527-smile)
    end
    shape(linear(439,531,469,572,'bf392b','e75f46','8c1f33'),CUT,2.3) do
      m(512,527-smile)
      c(477,534,459,521,428,532)
      c(416,554,459,580,492,547)
      c(500,538,511,533,512,527-smile)
    end
    curve('fcb381',3.6,435,546,438,554,449,557,458,554)
    curve(CUT,3.8,438,527,463,520,479,539,514,526-smile)
    curve('a14838',2.3,502,530-smile,510,523-smile,520,520-smile,524,523-smile)
    iris(t,touch)
    disk(686,423,3.8,CUT)
    9.times do |j|
      star(760-j*12,479+27*sin(j*0.36),9-j*0.42,0.33,4,GO,LIGHT,0.8,0.1*j)
    end
    # Ear and long vitreous pendant.
    at(799,413,0.29) do
      oval(0,0,57,91,'da8c58',CUT,4)
      curve('904132',9,-38,-11,-7,-137,87,-26,10,15)
      curve('ffd498',3,-41,-41,-2,-119,71,-52,28,-18)
      curve('9c4938',4.3,-33,17,-11,-39,30,-11,9,63)
      at(8,68,-0.29+0.114*sin(14*t)) do
        disk(0,0,23,GO,CUT,3)
        disk(0,0,15,TEAL,LIGHT,1.5)
        disk(-4,-6,4.2,LIGHT)
        3.times{|j|oval(0,28+j*19,6,14,nil,GO,4)}
        at(0,116) do
          shape(radial(-11,-12,56,'9fe1b4','176864','123b4d'),GO,5) do
            m(0,-50);c(-54,15,-31,39,0,41);c(39,39,35,5,0,-50)
          end
          glint(-11,0,25,LIGHT,0.7,0.4+t)
        end
      end
    end
  end
  def poppy(x,y,k,a)
    at(x,y,a,k) do
      6.times do |i|
        at(0,0,TAU*i/6) do
          shape(linear(-38,0,55,-63,'711c30','bc2823','eb5426'),CUT,4) do
            m(0,0);c(-84,-37,-90,-118,-36,-106)
            c(-6,-127,5,-98,37,-112)
            c(97,-92,64,-25,0,0)
          end
          (-4..4).each{|j|curve(alpha('ffbf62',0.63),1.3,0,-2,13*j,-18,9*j,-66,j*9,-91+11*sin(j))}
          curve(GO,2.6,-57,-82,-42,-117,-38,-90,31,-101)
        end
      end
      disk(0,0,35,CUT)
      37.times{|j|disk(*coords(0,0,10+22*sin(26*j).abs,j*2.4),2.75,GO)}
      disk(0,0,11,'263f36',GO,2.3)
    end
  end
  def moth(x,y,t,touch)
    at(x,y,0.18*cos(t*13)+0.32*touch,1.02-0.29*touch) do
      [-1,1].each do |s|
        phase=cos(7*TAU*t+s*0.32)
        swing=(1-touch)*phase+touch*(0.3*sin(TAU*2*t))
        at(0,0,0.29*s+0.37*swing,0.92+0.24*s,0.78+0.23*swing) do
          shape(linear(-15,-26,14,-106,'91231f','fd9b28','ffe779'),CUT,3.8) do
            m(0,0);c(-94,17,-119,-26,-67,-41)
            c(-127,-126,-75,-126,-33,-104)
            c(3,-95,17,-37,0,0)
          end
          5.times do |j|
            curve('7e2b27',2.1,-5,-1,-14,-32,-43+j*5,-64,-79+j*16,-89)
          end
          disk(-59,-83,14,CUT,GO,2)
          disk(-57,-84,7,LIGHT)
          7.times{|j|disk(-83+j*8,-18+6*sin(j),3.1,LIGHT)}
        end
      end
      oval(-7,1,31,7,CUT,GO,1.2)
      disk(16,-2,8,CUT)
      [-1,1].each{|s|curve(CUT,1.8,20,-5,32,-23,43+s*7,-17,39+s*10,-31)}
    end
  end
  def scene(t,_cycle)
    once(:page){reserve}
    meet=smooth(0.01,0.56,t)
    release=smooth(0.72,1.05,t)
    touch=smooth(0.46,0.61,t)*smooth(1.04,0.79,t)
    tilt=-0.043+0.086*meet-0.129*release
    layer(0) do
      paste(3)
      flame_hair(t)
      at(690,728,tilt) do
        translate(-690,-728)
        profile(t,touch)
        lock(t,[493,270],[668,4],[831,148],[1028,1018],48,11,'ae3d23')
        lock(t,[495,242],[838,-202],[1062,327],[1090,926],78,44,'c85021')
        lock(t,[661,117],[835,-16],[920,112],[1276,-111],42,9,'d45f27')
        spiral(938,360,0.58,t*1.1,-1,'96341f')
        at(784,185,0.32) do
          (2...18).each do |i|
            oval(-272+28*i,84*((i-10)/10.0)**2,18,36,TEAL,GO,3,0.34*sin(i*3.15))
            disk(-272+28*i,84*((i-10)/10.0)**2,6,'d9c069')
          end
        end
        at(531,202,-0.32) do
          oval(0,0,26,37,TEAL,GO,3.5)
          star(0,0,18,0.42,8,GO,CUT,1.2)
          disk(0,0,5,LIGHT)
        end
        poppy(866,243,1.16,0.32+0.026*sin(7*t))
        poppy(979,249,0.79,-0.14)
        poppy(887,129,0.71,0.14)
      end
      # Shoulder and brocaded collar anchor the portrait.
      shape(linear(445,848,942,724,'145661','133340','1e6666'),CUT,5) do
        m(363,946);c(516,678,638,870,862,657)
        c(928,711,1337,717,1451,926)
      end
      4.times do |i|
        curve(GO,3.2,410,929+i*21,516,693+i*21,641,886+i*19,859,672+i*19)
      end
      14.times do |i|
        u=i/14.0
        x,y=bez([461,913],[542,736],[683,917],[837,738],u)
        star(x,y,18,0.58,8,GO,CUT,2.1,i*0.84)
        disk(x,y,6.3,'d54926',LIGHT,1.6)
      end
      3.times do |j|
        at(54+72*j,939,0.21*j+0.063*sin(12*t+j)) do
          curve(CUT,16,0,11,111,-230,-193,-156,-28,-327)
          curve(GO,8,0,12,111,-230,-193,-156,-28,-327)
          disk(-28,-327,13,GO,CUT,2.7)
          disk(-28,-327,8,"ba3117",LIGHT,1.5)
          4.times do |i|
            at(-20-i*7,-122-i*37,0.87*(i.even? ? 1 : -1)) do
              shape('286052',CUT,4) do
                m(0,0);c(-44,-41,-61,-62,-16,-115);c(34,-74,42,-45,0,0)
              end
              curve(GO,2.3,0,0,-12,-33,-19,-64,-16,-115)
            end
          end
        end
      end
      [[177,798,1.21],[343,870,1.02],[94,631,0.75],[971,858,1.4],[1162,787,1.2],[1299,916,0.95]].each_with_index do |(x,y,k),i|
        poppy(x+11*cos(t*6+i),y,k,i*0.182+0.053*sin(t*7+i))
      end
      # Moth alights at the bridge of the nose before climbing away.
      nest_x=690+(399-690)*cos(tilt)-(448-728)*sin(tilt)
      nest_y=728+(399-690)*sin(tilt)+(448-728)*cos(tilt)
      x=lerp(lerp(147,nest_x-20,meet),148,release)+33*sin(13*t)*(1-touch)
      y=lerp(lerp(338,nest_y,meet),226,release)+64*sin(11*t)*(1-touch)
      soften(x,y-26,117,'f4d16b',0.49)
      moth(x,y,t,touch)
      75.times do |j|
        v=(t+j*0.618)%1
        k=sin(v*PI)
        x1=x-28-v*(137+93*cos(j))+31*sin(8*t+j)
        y1=y+v*(98+87*sin(j*1.83))
        disk(x1,y1,1.1+2.4*k,alpha('fff2af',k))
      end
    end
    shader(6) do |s|
      x,y=s.xy
      n=s.map(0)-0.5
      patina=s.map(1)-0.5
      tint=s.grain*0.046+patina*0.048
      vig=(x-767).sq*0.00000023+(y-417).sq*0.00000039
      s.rgb(0,x+n*1.33,y+0.73*patina).map.with_index{|p,j|p*(1.035+0.094*n-vig)+tint*[1,0.94,0.91][j]}
    end
    6
  end
end
