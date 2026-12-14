# frozen_string_literal: true
class Atelier
  # Each comic whitecap and sunlit facet has a fixed position in sea space.
  def paint_channel
    rng=Random.new(33025)
    layer(11) do
      paint(linear(0,-50,0,593,'245980','3d92b5','99c4c4','ffd38d','e8956b'))
      disk(387,299,96,'fffaca')
      blend(:screen){soften(387,299,495,'ffbd60',0.74)}
      75.times do |i|
        x=rng.rand*1706-106
        y=89+rng.rand*377
        w=28+136*rng.rand
        curve(alpha('ffe9b3',0.28),rng.rand*6,x-w,y,x-w*0.61,y-8,x+w*0.61,y+5,x+w,y)
      end
      4.times do |j|
        pts=samples(137) do |v|
          [v*1600,418+j*18+28*cos(v*12+4*j)+11*cos(v*33-j)+9*sin(71*v+j)-rng.rand*9]
        end
        polygon(pts+[[1601,511],[-1,511]],mix('b9a7a6','456583',j*0.27))
      end
      box(0,482,1600,420,linear(0,482,0,900,'5c8fa5','1f92a0','1b7188','0d4166'))
      6.times do |j|
        polygon([[309-31*j,482],[462+27*j,482],[611+23*j,900],[185-25*j,900]],alpha('ffdf83',0.074))
      end
      1357.times do |i|
        u=rng.rand
        x=1705*rng.rand-51
        y=482+416*u*u
        dx=1+3*rng.rand+u*rng.rand*102
        y0=sin(i)*u*5
        col=(x-397).abs<54+u*157+rng.rand*83 ? 'fff29d' : i.odd? ? '9cffff' : '163464'
        segment(x,y,x+dx,y+y0,alpha(col,0.21+rng.rand*0.4),0.67+2.9*u)
      end
      # Islands at different ranges. A crag has a warm and a cool face,
      # little trees along the ridge and a strip of surf at the foot.
      [[7,566,0.54],[146,510,0.35],[349,542,0.37],[531,508,0.28],
       [718,619,0.72],[763,520,0.31],[1031,545,0.4],[1347,577,0.78],
       [1681,581,0.69],[959,732,0.96]].each_with_index do |(x,y,k),i|
        at(x,y,0,k) do
          h0=51+rng.rand*79
          width=123+97*rng.rand
          shift=(rng.rand-0.5)*1.32
          pts=samples(39) do |u|
            e=u*2-1
            mount=0.44+0.44*exp(-14*(e-shift)**2)+0.22*cos(16*u+i)+0.18*sin(29*u+i*3)
            h=[0.09,mount].max*h0*(sin(PI*u)**0.51)
            [e*width,-h*(0.91+0.19*rng.rand)]
          end
          oval(-14,10,width*1.37,24,alpha('0b5169',0.68))
          polygon(pts+[[width*0.75,12],[-width*0.37,14]],'304864')
          pts.each_cons(2).with_index do |(a,b),j|
            x0,y0=a
            x1,y1=b
            bright=((y0-y1)*0.04+0.18).clamp(0.02,0.76)
            hue=mix('1b3d55','b78051',bright)
            polygon([a,b,[x1*1.06,6],[x0*1.06,7]],hue,hue,1.2)
            path([a,b],j.even? ? 'c9995a' : '7c8b58',4.2)
            if y0 < -26
              3.times do |n|
                h=5+17*rng.rand
                oval(x0+4*n,y0-h*0.22,2+rng.rand*3,h*0.66,'245258')
              end
            end
          end
          if i==9 || i==5 || i==1
            at(*pts[21]) do
              box(-17,-29,36,36,'f0cf88')
              polygon([[-25,-26],[-19,-43],[13,-52],[24,-27]],'ad4f39')
              box(-7,-21,7,19,'284454')
            end
          end
          18.times{|j|segment(-width+j*width*0.11,8+rng.rand*9,-width+32+j*width*0.11,9+rng.rand*9,'9adcc2',2.4)}
        end
      end
      9.times do |i|
        x=i*694%1711
        y=601+sin(67.69*i)*88
        at(x,y,-0.037,0.31+0.18*cos(i*14)) do
          polygon([[-44,-5],[45,-5],[32,13],[-21,13]],'1a3454')
          polygon([[-36,-12],[5,-12],[3,-118]],'ffdda8')
          polygon([[12,-13],[33,-13],[11,-89]],i.odd? ? 'da4830' : 'e5f4d7')
          polygon([[-181,9],[11,8],[-40,15]],'aee0ce')
        end
      end
    end
  end

  def cloud(x,y,k,opacity,seed)
    rng=Random.new(seed)
    at(x,y,0,k) do
      # Warm rims, a cooler bottom and many little overlapping cloudlets.
      oval(0,0,327,39,alpha('d69985',opacity*0.7))
      27.times do |i|
        u=i/26.0
        px=-301+603*u+27*sin(i)
        py=-30+26*rng.rand-59*sin(PI*u)**2
        r=(14+37*rng.rand)*(1.03+sin(PI*u))
        col=linear(px-r*0.39,py-r*0.94,px+r*0.28,py+r*0.66,alpha('fff6c6',opacity),alpha('ffd19a',opacity),alpha('d79685',opacity))
        disk(px,py,r,col)
      end
      oval(0,2,339,44,linear(0,-41,0,43,alpha('f9bc95',opacity*0.86),alpha('c5867b',opacity*0.69)))
    end
  end

  def headland(x,y,k,mirror,beacon,t)
    at(x,y,0,k*mirror,k) do
      oval(-11,18,326,72,alpha('093953',0.51))
      oval(-29,23,278,36,nil,'4dbab6',9)
      # A sheer step of volcanic rock supports a tapering lighthouse.
      profile=[[-297,14],[-277,-22],[-265,-33],[-245,-109],[-237,-135],[-210,-157],[-197,-204],
               [-164,-219],[-116,-232],[-33,-219],[9,-196],[31,-133],[97,-120],[133,-104],
               [154,-47],[242,-27],[262,12],[144,35],[-42,59],[-181,45]]
      polygon(profile,linear(-253,-128,191,-31,'875445','214055','172a44'))
      save do
        chain(profile);z;clip
        38.times do |i|
          v=i/38.0
          x0=-211+332*v
          y0=-124-85*(1-v)+21*sin(6*v)
          w=3+21*cos(i*3.1)**2
          end_y=27+23*sin(PI*v)
          polygon([[x0,y0],[x0+w,y0-6],[x0+w+16*cos(i*54),end_y],[x0-11,end_y+8]],
                  alpha(i.even? ? 'eb9654' : '181e35',i.even? ? 0.32*(1-v) : 0.48))
        end
        polygon([[-234,-127],[-205,-189],[-189,-219],[-127,-233],[-35,-220],[13,-194],[45,-139],[103,-124],[147,-83],[55,-97],[-55,-168],[-163,-194]],
                linear(-241,-113,-16,-209,'f1b251','687c47','386046'))
        # Long fissures and mineral seams beneath a broken grass shelf.
        113.times do |i|
          u=i/112.0
          xx=-223+382*u
          yy=10+17*sin(PI*u)
          h=-75-75*sin((1-u)*2.24)+19*sin(51*u)
          x1=xx+11*cos(i*41.31)
          segment(xx,yy,x1,h,alpha(i.even? ? 'e08b4c' : '08182f',0.23),1.9+1.6*sin(i)**2)
          if i%7==0
            v=h*(0.36+0.24*cos(i*7.391))
            polygon([[xx-9,v],[xx+14,v-3],[xx+7,v+4],[xx-12,v+2]],alpha('d79356',0.37))
          end
        end
      end
      ridge=samples(104){|u|[-220+343*u,-90-124*sin((1-u)*2.18)+7*sin(u*17)]}
      polygon(ridge+[[151,-72],[54,-98],[-37,-140],[-88,-164],[-148,-177],[-217,-129]],
              linear(-209,-215,75,-118,'8b914a','45713e','245046'))
      105.times do |i|
        xx,yy=ridge[i]
        h=2+7*sin(i*17.74)**2
        oval(xx,yy+4*sin(i),4+3*sin(i)**2,h,'416643')
        segment(xx-3,yy-2,xx-4+2*sin(12*t+i),yy-h*1.1,i.even? ? 'eaad49' : '8b8f42',1.8)
        disk(xx-4+2*sin(12*t+i),yy-h*1.1,1.91,i%3==0 ? 'ee7859' : 'e1b151') if i%4==0
      end
      if beacon
        at(-104,-212) do
          shape(linear(-38,0,39,0,'fff3bd','ffd494','996a55'),'553433',2.7) do
            m(-44,0);l(-31,-175);l(29,-175);l(43,0)
          end
          2.times do |j|
            y0=-54-72*j
            w=42-5*j
            polygon([[-w,y0],[w,y0],[w-3,y0-35],[-w+3,y0-35]],linear(-w,0,w,0,'f06437','c4281b','652330'))
          end
          16.times do |i|
            h=-7-10*i
            w=42-i*0.71
            segment(-w,h,w,h,alpha('793e28',0.26),1.23)
            [-24,-1,20].each{|x|segment(x+7*(i%2),h,x+7*(i%2),h-9,alpha('803724',0.19),1.1)}
          end
          polygon([[-37,-167],[35,-167],[33,-141],[-30,-155]],alpha('2b1d2b',0.42))
          box(-48,-182,96,14,'221e2d')
          box(-26,-236,52,53,brass(-24,0,27,0),'362639',6)
          polygon([[-47,-234],[0,-267],[45,-234]],'af2c25','572627',4)
          disk(0,-265,6,BRIGHT)
          10.times{|j|segment(-46+10*j,-199,-46+10*j,-175,'212537',2.2)}
          segment(-47,-199,47,-199,'212537',3)
          3.times do |j|
            v=-146+61*j
            box(-6,v,10,17,'1a333d','c69255',1.5)
            segment(-1,v,-1,v+16,'d29a52',1)
            segment(-8,v+17,6,v+17,'794233',3)
          end
          box(-115,-33,78,38,'f8cf8b')
          polygon([[-125,-31],[-95,-61],[-45,-61],[-24,-31]],'b62821')
          box(-88,-17,13,23,'433734')
          [-109,-58].each do |q|
            box(q,-25,11,14,'402c36')
            segment(q+5,-25,q+5,-12,'f6b864',1)
          end
          6.times{|j|segment(-118+14*j,-31,-95+10*j,-59,alpha('fa884d',0.57),1.8)}
          box(-100,-72,9,19,'773325')
          2.times{|j|segment(-40,-196+j*13,41,-196+j*13,'a96a34',1.7)}
          beam=(0.5+0.5*cos(19*t))**3
          glint(-6,-217,63+62*beam,'fffdb3',0.53+0.45*beam)
          blend(:screen){soften(-6,-217,114,'f79238',0.51*beam)}
        end
      end
      71.times do |i|
        xx=-273+i*7.5
        yy=14+41*sin(i/71.0*PI)+8*sin(i*41)+4*cos(i+9*t)
        oval(xx,yy,5+8*cos(i)**2,1+3*sin(PI*i/71.0),'bee5cc')
        segment(xx,yy+4,xx+11,yy+5,'50bfae',2.9)
      end
    end
  end

  def mist(f)
    u=(f-54)/89.0
    once(:wind) do
      noise(2,38,5,0.64,765,0.72,0.08)
      noise(3,74,6,0.55,337,1.47,0.51)
    end
    layer(12) do
      cloud(1484+241*u,291-47*u,1.1,0.77,831)
      cloud(14-121*u,299-64*u,0.89,0.72,283)
      cloud(844-292*u,374-105*u,0.39,0.56,814)
      cloud(1382+75*u,135-38*u,0.49,0.46,25)
    end
    layer(15) do
      cloud(-218+251*u,931+71*u,1.34,0.91,2478)
      cloud(1227+432*u,932+69*u,1.15,0.88,2419)
    end
    [[12,13,256],[15,14,395]].each do |src,dst,d|
      shader(dst) do |s|
        x,y=s.xy
        n=s.map(2,(x-d*u).abs,y)-0.5
        m=s.map(3,x,(y-74*u).abs)-0.5
        u0=x+49*m+19*n
        v0=y+72*n+19*m
        a=s.pixel(src,3,u0,v0)
        s.rgb(src,u0,v0).map{|c|(c*(0.98+0.31*m+0.16*n)).min(a)}+[a]
      end
    end
  end

  def coast(f)
    u=(f-54)/89.0
    at(800,450,0.039*sin(5*u),1.15-0.061*u) do
      translate(-803+31*u,-445+7*sin(3*u))
      paste(11)
    end
    paste(13)
    # The wake straight under the sun shimmers at a different speed from
    # the offshore islands. The widths shorten towards the horizon.
    221.times do |j|
      v=0.5+0.5*sin(j*32.87)
      x0=354+178*cos(j*48.13)*(0.27+1.37*v)
      y0=528+342*v+4.1*cos(u*12.3+j)
      heat=0.56+0.43*sin(j*41+u*18.71)
      w=(2+33*heat)*(0.48+v)
      segment(x0,y0,x0+w,y0+1.2,alpha('ffed9c',0.57*heat),1+2.7*heat)
      glint(x0,y0,22,'fff5bf',heat**8) if j%7==0
    end
    headland(1343+138*u,708+74*u,0.971+0.296*u,1,true,u)
    headland(271-380*u,777+155*u,1.27+0.46*u,1,false,u)
    6.times do |i|
      x=441-i*63+u*196
      y=234-39*sin(i*6.94)-103*u+23*cos(i*2.93+u*4)
      at(x,y,0.12*sin(u*3.1+i),0.78+0.22*sin(i)) do
        flap=11*sin(24*u+i*5.71)
        shape('36506a') do
          m(-26,flap);c(-16,flap-3,-6,-3,0,1)
          c(6,-4,13,flap-3,26,flap)
          c(13,flap,8,2,0,6)
          c(-7,4,-17,flap,-26,flap)
        end
      end
    end
    paste(14)
    blend(:screen){soften(340,279,375,'ffb958',0.47)}
  end
end
