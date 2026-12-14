# frozen_string_literal: true
# An Art Deco railway lithograph, printed in five inks.
class Atelier
  BLACK='071a2b'
  INK='11354a'
  ICE='a2d7ce'
  SUN='ffe09f'
  RED='d32e22'
  def metropolis(t)
    paint(linear(0,0,0,527,'19405c','408699','e3ad64','ffe4a3'))
    at(1285-297*t,153+23*t) do
      35.times do |j|
        at(0,0,j*TAU/35-0.17*t) do
          polygon([[0,-163],[33,-1013],[-37,-1013]],alpha(SUN,0.14))
        end
      end
      disk(0,0,149,linear(0,-189,0,168,'fff5c0','ffd073','f28139'))
      5.times{|j|box(-113,76+15*j,226,2+j*0.62,alpha('d65f32',0.5))}
    end
    16.times do |j|
      x=(223*j-186*t)%2071-373
      y=91+sin(4.34*j)*84
      curve(alpha(SUN,0.56),3+j%4,x,y,x+71,y-6,x+173,y+3,x+370,y-8)
    end
    3.times do |layer|
      rng=Random.new(553+layer)
      w=54+34*layer
      span=1600+w*4
      count=span/w+1
      count.times do |i|
        x=(i*w*1.0-t*(151+148*layer))%span-w*1.7
        h=64+rng.rand*198
        h+=(i%6==1 ? 159 : 0) if layer==0
        top=454+90*layer-h
        side=[0.18,0.33,0.51][layer]
        base=mix('7ca4a2',INK,side+rng.rand*0.32)
        lit=mix(base,'f5b669',0.27)
        if i%4==3
          at(x,top,0,w/111.0) do
            segment(53,-121,53,81,base,5)
            [1,2,3].each do |k|
              box(50-k*11,-83+31*k,22*k,66,base)
              box(50-k*11,-83+31*k,22*k,4,SUN)
            end
            disk(53,-119,4,SUN)
          end
        end
        box(x,top,w+1,h+390,base)
        box(x,top,w*0.24,h+390,lit)
        box(x,top,w,4,alpha(SUN,0.68))
        ((h/18).floor).times do |r|
          4.times do |j|
            x1=x+(0.28+j*0.182)*w
            col=rng.rand>0.75 ? alpha(SUN,0.81) : alpha(BLACK,0.46)
            box(x1,top+11+17*r,w*0.081,10,col) if top+17*r<660
          end
        end
      end
    end
    # Two monumental piers pull through frame behind the locomotive.
    4.times do |i|
      x=(1183*i-1699*t)%4732-910
      at(x,378) do
        polygon([[-119,688],[-69,-427],[32,-427],[81,688]],'123148')
        polygon([[-119,362],[-69,-427],[-51,-427],[-82,362]],'397082')
        polygon([[32,-427],[1166,-341],[1166,-305],[38,-373]],'0a243a')
        polygon([[44,-257],[276,-385],[335,-357],[31,-184]],'0a243a')
        segment(32,-199,317,-361,'64a6ad',5)
        19.times{|j|disk(-26,-372+j*37,4.2,'3c7080')}
      end
    end
  end

  def rails(t)
    p=@project
    road=samples(41){|v|p.call(-620,256,5130*v-731)}+samples(41){|v|p.call(760,256,4399-5130*v)}
    polygon(road,'152439')
    box(0,720,1600,210,'152439')
    58.times do |j|
      z=125*((j-t*31)%58)-742
      between=lambda{|dz|p.call(-317,256,z+dz)}
      polygon([between.call(-16),between.call(16),p.call(285,256,z+16),p.call(285,256,z-16)],j.even? ? '354657' : '58626a')
    end
    [-214,-143,143].each do |x|
      polygon(samples(41){|v|p.call(x-11,239,5300*v-710)}+samples(41){|v|p.call(x+14,239,4590-5300*v)},INK)
      polygon(samples(41){|v|p.call(x-4,234,5300*v-710)}+samples(41){|v|p.call(x+2,234,4590-5300*v)},'e2c38e')
    end
    # Conduits in the near parapet move much faster than the skyline.
    6.times do |i|
      y=862+31*i
      polygon([[-40,y-186],[1657,y+43],[1701,y+117],[-34,y-145]],i.even? ? BLACK : INK)
      segment(0,y-164,1654,y+86,ICE,2)
    end
  end

  def coaches(t)
    p=@project
    5.downto(1) do |j|
      z=803+665*(j-1)
      u=z+631
      polygon([p.call(-130,-88,u-30),p.call(-130,-88,u+43),p.call(-130,187,u+43),p.call(-130,187,u-30)],BLACK)
      hull=[p.call(-156,-82,z),p.call(-128,-137,z),p.call(-128,-137,u),p.call(-156,-82,u),p.call(-156,192,u),p.call(-156,192,z)]
      polygon(hull,'6b2028',BLACK,3.5)
      [[-126,-87,SUN],[-87,43,INK],[52,68,SUN],[73,107,RED],[121,171,BLACK]].each do |y0,y1,col|
        polygon([p.call(-158,y0,z),p.call(-158,y0,u),p.call(-158,y1,u),p.call(-158,y1,z)],col)
      end
      8.times do |i|
        q=z+19+75*i
        c=(i+j)%3==0 ? 'e29f48' : SUN
        polygon([p.call(-159,-49,q),p.call(-159,-49,q+54),p.call(-159,7,q+54),p.call(-159,7,q)],c)
      end
    end
  end

  def wheel(z,r,t)
    p=@project
    a=t*4010/r
    project=lambda do |rad,q|
      p.call(-143,232-r+rad*sin(q),z+rad*cos(q))
    end
    [r,r*0.83,r*0.6].each_with_index do |rr,i|
      polygon(samples(31){|u|project.call(rr,TAU*u)},[BLACK,'6d7777',BLACK][i],i==1 ? SUN : BLACK,3)
    end
    9.times do |i|
      v=a+TAU*i/9
      segment(*project.call(0,0),*project.call(r*0.65,v),'7e6353',4.5)
    end
    polygon(samples(13){|u|project.call(r*0.22,TAU*u)},SUN)
    project.call(r*0.44,a)
  end

  def liner(t)
    p=@project
    # A continuous strip can run from the rear to either cheek of the nose.
    band=lambda do |y,extra=0|
      side=[p.call(-159-extra,y,821),p.call(-159-extra,y,0)]
      curve=samples(48) do |v|
        a=PI*v
        p.call(-(159+extra)*cos(a),y,-(142+extra)*sin(a))
      end
      side+curve[0..curve.each_index.max_by{|i|curve[i][0]}]
    end
    ribbon=lambda do |a,b,col,extra=0|
      polygon(band.call(a,extra)+band.call(b,extra).reverse,col)
    end
    polygon([p.call(-132,213,0),p.call(-149,213,814),p.call(130,213,815),p.call(149,213,0)],BLACK)
    crank=[127,303,479,655].map{|z|wheel(z,85,t)}
    path(crank,BLACK,21)
    path(crank,'958b75',10)
    crank.each{|x,y|disk(x,y,6.5,RED,SUN,2)}
    grad=linear(*p.call(-160,-96,672),*p.call(90,105,-96),'7f1828','b32128','f73c1c','b01b20')
    ribbon.call(-81,141,grad)
    # Roof rolls continuously into the curved bow.
    rings=21.times.map do |i|
      a=PI*0.5*i/20
      rx=158*cos(a)
      ry=142*cos(a)
      y=-79-113*sin(a)
      arc=samples(61){|v|[-rx*cos(PI*v),y,-ry*sin(PI*v)]}
      visible=arc.each_index.max_by{|q|p.call(*arc[q])[0]}
      [[-rx,y,820],[-rx,y,0]]+arc[0..visible]
    end
    rings.each_cons(2).with_index do |(a,b),j|
      c=mix('51252a','e94526',0.17+0.71*sin(j*0.182+0.23))
      polygon((a+b.reverse).map{|point|p.call(*point)},c,c,1.1)
    end
    # Distinctive side vents and a raked windshield.
    17.times do |i|
      z=301+29*i
      polygon([p.call(-160,-69,z),p.call(-160,-69,z+17),p.call(-160,-22,z+17),p.call(-160,-22,z)],BLACK)
      segment(*p.call(-160,-67,z),*p.call(-160,-23,z),'ff9854',1.9)
    end
    3.times do |i|
      z=45+82*i
      polygon([p.call(-157,-127,z+13),p.call(-157,-127,z+67),p.call(-161,-58,z+68),p.call(-161,-58,z)],INK,SUN,3)
      polygon([p.call(-157,-123,z+17),p.call(-157,-123,z+39),p.call(-161,-62,z+17)],'5999a0')
    end
    ribbon.call(-10,25,linear(*p.call(-131,0,500),*p.call(120,0,-34),'df975b','ffe0a3','fff6d7','945120'),1)
    ribbon.call(31,42,SUN,1)
    ribbon.call(46,51,SUN,1)
    ribbon.call(105,123,'d5bf8f')
    ribbon.call(126,163,BLACK)
    # Riveted fluting, roof gutter and geometric speed emblem.
    18.times do |i|
      z=51+i*43
      disk(*p.call(-161,96,z),1.68,SUN)
      disk(*p.call(-161,137,z),1.22,BLACK)
    end
    6.times do |j|
      y=67+5*j
      path([p.call(-161,y,313),p.call(-161,y,751)],j.even? ? '682028' : 'f6572c',1.9)
    end
    3.times do |i|
      r=48-11*i
      polygon(samples(27){|v|p.call(-162,8+r*sin(TAU*v),148+r*cos(TAU*v))},[BLACK,SUN,RED][i])
    end
    star(*p.call(-163,8,148),13,0.48,5,SUN,nil,1,0.21)
    # Hood and grille only cover the part visible to this camera.
    14.times do |i|
      pts=samples(21){|u|p.call(-149*cos(1.91*u),50+i*6.9,-151*sin(1.91*u))}
      path(pts,i.even? ? BLACK : '8c4d38',i.even? ? 7 : 2)
    end
    # Cast-steel frontal wing emblem, inset headlight and chromed bezel.
    f=lambda do |x,y|
      p.call(x,y,-154+0.003*x*x)
    end
    [-1,1].each do |side|
      3.times do |j|
        polygon([[0,0],[0,-15],[side*(133-16*j),-35],[side*(123-16*j),-21]].map{|x,y|f.call(x,y-14+j*15)},j==0 ? 'fff0bf' : SUN,BLACK,2)
      end
    end
    front=lambda{|x,y|p.call(x,y,-165)}
    [[67,BLACK],[58,'c7813c'],[56,INK],[45,'fff1b7'],[41,'d65425'],[34,'fbaf48'],[29,'fffee0']].each do |r,c|
      polygon(samples(43){|u|front.call(r*cos(TAU*u),-16+r*sin(TAU*u))},c)
    end
    # A stainless central spine and layered pilot.
    edge1=[[0,43,-166],[-14,95,-166],[-21,170,-168],[0,188,-179]]
    edge2=[[0,43,-166],[13,95,-166],[20,170,-168],[0,188,-179]]
    polygon(edge1.map{|q|p.call(*q)},ICE,BLACK,2)
    polygon(edge2.map{|q|p.call(*q)},'647982',BLACK,2)
    4.times do |j|
      y=164+12*j
      polygon([p.call(-133,y,18),p.call(0,y,-182),p.call(0,y+8,-182),p.call(-133,y+7,18)],j==0 ? 'ded4b4' : INK)
    end
    # The aerial transition at the very top of the bonnet.
    path([p.call(0,-193,780),p.call(0,-193,0),p.call(0,-174,-85),p.call(0,-92,-152)],SUN,4.4)
    path([p.call(-154,-111,791),p.call(-154,-111,327)],'ffa66a',3.7)
    # Steam outlet and toggle cylinders on top.
    [620,742].each do |z|
      pts=samples(20){|u|p.call(48*cos(TAU*u),-219,z+48*sin(TAU*u))}
      polygon([p.call(-46,-177,z),p.call(-46,-219,z),p.call(45,-219,z),p.call(47,-177,z)],BLACK)
      polygon(pts,ICE,BLACK,4)
    end
    front.call(0,-16)
  end

  def scene(t,_cycle)
    once(:print) do
      noise(0,11,4,0.6,580)
      noise(1,43,5,0.57,821)
    end
    f=smooth(0,1,t)
    theta=0.90-0.26*f+0.048*sin(6*t)
    eye=1018-247*f+52*cos(8*t)
    co=cos(theta)
    si=sin(theta)
    cx=867+301*f
    @project=lambda do |x,y,z|
      v=1137.0/[eye+co*z+si*x,160].max
      curve=[z-815,0].max**1.59*0.0022
      [cx+v*(x*co-z*si)-curve,414+v*(y+27+1.29*cos(39*t))]
    end
    layer(0) do
      metropolis(t)
      rails(t)
      coaches(t)
      # Smoke builds outwards from the moving exhaust with separate ink passes.
      ax,ay=@project.call(0,-213,640)
      puffs=38.times.map{|j|((j/38.0+0.85*t)%1)}.sort.reverse
      [0,1].each do |k|
        puffs.each do |u|
          r=14+112*sqrt(u)
          x=ax-1158*u+11*sin(28*u+t*18)
          y=ay-161*sqrt(u)+34*u*sin(17*u+5*t)
          a=0.92*smooth(1,0.84,u)*smooth(0,0.025,u)
          oval(x,y-k*0.37*r,r*(1.24-0.31*k),r*(0.97-0.28*k),alpha(k==0 ? '7996a4' : 'f7dfb5',a))
        end
      end
      24.times do |j|
        u=(j/24.0+0.89*t)%1
        r=17+42*u+12*sin(j*47.51)
        x=ax-1148*u+18*sin(28*u+t*18)
        y=ay-171*sqrt(u)+56*u*sin(17*u+j*5+t*5)-17
        disk(x,y,r,alpha('ffefd0',0.84*smooth(1,0.64,u)*smooth(0,0.05,u)))
      end
      head=liner(t)
      blend(:screen) do
        x,y=head
        v=0.87+0.1*sin(16*t)
        soften(x,y,132,'ff8430',0.73)
        glint(x,y,98,'ffe5bd',v,-0.13)
        14.times do |i|
          q=(t*1.31+i*0.182)%1
          x1,y1=@project.call(-173,219,6+1591*q)
          v=smooth(0,0.15,q)*smooth(1,0.6,q)
          segment(x1,y1,x1-124*(1-q),y1-12,alpha('ff9728',v),1.3+i%3)
        end
      end
      # Passing truss shadows.
      3.times do |i|
        x=2226-4070*t-1031*i
        polygon([[x,0],[x+73,0],[x+398,900],[x+203,900]],alpha('0f1229',0.23))
      end
      23.times do |i|
        x=(109*i-3132*t)%2071-318
        y=718+(i*19.7)%184
        segment(x,y,x+176+74*sin(i),y+13,alpha(i.even? ? SUN : ICE,0.48),1.6+i%5)
      end
    end
    shader(1) do |s|
      x,y=s.xy
      n=s.map(0)-0.5
      dust=s.grain*0.052
      # A ruled tint screen and slight warm-plate misregistration.
      screen=((x*1.63+y*0.98).cos*(y*1.63-x*0.98).cos)
      relief=s.grad(0,1,0)
      tone=1.003+(s.map(1)-0.5)*0.086+n*0.054
      edge=(x-792).sq*0.00000021+(y-412).sq*0.00000046
      s.rgb.map.with_index do |p,j|
        c=p*(tone-edge)+screen*p*(1-p)*0.26+dust
        c+relief*[0.24,0.06,-0.09][j]
      end
    end
    1
  end
end
