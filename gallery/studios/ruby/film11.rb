# frozen_string_literal: true
# A millefleur tapestry. Hooves travel through a planted interval and an
# airborne interval, with a three-link chain on each side of the horse.
class Atelier
  DARK='311729'
  GOLD='e4ab51'
  CREAM='fff4cc'
  INK='193e47'
  RUBY='a6162b'

  def bobbin_rose(x,y,r,col)
    at(x,y,0.18,r/22.0) do
      5.times do |j|
        at(0,0,TAU*j/5){oval(0,-13,8.7,10,col,DARK,1.5)}
      end
      disk(0,0,7.2,GOLD,DARK,2)
    end
  end
  def herb(x,y,r,a,c)
    at(x,y,a,r) do
      curve('85a465',3,0,0,4,-37,-16,-39,1,-71)
      [1,-1].each do |s|
        at(s*1,-11+s*6,0,s,1) do
          shape('658853',DARK,1.4) do
            m(0,-3);c(3,-38,28,-26,34,-38);c(36,-16,20,-15,0,0)
          end
          curve('b1b66c',2,6,-8,10,-19,24,-15,29,-29)
        end
      end
      bobbin_rose(0,-71,18,c)
    end
  end

  def citadel(t)
    x=1456-1106*t
    at(x,288,0,0.79) do
      [-273,-111,49,199,331].each_with_index do |u,j|
        y=87*cos(j*2.09)
        box(u-64,y-54,128,306,'b3966d',DARK,3.5)
        box(u+15,y-54,49,299,'675048')
        polygon([[u-79,y-51],[u-20,y-179],[u+70,y-51]],INK,GOLD,3.1)
        polygon([[u-79,y-51],[u-20,y-179],[u+9,y-51]],'597a74')
        segment(u-20,y-174,u-20,y-226,GOLD,3)
        shape('e98a41') do
          m(u-20,y-226);c(u-50,y-216,u-56,y-241,u-107,y-219)
          c(u-58,y-216,u-48,y-194,u-20,y-206)
        end
        5.times{|i|box(u-61+i*26,y-69,17,29,'b69d6d',DARK,2)}
        2.times do |a|
          3.times{|k|box(u-43+29*k,y-21+76*a,12,33,'283a42',GOLD,1.2)}
        end
      end
      box(-376,111,775,315,'a57d53',DARK,6)
      21.times{|j|box(-378+j*38.1,84,23,50,'a57d53',DARK,3)}
    end
  end
  def forest(t)
    paint(radial(772,451,1000,'bb2d3f','91152b','5a1527'))
    rng=Random.new(3920)
    207.times do |i|
      x=(rng.rand*1800-t*409)%1800-100
      y=rng.rand*695
      r=0.34+0.56*rng.rand
      a=rng.rand-0.5
      col=%w[e0b474 c88d66 d78c6e 8d964d][i%4]
      herb(x,y,r,a,col)
    end
    citadel(t)
    9.times do |i|
      x=(381*i-t*1414)%3429-449
      next if x< -292 || x>1892
      y=601+55*sin(i)
      k=0.88+0.11*cos(i*0.83)
      at(x,y,0,k) do
        shape('64382b',DARK,4) do
          m(-51,69);c(-22,-81,12,-257,-8,-552)
          c(47,-441,26,-160,47,99)
        end
        curve('a26039',6,-17,48,19,-127,1,-352,4,-522)
        [-1,1].each do |s|
          (i%3==0 ? 3 : 4).times do |j|
            u=-156-111*j
            v=122+67*cos(j+i*0.52)
            curve(DARK,15,6,u+37,s*64,u+3,s*99,u-18,s*v,u-119)
            curve('865234',10,6,u+37,s*64,u+3,s*99,u-18,s*v,u-119)
            9.times do |q|
              a=q*TAU/9+sin(j+i)
              x0=s*v+45*cos(a)
              y0=u-131+38*sin(a)
              at(x0,y0,a+PI*0.5,1,0.56+0.49*cos(i+j*2.1)**2) do
                shape(%w[184638 34533a 365442 245046][(i+j)%4],DARK,2.4) do
                  m(0,45);c(-42,31,-38,-17,0,-48);c(41,-9,42,15,0,45)
                end
                segment(0,35,0,-34,'90914c',2.4)
                4.times{|u|segment(0,18-u*12,14-31*(u%2),6-u*12,'928749',1.8)}
              end
            end
            disk(s*v,u-131,22,'631830',GOLD,2.2)
            disk(s*v,u-131,17,'be3e25',DARK,1.3)
            disk(s*v-6,u-137,4.7,'f5b256')
          end
        end
      end
    end
    shape('173c3b') do
      m(-100,516)
      c(532,612,933,481,1788,561);l(1700,943);l(-135,927)
    end
    rng=Random.new(411)
    117.times do |i|
      x=(rng.rand*2030-t*3483)%2030-213
      y=642+rng.rand*272
      herb(x,y,0.61+0.73*rng.rand,rng.rand-0.45,%w[faecd1 b92b2d cd7d3c 659cb5][i%4])
    end
  end

  def hoof_key(u,fore)
    # During contact ankle x falls by exactly the distance the ground travels.
    keys=if fore
      [[0,92,0],[0.24,-117,0],[0.38,-190,-81],[0.51,-109,-139],[0.66,21,-166],[0.8,218,-98],[0.9,201,-54],[1,92,0]]
    else
      [[0,154,0],[0.24,-55,0],[0.39,-261,-71],[0.54,-228,-121],[0.7,-31,-119],[0.84,144,-96],[0.94,187,-51],[1,154,0]]
    end
    return [keys[0][1]-209*u/0.24,0] if u<0.24
    idx=(1...keys.size-1).find{|j|u<=keys[j+1][0]}
    f=(u-keys[idx][0])/(keys[idx+1][0]-keys[idx][0])
    [1,2].map do |ch|
      a=keys[idx-1][ch]
      b=keys[idx][ch]
      c=keys[idx+1][ch]
      d=keys[(idx+2)%(keys.size-1)][ch]
      b+0.5*f*(c-a+f*(2*a-5*b+4*c-d+f*(3*(b-c)+d-a)))
    end
  end
  def equine_leg(outer,fore,t,px,py)
    u=(4*t+(fore ? 0.39 : 0.97)+(outer ? 0 : -0.127))%1
    x,y=hoof_key(u,fore)
    ax=px+x
    ay=737+y
    # The shoulder blade travels with the stride under the skin.
    px+=x*0.119
    py+=2.0+0.047*x.abs
    dx=ax-px
    dy=ay-py
    r=Math.hypot(dx,dy)
    l1,l2,l3=fore ? [104.0,124.0,118.0] : [125.0,125.0,114.0]
    # The upper arm rotates towards an extended foot when it is at full reach.
    sense=fore ? 1 : -1
    base=atan2(dy,dx)
    limit=acos([[-1,(r*r+l1*l1-(l2+l3-1)**2)/(2*r*l1)].max,1].min)
    angle=base+sense*[limit,0.55+0.26*sin(PI*u)**2].min
    b=[px+l1*cos(angle),py+l1*sin(angle)]
    vx=ax-b[0]
    vy=ay-b[1]
    d=Math.hypot(vx,vy)
    along=(d*d+l2*l2-l3*l3)/(2*d)
    cross=Math.sqrt([0,l2*l2-along*along].max)*sense
    knee=[b[0]+(vx*along+vy*cross)/d,b[1]+(vy*along-vx*cross)/d]
    p=[[px,py],b,knee,[ax,ay]]
    widths=fore ? [48,31,18,13] : [68,43,20,14]
    # Sweep a varying-radius envelope around the chain. Tangent-continuous
    # centre curves remove the angular seams of the first joint study.
    col=outer ? 'efe4bf' : 'b69575'
    dark=outer ? 'ae8665' : '765241'
    top=outer ? (fore ? 'd8bb92' : 'efddba') : '9d7758'
    points=[]
    3.times do |i|
      u0=p[[i-1,0].max]
      u1=p[i]
      u2=p[i+1]
      u3=p[[i+2,3].min]
      a=[u1[0]+(u2[0]-u0[0])*0.137,u1[1]+(u2[1]-u0[1])*0.137]
      b0=[u2[0]-(u3[0]-u1[0])*0.128,u2[1]-(u3[1]-u1[1])*0.128]
      n=[21,27,34][i]
      (0..n).each do |j|
        f=j.to_f/n
        xx,yy=bez(u1,a,b0,u2,f)
        r=lerp(widths[i],widths[i+1],f)
        r+=sin(PI*f)*[3,-4,-4][i]
        points<<[xx,yy,r,i+f]
      end
    end
    2.times do |j|
      points.each do |xx,yy,r,u|
        next if outer && j==0 && u<0.54
        circle(xx,yy,j==0 ? r+3.6 : r)
      end
      fill(j==0 ? DARK : linear(px-31,py-30,ax,ay,{0=>top,0.31=>col,0.64=>dark,1=>col}))
    end
    # Light embroidery follows the direction of the musculature.
    path(points.select.with_index{|v,i| i>21 && i<64}.map{|xx,yy,r,u|[xx+r*0.32,yy]},alpha(CREAM,0.51),2.3)
    if outer
      rr=widths[0]
      curve('b07c54',2.5,px-rr+6,py+19,px-rr+9,py-42,px+9,py-rr+5,px+27,py-27)
      8.times do |j|
        segment(px-rr+26+j*4,py+11,px-rr+35+j*4,py-8,alpha('a37249',0.35),1.3)
      end
    end
    at(ax,ay,0.47*sin(PI*clamp((u-0.24)/0.76))*cos(TAU*u)) do
      shape(linear(-23,0,24,-1,'b0854b','efb449','8d511e'),DARK,4.8) do
        m(-16,-11);l(11,-11);l(34,26);l(-17,26)
      end
      shape(col,DARK,3) do
        m(-11,-18);l(8,-16);l(15,-3);l(37,9);l(10,6);l(16,16)
        l(-14,8);l(-23,14);l(-26,0)
      end
    end
  end

  def tendril(a,b,c0,d,w,col,stroke=DARK)
    pts=samples(39){|t| bez(a,b,c0,d,t)}
    edge=lambda do |s|
      pts.each_with_index.map do |(x,y),j|
        v=pts[[j+1,pts.size-1].min]
        u=pts[[j-1,0].max]
        q=atan2(v[1]-u[1],v[0]-u[0])
        r=s*w*(1-j/39.0)**0.51
        [x+r*sin(q),y-r*cos(q)]
      end
    end
    polygon(edge.call(1)+edge.call(-1).reverse,col,stroke,2.9)
    path(edge.call(-0.42),alpha(CREAM,0.73),2.1)
    path(edge.call(0.51),alpha('ae6f35',0.73),1.8)
  end
  def unicorn(t)
    q=4*TAU*t
    stride=cos(q-0.53)
    y=448+17*stride
    hy=y+11*sin(q)
    sy=y-11*sin(q)
    equine_leg(false,true,t,946,sy)
    equine_leg(false,false,t,524,hy)
    # Loose white and spun-gold tail.
    13.times do |j|
      h=hy-49+6*j
      tendril([492,h],[341,h-142+10*j+51*sin(q-0.51)],[202,h+234+69*sin(q-1.6)],[22+57*sin(j),h+64+95*sin(q-2.5+j*0.15)],19,%w[cfaa71 fbe1ad d89036 f4edce][j%4])
    end
    # A single curved silhouette includes both shoulders, barrel and neck.
    shape(linear(517,y-128,631,y+145,'fff4cf','f3ecd1','ded5ae','b48665'),DARK,5.9) do
      m(481,hy+74)
      c(386,hy-2,416,hy-127,546,hy-147)
      c(701,y-160,764,y-97,886,sy-141)
      c(947,sy-185,887,sy-252,1052,sy-277)
      c(1132,sy-194,1100,sy-52,1021,sy+22)
      c(998,sy+54,949,sy+57,884,sy+67)
      c(775,y+134,692,y+115,617,hy+42)
      c(561,hy+47,555,hy+102,481,hy+74)
    end
    curve('bd9265',4,608,hy+41,584,hy-64,500,hy-81,461,hy-23)
    curve('a47858',4,890,sy+61,875,sy+9,904,sy-51,944,sy-61)
    24.times do |j|
      curve(alpha('856644',0.49),1.7,670+j*9,y+60-18*cos(j*0.23),708+j*8,y+60,681+j*9,y+21,701+j*8,y+5)
    end
    equine_leg(true,false,t,524,hy)
    equine_leg(true,true,t,946,sy)
    # An embroidered saddle cloth with alternating scalloped edges.
    shape(linear(608,y-120,847,y+7,'0e3b41','194e53','286260'),DARK,5) do
      m(536,hy-149)
      c(730,y-166,764,y-102,887,sy-144)
      l(854,y+12)
      c(784,y+57,685,y+48,601,y+5)
    end
    curve(GOLD,8,596,y-9,647,y+20,785,y+51,855,y-4)
    curve(GOLD,4,547,hy-137,723,y-148,774,y-91,879,sy-133)
    7.times do |j|
      x=623+j*34
      yy=y-21+25*sin(j*PI/6)
      bobbin_rose(x,yy,13.7,j.even? ? 'e84531' : CREAM)
      x+=5*sin(q+j)
      segment(x,yy+37,x+3,yy+58,GOLD,3.5)
      disk(x+3,yy+60,7,GOLD,DARK,2)
    end
    # Gold chevrons meander between the blanket seams.
    6.times do |j|
      u=594+46*j
      3.times{|i|curve(alpha('c2c87e',0.46),1.6,u,y-118+16*i,u+7,y-113+13*i,u+12,y-120+13*i,u+24,y-88+12*i)}
    end
    star(723,y-69,50,0.52,12,GOLD,DARK,3)
    star(723,y-69,38,0.54,12,RUBY,CREAM,2)
    disk(723,y-69,15,CREAM,GOLD,2)
    # Flowing mane follows the pull of the neck.
    11.times do |j|
      hx=1030-j*10
      hh=sy-277+j*13
      tendril([hx,hh],[917,hh-114+42*sin(q+0.2*j)],[818,hh+67+39*sin(q+j*0.4)],[721+77*cos(j*0.6),hh+24+52*sin(q-1.4+j*0.54)],18,%w[f4d99b d7923a fff4c8 e3aa50][j%4])
    end
    curve(DARK,16,933,sy-130,932,sy-163,1014,sy-246,1037,sy-281)
    curve('de9940',10,933,sy-130,932,sy-163,1014,sy-246,1037,sy-281)
    14.times do |j|
      x1,y1=bez([933,sy-130],[932,sy-163],[1014,sy-246],[1037,sy-281],j/13.0)
      disk(x1,y1,7.1,j.even? ? GOLD : 'fee2a7',DARK,2.1)
      disk(x1-1.6,y1-2,2.6,CREAM)
    end
    # Collar drawn over the neck, not detached from it.
    curve(DARK,38,914,sy-161,947,sy-107,1022,sy-69,1075,sy-74)
    curve(RUBY,31,914,sy-161,947,sy-107,1022,sy-69,1075,sy-74)
    9.times do |j|
      x1,y1=bez([914,sy-161],[947,sy-107],[1022,sy-69],[1075,sy-74],j/8.0)
      disk(x1,y1,8.1,GOLD,DARK,2.1)
      disk(x1,y1,3,CREAM)
    end
    at(1061,sy-227,0.055*sin(q+0.4)-0.09) do
      # Ears followed by the actual head and jaw.
      shape(CREAM,DARK,4) do
        m(16,-42);c(-5,-96,21,-130,34,-155)
        c(43,-128,61,-86,35,-39)
      end
      shape('cb9f74',DARK,4.5) do
        m(-19,-29);c(-44,-49,-76,-99,-50,-147)
        c(-20,-110,-5,-100,1,-42)
      end
      curve(CREAM,5,-19,-45,-36,-47,-58,-94,-48,-124)
      at(64,-26,-0.298+0.019*cos(q)) do
        shape(linear(0,-18,0,23,'975329','f4e2a4','e3aa48','8e5528'),DARK,4.3) do
          m(-4,-22);l(336,-5);l(3,22)
        end
        16.times do |j|
          a=j*20.5
          h=20-j*1.21
          curve('8f501e',2.2,a,-h-1,a+11,-6,a+11,5,a+3,h-3)
        end
        glint(333,-7,58,CREAM,0.66+0.22*sin(3*TAU*t))
      end
      shape(linear(78,-59,38,93,'fff8db','f1dda5','aa7557'),DARK,5.6) do
        m(-53,21)
        c(-58,-69,-12,-93,52,-62)
        c(106,-53,107,9,211,28)
        c(244,35,246,82,217,93)
        c(203,109,182,110,165,91)
        c(131,65,112,73,79,71)
        c(21,125,-59,93,-53,21)
      end
      shape('ae826b') do
        m(177,27);c(217,22,256,54,217,89);c(173,125,174,75,177,27)
      end
      curve(DARK,4,162,82,188,76,205,92,227,81)
      oval(217,54,11,7,DARK,nil,1,0.59)
      oval(211,50,2.7,2.2,CREAM)
      curve('69462c',5,8,-28,36,-49,65,-35,75,-17)
      blink=1-0.89*exp(-((t-0.39)/0.014)**2)
      at(41,-9,0.23,1,blink) do
        oval(0,0,21,14,DARK,GOLD,2.7)
        disk(6,-1,8.9,'251221')
        disk(9,-6,4,CREAM)
      end
      curve('a17248',3.1,-8,65,28,86,72,71,86,31)
      5.times{|j|tendril([112+j*4,78],[125,105],[99,129],[72+13*j,141+11*sin(j+q)],9.0,'ebc37a')}
      tendril([25,-67],[16,-92],[-28,-13],[-61,3],12,'ebbc67')
    end
  end
  def scene(t,_cycle)
    once(:fibre) do
      noise(0,5.2,3,0.46,129,3.4,0.06)
      noise(1,133,3,0.44,764,5.3,0.14)
    end
    layer(0) do
      forest(t)
      oval(765,759,407+19*cos(4*TAU*t),37,alpha('120c1d',0.32))
      unicorn(t)
      16.times do |i|
        x=(i*281.28-4920*t)%1919-124
        y=921+28*sin(i)
        herb(x,y,1.6+0.41*cos(2*i),0.38*sin(i+12*t),%w[9c152b e1a85c e0dbc4][i%3])
      end
      78.times do |i|
        x=(i*91.7-1180*t)%1800-93
        y=(i*i*153+227*t+41*sin(i+9*t))%973-39
        star(x,y,3.72+2.4*cos(i),0.45,4,'ffd778',nil,1,i+t*3)
      end
    end
    shader(4) do |s|
      x,y=s.xy
      n=s.map(0)-0.5
      crease=s.map(1)-0.5
      bend=(x*0.016+1.1*crease+y*0.0009+t*2).sin
      weft=((x*1.19).cos*(y*1.49+0.3*n+0.66*bend).sin)
      relief=s.grad(0,-1,-1)
      texture=weft*0.084+n*0.21+crease*0.17+s.grain*0.077
      vignette=(x-800).sq*0.00000033+(y-414).sq*0.00000056
      s.rgb(0,x+0.72*n,y+2.66*bend).map{|c|c*(1.0+texture+0.073*bend-vignette)+0.073*relief+0.016}
    end
    4
  end
end
