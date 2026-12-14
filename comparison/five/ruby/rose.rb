# frozen_string_literal: true
# The Rose Court. All figure coordinates are posed in a turning local frame.
# The skirt is sampled in camera azimuth but shaded and folded in cloth space.
class Film
  PIVOT=855.0
  VP=398.0
  FOCAL=2550.0
  RED=[0x290923,0x630d29,0x98081f,0xcc1426,0xed3422,0xff7950].freeze
  GOLD=[0xc5792c,0xffc451,0xffdf81,0xffffd0].freeze
  def compose(t)
    dance(t)
    layer(1)
    court
    blur(1.2,2)
    layer(0,false)
    paste(1)
    tiles
    petals(false)
    shadow
    layer(3)
    skirt(false)
    feet
    trunk
    arms(false)
    bodice
    head
    skirt(true)
    girdle
    arms(true)
    layer(0,false)
    reflection
    paste(3)
    petals(true)
    motes
    screen(rg(859,472,1244,[0,0x481c31,0],[0.69,0x340a24,0.025],[1,0x33112d,0.44]))
    @grain=1.39
  end
  def court
    screen(lg(0,0,0,544,0x85ccda,0xffeecc,0xffebbc))
    halo(733,262,267,0xfffded,0.97)
    r=Random.new(1532)
    # The palm garden and a distant sunlit roofline.
    19.times do |i|
      x=380+i*65.0
      y=353+41*r.rand
      rect(x,y,68,560-y,0xefbf87)
      rect(x-3,y-3,74,7,0xffe4a8)
      3.times do |k|
        rect(x+12+k*19,y+26,9,34,0xb07b62)
        oval(x+16.5+k*19,y+25,4.5,6,0xb07b62)
      end
    end
    29.times do |i|
      x=361+i*43.0;h=57+151*r.rand
      c=tint(0x608572,0xa2b875,r.rand)
      oval(x,492-h/2,23,h*0.68,c)
      65.times do
        a=TAU*r.rand
        v=0.2+r.rand*0.72
        dot(x+cos(a)*23*v,492-h/2+sin(a)*h*0.68*v,3+10*r.rand,tint(c,0xe6da81,r.rand),0.58)
      end
    end
    rect(0,485,1920,67,0xdfa55d)
    rect(0,475,1920,16,0xffd78e)
    34.times do |j|
      x=320+j*39
      rect(x,495,25,45,0xeeb580)
      path([x,497,x+11,509,x+21,497,x+20,523,x,523],0xb47555)
    end
    halo(927,304,628,0xfff0c9,0.59)
    # Golden horseshoe arches passing through the picture plane.
    [0.318,0.421,0.563,0.746,1.0].each_with_index do |s,j|
      local(960,VP,0,s) { arcade(j) }
      if j<4
        rect(0,0,1920,VP+364*s,0xffe7ab,0.064+(4-j)*0.021)
      end
    end
    bougainvillea
    # Warm light through the upper gallery.
    halo(470,9,734,0xffd584,0.24)
    path([182,-2,539,-2,1456,681,1242,676],lg(255,0,1321,617,[0,0xffe5a4,0.22],[1,0xffefb2,0.01]))
  end
  def arcade(j)
    # A local coordinate system with the vanishing point at (0,0).
    # Stone joints remain radial throughout the alternating voussoirs.
    col=tint(0xc9855a,0x86424a,j*0.165)
    inside=tint(0xffdfa1,0xffdbb7,j*0.163)
    path([-3120,478,-3120,-1600,3120,-1600,3120,478,801,478,801,111,
      [827,-570,447,-852,0,-852],[-447,-852,-827,-570,-801,111],-801,478],col)
    [-1,1].each do |f|
      local(0,0,0,f,1) do
        # Side bays step into increasingly deep shade.
        path([786,445,1821,445,1821,-891,786,-612],lg(786,0,1310,0,0x5e3041,0xa76055,0x6d3941))
        8.times do |i|
          x=905+i*119
          rect(x,-610,28,1028,0xb87657)
          rect(x+7,-610,6,1028,0xe5a063)
        end
        rect(704,-78,169,491,lg(704,0,873,0,0xffe6b2,0xe28a4e,0x6f3441))
        rect(721,-66,113,452,lg(721,0,834,0,0xd38958,0xffe3a6,0xffedbd,0xc1754d,0x95503e))
        8.times do |m|
          line(729+13*m,-30,729+13*m,315,0x8b4f47,2.2,0.44)
        end
        rect(698,217,169,162,0x154256)
        rect(692,202,180,12,0xf3b339)
        rect(692,187,180,12,0x713c3a)
        5.times do |i|
          4.times do |k|
            x=715+i*32;y=237+35*k
            diamond(x,y,14,16,0x4e9899)
            diamond(x,y,11,12,0xf4d7a3)
            diamond(x,y,6,7,0x295a6a)
            dot(x,y,2,0xfcb557)
          end
        end
        [0,1,2].each do |k|
          rect(677-8*k,376+12*k,210+18*k,13,k==1 ? 0xc88146 : 0xf5cb8b)
        end
        path([664,-84,897,-84,840,-1,726,-1],inside)
        8.times do |i|
          x=688+i*25
          path([x,-72,[x-7,-38,x+13,-26,x+10,-15],[x+18,-31,x+28,-43,x+22,-71]],0xb66b43)
          path([x+1,-68,x+11,-26,x+21,-68],inside)
        end
        [ [652,-94,251,21,0xd0915a],[646,-106,266,12,0xffe3ae],
          [693,-17,171,13,0x744343],[687,-3,179,15,0xfed38a],[692,9,168,8,0xbd764c] ].each do |p|
          rect(*p)
        end
      end
    end
    inner=663
    outer=866
    y0=-86
    39.times do |i|
      a=PI+PI*i/39.0;b=a+PI/39.0+0.0007
      u=inner*cos(a);v=y0+inner*sin(a)
      p=outer*cos(a);q=y0+outer*sin(a)
      c=i.even? ? tint(0x9e3333,0xb4452b,j*0.2) : inside
      path([u,v,p,q,outer*cos(b),y0+outer*sin(b),inner*cos(b),y0+inner*sin(b)],lg(u,v,p,q,tint(c,0x51263a,0.29),c,tint(c,0xffcc71,0.18)))
      line(u,v,p,q,0x66303c,3.8,0.57)
      m=(a+b)*0.5
      3.times do |k|
        r=728+k*36
        local(r*cos(m),y0+r*sin(m),m) do
          diamond(0,0,13,9,i.even? ? 0xd97739 : 0xc88c4b)
          diamond(0,0,6,4,i.even? ? 0xffd070 : 0xffecb9)
        end
      end
    end
    [ [658,18,0x692d36],[665,6,0xffd17b],[676,5,0x542536],[686,4,0xffce7d],
      [858,16,0x8b4937],[867,8,0xffd383],[884,19,0x9d624a] ].each do |r,w,c|
      trace((0..128).flat_map{|i|a=PI+i*PI/128.0;[r*cos(a),y0+r*sin(a)]},c,w)
    end
  end

  def diamond(x,y,w,h,c)
    trace([x-w,y,x,y-h,x+w,y,x,y+h],c)
  end
  def bougainvillea
    [-1,1].each do |f|
      local(f<0 ? 0 : 1920,0,0,-f,1) do
        r=Random.new(f<0 ? 45 : 86)
        19.times do
          l=76+r.rand*396
          h=50+r.rand*423
          h*=0.7 if f>0
          curve=[-26,h,28,h-122,l*0.59,9,l,-14]
          bez(*curve,0x58342d,3+r.rand*6)
          26.times do |j|
            q=r.rand
            x,y=cubic(curve,q)
            x+=42*r.rand-21;y+=68*r.rand-32
            a=0.76*sin(7*q+0.5*@t)+0.93
            col=tint(0x1b4544,0x9fb442,r.rand**1.3)
            oval(x,y,5+4*r.rand,9+11*r.rand,col,0.97,a)
            line(x-4*sin(a),y+4*cos(a),x+7*sin(a),y-7*cos(a),0xd7bb65,1.13,0.62)
            if j%3==1
              hue=tint(0xb50934,0xfb4b49,r.rand)
              7.times do
                dot(x-19+r.rand*37,y-13+r.rand*34,4+r.rand*6,hue,0.92)
              end
              dot(x+4,y+5,1+r.rand*3,0xffc968)
            end
          end
        end
      end
    end
  end

  def tiles
    layer(2)
    pavement
    layer(0,false)
    edge=[0,811,291,811,300,706,456,706,465,631,577,631,588,572,674,572,682,529]
    mirror=edge.each_slice(2).map{|x,y|[1920-x,y]}.reverse.flatten
    clip(edge+mirror+[1920,1080,0,1080]) { paste(2) }
  end
  def pavement
    y0=529.0
    # Ground plane in perspective with repeating ceramic lozenges.
    rect(0,y0,1920,1080-y0,lg(0,y0,0,1080,0xffd995,0xf2b880,0xdc955c))
    44.times do |i|
      p=0.075*i+0.25
      ya=VP+(PIVOT-VP)/p
      yb=VP+(PIVOT-VP)/(p+0.075)
      next if yb>1080 || ya<y0
      (-12..12).each do |j|
        x=j*159.0
        u=960+x/p;v=960+(x+159)/p
        a=960+x/(p+0.075);b=960+(x+159)/(p+0.075)
        path([u,ya,v,ya,b,yb,a,yb],(i+j).odd? ? 0xf9d49b : 0xd37d59,0,0.56)
        line(u,ya,v,ya,0x976052,1.46,0.78)
        line(u,ya,a,yb,0xad6554,1.71,0.75)
        diamond(u,ya,13/p,5/p,0x844337)
        diamond(u,ya,9/p,3/p,0xe8bb70)
      end
    end
    rect(0,528,1920,130,lg(0,528,0,658,[0,0xffe4ac,0.83],[1,0xeaae78,0]))
    path([0,533,421,533,210,1080,0,1080],0x63404a,0,0.35)
    path([1501,533,1920,536,1920,1080,1749,1080],0x793845,0,0.25)
    # Reflected gallery in ankle-deep water.
    warp(1,0,531,1920,549,108,68) do |x,y|
      z=(y-531)/549.0
      h=[531,400+(x-960).abs*0.536].max
      rip=sin(0.128*y-2*@t+1.77*sin(x*0.036))+0.6*sin(x*0.059+y*0.41+1.37*@t)
      [x+5*rip,h-(y-h)*1.1+9*rip,0.33*smooth(0,27,y-h)]
    end
    r=Random.new(8024)
    652.times do |i|
      x=r.rand*1920;y=539+r.rand*549;z=(y-530)/540
      a=0.5+0.5*sin(i+@t*(0.8+r.rand*1.4))
      oval(x+4*sin(@t+i),y+1.5*a,2+z*r.rand*43,0.4+r.rand**2*1.54,
        i.odd? ? 0xfffce6 : 0xbc7946,a*r.rand*0.59)
    end
    halo(457,601,611,0xffe9af,0.26)
  end

  def motes
    r=Random.new(68119)
    185.times do |i|
      x=mod(r.rand+@t*(0.003+0.004*r.rand))*1920
      y=mod(r.rand+@t*(0.008+0.017*r.rand))*1080
      a=(0.5+0.5*cos(1.5*@t+i))*0.8
      dot(x,y,0.7+r.rand*2.3,0xfff4b2,a)
      halo(x,y,8+11*r.rand,0xffdc79,a*0.5)
    end
  end
end

class Film
  # Acceleration and deceleration are confined to either end of the turn.
  # The central crossing, second crossing and stop are exact at 3 and 4.5.
  def dance(t)
    s=sat((t-1.5)/3.0)
    ease=0.119
    q=if s<ease
        0.5*s*s/ease
      elsif s>1-ease
        1-ease-0.5*(1-s)**2/ease
      else
        s-ease*0.5
      end
    @turn=2*TAU*q/(1-ease)
    @speed=[s/ease,(1-s)/ease,1].min
    delay=[t-4.53,0].max
    @spin=smooth(1.48,2.04,t)*(1-smooth(4.21,5.31,t))
    @flare=@spin+0.038*@spin*sin(2*@turn-0.61)+0.083*exp(-3.2*delay)*sin(11.5*delay)
    @late=0.43*smooth(1.47,2.24,t)*(1-smooth(4.11,4.79,t))-0.18*exp(-3*delay)*sin(7*delay)
    @turning=smooth(1.21,1.74,t)*(1-smooth(4.23,4.86,t))
    @lift=14*@turning+4*sin(t*3.02)-11*bell((t-1.36)/0.25)-16*bell((t-4.66)/0.21)
    @sway=7*sin(t*2.16)-11*bell((t-0.82)/0.42)+9*bell((t-5.3)/0.48)
    @bend=0.039*sin(t*3.26)-0.038*cos(@turn-0.67)
    @head_turn=@turn-0.65*sin(@turn)+0.3*sin(t*2.27)*(1-@turning)*(1-smooth(4.5,5.8,t))
    @release=smooth(4.89,5.72,t)
  end
  def world(x,y,z)
    k=FOCAL/(FOCAL-z)
    [960+x*k,VP+(y-VP)*k,z]
  end
  def pose(x,y,z)
    global_y=y-@lift
    global_x=x*cos(@turn)+z*sin(@turn)
    depth=z*cos(@turn)-x*sin(@turn)
    if y<418
      global_y+=@bend*global_x
      global_x+=@sway*(418-y)/154.0
    end
    world(global_x,global_y,depth)
  end
  def xy(p) ; p[0,2] ; end
  def shadow
    local(1000,850,0.012,1,0.109) do
      halo(15,0,391+339*@flare,0x572234,0.48)
      halo(-40,0,245,0x4a1427,0.73)
    end
    path([929,863,1142,901,[1223,911,1491,945,1645,938],1697,924,
       1204,860,990,834],0x581f33,0,0.17)
    oval(962,857,52,7.1,0x5f1f29,0.59)
  end
  def reflection
    layer(4)
    paste(3)
    blur(1.2,2)
    layer(0,false)
    warp(4,0,PIVOT-8,1920,1088-PIVOT,121,85) do |x,y|
      h=y-PIVOT;z=h/226.0
      r=hypot(x-960,4.67*h)
      ring=sin(r*0.129-@t*11.0)*bell((r-450)/319.0)
      wave=ring+sin(0.38*h-1.33*@t+2*sin(0.031*x))+0.52*sin(0.75*h+0.025*x-6*@t)
      [x+wave*(2.9+z*11),PIVOT-1.92*h+wave*(2.4+z*16),0.76-0.25*z]
    end
    [0.1,1.37,1.62,2.16,2.96,3.42,4.36,4.58,4.86].each_with_index do |b,i|
      a=@t-b
      next if a<=0 || a>3.43
      r=20+217*a
      3.times do |j|
        rad=r+10*j
        alpha=0.79*exp(-0.77*a)*(1-j*0.29)
        oval(960,PIVOT,rad,rad*0.212,0xfff3b0,alpha,0,2.52-j*0.34)
        oval(960,PIVOT+1.8,rad,rad*0.212,0x933d2e,alpha*0.73,0,1.35)
      end
      next if a>0.39
      27.times do |k|
        v=a/0.39
        xx=960+(hash1(k+i*28)-0.5)*254*v
        yy=PIVOT-63*hash1(k+31)*sin(v*PI)
        dot(xx,yy,1+hash1(k+57)*3,0xfff5bf,1-v)
      end
    end
  end
  def petals(front)
    r=Random.new(7244)
    201.times do |i|
      air=i<134
      birth=1.14+r.rand*2.62
      life=1.18+r.rand*1.21
      a0=r.rand*TAU
      progress=sat((@t-birth)/life)
      age=progress*life
      omega=2.56+r.rand*2.03
      az=a0+age*omega*(1-0.58*progress)
      base_r=86+r.rand*217
      rad=base_r+progress**0.67*(225+367*r.rand)+37*sin(4.96*age+a0)*progress
      height=123+536*r.rand
      x=rad*sin(az);z=rad*cos(az)*0.83
      y=PIVOT-height*4.0*progress*(1-progress)
      unless air
        x=(r.rand-0.5)*2078;z=(r.rand-0.41)*1261;y=PIVOT
      end
      size=(4.49+r.rand**1.62*12.7)*(1+z/FOCAL)
      f=sin(a0+age*8.41)
      tilt=0.20+0.68*f.abs
      roll=age*5.6+a0
      col=palette(RED,0.31+0.62*r.rand)
      next if (z>0)!=front
      flying=air && progress>0 && progress<1
      u,v=world(x,y,z)
      next if u< -28 || u>1948 || v>1110
      unless flying
        tilt=0.16+0.12*f.abs
        roll=sin(roll)*0.32
        oval(u+4,v+1.7,size*1.17,size*0.36,0x6d2933,0.39,roll)
      end
      local(u,v,roll,size/14.0,size*tilt/14.0) do
        path([-15,0,[-10,-16,-1,-15,4,-11],[13,-14,20,-3,11,3],[4,9,-9,15,-15,0]],
           lg(-14,-6,12,6,tint(col,0xff9174,0.67),col,tint(col,0x630525,0.69)))
        bez(-11,-1,-8,4,6,4,12,1,0xff9691,0.89,0.71)
      end
    end
  end

  # The lifted foot tracks the turning body. The ball of the support foot
  # is the fixed world-space centre for all 720 degrees.
  def feet
    rise=@turning
    support=[pose(-24,469,0),pose(-13,641+@lift*0.43,16),
        world(10*cos(@turn)-34*sin(@turn),807,-10*sin(@turn)-34*cos(@turn))]
    trailing=[pose(31,467,0),pose(53+47*rise,627-25*rise,24+60*rise),
       pose(56+14*rise,804-112*rise+@lift,-26-74*rise)]
    [[support,true],[trailing,false]].sort_by{|p,_|p[1][2]}.each do |(hip,knee,ankle),fixed|
      limb(hip,knee,32,22,0.77,0.91,0.97)
      limb(knee,ankle,23,10.6,0.82,1.33,0.83)
      a=atan2(ankle[1]-knee[1],ankle[0]-knee[0])
      footx,footy=fixed ? [960,PIVOT] : xy(pose(81+11*rise,PIVOT-101*rise+@lift,12-76*rise))
      ax,ay=xy(ankle)
      dx=footx-ax;dy=footy-ay
      length=hypot(dx,dy)
      side=fixed ? -1 : 1
      local(ax,ay,atan2(-dx,dy),side,length/53.0) do
        path([-9,-5,[-13,13,-10,31,-12,44],[2,53,15,48,13,39],
            [9,26,14,10,9,-4]],lg(-11,0,12,30,0x9d4131,0xffae70,0xe1764c))
        shoe=[-12,6,[-19,10,-12,33,-14,42],[-13,55,9,56,17,50],
          [21,44,15,31,8,28],[0,31,-6,31,-9,25],-10,6]
        path(shoe,lg(-15,12,14,47,0x550b25,0xcd1428,0x650723))
        bez(-13,47,-12,55,12,54,17,48,0xffce74,2.24)
        oval(0,1,12,4.1,0xfeca62,0.96,0,2.41)
        line(-10,3,10,20,0xad2c29,3.4)
        line(-10,4,10,21,0xffbb48,1.5)
        line(9,3,-9,21,0xf3b24d,1.94)
        diamond(0,32,3.7,4.5,0xffd675)
      end
    end
  end
  def limb(a,b,r0,r1,light=1,curve=1.0,top=1.0)
    x,y=xy(a);u,v=xy(b);w=dist(a,b)
    angle=atan2(v-y,u-x)
    local(x,y,angle) do
      ca=tint(0x6a2931,0xf19461,light)
      cb=tint(0x481e34,0xffc183,light)
      cc=tint(0x491733,0x9a3935,light)
      light_dir=-sin(angle)
      path([0,-r0,[w*0.28,-r0*curve,w*0.75,-r1*top,w,-r1],
        [w+1.33*r1,-r1,w+1.33*r1,r1,w,r1],
        [w*0.72,r1*0.97,w*0.33,r0*curve,0,r0],
        [-1.32*r0,r0,-1.32*r0,-r0,0,-r0]],
        lg(0,-r0,0,r0,tint(cc,ca,0.16),ca,cb,ca,tint(cc,ca,0.28)))
      bez(w*0.19,0.64*r0*light_dir,w*0.38,r0*0.62*curve*light_dir,w*0.71,r1*0.5*light_dir,w*0.94,r1*0.55*light_dir,
          0xffce88,1.65,0.28*light)
    end
  end
  def trunk
    x,y=xy(pose(0,271,0))
    u,v=xy(pose(0,214,0))
    limb([x,y],[u,v],24,16.8,0.95)
    w=52+22*cos(@turn)**2
    local(x,y,@bend) do
      path([-w,6,[-w,-11,-36,-7,-16,-34],17,-31,
        [31,-8,w,-15,w,7],w*0.78,64,-w*0.83,64],
        lg(-w,-10,w,33,0xb34c39,0xffaf71,0xffc081,0xb25447))
      bez(-w+3,2,-36,-4,-23,-1,-6,5,0xffdf9d,1.8,0.53*smooth(-0.36,0.51,cos(@turn)))
      bez(6,5,22,-1,37,-5,w-4,1,0x85352c,1.62,0.45*smooth(-0.36,0.51,cos(@turn)))
    end
  end
end

class Film
  def arm_pose(f)
    # Local angles measured from vertical. One elbow leads the brace as
    # the other sweeps through, then both hands open in the final hold.
    poses=if f<0
      [[0,0.91,-0.89,0.33],[0.29,1.08,-0.55,0.43],[0.84,1.83,1.52,1.71],
       [1.52,2.47,3.52,3.81],[2.15,2.27,3.48,3.74],
       [2.98,2.38,3.37,3.79],[3.75,1.61,1.95,2.17],
       [4.53,1.32,1.57,1.16],[5.22,0.94,1.39,1.12],[6.0,1.01,1.63,1.82]]
    else
      [[0,0.83,1.23,0.71],[0.44,1.46,1.29,1.16],[0.98,2.16,2.91,2.52],
       [1.52,2.03,2.47,2.84],[2.15,1.54,1.8,1.52],
       [2.98,2.34,3.34,3.61],[3.75,2.41,3.51,3.84],
       [4.53,1.71,2.22,1.83],[5.22,1.18,1.67,1.56],[6.0,1.09,1.88,2.14]]
    end
    j=poses.index{|p|p[0]>@t} || poses.size-1
    p0,p1=poses[j-1],poses[j]
    a,b,c=(1..3).map{|k|mix(p0[k],p1[k],smooth(p0[0],p1[0],@t))}
    z1=-17+16*sin(2.55*@t+f)
    z2=26+37*@turning+15*cos(2.9*@t+f)
    high=smooth(2.02,2.49,a)
    a-=0.174*high
    b+=0.142*high
    r1=sqrt(120**2-z1*z1);r2=sqrt(102**2-z2*z2)
    ax=f*68;ay=272
    ex=ax+f*r1*sin(a);ey=ay+r1*cos(a)
    wx=ex+f*r2*sin(b);wy=ey+r2*cos(b)
    shoulder=pose(ax,ay,0)
    elbow=pose(ex,ey,z1)
    wrist=pose(wx,wy,z1+z2)
    hand=pose(wx+f*49*sin(c),wy+49*cos(c),z1+z2+11)
    [shoulder,elbow,wrist,hand]
  end
  def arms(front)
    [-1,1].each do |f|
      a,b,c,d=arm_pose(f)
      near=b[2]+0.47*a[2]+0.34*c[2]>=-6
      next if near!=front
      light=near ? 1.0 : 0.805
      limb(a,b,18.8,12.9,light,1.03,1.06)
      limb(b,c,13.6,8.1,light,1.31,1.01)
      halo(b[0],b[1],15,0xf0a066,0.62*light)
      halo(b[0]-1,b[1]-1,10,0xffab72,0.31*light)
      angle=atan2(b[1]-a[1],b[0]-a[0])
      local(*xy(a),angle) do
        path([-11,-18,[6,-29,19,-24,31,-22],[34,-13,40,-13,31,-5],
          [38,3,33,9,29,13],[32,22,23,23,14,22],[1,24,-9,22,-11,16]],
          lg(2,-23,26,23,0x6a0c2b,0xf42631,0x800c28,0xd02523))
        path([32,-20,[36,-15,38,-12,31,-5],[37,2,33,9,29,13],
          [32,19,28,22,22,22]],0xffce55,2.9)
        bez(12,-20,18,-11,9,7,17,20,0xffb341,1.4)
      end
      # Gold bangles follow the tapered forearm.
      ang=atan2(c[1]-b[1],c[0]-b[0])
      local(*xy(c),ang) do
        4.times do |i|
          x=-11+3.79*i
          oval(x,0,3.46,10.8-i*0.34,lg(x,-9,x,9,0x78311b,0xffd05a,0xfff3ae,0xc06a29,0x983719))
        end
      end
      hand(c,d,f,light)
    end
  end
  def hand(a,b,f,light)
    w=dist(a,b)
    w=[19.0,w].max
    angle=atan2(b[1]-a[1],b[0]-a[0])
    n=f*(cos(@turn)>0 ? -1 : 1)
    local(*xy(a),angle,w/51.0,n*(0.085+0.915*smooth(0,1,cos(@turn).abs))) do
      palm=tint(0x8b2e2d,0xf59c68,light)
      path([-1,-7,[9,-8,13,-13,25,-10],[31,-7,30,4,25,9],
         [19,13,7,6,-1,8]],lg(1,-10,3,12,0x98352f,palm,0xffc886,0xb34437))
      op=0.26+0.82*@release+0.13*sin(4.21*@t+f)
      [23.7,27,25.1,18].each_with_index do |l,k|
        y=-7.3+4.5*k
        dy=(k-1.61)*(1.4+5*op)
        x=22.7+l
        q=3.7*sin(3.25*@t+1.1*k+f)*(1-0.8*@release)
        bez(22,y,28,y,x-7,y+dy+q,x,y+dy+q*0.47,palm,4.23-0.22*k)
        line(x-2.5,y+dy+q*0.47,x+0.3,y+dy+q*0.47,0xc73838,1.84)
      end
      bez(9,-7,17,-14,25,-17-3.6*op,30,-17-4.7*op,palm,5.2)
      oval(29,2.3,1.7,2.36,0xffec83)
    end
  end

  def bodice
    x,y=xy(pose(0,280,0))
    w=52+19*cos(@turn)**2
    local(x,y,@bend) do
      back=smooth(-0.4,0.72,-cos(@turn))
      dip=19+36*back
      outline=[-w,4,[-w-7,41,-44,81,-45,111],[-48,126,-54,136,-64,151],
        [0,173,42,151,64,151],[49,128,43,114,46,92],
        [52,55,w+7,34,w,4],[38,1,19,dip*0.6,0,dip],[-19,dip*0.6,-39,1,-w,4]]
      path(outline,lg(-w,35,w,70,0x680b27,0xc90b28,0xec2027,0xa80927,0x570824))
      clip(outline) do
        17.times do |i|
          a=i*TAU/17.0+@turn
          depth=cos(a)
          next if depth<=0
          s=sin(a)
          bez(s*w,0,s*w*1.21,58,s*28,95,s*64,151,i%2==0 ? 0xfec34d : 0x33052b,1.9,0.56*depth)
          9.times do |k|
            z=k/9.0
            dot(s*(w-27*sin(z*PI)),28+z*112,1.44,0xffb447,0.46*depth)
          end
        end
      end
      path([-w,4,[-39,1,-19,dip*0.6,0,dip],[19,dip*0.6,38,0,w,4]],0xffc457,3.83)
      path([-w,7,[-35,4,-21,dip*0.6+3,0,dip+3],[20,dip*0.6+3,37,5,w,7]],0x831129,1.83)
      # A folded collar sits over the neckline.
      21.times do |i|
        x0=(i/20.0-0.5)*2*w
        y0=5+(dip-4)*(1-(x0/w).abs)**1.72
        v=0.5+0.5*sin(i*2.43+@turn*3)
        oval(x0,y0+8,6.8+v*2,8+v*4,palette(RED,0.25+v*0.61),1,0.2*sin(x0))
        dot(x0,y0+15+v*4,1.7,0xffdf74)
      end
      # Close gold necklace, with a pendant that rotates onto the back.
      bez(-31,-31,-34,-11,-1,-4,0,-2,0xffb432,2.37,1-back)
      bez(0,-2,11,-9,27,-8,31,-31,0xffd36b,2.37,1-back)
      if back<0.89
        diamond(22*sin(@turn),-3,5.5*(1-back),7.4*(1-back),0xffed8f)
      end
      6.times do |j|
        a=68+j*8.5
        line(-12,a,12,a+7,0xffcf70,1.92,back)
        line(12,a,-12,a+7,0xffce71,1.91,back)
        dot(-12,a,2.21,0xffe992,back)
        dot(12,a,2.21,0xffe992,back)
      end
    end
  end
  def girdle
    x,y=xy(pose(0,404,0))
    local(x,y,@bend*0.33) do
      path([-51,-8,[-16,1,25,0,51,-8],53,10,[23,18,-20,18,-53,10]],lg(-51,-5,52,5,0x973421,0xffae36,0xffef99,0xebb53f,0x8d381c))
      bez(-50,-4,-19,2,25,2,49,-4,0xffef97,1.9)
      16.times do |i|
        a=i*TAU/16+@turn
        next if cos(a)<0
        diamond(49*sin(a),7-6*sin(a)**2,3.7,4.6,0x9d1b25)
      end
      if cos(@turn)>0.03
        flower(51*sin(@turn),6,0.73*smooth(0,0.37,cos(@turn)),0.2,0.92)
      end
    end
  end
end

class Film
  def flower(x,y,s,angle,bloom)
    local(x,y,angle,s) do
      12.times do |i|
        a=2.39*i
        d=(12-i)*bloom
        u=d*cos(a);v=d*sin(a)
        oval(u,v,10.5-i*0.44,7.21-i*0.36,
          lg(u-4,v-9,u+3,v+7,0xff8c55,0xe71e39,0x830928,0x650821),1,a+1.62)
      end
      dot(0,0,2.2,0xffbb47)
    end
  end
  def head
    x,y=xy(pose(0,188,3))
    a=@head_turn
    f=cos(a)
    v=sin(a)
    q=acos([[f,-1].max,1].min)
    tilt=0.068*sin(3.67*@t)+@bend*0.52+0.074*(1-@turning)
    local(x,y,tilt) do
      # Bun and comb on the far side first.
      bx=-v*45
      by=-16
      bun(bx,by,0.94) if f>0
      jx=35*f-15*v;jz=-35*v-15*f
      bloom=0.92*(0.44+0.56*smooth(0,13,jz.abs))
      flower(jx,-21,bloom,0.48,0.93) if jz<0
      oval(0,-5,38.6,45,lg(-36,-37,36,4,0x170f21,0x47202a,0x251121,0x0e0f1e))
      oval(0,-24,29,27,0x281323)
      12.times do |i|
        h=i/11.0
        bez(36*cos(PI*h),-4,37*cos(PI*h),-52,-21,-63,-37*v*0.54,-29,
            i.even? ? 0x773627 : 0xe78736,0.97,i.even? ? 0.42 : 0.17)
      end
      local(0,0,0,v>=0 ? 1 : -1,1) do
        # The far earring passes behind the cheek on the turn.
        far=31*sin([q+1.24,PI*0.5].min)
        earring(far+3,10,0.3*sin(7*@t)) if q<1.19
        if f> -0.59
          left=32*sin(q-1.36)
          right=32*sin([q+1.22,PI*0.5].min)
          half=(right-left)/2
          chin=28*sin(q)
          forehead=0.5*(left+right)
          face=[left,-10,[left,-26,left+0.52*half,-35,forehead,-35],
                [right-2,-33,right,-20,right,-4],
                [right+2,20,chin+9,42,chin,43],
                [chin-11,44,left,26,left,8]]
          path(face,lg(left,-18,right,9,0x9d483a,0xf78f5d,0xffbf80,0xffd197))
          clip(face) do
            halo(18*sin(q)-16*cos(q),12,16,0xcf3033,0.38)
            halo(18*sin(q)+16*cos(q),12,15,0xe8443b,0.26)
            [ -0.46,0.46 ].each_with_index do |az,j|
              d=q+az
              weight=cos(d)
              next if weight<=0.09
              ex=31*sin(d)
              local(ex,-2,0,[0.23,weight].max,1) do
                sign=j==0 ? -1 : 1
                bez(-10,-7,-7,-11,4,-12,9,-8,0x50202a,2.51)
                blink=bell((@t-1.23)/0.066)+bell((@t-4.69)/0.061)
                open=1-0.92*blink
                local(0,0,0,1,open) do
                  path([-9,0,[-4,-7,5,-5,9,0],[4,4,-3,5,-9,0]],0xffefc4)
                  oval(0.6,0,3.53,3.5,0x341623)
                  dot(0.7,0,2.21,0x110e1d)
                  dot(2,-1.4,0.96,0xfff8d9)
                end
                bez(-9,0,-4,-6*open,4,-5*open,9,0,0x251321,1.8)
                bez(4*sign,-2,8*sign,-1,10*sign,-2,12*sign,-3.1,0x201020,1.64)
              end
            end
            m=32*sin(q)
            bez(m-1,0,m-2,7,m-4,10,m-1,13,0xb9553f,1.1)
            bez(m-3,12,m,14,m+3,14,m+4,12,0x9d4934,1.4)
            local(29*sin(q),22,-0.04,0.25+0.78*[0,f].max,1) do
              path([-11,-1,[-6,-3,-3,-6,0,-3],[4,-6,7,-3,11,-1],
                  [8,7,-5,7,-11,-1]],0xae1732)
              bez(-10,-1,-2,1,3,0,9,-1,0x650e2c,0.92)
              bez(-3,3,0,4,3,3,4,2,0xfa765a,1.2)
            end
            bez(chin-8,34,chin-1,39,chin+6,36,chin+8,33,0xffdea0,1.6,0.59)
          end
          if q>0.78
            amount=smooth(0.78,1.55,q)*smooth(2.18,1.73,q)
            path([right-2,-4,right+9*amount,9,right-4,14],lg(right-2,-4,right+9,12,0xffc083,0xf48455))
          end
          # A swept fringe leaves the forehead visible in profile.
          path([left-1,5,[left-5,-33,forehead-11,-51,right,-32],
                [right-5,-24,forehead+3,-19,forehead-1,-22],
                [forehead-8,-23,left+8,-16,left+6,1]],0x311521)
          bez(left+3,-10,forehead-4,-41,right-4,-22,right-1,-33,0x89402c,1.46)
        end
        ex=33*sin(q-1.32)
        if q<2.62
          oval(ex,6,5.9,10.6,0xe98951)
          bez(ex-3,4,ex-5,-3,ex+4,-3,ex+3,8,0x9e392c,1.35)
          earring(ex,12,0.12*sin(5.4*@t)+0.19*@speed)
        end
      end
      bun(bx,by,0.94) if f<=0
      flower(jx,-21,bloom,0.48,0.93) if jz>=0
    end
  end
  def bun(x,y,s)
    local(x,y,0.48,s) do
      oval(0,0,24,25,rg(-5,-3,32,0x562329,0x251223,0x160d1b))
      5.times{|i|oval(0,-1,5+3.7*i,9+2.92*i,0xa05137,0.45,0.24*i,1.15)}
      7.times{|i|dot(-12+5*i,-19+0.05*(i*5-12)**2,1.8,0xffdf70)}
    end
  end
  def earring(x,y,a)
    local(x,y,a) do
      dot(0,0,3.53,0xffed8c)
      oval(0,11,6.9,9,0xffc950,1,0,2.7)
      oval(-0.66,11,5.1,8,0xfffcaa,0.81,0,1.2)
      diamond(0,22,3.9,5.7,0xe21624)
      dot(0,20,1.5,0xfff29c)
    end
  end
end

class Film
  # Samples of the fabric are parameterized by height and azimuth. The
  # projected hem is a real ring, with distinct depth and relief per fold.
  def cloth(a,f,k)
    spin=@flare
    u=a-@turn+@late*(0.68+f*1.38)+0.23*f
    drift=@t*2.61-5.25*f+0.37*sin(@turn*0.5)
    scallop=sin(19*u+drift+0.41*cos(6*u))
    fold=sin(12*u+0.83*sin(4*u+1.34*f)+0.42*f)
    roll=sin(6*u+0.81*sin(3*u)+drift*0.37)
    deep=sin(3*u+@t*1.61)
    xrad=54+(191+308*spin)*f**1.27
    zrad=xrad-(1-f)*13
    edge=k*(7.0+0.033*xrad)
    wave=(0.40+0.60*f)*(edge+f*(10*fold+6*roll+7*spin*deep+2*scallop))
    wave+=k*4*scallop
    wave*=0.32+0.68*smooth(0,0.73,cos(a).abs)
    y=405-@lift+f*(374-181*spin)+17*spin*sin(PI*f)
    y+=f**1.14*((6+21*spin)*roll+7.1*fold+21*spin*deep+3.2*scallop)
    y+=k*(6.7*scallop+2.4*cos(15*u)+3.5*fold)*(0.47+0.53*cos(a).abs)
    x=(xrad+wave)*sin(a);z=(zrad+wave)*cos(a)
    light=0.47+0.168*cos(a+0.77)+0.154*cos(12*u+0.71*sin(4*u))+0.091*scallop+
      0.105*cos(23*u+drift+0.37*cos(6*u))+0.045*fold
    [*world(x,y,z),light]
  end
  def skirt(front)
    n=193
    range=front ? -PI*0.5 : PI*0.5
    sample=lambda do |h,q|
      (0..n).map{|i|cloth(range+i*PI/n,h,q)}
    end
    hem=sample.call(1.0,1)
    waist=sample.call(0,0)
    side1=(1..32).map{|j|cloth(range+PI,j/33.0,-0.63)}
    side2=(1..32).map{|j|cloth(range,1-j/33.0,-0.63)}
    trace((waist+side1+hem.reverse+side2).flat_map{|p|xy(p)},0x570a25)
    # Work from the lowest tier up so that the next gathered flounce casts
    # a fine dark hem over the one below. Oblique pleats follow the spin.
    tiers=[1.0,0.852,0.706,0.559,0.42,0.283,0.155]
    tiers.each_with_index do |h,j|
      f0=[h-0.21,0].max
      top=sample.call(f0,0)
      middle=sample.call(mix(f0,h,0.57),0.13)
      low=sample.call(h,1.0)
      band=sample.call(h-0.018,0.93)
      trace((top+low.reverse).flat_map{|p|xy(p)},0x590723)
      order=(0...n).sort_by{|i|low[i][2]}
      order.each do |i|
        u,v=top[i],top[i+1]
        m,l=middle[i],middle[i+1]
        p,q=low[i],low[i+1]
        base=(p[3]+q[3])*0.5
        light=base*(front ? 1.0 : 0.76)
        c1=palette(RED,light*0.35+0.039)
        c2=palette(RED,light*0.88)
        c3=palette(RED,light*1.05+0.012)
        x0,y0=xy(u);x1,y1=xy(p)
        fill=lg(x0,y0,x1,y1,[0,c1],[0.67,c2],[1,c3])
        trace([*xy(u),*vec(u,v,1.22),*vec(m,l,1.22),*vec(p,q,1.22),*xy(p),*xy(m)],fill)
        if front && i%3==0
          bez(*xy(m),*vec(m,p,0.36),*vec(m,p,0.81),*xy(p),light>0.67 ? 0xff9471 : 0x530225,0.82,0.39)
        end
      end
      trace(low.flat_map{|p|xy(p)},0x4a0824,6.15,0.91)
      trace(low.flat_map{|p|xy(p)},0xffaf34,3.41)
      trace(band.flat_map{|p|xy(p)},0xed963e,1.36)
      low.each_cons(2).with_index do |(a,b),i|
        gold=palette(GOLD,a[3])
        line(*xy(a),*xy(b),gold,1.96+0.77*a[3])
        if i.even? && front
          p=vec(a,band[i],0.49)
          dot(*p,1.06,gold,0.96)
          glint=bell((a[3]-0.863)/0.045)*bell((i-64.0-31*sin(@t*1.95+j*0.31))/31.0)
          if glint>0.01
            halo(*p,14,0xffd86e,glint*0.58)
            dot(*p,1.96,0xffffda,glint*0.94)
          end
        end
      end
    end
  end
end
