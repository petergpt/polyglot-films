# frozen_string_literal: true
# Painted underglaze. The cracked platter is seen on a woven indigo mat.
class Atelier
  BLUE='0c3872'
  GLASS='fcf3de'
  GOLD='d49835'
  def crockery_rim
    disk(0,0,680,radial(-121,-71,782,'fbf4df','d9e3da','9ba8a0'),BLUE,3)
    disk(0,0,670,'f2edd8',GOLD,8)
    disk(0,0,653,'0a3166','84a0bf',4)
    64.times do |j|
      a=TAU*j/64
      at(0,0,a) do
        shape(mix('2b5581','122c5e',0.58+0.41*cos(j*7.26)),GLASS,3) do
          m(-31,-652);l(31,-652)
          c(30,-624,19,-590,0,-563);c(-19,-590,-30,-624,-31,-652)
        end
        shape(GLASS) do
          m(0,-642);c(-28,-617,-11,-608,0,-580);c(11,-608,28,-617,0,-642)
        end
        curve(BLUE,2.8,0,-594,-7,-624,5,-626,1,-615)
        disk(0,-620,5.7,GOLD)
        [1,-1].each do |s|
          curve(GLASS,2.7,s*12,-633,s*30,-645,s*26,-607,s*15,-614)
          disk(s*14,-615,2.6,GLASS)
        end
      end
    end
    [568,557,549,517,501].each_with_index{|r,j|disk(0,0,r,GLASS,BLUE,j.even? ? 4 : 2)}
    120.times do |j|
      at(0,0,TAU*j/120) do
        line(BLUE,3.2) do
          m(-14,-521);l(-14,-544);l(8,-544);l(8,-526);l(-5,-526);l(-5,-538);l(1,-538)
          m(14,-544);l(14,-520);l(-14,-520)
        end
      end
    end
  end

  def ink_mountain(cx,base,breadth,height,weight,seed)
    rng=Random.new(seed)
    outline=lambda do |q|
      x=cx+q*breadth
      noise=0.062*sin(17*q+seed)+0.027*sin(43*q)+0.019*sin(91*q)
      y=base-height*((1-q.abs)**0.53+noise)
      [x,y]
    end
    line_pts=samples(98){|v| outline.call(v*2-1)}
    dark=mix('c4d1c8','093877',weight)
    col=linear(cx,base-height,cx,base,dark,mix(dark,GLASS,0.68),GLASS)
    polygon([[cx-breadth,base+46]]+line_pts+[[cx+breadth,base+46]],col)
    path(line_pts,dark,3.3)
    72.times do |j|
      q=-0.97+1.92*j/72
      x,y=outline.call(q)
      plane=(1-q.abs)**0.53
      c0=mix(dark,'0d3470',0.49)
      ay=[plane*height*(0.15+rng.rand*0.75),30].max
      vx=14+31*rng.rand
      curve(alpha(c0,0.29+0.32*rng.rand),1+rng.rand*3.2,x,y,x+vx,y+11,x-vx*0.31,y+0.81*ay,x+vx*0.72,y+ay)
      3.times do
        oval(x+rng.rand*11,y+rng.rand*13,1+rng.rand*2,0.8+rng.rand*4,alpha(dark,0.72))
      end
    end
  end

  def cypress(x,y,r,seed)
    rng=Random.new(seed)
    at(x,y,0,r) do
      shape(BLUE) do
        m(-12,4);c(17,-45,-32,-96,31,-179)
        c(-11,-104,18,-37,10,0)
      end
      11.times do |j|
        s=(j.even? ? 1 : -1)
        y=-41-13*j
        x=13*sin(j)+18
        length=(38+43*rng.rand)*(1-0.052*j)
        tip=x+s*length
        curve(BLUE,3.8,0,y+6,tip*0.35,y-14,tip*0.52,y+4,tip,y-24)
        19.times do
          q=rng.rand*2-1
          xx=tip+q*39
          yy=y-31+(q**2)*9+rng.rand*10
          oval(xx,yy,6+rng.rand*9,3+rng.rand*5,alpha(BLUE,0.8))
          segment(xx-4,yy-3,xx+4,yy-4,'7094a1',1)
        end
      end
    end
  end
  def pavilion(x,y,k)
    at(x,y,0,k) do
      3.times do |j|
        at(0,-47*j,0,1-j*0.17,1) do
          box(-37,-45,74,45,GLASS,BLUE,4)
          5.times{|i|box(-33+14*i,-39,6,36,BLUE)}
          shape(BLUE) do
            m(-76,-62);c(-41,-42,-9,-69,0,-91);c(21,-63,41,-47,76,-62)
            c(41,-36,-44,-32,-76,-62)
          end
          curve(GLASS,2.1,-65,-55,-36,-41,33,-41,65,-55)
        end
      end
      segment(0,-142,0,-209,BLUE,5)
      disk(0,-208,7.5,BLUE)
    end
  end

  def porcelain_land
    rng=Random.new(4801)
    save do
      crockery_rim
      circle(0,0,499)
      clip
      paint(linear(0,-476,0,170,'aac6ce','e3e9e1','fff8e9','e4e1d3'))
      disk(115,-264,111,'fcf3d8',alpha(GOLD,0.85),3)
      disk(115,-264,120,nil,alpha(GOLD,0.5),2)
      31.times do |i|
        xx=rng.rand*1080-540
        yy=-rng.rand*400-63
        len=rng.rand*179+32
        curve(alpha('fbf2dc',0.48),rng.rand*8+1,xx,yy,xx+len*0.37,yy-14,xx+len*0.61,yy+8,xx+len,yy)
      end
      [[-65,19,238,205,0.15],[-226,-35,190,325,0.28],[213,36,193,232,0.27],
       [331,7,156,281,0.48],[32,45,166,180,0.32],[-185,42,161,219,0.62],
       [405,65,168,266,0.86],[-420,122,313,333,0.9]].each_with_index{|v,i|ink_mountain(*v,623+i)}
      box(-526,-106,1052,138,linear(0,-106,0,32,alpha('f6f2d9',0),'f6f2d9'))
      box(-527,32,1054,515,linear(0,23,0,508,'f6f2d9','c5dee2','6695a6'))
      260.times do |i|
        x,y=rng.rand*1030-510,42+rng.rand*438
        w=19+rng.rand*73
        oval(x,y,w,rng.rand*1.8+0.4,alpha(i.even? ? BLUE : GLASS,rng.rand*0.48+0.1))
      end
      ink_mountain(-424,128,212,203,1,32)
      ink_mountain(431,101,165,138,1,38)
      shape(BLUE) do
        m(-540,152);l(-521,-14);l(-395,-64);l(-295,-41);l(-256,10);l(-235,19);l(-231,37);l(-186,88);l(-165,85);l(-162,105);l(-125,117);l(-119,133);l(-341,151)
      end
      17.times do |j|
        x=-481+j*18
        y=-34+(j**1.85)*0.79+rng.rand*33
        shape(mix(BLUE,'abc5c7',0.12+rng.rand*0.36),BLUE,1.8) do
          m(x-34,142);l(x-27,y+4);l(x-12,y-12);l(x+17,y-3);l(x+15,139)
        end
        5.times do |k|
          xx=x-27+k*7
          curve(alpha('f9f5e6',0.35),1.5,xx,y+8,xx-16,y+28,xx+7,126,xx-8,142)
        end
      end
      cypress(-369,-21,1.22,44)
      cypress(-289,32,0.67,38)
      cypress(-206,76,0.59,83)
      pavilion(-312,-28,0.85)
      pavilion(358,4,0.61)
      cypress(414,12,1.1,32)
      cypress(286,62,0.64,758)
      # Painted wave crests interleaved at half-period intervals.
      4.times do |j|
        12.times do |i|
          x=-528+96*i+48*(j%2)
          y=395+40*j+14*cos(i*0.73)
          disk(x,y,54,linear(x,y-54,x,y+54,'bed0cb','547993'),BLUE,1.8)
          [46,39,32,25,18,11].each{|r|disk(x,y,r,nil,BLUE,2.2)}
          disk(x,y,5,GLASS)
        end
      end
      128.times do |j|
        x=-470+rng.rand*316
        oval(x,105+(x+300)*0.22+rng.rand*30,1+rng.rand*14,1+rng.rand*3,j%3==0 ? BLUE : GLASS)
      end
    end
  end

  def junks(x,y,k,t)
    at(x,y,0.04*sin(16*t),k) do
      [ [-29,211,83], [38,148,52] ].each do |(u,h,w)|
        segment(u,0,u,-h-9,BLUE,4)
        at(u,-h) do
          # Cloth cambers in the wind between the spars.
          bulge=9*sin(13*t+0.42*u)
          shape(linear(-w,-10,w,130,'516c89','163e7b','041e4b'),BLUE,3) do
            m(5,-4);c(w*0.53+bulge,44,w*0.64+bulge,95,w*0.47,h-62)
            c(12,h-45,-w,h-19,-w+17,h-41);l(-w*0.68,26)
          end
          7.times do |j|
            f=j/6.0
            y0=24+f*(h-63)
            curve(GLASS,2,-w*0.66-8*f,y0,-w*0.55,y0-2,9,y0-8,17+14*f+bulge*0.4,y0-27)
          end
          shape(GOLD) do
            m(0,-5);c(-15,-15,-34,7,-66,-6)
            c(-32,-8,-19,-26,0,-18)
          end
        end
      end
      shape(BLUE) do
        m(-110,-39);c(-58,-14,79,-22,107,-49);l(70,0);l(-79,0)
      end
      curve(GLASS,3,-91,-25,-35,-9,46,-10,89,-29)
      11.times{|j|disk(-63+j*12,-7,2.5,GLASS)}
      5.times do |j|
        curve(alpha(BLUE,0.59),2.6,-108-j*16,4+j*6,-20,2+j*4,13,2+j*5,92-j*6,j*6+2)
      end
    end
  end

  def fracture(start,stop,seed)
    # Midpoint subdivision makes small faults independent of the long crack.
    pts=[start,stop]
    rng=Random.new(seed)
    6.times do
      next_pts=[pts.first]
      pts.each_cons(2) do |a,b|
        mid=point(a,b,0.34+0.32*rng.rand)
        k=(rng.rand-0.5)*0.59
        next_pts<<[mid[0]+(a[1]-b[1])*k,mid[1]+(b[0]-a[0])*k]<<b
      end
      pts=next_pts
    end
    pts
  end
  def gild_crack(pts,f,w)
    w*=0.8
    path(pts,'493829',w*0.45)
    path(pts,alpha('111929',0.54),w*0.21)
    return if f<=0
    n=pts.length-1
    u=clamp(f)*n
    j=u.floor
    out=pts[0..j]
    out<<point(pts[j],pts[j+1],u-j) if j<n
    path(out,'7a3b15',w*1.25)
    path(out,linear(-450,-8,457,32,'bd6c28','ffcb4e','ad6610','ffd455','f9ca4a'),w)
    path(out.map{|x,y|[x-0.95,y-1.6]},'fff2a0',w*0.22)
    if f<1.0
      x,y=out.last
      blend(:screen) do
        soften(x,y,81,'ffc338',0.82)
        9.times{|j|disk(x+8*cos(j*43.2+f*23),y+15*sin(j*8.13+f*21),1.31+sin(j), 'fff3b1')}
        glint(x,y,45,'fff9c9',0.94,-0.24)
      end
    end
  end
  def crackwork(t)
    once(:faults) do
      a=fracture([-692,-138],[-128,-26],8211)
      b=fracture(a.last,[189,244],591)
      c=fracture(b.last,[713,119],648)
      d=fracture(a.last,[-247,-700],242)
      e=fracture(b.last,[61,702],913)
      f=fracture(d[28],[111,-735],831)
      g=fracture(c[42],[725,-415],31)
      h=fracture(a[32],[-564,558],287)
      @faults=[[a,0.01,0.34,9],[b,0.34,0.61,8],[c,0.61,0.95,8],[d,0.34,0.72,7],
               [e,0.61,0.98,5.3],[f,0.52,0.76,3.6],[g,0.84,1.02,4.5],[h,0.18,0.52,4.8]]
    end
    @faults.each{|pts,a,b,w|gild_crack(pts,(t-a)/(b-a),w)}
  end

  def fern(x,y,a,size)
    at(x,y,a,size) do
      curve('5b4731',6,0,0,104,-27,67,-236,279,-386)
      13.times do |j|
        v=j/13.0
        x0,y0=bez([0,0],[104,-27],[67,-236],[279,-386],v)
        [-1,1].each do |s|
          at(x0,y0,0.54+s*(0.98+0.29*sin(j)),0.78+0.29*cos(j)) do
            shape(linear(-24,0,17,-19,'85441e','cf8030','fea334'),'784d23',1.5) do
              m(0,0);c(-49,-36,-24,-87,8,-115);c(23,-82,25,-24,0,0)
            end
            curve('ffe79a',1.3,0,0,-9,-51,-3,-80,8,-115)
          end
        end
      end
    end
  end

  def scene(t,_cycle)
    once(:kiln) do
      noise(0,36,5,0.54,950)
      noise(1,1.8,2,0.37,900)
      layer(3) do
        paint(radial(772,383,958,'905244','523834','30202a','181426'))
        190.times do |j|
          i=j*11.1
          segment(-31,i-336,1670,i,alpha('e0b88a',0.073),3.3)
        end
        oval(826,491,704,552,'120e18')
      end
      layer(4) do
        fern(-45,707,-0.31,1.31)
        fern(1694,1038,-0.92,1.55)
      end
      blur(4,5,11,2)
      blur(3,6,18,2)
    end
    cx=788+38*cos(PI*t)
    cy=432+22*sin(PI*t)
    k=0.969+0.139*smooth(0,1,t)
    layer(0) do
      paste(6)
      mask(5,alpha('01061a',0.82),15,14)
      paste(4)
      at(cx,cy,-0.09+0.045*t,k) do
        oval(11,19,692,536,linear(-611,300,453,339,'99938a','e1d8c8','6c6358','faead5','8b827f'),GOLD,3)
        scale(1.01,0.78)
        porcelain_land
        save do
          circle(0,0,497)
          clip
          junks(159-162*t,67+3*cos(21*t),0.39,t)
          junks(-192+385*t,242+8*sin(18*t),1.18,t)
          72.times do |j|
            xx=-454+(j*83.1)%908
            yy=84+(j*49.29)%421
            len=33+14*sin(j+13*t)
            curve(alpha(j.even? ? BLUE : 'fffbed',0.57),2.4,xx-len,yy,xx+1,yy+10*cos(8*t+j),xx-3,yy-8*sin(j),xx+len,yy)
          end
          6.times do |j|
            x=349-j*49-463*t
            y=-119-j*11+53*sin(3*t+j*0.57)
            flap=22*sin(j+TAU*5*t)
            at(x,y,-0.1,0.91-j*0.069) do
              shape(BLUE) do
                m(0,0);c(11,-14,18,flap-8,35,flap-4)
                c(21,flap,18,-5,0,7);c(-8,-6,-19,flap-1,-31,flap+1)
                c(-17,flap-7,-13,-14,0,0)
              end
            end
          end
        end
        circle(0,0,675)
        clip
        crackwork(t)
        paint(radial(0,0,679,{0=>alpha('e5eff7',0.02),0.61=>alpha('bad7de',0.07),0.767=>alpha('103d64',0.24),0.87=>alpha('0b2f53',0.45),0.95=>alpha('adbfbc',0.05),1=>alpha('e9e4ca',0.14)}))
        blend(:screen) do
          arc(0,0,660,PI*1.012,PI*1.72);stroke(alpha('fff9e4',0.28),13)
          arc(0,0,662,PI*1.073,PI*1.41);stroke(alpha('fffdf1',0.73),4)
        end
      end
    end
    shader(1) do |s|
      x,y=s.xy
      u=(x-cx)/(k*681.0)
      v=(y-cy)/(k*533.0)
      r=(u.sq+v.sq).sqrt
      mask=r.smoothstep(1.01,0.98)
      n=s.map(0)-0.5
      grit=s.map(1)-0.5
      mid=1-(r-0.854).abs*7
      shine=(1-((u*0.53-v*0.77-0.609+t*0.45+0.63*mid.smooth)+n*0.041).abs*4.3).sat
      lacquer=(0.27*shine**3+0.26*(mid.smooth*(v-0.06).sat).sq)*mask
      a=0.95+mask*0.025+n*0.092+grit*0.042
      cloth=((x*2.43-y*0.21).cos*(y*2.11+x*0.12).sin)*0.044*(1-mask)
      s.rgb(0,x+n*2.1+grit*0.71,y-n*1.6).map.with_index{|c,i|c*a+(lacquer+cloth+0.037*s.grain)*[1,0.98,0.91][i]}
    end
    1
  end
end
