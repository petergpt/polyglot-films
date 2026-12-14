# frozen_string_literal: true
# Painted blue hour. All city geometry recedes toward the same break in
# the kerb. The hard light of the marquee is drawn again through the water.
class Film
  def compose(t)
    @rng=Random.new(7821)
    layer(1)
    skyline
    umbrellas
    palace
    stalls
    downpour(0)
    layer(2)
    paste(1)
    blur(2.7,2)
    layer(0,false)
    paste(1)
    road
    x,y,s,yaw=auto(t)
    if t<5.55
      layer(3)
      cab(x,y,s,yaw)
      layer(0,false)
      car_reflection(x,y,s)
      paste(3)
    end
    splash
    downpour(1)
    screen(rg(910,492,1220,[0,0x01132d,0],[0.66,0x040e2c,0.02],[1,0x03051d,0.57]))
    @grain=1.68
  end
  def rnd ; @rng.rand ; end

  def skyline
    screen(lg(0,0,0,646,0x19356d,0x4079ab,0xa3cce1))
    55.times do
      x=rnd*1560;y=20+rnd*430
      local(x,y,0.08,1,0.16) do
        halo(0,0,130+310*rnd,0x082959,0.08+rnd*0.11)
      end
    end
    [0x497ca2,0x255584,0x102f54].each_with_index do |col,j|
      x=-90
      while x<1290 do
        w=41+96*rnd
        y=360+j*56+rnd*120-(x<510 ? 190 : 0)
        rect(x,y,w,676-y,col)
        rect(x-3,y-6,w+4,4,col)
        rect(x+13,y-24,19+21*rnd,23,col)
        line(x+w*0.33,y-58,x+w*0.33,y,col,1.6)
        (w/15).floor.times do |k|
          7.times do |h|
            rect(x+k*15+5,y+12+h*24,6,11,rnd<0.22 ? 0xfec386 : 0x18305c,rnd*0.57)
          end
        end
        x+=w
      end
    end
    halo(812,516,482,0x9dc8f3,0.54)
    # Distant domes in the throat of the road.
    [618,1011].each do |x|
      local(x,384,0,x==618 ? 1 : 0.7) do
        rect(-41,58,82,193,0x204776)
        path([-47,59,[-50,31,-22,28,0,2],[17,27,51,31,47,59]],0x204776)
        rect(-53,55,106,5,0x254475)
        line(0,4,0,-27,0x204776,3)
        dot(0,-8,6,0x204776)
        [-31,-12,8,28].each do |u|
          rect(u,87,9,36,0x112e54);oval(u+4.5,86,4.5,8,0x112e54)
        end
      end
    end
    [ [580,617,182,0.65],[372,659,39,1.12],[927,616,322,0.45],[984,621,258,0.55] ].each do |x,y,h,s|
      palm(x,y,h,s)
    end
    rect(0,382,1100,243,lg(0,382,0,625,[0,0x316cac,0],[1,0x83ccf1,0.62]))
    # Overhead cables sag under the weight of the water.
    [[-20,11,1126,65,257],[-18,67,1338,33,286],[-25,214,1190,88,298],[-10,109,1131,299,354]].each do |x,y,u,v,d|
      2.times do |j|
        bez(x,y+j*12,u*0.31,d+j*25,u*0.71,d+j*16,u,v,0x081632,1.8-j*0.5,0.89)
      end
    end
    line(508,592,504,123,0x0b2341,7)
    line(466,148,545,144,0x0e2138,7)
    [475,493,526,543].each do |x|
      rect(x,133,5,21,0x0a172a);rect(x-2,138,9,5,0x0a172a)
    end
    [704,970,579,1090,786].each_with_index do |x,j|
      y=473+j%3*29
      line(x+26,y,x+26,612,0x14223b,3)
      bez(x-4,y,x+9,y-36,x+26,y-36,x+26,y+24,0x16223c,2.2)
      lamp(x,y,4+j%3,0xfab04a,0.92)
    end
    42.times do |i|
      x=504+rnd*550;y=525+rnd*62
      c=i%3==0 ? 0xfc643c : 0xffbb5a
      halo(x,y,10+12*rnd,c,0.51)
      dot(x,y,2+2*rnd,c,0.86)
    end
  end

  def palm(x,y,h,s)
    u=x+38*s;w=@t*2.6
    bez(x,y,x-31*s,y-200*s,x+25*s,h+26,u,h,0x071c39,12*s)
    14.times do |i|
      f=i/13.0
      a=-3.49+3.99*f
      r=s*(137+102*rnd)
      dx=r*cos(a);dy=r*sin(a)*0.66+38*s
      p=[u,h,u+dx*0.41,h+dy*0.62-57*s,u+dx*0.84,h+dy*0.76-74*s,u+dx-6*sin(w+i)*s,h+dy]
      bez(*p,0x0a2242,4*s)
      28.times do |k|
        q=k/28.0
        m,n=cubic(p,q)
        b=(0.6+rnd*0.52)*sin(q*PI)*s
        ax=(dx>0 ? 1 : -1)*b*(23+8*sin(4*q+w))
        l=(37+32*rnd)*b
        path([m,n,[m+ax*0.8,n+4,m+ax,n+l*0.48,m+ax+4*sin(w+q*3),n+l],m+ax*0.45,n+l*0.27],0x0a233b)
      end
    end
  end
  def lamp(x,y,r,c,k)
    dot(x,y,r*1.32,0x682734,0.9)
    halo(x,y,r*8,c,k*0.72)
    halo(x,y,r*3,0xfec25b,k*0.75)
    dot(x,y,r,tint(0x4b2021,0xffe79b,k))
    dot(x,y,r*0.64,0xfff9c0,k)
  end

  def umbrellas
    12.times do |i|
      x=545+rnd*480;y=605+13*rnd
      pedestrian(x,y,0.25+0.21*rnd,i.odd?)
    end
  end
  def pedestrian(x,y,s,umbrella=false)
    v=0.12*sin(0.15*x+@t*3.1)
    gait=sin(0.731*x)*8
    face=x.to_i%7>3 ? -1 : 1
    drape=x.to_i%5<=1
    c=0x0e1427
    l=[0x28536b,0xa15133,0x832737,0x3b3853,0x427a77,0x88576a,0xb67b56][(x*0.78).floor%7]
    r=0.83+0.09*cos(0.2*x)
    local(x,y+5,0,s*face*r,s*(0.89+0.086*sin(x*0.3))) do
      # Feet and the dropped hip stay put as the shoulders tilt with the rain.
      path([-20,-66,19,-66,19,-32,17+gait,-5,6+gait,-5,4,-26,0,-51,-7,-25,-13-gait,-4,-24-gait,-4,-20,-34],c)
      [-18-gait,12+gait].each do |u|
        path([u-6,-8,u+6,-9,u+15,-3,u+14,0,u-6,0],0x090d1d)
      end
      if drape
        path([-18,-97,[2,-87,13,-108,22,-71],27,-11,[-6,-6,-23,-7,-28,-15],-18,-73],
          lg(-30,-75,32,-78,0x11132a,tint(c,l,0.42),0x141125,l))
        line(-23,-18,22,-16,0xd58c58,2.6,0.61)
        line(-7,-70,-16,-14,0x121326,5,0.68)
      end
      tilt=v*0.37+gait*0.014
      local(0,-81,tilt) do
        path([-23,15,[-21,-22,-29,-29,-19,-37],-6,-43,9,-44,21,-36,
          [30,-27,18,-4,22,14],25,32,[-1,29,-18,39,-27,28]],
          lg(-23,-31,27,-22,0x0d1222,tint(c,l,0.31),tint(c,l,0.51),0x171021))
        line(0,-35,4,26,0x150d21,1.3,0.65)
        path([-6,-36,-6,-56,10,-53,11,-39,3,-32],0x45252c)
        oval(2,-55,12,16,0x63312f)
        path([9,-63,18,-52,14,-50,12,-41,5,-39,0,-60],0x7e4534)
        path([-8,-41,[-27,-57,-6,-78,8,-72],[18,-71,22,-61,16,-61],6,-62,1,-54,-4,-54,-4,-45],0x0d0d1f)
        if drape
          oval(-13,-51,8,12,0x101126)
          path([-15,-35,[-18,-17,17,-3,21,17],23,-7,[-5,-20,-10,-37,-11,-40]],tint(l,0x34102d,0.24))
        end
        line(-19,-30,-28,1,tint(l,c,0.78),11)
        line(-28,1,-20,18,tint(l,c,0.7),10)
        line(18,-30,29,-4,tint(c,l,0.38),10)
        line(29,-4,umbrella ? 23 : 13,umbrella ? -19 : 9,tint(c,l,0.51),9)
        line(19,-34,33,-5,0xd7834a,1.7,0.62)
        bez(-20,-35,-15,-39,-8,-42,-5,-46,0xffbd76,1.54,0.54)
        oval(umbrella ? 23 : 12,umbrella ? -19 : 10,4,6,0x6e4739)
      end
      if umbrella
        line(25,-99,16,-179,0x070c1a,3)
        local(13,-159,v*0.26) do
          col=[0x09233e,0xa72122,0x164651,0x952344][x.to_i%4]
          path([-68,9,[-59,-51,52,-51,71,9],[42,1,26,4,13,10],[-2,1,-18,1,-33,10],[-47,3,-53,1,-68,9]],col)
          bez(-68,9,-44,-60,59,-44,71,9,0xf9c584,1.8,0.55)
          bez(-37,8,-31,-24,-17,-28,2,-31,0xffbb78,1.2,0.4)
          line(1,-29,2,-38,0x0e1221,3)
        end
      end
    end
  end

  def palace
    # The vertical fin and radiating fan are the cinema's emblem.
    path([995,621,995,215,1273,-49,2093,-56,2020,824],lg(1129,50,1601,614,0x824349,0xd37856,0x743038,0x32172b))
    [ [1051,179],[1096,141],[1140,89],[1195,35],[1250,-6] ].each do |x,y|
      path([x,y,x+32,y-28,x+32,409,x,421],0x954142)
      line(x,y,x,418,0xffad64,4.5,0.88)
      line(x+11,y-6,x+11,418,0xff8555,2.3,0.84)
      line(x+30,y-24,x+30,418,0x461f37,4)
    end
    rect(1213,0,708,333,lg(1186,0,1921,0,0x9c5144,0x633040,0x2c1b32))
    12.times do |i|
      x=1220+i*60
      rect(x,-7,19,283,0xc9775e)
      line(x,-7,x,283,0xffae76,4.1)
      rect(x+25,-8,29,306,0x2c162b)
      rect(x+28,0,22,264,lg(x,0,x,267,0x502038,0xc64d36,0xffb450))
      12.times{|j|line(x+25,j*24,x+54,j*24,0x2c1429,3.5)}
    end
    [1127,1594,1843].each_with_index do |x,j|
      w=j==1 ? 47 : 21
      rect(x,-12,w*2,313,0x8f302d)
      rect(x+4,-12,w*2-8,313,0xe66239)
      rect(x+9,-12,w*2-18,313,0x5d2232)
      [-1,1].each do |f|
        cx=x+w*(1+f*0.51)
        line(cx,-4,cx,290,0xff7f3b,10,0.34)
        line(cx,-4,cx,290,0xffcb64,2.8)
      end
    end
    # Glowing lobby windows recede to the corner.
    path([990,404,1993,279,1993,799,990,606],lg(0,413,0,755,0x341730,0xd96430,0x752731))
    9.times do |i|
      a=1.0-i/10.8;b=1.0-(i+1)/10.8
      x=985+246*(1/a-1);xx=985+246*(1/b-1)
      y=603+(x-985)*0.181;yy=603+(xx-985)*0.181
      h=161+(x-985)*0.175;hh=161+(xx-985)*0.175
      path([x,y,x,y-h,xx,yy-hh,xx,yy],lg(x,y-h,x,y,0x6a211f,0xffc15b,0xffde92,0xcc4530))
      line(x,y,x,y-h,0x401524,0.18*(xx-x))
      4.times do |j|
        q=(j+1)/4.0;m=mix(x,xx,q);n=mix(y,yy,q);l=mix(h,hh,q)
        line(m,n,m,n-l,0x692029,2+0.018*(xx-x))
      end
      [0.07,0.56,0.67,0.73,0.83].each do |f|
        line(x,y-f*h,xx,yy-f*hh,0x5a1e28,2+f*2)
      end
      if i.odd?
        poster((x+xx)*0.5,(y+yy)*0.5,(xx-x)*0.72,h*0.68)
      end
    end
    3.times do |i|
      y=611+4*i
      path([991,y,1950,779+10*i,1950,795+10*i,991,y+5],i.odd? ? 0x662433 : 0x2e1526)
      line(991,y,1950,779+10*i,0xff9f5d,2.1+i*0.62,0.73)
    end
    [1040,1100,1180,1222,1309,1435,1490,1536,1715,1779,1834].each_with_index do |x,i|
      pedestrian(x,605+(x-983)*0.18,0.45+(x-980)*0.00082,i%3==1)
    end
    [1003,1156,1473,1908].each do |x|
      y=609+(x-986)*0.18
      w=14+(x-986)*0.039
      rect(x-w*0.5,381,w,y-381,lg(x-w*0.5,0,x+w*0.5,0,0x923832,0x391325,0x251328,0xd4894e))
      3.times{|k|rect(x-w*0.67,y-w*1.24-k*9,w*1.34,3,0xeb934a)}
      rect(x-0.65*w,y-16,w*1.3,14,0x38192a)
    end
    marquee
    halo(1576,415,572,0xff6128,0.11)
  end
  def poster(x,y,w,h)
    local(x,y-h*0.55,0,w/100,h/158) do
      rect(-50,-79,100,158,0x58172b)
      rect(-46,-74,92,148,lg(0,-73,0,76,0x112846,0x286679,0xd6482b))
      dot(1,-16,43,0xffae4b)
      dot(2,-12,34,0xf96738)
      path([-42,41,[15,-2,-37,-11,-4,-40],[11,-49,15,-30,15,-23],
           24,-12,15,-9,12,2,2,5,5,14,44,44,45,71,-39,71],0x281630)
      path([-38,47,[11,63,-21,19,14,21],44,49,43,69,-38,69],0xd8372a)
      rect(-47,-76,94,152,0xf8bc5a,0.9,2)
    end
  end

  def marquee
    # Broad curved projection, recessed underside and four light chasers.
    canopy=[932,376,[932,338,959,311,1026,295],1960,107,1970,407,1015,462,[958,458,932,440,932,376]]
    path([930,396,1923,300,1929,489,1022,493,[982,471,926,447,930,396]],
      lg(0,370,0,492,0x201327,0x53182b,0xf49035))
    7.times do |j|
      line(966,430+j*7,1926,369+j*18,0xffc56d,1.8+j*0.31,0.48)
      22.times do |k|
        z=k/21.0
        if j%2==0
          x=988+z*962
          y=mix(433+j*7,369+j*18,z)
          lamp(x,y,2+4*z,0xff9a30,0.86)
        end
      end
    end
    path(canopy,lg(1040,263,1068,470,0xfb7d3c,0x961832,0x9f2a29,0x371728))
    clip(canopy) do
      24.times do |j|
        line(938,329+j*5.35,1960,115+11.31*j,0x52182b,1.2,0.7)
      end
      path([944,349,1954,182,1954,341,949,427],lg(0,187,0,432,0xd65e2a,0xffb240,0xfed878,0xd36d2b))
      7.times do |j|
        line(941,346+j*12.5,1940,183+j*26,0xa03e23,1.1,0.57)
      end
      # A mirrored sunburst surrounding two dark film reels, no lettering.
      local(1476,326,-0.136) do
        30.times do |j|
          a=0.5*TAU*j/15
          path([92*cos(a),35*sin(a),450*cos(a-0.032),99*sin(a-0.032),450*cos(a+0.032),99*sin(a+0.032)],0xc34323,0,0.72)
        end
      end
    end
    [[315,109],[329,134],[344,159],[428,355],[440,378],[454,404]].each_with_index do |(a,b),j|
      line(988,a,1960,b,0xff8240,j%3==0 ? 8.5 : 4.4)
      line(988,a,1960,b,0xffdc81,1.9,0.95)
    end
    [[334,148],[443,394]].each_with_index do |(a,b),j|
      49.times do |k|
        z=k/48.0
        q=z*(0.56+0.44*z)
        x=966+991*q;y=mix(a,b,q)
        chase=(0.5+0.5*cos(k*1.04-@t*10.4*(j==0 ? 1 : -1)+1.45*j))**1.44
        lamp(x,y,3.4+4.79*z,0xff9e1d,0.05+0.95*chase)
      end
    end
    11.times do |j|
      th=(j/10.0)*PI
      lamp(978-37*sin(th),389-51*cos(th),3.9,0xffb532,0.53+0.45*sin(1.5*j+@t*9))
    end
    local(1474,317,-0.106) do
      medal=[-130,63,[-123,-85,-72,-176,2,-196],[74,-176,132,-77,130,63],0,112,-130,63]
      path(medal,lg(0,-179,0,88,0x6b2037,0xab2427,0x58142f))
      path(medal,0xff9235,12)
      path(medal,0xffdb74,3.5)
      25.times do |i|
        a=(i/24.0-0.5)*2.36
        p=148.0*cos(a*0.7)
        line(0,11,123*sin(a)*p/138,8-p*cos(a),0xffb62c,2.1)
      end
      [ [-38,-32,40],[43,-21,33] ].each do |x,y,r|
        dot(x,y,r+7,0x43152c)
        dot(x,y,r,0xffc057)
        dot(x,y,r*0.17,0x4a1327)
        5.times do |i|
          a=TAU*i/5
          dot(x+cos(a)*r*0.57,y+sin(a)*r*0.57,r*0.212,0x672133)
        end
      end
      path([-52,13,47,13,47,44,-52,44],0xffc057)
      path([54,23,85,6,85,49,54,37],0xffc057)
      2.times do |j|
        bez(-79,55+j*7,-48,69+j*7,51,67+j*7,80,54+j*7,0xffb849,3.6)
      end
    end
  end
  def stalls
    # Layered canvas, corrugated edges, rope ties and strings of marigolds.
    [ [591,399,108,0x1c7991],[433,362,178,0xb5342e],[262,322,217,0x087883],[-28,229,365,0xb12434] ].each_with_index do |(x,y,w,c),i|
      u=x+w; v=y+0.16*w
      base=614+(690-x)*0.174
      base2=base-w*0.178
      path([x,y,u,v,u,base2,x,base],lg(x,y,x,base,0x130f21,0x5b2529,0x151229,0x0a0e20))
      [x+8,u-7].each{|m|line(m,y,m,base-(m-x)*0.18,0x060b1b,7)}
      h=y+0.38*w
      path([x-23,y,u-16,v,u+18,h+0.17*w,x-40,h],lg(x,y,x,h,tint(c,0x0a1335,0.59),c,tint(c,0xff905b,0.21)))
      13.times do |k|
        f=k/13.0
        m=mix(x-40,u+18,f)
        n=h+0.17*w*f
        line(mix(x-23,u-16,f),mix(y,v,f),m,n,k.even? ? 0x111838 : 0xf8e4ac,k.even? ? 6 : 2.8,0.38)
        ww=(w+58)/13.0
        path([m,n-1,m+ww,n+0.17*ww-1,[m+ww,n+0.17*w,m,n+0.13*w,m,n-1]],k.even? ? c : tint(c,0x32132d,0.39))
        if k.odd?
          line(m,n+6,m-5,n+42+13*rnd,0x86bbd2,1.8,0.66)
        end
      end
      line(x-40,h,u+18,h+0.17*w,0xd3e1e8,1.7,0.67)
      [0.18,0.38,0.64,0.83].each do |q|
        bx=x+w*q;by=h+46+q*w*0.19
        line(bx,h+w*0.17*q,bx,by,0x100918,1.8)
        lamp(bx,by,2.5+w*0.013,0xf88121,0.95)
        (7+i*4).times do |j|
          dot(bx+19+5*sin(j*0.68),by+6*j,2.5+1.2*rnd,j%2==0 ? 0xcc4117 : 0xffad25,0.94)
        end
      end
      16.times do |j|
        tx=x+rnd*w;ty=base-26-0.17*(tx-x)-w*0.14
        oval(tx,ty,16,7,0x582319)
        8.times do
          dot(tx+26*rnd-12,ty-11*rnd,rnd*6+2,[0x6f8e31,0xbb351f,0xe69721][j%3],0.91)
        end
      end
      path([x,base-w*0.14-24,u,base2-w*0.14-24,u,base2,x,base],0x241422)
      line(x,base-w*0.14-24,u,base2-w*0.14-24,0xc05627,3.5)
      pedestrian(x+w*0.72,base-0.72*w*0.174,0.48+i*0.16,true)
    end
    path([0,708,685,607,713,623,0,751],0x0c172a)
    line(0,716,697,609,0x7193ab,3,0.63)
    pedestrian(268,684,1.25,true)
    pedestrian(336,678,1.15,false)
    pedestrian(82,705,1.48,true)
    halo(285,541,181,0xf54a19,0.086)
  end
  def road_edge(x)
    608+[698-x,0].max*0.161+[x-978,0].max*0.20
  end
  def road
    path([0,road_edge(0),698,608,978,608,1920,road_edge(1920),1920,1080,0,1080],
      lg(0,603,0,1080,0x6392ae,0x234872,0x0d1b3a))
    @ring=([@t-4,0].max)
    warp(2,0,608,1920,472,172,114) do |x,y|
      e=road_edge(x);q=y-e
      if q<0
        [0,0,0]
      else
        z=(y-608)/472
        dx,dy=disturbance(x,y,z)
        [x+dx,e-q*1.13+dy,0.78-0.13*z]
      end
    end
    # Longer broken streaks from each lamp bank.
    [[98,0xf24827,1.3],[253,0xff872a,0.68],[496,0xfb972a,0.58],[712,0xffb551,0.43],
     [872,0xbaf1ff,0.57],[1058,0xf8b343,0.68],[1178,0xff8d2d,0.78],[1390,0xff662f,0.97],
     [1592,0xff7e15,1.1],[1847,0xf77a34,1.2]].each do |x,c,w|
      y=road_edge(x)
      local(x,y,0,w*0.95,4.55) do
        halo(0,44,86,c,0.42)
      end
      98.times do |i|
        h=(1081-y)*rnd
        px=x+(rnd-0.5)*(w*93+h*0.33)
        dx,dy=disturbance(px,y+h,0.5)
        oval(px+dx*0.6,y+h+dy*0.36,2+rnd*(w*17+0.077*h),0.4+1.8*rnd,
          i%5==0 ? tint(c,0xfff6bf,0.69) : c,rnd*0.66)
      end
    end
    1360.times do |i|
      x=1920*rnd;y=611+rnd*469
      next if y<road_edge(x)
      z=(y-611)/469.0;f=rnd*TAU+@t*3.6
      oval(x+sin(f)*7,y+1.7*cos(0.7*f),1.4+rnd*(6+42*z),0.48+0.85*rnd+0.6*z,
           i%3==0 ? 0x94c7dd : 0x051124,0.16+rnd*0.29)
    end
    # Independent raindrop contacts on the road plane.
    375.times do |i|
      age=mod(@t*(1.6+rnd*1.1)+rnd)
      x=rnd*1920;y=609+470*rnd
      z=(y-608)/472.0
      next if y<road_edge(x)
      r=(8+46*z)*(0.10+0.9*age)
      col=x>995 ? 0xffdf91 : 0xa8daf7
      alpha=0.58*(1-age)
      oval(x,y,r,r*0.183,col,alpha,0,0.72+z*0.95)
      oval(x,y+1,r*0.72,r*0.141,0x04102c,alpha,0,1.34)
      line(x-1,y,x+0.5,y-(1-age)*11*z,col,1.1+z,alpha*0.84)
    end
    # Expanding wake after the wheel has gone, locked to the impact point.
    if @ring>0
      11.times do |i|
        r=(@ring-i*0.052)*453
        next if r<1
        z=exp(-r/700)
        oval(605,811,r,r*0.235,i.odd? ? 0xffefa3 : 0x072138,0.67*z,-0.027,2.6)
      end
    end
  end
  def disturbance(x,y,z)
    a=x*0.018+1.2*@t
    b=0.237*y+2.4*@t
    w=sin(a+b)+0.74*sin(a*2.91-b*1.54)+0.51*sin(a*5.9+b*3.31)
    d=0
    if @ring>0
      r=hypot(x-603,(y-811)*4.4)
      d=sin(r*0.069-27*@ring)*exp(-0.41*@ring)*smooth(0,0.22,@ring)*bell((r-415*@ring)/307.0)
    end
    [(w+2.9*d)*(3.1+9.9*z),(sin(a*1.7-b*1.89)+w+2.73*d)*(5.8+18*z)]
  end
  def downpour(front)
    pr=Random.new(326+front)
    n=front==1 ? 1350 : 2100
    n.times do |i|
      z=pr.rand**2+0.28+1.1*front
      v=(550+430*pr.rand)*z
      y=(pr.rand*1300+@t*v)%1300-120
      x=(pr.rand*2120-0.14*@t*v)%2120-68
      w=0.31+z*(0.21+pr.rand*0.43)
      h=(8.3+15*pr.rand)*z
      col=x>1192 && y>330 ? 0xffe4b8 : 0xb5dfef
      line(x,y,x-0.14*h,y+h,col,w,(0.061+0.31*pr.rand)*(front==0 ? 0.83 : 1.0))
    end
  end
end

class Film
  # Low camera, approaching vehicle with a progressively broader view
  # down the passenger side as it turns across the lens.
  def auto(t)
    z=t/4.0
    s=0.171+0.887*z**2.61
    turn=smooth(3.32,5.28,t)
    x=845-32*t-111*z**4-1044*[0,t-4].max**1.62
    y=561+236*s
    [x,y,s,turn]
  end
  def cab(x,y,s,turn)
    r=Random.new(65439)
    face=1-turn*0.43
    rear=188*face+123+335*turn
    bounce=1.3*sin(27*@t)+2.3*sin(16.2*@t+1)+14*bell((@t-4.05)/0.096)-9*bell((@t-4.21)/0.1)
    local(x,y,0,s) do
      local(rear*0.34,-17,-0.029,rear*0.88,61) do
        halo(0,0,1,0x000311,0.86)
        oval(0,0,0.73,0.39,0x00050b,0.64)
      end
      wheel(-92*face,-89,38,0.89,0)
      wheel(rear-75,-82,40+turn*31,0.94,turn)
      # The leading wheel and its wet tread sit below the sprung body.
      wheel(0,-68,31+turn*36,1,turn)
      path([94*face,-112,rear-106,-117,rear-135,-55,89*face,-54],0x070914)
      path([99*face,-81,rear-116,-104,rear-141,-87,90*face,-65],0x27313f)
      local(0,bounce,-0.012*sin(7*@t)+0.024*turn) do
        # Passenger bay and vinyl canopy.
        body=[40,-476,115,-511,[166,-530,rear-37,-488,rear-22,-460],
              [rear+7,-429,rear,-198,rear,-108],rear-38,-99,
              [rear-44,-192,rear-136,-202,rear-148,-87],144,-69,-49,-78]
        path(body,lg(74,-414,rear,-82,0x1f3140,0x090f1b,0x020813,0x251929))
        path(body,0x050a12,6)
        path([123,-486,151,-494,rear-24,-458,rear-4,-389,165,-413],lg(120,-459,rear,-390,0xfcbb22,0xdf7114,0x933411))
        bez(95,-512,143,-530,rear-53,-508,rear-23,-462,0xb6c2c6,3.5)
        cabin=[144*face,-387,rear-99,-372,rear-88,-155,172*face,-135]
        path(cabin,lg(rear-92,-379,rear-94,-151,0x080c17,0x394357,0xb86d3c,0x161627))
        clip(cabin) do
          # A glimpse of the rear bench beyond the open entrance.
          path([rear-158,-327,rear-95,-318,rear-104,-231,rear-176,-230],0xa57b63)
          path([rear-201,-190,rear-138,-199,rear-151,-274,rear-106,-296,rear-85,-162,rear-199,-159],0x321b24)
          line(rear-166,-195,rear-97,-202,0xac5433,6)
          line(rear-152,-207,rear-109,-210,0xffb861,2.5)
          line(163*face,-297,rear-104,-287,0x05101c,4)
          line(177*face,-232,rear-104,-225,0x0e1622,6)
          line(170*face,-234,rear-104,-227,0x829ba3,1.7)
          path([157*face,-332,[209*face,-326,231*face,-233,214*face,-221],
                205*face,-169,125*face,-175],0x120f1b)
        end
        path(cabin,0x11121e,8)
        line(rear-90,-379,rear-80,-165,0xe28542,3.4)
        line(176*face,-125,rear-93,-138,0xffb040,7)
        line(169*face,-110,rear-123,-119,0xbf6d34,3)
        line(169*face,-88,rear-149,-103,0x737e86,3.6)
        path([rear-74,-370,rear-36,-360,rear-28,-206,rear-65,-215],lg(rear-30,-359,rear-44,-217,0x423648,0x0f1924,0x2a2530))
        rect(rear-46,-178,38,13,0xcd321e)
        rect(rear-39,-173,27,5,0xff9737)
        # Roof crown, bright upper cab and chrome rain gutter.
        local(0,0,0,face,1) do
          shell=[-174,-284,[-163,-363,-158,-431,-131,-471],
                 [-102,-516,106,-514,145,-476],[171,-452,179,-299,185,-213],
                 170,-98,[120,-82,-112,-73,-155,-110],[-174,-146,-183,-223,-174,-284]]
          path(shell,lg(-163,-391,178,-336,0xbb5511,0xffd22a,0xffb308,0xd2640b))
          path(shell,0x10141f,5.5)
          crown=[-164,-431,[-154,-486,-141,-518,-103,-524],[-39,-536,98,-538,137,-507],
               [158,-497,165,-458,169,-432],[91,-461,-77,-458,-164,-431]]
          path(crown,lg(0,-538,0,-427,0x58657a,0x141b2b,0x070d17,0x1e1c27))
          path(crown,0x06101b,5)
          bez(-159,-467,-144,-552,128,-548,152,-489,0x8fbbc8,2.7)
          bez(-162,-431,-64,-462,107,-459,170,-432,0xffcb41,5)
          bez(-161,-421,-36,-451,107,-445,171,-424,0xffed81,2.6)
          oval(4,-483,49,22,0x101826)
          oval(4,-483,45,17,lg(-39,-481,51,-481,0xaf450e,0xf98108,0xffdc19,0xec780d))
          3.times{|i|line(-23,-488+i*4,31,-488+i*4,0xffda55,1.2)}
          glass=[-142,-293,[-132,-398,-125,-405,-111,-408],
             [-79,-420,84,-421,113,-406],[140,-394,142,-331,145,-278],
             [122,-257,-124,-254,-142,-280],-142,-293]
          path(glass,0x090e19,13)
          path(glass,lg(0,-412,0,-258,0x07192b,0x103c54,0x196071))
          clip(glass) do
            # Driver framed against the warmer street on the other side.
            halo(28,-331,116,0xffab45,0.29)
            path([-113,-406,107,-407,109,-386,-112,-392],0x342631)
            path([-71,-257,[-59,-301,-33,-302,-11,-305],-10,-332,26,-329,31,-304,
                [72,-300,74,-279,83,-260]],0x241d29)
            oval(6,-346,32,39,0x301d23)
            path([-26,-343,[-30,-386,-11,-391,15,-390],[45,-390,45,-357,36,-348],
                28,-356,23,-367,[17,-357,-3,-363,-19,-362],-23,-344],0x0c1321)
            path([20,-364,31,-361,28,-345,32,-334,22,-317,11,-317,
                [4,-335,18,-341,20,-364]],0x824630)
            line(8,-345,18,-347,0x0a1021,3.5)
            line(22,-332,14,-330,0xc16b38,2)
            line(-13,-347,1,-346,0x0a1021,3.5)
            path([6,-323,[11,-332,21,-332,25,-326],18,-325,11,-324],0x130f1c)
            oval(-9,-344,1.62,1.45,0xffcc97)
            oval(16,-345,1.62,1.45,0xffcc97)
            oval(-57,-274,12,8,0x6d4128,1,0.67)
            oval(46,-279,12,8,0x6d4128,1,-0.56)
            bez(-64,-256,-50,-313,48,-309,64,-260,0x0a1221,7)
            rect(-163,-426,320,179,lg(-104,-412,87,-244,[0,0x29526c,0.55],[0.57,0x6ca4d3,0.085],[1,0x1d3753,0.45]))
            path([-132,-402,6,-426,-144,-270],0xbee3dd,0,0.13)
            path([102,-440,133,-421,-3,-253,-33,-253],0xb5e0ec,0,0.13)
            path([58,-411,84,-419,-42,-256,-52,-256],0xa2d4e8,0,0.13)
            145.times do
              u=284*r.rand-141;v=-416+(r.rand*163+@t*(14+53*r.rand))%163
              line(u,v,u-0.53,v+r.rand*4,0xc3f3ff,0.74+r.rand,0.33)
            end
            # Single oscillating wiper.
            a=-0.12+0.96*sin(5.6*@t)
            line(8,-260,8+115*sin(a),-260-115*cos(a),0x09101a,4)
            line(8+76*sin(a),-260-76*cos(a),8+163*sin(a),-260-163*cos(a),0x0d1722,7)
            line(5+76*sin(a),-260-76*cos(a),5+158*sin(a),-260-158*cos(a),0x97b5b9,1.7)
          end
          path(glass,0x060b14,5.3)
          bez(-141,-293,-138,-388,-118,-403,-112,-406,0xfff698,4)
          bez(-133,-264,-43,-246,83,-247,149,-265,0x62300c,2.3)
          # Glossy black lower fairing and hints of reflected shops.
          mask=[-176,-252,[-57,-233,96,-237,181,-253],
              [187,-202,176,-123,156,-88],[108,-67,-117,-68,-150,-92],
              [-178,-117,-180,-219,-176,-252]]
          path(mask,lg(-175,-153,180,-166,0x3c4554,0x090d19,0x172538,0x080914,0x342436))
          path(mask,0x060914,5)
          clip(mask) do
            path([-172,-216,[-124,-226,-134,-123,-95,-97],-164,-99],0x216595,0,0.47)
            path([129,-223,[127,-141,115,-126,104,-110],142,-96,182,-238],0xff792e,0,0.26)
            26.times do |i|
              u=-177+r.rand*353
              bez(u,-216,u+6,-161,u*0.92,-146,u*0.82,-98,i.even? ? 0x5084a2 : 0xfcb150,1.31,r.rand*0.29)
            end
          end
          [-1,1].each do |f|
            local(f*148,-282,0,f,1) do
              line(0,0,51,-72,0x101522,7.6)
              line(0,0,53,-72,0xb4c3ba,2)
              oval(48,-77,21,32,0x0b1423,1,0.21)
              oval(48,-77,15,24,lg(43,-103,52,-60,0x526c7b,0x152134,0x041121),1,0.21)
              bez(53,-100,66,-94,60,-71,52,-58,0xffcf74,2)
            end
            oval(f*130,-211,27,15,0x090d17)
            oval(f*130,-211,22,11,0xb4430e)
            oval(f*130,-211,17,7,0xffba22,0.75+0.21*sin(6.2*@t))
            bez(f*157,-181,f*147,-149,f*134,-114,f*99,-107,0xc9bda1,4.6)
          end
          bez(-152,-87,-96,-66,93,-66,151,-90,0x020617,13)
          bez(-152,-89,-96,-68,93,-68,151,-92,0xc3a87a,4.2)
          [5,14,23].each{|j|rect(-41,-238+j,82,3,0x121928)}
          path([-61,-121,[-45,-168,45,-163,63,-123],43,-88,[18,-96,-17,-95,-44,-88]],
               lg(-63,-119,58,-125,0x3a4a55,0x152132,0x644126))
          bez(-51,-119,-43,-145,45,-145,55,-122,0xffce4f,3.7)
          # Projecting front mudguard and blue rim light.
          path([-46,-92,[-29,-111,36,-116,49,-93],41,-60,[-9,-74,-23,-67,-47,-60]],
            lg(-48,-98,44,-105,0x060b17,0x43627d,0x111825,0x62442e))
          bez(-46,-59,-29,-67,26,-67,41,-60,0xb6ced0,3.15)
          # Amber circular headlamp and concentric fluting in the lens.
          dot(0,-187,46,0x080c18)
          dot(0,-187,41,0xb8ab9d)
          dot(0,-187,36,0x562714)
          dot(0,-187,32,0xffd157)
          12.times{|i|line(-24+i*4,-208,-24+i*4,-167,0xfffbc0,1.8,0.89)}
          dot(0,-187,26,0xfffbc5)
        end
      end
      halo(0,-187+bounce,246,0xffc055,0.42)
      halo(0,-187+bounce,91,0xffc147,0.69)
      halo(0,-187+bounce,53,0xfffbd3,0.96)
      dot(0,-187+bounce,21,0xfffce0,0.91)
      oval(0,-187+bounce,174,2.5,0xffeca9,0.53)
    end
  end
  def wheel(x,y,rx,s,turn)
    local(x,y,0,s) do
      oval(0,0,rx,69,lg(-rx,0,rx,0,0x030815,0x243046,0x0a111e,0x030814))
      18.times do |k|
        pos=mod(k/18.0+@t*1.77)*2-1
        u=sqrt(1-pos**2)
        line(-rx*u,66*pos,rx*u*0.48,66*pos+1,0x424858,1.26,0.53)
      end
      oval(rx*0.42,0,rx*(0.39+turn*0.09),54,0x070a15)
      oval(rx*0.43,0,rx*(0.26+turn*0.12),42,0x5f6876)
      oval(rx*0.43,0,rx*(0.19+turn*0.08),35,0x101728)
      oval(rx*0.43,0,rx*0.16,18,0x8a806d)
    end
  end
end

class Film
  def car_reflection(x,y,s)
    return if y>1079
    warp(3,0,y,1920,1080-y,96,64) do |u,v|
      dx,dy=disturbance(u,v,0.69)
      [u+dx,y-(v-y)*1.07+0.69*dy,0.78]
    end
    rr=Random.new(4396)
    local(x,y+113*s,0,0.51*s,2.27) do
      halo(0,28,154,0xffb52b,0.52)
      halo(0,29,74,0xffdb5a,0.84)
    end
    223.times do
      yy=y+rr.rand*(1083-y)
      f=yy-y
      rad=(34*s+0.12*f)
      q=rr.rand-0.5
      xx=x+rad*q*1.76
      dx,dy=disturbance(xx,yy,0.6)
      oval(xx+dx,yy+dy*0.21,1+(8+31*s)*rr.rand,0.45+1.85*rr.rand,rr.rand>0.63 ? 0xfffedd : 0xffca42,
          (1-q.abs)*rr.rand*(0.49+0.62*bell((f-179*s)/124.0)))
    end
  end
  def splash
    # Smaller bow waves before the wheel reaches the deep water.
    x,y,s,turn=auto(@t)
    w=Random.new(508)
    if @t<4.9
      [-1,1].each do |f|
        147.times do |k|
          z=mod(w.rand+@t*(1.6+1.3*w.rand))
          dx=(12+z*137)*f*s
          h=sin(z*PI)*(3+46*w.rand)*s
          px=x+dx+z*turn*212
          py=y-h-14*w.rand*s
          line(px,py,px+7*f*s,py-4*s,0xe7f3e9,s*w.rand*3,(1-z)*0.74)
        end
      end
    end
    return if @t<4.0
    # Ballistic sheets fan out from successively later points on the tyre.
    [-1,1].each do |f|
      7.times do |j|
        birth=4.0+j*0.047
        age=@t-birth
        next if age<0 || age>1.08
        bx,by,sc,_=auto(birth)
        alpha=smooth(0,0.042,age)*smooth(0.85,0.47,age)
        verts=[]
        top=[]
        (0..78).each do |i|
          z=i/78.0
          rough=fb(z*15+j*12.12)+0.68*noise(i*0.79+41*j)
          vx=174+1041*z+(f>0 ? 86 : 0)
          vy=319+sin(z*PI*0.92)**0.93*(1137+265*rough)+117*rough-j*39
          h=[vy*age-1509*age*age,0].max
          u=bx+f*(22+vx*age)+16*age*rough
          v=by-h+age*39*z
          verts.push(u,v)
          top<<[u,v]
        end
        fbase=top[-1][0]
        verts.concat([fbase,by+age*47,bx+f*25,by+8])
        next if top.all?{|a,b|b>by}
        c=f==1 ? 0xffe3af : 0xd3f7ff
        trace(verts,lg(bx,by-280,bx,by+30,[0,c,alpha*0.54],[1,0x3991b7,alpha*0.13]))
        trace(top.flatten,c,1.5+1.34*age,0.82*alpha)
        top.each_with_index do |(u,v),i|
          next if v>by-6
          q=i*7+j*9
          k=hash1(q)
          halo(u,v,4+7*k,c,0.46*alpha)
          oval(u,v,1.36+age*5*k,2+7*k,0xfffffb,alpha*k,0.78*f)
          if i%4==0
            length=by-v
            bez(u,v,u-6*f,v+0.21*length,u-37*f,v+0.63*length,u-54*f,by,c,1+k*5,k*0.22*alpha)
          end
        end
      end
      # Droplets retain their initial velocity even once the curtain breaks.
      rr=Random.new(736+f)
      1120.times do |i|
        birth=4.0+rr.rand*0.49
        age=@t-birth
        speed=240+rr.rand*1150
        vy=(287+rr.rand*1538)*(1-(birth-4)*0.59)
        rad=0.57+3.3*rr.rand**2
        hue=rr.rand
        next if age<0
        u,v=auto(birth)
        h=vy*age-1577*age*age
        next if h< -2
        xx=u+f*(25+speed*age)
        yy=v-h+age*28
        c=hue<0.28 ? 0xffffff : f>0 ? 0xffdaa3 : 0xbce8ff
        line(xx,yy,xx-speed*f*0.006,yy+(vy-3154*age)*0.006,c,rad,0.58+0.4*hue)
        halo(xx,yy,rad*3,c,0.31) if i%5==0
      end
    end
  end
end
