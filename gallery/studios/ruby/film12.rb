# frozen_string_literal: true
# Gilt wire and translucent enamel. All scales have their own cloisons.
class Atelier
  WIRE='ecb34b'
  DARK='4b1d15'
  TUSK='fff2bc'
  EYE='150f23'

  def cloud_scroll(x,y,k,a)
    at(x,y,a,k) do
      shape(linear(0,-72,0,69,'28758c','104360','132750'),WIRE,3.1) do
        m(-194,14);c(-154,12,-138,-61,-61,-33)
        c(-28,-135,87,-97,81,-17)
        c(112,-61,175,-15,121,32)
        c(112,48,88,52,50,47)
        c(23,95,-31,69,-58,45)
        c(-103,73,-138,37,-194,14)
      end
      pts=samples(65){|u|coords(21,-15,59*(1-u)+5,TAU*u*1.72)}
      path(pts,WIRE,3.4)
      curve(WIRE,2.9,-157,9,-134,12,-78,-58,-55,6)
      curve(WIRE,2,-158,16,-83,2,-98,54,-43,33)
      disk(-78,6,13,nil,WIRE,2.3)
      disk(109,3,12,nil,WIRE,2.6)
    end
  end

  def enamel_back
    noise(0,39,4,0.57,972)
    noise(1,5.7,3,0.48,36)
    rng=Random.new(581)
    layer(3) do
      paint(radial(811,451,901,'164c60','0d2a4b','081930'))
      15.times do |j|
        24.times do |i|
          x=81*i-91+41*(j%2)
          y=65*j-49
          k=11+rng.rand*5
          ring(x,y,31,-1.87,4.11,alpha('3595ac',0.38),1.7)
          ring(x+9,y+6,k,0,TAU,alpha('4ea4ae',0.34),1.5)
          star(x-18,y,5.7,0.41,5,alpha(WIRE,0.42))
        end
      end
      112.times do |i|
        x=rng.rand*1600
        y=rng.rand*900
        star(x,y,5+12*rng.rand,0.29,4,alpha(WIRE,0.76),nil,1,0.17)
      end
    end
  end

  def flame_petal(a,b,c0,d,w,red='b51617',gold='ff8e17')
    pts=samples(18){|u|bez(a,b,c0,d,u)}
    side=lambda do |s|
      pts.map.with_index do |(x,y),j|
        u=pts[[0,j-1].max]
        v=pts[[j+1,pts.size-1].min]
        angle=atan2(v[1]-u[1],v[0]-u[0])
        r=w*(1-j/18.0)**0.73
        [x+r*s*sin(angle),y-r*s*cos(angle)]
      end
    end
    polygon(side.call(1)+side.call(-1).reverse,linear(*a,*d,red,gold,red),WIRE,3.5)
    path(side.call(0.07),'ffca3e',2.1)
  end

  def dragon_body(t,hx,hy)
    # Three joined cubic spans carry an arc-length frame for the scales.
    a=sin(t*TAU)
    b=cos(t*TAU)
    joints=[
      [hx-86,hy+50],
      [748,169+55*b],[532-89*a,99],[322+19*b,274+41*a],
      [72+98*a,453+51*b],[382-89*b,774],[685+72*b,609+94*a],
      [916+72*b,485+74*a],[1223-72*a,822+95*b],[1459+109*a,658-61*b]
    ]
    data=[joints.first]
    arcs=[0.0]
    3.times do |k|
      (1..92).each do |i|
        p=bez(*joints[k*3,4],i/92.0)
        arcs<<arcs[-1]+Math.hypot(p[0]-data.last[0],p[1]-data.last[1])
        data<<p
      end
    end
    n=69
    frames=n.downto(0).map do |i|
      u=i.to_f/n
      s=u*arcs.last
      j=(arcs.bsearch_index{|r|r>=s} || arcs.size-1).clamp(1,arcs.size-1)
      x,y=point(data[j-1],data[j],(s-arcs[j-1])/(arcs[j]-arcs[j-1]))
      dir=atan2(data[j][1]-data[j-1][1],data[j][0]-data[j-1][0])
      r=110-73*u**1.59+5*cos(t*14+21*u)
      [x,y,dir,r,u]
    end
    at(*frames.first[0,3]) do
      7.times do |j|
        at(0,0,0.24*(j-3)+0.13*sin(11*t+j)) do
          flame_petal([0,0],[78,35*cos(j)],[71,-52*sin(j+8*t)],[158+51*sin(j),0],26)
        end
      end
    end
    # Draw the belly as a continuous enamel ribbon before laying the scales.
    pos=lambda do |fr,v|
      x,y,dir,r=fr
      [x-v*r*sin(dir),y+v*r*cos(dir)]
    end
    border=frames.map{|fr|pos.call(fr,1)}+frames.reverse.map{|fr|pos.call(fr,-1)}
    polygon(border,'12555d',DARK,6.2)
    frames.each_cons(2).with_index do |(f0,f1),j|
      polygon([pos.call(f0,-1),pos.call(f1,-1),pos.call(f1,-0.45),pos.call(f0,-0.45)],
              j.even? ? 'e78424' : 'f8ba45',DARK,2.7)
    end
    frames.each_with_index do |(x,y,dir,r,u),j|
      at(x,y,dir,r/100.0) do
        width=29+8*u
        # Outer spine and belly.
        if j%2==0
          h=120+40*(1-u)
          shape(linear(0,85,0,h,'80121a','dc3b15','f8ac31'),WIRE,3) do
            m(-45,83)
            c(2,106,0,h,61,h+19*sin(19*t+j));c(28,h-29,51,99,42,70)
          end
          curve('fdc947',2.1,-15,92,32,109,3,h-18,54,h-2)
        end
        8.times do |k|
          v=(k-3.05)*0.235
          py=92*sin(v)
          rr=19+6*cos(v)
          ax=(k%2)*11
          c0=mix('17594f','21b29d',0.61+0.38*cos(j*0.72+k))
          color=linear(ax-20,py-rr,ax+29,py+rr,c0,'08736d','0b3247')
          shape(color,WIRE,2.3) do
            m(ax-width,py)
            c(ax-3,py-rr,ax+33,py-rr*0.71,ax+36,py)
            c(ax+14,py+rr,ax+3,py+rr,ax-width,py)
          end
          curve('8bd0a0',1.9,ax-7,py-5,ax+3,py-9,ax+16,py-7,ax+24,py-2)
        end
        curve('fada81',2.2,-7,-95,4,-95,9,-91,18,-81)
      end
    end
    path(frames.map{|fr|pos.call(fr,-1.0)},WIRE,4.1)
    # A far and near foreleg follow the two bends of the spine.
    [[frames[19],-1],[frames[44],1],[frames[60],-1]].each_with_index do |(fr,s),j|
      x,y,dir=fr[0,3]
      at(x,y,dir+0.43*sin(8*t+2*j),s*0.89,0.89) do
        shape(linear(0,0,60,-128,'157564','45b493','0b5455'),WIRE,5) do
          m(20,17);c(-93,-98,32,-149,20,-186)
          c(13,-203,26,-211,60,-218)
          c(84,-205,85,-167,53,-128)
          c(72,-35,124,-20,20,17)
        end
        5.times{|k|curve(WIRE,2.6,-4,-59-19*k,0,-42-19*k,35,-38-19*k,56,-66-19*k)}
        at(41,-194,0.21*sin(t*9+j)) do
          4.times do |m|
            at(0,0,(m-1.5)*0.59) do
              oval(0,-38,11,46,'269474',WIRE,3)
              shape(TUSK,'9e4218',2.8) do
                m(-10,-69);c(-13,-105,11,-118,27,-123)
                c(4,-107,23,-63,-10,-69)
              end
            end
          end
          disk(0,0,30,'0d5e59',WIRE,3.5)
        end
      end
    end
  end

  def dragon_head(t,hx,hy,a,roar)
    at(hx,hy,a) do
      # Stylised amber antlers.
      2.times do |j|
        at(-62,-74,-0.11+j*0.34,0.87-j*0.15) do
          shape(linear(-78,-37,-88,-187,'a65017','ffcb4a','fff2aa'),DARK,5.5) do
            m(0,28);c(-51,-38,-122,-31,-172,-134)
            c(-190,-166,-213,-163,-246,-163)
            c(-237,-170,-199,-183,-172,-164)
            c(-206,-204,-211,-223,-216,-251)
            c(-189,-224,-165,-186,-130,-153)
            c(-159,-192,-149,-210,-136,-227)
            c(-122,-147,-87,-112,-11,-84)
            c(-23,-118,-24,-174,-4,-185)
            c(-12,-109,41,-80,68,-14)
          end
          curve('ffed9a',4,28,-31,-61,-68,-118,-75,-157,-146)
        end
      end
      13.times do |j|
        at(-86,-22+j*6,0.65-j*0.115+0.108*sin(j+9*t)) do
          len=233+59*cos(2.41*j)
          flame_petal([0,0],[-146,-75+79*sin(j+11*t)],[-187,87*cos(14*t+j)],[-len-79,16*sin(31*j+21*t)],48)
        end
      end
      # Open red throat and moving mandible.
      m(-83,-30)
      c(88,-46,118,13,152,15)
      l(68,149+roar*40);l(-97,118);z
      fill('510d23')
      shape('b9272e','ca7028',2.4) do
        m(-41,98); c(4,79,38,78,66,95+roar*14)
        c(90,116+roar*21,98,92,103,111+roar*21)
        l(82,171);l(-88,151)
      end
      at(-32,73,0.13+roar*0.41) do
        shape(linear(60,0,101,90,'186258','349278','11474c'),WIRE,4.6) do
          m(0,0);c(89,43,120,0,258,22)
          c(250,145,54,84,0,42)
        end
        6.times do |i|
          x=66+i*31
          y=28-i*0.8
          shape(TUSK,DARK,2) do
            m(x-13,y);l(x-3,y-34);l(x+9,y+3)
          end
        end
        shape(TUSK,WIRE,3.4) do
          m(178,17);c(213,14,229,-36,224,-62)
          c(252,-27,248,7,223,34)
        end
        6.times do |j|
          x=38+32*j
          flame_petal([x,73],[x-77,117],[x-64,131],[x-144+59*sin(j+8*t),171+41*cos(j+11*t)],21)
        end
      end
      shape(linear(-137,-156,63,109,'0c4051','159681','136f6c','132b42'),WIRE,6.3) do
        m(-179,63);c(-178,-138,-43,-215,110,-74)
        c(188,-58,282,-111,293,-19)
        c(298,38,234,51,141,42)
        c(35,30,17,17,-38,100)
        c(-78,123,-174,158,-179,63)
      end
      7.times do |j|
        at(-134+23*cos(j*0.84),-42+24*j,0.56) do
          oval(0,0,33,21,'166b62',WIRE,3.3)
          curve('94c888',2.4,-25,2,-14,-14,6,-13,22,-6)
        end
      end
      5.times do |i|
        curve(alpha('37c6ab',0.83),2.6,-91,23+i*12,-26-i*4,42,84,2,114+i*9,-41)
      end
      # Tangled eyebrows and an enamel eye.
      at(7,-45,-0.13) do
        oval(0,0,68,62,'8d2018',WIRE,5)
        oval(0,6,54,49,radial(-17,-16,76,'ffef7f','f99829','d3391d'),DARK,3)
        disk(15+8*sin(t*13),5+13*cos(8*t),32.8,'180d1e',WIRE,2)
        disk(28,3,9.1,'fff7d4')
        disk(4,-10,3.4,'fff7d4')
      end
      shape(linear(0,-172,14,-37,'d61b19','891313','ff8220'),WIRE,5.4) do
        m(79,-21);c(44,-101,-105,-149,-187,-86)
        c(-94,-186,-42,-127,6,-143)
        c(-40,-162,-47,-204,-59,-221)
        c(65,-184,91,-108,79,-21)
      end
      curve('ffc343',4,67,-62,17,-134,-71,-137,-140,-108)
      oval(227,-16,63,53,'214c4d',WIRE,4.8)
      oval(241,-19,31,21,EYE,DARK,3.5,-0.31)
      curve(TUSK,4,211,-33,233,-51,251,-39,261,-39)
      4.times do |j|
        shape(TUSK,DARK,2.9) do
          x=79+31*j
          m(x,32);l(x+9,59);l(x+21,39)
        end
      end
      shape(TUSK,WIRE,3.5) do
        m(193,43);c(228,60,208,101,174,125)
        c(251,108,259,79,238,38)
      end
      # Double gilded whiskers in long, wind-driven S curves.
      [-1,1].each do |s|
        pts=samples(94) do |f|
          p=bez([239,-16],[358,-181*s],[15,-278*s],[-232,-138*s],f)
          [p[0]-24*f*sin(7*t+f*8),p[1]+36*f*cos(7*t+11*f)]
        end
        path(pts,DARK,13)
        path(pts,'db8431',8.2)
        path(pts,TUSK,2.4)
        disk(*pts.last,7.1,WIRE,DARK,2)
      end
      disk(239,-16,12,'fff0af',DARK,3.5)
      disk(239,-16,6,'ce5727')
    end
  end

  def scene(t,_cycle)
    once(:celadon){enamel_back}
    hx=815+113*sin(t*7.18-0.76)+77*t
    hy=360+62*sin(7*t-0.87)+24*cos(t*13)
    px=1376+63*cos(t*10.83)
    py=384+170*sin(t*7.6+1.1)
    roar=smooth(0.38,0.56,t)*smooth(0.82,0.64,t)
    a=atan2(py-hy,px-hx)*0.74-0.087
    layer(0) do
      paste(3)
      13.times do |j|
        x=(j*338-268*t)%2044-223
        y=111+117*sin(j*8.181)+670*(j%2)
        cloud_scroll(x,y,0.61+0.41*sin(j*1.6).abs,0.1*sin(t*8+j))
      end
      dragon_body(t,hx,hy)
      dragon_head(t,hx,hy,a,roar)
      at(px,py) do
        12.times do |j|
          at(0,0,j*TAU/12+2.3*t) do
            len=133+24*cos(t*13+7*j)
            flame_petal([0,-52],[47,-99],[-31,-111],[13,-len],23)
          end
        end
        disk(0,0,89,radial(-31,-36,134,'fffdf3','bbeab6','6ccfbd','498394'),WIRE,5.8)
        disk(-24,-33,19,alpha('ffffea',0.83))
        ring(0,0,72,-1.66,-0.49,'fffad3',3.7)
        glint(-41,-52,63,'ffffd3',0.56+0.18*sin(t*19),t*1.4)
        blend(:screen){soften(0,0,256,'ffaf32',0.26+roar*0.46)}
      end
      blend(:screen) do
        94.times do |j|
          f=(t*3.4+j*0.261)%1
          x=lerp(hx+220*cos(a),px,f)
          y=lerp(hy+81+208*sin(a),py,f)+43*sin(f*7+j)*sin(PI*f)
          disk(x,y,j%7+1,alpha('ffdd62',roar*sin(PI*f)))
          soften(x,y,36,'ff8432',0.43*roar*sin(PI*f))
        end
      end
    end
    shader(5) do |s|
      x,y=s.xy
      n=s.map(0)-0.5
      grit=s.map(1)-0.5
      relief=s.grad(0,1,1)
      gold=(s.pixel(0,2)-s.pixel(0,0)).smoothstep(0.14,0.44)
      flash=(1-((x+0.31*y-2012*t)*0.004+n*0.48).abs).sat
      vignette=(x-798).sq*0.00000028+(y-441).sq*0.00000065
      s.rgb.map.with_index do |p,i|
        spec=gold*(flash*0.43+0.31*grit)+0.047*s.grain
        p*(1.08+0.33*n+0.25*grit-vignette)+(spec+0.26*relief)*[1,0.93,0.8][i]
      end
    end
    5
  end
end
