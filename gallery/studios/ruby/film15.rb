# frozen_string_literal: true
# A copperplate star atlas. The same moving spine supports both the
# natural history engraving and the stars of the imaginary constellation.
class Atelier
  SPACE='070c23'
  BONE='d6eff3'
  SILVER='a7dbed'
  ETCH='12213c'
  INK='152e4e'
  AURUM='deb576'

  def chart
    noise(0,286,7,0.61,511,0.71,-0.42)
    noise(1,56,5,0.63,89,0.54,0.67)
    noise(2,4.9,3,0.52,343)
    shader(2) do |s|
      x,y=s.xy
      n=s.map(0)-0.5
      m=s.map(1)-0.5
      dust=(n+0.31*m+0.35).sat
      lat=(y+x*0.38-719+381*n+81*m).abs
      milky=(1-lat*0.00261).sat*dust
      silver=(1-lat*0.0041).sat*dust*dust
      tint=(s.map(0)+0.34*s.map(1)).smoothstep(0.41,0.83)
      [0.018+0.078*milky+0.26*silver*(1-tint),0.027+0.126*milky+0.33*silver*tint,
       0.087+0.39*milky+0.43*silver]
    end
    layer(1) do
      paint('000000',0)
      at(800,450) do
        13.times do |i|
          ring(0,0,63+i*75,0,TAU,alpha('738eb4',0.32),1.49)
        end
        24.times do |i|
          theta=i*PI/12.0
          segment(*coords(0,0,61,theta),*coords(0,0,778,theta),alpha('8499bf',0.32),1.4)
        end
        [370,514,798].each do |r|
          [0,13,17].each{|offset|ring(0,0,r+offset,0,TAU,alpha(AURUM,0.69),1.7)}
          240.times do |j|
            theta=j*PI/120
            p=coords(0,0,r,theta)
            q=coords(0,0,r+(j%5==0 ? 22 : 7),theta)
            segment(*p,*q,alpha(AURUM,0.78),j%5==0 ? 2.1 : 1.4)
            star(*coords(0,0,r+26,theta),8,0.43,4,AURUM,nil,1,theta) if j%20==0
          end
        end
      end
    end
    rng=Random.new(98)
    @points=1693.times.map{[rng.rand*1806-76,rng.rand*1060-73,0.43+(rng.rand**5)*2.39,rng.rand*TAU]}
    # Sample the longitudinal drawing curves once. These are the dorsal,
    # ventral and lower-jaw contours in straightened spine coordinates.
    @back=contour([[0,-38],[4,-86],[110,-142],[254,-149],
      [511,-161],[596,-131],[709,-91],[755,-91],[754,-113],[803,-116],
      [771,-65],[901,-35],[1062,-22]])
    @body=contour([[0,-38],[4,-86],[110,-142],[254,-149],
      [511,-161],[596,-131],[709,-91],
      [804,-55],[901,-35],[1062,-22]])
    @belly=contour([[0,-38],[-1,43],[119,150],[253,172],
      [516,201],[666,118],[815,68],[897,41],[973,42],[1062,24]])
    @gape=contour([[0,-38],[10,-19],[93,-15],[164,-6],
      [230,0],[250,43],[306,50],[471,48],[608,38],[729,36],
      [831,18],[969,15],[1062,11]])
  end

  def contour(data)
    pts=[data[0]]
    (data.size/3).times do |j|
      110.times{|i|pts<<bez(*data[j*3,4],(i+1)/110.0)}
    end
    (0..1062).map do |s|
      i=pts.bsearch_index{|p|p[0]>s} || pts.size-1
      a,b=pts[i-1],pts[i]
      lerp(a[1],b[1],(s-a[0])/(b[0]-a[0]))
    end
  end

  def spine(t)
    @sweep=TAU*(t*1.52+0.23)
    @size=0.823+0.173*smooth(0,0.84,t)+0.041*sin(5.41*t)
    @nose=[1189+231*t+34*cos(t*7.3),404-116*sin(t*PI)+41*sin(t*9.01)]
    x,y=@nose
    @frames=(0..1063).map do |i|
      u=i/1062.0
      a=0.139+0.053*smooth(0.57,0.76,t)+0.111*sin(t*5.31)+0.043*sin(@sweep)+1.01*sin(@sweep-u*5.01)*u**2.6
      co=cos(a)*@size
      si=sin(a)*@size
      fr=[x,y,si,co,a]
      x-=co
      y+=si
      fr
    end
  end

  def pose(s,v)
    i=s.round.clamp(0,1062)
    x,y,si,co=@frames[i]
    [x+v*si-(s-i)*co,y+v*co+(s-i)*si]
  end

  def ridge(table)
    (0..354).map{|i|pose(i*3,table[i*3])}
  end

  def tail
    # A shared outline joins both lobes to the peduncle. The last engraved
    # ribs on the body continue to the tips of the flukes.
    x,y,_,_,a=@frames[1062]
    k=0.61+0.36*cos(@sweep-2.1)
    @flukes=[]
    ribs=[]
    wings=[-1,1].map do |sign|
      sx=@size*(0.91+0.071*sign)
      sy=sign*@size
      span=118+83*k+sign*39*sin(@sweep-1.7)
      tip=-242+21*sign*sin(@sweep)
      root=sign==1 ? 24 : 22
      project=lambda{|u,v|[x+u*sx*cos(a)+v*sy*sin(a),y-u*sx*sin(a)+v*sy*cos(a)]}
      edge1=samples(37){|u|project.call(*bez([0,root],[-91,root+42],[-119,span+28],[tip,span],u))}
      edge2=samples(37){|u|project.call(*bez([-71*@size/sx,0],[-143,5],[-151,span-51],[tip,span],u))}
      8.times do |j|
        f=(j+0.4)/8.0
        line=samples(47) do |u|
          h=(812+250*u).round
          pose(h,(sign==1 ? @belly[h] : @back[h])*f)
        end
        38.times do |i|
          p=point(edge2[i],edge1[i],f)
          local=project.call(-i*8,root*f+i*1.6)
          line<<point(local,p,smooth(0,10,i))
        end
        ribs<<line
      end
      @flukes<<edge1.last
      edge1+edge2.reverse
    end
    heel=ridge(@back)[271..-1]
    underside=ridge(@belly)[271..-1]
    outline=heel+wings[0]+wings[1].reverse+underside.reverse
    save do
      chain(outline);z;clip
      paint(linear(*pose(821,0),*pose(1047,0),alpha(INK,0),alpha(INK,0.52),'223858'))
      ribs.each_with_index do |pts,i|
        col=i.even? ? 'd8f0ea' : '8abfcf'
        path(pts,linear(*pose(817,0),*pose(1062,0),alpha(col,0),alpha(col,0.91)),1.88)
      end
    end
    path(outline,BONE,3.91)
  end

  def fin(near)
    s=near ? 355 : 314
    xx,yy=pose(s,near ? 67 : 108)
    a=@frames[s][-1]
    sweep=sin(@sweep-0.62)
    angle=-a+(near ? -0.169-0.283*sweep : -0.74+0.185*sweep)
    sx=@size*(near ? 0.911 : 0.602)
    sy=@size*(near ? 0.861+0.174*cos(@sweep) : 0.653)
    ink=near ? '7197b7' : '253e65'
    white=near ? 'e9f7f2' : '8cacc8'
    at(xx,yy,angle,sx,sy) do
      path0=lambda do
        m(28,-14)
        c(-37,-47,-114,7,-180,51)
        c(-303,89,-411,174,-539,156)
        c(-477,198,-362,210,-261,164)
        c(-241,168,-234,168,-217,151)
        c(-188,157,-183,152,-168,131)
        c(-142,132,-137,127,-122,104)
        c(-96,107,-85,104,-73,80)
        c(-45,84,19,46,28,-14)
        z
      end
      save do
        path0.call
        clip
        paint(linear(-91,11,-48,118,ink,white,ink))
        16.times do |i|
          u=i/15.0
          curve(alpha(INK,0.55),1.4,-532,157,-355,218-81*u,-104,108-68*u,19,29-58*u)
        end
        67.times do |i|
          u=(i*37.71)%1
          y=15+153*sin(u*PI/2)+26*sin(i*3.77)
          oval(-u*487,y,3+11*cos(i)**2,4,alpha(INK,0.56),nil,1,-0.38)
        end
      end
      path0.call
      stroke(near ? BONE : '91b5d8',3.9)
      curve(white,6,-7,-9,-129,15,-283,164,-517,157)
    end
    @tip=[xx-523*sx*cos(angle)-156*sy*sin(angle),yy-523*sx*sin(angle)+156*sy*cos(angle)] if near
  end

  def engrave(t)
    fin(false)
    top=ridge(@back)
    base=ridge(@belly)
    mouth=ridge(@gape)
    hull=top+base.reverse
    palette=linear(*pose(333,-151),*pose(333,173),'adcbe1','3b678b','14294b','203762','b0e2e6')
    save do
      chain(hull);z;clip
      paint(palette)
      # A burin leaves long, overlapping strokes in the skin.
      57.times do |j|
        v=(j+0.81)/58.0
        pts=samples(135) do |u|
          s=(u*1062).round
          fold=lerp(@body[s],@belly[s],v)
          fold+=sin(16*u+v*4)*sin(v*PI)*7.7
          pose(s,fold)
        end
        col=j%3==0 ? alpha(BONE,0.62) : alpha(ETCH,0.39)
        path(pts,col,1.31)
      end
      7.times do |i|
        f=(i+0.61)/7.0
        pts=samples(23) do |u|
          h=(682+177*u).round
          pose(h,lerp(@back[h],@body[h],f))
        end
        path(pts,alpha(i.even? ? ETCH : BONE,0.6),1.65)
      end
      # Long throat grooves turn gently round the cheek, then blend into the tail.
      lower=linear(*pose(300,29),*pose(300,171),'405f7e','91b3c9','d4eff3','7b9cb6')
      polygon(mouth+base.reverse,lower)
      18.times do |j|
        f=(j+0.67)/19.0
        pts=samples(77) do |u|
          s=(u*1045).round
          h=lerp(@gape[s],@belly[s],f**(1.31-0.62*sin(u*PI)))
          pose(s,h)
        end
        path(pts,alpha('162d51',0.91),3.8-2*f)
      end
      path(mouth[0,102],ETCH,9.3)
      path(mouth[0,98],SILVER,3.1)
      rng=Random.new(872)
      330.times do |i|
        s=rng.rand(966)
        f=rng.rand**1.2
        v=lerp(@back[s],@gape[s],0.93*f)
        x,y=pose(s,v)
        oval(x,y,1.91+3.4*sin(i*6.49)**2,1.4,alpha(i%3==1 ? '142842' : BONE,0.73),nil,1,-0.29)
      end
    end
    path(top,BONE,4.0)
    path(base,BONE,4.0)
    tail
    14.times do |i|
      s=8+(i%7)*24+11*(i/7)
      y=@back[s]+9+18*(i/7)+4.4*cos(i*7.8)
      x,y=pose(s,y)
      oval(x,y,7.3,5,'446685',SILVER,2,-0.28)
    end
    curve(BONE,3.1,*pose(211,-38),*pose(244,-17),*pose(301,18),*pose(357,-2))
    @iris=pose(267,10)
    blink=1-0.94*(smooth(0.25,0.283,t)*smooth(0.329,0.29,t))
    at(*@iris,-@frames[267].last,@size,@size*blink) do
      oval(0,0,28,19,'0e1a32',SILVER,3,-0.14)
      disk(3,0,13.1,'d69944','f9e5a9',3)
      disk(4,-1,8,SPACE)
      disk(10,-6,3.5,'fff9e6')
    end
    fin(true)
  end

  def stars(boundary,t)
    p=[@nose,pose(146,-68),pose(251,-43),pose(374,-96),pose(538,-39),
       pose(704,-48),pose(827,-12),pose(967,8),pose(1061,-3)]
    q=[@nose,@iris,pose(313,128),pose(393,76),pose(579,49),pose(704,-48)]
    nodes=(p+q+[@tip]+@flukes).uniq
    [p,q,[p[1],@iris,p[3],q[3],@tip,q[2]],[q[4],p[4]],[p[-1],@flukes.first],[p[-1],@flukes.last]].each do |pts|
      path(pts,'fed786',2.1)
    end
    nodes.each_with_index do |(x,y),i|
      size=i%3==1 ? 18 : 11
      disk(x,y,size*0.7,SPACE,'ebaa57',1.8)
      glint(x,y,size*2.6,'fff7c4',0.62+0.36*sin(13*t+i),0.13)
      star(x,y,size,0.33,4,'fff6d9',nil,1,0.13)
      disk(x,y,3,'ffffeb')
    end
    # A comet follows a diagonal arc over the animal.
    x=boundary-94
    y=398+118*sin(t*10.91)
    27.times do |j|
      len=359+113*cos(j*85.6)
      pts=samples(37) do |u|
        [x+len*u,y+149*u-66*sin(u*PI)+u*76*sin(j*71+u*6+18*t)]
      end
      path(pts,linear(x,y,x+len,y,alpha('ffe0a1',0.57),alpha('ff9655',0)),1.73)
    end
    77.times do |i|
      f=(t*3.23+0.627*i)%1
      x0=x+468*f
      y0=y+139*f+157*f*sin(i+17*t)
      disk(x0,y0,3.6-2*f,alpha('f7eaa8',1-f))
    end
    glint(x,y,171,'ffdd82',1,0.33)
    soften(x,y,114,'fca540',0.67)
    disk(x,y,11,'fffff4')
  end

  def scene(t,_cycle)
    once(:atlas){chart}
    spine(t)
    boundary=3033-3653*t
    layer(0) do
      paste(2)
      at(800,450,-0.15+0.21*t,1.2) do
        translate(-800,-450)
        paste(1)
      end
      @points.each_with_index do |(u,v,r,a),i|
        x=u-144*t+(r-1)*sin(t*3+a)*31
        y=v+42*t
        brightness=0.63+0.33*cos(18*t+a)
        disk(x,y,r,alpha(i.even? ? 'fae9bb' : 'b8e6ff',brightness))
        glint(x,y,r*9,'c9ddfb',brightness,0.43) if i%24==0
      end
      9.times do |j|
        a=j*TAU/9+0.28*t
        x=797+786*cos(a)
        y=450+371*sin(a)
        case j%3
        when 0
          disk(x,y,24,radial(x-8,y-9,36,'ffdfa5','aa7149','241934'),AURUM,2.1)
          ring(x,y,33,0,TAU,alpha(AURUM,0.64),1.3)
          oval(x,y,52,12,nil,AURUM,1.7,a+0.3)
        when 1
          disk(x,y,21,AURUM)
          disk(x+8,y-4,18,'090e27')
          ring(x,y,26,0,TAU,alpha(AURUM,0.61),1.3)
        else
          star(x,y,27,0.56,12,'914a37',AURUM,2.2,a)
          disk(x,y,17,'f4c17a')
          ring(x,y,41,0,TAU,alpha(AURUM,0.61),1.3)
        end
      end
    end
    layer(3){engrave(t)}
    layer(4){stars(boundary,t)}
    blur(3,5,11,2)
    shader(7) do |s|
      x,y=s.xy
      n=s.map(0)-0.5
      fine=s.map(1)-0.5
      paper=s.map(2)-0.5
      delta=x+0.27*y+168*n+47*fine-boundary
      transition=delta.smoothstep(-142,96)
      flare=(1-delta.abs/131).sat
      edge=s.pixel(3,3)
      phosphor=s.pixel(5,3)-edge
      stars=s.rgb(4)
      full=s.rgb(3)
      backing=s.rgb
      spark=s.pixel(4,3)
      shade=1.08-(x-800).sq*0.00000035-(y-448).sq*0.00000074
      sheen=s.grad(3,1,1).abs*(0.37*transition+0.09)
      backing.map.with_index do |bg,j|
        print=full[j]
        solid=bg*(1-edge)+print
        astral=bg*(1-edge*0.64)+print*[0.29,0.57,0.87][j]+sheen
        light=(phosphor.max(0)*(0.44+0.39*transition)+flare*edge*0.23)*[0.62,0.92,1][j]
        active=transition.mix(1,flare)
        plate=solid.mix(astral,transition)+light
        (plate*(1-spark*active)+stars[j]*active)*shade*(1+0.13*paper)+0.041*s.grain
      end
    end
    7
  end
end
