# frozen_string_literal: true
# A tunnel book cut from dyed paper, built front to back in separate planes.
class Atelier
  def cut_sheet(z,t,shade,dx=0)
    # Pin each cut edge to its own depth. The light strikes from the left.
    view=0.88+0.42*t
    mag=1.0+z*(view-1)
    x=800+(115-291*t)*z+dx
    y=450+z*(51*sin(PI*t)-40*t)
    layer(1) do
      at(x,y,0,mag) do
        translate(-800,-450)
        yield
      end
    end
    blur(1,2,3.3+7.1*z,1)
    layer(0,false) do
      mask(2,alpha('04122a',shade),-5-7*z,7+9*z)
      mask(1,alpha('fffbea',0.75),-1.2,-1.6)
      paste(1)
    end
  end

  def glacier(k,base,col,seed)
    r=Random.new(seed*23)
    xs=(-320..1970).step(126).to_a
    peaks=xs.map.with_index do |x,j|
      [x+r.rand*97,base-(50+r.rand*272)*k]
    end
    peaks.each_cons(2).with_index do |(a,b),i|
      x0=a[0]-327*k
      y0=base+123
      x,y=a
      dx=114+122*r.rand
      px=x+61*k
      py=y+68*k
      c=mix(col,'ffffff',r.rand*0.08+0.02)
      polygon([[x0,y0],[x-101*k,y+81*k],[x-64*k,y+76*k],[x,y],[px,py],[x+dx,base],[x+dx,y0]],c)
      polygon([[x,y],[px,py],[x+dx,y0],[x+58,base]],mix(c,'2c7f9d',0.41))
      polygon([[x,y],[x-7*k,y+72*k],[x-31*k,y+53*k],[x-57*k,y+89*k],[x-54*k,y+69*k],[x-77*k,y+75*k]],mix(c,'ffeedf',0.72))
      polygon([[x,y],[px,py],[x+35*k,y+48*k],[x+38*k,y+79*k]],mix(c,'fffde7',0.28))
      3.times do |j|
        u=31+27*j
        polygon([[x-u,y+92+u*0.7],[x-u+13,base+73],[x-u-48,base+73]],alpha('f3f7db',0.17))
      end
    end
    box(-400,base+84,2430,787,col)
  end

  def fir(x,y,h,col,seed)
    rng=Random.new(seed)
    at(x,y,rng.rand*0.19-0.095,h/210.0) do
      shape(col) do
        m(-4,2);l(-1,-192);l(6,2)
      end
      7.times do |j|
        u=-206+22*j
        span=16+5.6*j
        drop=29+3*j
        [1,-1].each do |s|
          at(0,u,0,s,1.0) do
            shape(col) do
              m(-2,-8)
              l(span*0.68,drop*0.58); l(span,drop*0.66)
              l(span*0.79,drop*0.75);l(span*1.15,drop*1.08)
              l(span*0.61,drop*0.96);l(span*0.79,drop*1.2);l(-2,drop)
            end
            polygon([[0,-8],[span*0.68,drop*0.58],[span,drop*0.66],[0,drop*0.65]],
                    alpha(s>0 ? 'cde6dc' : '09162f',0.13+0.14*rng.rand))
          end
        end
      end
    end
  end
  def crag(x,y,w,h,top,shade,seed)
    rng=Random.new(seed)
    at(x,y) do
      xx=-w*0.5
      while xx<w*0.5-2
        b=[14+rng.rand*77,w*0.5-xx].min
        yy=rng.rand*22
        len=h*(0.71+0.36*rng.rand)
        c=mix(shade,top,rng.rand*0.62)
        poly=[[xx-2,yy],[xx+b,yy+8],[xx+b+11,len*0.78],[xx+b*0.64,len],[xx+b*0.27,len*0.96],[xx-8,len*0.74]]
        polygon(poly,linear(xx,0,xx+b,len,c,shade))
        polygon([[xx,yy],[xx+12,len*0.54],[xx+b*0.64,len],[xx-8,len*0.74]],alpha('06112a',0.27))
        polygon([[xx+b*0.77,yy],[xx+b,yy+8],[xx+b+11,len*0.78],[xx+b*0.78,len*0.83]],alpha('cbfff4',0.15))
        if b>36
          4.times do |j|
            t=j*0.21+0.09
            u=xx+b*t
            extend=0.14+0.32*(1+cos(t*39+xx))
            polygon([[u,yy+6],[u+4,yy+6],[u+10,extend*len]],alpha('5796a1',0.36))
          end
        end
        xx+=b
      end
      polygon([[-w*0.515,16],[-w*0.49,2],[-w*0.25,4],[w*0.30,-1],[w*0.46,2],[w*0.51,18],[w*0.44,31],[-w*0.48,30]],top)
    end
  end
  def temple(x,y,k,levels,t)
    dark='21304e'
    at(x,y,0,k) do
      box(-132,-18,264,18,'39576b')
      box(-147,-21,294,7,'f6d59e')
      y=-18
      levels.times do |j|
        w=111-13*j
        h=53-3.7*j
        at(0,y) do
          box(-w,-h,w*2,h,'833740')
          box(w*0.44,-h,w*0.56,h,'522c44')
          8.times do |i|
            px=-w+9+i*w*0.24
            wood=linear(px,-h,px,0,'671527','b73825','ce5232')
            box(px,-h,7,h,wood)
            next if i==7
            lit=smooth(0.03*j+0.024*i,0.27+0.084*j+0.023*i,t)
            col=mix('627f84','ffcc6c',lit)
            box(px+8,-h+6,w*0.24-9,h-9,col)
            box(px+9,-h*0.49,w*0.24-9,2,dark)
            box(px+0.13*w+3,-h+6,1.8,h-8,dark)
          end
          box(-w-16,-9,w*2+32,10,'ce5129',dark,1.5)
          box(-w-18,-13,w*2+36,5,'fcb35c')
          18.times{|i|box(-w-9+(2*w+18)*i/17.0,-20,3.3,13,'b6382f')}
          box(-w-13,-21,w*2+26,3.7,'ff8c41')
          # Rafter folds and a snow line on the curved roof.
          at(0,-h) do
            shape(dark) do
              m(-w*1.43,-31);c(-w,-14,-0.39*w,-36,0,-67)
              c(0.33*w,-36,w,-14,w*1.43,-31)
              l(w*1.1,7);l(-w*1.1,7)
            end
            shape('087286') do
              m(-w*1.43,-31);c(-w,-14,-0.39*w,-36,0,-67)
              l(w*0.39,-5);l(-w*1.1,-3)
            end
            curve('d8f1df',5,-w*1.43,-31,-w,-14,-0.39*w,-36,0,-67)
            curve('d8f1df',4,0,-67,0.33*w,-36,w,-14,w*1.43,-31)
            curve('cf6337',3.4,-w*1.38,-19,-w,4,w,4,w*1.38,-19)
            21.times do |i|
              u=i*0.1-1
              segment(w*u*0.48,-49+19*u.abs,w*u*1.16,-6-13*u.abs,alpha('87bbbd',0.59),1.36)
            end
            [-1,1].each do |s|
              segment(s*w*1.31,-20,s*w*1.31,4,'6d3333',2)
              oval(s*w*1.31,7,5,9,'ff9538','942c2f',2)
              disk(s*w*1.31,7,2.4,'ffe283')
            end
          end
        end
        y-=h+40
      end
      segment(0,y,0,y-91,'142b43',4.1)
      6.times{|j|oval(0,y-42-j*7.5,13-1.5*j,3,'815442','e6b675',1)}
      disk(0,y-95,5,'ecaf56')
    end
  end
  def moonbridge(t)
    # Both sides of a single contour meet on dry land.
    shape('872339') do
      m(351,550);c(532,485,634,388,906,519)
      l(914,637);c(749,418,533,515,348,670)
    end
    curve('d35b37',6,914,616,738,413,525,505,348,643)
    21.times do |j|
      p=bez([351,551],[532,485],[634,388],[906,519],j/20.0)
      q=bez([348,659],[533,515],[749,424],[914,634],j/20.0)
      segment(*p,*q,alpha('5b2743',0.54),3)
    end
    [0,1].each do |level|
      base=[[351,550],[532,485],[634,388],[906,519]].map{|x,y|[x,y-level*34]}
      curve('df4735',level==0 ? 16 : 6,*base.flatten)
      curve('ffcf92',level==0 ? 4.4 : 2.5,*base.flatten.each_with_index.map{|x,i|i.even? ? x : x-4})
    end
    23.times do |i|
      x,y=bez([351,550],[532,485],[634,388],[906,519],i/22.0)
      segment(x,y,x,y-45,'9a2531',5.1)
      disk(x,y-45,4,'ffc276')
      next if i%4!=1
      oval(x,y-61,10,15,'ff713b','852133',2)
      disk(x,y-62,5.3,'ffe699')
      blend(:screen){soften(x,y-61,25,'ff8e33',0.42+0.19*sin(i+16*t))}
    end
  end
  def falls(t)
    k=TAU*t
    16.times do |i|
      x=498+18*i
      top=562+10*sin(7*i)
      w=34+12*cos(i)
      base=885+31*sin(i+k)
      dx=27*cos(i*1.62)
      shape(linear(x,top,x,base,%w[71caca 55d1d6 b4e3cf 69bbc9][i%4],'65c4d3','bff3e8')) do
        m(x,top);c(x+dx,top+116,x+dx*0.7,base-146,x+dx*2,base)
        l(x+w+dx,base);c(x+w+dx,base-127,x+dx+w,top+83,x+w,top)
      end
      4.times do |j|
        f=(t*3.9+j*0.246+i*0.13)%1
        xx=x+11+f*dx
        yy=top+(base-top)*f
        len=21+16*sin(9*i+11*j)
        polygon([[xx-3,yy-len],[xx,yy+len],[xx+5,yy-len]],alpha('eefff4',0.82*sin(PI*f)))
      end
    end
    28.times do |i|
      x=477+i*11.7
      y=569+6*sin(t*15+i*0.42)
      oval(x,y,16.3,13+4*cos(i*3.1+t*16),i%3==1 ? 'b3ece1' : '84d8d7')
    end
    32.times do |j|
      x=437+j*14+4*cos(j+k)
      y=807+39*cos(j+21*t)
      disk(x,y,32+13*sin(j),j.even? ? '9ddedd' : 'd9f2e8')
    end
  end

  def crane(x,y,k,t,bank)
    # Folded triangles in a common camera. Each wingtip travels on an arc.
    at(x,y,bank,k) do
      a=0.71+0.77*cos(t*TAU)
      cam=lambda do |u,v,d|
        f=540.0/(540.0-d)
        [u*f,(v+d*0.22)*f]
      end
      sheet=lambda do |a,b,c,paint|
        polygon([a,b,c],paint,alpha('b8b0b3',0.7),0.8)
      end
      front=cam.call(54,3,5)
      rear=cam.call(-47,2,0)
      belly=cam.call(0,34,6)
      [-1,1].each do |s|
        if s>0
          back=cam.call(-139,-83,0)
          neck=cam.call(118,-108,0)
          beak=cam.call(167,-73,0)
          sheet.call(rear,back,belly,'d3c6b3')
          sheet.call(rear,back,cam.call(-14,-18,6),'fff7df')
          sheet.call(belly,front,neck,'f7e2cc')
          sheet.call(front,cam.call(7,-11,0),neck,'fffbe5')
          sheet.call(neck,beak,cam.call(107,-83,0),'d44025')
          sheet.call(neck,cam.call(80,-23,0),front,'daa892')
          sheet.call(front,rear,belly,'dbbfad')
          sheet.call(front,rear,cam.call(2,-20,0),'fffce5')
        end
        wing=cam.call(-85,-175*sin(a),s*175*cos(a))
        crease=cam.call(-18,-50*sin(a)+11,s*61*cos(a))
        p1=s<0 ? 'ede9dc' : 'fff8df'
        p2=s<0 ? '9fa9b0' : 'd3b6a9'
        sheet.call(front,crease,wing,p1)
        sheet.call(rear,crease,wing,p2)
        sheet.call(rear,crease,front,s<0 ? 'ebccb2' : 'f1e1ce')
        sheet.call(wing,point(crease,front,0.29),crease,s>0 ? 'ecbd95' : 'b1b7ba')
      end
    end
  end

  def scene(t,_cycle)
    once(:paper) do
      noise(0,2.2,2,0.33,547,2.53,1.61)
      noise(1,102,6,0.51,876)
    end
    layer(0) do
      paint(linear(0,0,0,670,'27527d','76b7c2','ffe1b2','ffd788'))
      x=619-58*t
      y=313-155*t
      soften(x,y,289,'fff3af',0.69)
      disk(x,y,114,linear(x,y-111,x,y+97,'fff4bd','ffba78'))
      16.times do |j|
        x0=83*j-123+152*t
        y0=95+(151*j)%275
        oval(x0,y0,81+63*cos(2.7*j),7.1+3.5*cos(j+7*t),alpha('fff1d8',0.33))
      end
    end
    cut_sheet(0.12,t,0.14){glacier(1.03,468,'98babe',3)}
    cut_sheet(0.23,t,0.24) do
      glacier(0.87,547,'6098a6',34)
      20.times{|i|fir(6+i*78,615+57*cos(i*0.36),112+69*sin(i*1.87),'427a8a',i)}
    end
    cut_sheet(0.35,t,0.27) do
      crag(1371,424,460,803,'3e7981','163d61',71)
      temple(1328,432,0.67,3,t)
      10.times{|i|fir(1153+i*39,435,102+64*sin(i*8.1),'195568',i)}
      crag(274,424,316,713,'27727f','164260',82)
      7.times{|i|fir(113+i*50,436,148+73*sin(i*3.39),'175267',i)}
    end
    cut_sheet(0.54,t,0.42) do
      crag(653,542,551,601,'308890','0a4768',18)
      falls(t)
      moonbridge(t)
      crag(276,540,369,684,'195664','143050',279)
      crag(1068,537,462,702,'286877','132d55',58)
      temple(1032,541,0.97,4,t)
      [847,1206,1253,1273,337,271].each_with_index{|x,j|fir(x,562,119+79*cos(j*2.5),'103d56',41+j)}
      2.times{|i|fir(173+76*i,582,312-i*47,'123c50',108+i)}
    end
    layer(0,false) do
      # Paper streamers of mist come through the gorge.
      9.times do |j|
        x=98+j*154+131*sin(t*2.81+j)
        y=677+61*sin(j*3.65+t*1.91)
        oval(x,y,171+88*sin(j),5+j,alpha('b4f2e8',0.24))
      end
    end
    layer(0,false) do
      3.times do |i|
        f=t+0.078*(i-1)
        crane(337+1063*f-306*i,173+110*sin(PI*f+1.14)+33*i,0.57-i*0.09,t*3+i*0.27,-0.08+0.13*sin(t*5+i))
      end
      21.times do |i|
        u=(i*0.21+t*0.39)%1
        xx=475+144*cos(i*17.31)+u*(358+216*sin(i))
        yy=456-u*557
        v=(0.68+0.29*cos(i))*smooth(0,0.1,u)
        next if v<0.001
        at(xx,yy,0.08*sin(i+5*t),v) do
          soften(0,0,38,'ffbd72',0.47)
          polygon([[-8,-11],[7,-11],[6,9],[-6,9]],linear(0,-12,0,11,'ec542a','ffe177','c63521'),'9d3637',1.1)
          segment(-5,8,5,8,'6f3742',2)
        end
      end
    end
    cut_sheet(0.92,t,0.47) do
      crag(27,709,798,484,'135465','10253b',931)
      crag(1424,681,807,508,'134b54','0a263f',27)
      7.times{|j|fir(-125+j*83,739,266+146*cos(2.1*j),'072c44',38+j)}
      8.times{|j|fir(1111+j*84,721,167+j*39,'082942',75+j)}
    end
    cut_sheet(1.33,t,0.49) do
      2.times do |s|
        at(s==0 ? 0 : 1600,0,0,s==0 ? 1 : -1,1) do
          shape('081b36') do
            m(-547,-316);l(-358,-316);l(-301,354);l(19,789);l(247,845);l(431,891);l(694,997);l(708,1311);l(-547,1311)
          end
          7.times{|i|fir(-193+94*i,889+i*14,1150-i*153,'06172c',128+i+s*22)}
          7.times do |j|
            x=-104+54*j
            y=804+22*j
            7.times do |m|
              at(x,y,-1.11+0.33*m+0.032*sin(t*5+j),0.82+0.18*cos(j)) do
                shape(m.even? ? '0a2136' : '0a3246') do
                  m(0,0);c(-23,-38,-7,-92,0,-114);c(20,-70,13,-43,0,0)
                end
                segment(0,0,0,-84,'124158',1.7)
              end
            end
          end
        end
      end
    end
    layer(0,false) do
      # One crane glides through the near plane before the camera clears the trees.
      f=t
      crane(79+1514*f,593-163*sin(1.12*PI*f)+51*cos(7*f),0.89+0.67*f,2.36*t,-0.22+0.31*sin(4.2*t))
      119.times do |i|
        x=(147.2*i-200*t+68*sin(i+6*t))%1640-20
        y=(i*i*61.79+524*t)%933-13
        oval(x,y,1.6+1.4*sin(i),2.1+1.6*cos(i),alpha('fff4cb',0.72),nil,1,i+3*t)
      end
    end
    shader(6) do |s|
      x,y=s.xy
      fibers=s.map(0)-0.5
      shade=s.map(1)-0.5
      vig=(x-779).sq*0.00000024+(y-413).sq*0.00000064
      texture=fibers*0.058+shade*0.045+s.grain*0.045
      s.rgb.map{|c|c*(1.042-vig)+texture*(0.6+c)}
    end
    6
  end
end
