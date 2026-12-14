# frozen_string_literal: true
# Cathedral glass. The frame of the window, back plumage, body and daylight
# are separate planes. All the leadwork is drawn in the same local paths
# as the panes so that the folds keep hold of it.
class Atelier
  LEAD='131322'
  COPPER='d59643'
  def petal_leaf(col,lng,w,edge=LEAD,width=5)
    shape(col,edge,width) do
      m(0,0); c(-w*0.42,-lng*0.17,-w*1.53,-lng*0.58,0,-lng)
      c(w*1.04,-lng*0.59,w*0.64,-lng*0.19,0,0)
    end
  end

  def window
    rng=Random.new(727)
    layer(3) do
      paint(radial(800,545,925,'f8b946','d43c24','411333','08122a'))
      at(800,532) do
        48.times do |j|
          at(0,0,TAU*(j+0.5)/48) do
            base=%w[a41c35 f49b41 8c1735 461a4c 193066 38254a 532345 162042][(j+2)%8]
            [305,460,555,645,730,795,916,1030].each do |r|
              width=r*0.071
              shape(mix(base,'21204d',rng.rand*0.62),LEAD,6) do
                m(0,-r-107);l(width,-r); l(1.4,-r+100);l(-width,-r)
              end
              if r==645 || r==795
                oval(0,-r,width*0.6,56,linear(-width,0,width,0,'a22439','fb7431','7a1a36'),LEAD,6)
                disk(0,-r,15,'ffcb53',LEAD,4)
              end
            end
            segment(0,-220,0,-660,LEAD,4)
          end
        end
        [547,570,625,660,729,766,821,840].each_with_index do |r,j|
          disk(0,0,r,nil,LEAD,j%3==0 ? 14 : 6)
          disk(0,0,r+2,nil,COPPER,2)
        end
        72.times do |j|
          at(0,0,TAU*j/72) do
            shape('b43428',LEAD,5) do
              m(0,-727);l(-34,-744);l(0,-767);l(34,-744)
            end
            disk(0,-745,8,'ffa72f')
          end
        end
      end
      # Vines rooted in the jambs.
      [1,-1].each do |s|
        at(s==1 ? 0 : 1600,0,0,s,1) do
          5.times do |i|
            at(0,208*i) do
              6.times do |j|
                at(60,92,j*TAU/6+0.3) do
                  petal_leaf(linear(0,0,0,-122,'e27833','bc1f44','650c33'),112,43,LEAD,8)
                  petal_leaf('ffb330',65,21)
                end
              end
              disk(60,92,24,'ffcf59',LEAD,8)
            end
          end
        end
      end
    end
  end

  def plume(length,wide,row,saturation,shine)
    # The shafts taper continuously into the vanes.
    at(0,-length,0,wide/154,wide/154) do
      foot=length*154.0/wide
      a=mix(%w[0a675a 0b716c 146672 074d5d][row],'144297',saturation)
      b=mix(%w[8bcc36 2ec288 2aa782 368fb4][row],'c2e354',shine*0.55)
      shape(linear(-76,0,68,0,a,b,a),LEAD,6) do
        m(0,foot)
        c(-12,foot*0.7,-83,180,-84,103)
        c(-87,47,-44,3,0,-19)
        c(61,22,84,56,84,103)
        c(85,157,17,foot*0.87,0,foot)
      end
      # Split the green into curved, irregular panes.
      save do
        shape(nil) do
          m(0,foot)
          c(-12,foot*0.7,-83,180,-84,103)
          c(-87,47,-44,3,0,-19)
          c(61,22,84,56,84,103)
          c(85,157,17,foot*0.87,0,foot)
        end
        clip
        [-1,1].each do |s|
          at(0,0,0,s,1) do
            12.times do |i|
              y=42+i*28+1.65*i*i
              curve(LEAD,3.4,0,y+93,42,y+59,69,y+31,89,y-4)
              curve(alpha('fcd757',0.7),1.8,0,y+96,42,y+62,69,y+34,89,y-1)
              curve(alpha('0c2135',0.65),1.5,0,y+81,42,y+47,69,y+19,89,y-16)
            end
          end
        end
        segment(0,foot,0,73,LEAD,12)
        segment(0,foot,0,73,'ecbd4a',5)
      end
      ring_col=mix('ed9329','ffe297',shine)
      shape(linear(-53,35,44,134,ring_col,'f5b63d','ac5624'),LEAD,5.4) do
        m(0,1);c(-74,43,-97,115,0,193);c(92,119,75,55,0,1)
      end
      shape(radial(-21,61,99,'72f0c0','08a7bf','064272'),LEAD,4) do
        m(0,21);c(-59,59,-56,116,0,163);c(61,117,61,66,0,21)
      end
      shape(linear(-25,44,42,125,'147ccc','2c2198','1e0c5b'),LEAD,4) do
        m(-1,45);c(-56,78,-24,137,0,129);c(32,132,47,72,-1,45)
      end
      shape('080d28') do
        m(-22,93);c(-30,58,25,55,22,90);c(21,111,3,120,-8,105);c(0,103,-3,94,-22,93)
      end
      oval(-11,75,5,10,'57cbdc',nil,1,0.46)
      disk(0,181,4.3,'ffe276')
      disk(0,208,8,'ffde64',LEAD,3.3)
    end
  end

  def spread_tail(t)
    rng=Random.new(118)
    [ [974,27,161], [790,25,148], [637,23,133], [507,21,118] ].each_with_index do |(long,n,width),k|
      half=(n-1)/2
      # Delayed motion propagates from the outside in.
      angles=(0...n).map{|i| (i-half).to_f/half}
      angles.sort_by{|u|[-u.abs,u]}.each do |u|
        time=t-0.041*k-0.056*(1-u.abs)
        f=smooth(-0.11,0.64,time)
        settle=0.085*sin((time-0.48)*13)*smooth(0.48,0.58,time)*smooth(1.03,0.54,time)
        sw=0.61+0.993*f+settle
        angle=u*sw+0.018*sin(12*t+k*0.46-u*4)+0.024*k*(-1)**k
        ln=long+18*sin(u*8+6*t+k)+16*rng.rand+11*cos(13*time+u*5)-51*(1-f)
        shine=0.5+0.5*cos(18*t-angle*4+k*1.6)
        at(800,1057,angle) do
          plume(ln,width*(0.66+0.34*f),k,rng.rand*0.76,shine)
        end
      end
    end
  end

  def peacock_body(t)
    k=smooth(0.08,0.71,t)
    tilt=-0.22+0.32*k+0.064*sin(t*10-0.7)
    d=1.0-k
    hx=690+63*d+23*sin(t*7.4)
    hy=415+69*d+20*cos(t*9.3)
    at(hx,hy,tilt) do
      9.times do |i|
        theta=(i-4)*0.168+0.09*sin(t*9.4+0.17*i)+0.13
        len=168-1.2*(i-4)**2+7*cos(i+3*t)
        at(0,-31,theta) do
          segment(0,21,0,-len,LEAD,7)
          segment(-1,23,-1,-len,'dfba69',2)
          at(0,-len+16) do
            petal_leaf(linear(-14,0,14,-17,'0d396b','26d6bb','264aac'),55,23,LEAD,5)
            disk(0,-29,9,'2a217c',LEAD,3)
            disk(0,-31,3.3,'ffcf68')
          end
        end
      end
    end
    # Tapered path, with feather rows following the curve of the throat.
    frame=lambda do |u|
      p=bez([hx+10,hy+29],[hx+159,hy+125],[740,725],[813,1000],u)
      [p[0],p[1],66-26*sin(PI*u)+205*u**2]
    end
    left=samples(60){|u|x,y,w=frame.call(u);[x-w,y]}
    right=samples(60){|u|x,y,w=frame.call(u);[x+w,y]}
    pts=left+right.reverse
    polygon(pts,linear(595,666,950,666,'041830','0b5f9a','2332a7','100c3b'),LEAD,12)
    save do
      chain(pts)
      clip
      26.downto(0) do |j|
        u=j/26.0
        x,y,w=frame.call(u)
        ww=13+18*u
        count=(w/ww).ceil
        (-count..count).each do |i|
          off=(i+0.5*(j%2))*(ww*1.51)
          v=off/w
          vx=x+off
          vy=y-(0.2+0.14*u)*off.abs
          tone=clamp(0.41+0.54*cos(v*2.9+0.87)+0.05*sin(j*13.2+i*7))
          col=mix('13205a','197ccb',tone)
          high=mix('1f54a0','49f3e5',tone)
          low=mix('090727','1f1597',tone)
          at(vx,vy,-0.21*v) do
            shape(linear(0,-ww,0,ww*1.6,low,col,high),LEAD,2) do
              m(-ww,0);c(-ww*0.83,ww,-ww*0.4,ww*1.25,0,ww*1.4)
              c(0.72*ww,ww,ww*0.79,ww*0.59,ww,0);l(0,-ww)
            end
            curve(alpha('86f5ef',0.6),1.4,-ww*0.6,ww*0.76,-ww*0.4,ww*1.04,0,ww*1.22,ww*0.46,ww*0.94)
          end
        end
      end
      paint(linear(610,990,958,744,alpha('070a37',0.92),alpha('171a98',0.05),alpha('080b28',0.55)))
    end
    at(hx,hy,tilt) do
      shape(linear(-119,-16,-56,40,'ffed86','da8d2d','b9471d'),LEAD,8) do
        m(-44,-7);c(-99,-4,-151,23,-151,63);c(-104,39,-39,49,-11,20)
      end
      curve(LEAD,3,-147,57,-127,34,-82,31,-52,31)
      shape(radial(-4,-51,157,'128eba','0b43a7','121658'),LEAD,7) do
        m(-71,22);c(-86,-43,-31,-78,27,-69);c(87,-60,113,15,119,106)
        c(92,104,52,109,25,93);c(-5,85,-30,49,-71,22)
      end
      shape(linear(-68,-10,29,-53,'ffdf95','fffde4'),LEAD,5) do
        m(-72,-2);c(-40,-57,17,-72,65,-34)
        c(12,-45,-37,-15,-72,-2)
      end
      shape(linear(32,17,74,68,'fffcd6','83cecb'),LEAD,5) do
        m(-45,13);c(-3,26,53,-15,67,-15)
        c(51,10,11,41,11,68);c(-14,58,-37,36,-45,13)
      end
      shape('101437') do
        m(-60,7);c(-26,-25,26,-35,58,-29);c(13,-10,-24,26,-60,7)
      end
      curve('090c21',5,-48,-10,-26,-33,-6,-24,14,-21)
      curve('8adaed',2,-25,-23,9,-33,49,-36,67,-28)
      # Tiny alternating copper and turquoise facets between head and cheek.
      8.times do |j|
        v=j/7.0
        disk(20+65*v,55-33*sin(v*2.23),3.2,j.even? ? '8cc5ee' : 'ebbf68',LEAD,1.2)
      end
      blink=[0.27,0.82].map{|bt|1-0.94*Math.exp(-((t-bt)/0.013)**2)}.min
      at(-22,-4,-0.23,1,blink) do
        oval(0,0,20,17,'eed69b',LEAD,5)
        disk(-2,-1,14,'aa652d')
        gaze=1.7*sin(9*t)+1.1*cos(4*t)
        disk(-5+gaze,-2,10,'070a1c')
        disk(-9,-7,4.8,'fffde8')
        disk(3,3,2,'fff4e6')
      end
      curve('60d5d4',3,-39,-47,4,-78,63,-56,91,-9)
      oval(-84,11,8,3,LEAD,nil,1,-0.24)
      6.times do |i|
        curve(alpha('26bfce',0.85),2.4,83+i*4,82+i*3,69+i*4,54,44+i*7,64,53+i*6,25)
      end
    end
    # Folded shoulders and a pair of sheaves in the foreground.
    [1,-1].each do |s|
      at(807,1027,0,s,1) do
        7.times do |i|
          at(90,55,0.31+0.119*i+0.032*cos(7*t)) do
            lng=381-14*i
            petal_leaf(linear(-58,0,28,-305,'0d1f49','167069','53c68b'),lng,72,LEAD,7)
            petal_leaf(linear(0,-239,0,-36,'ed9b38','733124'),lng*0.88,38)
            petal_leaf('0c2256',lng*0.74,25)
          end
        end
      end
    end
  end

  def scene(t,_cycle)
    once(:window) do
      window
      noise(0,44,5,0.51,900)
      noise(1,8.4,3,0.59,576,1.65,-0.41)
      noise(2,139,4,0.63,277)
    end
    layer(0) do
      paste(3)
      spread_tail(t)
    end
    layer(4){ peacock_body(t) }
    blur(4,5,11,1)
    layer(0,false) do
      mask(5,alpha('05051f',0.69),11,12)
      paste(4)
    end
    sunx=274+1086*smooth(-0.11,1.12,t)
    suny=365-174*sin(PI*t)
    shader(1) do |s|
      x,y=s.xy
      rgb=s.rgb
      luma=s.pixel(0)
      pane=(luma-0.094).smoothstep(0.0,0.145)
      rough=s.map(1)-0.5
      cloudy=s.map(0)-0.5
      wide=s.map(2)-0.5
      foil=s.grad(0,1,2)
      glitter=s.grain
      dx=(x-sunx)*0.0029
      dy=(y-suny)*0.0029
      pool=1/(1+dx.sq+dy.sq)
      focus=1/(1+(dx.sq+dy.sq)*11)
      ribbon=((dx*4.8+dy*3.1+wide*1.7).cos+1)*0.5
      sun=0.72+0.64*pool+0.24*ribbon+0.31*focus
      vignette=((x-790).sq*0.00000043+(y-382).sq*0.0000007).sat
      volume=1+rough*0.75+cloudy*0.8+wide*0.67+glitter*0.095
      scratch=s.slope(1,1,1)+s.slope(0,1,1)*0.8
      relief=(foil+scratch*0.36)*0.32
      lead=(1-pane)*((0.16+foil*0.5+glitter*0.16).max(0))*(0.42+1.2*pool)
      bright=((scratch+0.04)*2.8).sat.sq*(focus*0.41+0.085)
      rgb.each_with_index.map do |p,j|
        col=p*(sun*volume-0.26*vignette)+(relief+bright+lead)*[1.0,0.86,0.75][j]
        col+focus*focus*[0.48,0.315,0.135][j]
      end
    end
    shader(2) do |s|
      f=s.pixel(1).smoothstep(0.54,0.92)
      s.rgb(1).map{|c|c*f}
    end
    blur(2,2,9,2)
    layer(1,false) do
      blend(:screen) do
        paste(2,0.44)
        soften(sunx,suny,210,'ffb143',0.25)
        glint(sunx,suny,134,'fff4bd',0.54+0.22*sin(t*23),-0.14)
        78.times do |i|
          x=(i*597.78)%1600
          y=(i*i*349.16)%891
          v=[0,cos(t*14+i)].max**8
          glint(x,y,9+17*sin(i+1).abs,'fff5cd',0.87*v,0.31+i) if v>0.01
        end
      end
    end
    1
  end
end
