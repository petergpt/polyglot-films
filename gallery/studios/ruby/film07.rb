# frozen_string_literal: true
# A walnut cabinet set with a mechanical eclipse dial.
class Atelier
  DARK='160e13'
  IVORY='fff1c0'
  GOLD='dca24d'
  BURNT='844221'
  def bronze(r,phase=0)
    x=r*cos(phase)
    y=r*sin(phase)
    linear(-x,-y,x,y,'65301c','c47936','f8d680','ac5d25','643216','f3b447','fae3a2','89512c')
  end
  def burr(x,y,r)
    disk(x,y,r+2.3,DARK)
    disk(x,y,r,radial(x-r*0.47,y-r*0.63,r*1.63,'fff7b8','dfa64d','422125'),GOLD,1)
    at(x,y,x+y*0.04){segment(-r*0.71,0,r*0.71,0,'482011',r*0.26)}
  end
  def gear(r,teeth,t,arms,pitch)
    at(0,0,t) do
      pts=teeth.times.flat_map do |j|
        [[-0.5,-0.03],[-0.31,-0.03],[-0.19,0.041],[0.19,0.041],[0.31,-0.03]].map do |phase,ratio|
          a=(j+phase)*TAU/teeth
          [r*(1+ratio)*cos(a),r*(1+ratio)*sin(a)]
        end
      end
      save do
        evenodd
        chain(pts);z
        circle(0,0,r*0.8)
        fill(bronze(r,pitch-t),true)
        stroke('411e13',2.1)
      end
      disk(0,0,r*0.857,nil,'72361a',3.6)
      disk(0,0,r*0.87,nil,'ffdc85',1.6)
      arms.times do |j|
        at(0,0,j*TAU/arms) do
          w=r*0.09
          shape(linear(-w,0,w,0,'512418','d1924a','805023','f8d785','643116'),'4c2916',2) do
            m(-w*1.1,0);l(-w*0.64,-r*0.66);l(-w*1.49,-r*0.82)
            l(w*1.49,-r*0.82);l(w*0.64,-r*0.66);l(w*1.1,0)
          end
          burr(0,-r*0.9,5)
        end
      end
      disk(0,0,r*0.31,bronze(r*0.31,0.9-t),DARK,3)
      disk(0,0,r*0.19,'5e321a',IVORY,1.8)
      burr(0,0,r*0.14)
    end
  end

  def frame_wood
    paint(linear(0,0,1700,700,'291116','663022','220d0c','451d12','210c11'))
    at(800,450) do
      (-5..5).each do |j|
        (-3..3).each do |k|
          at(j*181,k*181,PI*0.25) do
            r=64
            c=[%w[72371a b36636],%w[35151a 71351e]][(j+k)%2]
            box(-r,-r,2*r,2*r,linear(-r,-r,r,r,*c),'2f1211',5)
            box(-r+7,-r+7,2*r-14,2*r-14,nil,'b47735',2.5)
            box(-r+15,-r+15,2*r-30,2*r-30,nil,'512118',4.2)
            star(0,0,44,0.55,8,'4c1d19','af6036',2.5)
            star(0,0,27,0.55,8,'db8f4f',DARK,2.1,PI/8)
            disk(0,0,9,'533424',GOLD,1.5)
          end
        end
      end
    end
  end

  def panel(x,y,k,a,t)
    at(x,y,a,k) do
      disk(0,0,236,'421814','d58535',4)
      disk(0,0,225,'1b1114','582e1b',9)
      disk(0,0,212,'170e11',GOLD,2)
      48.times do |j|
        u=j*TAU/48
        segment(*coords(0,0,211,u),*coords(0,0,225,u),j%4==0 ? GOLD : '7e4f2b',j%4==0 ? 4 : 2)
      end
      # Equal pinions fit on four pitch circles. A half-tooth offset
      # alternates around the square so neighbouring teeth interleave.
      [[87,87],[-87,87],[-87,-87],[87,-87]].each_with_index do |(x,y),j|
        at(x,y) do
          gear(86,28,j.odd? ? PI/28-t : t,5+j,0.2)
          if j.even?
            disk(0,0,41,bronze(43,t*0.33),DARK,3)
            disk(0,0,29,'351520',IVORY,2)
            disk(0,0,20,radial(-6,-10,28,'f7a851','a11d15','2a0b1a'),DARK,2)
            disk(-6,-10,4,'fff3c4')
          end
        end
      end
      # Inlaid bridge with three screw heads.
      at(-1,1,0.17) do
        shape(bronze(214,-0.61),DARK,3) do
          m(-216,-23);c(-106,7,17,-67,94,-19);l(216,-16);l(216,23)
          c(112,11,79,56,41,26);c(-18,-6,-91,42,-216,19)
        end
        curve('743b1f',2.8,-187,-11,-57,-5,3,-47,152,-8)
        curve('ffe2a0',1.5,-185,-14,-60,-8,3,-51,148,-10)
        [-182,63,186].each{|u|burr(u,0,11)}
      end
      disk(0,0,235,nil,bronze(232,0.55),8)
    end
  end

  def gilded_face(t)
    disk(0,0,172,'643320','e6a447',9)
    disk(0,0,160,radial(-56,-91,262,'fff3ab','ecac3f','9a4d23'),'5a2f13',4)
    disk(0,0,147,nil,'ffe387',2)
    [-1,1].each do |s|
      at(0,-2,0,s,1) do
        # Curved eyebrows, the cheeks and the stepped edge of the eyelids.
        shape('8b4920') do
          m(9,-42);c(27,-62,86,-73,108,-32)
          c(70,-59,36,-38,9,-37)
        end
        curve(IVORY,3.8,17,-57,52,-78,99,-59,111,-42)
        f=0.22+0.78*smooth(0.028,0.185,t)*smooth(0.98,0.91,t)
        at(57,-17,0,1,f) do
          shape('f7d888','863c1c',3.6) do
            m(-37,0)
            c(-16,-32,18,-29,42,-8)
            c(11,18,-19,17,-37,0)
          end
          look=s*(-8+15*smooth(0.34,0.77,t))
          disk(look,-5,15.7,'763d1c',DARK,3.5)
          disk(look,-7,8.1,DARK)
          disk(look-4*s,-12,4.1,IVORY)
          curve('542c1b',4,-37,0,-16,-32,18,-29,42,-8)
        end
        curve('b7672b',2,33,4,59,18,91,7,104,-9)
        curve('ffe8a5',3,44,13,75,24,99,6,111,-4)
        shape('b3622d') do
          m(6,37);c(32,35,19,19,9,-18);c(8,8,39,32,21,39)
        end
        curve('fff0ad',2.3,17,28,22,25,21,20,15,9)
        12.times do |j|
          arc(80,45,13+2.4*j,-0.17,1.97)
          stroke(alpha('914525',0.46),1.5)
        end
      end
    end
    shape('96421e') do
      m(-52,73);c(-32,75,-13,60,0,69);c(24,63,29,72,52,73)
      c(23,81,18,94,-3,93);c(-29,93,-36,73,-52,73)
    end
    curve('47201b',2.4,-49,74,-29,73,-9,87,51,73)
    curve(IVORY,3.2,-23,91,-11,97,9,103,24,91)
    curve('8b491f',2.3,-21,114,-4,108,14,110,21,117)
    star(0,-107,19,0.27,8,'ae561f',IVORY,1.4)
  end

  def astral(t)
    disk(0,0,341,radial(-43,-66,430,'21445a','112434','080a19'),DARK,7.5)
    rng=Random.new(91)
    at(0,0,0.32*t) do
      219.times do |i|
        a=rng.rand*TAU
        rr=172+147*rng.rand
        p=coords(0,0,rr,a)
        if i%13==0
          star(*p,4+rng.rand*12,0.29,4,'fcdf8f',nil,1,a)
        else
          disk(*p,rng.rand*2.7,'e0d297')
        end
      end
    end
    at(0,0,t*1.8) do
      32.times do |i|
        at(0,0,i*TAU/32) do
          len=251+35*(i%2)+16*cos(t*8.2+0.785*i)
          if i.odd?
            shape(linear(-17,0,18,0,'9b4a1f','fee396','b96926'),DARK,2.4) do
              m(-15,-154);c(-43,-205,6,-228,0,-len)
              c(38,-232,3,-207,18,-154)
            end
            curve(BURNT,2.5,-3,-176,-28,-214,23,-246,0,-len)
          else
            polygon([[-18,-151],[0,-len],[21,-151]],'edac4a',DARK,2.1)
            polygon([[0,-len],[0,-151],[21,-151]],'9f5125')
          end
        end
      end
    end
    gilded_face(t)
  end
  def orbit_ring(t)
    dark_center='1a1115'
    # Lapped annuli are counter-rotated by the escapement.
    [[458,39,0.0],[416,28,t*0.73],[382,42,-t*0.61]].each_with_index do |(r,w,a),j|
      at(0,0,a) do
        disk(0,0,r,nil,dark_center,w+11)
        disk(0,0,r,nil,bronze(r,0.59-a),w+6)
        disk(0,0,r,nil,j==2 ? '5b2c20' : '273339',w-3)
        count=[90,180,24][j]
        count.times do |i|
          at(0,0,TAU*i/count) do
            case j
            when 0
              polygon([[-13,-r],[0,-r-14],[13,-r],[0,-r+14]],GOLD,'512317',2.1)
              disk(0,-r,4.65,i%5==0 ? '3ebcac' : 'b04622',IVORY,1.6)
            when 1
              segment(0,-r+w*0.48,0,-r+(i%5==0 ? -12 : -1),GOLD,i%5==0 ? 4 : 1.8)
            when 2
              disk(0,-r,18,bronze(32,i*0.83),DARK,3)
              disk(0,-r,13,'0e1b28')
              star(0,-r,11,0.44,4+i%5,'dbb261',nil,1,0.1*i)
              curve(GOLD,3,23,-r,42,-r-29,46,-r+13,74,-r)
              curve('d58234',2.2,24,-r+4,47,-r+27,59,-r-7,74,-r+4)
              disk(50,-r,3.7,IVORY)
            end
          end
        end
      end
    end
    disk(0,0,343,nil,bronze(367,0.8),9)
    disk(0,0,333,nil,GOLD,2)
    12.times do |i|
      at(0,0,TAU*i/12) do
        burr(0,-483,9)
        star(0,-322,11,0.29,4,IVORY)
      end
    end
  end

  def lune(t,a)
    at(0,409,a) do
      # A blued-steel cam and a hammered dark moon, highlighted along one edge.
      shape(bronze(83,0.78-a),'361d18',4) do
        m(-44,7);l(-26,-64);l(-15,-218);l(-58,-327)
        l(58,-327);l(15,-218);l(26,-64);l(44,7)
      end
      segment(0,-29,0,-274,'51271b',11)
      segment(3,-29,3,-269,'ffdc74',2)
      burr(0,-95,8)
      at(0,-409) do
        disk(0,0,172,'1b131b','8e542c',5)
        disk(0,0,166,radial(143,-65,295,'92afba','405067','0d1424','050914'),'f7dda0',2)
        rng=Random.new(61)
        91.times do
          theta=rng.rand*TAU
          r=sqrt(rng.rand)*138
          x,y=coords(0,0,r,theta)
          rad=1+17*rng.rand**2
          disk(x,y,rad,alpha('040b19',0.34))
          ring(x,y,rad,0.34,2.48,alpha('738ba0',0.38),rad*0.13+0.7)
        end
        shape('cfbe8e') do
          m(32,-154);c(185,-129,206,106,21,151)
          c(142,104,158,-92,32,-154)
        end
        ring(0,0,161,-0.98,1,'fff3c5',4.6)
        ring(0,0,152,-0.55,0.32,'ffffe6',2)
      end
    end
    disk(0,410,49,bronze(93,0.91),DARK,4)
    disk(0,410,35,'251317',GOLD,2)
    burr(0,410,24)
  end
  def scene(t,_cycle)
    once(:veneer) do
      noise(0,20,4,0.6,712,13,0.26)
      noise(1,105,4,0.61,286,1.5,0.2)
      noise(2,5,3,0.56,466,0.74,0.49)
      layer(3){frame_wood}
    end
    near=smooth(-0.06,0.62,t)
    leave=smooth(0.65,1.1,t)
    angle=-1.133+near*1.133+leave*0.994
    night=smooth(-0.174,0.0,angle)*smooth(0.15,0.0,angle)
    zoom=0.90+0.172*smooth(-0.1,0.9,t)
    cx=803+42*cos(t*PI)
    cy=433+38*sin(PI*t)
    camera=lambda do |&b|
      at(cx,cy,-0.082+0.123*t,zoom,zoom*(0.89+0.079*t),&b)
    end
    layer(0) do
      paint(DARK)
      paste(3)
      camera.call do
        [1,-1].each do |side|
          at(0,0,0,side,1) do
            panel(641,254,1.17,0.7,side*6.1*t)
            panel(650,-236,0.97,-0.53,-side*5.4*t)
            at(510,8){gear(143,42,t*4.22,9,0.73)}
            12.times do |j|
              at(471,12,TAU*j/12) do
                shape('503320',GOLD,2.5) do
                  m(0,0);c(-4,-46,-49,-71,-9,-120)
                  c(35,-49,21,-32,0,0)
                end
                curve('efbe72',2,0,0,-3,-24,10,-71,-10,-118)
              end
            end
          end
        end
        disk(0,0,510,bronze(502,0.45),DARK,13)
        disk(0,0,491,'321c16','170a0d',3)
        astral(t)
        orbit_ring(t)
      end
    end
    layer(1){camera.call{lune(t,angle)}}
    blur(1,2,9.0,1)
    layer(0,false) do
      mask(2,alpha('030818',0.91),-12,20)
      paste(1)
      camera.call do
        blend(:screen) do
          save do
            evenodd
            rect(-480,-480,960,960)
            circle(409*sin(angle),409-409*cos(angle),171)
            clip
            ring(0,0,177,0,TAU,alpha('ffb644',0.79*night),5.5)
          102.times do |j|
            x,y=coords(0,0,174,TAU*j/102)
            r=39+12*sin(13*j+12*t)
            soften(x,y,r,'ffc45b',night*0.31)
          end
          end
          x,y=coords(0,0,175,6*t+0.69)
          glint(x,y,139,'fff8d4',night,0.7)
          26.times do |j|
            x,y=coords(0,0,382,TAU*j/26-t*0.61)
            k=clamp(sin(29*t+j*2.16))**14
            glint(x,y,28,'fff4b1',k*0.82,0.58)
          end
        end
      end
    end
    shader(4) do |s|
      x,y=s.xy
      grain=s.map(0)-0.5
      n=s.map(1)-0.5
      fine=s.map(2)-0.5
      woodgrain=((x*0.31+y*0.11+12*n+7*grain).sin*0.071+0.39*grain)
      l=s.pixel(0)
      brass=l.smoothstep(0.34,0.78)
      relief=s.grad(0,1,2)
      sweep=(1-((x+y*0.64-2030*t+n*136)/298.0).abs).sat
      illuminate=0.96+0.17*n+0.081*fine-0.24*night+0.41*sweep.sq
      vig=(x-835).sq*0.00000049+(y-421).sq*0.00000053
      lit=illuminate+woodgrain*(1-brass)*0.74-vig
      glint=(brass*(fine*0.13+sweep*0.27)+s.grain*0.045-relief*0.31)
      s.rgb.map.with_index{|c,j|c*lit+glint*[1,0.95,0.76][j]}
    end
    4
  end
end
