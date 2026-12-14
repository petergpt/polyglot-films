# frozen_string_literal: true
# A six-leaf folding screen. All of the painting, including the moving
# swallows, is painted in a single coordinate system before folding.
class Atelier
  INK='19181b'
  WATER='173b43'
  LEAF='caa056'

  def interior
    layer(6) do
      paint(linear(0,0,0,900,'100f10','19211e','111214','110e10'))
      12.times do |j|
        x=j*161-81
        box(x,56,136,664,linear(x,0,x+123,0,'23191a','544537','34221d'),'110d11',8)
        10.times do |k|
          box(x+3,60+k*66,130,59,nil,'211719',4)
        end
        segment(x+66,55,x+66,724,'191013',5)
      end
      box(0,720,1600,56,'151113')
      box(0,782,1600,118,linear(0,782,0,900,'231a18','332622','1a1313'))
      22.times do |j|
        segment(-130+j*91,782,(j-10)*216+797,900,'110d0e',3)
      end
      4.times{|i| segment(0,781+14*i**1.78,1600,781+14*i**1.78,'120f0f',3)}
      paint(radial(800,468,999,alpha('120c08',0.05),alpha('050408',0.77)))
    end
  end

  def plum_bough(a,b,c0,d,r,twig,red,rng)
    # The bark is many tapered ribbons of pigment broken up by lichen.
    n=twig ? 31 : 97
    pts=samples(n){|f|bez(a,b,c0,d,f)}
    rows=pts.each_with_index.map do |(x,y),j|
      u,v=pts[[j-1,0].max],pts[[j+1,n].min]
      angle=atan2(v[1]-u[1],v[0]-u[0])+0.09*sin(j*2.28)
      w=r*((1-j.to_f/n)**1.18+0.025)*(1.0+0.069*sin(j*0.49)+0.08*rng.rand)
      [x,y,-w*sin(angle),w*cos(angle)]
    end
    painter=lambda do |v,amp,offset|
      rows.map.with_index do |(x,y,dx,dy),i|
        w=v+amp*sin(i*0.39+offset)*sin(i*0.12+offset)
        [x+dx*w,y+dy*w]
      end
    end
    polygon(painter.call(1,0,1)+painter.call(-1,0,1).reverse,INK,INK,1.2)
    (twig ? 2 : 27).times do |i|
      u=rng.rand*1.8-0.9
      a1=painter.call(u,0.16,i)
      b1=painter.call(u+0.061,0.073,i+4)
      col=['41312a','1e2725','734c36','74613c','4f583d'][i%5]
      polygon(a1+b1.reverse,alpha(col,0.67))
    end
    unless twig
      91.times do |j|
        x,y,dx,dy=rows[rng.rand(rows.length)]
        u=0.88*cos(j*43)
        rad=(0.043+rng.rand*0.035)*Math.hypot(dx,dy)
        disk(x+u*dx,y+u*dy,rad,alpha(j.even? ? '8b9f73' : '628366',0.62))
      end
    end
    segments=twig ? [0.33,0.71,0.96] : [0.62,0.81,0.9,0.96]
    segments.each do |u|
      x,y,dx,dy=rows[(u*n).round]
      (u<0.8 ? 2 : 3).times do |j|
        x0=x+21*cos(2.23*j)+dx*0.48
        y0=y+21*sin(2.23*j)+dy*0.48
        segment(x,y,x0,y0,INK,2.9)
        @buds<<[x0,y0,(0.42+0.52*rng.rand)*(twig ? 1 : 1.1),rng.rand*TAU,red,rng.rand]
      end
    end
  end

  def screen_paint
    interior
    noise(0,31,5,0.55,971)
    noise(1,5.2,3,0.52,241,1.53,0.51)
    @buds=[]
    rng=Random.new(107)
    layer(3) do
      paint(linear(0,0,0,900,'b77a3b','e5c775','d8a748','a76224'))
      10.times do |j|
        17.times do |i|
          box(i*101-15,j*102-32,101.6,102.4,
            alpha(rng.rand>0.51 ? 'ffef99' : '733a1a',0.09*rng.rand),
            alpha('ffe49b',0.28),1.4)
        end
      end
      disk(1107,292,206,linear(972,162,1101,472,'ee4826','dc2515','8e1516'))
      12.times do |k|
        x=rng.rand*1032
        y=104+rng.rand*420
        segment(x,y,x+315+rng.rand*420,y,alpha('f6d57b',0.57),rng.rand*8.1)
      end
      # Long horizontal bars of gilded mist.
      8.times do |j|
        x=rng.rand*1322
        y=172+rng.rand*307
        4.times do |k|
          w=68+rng.rand*197
          segment(x+k*57,y+11*k,x+w+k*57,y+11*k,alpha('ffe49b',0.53),11)
        end
      end
      # Pushed pools of ink and mineral pigment in a band of water.
      shape(linear(0,493,0,910,'5f886d',WATER,'142930'),'0e393b',3) do
        m(-30,402)
        c(263,291,645,650,931,532)
        c(1127,467,1431,517,1640,375)
        l(1640,951);l(-30,951)
      end
      [0.2,0.47,0.83].each do |k|
        y=525+290*k
        curve(alpha('739c73',0.32),83,-47,y-134,319,y-259,902,y+218,1629,y-156)
      end
      180.times do |i|
        x=rng.rand*1677-28
        y=606+rng.rand*305
        l=37+153*rng.rand
        curve(alpha('c6c185',0.48),0.8+rng.rand*2.4,x,y,x+l*0.3,y-8,x+l*0.49,y+6,x+l,y)
      end
      8.times do |i|
        x=128+i*209
        y=762+77*cos(2*i)
        at(x,y,0,1,0.27) do
          7.times{|k|ring(0,0,34+k*14,-1.63+k*0.12,3.69+k*0.1,alpha('e1cd82',0.5),2.8)}
        end
      end
    end
    layer(4) do
      # Major limbs, then sprays of flower buds on fine lateral twigs.
      [
        [[-95,777],[224,847],[211,379],[786,219],153,false],
        [[-89,754],[96,597],[21,152],[365,-42],77,false],
        [[158,620],[418,621],[518,393],[779,575],36,false],
        [[309,438],[471,286],[337,189],[539,67],46,false],
        [[99,372],[206,187],[303,292],[352,108],31,false],
        [[1517,986],[1089,888],[1517,376],[1690,329],127,true],
        [[1395,712],[1258,624],[1002,786],[935,479],48,true],
        [[1313,788],[1121,868],[997,711],[679,807],23,true],
        [[1686,-7],[1597,200],[1315,149],[1392,421],49,true],
        [[1583,112],[1522,127],[1431,45],[1323,8],26,true]
      ].each do |a,b,q,d,r,red|
        plum_bough(a,b,q,d,r,false,red,rng)
        5.times do |j|
          u=0.22+rng.rand*0.72
          x,y=bez(a,b,q,d,u)
          angle=(j.even? ? -0.98 : 0.54)+rng.rand*0.78
          angle=PI-angle if red
          len=111+rng.rand*114
          u=coords(x,y,len,angle)
          v=coords(x,y,len*0.41,angle+0.41)
          q0=coords(x,y,len*0.67,angle-0.31)
          plum_bough([x,y],v,q0,u,r*0.072+3,true,red,rng)
        end
      end
    end
    available=[]
    @buds.select! do |x,y,k,*_|
      free=x>-41 && x<1641 && y>-42 && y<941
      free &&= available.none?{|u,v,h| (x-u)**2+(y-v)**2<((k+h)*14.7)**2 }
      available<<[x,y,k] if free
      free
    end
  end

  def flower(x,y,k,a,red,f,t)
    onset=(red ? 0.271+(1520-x)*0.00041 : 0.08+x*0.00042)+f*0.22
    open=smooth(onset,onset+0.157,t)
    crown=red ? 'bb2120' : 'fff9db'
    margin=red ? '671318' : 'b6814d'
    at(x,y,a+0.095*sin(8*t+x),k*(0.39+0.68*open),k*(0.39+0.68*open)*(0.83+0.18*f)) do
      if open<=0.01
        oval(0,0,14,19,crown,margin,2.4)
        line(INK,2.3){m(-14,3);l(0,16);l(12,7)}
      else
        5.times do |i|
          at(0,0,i*TAU/5+0.023*cos(i+a),1,1+0.088*sin(i*2+a)) do
            shape(linear(0,3,0,-29,red ? '761218' : 'ffac77',crown),margin,1.25) do
              m(0,0)
              r=2+13*open
              c(-r,-7,-r-3,-27,-5,-31)
              c(0,-32,0,-28,4,-31)
              c(r+2,-29,r+6,-11,0,0)
            end
          end
        end
        disk(0,0,5,'a73c20')
        if k>0.54
          11.times do |j|
            p=coords(0,0,12+2*cos(j*8),TAU*j/11)
            segment(0,0,*p,red ? 'ffda6b' : '935133',1.25)
            disk(*p,1.76,red ? 'ffec9c' : 'c6711c')
          end
        end
      end
    end
  end

  def swallow(x,y,a,flap,k)
    at(x,y,a,k) do
      # Shifts in projected span and sweep leave the wingtip trailing.
      [-1,1].each do |s|
        at(0,0,0,1,s*(0.28+0.7*flap)) do
          shape(INK,'312728',1.4) do
            m(28,3)
            c(15,-77,-34,-95,-123,-133)
            c(-82,-92,-62,-68,-63,-34)
            c(-64,-12,-27,-9,-17,1)
          end
          4.times do |j|
            curve(alpha('968063',0.72),1.9,-38+j*8,-24,-54+j*9,-91,-87,-85,-116,-127)
          end
        end
      end
      shape(INK) do
        m(43,0);c(28,-24,-10,-22,-52,-6)
        l(-158,-37);l(-81,-3);l(-155,37);l(-51,7)
        c(-11,24,36,29,43,0)
      end
      disk(37,-1,17,INK)
      polygon([[45,-6],[73,-1],[49,5]],INK)
      disk(41,-4,3,'f5d17e')
      curve('f1dfac',7,-25,10,-3,18,12,11,26,9)
      curve('a42a21',7,28,11,34,11,39,10,45,7)
    end
  end

  def scene(t,_cycle)
    once(:painted){screen_paint}
    layer do
      paste(3)
      paste(4)
      @buds.each{|b|flower(*b,t)}
      2.times do |j|
        u=t*1.34-0.091-j*0.132
        x=-117+1873*u
        y=455-272*sin(u*3.14)+159*j+58*sin(10*u+0.78*j)
        a=atan2(-855*cos(u*3.14)+580*cos(10*u+0.78*j),1873)
        swallow(x,y,a,0.57+0.51*sin(49*t-j),1.03-0.33*j)
      end
      178.times do |i|
        f=(t*1.04+i*0.371)%1
        x=(i*363.741+f*777+59*cos(i+f*11))%1797-96
        y=1076*f-88+32*sin(f*13-i)
        a=6*t+i
        k=i<94 ? 1 : smooth(0.49,0.91,t)
        next if k<0.02
        oval(x,y,(5.7+4.6*cos(a))*k,4.6*k,i%3==1 ? 'c12a1c' : 'fff3dd',nil,1,a)
      end
      box(8,8,1584,884,nil,'120f10',21)
      box(20,20,1560,860,nil,'764929',10)
      box(26,26,1548,848,nil,'f7c966',3.1)
      [26,1574].each do |u|
        [26,874].each do |v|
          at(u,v,0,u>800 ? -1 : 1,v>450 ? -1 : 1) do
            polygon([[-21,-21],[86,-21],[59,2],[3,3],[3,45],[-21,79]],'cca157','693716',3)
            [0,19,38,57].each{|j|disk(-10+j,-10,3.2,INK)}
          end
        end
      end
    end
    # Inverse perspective. The reciprocal depth is linear between screen
    # hinges, the painted horizontal coordinate is a ratio of two lines.
    spread=smooth(-0.05,0.58,t)
    approach=smooth(0.28,1.23,t)
    depth=0.213-0.148*spread
    width=165+83*spread+58*approach
    scale=0.886+0.043*spread+0.242*approach
    shader(7) do |s|
      x,y=s.xy
      z=(x-800)/width+3
      p=z.frac
      odd=(z.floor*0.5).frac*2
      groove=odd.mix(1-odd,p)
      ratio=1-depth*groove
      u=(z.floor+p*(1-depth*(1-odd))/ratio)*(1600.0/6)
      v=(y-448)/(ratio*scale)+450
      paper=s.rgb(0,u,v)
      n=s.map(0,u,v)-0.5
      fine=s.map(1,u,v)-0.5
      gold=(paper[1]-paper[2]).smoothstep(0.12,0.32)
      grazing=(1-((x+0.32*y-2571*t+233+odd*211)*0.00157+n*0.23).abs).sat
      light=(0.99+(odd-0.5)*(0.43-spread*0.15)-groove*0.16+0.19*n+0.16*fine)
      shine=gold*(0.31*grazing+0.093*fine)
      hinge=1-0.77*((p-0.5).abs*width).smoothstep(width*0.5-2.1,width*0.5-0.71)
      edge=(800-(u-800).abs).min(450-(v-450).abs)
      coverage=edge.smoothstep(-0.57,0.65)
      contact=(edge/58+1).sat
      room=s.rgb(6).map{|q|q*(1-contact*0.81)}
      shaded=s.grain*0.043
      paper.map.with_index do |val,j|
        lit=(val*light+shine*[1,0.94,0.61][j])*hinge
        room[j].mix(lit,coverage)+shaded
      end
    end
    7
  end
end
