# frozen_string_literal: true
# Coordinates in the aeroplane frame. X spans the wings, Y drops towards
# the wheels, Z runs from the nose to the tail. Positive depth is farther.
class Atelier
  AIR_RED='c32a1b'
  CARMINE='6b1220'
  SHELL='ffdda1'
  STEEL='495666'

  def flight_path(f)
    u=(f-51)/92.0
    @cx=1011-251*smooth(58,92,f)+67*sin(5.61*u)
    @cy=329+169*smooth(59,98,f)+42*sin(8.7*u)
    @projection=1470.0
    @distance=@projection/(0.072+0.73*smooth(54,110,f)+0.152*smooth(111,147,f))
    yaw=-0.936+1.279*smooth(68,151,f)
    pitch=0.409+0.086*sin(7.6*u)
    bank=0.371*sin(7.57*u-1.24)-0.048
    @cr,@sr=cos(bank),sin(bank)
    @cp,@sp=cos(pitch),sin(pitch)
    @cyaw,@syaw=cos(yaw),sin(yaw)
  end

  def project(x,y,z)
    a=x*@cr-y*@sr
    b=y*@cr+x*@sr
    x1=a*@cyaw+z*@syaw
    z1=z*@cyaw-a*@syaw
    y1=b*@cp-z1*@sp
    z2=b*@sp+z1*@cp
    k=@projection/(@distance+z2)
    [@cx+x1*k,@cy+y1*k,z2]
  end

  def facet(points,color,edge=nil,w=0.85,bias=0)
    pts=points.map{|p|project(*p)}
    dep=pts.sum{|v|v[2]}/pts.size
    @facets<<[dep+bias,pts.map{|p|p[0,2]},color,edge || color,w]
  end

  def rod(a,b,w,c,offset=0,parts=1)
    k=@projection/@distance
    pos=project(*a)
    (1..parts).each do |j|
      u=j.to_f/parts
      next_pt=project(lerp(a[0],b[0],u),lerp(a[1],b[1],u),lerp(a[2],b[2],u))
      @facets<<[(pos[2]+next_pt[2])*0.5+offset,[pos[0,2],next_pt[0,2]],nil,c,w*k]
      pos=next_pt
    end
  end

  def ring3(x,y,z,r)
    samples(48){|u|[x+r*cos(u*TAU),y+r*sin(u*TAU),z]}
  end

  def shell_segment(z0,r0,y0,z1,r1,y1,color,rib=false)
    28.times do |j|
      a=j*TAU/28
      b=(j+1)*TAU/28
      pts=[[r0*cos(a),r0*sin(a)+y0,z0],[r1*cos(a),r1*sin(a)+y1,z1],
           [r1*cos(b),r1*sin(b)+y1,z1],[r0*cos(b),r0*sin(b)+y0,z0]]
      q=a+PI/28
      light=(0.41+0.69*(-sin(q)*0.86-cos(q)*0.36)).clamp(0.0,1.0)
      value=mix(tint(color,0.37),color,light)
      reflection=(0.5+0.5*cos(q+2+@sr*0.47))**48
      value=mix(value,'ffdf95',reflection*0.49)
      facet(pts,value)
      rod(pts[0],pts[3],1.9,'611925',-1.2) if rib
    end
  end

  def wing_point(span,y,z,v,h)
    q=(span.abs/615.0).clamp(0,1)
    tip=1-0.86*smooth(0.908,1,q)**2
    chord=(187-25*q)*tip
    [span,y-24*q*q-h*tip,z+81+22*q+(v-0.5)*chord]
  end

  def wing(y,z,half)
    [1,-1].each do |side|
      # Cambered ribs laid out along the wing with rounded tips.
      ribs=(0..12).map{|n|n*35.0}+[439,456,472,493,521,549,567,582,595,605,612,615]
      ribs.map!{|r|r*side*half}
      rails=[[0,0],[0.04,8],[0.135,13],[0.31,16],[0.66,10],[0.82,6],[1,0],[0.19,-4],[0,0]]
      ribs.each_cons(2).with_index do |(left,right),i|
        stripe=([12,14,15,16].include?(i))
        base=stripe ? SHELL : AIR_RED
        rails.each_cons(2).with_index do |((u,h),(v,h2)),j|
          points=[wing_point(left,y,z,u,h),wing_point(right,y,z,u,h),
                  wing_point(right,y,z,v,h2),wing_point(left,y,z,v,h2)]
          col=if j==6 || j==7
                tint(base,0.49)
              elsif j==0
                stripe ? 'b15f32' : '731627'
              elsif j==1
                stripe ? 'fff5bc' : 'fe692f'
              elsif j==2
                stripe ? 'ffdf9a' : 'f63a19'
              else
                tint(base,(j==5 ? 0.72 : 0.95)+0.038*sin(i*3.11))
              end
          facet(points,col)
          rod(points[0],points[3],1.45,alpha('ffdb95',0.59),-1.3) if j<6
          rod(points[0],points[1],1.48,alpha('571225',0.83),-1.9) if j==5
        end
      end
    end
  end

  def empennage
    [-1,1].each do |sign|
      pts=samples(19) do |t|
        x,z=bez([0,348],[201,394],[239,538],[138,561],t)
        [x*sign,-19,z]
      end
      pts<<[0,-19,570]
      facet(pts,'e4351f','801324',2.3)
      rod([13*sign,-21,528],[156*sign,-21,537],6.4,SHELL,-3,6)
    end
    fin=samples(28) do |u|
      z,y=bez([382,-37],[528,-275],[606,-158],[580,18],u)
      [0,y,z]
    end
    facet(fin,'cc291c','79151c',2.4,-5)
    facet([[0,-136,505],[0,-141,541],[0,4,554],[0,-2,520]],SHELL,nil,1.1,-12)
    rod([0,0,466],[0,49,512],11,'271829',-4)
    facet(samples(25){|u|[5,49+14*cos(u*TAU),512+14*sin(u*TAU)]},'1f1c28','302030',2,-8)
  end

  def rig
    [-1,1].each do |sign|
      [0.115,0.783].each do |v|
        lower=wing_point(396*sign,63,-29,v,9)
        upper=wing_point(420*sign,-154,-123,v,0)
        strut=[62*sign,-44,lower[2]-13]
        mid=wing_point(122*sign,-154,-123,v,0)
        [[lower,upper],[strut,mid]].each do |root,top|
          rod(root,top,9.2,'221729',0,6)
          rod([root[0]-2.2,root[1],root[2]-3],[top[0]-2.2,top[1],top[2]-3],2.45,'dbb36a',-4,6)
          [root,top].each do |x,y,z|
            rod([x-4,y,z],[x+4,y,z],7.7,'522333',-6)
          end
        end
        rod(mid,lower,1.68,'23172b',-2,10)
        rod(upper,strut,1.96,'f6c87f',-2,9)
      end
      # Steel landing struts and rubber wheels with red hubcaps.
      rod([sign*38,39,-113],[sign*145,184,-79],15,'422331',0,5)
      rod([sign*41,44,43],[sign*145,184,-79],13,'3e2833',1,5)
      rod([sign*39,40,-119],[sign*147,180,-84],4,'f1cb87',-7,5)
      x=sign*149
      22.times do |j|
        a=j*TAU/22
        b=(j+1)*TAU/22
        f=lambda{|u,v|[x+u,179+43*cos(v),-97+43*sin(v)]}
        facet([f.call(-14,a),f.call(14,a),f.call(14,b),f.call(-14,b)],
              mix('0c0e19','57454a',0.39-0.35*cos(a)))
      end
      [-1,1].each do |q|
        [44,29,21,9].each_with_index do |r,i|
          pts=samples(27){|u|[x+15*q,179+r*cos(u*TAU),-97+r*sin(u*TAU)]}
          facet(pts,['241a24','9c6c41','ba2c26','f9c464'][i],nil,1.0,-0.65*i)
        end
      end
    end
    rod([-151,186,-98],[151,186,-98],7.6,'312836',0,11)
  end

  def machine(f)
    empennage
    sections=[[-185,91,0],[-169,105,0],[-149,105,0],[-118,101,0],[-104,101,0],
              [-80,97,0],[-10,91,1],[93,77,0],[163,64,0],[223,51,-1],
              [332,38,-8],[385,29,-12],[416,27,-13],[497,19,-15],[557,10,-18]]
    sections.each_cons(2).with_index do |(a,b),j|
      col=if [0,3,11].include?(j)
            'f7ba64'
          elsif [4,12].include?(j)
            'ffedc4'
          else
            AIR_RED
          end
      shell_segment(*a,*b,col,[1,4,8,12].include?(j))
      if j>=5
        [-1,1].each do |sign|
          anchor=lambda do |p,amount|
            z,r,y=p
            [r*sign*sqrt(1-amount**2),y+amount*r,z]
          end
          facet([anchor.call(a,-0.08),anchor.call(b,-0.08),anchor.call(b,0.082),anchor.call(a,0.082)],
                'ffcd77',nil,0.9,-4)
          rod(anchor.call(a,0.129),anchor.call(b,0.129),1.72,'f5ad51',-4,4)
        end
      end
    end
    # A blue curved windscreen and a copper cockpit rim.
    14.times do |i|
      th=i*PI/14
      th2=(i+1)*PI/14
      pt=lambda{|a,h|[53*cos(a),-62-h*sin(a),144-h*0.41]}
      facet([pt.call(th,0),pt.call(th,64),pt.call(th2,64),pt.call(th2,0)],
            mix('346887','cae2d7',0.5+0.46*cos(th)),'638e9a',0.67,-11)
      rod(pt.call(th,64),pt.call(th2,64),4.1,GILT,-12)
    end
    cockpit=samples(31){|u|[42*cos(TAU*u),-59+16*sin(TAU*u),175+81*sin(TAU*u)]}
    facet(cockpit,'241a2b','ae6c33',7,-2)
    wing(-154,-123,1.0)
    wing(63,-29,0.985)
    rig
    # A nine-cylinder radial engine set inside the cowling.
    facet(ring3(0,0,-187,90),'1a1522','fec77d',5,-7)
    9.times do |j|
      a=TAU*j/9
      r=lambda do |d,w,z|
        [d*cos(a)-w*sin(a),d*sin(a)+w*cos(a),z]
      end
      facet([r.call(21,-9,-194),r.call(80,-20,-194),r.call(80,20,-194),r.call(21,9,-194)],
            '384356','090e16',2,-6)
      7.times do |i|
        d=46+i*5
        rod(r.call(d,-15,-199),r.call(d,15,-199),1.9,'c6aa83',-7)
      end
      rod(r.call(23,4,-199),r.call(74,10,-199),3.7,'854b29',-7)
    end
    facet(ring3(0,0,-217,32),'6d5440',SHELL,3,-26)
  end

  def propeller(f)
    # Integrate several poses across a short exposure. Fine arcs on the tips
    # keep the sweep visible where the warm wood crosses a bright cloud.
    point3=lambda do |angle,r,w|
      project(r*cos(angle)-w*sin(angle),r*sin(angle)+w*cos(angle),-253)[0,2]
    end
    2.times do |side|
      13.times do |i|
        a=f*1.289+side*PI-i*0.064
        pts=[[11,-11],[107,-22],[198,-16],[220,-6],[221,3],[203,10],[111,15],[19,7]].map{|r,w|point3.call(a,r,w)}
        polygon(pts,alpha('5b2414',0.093+0.129*(1-i/12.0)))
        pts=[[183,-17],[201,-13],[201,10],[183,13]].map{|r,w|point3.call(a,r,w)}
        polygon(pts,alpha('ffdc7a',0.26))
      end
      path(samples(40){|v|point3.call(f*1.289+side*PI-1.1*v,217,0)},alpha(IVORY,0.37),1.7)
    end
    center=project(0,0,-247)[0,2]
    tip=project(0,0,-285)[0,2]
    7.times do |i|
      z=i/7.0
      pos=point(center,tip,z)
      k=41*sqrt(1-z*z)*@projection/@distance
      disk(*pos,k,radial(tip[0]-7,tip[1]-9,51*(@projection/@distance),'fff5b9','e79838','681f15'))
    end
    glint(*tip,91*(@projection/@distance),'fff9c3',0.54+0.32*cos(f*0.61),0.29)
  end

  def biplane(f)
    flight_path(f)
    @facets=[]
    machine(f)
    @facets.sort_by!{|e|-e[0]}
    @facets.each do |_,points,col,edge,width|
      col ? polygon(points,col,edge,width) : path(points,edge,width)
    end
    propeller(f)
    # A travelling sun catch on the leading edge as the aircraft banks.
    x0=177+278*sin(f*0.1)
    a=project(*wing_point(x0,-154,-123,0.116,11))
    glint(*a[0,2],124,'fff5aa',0.65*(0.5+0.5*sin(f*0.21))**3,0.18)
    blend(:screen){soften(*a[0,2],113,'ffad62',0.18)}
  end
end
