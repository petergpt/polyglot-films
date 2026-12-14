# frozen_string_literal: true
# Carved stone, brass and turquoise. Positive y points down. The portal and
# each door leaf have separate perspective transforms around the same horizon.
class Atelier
  NIGHT='190f18'
  TEAL='07444b'
  GOLD='dea85d'
  HORIZON=540
  FOOT=655
  LEAF=408

  def ornament(x,y,r,n,hue,dark,bright)
    at(x,y,0,r/100.0) do
      star(0,0,100,0.707,n,hue,dark,6.7)
      star(0,0,89,0.732,n,nil,bright,4.8)
      n.times do |i|
        at(0,0,i*TAU/n) do
          polygon([[20,0],[47,-15],[78,0],[47,15]],dark,bright,3)
          disk(47,0,8,bright)
        end
      end
      disk(0,0,22,dark,bright,5)
      disk(-4,-4,9,bright)
    end
  end

  def palace_dome(x,y,k,main)
    at(x,y,0,k) do
      wall=linear(-157,0,164,0,'573453','be725b','fad48d','b96a46','965353')
      dome=linear(-137,0,123,0,'24384c','1b6e70','6cb990','fcc674')
      box(-163,0,326,279,wall,'6d3440',3)
      [-141,-116,-92,92,116,141].each do |u|
        5.times{|j|box(u-7,12+57*j,15,31,'462e42','edb66b',2.4)}
      end
      polygon([[-92,255],[-92,92],[-65,63],[0,24],[65,63],[92,92],[92,261]],
              'e1a06e','743441',7)
      shape(linear(0,55,0,273,'362242','66384d'),'ffe7a6',9) do
        m(-74,253);l(-74,133);c(-74,88,-21,73,0,53)
        c(21,73,74,88,74,133);l(74,253)
      end
      save do
        m(-72,248);l(-72,131);c(-72,91,-21,73,0,55)
        c(21,73,72,91,72,131);l(72,248);z;clip
        12.times do |k0|
          y=36+19*k0
          segment(-72,y,72,y+111,alpha('ffcf7a',0.59),2.7)
          segment(-72,y,72,y-111,alpha('ffcf7a',0.59),2.7)
        end
        segment(0,49,0,264,'ffc36d',4)
        [151,214].each{|y|ornament(0,y,24,6,'8b4b3e','47243c','ebbb76')}
      end
      box(-159,-24,318,24,wall)
      shape(dome,'f8c477',3.2) do
        m(-119,-26)
        c(-213,-148,-39,-180,0,-254)
        c(39,-180,213,-148,119,-26)
      end
      19.times do |i|
        d=sin((i/18.0-0.5)*PI)
        curve(alpha(i.even? ? 'fff5bf':'26495a',0.61),3.2,0,-254,39*d,-180,213*d,-148,119*d,-26)
      end
      3.times{|j|box(-151-j*7,-31+j*11,302+j*14,7,'b06948','fcdb91',2.5)}
      segment(0,-308,0,-222,GOLD,6)
      disk(0,-266,9,'ffc879','b95d37',2)
      disk(0,-283,5,GOLD)
      if main
        [-1,1].each do |s|
          box(s*151-17,-52,34,55,wall)
          disk(151*s,-56,19,dome,GOLD,4.1)
          segment(s*151,-55,s*151,-95,'d48e56',4)
        end
      end
    end
  end

  def tower(x,y,k)
    at(x,y,0,k) do
      wall=linear(-34,0,38,0,'482e49','ae604c','ffcf83','8d4940')
      polygon([[-43,0],[-24,-445],[24,-445],[43,0]],wall,'6f3646',2.7)
      15.times do |j|
        v=-29*j
        if j%5==0
          box(-49,v,98,12,'7f444b','f5ca78',4)
          polygon([[-41,v+17],[41,v+17],[29,v+31],[-29,v+31]],wall)
        else
          box(-6,v,12,22,'683247','e8a367',2.7)
        end
      end
      box(-36,-487,72,60,wall,'6c3440',2.1)
      box(-44,-433,88,13,wall,'f7bb67',3.1)
      [-23,0,23].each{|u|box(u-6,-477,12,43,'432741')}
      box(-46,-495,92,11,GOLD)
      shape(linear(-35,0,35,0,'153349','63aaa2','ffd890'),GOLD,3.3) do
        m(-36,-495);c(-52,-542,-21,-537,0,-581);c(21,-537,52,-542,36,-495)
      end
      segment(0,-620,0,-566,GOLD,5)
      disk(0,-586,7,GOLD)
    end
  end

  def distant
    layer(1) do
      5.times do |j|
        pts=samples(130) do |u|
          [u*1600,471+j*31+37*sin(21*u+j)+52*cos(9*u-2*j)+21*sin(j+57*u)]
        end
        polygon(pts+[[1633,670],[-42,670]],alpha('563b55',0.16))
      end
      [-1,1].each do |sign|
        tower(800+sign*472,648,0.84)
        tower(800+sign*238,648,0.69)
        palace_dome(800+sign*376,525,0.57,false)
        palace_dome(800+sign*175,516,0.49,false)
      end
      palace_dome(800,457,0.72,true)
      8.times do |j|
        x=69+208*j
        ornament(x,608,21,8,'bf6d54','7c3642','f3c380')
      end
      box(0,624,1600,47,'64394c')
      5.times{|j|segment(0,622+j*7,1600,622+j*7,'e3ad62',3)}
      34.times do |j|
        x=j*52-28
        next if (x-800).abs<91
        h=69+66*(0.5+0.5*cos(j*97))
        shape(linear(x-20,0,x+29,0,'142139','194446','677044')) do
          m(x,647)
          c(x-48,634,x-27,634-h*0.5,x,641-h)
          c(x+27,634-h*0.5,x+48,634,x,647)
        end
        31.times do |i|
          u=(i+0.5)/31
          v=645-u*h*0.911
          w=(1-u)**0.54*21*(0.45+0.55*sin(6.81*i)**2)
          curve(alpha(i.even? ? '9c973a' : '041323',0.54),1.86,x-w,v-7,x-3,v+6,x+4,v+5,x+w,v-8)
        end
        segment(x-3,648,x+4,658,NIGHT,4)
      end
      7.times{|j|box(0,647+5*j,1600,5,j.even? ? '3c2733' : '985352')}
    end
    # Each brass stud and pierced rosette belongs to a specific door.
    layer(2) do
      [-1,1].each do |sign|
        at(800,0,0,sign,1) do
          box(0,0,LEAF,FOOT,linear(0,0,LEAF,455,'032633','036d71','052939'),'ad7832',12)
          9.times do |j|
            6.times do |i|
              x=i*81+(j.even? ? 39 : 0)
              y=67+j*74
              ornament(x,y,41,8,'137679','021723','bb7d39')
              star(x+37,y+36,20,0.58,4,'3b9c86','e3aa5c',3,PI/4)
            end
          end
          box(17,11,LEAF-34,FOOT-28,nil,NIGHT,19)
          box(17,11,LEAF-34,FOOT-28,nil,'ad7437',13)
          box(17,11,LEAF-34,FOOT-28,nil,'ffd183',3)
          24.times do |i|
            [18,LEAF-17].each do |x|
              disk(x,17+27*i,6.7,'8a491e',GOLD,2.2)
              disk(x-1.3,16+27*i,3.1,'ffdb8d')
            end
          end
          [184,561].each do |y|
            polygon([[396,y-21],[176,y-9],[145,y],[176,y+9],[396,y+21]],'573133',GOLD,4.1)
            8.times{|k|disk(366-k*25,y,4.5,'efb261')}
          end
        end
      end
      ornament(800,406,155,16,'7d4533','271622','f0b359')
      disk(800,406,94,'9e562e','f1c573',5)
      ornament(800,406,89,12,TEAL,'381d22','feb557')
      [-1,1].each do |s|
        x=800+36*s
        ring(x,435,28,0,TAU,NIGHT,14)
        ring(x,435,28,0,TAU,'e59b45',8)
        ring(x,435,29,-2.1,-0.83,'fff0ae',3)
        disk(x,405,14,'c87937','ffe19a',3)
      end
      segment(800,0,800,FOOT,NIGHT,7)
    end
    noise(0,33,5,0.56,192)
    noise(1,5,3,0.49,468)
    noise(2,28,4,0.54,314,0.159,0)
    @outline=samples(136) do |t|
      bez([0,-576],[99,-499],[401,-515],[409,-265],t)
    end
  end

  def gateway(t)
    # The contour is the centreline for the concentric courses of stone.
    shape(radial(0,-344,864,'925232','652b25','351622')) do
      m(-940,-834);l(940,-834);l(940,0);l(-940,0)
    end
    9.times do |j|
      21.times do |i|
        x=(i-10)*94+47*(j%2)
        y=-799+j*90
        next if x.abs<382 && y>-521
        star(x,y,59,0.71,8,'6f332a','2b131e',4,PI/8)
        star(x,y,48,0.59,8,'5f2e26','b46035',3,PI/8)
        star(x,y,31,0.48,8,'8e4229','391c1e',4,PI/8)
        disk(x,y,8,'b26a35','512324',3)
      end
    end
    pts=[[-409,0]]+@outline.reverse.map{|x,y|[-x,y]}+@outline.drop(1)+[[409,0]]
    [[272,'180f1c'],[258,'783428'],[248,'cb733d'],[231,'382029'],[221,'9f4b2c'],
     [208,'4d1f22'],[189,'b9763b'],[165,'211320'],[156,'925128'],[146,'fbad54'],
     [134,'0d3c4a'],[101,'237277'],[86,'063239'],[53,'c77e39'],[38,'3d1a22'],[31,'f09449']].each do |w,col|
      path(pts,col,w)
    end
    [-1,1].each do |s|
      at(0,0,0,s,1) do
        17.times do |j|
          x,y=@outline[j*8]
          p,q=@outline[j*8+1]
          a=atan2(q-y,p-x)
          ornament(x+47*sin(a),y-47*cos(a),25,7,'1f7a72','113036','f2b661')
          disk(x+99*sin(a),y-99*cos(a),9,'cb6b36','faad60',2)
          disk(x+109*sin(a),y-109*cos(a),3.5,'ffe29b')
        end
        [[457,-281,1.0],[700,-557,1.45]].each do |x,y,k|
          at(x,0,0,k,1) do
            col=linear(-46,0,42,0,'1c1020','712c23','ac532d','e58a4a','6c2920','351322')
            box(-46,y+35,92,-y-82,col,'2c1721',4.7)
            13.times do |j|
              v=y+63+j*(-y-126)/13.0
              6.times{|i|oval(-37+15*i,v,5.5,(-y-154)/32.0,'6b2d24','df8644',1.8)}
            end
            [0,1].each do |endpt|
              at(0,endpt==0 ? 0 : y,0,1,endpt==0 ? 1 : -1) do
                5.times do |i|
                  r=73-i*5
                  box(-r,-10-9*i,r*2,10,col,'31121c',2)
                  segment(-r,-10-9*i,r,-10-9*i,'ee9a58',1.9)
                end
              end
            end
          end
        end
        ornament(550,-518,122,12,'0f4c4e','311925','c0773b')
        ornament(550,-518,61,9,'9e4927','48181d','ffc26b')
      end
    end
    ornament(0,-622,49,9,'913b24',NIGHT,'e48f42')
    pts=@outline.each_with_index.map do |(x,y),i|
      a=atan2(@outline[[i+1,136].min][1]-y,@outline[[i+1,136].min][0]-x)
      w=-8-18*(1-sin(i*PI/17.0).abs)
      [x+sin(a)*w,y-cos(a)*w]
    end
    pts<<[400-18,-1]
    cut=pts.reverse.map{|x,y|[-x,y]}+pts
    path(cut,'321421',31)
    path(cut,'da773d',19)
    path(cut,'fac779',8)
    blend(:clear){polygon(cut,'ffffff')}
  end

  def lantern(x,y,a,k,t)
    at(x,y,a,k) do
      segment(0,-559,0,0,NIGHT,4)
      32.times{|j|oval(0,-j*17,j.even? ? 4 : 8,11,nil,'946341',3)}
      ornament(0,-36,20,6,TEAL,NIGHT,GOLD)
      shape(linear(-41,0,51,0,'6d2f28','ffe15c','ffc166','81352d'),NIGHT,6) do
        m(0,-37);l(57,7);l(35,88);l(0,113);l(-35,88);l(-57,7)
      end
      [-1,1].each do |s|
        path([[0,-38],[24*s,8],[15*s,88],[0,113]],NIGHT,4.6)
      end
      segment(-58,7,58,7,'642b1f',7.3)
      segment(-38,88,38,88,'742d24',7.3)
      star(0,112,25,0.47,6,'913524',GOLD,4.1)
      segment(0,118,0,161,NIGHT,5)
      disk(0,143,10,GOLD)
      blend(:screen){soften(0,43,156,'ff8d28',0.53+0.12*cos(39*t)+0.09*sin(70*t))}
    end
  end

  def scene(t,_cycle)
    once(:stone){distant}
    g=0.969+0.31*t+0.43*smooth(0.21,1.14,t)
    foot=HORIZON+(FOOT-HORIZON)*g
    extent=smooth(0.04,0.81,t)
    a=0.038+1.509*extent
    sunx=969+179*t
    suny=468-253*smooth(0.01,1.18,t)
    layer(0) do
      paint(linear(0,0,0,671,'594363','da6f62','ffb65d','f9d582'))
      soften(sunx,suny,337,'fff39a',0.87)
      disk(sunx,suny,67,'fff5bc')
      25.times do |j|
        y=163+289*(0.5+0.5*cos(j*4.71))
        x=j*115.739%1703-156+67*t
        segment(x,y,x+247,y,alpha('ffe7a2',0.38),1.3+7.4*(0.5+0.5*sin(j*31)))
      end
      at(800,657,0,0.792+t*0.19) do
        translate(-800,-657)
        paste(1)
      end
      27.times do |j|
        u=(t-0.29-0.0042*j)*2.31
        next unless u>0
        sign=j%3==0 ? 1 : -1
        x=828+113*cos(j*74.7)+sign*u*(546-8*j)
        y=605-517*(u**0.71)+71*cos(j+7*u)
        at(x,y,0.12*sin(t*4+j),(0.5+0.51*u)*smooth(0,0.069,u)) do
          v=13*sin(44*t+j*3.47)
          shape('392133') do
            m(-26,v)
            c(-13,v-3,-6,-3,0,3)
            c(6,-5,11,v-4,27,v)
            c(11,v+0.5,7,3,1,9)
            c(-6,6,-11,v+0.8,-26,v)
          end
        end
      end
      box(0,659,1600,245,linear(0,663,0,785,'965749','271e2d'))
      (-20..20).each{|j|segment(800+j*39,659,800+j*78,778,alpha('ffab6a',0.55),2.5)}
      9.times do |j|
        y=659+5*j+1.49*j*j
        segment(0,y,1600,y,alpha('ffab6a',0.55),2.1)
      end
      segment(0,foot-2,1600,foot-2,'e79f5c',5)
    end
    shader(5) do |s|
      x,y=s.xy
      dir=(x-800).ge(0)*2-1
      h=(x-800).abs/g
      u=(LEAF-h)/(cos(a)+h*sin(a)*g/1200)
      v=HORIZON+(y-HORIZON)/g*(1+u*sin(a)*g/1200)
      x0=800+dir*(LEAF-u)
      door=s.rgb(2,x0,v)
      lit=(1-((u-289+371*extent)*0.0047).abs).sat
      brass=(LEAF-u).abs.smoothstep(13,1)
      inside=(LEAF-u).min(u).min(FOOT-v).smoothstep(-0.6,0.7)
      s.rgb.map.with_index{|p,j|p.mix(door[j]*(0.80+0.38*lit-0.43*extent)+0.027*lit+brass*[0.12,0.065,0.018][j],inside)}
    end

    layer(6) do
      at(800,foot,0,g){gateway(t)}
    end
    blur(6,10,9,2)
    layer(7) do
      paste(5)
      mask(10,alpha('120815',0.67),13*g,12*g)
      paste(6)
      [-1,1].each do |sign|
        x=800+(590+29*sin(t*4+sign))*sign*g
        y=341+23*cos(7*t+sign)
        lantern(x,y,0.12*sin(6*t+sign),1.16*g,t+sign)
      end
      blend(:screen) do
        soften(sunx,suny,484,'ffae42',0.54*extent)
        14.times do |j|
          x=181+71*j
          op=extent*(0.041+0.024*sin(3*j+12*t))
          wheat=linear(sunx,suny,x,foot,alpha('fff5a3',op),alpha('ed7333',0))
          polygon([[sunx-22,suny-8],[sunx+28,suny+11],[x+157,foot],[x-83,foot]],wheat)
        end
        247.times do |j|
          x=(j*153.87-141*t+38*cos(j+t*6))%1653-21
          y=(j*49.89-127*t+27*sin(t*8+j))%841-22
          disk(x,y,0.81+1.4*cos(j)**2,alpha('ffdc88',0.093+extent*0.48))
        end
      end
    end
    # Upright relief is reflected across the waterline. A short wavelength
    # ripple displaces only the reflected ray and stretches with distance.
    shader(8) do |s|
      x,y=s.xy
      r=(y-foot).max(0)
      water=(r*0.36).sat
      n=s.map(2,x+31*sin(5*t),y-81*t)-0.5
      w=0.0088*x+0.223*y+24*t
      wave=(w+n*6).sin*0.61+0.31*(w*1.85-45*t+n*9).cos+n
      f=water*(0.36+r*0.018)
      u=x+f*wave*3
      v=y-2*r+f*(wave*7+12*n)
      glimmer=(wave-0.69).sat*f*0.23
      pebble=s.map(0)-0.5
      fine=s.map(1)-0.5
      relief=s.grad(7,1,1)
      corner=(x-800).sq*0.00000034+(y-408).sq*0.00000046
      light=1.09+0.21*pebble+0.16*fine-corner
      bloom=0.041*s.grain+relief*0.19*(1-water)
      s.rgb(7,u,v).map.with_index do |p,j|
        p*light*(1-water*[0.58,0.48,0.33][j])+bloom+water*[0.013,0.104,0.148][j]+glimmer
      end
    end
    8
  end
end
