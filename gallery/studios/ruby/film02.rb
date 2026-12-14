# frozen_string_literal: true
# A pair of koi rendered in goldwork and long-and-short stitch.
class Atelier
  METAL='e6bd73'
  STITCH='5f3b33'

  def surface_strip(a,b,ribs,base,edge,width=1.6)
    polygon(a+b.reverse,base,edge,width)
    ribs.times do |j|
      k=(j*(a.length-1).to_f/ribs).round
      segment(*a[k],*b[k],alpha(edge,j.even? ? 0.58 : 0.22),j.even? ? 1.05 : 0.73)
    end
  end

  # Arc-length chain, not an ellipse stretched with the fish. Tangents
  # on the elliptical path turn the head. A travelling wave steers the tail.
  def koi_frame(t,fish)
    once(:orbit) do
      # Arc-length lookup gives the two fish equal swimming speed and the
      # same body length even at the tight end of the pond.
      arc=[[0,1281,453,0]]
      3000.times do |j|
        angle=TAU*(j+1)/3000
        x=798+483*cos(angle)
        y=453+264*sin(angle)
        ss,px,py=arc.last
        arc<<[ss+Math.hypot(x-px,y-py),x,y,angle]
      end
      @perimeter=arc.last[0]
      @orbit=(0..@perimeter.ceil).map do |j|
        k=arc.bsearch_index{|row|row[0]>=j} || arc.length-1
        k=[1,k].max
        u,v=arc[k-1],arc[k]
        a=lerp(u[3],v[3],(j-u[0])/(v[0]-u[0]))
        [798+483*cos(a),453+264*sin(a),atan2(-264*cos(a),483*sin(a))]
      end
    end
    start=(t+0.5*fish+0.114)*@perimeter
    pts=[]
    (-1..86).each do |j|
      u=j/64.0
      idx=(start-u*541.0)%@perimeter
      i=idx.floor
      x,y,a=@orbit[i]
      x1,y1,a1=@orbit[i+1]
      x=lerp(x,x1,idx-i)
      y=lerp(y,y1,idx-i)
      a+=(idx-i)*atan2(sin(a1-a),cos(a1-a))
      flick=sin(TAU*(3*t-0.88*u)+fish*1.1)
      h=9*sin(2*TAU*t+fish*2.1+u*4)+(5+28*u**2)*flick
      pts<<[x-h*sin(a),y+h*cos(a)]
    end
    normals=(1..85).map do |j|
      x=pts[j+1][0]-pts[j-1][0]
      y=pts[j+1][1]-pts[j-1][1]
      r=Math.hypot(x,y)
      [pts[j][0],pts[j][1],-y/r,x/r]
    end
    lambda do |u,v|
      f=[[64.0*u,0].max,83.995].min
      i=f.floor
      a,b=normals[i],normals[i+1]
      [a[0]+a[2]*v+(b[0]-a[0]+(b[2]-a[2])*v)*(f-i),
       a[1]+a[3]*v+(b[1]-a[1]+(b[3]-a[3])*v)*(f-i)]
    end
  end

  def koi_width(u)
    # A domed head, broad shoulders, then a smooth narrow peduncle.
    91*Math.sqrt([1-Math.exp(-u*19.3),0].max)*(0.22+0.78*Math.exp(-((u-0.31)/0.41)**2))
  end

  def koi_brocade(t,fish)
    p=koi_frame(t,fish)
    ca=fish.zero? ? 'ef3a21' : 'f0ae25'
    cb=fish.zero? ? 'fff2d3' : '192a44'
    cc=fish.zero? ? 'bc2026' : 'ad6721'
    fin=fish.zero? ? 'efac95' : '898e94'
    # Forked caudal fin, its individual silk folds ripple at different speeds.
    tip=p.call(0.937,0)
    earlier=p.call(0.891,0)
    dir=atan2(tip[1]-earlier[1],tip[0]-earlier[0])
    ct,st=cos(dir),sin(dir)
    drift=sin(TAU*3*t+fish-1.24)
    [-1,1].each do |side|
      tail=lambda do |u,v|
        tiplen=95+93*v**1.5+9*drift*side
        x=tiplen*u
        cut=0.65*u+0.53*sin(PI*u)
        y=side*(17*v+cut*98*v+18*sin(PI*v)*u+v*5*sin(TAU*2*t+4*v)*u)
        y+=u*x*(0.29*drift-0.23)
        [tip[0]+ct*x-st*y,tip[1]+st*x+ct*y]
      end
      a=samples(30){|u|tail.call(u,0)}
      b=samples(30){|u|tail.call(u,1)}
      endcap=samples(38){|u|tail.call(1,u)}
      color=linear(*tail.call(0,0.3),*tail.call(1,0.7),cc,fin,'fff2d3',ca)
      polygon(a+endcap+b.reverse,color,METAL,2.8)
      47.times do |i|
        v=i/47.0
        path(samples(9){|u|tail.call(u,v)},[METAL,alpha(STITCH,0.4),'fff4d4'][i%3],i%3==2 ? 1.5 : 1)
      end
      path(samples(38){|u|tail.call(0.72+0.035*sin(u*17),u)},alpha(ca,0.75),3)
    end

    [-1,1].each do |side|
      [[0.245,1.0],[0.55,0.55]].each do |u0,scale|
        wave=sin(2*TAU*t+fish+side*0.5)
        a=lambda do |u|
          p.call(u0+scale*(0.095*u+0.091*u*u+wave*0.03*u),side*(50+scale*(186*u-103*u**3+12*wave*u)))
        end
        b=lambda do |u|
          p.call(u0+0.10+scale*(0.13*u-0.05*u**2),side*(34+scale*(50*u+wave*15*u)))
        end
        front=samples(50){|u|a.call(u)}
        back=samples(50){|u|b.call(u)}
        color=linear(*front.first,*front[34],cc,fin,'ffedbf')
        polygon(front+back.reverse,color,METAL,2.5)
        31.times do |j|
          v=j/31.0
          path(samples(12){|u|point(a.call(u),b.call(u),v)},j.even? ? alpha(STITCH,0.34) : 'fff2c4',1.3)
        end
        path(front,METAL,2.7)
      end
    end

    sides=[1,-1].map do |side|
      samples(80){|u|p.call(u,side*koi_width(u))}
    end
    body=sides[0]+sides[1].reverse
    bodycol=linear(*p.call(0,0),*p.call(0.9,0),ca,cb,cb,ca)
    polygon(body,bodycol,'7b4c2e',5.6)
    save do
      chain(body)
      clip
      18.downto(0) do |row|
        u=0.191+row*0.048
        15.times do |j|
          v=(j-7+0.5*(row%2))*0.15
          # Dye patches are fixed to the moving coordinates of the back.
          field=sin(20*u+v*2+3*fish)+sin(11*u-4.0*v)+0.49*cos(v*9+29*u)
          dye=field>0.22 ? ca : cb
          dye=cc if field>1.19
          fade=0.68+0.42*cos(1.56*v)
          c0=tint(mix(dye,'fff0ca',0.25),fade)
          c1=tint(dye,fade*0.8)
          q=lambda do |du,dv|
            uu=u+du
            p.call(uu,koi_width(uu)*(v+dv))
          end
          path_color=linear(*q.call(-0.035,0),*q.call(0.055,0),c1,c0,dye)
          shape(path_color,alpha('553129',0.59),1.5) do
            m(*q.call(-0.05,-0.10))
            l(*q.call(0,-0.102))
            c(*q.call(0.062,-0.094),*q.call(0.062,0.094),*q.call(0,0.102))
            l(*q.call(-0.05,0.10))
          end
          curve(alpha('ffe7a3',0.85),1.31,*q.call(0.008,-0.088),*q.call(0.053,-0.071),*q.call(0.053,0.072),*q.call(0.008,0.088))
          3.times do |k|
            segment(*q.call(0.021,0.047*(k-1)),*q.call(0.039,0.036*(k-1)),alpha('fff3d0',0.38),1)
          end
        end
      end
      # Soft satin facing over the head.
      headside=samples(40){|v| p.call(0.238+0.052*cos(PI*v),koi_width(0.22)*(1-2*v))}
      head=sides[0].first(24)+headside+sides[1].first(24).reverse
      polygon(head,radial(*p.call(0.14,13),122,mix(ca,'fff4d4',0.43),ca,cc),METAL,2)
      42.times do |i|
        v=i/21.0-1
        a=p.call(0.041+0.045*v.abs,v*45)
        b=p.call(0.22-0.039*v.abs,v*77)
        curve(alpha('ffe6c5',0.36),1.15,*a,*point(a,b,0.38),*p.call(0.19,v*78),*b)
      end
      [-1,1].each do |k|
        line('ffe7b1',2.2) do
          m(*p.call(0.149,k*80));c(*p.call(0.21,k*75),*p.call(0.193,k*33),*p.call(0.121,k*26))
        end
        line(alpha('6e2730',0.82),4.1) do
          m(*p.call(0.178,k*93));c(*p.call(0.224,k*79),*p.call(0.209,k*51),*p.call(0.188,k*44))
        end
      end
      # The ridge catches light as the fish rolls.
      ridge=samples(28){|u|p.call(0.3+0.48*u,5*sin(11*u+TAU*t))}
      path(ridge,alpha('3e2131',0.55),13)
      path(ridge,alpha(METAL,0.74),9)
      path(ridge,'ffefbb',2.2)
    end
    polygon(body,nil,METAL,2.3)
    [-1,1].each do |s|
      x,y=p.call(0.092,s*65)
      disk(x,y,12.5,STITCH,'e3b26b',3)
      disk(x,y,8.5,'0c1723','f39618',1.7)
      disk(x-3.1,y-3.7,3.9,'f7ffe7')
      a=p.call(0.018,s*22)
      b=p.call(0.022,s*66)
      d=p.call(0.111,s*(90+8*sin(3*TAU*t)))
      e=p.call(0.152,s*100)
      curve('77502b',5,*a,*b,*d,*e)
      curve('ffdaa2',2.5,*a,*b,*d,*e)
    end
    path(samples(19){|v|p.call(0.013+0.005*cos(TAU*v),28*(1-2*v))},STITCH,3.2)
  end

  def pad(x,y,r,a,col)
    at(x,y,a,r/100.0) do
      boundary=lambda do |u|
        ang=0.17+u*(TAU-0.34)
        rad=100+1.4*sin(12*ang)+1.2*cos(21*ang)
        [rad*cos(ang),rad*sin(ang)]
      end
      pts=samples(145){|u|boundary.call(u)}
      polygon([[0,0]]+pts,radial(-8,-15,119,'7ca569',col,'155550'),'d3b663',2)
      108.times do |i|
        dest=boundary.call(i/108.0)
        k=i%9==0
        curve(alpha(k ? 'f6d380' : 'bdd69b',k ? 0.77 : 0.26),k ? 1.4 : 0.75,0,0,*(point([0,0],dest,0.56)),dest[0]*0.73-dest[1]*0.064,dest[1]*0.73+dest[0]*0.064,*dest)
      end
      disk(0,0,5.4,METAL)
      [[43,32,6],[34,21,3],[-10,-74,8]].each do |xx,yy,rr|
        disk(xx,yy,rr,alpha('264851',0.55),'dbedaf',1.1)
        disk(xx-0.3*rr,yy-0.3*rr,0.23*rr,'f4ffc8')
      end
    end
  end

  def silk_lotus(x,y,r,t)
    at(x,y,t*0.036,r/127.0) do
      3.times do |level|
        n=14-2*level
        n.times do |j|
          a=TAU*j/n+0.269*level
          k=109*(1-level*0.257)*(1+t*0.107+0.038*sin(j*7.2))
          w=34-level*2
          at(0,0,a) do
            shape(linear(0,-14,0,-k,'e46767','ffbbaa','ffe8cf','e57583'),'dda06c',1.8) do
              m(0,2);c(-0.73*w,-0.18*k,-1.43*w,-0.66*k,0,-k)
              c(1.24*w,-0.63*k,0.8*w,-0.13*k,0,2)
            end
            (-5..5).each do |v|
              curve(alpha('fffed8',v.even? ? 0.55 : 0.35),1.4,0,1,v*w*0.12,-0.13*k,v*w*0.22,-0.52*k,v*1.1,-0.88*k)
            end
          end
        end
      end
      61.times do |i|
        xx,yy=coords(0,0,2.35*sqrt(i),2.4*i)
        disk(xx,yy,2.83,i.even? ? 'f4b630' : 'ffec80','a74930',0.75)
      end
    end
  end

  def scene(_progress,t)
    once(:thread) do
      noise(0,38,3,0.61,472)
      noise(1,2.7,2,0.53,1123,6.8,0.26)
      layer(3) do
        paint(radial(750,455,935,'145362','103c4e','082335','04192d'))
        rng=Random.new(15)
        45.times do |i|
          x=rng.rand*1760-80
          y=rng.rand*977-55
          rr=rng.rand*67+32
          start=rng.rand*TAU
          5.times do |j|
            ring(x,y,rr+j*4.7,start,start+3.7,alpha('6aa9a1',0.24+0.075*(j%2)),j.even? ? 1.36 : 0.9)
          end
        end
        16.times do |i|
          x=800+491*cos(TAU*i/16)
          y=450+258*sin(TAU*i/16)
          3.times{|j|disk(x+15*j,y+6*sin(j),2+rng.rand*4,nil,alpha('ecbe68',0.71),1)}
        end
      end
      layer(4) do
        [[56,214,207,0.38,'38745d'],[246,27,139,1.63,'386443'],[45,481,92,-0.64,'246557'],
         [1334,835,173,2.15,'226254'],[1582,597,186,3.56,'4c7943'],[1041,933,114,-0.18,'577040'],
         [1250,-47,101,3.5,'2a6553'],[440,878,119,1.7,'387856'],[97,912,165,2.1,'336c50']].each{|args|pad(*args)}
      end
      blur(4,5,12,2)
    end
    layer(1) do
      koi_brocade(t,0)
      koi_brocade(t,1)
    end
    blur(1,2,9,1)
    layer(0) do
      paste(3)
      12.times do |i|
        x,y=koi_frame(t-i/135.0,i%2).call(0.956,0)
        r=21+i*5
        a=atan2(y-450,x-800)
        ring(x,y,r,a-1,a+1,alpha('82d1be',0.53-0.03*i),1.7)
      end
      mask(2,alpha('010c1a',0.76),15,21)
      paste(1)
      [[315,688],[1248,207],[863,351]].each_with_index do |(x,y),k|
        3.times do |j|
          f=(2*t+j/3.0+k*0.16)%1
          disk(x,y,26+108*f,nil,alpha('f3c474',0.87*(1-f)*smooth(0,0.12,f)),1.53)
        end
      end
      9.times do |j|
        theta=TAU*(t+j*0.211)
        x=802+cos(theta)*(179+cos(j*19)*108)
        y=445+sin(theta)*(66+sin(j*15)*66)
        at(x,y,-theta+1.4*sin(j+t*TAU),0.76+sin(j*83)*0.35) do
          shape(linear(-15,0,13,0,'cb6370','ffd6c7','ffffd4'),'e8b88a',1) do
            m(0,18);c(-4,5,-23,-5,-4,-24);c(8,-21,20,-6,0,18)
          end
          curve('fff3c0',0.9,0,18,-4,8,-7,-13,-6,-17)
        end
      end
      mask(5,alpha('091c2a',0.75),13,20)
      paste(4)
      silk_lotus(154,160,181,cos(t*TAU))
      silk_lotus(1446,791,152,sin(t*TAU))
      silk_lotus(1490,39,89,sin(t*TAU+2))
      39.times do |i|
        x=(i*683.6)%1600+16*cos(TAU*t+i)
        y=(i**2*21.3)%896+19*sin(TAU*t+i)
        f=sin(TAU*2*t+i)
        disk(x,y,1.7+f,'fcca7a')
        glint(x,y,17,'fff8c0',f**10,0.49)
      end
    end
    shader(6) do |s|
      x,y=s.xy
      # Interleaved warp and weft, plus metallic thread that catches at an angle.
      knot=s.map(1)-0.5
      broad=s.map(0)-0.5
      yarn=((x*2.18+broad*1.9).sin*(y*2.38+knot*1.3).sin)
      ridge=s.grad(0,-1,-1)
      silk=((x*0.008+y*0.003+TAU*t+broad*0.33).cos*0.5+0.5).sq
      gain=0.89+knot*0.26+yarn*0.085+0.15*silk+0.14*broad
      glare=ridge*0.14+(ridge.abs*0.23+0.031)*silk+0.038*s.grain
      s.rgb.map.with_index{|c,k|c*gain+glare*[1,0.92,0.72][k]}
    end
    6
  end
end
