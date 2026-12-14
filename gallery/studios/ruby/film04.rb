# frozen_string_literal: true
# Marginalia on vellum. A bee disturbs the gold leaf on a pomegranate.
class Atelier
  UMBER='442733'
  ROT='a51631'
  BLATT='d89e36'
  LAPIS='173775'
  IVORY='ffefc9'
  def foil(a,b,x,y)
    linear(a,b,x,y,'793e21','d68e2d','f9da76','b97728','ffde7e','ac6225')
  end
  def cornflower(x,y,r,a,n=7)
    at(x,y,a,r/60.0) do
      n.times do |i|
        at(0,0,TAU*i/n) do
          shape(linear(-16,-12,19,-52,'6c1423','cd2830','f16243'),UMBER,2) do
            m(0,0)
            c(-12,-19,-40,-52,-18,-61)
            c(-9,-69,3,-49,12,-61)
            c(39,-75,33,-32,0,0)
          end
          curve(IVORY,1.8,-3,-11,-6,-20,-26,-42,-17,-52)
          curve('7a162a',2.1,0,-6,5,-17,9,-43,18,-51)
          disk(-14,-55,2.2,IVORY)
        end
      end
      disk(0,0,18,BLATT,UMBER,2)
      8.times{|i|disk(*coords(0,0,13,TAU*i/8),2.6,'fff1aa',UMBER,0.7)}
      disk(0,0,6,UMBER)
    end
  end
  def flourish(x,y,r,angle,side,color)
    at(x,y,angle,r/100.0*side,r/100.0) do
      # Cut acanthus leaves with alternating lobes and fine white fillets.
      fill=linear(-37,-17,94,-111,mix(UMBER,color,0.57),color,mix(IVORY,color,0.75))
      shape(fill,UMBER,2.4) do
        m(0,0);c(-17,-25,-67,-21,-65,-81);c(-54,-63,-36,-68,-30,-58)
        c(-52,-89,-52,-109,-31,-139);c(-33,-120,-15,-110,-14,-95)
        c(-17,-139,27,-143,31,-169);c(57,-144,16,-111,11,-88)
        c(27,-121,43,-109,56,-127);c(59,-92,22,-89,15,-62)
        c(35,-78,60,-58,67,-92);c(81,-27,26,-34,0,0)
      end
      curve(IVORY,3.3,0,-2,-14,-43,-28,-113,31,-166)
      curve(UMBER,2.4,5,-8,-11,-64,2,-93,34,-155)
      [[-9,-28,-58,-67],[-15,-54,-32,-119],[2,-29,63,-70],[3,-54,52,-109]].each do |u,v,a,b|
        curve(IVORY,2,u,v,u-1,v-20,a,b+15,a,b)
      end
      6.times{|j|disk(-10+j*2,-35-10*j,1.9,BLATT)}
    end
  end
  def arabesque(x,y,r,rot,mirror=1)
    at(x,y,rot,mirror*r/173.0,r/173.0) do
      pt=lambda do |u|
        th=u*TAU*1.53
        rad=169*(1-u)+22
        [cos(th)*rad,sin(th)*rad]
      end
      pts=samples(114){|v|pt.call(v)}
      path(pts,UMBER,20)
      path(pts,foil(-150,-110,113,146),15)
      path(pts,alpha(IVORY,0.91),2.4)
      13.times do |i|
        u=i/15.0
        x0,y0=pt.call(u)
        a=u*TAU*1.53
        s=i.even? ? -1 : 1
        flourish(x0,y0,(59-33*u)*(i.even? ? 1.28 : 0.88),a+1.1*s,s,[LAPIS,'25636c',LAPIS,'5a833e'][i%4])
        xx,yy=pt.call(u+0.034)
        disk(xx,yy,7.4,BLATT,UMBER,2)
        disk(xx-1,yy-1,2.6,IVORY)
      end
      cornflower(-10,0,39,0.16)
    end
  end
  def manuscript
    rng=Random.new(399)
    layer(3) do
      paint(radial(690,300,1076,'fff0bf','efcf93','cd9b60'))
      90.times do
        x=rng.rand*1600
        y=rng.rand*900
        star(x,y,3+rng.rand*12,0.27,4,alpha(BLATT,0.8),alpha(UMBER,0.4),0.7,rng.rand*0.6)
      end
      # Scribed circles remain visible through the gilding.
      at(785,475) do
        [289,308,323,372,382].each{|r|disk(0,0,r,nil,alpha('b98136',0.57),1.4)}
        72.times do |j|
          at(0,0,TAU*j/72) do
            shape(alpha(BLATT,0.36),'ba7d2c',0.95) do
              m(0,-372);l(-12,-335);l(0,-192);l(13,-335)
            end
            oval(0,-363,3.5,7.2,'e6b650')
          end
        end
      end
      # Rich ultramarine and leaf gold margins.
      [1,-1].each do |s|
        at(s==1 ? 0 : 1600,s==1 ? 0 : 900,s==1 ? 0 : PI) do
          shape(LAPIS,UMBER,5) do
            m(-110,-101);l(1200,-56)
            c(826,13,582,-46,377,80)
            c(260,144,219,320,92,426)
            c(19,509,46,700,-48,839)
          end
          44.times do
            x,y=rng.rand*405,rng.rand*407
            next if x+y>389
            star(x,y,rng.rand*9+3,0.43,6,BLATT)
          end
          arabesque(146,118,158,-0.57,-1)
          arabesque(447,7,128,1.89,1)
          arabesque(46,428,136,1.12,1)
          arabesque(1279,894,144,2.17,-1)
          flourish(305,99,108,1.68,-1,'1b6971')
          cornflower(320,180,65,0.2)
          [-0.28,-0.02,0.31].each_with_index do |a,j|
            at(138,242,a) do
              curve(UMBER,4,0,0,86,40,195,8,193,-19)
              disk(193,-19,11+3*j,BLATT,UMBER,2)
              disk(189,-25,3.4,IVORY)
            end
          end
        end
      end
      # Each marginal flower has a visible stem.
      [[497,821,-229,15],[1233,128,337,16],[338,165,-237,59]].each do |xx,yy,u,v|
        curve(UMBER,12,xx,yy,xx+u*0.38,yy-44,xx+u*0.52,yy-67,xx+u,yy+v)
        curve(BLATT,8,xx,yy,xx+u*0.38,yy-44,xx+u*0.52,yy-67,xx+u,yy+v)
      end
      arabesque(1528,78,173,-0.4)
      arabesque(249,832,226,-2.97,1)
      flourish(397,878,182,1.26,1,'266e57')
      flourish(1225,39,128,3.79,1,'45577f')
      cornflower(488,811,80,0.4)
      cornflower(1228,120,60,-0.31)
      curve(UMBER,27,1076,938,1050,732,1295,834,1173,605)
      curve('50723f',20,1076,938,1050,732,1295,834,1173,605)
      curve(IVORY,2,1076,938,1050,732,1295,834,1173,605)
      flourish(1197,720,137,1.56,1,'20616a')
      flourish(1182,789,147,-1.44,-1,'427147')
    end
    noise(0,81,6,0.61,381)
    noise(1,7,3,0.62,637,1.87,0.55)
  end
  def blossom(t)
    f=smooth(0.07,0.65,t)
    pulse=smooth(0.45,0.6,t)*smooth(0.88,0.6,t)
    at(1192+6*sin(9*t),559+24*pulse,-0.24+0.054*cos(8*t),0.88+f*0.2) do
      3.times do |j|
        n=12-j*2
        n.times do |i|
          a=TAU*i/n+j*0.278+0.09*cos(i+7*t)
          h=(252-48*j)*(0.78+0.24*f+0.048*sin(i*9+8*t))
          w=h*(0.34+j*0.045)
          at(0,0,a) do
            col=linear(-w,-72,w*0.7,-h,'661229','b11627','d73532','ef6a48')
            shape(col,UMBER,3.6) do
              m(0,0);c(-w*0.71,-0.46*h,-1.33*w,-h,-0.64*w,-h)
              c(-0.38*w,-h*1.05,0,-h*0.85,0.27*w,-h)
              c(1.12*w,-1.08*h,w,-h*0.34,0,0)
            end
            11.times do |k|
              v=(k-5)*0.09
              curve(alpha(k.even? ? IVORY : ROT,0.51),1.16,0,-15,v*w*2.1,-h*0.55,v*w*1.57,-0.72*h,v*w*1.31,-h*(0.92+0.068*cos(k)))
            end
            curve('f7b779',2.1,-w*0.7,-h*0.93,-0.41*w,-h*1.05,0,-h*0.83,w*0.45,-0.96*h)
          end
        end
      end
      disk(0,0,78,foil(-71,-33,77,54),UMBER,4)
      156.times do |i|
        a=2.4*i
        r=5.84*sqrt(i)
        x,y=coords(0,0,r,a)
        disk(x,y,4.3+0.9*cos(a),i%3==0 ? 'f9be47' : '724123',UMBER,0.86)
        disk(x-1,y-1,1.3,'fff3a7')
      end
    end
  end
  def wing(q,side,scale0=1)
    # The far membrane is foreshortened while the near one pitches forward.
    at(-15,-47,-1.24+side*0.38+0.59*q,scale0*(0.86+0.12*side),scale0*(0.95+q*0.18)) do
      transform(1,0,side*0.26*q,1)
      shape(linear(-75,-120,81,-141,alpha('bdf0dc',0.72),alpha('fffce7',0.86),alpha('bce1db',0.83)),UMBER,4) do
        m(0,0);c(-65,-48,-133,-232,-59,-304)
        c(37,-371,119,-273,58,-141);c(32,-97,28,-53,0,0)
      end
      shape(alpha('d4f7e2',0.29),alpha(UMBER,0.71),1.5) do
        m(0,0); c(-76,-26,-123,-83,-112,-140)
        c(-102,-166,-75,-187,-67,-171); c(-51,-112,-17,-83,0,0)
      end
      5.times{|j|curve(alpha('5a3027',0.64),1.2,-3,-7,-67,-53,-81,-80-j*9,-99+j*7,-118-j*9)}
      [-1,1].each do |v|
        curve('7b4628',2.8,0,0,13*v,-127,73*v,-171,22*v,-299)
        curve('f3ca54',1.6,0,-4,32*v,-92,88*v,-177,38*v,-308)
      end
      5.times do |j|
        y=-107-38*j
        curve(alpha(UMBER,0.75),1.8,-59-j*4,y-8,-36,y+42,31,y+21,50,y-13)
      end
      curve(BLATT,4,6,-12,39,-130,142,-287,-9,-318)
      curve(IVORY,5,-11,-42,-58,-139,-111,-257,-47,-299)
    end
  end

  def honeybee(t)
    f=smooth(0.02,0.62,t)
    g=smooth(0.66,1.07,t)
    hit=smooth(0.49,0.61,t)*smooth(0.76,0.66,t)
    x=479+462*f+184*g+21*sin(8*t)
    y=520-106*sin(PI*f)-39*f-196*g+18*cos(17*t)+23*hit
    tilt=0.04+0.28*f-0.49*g+0.13*sin(10*t)
    wave=sin(TAU*12*t)*(1-0.68*hit)
    rng=Random.new(251)
    size=0.98+0.065*sin(7*t)
    targetx=1193+6*sin(9*t)-x
    targety=547+24*hit-y
    head_a=-0.14+hit*0.31
    ux=(targetx*cos(tilt)+targety*sin(tilt))/size-116
    uy=(-targetx*sin(tilt)+targety*cos(tilt))/size
    tipx0=ux*cos(head_a)+uy*sin(head_a)
    tipy0=-ux*sin(head_a)+uy*cos(head_a)
    at(x,y,tilt,size) do
      wing(wave,-1,0.92)
      2.times do |s|
        3.times do |j|
          offset=-1.0+s*2
          tipx=-244+j*179+46*hit+19*offset
          tipy=166+14*cos(t*23+j+s)*0.66-42*hit-17*s
          knee=[-101+101*j+13*offset,91+33*hit-16*cos(j+14*t)]
          root=[-42+52*j,44]
          endpoint=[tipx,tipy]
          ankle=point(knee,endpoint,0.79)
          ankle[1]+=16
          # Tapered, bristled tibiae, with a soft bend before the toes.
          curve(UMBER,12,*root,root[0]-10,root[1]+13,knee[0]+14,knee[1]-22,*knee)
          curve('af6c31',3,*root,root[0]-10,root[1]+13,knee[0]+14,knee[1]-22,*knee)
          a=atan2(ankle[1]-knee[1],ankle[0]-knee[0])
          len=Math.hypot(ankle[0]-knee[0],ankle[1]-knee[1])
          at(*knee,a) do
            shape(linear(0,-12,0,12,'a7662e','724328','382032'),UMBER,3) do
              m(0,-6);c(len*0.27,-9,len*0.67,-13,len,-4)
              l(len,4);c(len*0.61,17,len*0.23,7,0,8)
            end
            13.times{|i|segment(len*i/13.0,6,len*i/13.0+5,11+3*sin(i),UMBER,1.3)}
          end
          curve(UMBER,5,*ankle,*ankle,tipx-7,tipy-9,*endpoint)
          disk(*knee,5.7,'633621',UMBER,2)
          curve(UMBER,4,*endpoint,tipx+8,tipy-8,tipx+16,tipy+9,tipx+19,tipy-5)
        end
      end
      # Overlapping abdomen plates and hairs.
      7.downto(0) do |j|
        ax=-92-29*j
        ay=21+23*cos(j*0.33+t*5)
        rx=91-8.4*j
        ry=88+14*sin(j*0.53)-1.08*j*j
        black=j.odd?
        at(ax,ay,0.1*cos(j*0.31+t*5)) do
          base=black ? '241c25' : 'd67d20'
          bright=black ? '665449' : 'ffdd78'
          oval(0,0,rx,ry,radial(-11,-ry*0.53,ry*1.51,bright,base,UMBER),UMBER,2)
          42.times do |i|
            a=PI*(0.51+i/41.0)
            xx=rx*cos(a)
            yy=ry*sin(a)
            segment(xx,yy,xx-3-rng.rand*6,yy+6*sin(a),alpha(bright,0.82),1.5)
          end
        end
      end
      disk(0,0,105,radial(-31,-60,152,'c98629','644321','251923'),UMBER,4.6)
      440.times do |i|
        a=2.39996*i+rng.rand*0.14
        r=4.77*sqrt(i)+rng.rand*5
        x0,y0=coords(0,0,r,a)
        tone=clamp(0.47+0.33*cos(a+2)+0.21*rng.rand)
        curve(mix('41252a','ffcb54',tone),1.4,x0,y0,x0-3,y0-5,x0-10,y0+sin(a)*7,x0+12*cos(a)-6,y0+16*sin(a))
      end
      # Compound eye and gilded spirals of the antennae.
      at(116,0,head_a) do
        [-1,1].each do |s|
          xx=127+s*28
          yy=-122+24*sin(14*t+s)+hit*21
          curve(UMBER,6.3,28,-55,94,-150,xx-30,yy-39,xx,yy)
          disk(xx,yy,7.6,BLATT,UMBER,2.8)
        end
        shape(radial(-16,-33,100,'96622e','482724','20141c'),UMBER,3) do
          m(-65,35); c(-117,-39,-24,-111,32,-75)
          c(79,-57,78,-18,94,8); l(88,19);l(103,37)
          c(63,87,-20,105,-65,35)
        end
        73.times do |j|
          a=(j*0.031+2.78)
          x1,y1=79*cos(a),79*sin(a)
          segment(x1,y1,x1-8+rng.rand*5,y1-7-rng.rand*6,'98652d',1.74)
        end
        oval(18,3,49,60,radial(0,-23,75,'406069','192939','181321'),BLATT,4)
        13.times do |j|
          11.times do |i|
            u=(i-5)*8+4*(j%2)
            v=(j-6)*8
            next if (u/46.0)**2+(v/57.0)**2>1
            disk(18+u,3+v,2.7,alpha('becb9a',0.32))
          end
        end
        oval(5,-19,12,16,'fff5ca',nil,1,0.57)
        disk(29,-27,5,IVORY)
        tx=lerp(152,tipx0,hit)
        ty=lerp(39,tipy0,hit)
        curve(UMBER,8,81,29,102,81,tx-27,ty+22,tx,ty)
        curve(BLATT,2.3,83,27,105,77,tx-24,ty+17,tx,ty)
        disk(tx,ty,5.2,'8e4b1c',UMBER,1.8)
      end
      wing(wave,1,1.06)
    end
  end
  def scene(t,_cycle)
    once(:folio){manuscript}
    layer(0) do
      paste(3)
      blossom(t)
    end
    layer(1){honeybee(t)}
    blur(1,2,11,1)
    layer(0,false) do
      mask(2,alpha('672b1d',0.37),14,24)
      paste(1)
      rng=Random.new(442)
      147.times do |j|
        f=(t-0.576-0.069*rng.rand)*2.51
        a=-PI*rng.rand-0.22
        vr=88+530*rng.rand
        x=1194+f*vr*cos(a)-f*f*129
        y=558+f*vr*sin(a)+f*f*197
        k=rng.rand*6+2
        next unless f>0 && f<1
        u=smooth(0,0.1,f)*smooth(1,0.71,f)
        disk(x,y,k,alpha(BLATT,u),alpha(UMBER,u*0.7),0.9)
        glint(x,y,k*3,'fff5b3',u,0.8) if j%5==0
      end
    end
    shader(6) do |s|
      x,y=s.xy
      fibre=s.map(1)-0.5
      stain=s.map(0)-0.5
      rgb=s.rgb(0,x+fibre*1.13,y+stain*2.4)
      r,g,b=rgb
      leaf=(r-b).smoothstep(0.33,0.60)*g.smoothstep(0.34,0.59)
      sweep=(1-((x*0.93+y*0.41-2310*t)/184+stain*0.24).abs).sat
      sheen=leaf*((0.47+0.55*fibre)*sweep+(s.grain*0.21+stain*0.14))
      edge=((x-780).sq*0.00000018+(y-450).sq*0.00000039)
      rgb.map.with_index{|p,k|p*(1.01+0.14*stain+0.094*fibre-edge)+sheen*[1,0.93,0.61][k]+s.grain*0.039}
    end
    6
  end
end
